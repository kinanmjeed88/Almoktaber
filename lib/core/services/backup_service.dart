import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:crypto/crypto.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/app_metadata.dart';
import '../models/device.dart';
import '../models/lab.dart';
import '../models/maintenance_log.dart';
import '../models/notification_sync_record.dart';
import '../models/phone_record.dart';
import '../models/photo_record.dart';
import 'notification_service.dart';
import 'schema_migration_service.dart';

class BackupService {
  static const formatVersion = 1;
  static const dataEntryName = 'data.json';
  static const manifestEntryName = 'manifest.json';

  final Isar isar;

  BackupService(this.isar);

  Future<File> exportData({bool share = true, String? fileName}) async {
    final archive = await _buildArchive();
    final appDir = await getApplicationDocumentsDirectory();
    final backupFile = File(
      '${appDir.path}/${fileName ?? 'almoktaber_backup.zip'}',
    );
    await backupFile.writeAsBytes(archive, flush: true);

    if (share) {
      // ignore: deprecated_member_use
      await Share.shareXFiles([
        XFile(backupFile.path),
      ], text: 'نسخة احتياطية من بيانات المختبر');
    }
    return backupFile;
  }

  Future<File> createRecoveryBackup() {
    final timestamp = DateTime.now().toUtc().toIso8601String().replaceAll(
      ':',
      '-',
    );
    return exportData(
      share: false,
      fileName: 'almoktaber_recovery_$timestamp.zip',
    );
  }

  Future<BackupPreview> inspectBackup(String filePath) async {
    final validated = await _readValidatedBackup(filePath);
    final data = validated.data;
    final manifestFiles = validated.manifest['files'];
    final imageCount = manifestFiles is List
        ? manifestFiles
              .where(
                (item) =>
                    item is Map &&
                    (item['name'] as String?)?.startsWith('images/') == true,
              )
              .length
        : 0;
    return BackupPreview(
      labCount: _listOfMaps(data['labs']).length,
      deviceCount: _listOfMaps(data['devices']).length,
      logCount: _listOfMaps(data['logs']).length,
      photoCount: _listOfMaps(data['photos']).length,
      phoneRecordCount: _listOfMaps(data['phone_records']).length,
      imageCount: imageCount,
      schemaVersion: data['schemaVersion'] as int,
    );
  }

  Future<BackupImportResult> importData(String filePath) async {
    final validated = await _readValidatedBackup(filePath);
    final data = validated.data;
    final entries = validated.entries;
    final recoveryFile = await createRecoveryBackup();
    final prepared = await _prepareImport(data, entries);

    await isar.writeTxn(() async {
      await isar.labs.clear();
      await isar.phoneRecords.clear();
      await isar.devices.clear();
      await isar.maintenanceLogs.clear();
      await isar.photoRecords.clear();
      await isar.notificationSyncRecords.clear();
      await isar.appMetadatas.clear();

      await isar.labs.putAll(prepared.labs);
      await isar.phoneRecords.putAll(prepared.phoneRecords);
      await isar.devices.putAll(prepared.devices);
      await isar.maintenanceLogs.putAll(prepared.logs);
      await isar.photoRecords.putAll(prepared.photos);

      for (final device in prepared.devices) {
        if (device.lab.value != null) {
          await device.lab.save();
        }
      }
      for (final log in prepared.logs) {
        if (log.device.value != null) {
          await log.device.save();
        }
      }
      for (final photo in prepared.photos) {
        if (photo.device.value != null) {
          await photo.device.save();
        }
        if (photo.maintenanceLog.value != null) {
          await photo.maintenanceLog.save();
        }
      }

      await isar.appMetadatas.put(
        AppMetadata()
          ..schemaVersion = SchemaMigrationService.currentSchemaVersion
          ..updatedAt = DateTime.now(),
      );
    });

    final notificationResult = await NotificationService()
        .rescheduleMaintenanceNotifications(prepared.devices);
    return BackupImportResult(
      recoveryBackupPath: recoveryFile.path,
      notificationResult: notificationResult,
    );
  }

  Future<_ValidatedBackup> _readValidatedBackup(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) {
      throw const BackupValidationException('ملف النسخة الاحتياطية غير موجود.');
    }

