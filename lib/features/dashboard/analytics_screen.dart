import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/lab.dart';
import '../../core/models/device.dart';
import '../../core/models/maintenance_log.dart';
import '../../core/providers/db_provider.dart';
import '../../core/theme/glassmorphism.dart';
import '../../core/widgets/global_footer.dart';

import 'package:isar/isar.dart';

final analyticsProvider = FutureProvider<Map<String, dynamic>>((ref) async {
  final isar = ref.watch(isarProvider);
  final labs = await isar.labs.where().findAll();
  final devices = await isar.devices.where().findAll();
  final totalLogs = await isar.maintenanceLogs.count();

  final totalLabs = labs.length;
  final totalDevices = devices.length;

  double totalMaterialCost = 0;
  int totalTestsCount = 0;

  Map<String, Map<String, int>> geoDistribution = {}; // Location -> {labs: count, devices: count}
  Map<String, int> deviceTypes = {};

  for (var lab in labs) {
    geoDistribution[lab.location] = {'labs': (geoDistribution[lab.location]?['labs'] ?? 0) + 1, 'devices': 0};
  }

  for (var device in devices) {
    totalMaterialCost += device.materialCost;
    totalTestsCount += device.testsCount;

    final dName = device.name.trim();
    deviceTypes[dName] = (deviceTypes[dName] ?? 0) + 1;

    if (device.lab.value != null) {
      final loc = device.lab.value!.location;
      if (geoDistribution.containsKey(loc)) {
        geoDistribution[loc]!['devices'] = (geoDistribution[loc]!['devices'] ?? 0) + 1;
      }
    }
  }

  return {
    'totalLabs': totalLabs,
    'totalDevices': totalDevices,
    'totalLogs': totalLogs,
    'totalMaterialCost': totalMaterialCost,
    'totalTestsCount': totalTestsCount,
    'geoDistribution': geoDistribution,
    'deviceTypes': deviceTypes,
  };
});

class AnalyticsScreen extends ConsumerWidget {
  const AnalyticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final analyticsAsync = ref.watch(analyticsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('إحصائيات النظام'),
        centerTitle: true,
      ),
      bottomNavigationBar: const GlobalFooter(),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Theme.of(context).colorScheme.surface, Theme.of(context).colorScheme.surface.withValues(alpha: 0.8)],
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: analyticsAsync.when(
          data: (data) {
            final geoDist = data['geoDistribution'] as Map<String, Map<String, int>>;
            final devTypes = data['deviceTypes'] as Map<String, int>;
            final totalDevices = data['totalDevices'] as int;

            return SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    children: [
                      _buildStatCard(context, 'إجمالي المختبرات', (data['totalLabs'] as int).toString(), Icons.business),
                      _buildStatCard(context, 'إجمالي الأجهزة', totalDevices.toString(), Icons.devices),
                      _buildStatCard(context, 'سجلات الصيانة', (data['totalLogs'] as int).toString(), Icons.build),
                      _buildStatCard(context, 'إجمالي الفحوصات', (data['totalTestsCount'] as int).toString(), Icons.fact_check),
                      _buildStatCard(context, 'سعر المواد', (data['totalMaterialCost'] as double).toStringAsFixed(2), Icons.attach_money),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text('التوزيع الجغرافي', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: GlassMorphism(
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('المحافظة')),
                          DataColumn(label: Text('المختبرات')),
                          DataColumn(label: Text('الأجهزة')),
                          DataColumn(label: Text('النسبة')),
                        ],
                        rows: geoDist.entries.map((e) {
                          final labsCount = e.value['labs'] ?? 0;
                          final devCount = e.value['devices'] ?? 0;
                          final percent = totalDevices > 0 ? (devCount / totalDevices * 100).toStringAsFixed(1) : '0.0';
                          return DataRow(cells: [
                            DataCell(Text(e.key)),
                            DataCell(Text(labsCount.toString())),
                            DataCell(Text(devCount.toString())),
                            DataCell(Text('%$percent')),
                          ]);
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('أسماء الأجهزة', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: GlassMorphism(
                      child: DataTable(
                        columns: const [
                          DataColumn(label: Text('اسم الجهاز')),
                          DataColumn(label: Text('العدد الكلي')),
                        ],
                        rows: devTypes.entries.map((e) {
                          return DataRow(cells: [
                            DataCell(Text(e.key)),
                            DataCell(Text(e.value.toString())),
                          ]);
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => Center(child: Text('خطأ في تحميل الإحصائيات: $e', style: const TextStyle(color: Colors.red))),
        ),
      ),
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon) {
    return GlassMorphism(
      color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 40, color: Colors.white),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 5),
          Text(
            value.toString(),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
