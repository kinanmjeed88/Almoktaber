import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../core/models/device.dart';
import '../../../core/providers/db_provider.dart';

final maintenanceAlertsProvider = FutureProvider.autoDispose<List<Device>>((ref) async {
  final isar = ref.watch(isarProvider);
  final now = DateTime.now();
  final nextWeek = now.add(const Duration(days: 7));

  // Need to use the end of the day for the next week
  final endOfNextWeek = DateTime(nextWeek.year, nextWeek.month, nextWeek.day, 23, 59, 59);

  return await isar.devices
      .filter()
      .nextMaintenanceDateLessThan(endOfNextWeek)
      .findAll();
});