    try {
      final archive = ZipDecoder().decodeBytes(
        await file.readAsBytes(),
        verify: true,
      );
      final entries = <String, ArchiveFile>{
        for (final entry in archive.files)
          if (entry.isFile) entry.name: entry,
      };
      final manifest = _decodeMap(entries, manifestEntryName);
      _validateManifest(manifest, entries);
      final data = _decodeMap(entries, dataEntryName);
      _validateData(data);
      return _ValidatedBackup(entries: entries, manifest: manifest, data: data);
    } on BackupValidationException {
      rethrow;
    } catch (error) {
      throw BackupValidationException('تعذر فتح النسخة الاحتياطية: $error');
    }
  }

  Future<List<int>> _buildArchive() async {
    final data = await _buildDataJson();
    final archive = Archive();
    final manifestFiles = <Map<String, dynamic>>[];

    final dataBytes = Uint8List.fromList(utf8.encode(jsonEncode(data)));
    archive.addFile(ArchiveFile(dataEntryName, dataBytes.length, dataBytes));
    manifestFiles.add(_fileManifest(dataEntryName, dataBytes));

    final photos = await isar.photoRecords.where().findAll();
    for (final photo in photos) {
      final imageFile = File(photo.imagePath);
      if (!await imageFile.exists()) continue;
      final imageBytes = await imageFile.readAsBytes();
      final archivePath =
          'images/${photo.id}_${_safeBasename(photo.imagePath)}';
      archive.addFile(ArchiveFile(archivePath, imageBytes.length, imageBytes));
      manifestFiles.add(_fileManifest(archivePath, imageBytes));
    }

    final manifest = {
      'formatVersion': formatVersion,
      'schemaVersion': SchemaMigrationService.currentSchemaVersion,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'encryption': {'enabled': false, 'algorithm': null},
      'files': manifestFiles,
    };
    final manifestBytes = Uint8List.fromList(utf8.encode(jsonEncode(manifest)));
    archive.addFile(
      ArchiveFile(manifestEntryName, manifestBytes.length, manifestBytes),
    );
    return ZipEncoder().encode(archive) ?? <int>[];
  }

  Future<Map<String, dynamic>> _buildDataJson() async {
    final labs = await isar.labs.where().findAll();
    final devices = await isar.devices.where().findAll();
    final logs = await isar.maintenanceLogs.where().findAll();
    final photos = await isar.photoRecords.where().findAll();
    final phoneRecords = await isar.phoneRecords.where().findAll();
    final syncRecords = await isar.notificationSyncRecords.where().findAll();

    for (final device in devices) {
      await device.lab.load();
    }
    for (final log in logs) {
      await log.device.load();
    }
    for (final photo in photos) {
      await photo.device.load();
      await photo.maintenanceLog.load();
    }

    return {
      'schemaVersion': SchemaMigrationService.currentSchemaVersion,
      'labs': labs.map((lab) => lab.toJson()).toList(),
      'devices': devices
          .map(
            (device) => {
              'id': device.id,
              'name': device.name,
              'type': device.type,
              'quantity': device.quantity,
              'phoneNumber': device.phoneNumber,
              'materialCost': device.materialCost,
              'testsCount': device.testsCount,
              'creationDate': device.creationDate.toIso8601String(),
              'nextMaintenanceDate': device.nextMaintenanceDate
                  .toIso8601String(),
              'notes': device.notes,
              'labId': device.lab.value?.id,
            },
          )
          .toList(),
      'logs': logs
          .map(
            (log) => {
              'id': log.id,
              'fault': log.fault,
              'solution': log.solution,
              'maintenanceDate': log.maintenanceDate.toIso8601String(),
              'deviceId': log.device.value?.id,
            },
          )
          .toList(),
      'photos': photos
          .map(
            (photo) => {
              'id': photo.id,
              'imagePath': photo.imagePath,
              'note': photo.note,
              'deviceId': photo.device.value?.id,
              'logId': photo.maintenanceLog.value?.id,
              'archivePath': File(photo.imagePath).existsSync()
                  ? 'images/${photo.id}_${_safeBasename(photo.imagePath)}'
                  : null,
            },
          )
          .toList(),
      'phone_records': phoneRecords
          .map(
            (record) => {
              'id': record.id,
              'labName': record.labName,
              'phoneNumber': record.phoneNumber,
              'province': record.province,
              'deviceId': record.deviceId,
              'labId': record.labId,
              'source': record.source,
              'orphaned': record.orphaned,
              'sourceKey': record.sourceKey,
            },
          )
          .toList(),
      'notification_sync_records': syncRecords
          .map(
            (record) => {
              'id': record.id,
              'deviceId': record.deviceId,
              'notificationId': record.notificationId,
              'status': record.status,
              'lastError': record.lastError,
              'scheduledFor': record.scheduledFor?.toIso8601String(),
              'updatedAt': record.updatedAt.toIso8601String(),
              'retryCount': record.retryCount,
            },
          )
          .toList(),
    };
  }

  Future<_PreparedImport> _prepareImport(
    Map<String, dynamic> data,
    Map<String, ArchiveFile> entries,
  ) async {
    final labs = <Lab>[];
    final labMap = <int, Lab>{};
    for (final value in _listOfMaps(data['labs'])) {
      final lab = Lab.fromJson(value);
      labs.add(lab);
      labMap[lab.id] = lab;
    }

    final devices = <Device>[];
    final deviceMap = <int, Device>{};
    for (final value in _listOfMaps(data['devices'])) {
      final device = Device(
        name: _string(value, 'name'),
        type: _string(value, 'type'),
        quantity: _int(value, 'quantity'),
        phoneNumber: _string(value, 'phoneNumber'),
        materialCost: _double(value, 'materialCost'),
        testsCount: _int(value, 'testsCount'),
        creationDate: _date(value, 'creationDate'),
        nextMaintenanceDate: _date(value, 'nextMaintenanceDate'),
        notes: value['notes'] as String?,
      )..id = _int(value, 'id');
      final labId = value['labId'] as int?;
      if (labId != null) device.lab.value = labMap[labId];
      devices.add(device);
      deviceMap[device.id] = device;
    }

    final logs = <MaintenanceLog>[];
    final logMap = <int, MaintenanceLog>{};
    for (final value in _listOfMaps(data['logs'])) {
      final log = MaintenanceLog(
        fault: _string(value, 'fault'),
        solution: _string(value, 'solution'),
        maintenanceDate: _date(value, 'maintenanceDate'),
      )..id = _int(value, 'id');
      final deviceId = value['deviceId'] as int?;
      if (deviceId != null) log.device.value = deviceMap[deviceId];
      logs.add(log);
      logMap[log.id] = log;
    }

    final photos = <PhotoRecord>[];
    final appDir = await getApplicationDocumentsDirectory();
    final imageDirectory = Directory('${appDir.path}/images');
    await imageDirectory.create(recursive: true);
    for (final value in _listOfMaps(data['photos'])) {
      var imagePath = _string(value, 'imagePath');
      final archivePath = value['archivePath'] as String?;
      if (archivePath != null && archivePath.startsWith('images/')) {
        final imageEntry = entries[archivePath];
        if (imageEntry != null) {
          final imageName = '${_int(value, 'id')}_${_safeBasename(imagePath)}';
          final restoredFile = File('${imageDirectory.path}/$imageName');
          await restoredFile.writeAsBytes(
            List<int>.from(imageEntry.content as List<int>),
            flush: true,
          );
          imagePath = restoredFile.path;
        }
      }

      final photo = PhotoRecord(
        imagePath: imagePath,
        note: value['note'] as String?,
      )..id = _int(value, 'id');
      final deviceId = value['deviceId'] as int?;
      final logId = value['logId'] as int?;
      if (deviceId != null) photo.device.value = deviceMap[deviceId];
      if (logId != null) photo.maintenanceLog.value = logMap[logId];
      photos.add(photo);
    }

    final phoneRecords = <PhoneRecord>[];
    for (final value in _listOfMaps(data['phone_records'])) {
      final record = PhoneRecord(
        labName: _string(value, 'labName'),
        phoneNumber: _string(value, 'phoneNumber'),
        province: _string(value, 'province'),
        deviceId: value['deviceId'] as int?,
        labId: value['labId'] as int?,
        source: (value['source'] as String?) ?? 'manual',
        orphaned: value['orphaned'] as bool? ?? false,
        sourceKey: (value['sourceKey'] as String?) ?? '',
      );
      final id = value['id'] as int?;
      if (id != null) record.id = id;
      phoneRecords.add(record);
    }

    return _PreparedImport(
      labs: labs,
      devices: devices,
      logs: logs,
      photos: photos,
      phoneRecords: phoneRecords,
    );
  }

  Map<String, dynamic> _decodeMap(
    Map<String, ArchiveFile> entries,
    String entryName,
  ) {
    final entry = entries[entryName];
    if (entry == null) {
      throw BackupValidationException(
        'الملف $entryName غير موجود داخل النسخة.',
      );
    }
    try {
      final content = entry.content as List<int>;
      final decoded = jsonDecode(utf8.decode(content));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected JSON object.');
      }
      return decoded;
    } catch (error) {
      throw BackupValidationException('تعذر قراءة $entryName: $error');
    }
  }

  void _validateManifest(
    Map<String, dynamic> manifest,
    Map<String, ArchiveFile> entries,
  ) {
    final version = manifest['formatVersion'];
    if (version != formatVersion) {
      throw BackupValidationException(
        'إصدار النسخة غير مدعوم: $version. الإصدار الحالي هو $formatVersion.',
      );
    }
    final files = manifest['files'];
    if (files is! List) {
      throw const BackupValidationException(
        'قائمة التحقق داخل manifest غير صالحة.',
      );
    }
    for (final value in files) {
      if (value is! Map) {
        throw const BackupValidationException('عنصر checksum غير صالح.');
      }
      final name = value['name'];
      final expectedHash = value['sha256'];
      final expectedSize = value['size'];
      final entry = name is String ? entries[name] : null;
      final isAllowedPath =
          name == dataEntryName ||
          (name is String &&
              name.startsWith('images/') &&
              !name.contains('..'));
      if (name is! String ||
          expectedHash is! String ||
          expectedSize is! int ||
          entry == null ||
          !isAllowedPath ||
          entry.size != expectedSize) {
        throw const BackupValidationException(
          'النسخة ناقصة أو تحتوي على مسار ملف غير صالح.',
        );
      }
      final actualHash = sha256.convert(entry.content as List<int>).toString();
      if (actualHash != expectedHash) {
        throw BackupValidationException('فشل التحقق من سلامة الملف $name.');
      }
    }
  }

  void _validateData(Map<String, dynamic> data) {
    final schemaVersion = data['schemaVersion'];
    if (schemaVersion is! int ||
        schemaVersion > SchemaMigrationService.currentSchemaVersion) {
      throw BackupValidationException(
        'إصدار مخطط البيانات غير مدعوم: $schemaVersion.',
      );
    }
    for (final key in const [
      'labs',
      'devices',
      'logs',
      'photos',
      'phone_records',
    ]) {
      if (data[key] is! List) {
        throw BackupValidationException('قسم $key مفقود أو غير صالح.');
      }
    }
  }

  Map<String, dynamic> _fileManifest(String name, List<int> bytes) {
    return {
      'name': name,
      'size': bytes.length,
      'sha256': sha256.convert(bytes).toString(),
    };
  }

  List<Map<String, dynamic>> _listOfMaps(dynamic value) {
    if (value is! List) return const [];
    return value
        .whereType<Map>()
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  String _string(Map<String, dynamic> value, String key) {
    final field = value[key];
    if (field is! String) {
      throw BackupValidationException('الحقل $key غير صالح.');
    }
    return field;
  }

  int _int(Map<String, dynamic> value, String key) {
    final field = value[key];
    if (field is! num) {
      throw BackupValidationException('الحقل $key غير صالح.');
    }
    return field.toInt();
  }

  double _double(Map<String, dynamic> value, String key) {
    final field = value[key];
    if (field is! num) {
      throw BackupValidationException('الحقل $key غير صالح.');
    }
    return field.toDouble();
  }

  DateTime _date(Map<String, dynamic> value, String key) {
    final field = _string(value, key);
    try {
      return DateTime.parse(field);
    } catch (error) {
      throw BackupValidationException('التاريخ $key غير صالح: $error');
    }
  }

  String _safeBasename(String path) {
    final normalized = path.replaceAll('\\', '/');
    final basename = normalized.split('/').last;
    return basename.isEmpty ? 'image.bin' : basename.replaceAll('..', '_');
  }
}

