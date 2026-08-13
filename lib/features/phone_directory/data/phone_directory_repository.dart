import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../core/models/phone_record.dart';
import '../../../core/providers/db_provider.dart';

final phoneDirectoryRepositoryProvider = Provider<PhoneDirectoryRepository>((
  ref,
) {
  return PhoneDirectoryRepository(ref.watch(isarProvider));
});

final phoneRecordsProvider = FutureProvider<List<PhoneRecord>>((ref) async {
  final repository = ref.watch(phoneDirectoryRepositoryProvider);
  ref.watch(phoneDirectoryRefreshProvider);
  return repository.listRecords();
});

final phoneDirectoryRefreshProvider = StateProvider<int>((ref) => 0);

final phoneDirectoryConflictsProvider =
    FutureProvider<PhoneDirectoryConflictReport>((ref) async {
      final repository = ref.watch(phoneDirectoryRepositoryProvider);
      ref.watch(phoneDirectoryRefreshProvider);
      return repository.getConflictReport();
    });

class PhoneDirectoryConflictReport {
  final List<PhoneRecord> orphanedRecords;
  final List<List<PhoneRecord>> duplicateGroups;

  const PhoneDirectoryConflictReport({
    required this.orphanedRecords,
    required this.duplicateGroups,
  });

  bool get hasConflicts =>
      orphanedRecords.isNotEmpty || duplicateGroups.isNotEmpty;

  int get count =>
      orphanedRecords.length +
      duplicateGroups.fold<int>(0, (total, group) => total + group.length);
}

class PhoneDirectoryConflictException implements Exception {
  final String message;

  const PhoneDirectoryConflictException(this.message);

  @override
  String toString() => message;
}

class PhoneDirectoryRepository {
  final Isar isar;

  PhoneDirectoryRepository(this.isar);

  Future<List<PhoneRecord>> listRecords({
    String? query,
    bool includeOrphaned = true,
    int offset = 0,
    int limit = 500,
  }) async {
    final normalizedQuery = query?.trim().toLowerCase();
    final records = await isar.phoneRecords
        .where()
        .offset(offset)
        .limit(limit)
        .findAll();

    return records
        .where((record) {
          if (!includeOrphaned && record.orphaned) return false;
          if (normalizedQuery == null || normalizedQuery.isEmpty) return true;
          return record.labName.toLowerCase().contains(normalizedQuery) ||
              record.phoneNumber.toLowerCase().contains(normalizedQuery) ||
              record.province.toLowerCase().contains(normalizedQuery) ||
              record.source.toLowerCase().contains(normalizedQuery);
        })
        .toList(growable: false);
  }

  Future<PhoneRecord?> getById(int id) => isar.phoneRecords.get(id);

  Future<PhoneRecord> createManualRecord({
    required String labName,
    required String phoneNumber,
    required String province,
  }) async {
    final normalized = _normalize(phoneNumber);
    _validate(labName: labName, phoneNumber: normalized, province: province);
    final sourceKey = _manualSourceKey(normalized, province);
    await _ensureSourceKeyAvailable(sourceKey);

    final record = PhoneRecord(
      labName: labName.trim(),
      phoneNumber: normalized,
      province: province.trim(),
      source: 'manual',
      sourceKey: sourceKey,
    );
    await isar.writeTxn(() => isar.phoneRecords.put(record));
    return record;
  }

  Future<PhoneRecord> updateManualRecord({
    required int id,
    required String labName,
    required String phoneNumber,
    required String province,
  }) async {
    final normalized = _normalize(phoneNumber);
    _validate(labName: labName, phoneNumber: normalized, province: province);
    final current = await isar.phoneRecords.get(id);
    if (current == null) {
      throw const PhoneDirectoryConflictException('السجل المطلوب غير موجود.');
    }
    if (current.source != 'manual') {
      throw const PhoneDirectoryConflictException(
        'السجلات المرتبطة بالأجهزة تُحدّث من بيانات الجهاز الأصلية.',
      );
    }

    final sourceKey = _manualSourceKey(normalized, province);
    await _ensureSourceKeyAvailable(sourceKey, excludingId: id);
    current
      ..labName = labName.trim()
      ..phoneNumber = normalized
      ..province = province.trim()
      ..sourceKey = sourceKey
      ..orphaned = false;
    await isar.writeTxn(() => isar.phoneRecords.put(current));
    return current;
  }

  Future<void> deleteRecord(int id) async {
    final record = await isar.phoneRecords.get(id);
    if (record == null) return;
    if (record.source != 'manual') {
      throw const PhoneDirectoryConflictException(
        'لا يمكن حذف سجل مرتبط بجهاز من دليل الهاتف. احذف أو عدّل الجهاز الأصلي أولاً.',
      );
    }
    await isar.writeTxn(() => isar.phoneRecords.delete(id));
  }

  Future<PhoneDirectoryConflictReport> getConflictReport() async {
    final records = await isar.phoneRecords.where().findAll();
    final orphaned = records
        .where((record) => record.orphaned)
        .toList(growable: false);
    final groupsByKey = <String, List<PhoneRecord>>{};
    for (final record in records) {
      final key = record.sourceKey.isEmpty
          ? _manualSourceKey(record.phoneNumber, record.province)
          : record.sourceKey;
      groupsByKey.putIfAbsent(key, () => <PhoneRecord>[]).add(record);
    }
    final duplicateGroups = groupsByKey.values
        .where((group) => group.length > 1)
        .map((group) => List<PhoneRecord>.unmodifiable(group))
        .toList(growable: false);
    return PhoneDirectoryConflictReport(
      orphanedRecords: orphaned,
      duplicateGroups: duplicateGroups,
    );
  }

  Future<void> _ensureSourceKeyAvailable(
    String sourceKey, {
    int? excludingId,
  }) async {
    final records = await isar.phoneRecords
        .filter()
        .sourceKeyEqualTo(sourceKey)
        .findAll();
    final conflict = records.any((record) => record.id != excludingId);
    if (conflict) {
      throw const PhoneDirectoryConflictException(
        'يوجد سجل يدوي مطابق بالهاتف والمحافظة. استخدم التعديل بدلاً من إنشاء سجل مكرر.',
      );
    }
  }

  void _validate({
    required String labName,
    required String phoneNumber,
    required String province,
  }) {
    if (labName.trim().isEmpty) {
      throw const PhoneDirectoryConflictException('اسم الجهة مطلوب.');
    }
    if (phoneNumber.isEmpty) {
      throw const PhoneDirectoryConflictException('رقم الهاتف مطلوب.');
    }
    if (province.trim().isEmpty) {
      throw const PhoneDirectoryConflictException('المحافظة مطلوبة.');
    }
  }

  String _manualSourceKey(String phoneNumber, String province) {
    return 'manual:${_normalize(phoneNumber)}:${province.trim().toLowerCase()}';
  }

  String _normalize(String value) =>
      value.replaceAll(RegExp(r'\s+'), '').trim();
}
