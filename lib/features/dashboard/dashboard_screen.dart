import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:file_picker/file_picker.dart';

import '../lab/presentation/labs_screen.dart';
import '../lab/data/lab_repository.dart';
import 'analytics_screen.dart';
import '../../core/theme/glassmorphism.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/backup_service.dart';
import "../phone_directory/presentation/phone_directory_screen.dart";
import '../phone_directory/data/phone_directory_repository.dart';
import '../../core/providers/db_provider.dart';
import '../../core/widgets/global_footer.dart';
import '../device/data/device_repository.dart';
import '../photo/data/photo_repository.dart';
import '../maintenance/data/maintenance_repository.dart';
import 'maintenance_alerts_card.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  bool _isRestoring = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _requestNotificationPermissions();
    });
  }

  Future<void> _requestNotificationPermissions() async {
    try {
      final result = await NotificationService().requestPermissions();
      if (!mounted || result.isFullyGranted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.userMessage),
          duration: const Duration(seconds: 8),
          action: SnackBarAction(
            label: 'الإعدادات',
            onPressed: () {
              openAppSettings();
            },
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تعذر تهيئة صلاحيات الإشعارات: $error')),
      );
    }
  }

  Future<bool?> _confirmBackupImport(
    BuildContext context,
    BackupPreview preview,
  ) {
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('معاينة النسخة الاحتياطية'),
        content: Text(
          'ستستبدل هذه النسخة البيانات الحالية بعد أخذ نسخة استرجاع تلقائية.\\n\\n'
          'المختبرات: ${preview.labCount}\\n'
          'الأجهزة: ${preview.deviceCount}\\n'
          'سجلات الصيانة: ${preview.logCount}\\n'
          'الصور: ${preview.photoCount} (${preview.imageCount} داخل الملف)\\n'
          'سجلات دليل الهاتف: ${preview.phoneRecordCount}\\n'
          'إصدار المخطط: ${preview.schemaVersion}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('استبدال البيانات'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('لوحة التحكم - إدارة المختبرات'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.upload_file),
            tooltip: 'تصدير البيانات',
            onPressed: () async {
              try {
                final isar = ref.read(isarProvider);
                await BackupService(isar).exportData();
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text('خطأ في التصدير: $e')));
                }
              }
            },
          ),
          _isRestoring
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.0),
                  child: Center(
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                )
              : IconButton(
                  icon: const Icon(Icons.download),
                  tooltip: 'استعادة البيانات',
                  onPressed: () async {
                    try {
                      final result = await FilePicker.platform.pickFiles(
                        type: FileType.custom,
                        allowedExtensions: ['zip'],
                      );
                      if (result != null && result.files.single.path != null) {
                        final isar = ref.read(isarProvider);
                        final backupService = BackupService(isar);
                        final backupPath = result.files.single.path!;
                        final preview = await backupService.inspectBackup(
                          backupPath,
                        );
                        if (!context.mounted) return;

                        final confirmed = await _confirmBackupImport(
                          context,
                          preview,
                        );
                        if (confirmed != true || !context.mounted) return;

                        setState(() {
                          _isRestoring = true;
                        });
                        final importResult = await backupService.importData(
                          backupPath,
                        );

                        ref.invalidate(labsProvider);
                        ref.invalidate(analyticsProvider);
                        ref.invalidate(phoneRecordsProvider);
                        ref.invalidate(labRepositoryProvider);
                        ref.invalidate(deviceRepositoryProvider);
                        ref.invalidate(photoRepositoryProvider);
                        ref.invalidate(maintenanceRepositoryProvider);
                        ref.invalidate(refreshProvider);

                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(importResult.userMessage)),
                          );
                        }
                      }
                    } catch (e) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('خطأ في الاستعادة: $e')),
                        );
                      }
                    } finally {
                      if (mounted) {
                        setState(() {
                          _isRestoring = false;
                        });
                      }
                    }
                  },
                ),
        ],
      ),
      bottomNavigationBar: const GlobalFooter(),
      body: Container(
        decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const MaintenanceAlertsCard(),
            const SizedBox(height: 16),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  _buildGridItem(
                    context,
                    title: 'المختبرات والأجهزة',
                    icon: Icons.science,
                    color: Theme.of(context).colorScheme.primary,
                    screen: const LabsScreen(),
                  ),
                  _buildGridItem(
                    context,
                    title: 'الإحصائيات',
                    icon: Icons.analytics,
                    color: Theme.of(context).colorScheme.primary,
                    screen: const AnalyticsScreen(),
                  ),
                  _buildGridItem(
                    context,
                    title: 'دليل الهواتف',
                    icon: Icons.contact_phone_rounded,
                    color: Theme.of(context).colorScheme.primary,
                    screen: const PhoneDirectoryScreen(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridItem(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required Widget screen,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => screen),
        );
      },
      child: GlassMorphism(
        color: color.withValues(alpha: 0.5),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Colors.white),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
