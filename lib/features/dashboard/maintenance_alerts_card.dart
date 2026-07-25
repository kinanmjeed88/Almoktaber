import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/glassmorphism.dart';
import '../maintenance/providers/maintenance_alerts_provider.dart';
import '../maintenance/presentation/device_maintenance_screen.dart';

class MaintenanceAlertsCard extends ConsumerWidget {
  const MaintenanceAlertsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertsAsyncValue = ref.watch(maintenanceAlertsProvider);

    return alertsAsyncValue.when(
      data: (devices) {
        if (devices.isEmpty) {
          return const SizedBox.shrink(); // Don't show anything if no alerts
        }

        return GlassMorphism(
          color: Theme.of(context).colorScheme.errorContainer.withValues(alpha: 0.8),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Theme.of(context).colorScheme.error),
                    const SizedBox(width: 8),
                    Text(
                      'تنبيهات الصيانة (خلال 7 أيام)',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.onErrorContainer,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 120, // Adjust height as needed
                  child: ListView.builder(
                    itemCount: devices.length,
                    itemBuilder: (context, index) {
                      final device = devices[index];
                      return Card(
                        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
                        child: ListTile(
                          title: Text(device.name),
                          subtitle: Text(
                            'المختبر: ${device.lab.value?.name ?? "غير محدد"}\nالتاريخ: ${device.nextMaintenanceDate.toLocal().toString().split(' ')[0]}',
                          ),
                          trailing: const Icon(Icons.build),
                          onTap: () {
                            if (device.lab.value != null) {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => DeviceMaintenanceScreen(
                                    device: device,
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('خطأ في تحميل التنبيهات: $e')),
    );
  }
}
