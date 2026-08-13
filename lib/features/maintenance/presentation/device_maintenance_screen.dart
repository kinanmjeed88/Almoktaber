import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import "../../photo/presentation/full_screen_image_viewer.dart";

import '../../../core/models/device.dart';
import '../../../core/models/maintenance_log.dart';
import '../../../core/models/photo_record.dart';
import '../../../core/theme/glassmorphism.dart';
import '../data/maintenance_repository.dart';
import '../../device/data/device_repository.dart';
import '../../photo/data/photo_repository.dart';
import '../../../features/dashboard/analytics_screen.dart';
import '../../../core/services/export_service.dart';
import '../../../core/services/maintenance_schedule_policy.dart';
import '../../../core/widgets/global_footer.dart';

final maintenanceSearchQueryProvider = StateProvider.family<String, int>((ref, deviceId) => '');
final maintenanceDateFilterProvider = StateProvider.family<DateTime?, int>((ref, deviceId) => null);

class DeviceMaintenanceScreen extends ConsumerStatefulWidget {
  final Device device;

  const DeviceMaintenanceScreen({super.key, required this.device});

  @override
  ConsumerState<DeviceMaintenanceScreen> createState() => _DeviceMaintenanceScreenState();
}

class _DeviceMaintenanceScreenState extends ConsumerState<DeviceMaintenanceScreen> {
  int? _expandedLogId;

  Future<void> _confirmDeletePhoto(PhotoRecord photo) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف هذه الصورة؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('حذف', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (result == true) {
      await ref.read(photoRepositoryProvider).deletePhoto(photo.id);
      ref.invalidate(photosByDeviceProvider(widget.device.id));
    }
  }