class BackupPreview {
  final int labCount;
  final int deviceCount;
  final int logCount;
  final int photoCount;
  final int phoneRecordCount;
  final int imageCount;
  final int schemaVersion;

  const BackupPreview({
    required this.labCount,
    required this.deviceCount,
    required this.logCount,
    required this.photoCount,
    required this.phoneRecordCount,
    required this.imageCount,
    required this.schemaVersion,
  });
}

class BackupImportResult {
  final String recoveryBackupPath;
  final NotificationRescheduleResult notificationResult;

  const BackupImportResult({
    required this.recoveryBackupPath,
    required this.notificationResult,
  });

  bool get isSuccess => notificationResult.isSuccess;

  String get userMessage =>
      'تم استيراد البيانات. ${notificationResult.userMessage}';
}

class BackupValidationException implements Exception {
  final String message;

  const BackupValidationException(this.message);

  @override
  String toString() => message;
}

class _ValidatedBackup {
  final Map<String, ArchiveFile> entries;
  final Map<String, dynamic> manifest;
  final Map<String, dynamic> data;

  const _ValidatedBackup({
    required this.entries,
    required this.manifest,
    required this.data,
  });
}

class _PreparedImport {
  final List<Lab> labs;
  final List<Device> devices;
  final List<MaintenanceLog> logs;
  final List<PhotoRecord> photos;
  final List<PhoneRecord> phoneRecords;

  const _PreparedImport({
    required this.labs,
    required this.devices,
    required this.logs,
    required this.photos,
    required this.phoneRecords,
  });
}
