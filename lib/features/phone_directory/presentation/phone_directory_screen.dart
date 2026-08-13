import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/models/phone_record.dart';
import '../../../core/theme/glassmorphism.dart';
import '../../../core/widgets/global_footer.dart';
import '../data/phone_directory_repository.dart';

final phoneSearchQueryProvider = StateProvider<String>((ref) => '');

class PhoneDirectoryScreen extends ConsumerStatefulWidget {
  const PhoneDirectoryScreen({super.key});

  @override
  ConsumerState<PhoneDirectoryScreen> createState() =>
      _PhoneDirectoryScreenState();
}

class _PhoneDirectoryScreenState extends ConsumerState<PhoneDirectoryScreen> {
  int _sortColumnIndex = 0;
  bool _isAscending = true;

  void _onSort(int columnIndex, bool ascending) {
    setState(() {
      _sortColumnIndex = columnIndex;
      _isAscending = ascending;
    });
  }

  void _refresh() {
    ref.read(phoneDirectoryRefreshProvider.notifier).state++;
  }

  @override
  Widget build(BuildContext context) {
    final phoneRecordsAsync = ref.watch(phoneRecordsProvider);
    final conflictsAsync = ref.watch(phoneDirectoryConflictsProvider);
    final searchQuery = ref.watch(phoneSearchQueryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('دليل الهواتف'), centerTitle: true),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Theme.of(context).colorScheme.surface,
              Theme.of(context).colorScheme.surface.withValues(alpha: 0.8),
            ],
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: GlassMorphism(
                child: TextField(
                  onChanged: (value) =>
                      ref.read(phoneSearchQueryProvider.notifier).state = value,
                  decoration: InputDecoration(
                    hintText: 'البحث عن جهة، هاتف أو محافظة...',
                    prefixIcon: Icon(
                      Icons.search,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    hintStyle: TextStyle(
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.5),
                    ),
                  ),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
              ),
            ),
            conflictsAsync.when(
              data: (report) => report.hasConflicts
                  ? _ConflictBanner(report: report)
                  : const SizedBox.shrink(),
              loading: () => const SizedBox.shrink(),
              error: (_, _) => const SizedBox.shrink(),
            ),
            Expanded(
              child: phoneRecordsAsync.when(
                data: (records) {
                  final query = searchQuery.trim().toLowerCase();
                  final filteredRecords = records.where((record) {
                    if (query.isEmpty) return true;
                    return record.labName.toLowerCase().contains(query) ||
                        record.phoneNumber.toLowerCase().contains(query) ||
                        record.province.toLowerCase().contains(query) ||
                        record.source.toLowerCase().contains(query);
                  }).toList();

                  filteredRecords.sort((a, b) {
                    final comparison = switch (_sortColumnIndex) {
                      1 => a.labName.compareTo(b.labName),
                      2 => a.phoneNumber.compareTo(b.phoneNumber),
                      3 => a.province.compareTo(b.province),
                      4 => a.source.compareTo(b.source),
                      _ => a.id.compareTo(b.id),
                    };
                    return _isAscending ? comparison : -comparison;
                  });

                  if (filteredRecords.isEmpty) {
                    return const Center(
                      child: Text(
                        'لا توجد سجلات مطابقة',
                        style: TextStyle(fontSize: 18),
                      ),
                    );
                  }

                  return SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        sortColumnIndex: _sortColumnIndex,
                        sortAscending: _isAscending,
                        columns: [
                          DataColumn(
                            label: const Text('التسلسل'),
                            onSort: _onSort,
                          ),
                          DataColumn(
                            label: const Text('اسم المختبر/الجهة'),
                            onSort: _onSort,
                          ),
                          DataColumn(
                            label: const Text('رقم الهاتف'),
                            onSort: _onSort,
                          ),
                          DataColumn(
                            label: const Text('المحافظة'),
                            onSort: _onSort,
                          ),
                          DataColumn(
                            label: const Text('المصدر'),
                            onSort: _onSort,
                          ),
                          const DataColumn(label: Text('الحالة')),
                          const DataColumn(label: Text('إجراءات')),
                        ],
                        rows: filteredRecords.asMap().entries.map((entry) {
                          final index = entry.key;
                          final record = entry.value;
                          final isManual = record.source == 'manual';
                          return DataRow(
                            color: record.orphaned
                                ? WidgetStatePropertyAll(
                                    Colors.orange.withValues(alpha: 0.12),
                                  )
                                : null,
                            cells: [
                              DataCell(Text('${index + 1}')),
                              DataCell(Text(record.labName)),
                              DataCell(
                                InkWell(
                                  onTap: () {
                                    Clipboard.setData(
                                      ClipboardData(text: record.phoneNumber),
                                    );
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('تم نسخ رقم الهاتف'),
                                      ),
                                    );
                                  },
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        record.phoneNumber,
                                        style: const TextStyle(
                                          color: Colors.blue,
                                          decoration: TextDecoration.underline,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.copy,
                                        size: 16,
                                        color: Colors.blue,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              DataCell(Text(record.province)),
                              DataCell(Text(isManual ? 'يدوي' : 'من جهاز')),
                              DataCell(
                                Text(
                                  record.orphaned ? 'يتيم' : 'نشط',
                                  style: TextStyle(
                                    color: record.orphaned
                                        ? Colors.orange
                                        : Colors.green,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              DataCell(
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      tooltip: isManual
                                          ? 'تعديل السجل'
                                          : 'السجل مرتبط بجهاز',
                                      onPressed: isManual
                                          ? () => _showRecordDialog(record)
                                          : null,
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete_outline),
                                      tooltip: isManual
                                          ? 'حذف السجل'
                                          : 'السجل مرتبط بجهاز',
                                      onPressed: isManual
                                          ? () => _confirmDelete(record)
                                          : null,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => Center(child: Text('خطأ: $error')),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const GlobalFooter(),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showRecordDialog(null),
        tooltip: 'إضافة جهة جديدة',
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _showRecordDialog(PhoneRecord? record) async {
    final nameController = TextEditingController(text: record?.labName ?? '');
    final phoneController = TextEditingController(
      text: record?.phoneNumber ?? '',
    );
    final provinceController = TextEditingController(
      text: record?.province ?? '',
    );
    final isEditing = record != null;

    try {
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(isEditing ? 'تعديل سجل يدوي' : 'إضافة جهة جديدة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                autofocus: true,
                controller: nameController,
                decoration: const InputDecoration(labelText: 'الاسم/الجهة'),
              ),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: 'رقم الهاتف'),
                keyboardType: TextInputType.phone,
              ),
              TextField(
                controller: provinceController,
                decoration: const InputDecoration(labelText: 'المحافظة'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  final repository = ref.read(phoneDirectoryRepositoryProvider);
                  if (isEditing) {
                    await repository.updateManualRecord(
                      id: record.id,
                      labName: nameController.text,
                      phoneNumber: phoneController.text,
                      province: provinceController.text,
                    );
                  } else {
                    await repository.createManualRecord(
                      labName: nameController.text,
                      phoneNumber: phoneController.text,
                      province: provinceController.text,
                    );
                  }
                  if (!dialogContext.mounted) return;
                  Navigator.pop(dialogContext);
                  _refresh();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        isEditing ? 'تم تعديل السجل' : 'تمت إضافة السجل',
                      ),
                    ),
                  );
                } catch (error) {
                  if (!dialogContext.mounted) return;
                  ScaffoldMessenger.of(
                    dialogContext,
                  ).showSnackBar(SnackBar(content: Text('$error')));
                }
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      );
    } finally {
      nameController.dispose();
      phoneController.dispose();
      provinceController.dispose();
    }
  }

  Future<void> _confirmDelete(PhoneRecord record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف سجل الهاتف'),
        content: Text('هل تريد حذف سجل ${record.labName}؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await ref.read(phoneDirectoryRepositoryProvider).deleteRecord(record.id);
      _refresh();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('تم حذف السجل')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    }
  }
}

class _ConflictBanner extends StatelessWidget {
  final PhoneDirectoryConflictReport report;

  const _ConflictBanner({required this.report});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Card(
        color: Colors.orange.withValues(alpha: 0.14),
        child: ListTile(
          leading: const Icon(Icons.warning_amber, color: Colors.orange),
          title: const Text('توجد سجلات تحتاج إلى مراجعة'),
          subtitle: Text(
            '${report.orphanedRecords.length} سجل يتيم و${report.duplicateGroups.length} مجموعة تعارض.',
          ),
        ),
      ),
    );
  }
}