  Future<void> _confirmDeleteLog(MaintenanceLog log) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: const Text('هل أنت متأكد من حذف سجل الصيانة هذا؟'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('إلغاء')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('حذف', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (result == true) {
      await ref.read(maintenanceRepositoryProvider).deleteLog(log.id);
      ref.invalidate(maintenanceLogsByDeviceProvider(widget.device.id));
      ref.invalidate(analyticsProvider);
    }
  }

  void _showAddMaintenanceDialog({MaintenanceLog? log}) {
    final faultController = TextEditingController(text: log?.fault ?? '');
    final solutionController = TextEditingController(text: log?.solution ?? '');
    DateTime selectedDate = log?.maintenanceDate ?? DateTime.now();
    File? selectedImage;
    PhotoRecord? existingPhoto;
    bool isInit = true;
    bool isSaving = false;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) {
          if (isInit && log != null) {
            isInit = false;
            ref.read(photoRepositoryProvider).getPhotosByLogId(log.id).then((photos) {
              if (photos.isNotEmpty && context.mounted) {
                setState(() {
                  existingPhoto = photos.first;
                  selectedImage = File(existingPhoto!.imagePath);
                });
              }
            });
          } else if (isInit) {
             isInit = false;
          }
          return AlertDialog(
          title: Text(log == null ? 'تسجيل صيانة جديدة' : 'تعديل صيانة'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(autofocus: true, controller: faultController, decoration: const InputDecoration(labelText: 'العطل')),
              TextField(controller: solutionController, decoration: const InputDecoration(labelText: 'الحل المتبع')),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('تاريخ الصيانة'),
                subtitle: Text(selectedDate.toLocal().toString().split(' ')[0]),
                trailing: const Icon(Icons.calendar_today),
                onTap: () async {
                  final DateTime? picked = await showDatePicker(
                    context: context,
                    initialDate: selectedDate,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null && picked != selectedDate) {
                    setState(() {
                      selectedDate = picked;
                    });
                  }
                },
              ),
              const SizedBox(height: 12),
              if (selectedImage != null)
                Image.file(selectedImage!, cacheHeight: 300, height: 100, fit: BoxFit.cover),
              TextButton.icon(
                onPressed: () async {
                  final picker = ImagePicker();
                  final pickedFile = await picker.pickImage(source: ImageSource.gallery);
                  if (pickedFile != null) {
                    setState(() {
                      selectedImage = File(pickedFile.path);
                    });
                  }
                },
                icon: const Icon(Icons.image),
                label: const Text('إرفاق صورة (اختياري)'),
              ),
            ],
          ),
        actions: [
          TextButton(
            onPressed: isSaving ? null : () => Navigator.pop(dialogContext),
            child: const Text('إلغاء')
          ),
          ElevatedButton(
            onPressed: isSaving ? null : () async {
              if (faultController.text.isNotEmpty && solutionController.text.isNotEmpty) {
                setState(() => isSaving = true);
                try {
                  MaintenanceLog targetLog;
                  if (log != null) {
                    log.fault = faultController.text;
                    log.solution = solutionController.text;
                    log.maintenanceDate = selectedDate;
                    targetLog = log;
                  } else {
                    targetLog = MaintenanceLog(
                      fault: faultController.text,
                      solution: solutionController.text,
                      maintenanceDate: selectedDate,
                    );
                  }

                  // تحسب سياسة المجال موعد الصيانة التالي بدلاً من تثبيت السياسة داخل الواجهة.
                  final nextDate = const MaintenanceSchedulePolicy()
                      .nextMaintenanceAfter(selectedDate);
                  widget.device.nextMaintenanceDate = nextDate;

                  PhotoRecord? newPhoto;
                  if (selectedImage != null && (existingPhoto == null || selectedImage!.path != existingPhoto!.imagePath)) {
                    if (existingPhoto != null) {
                      await ref.read(photoRepositoryProvider).deletePhoto(existingPhoto!.id);
                    }

                    final directory = await getApplicationDocumentsDirectory();
                    final imageId = const Uuid().v4();
                    final String path = '${directory.path}/$imageId.jpg';
                    final savedImage = await selectedImage!.copy(path);

                    newPhoto = PhotoRecord(
                      imagePath: savedImage.path,
                      note: 'صيانة: ${targetLog.fault}',
                    );
                  }

                  // Execute single-transaction save
                  final notificationResult = await ref
                      .read(maintenanceRepositoryProvider)
                      .saveFullMaintenance(
                        targetLog,
                        widget.device,
                        photo: newPhoto,
                      );
                  if (!notificationResult.isSuccess) {
                    throw StateError(notificationResult.message);
                  }

                  ref.invalidate(maintenanceLogsByDeviceProvider(widget.device.id));
                  ref.invalidate(photosByDeviceProvider(widget.device.id));
                  if (widget.device.lab.value != null) {
                    ref.invalidate(devicesByLabProvider(widget.device.lab.value!.id));
                  }
                  ref.invalidate(analyticsProvider);

                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'تم تسجيل الصيانة بنجاح. ${notificationResult.message}',
                      ),
                    ),
                  );
                } catch (e) {
                  setState(() => isSaving = false);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('حدث خطأ: $e')));
                }
              }
            },
            child: isSaving ? const Text('جارٍ الحفظ...') : const Text('حفظ و إعادة جدولة'),
          ),
        ],
        );
      },
      ),
    );
  }

  Future<void> _showMonthYearPicker(BuildContext context, WidgetRef ref) async {
    final currentDate = ref.read(maintenanceDateFilterProvider(widget.device.id)) ?? DateTime.now();
    int selectedMonth = currentDate.month;
    int selectedYear = currentDate.year;

    final result = await showDialog<DateTime>(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('تصفية حسب التاريخ'),
              content: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  DropdownButton<int>(
                    value: selectedMonth,
                    items: List.generate(12, (index) => DropdownMenuItem(value: index + 1, child: Text((index + 1).toString().padLeft(2, '0')))),
                    onChanged: (value) => setState(() => selectedMonth = value!),
                  ),
                  const SizedBox(width: 16),
                  DropdownButton<int>(
                    value: selectedYear,
                    items: List.generate(100, (index) => DropdownMenuItem(value: 2000 + index, child: Text((2000 + index).toString()))),
                    onChanged: (value) => setState(() => selectedYear = value!),
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('إلغاء')),
                ElevatedButton(onPressed: () => Navigator.pop(context, DateTime(selectedYear, selectedMonth)), child: const Text('تطبيق')),
              ],
            );
          },
        );
      },
    );
    if (result != null) ref.read(maintenanceDateFilterProvider(widget.device.id).notifier).state = result;
  }

  @override
  Widget build(BuildContext context) {
    final logsAsync = ref.watch(maintenanceLogsByDeviceProvider(widget.device.id));
    final photosAsync = ref.watch(photosByDeviceProvider(widget.device.id));
    final searchQuery = ref.watch(maintenanceSearchQueryProvider(widget.device.id));
    final selectedDate = ref.watch(maintenanceDateFilterProvider(widget.device.id));

    return Scaffold(
      appBar: AppBar(
        title: Text('صيانة: ${widget.device.name}'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            tooltip: 'تصدير PDF',
            onPressed: () {
              final logs = logsAsync.valueOrNull ?? [];
              ExportService().exportLogsPdf(widget.device, logs, widget.device.lab.value?.name ?? 'غير محدد');
            },
          ),
          IconButton(
            icon: const Icon(Icons.table_chart),
            tooltip: 'تصدير Excel',
            onPressed: () {
              final logs = logsAsync.valueOrNull ?? [];
              ExportService().exportLogsExcel(widget.device, logs, widget.device.lab.value?.name ?? 'غير محدد');
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Theme.of(context).colorScheme.surface, Theme.of(context).colorScheme.surface.withValues(alpha: 0.8)],
          ),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: GlassMorphism(
                      child: TextField(
                        onChanged: (value) => ref.read(maintenanceSearchQueryProvider(widget.device.id).notifier).state = value,
                        decoration: InputDecoration(
                          hintText: 'البحث عن عطل أو إجراء...',
                          prefixIcon: Icon(Icons.search, color: Theme.of(context).colorScheme.onSurface),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          hintStyle: TextStyle(color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5)),
                        ),
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: Icon(selectedDate != null ? Icons.clear : Icons.calendar_month, color: selectedDate != null ? Colors.red : Theme.of(context).colorScheme.onSurface),
                    tooltip: selectedDate != null ? 'إلغاء التصفية' : 'تصفية حسب التاريخ',
                    onPressed: () {
                      if (selectedDate != null) {
                        ref.read(maintenanceDateFilterProvider(widget.device.id).notifier).state = null;
                      } else {
                        _showMonthYearPicker(context, ref);
                      }
                    },
                  ),
                ],
              ),
            ),
            // Photos Section
            Container(
              height: 150,
              padding: const EdgeInsets.all(8.0),
              child: photosAsync.when(
                data: (photos) {
                  if (photos.isEmpty) return const Center(child: Text('لا توجد صور ملحقة'));
                  return ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: photos.length,
                    itemBuilder: (context, index) {
                      final photo = photos[index];
                      return GestureDetector(
                        onLongPress: () => _confirmDeletePhoto(photo),
                        child: Container(
                          margin: const EdgeInsets.only(left: 8.0),
                          width: 120,
                          child: GlassMorphism(
                            child: Column(
                              children: [
                                Expanded(
                                  child: Image.file(
                                    File(photo.imagePath),
                                    cacheWidth: 360,
                                    fit: BoxFit.cover,
                                    width: double.infinity,
                                  ),
                                ),
                                if (photo.note != null)
                                  Padding(
                                    padding: const EdgeInsets.all(4.0),
                                    child: Text(
                                      photo.note!,
                                      style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurface),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, st) => const Center(child: Text('خطأ في تحميل الصور')),
              ),
            ),
            const Divider(),
            // Logs Section
            Expanded(
              child: logsAsync.when(
                data: (logs) {
                  final filteredLogs = logs.where((log) {
                    final query = searchQuery.toLowerCase();
                    final textMatches = log.fault.toLowerCase().contains(query) || log.solution.toLowerCase().contains(query);
                    final dateMatches = selectedDate == null || (log.maintenanceDate.year == selectedDate.year && log.maintenanceDate.month == selectedDate.month);
                    return textMatches && dateMatches;
                  }).toList();

                  if (filteredLogs.isEmpty) {
                    return const Center(child: Text('لا توجد سجلات صيانة سابقة', style: TextStyle(fontSize: 16)));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredLogs.length,
                    itemBuilder: (context, index) {
                      final log = filteredLogs[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12.0),
                        child: GlassMorphism(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _expandedLogId = _expandedLogId == log.id ? null : log.id;
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Consumer(
                                        builder: (context, ref, _) {
                                          return FutureBuilder<List<PhotoRecord>>(
                                            future: ref.read(photoRepositoryProvider).getPhotosByLogId(log.id),
                                            builder: (context, snapshot) {
                                              if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                                                return GestureDetector(
                                                  onTap: () {
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (context) => FullScreenImageViewer(
                                                          imagePath: snapshot.data!.first.imagePath,
                                                          note: snapshot.data!.first.note,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                  child: Padding(
                                                    padding: const EdgeInsets.only(left: 12.0),
                                                    child: ClipRRect(
                                                      borderRadius: BorderRadius.circular(8),
                                                      // Bolt Performance Optimization:
                                                      // Decode thumbnail image at small resolution to save memory and avoid scroll jank
                                                      child: Image.file(File(snapshot.data!.first.imagePath), cacheWidth: 150, cacheHeight: 150, width: 50, height: 50, fit: BoxFit.cover),
                                                    ),
                                                  ),
                                                );
                                              }
                                              return const SizedBox.shrink();
                                            },
                                          );
                                        },
                                      ),
                                      Expanded(
                                        child: Text(
                                          'العطل: ${log.fault}',
                                          style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onSurface, fontSize: 16),
                                        ),
                                      ),
                                      Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          IconButton(
                                            icon: Icon(Icons.edit, color: Theme.of(context).colorScheme.onSurface),
                                            tooltip: 'تعديل سجل الصيانة',
                                            onPressed: () => _showAddMaintenanceDialog(log: log),
                                          ),
                                          IconButton(
                                            icon: const Icon(Icons.delete, color: Colors.red),
                                            tooltip: 'حذف سجل الصيانة',
                                            onPressed: () => _confirmDeleteLog(log),
                                          ),
                                          Icon(
                                            _expandedLogId == log.id ? Icons.expand_less : Icons.expand_more,
                                            color: Theme.of(context).colorScheme.onSurface,
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  if (_expandedLogId == log.id) ...[
                                    const SizedBox(height: 8),
                                    Text('الحل: ${log.solution}', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                                    const SizedBox(height: 4),
                                    Text('التاريخ: ${log.maintenanceDate.toLocal().toString().split(' ')[0]}', style: TextStyle(color: Theme.of(context).colorScheme.onSurface)),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, st) => Center(child: Text('خطأ: $e')),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: const GlobalFooter(),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [

          FloatingActionButton(
            heroTag: 'add_log',
            onPressed: () => _showAddMaintenanceDialog(),
            tooltip: 'تسجيل صيانة جديدة',
            child: const Icon(Icons.add),
          ),
        ],
      ),

    );
  }
}
