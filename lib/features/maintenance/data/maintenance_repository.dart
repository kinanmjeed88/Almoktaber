import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';

import 'package:isar/isar.dart';

import '../../../core/models/maintenance_log.dart';
import '../../../core/models/photo_record.dart';
import '../../../core/models/device.dart';
import '../../../core/providers/db_provider.dart';
import '../../../core/services/notification_service.dart';

final maintenanceRepositoryProvider = Provider<MaintenanceRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return MaintenanceRepository(isar);
});

final maintenanceLogsByDeviceProvider = FutureProvider.family<List<MaintenanceLog>, int>((ref, deviceId) async {
  final repository = ref.watch(maintenanceRepositoryProvider);
  return repository.getLogsByDeviceId(deviceId);
});

class MaintenanceRepository {
  final Isar isar;

  MaintenanceRepository(this.isar);

  Future<NotificationScheduleResult> saveFullMaintenance(
    MaintenanceLog log,
    Device device, {
    PhotoRecord? photo,
  }) async {
    await isar.writeTxn(() async {
      await isar.maintenanceLogs.put(log);
      await isar.devices.put(device);
      log.device.value = device;
      await log.device.save();
      if (photo != null) {
        await isar.photoRecords.put(photo);
        photo.maintenanceLog.value = log;
        await photo.maintenanceLog.save();
      }
    });

    return NotificationService().scheduleMaintenanceNotification(
      id: device.id,
      title: 'تذكير بصيانة: ${device.name}',
      body: 'حان موعد الصيانة الدورية للجهاز.',
      scheduledDate: device.nextMaintenanceDate,
    );
  }

  Future<void> addLog(MaintenanceLog log, Device device) async {
    await isar.writeTxn(() async {
      await isar.maintenanceLogs.put(log);
      log.device.value = device;
      await log.device.save();
    });
  }

  Future<void> updateLog(MaintenanceLog log) async {
    await isar.writeTxn(() async {
      await isar.maintenanceLogs.put(log);
      await log.device.save();
    });
  }

  Future<void> deleteLog(int id) async {
    await isar.writeTxn(() async {
      final photos = await isar.photoRecords.filter().maintenanceLog((q) => q.idEqualTo(id)).findAll();
      for (var photo in photos) {
        if (File(photo.imagePath).existsSync()) {
          File(photo.imagePath).deleteSync();
        }
      }
      if (photos.isNotEmpty) {
        await isar.photoRecords.deleteAll(photos.map((e) => e.id).toList());
      }
      await isar.maintenanceLogs.delete(id);
    });
  }

  Future<List<MaintenanceLog>> getLogsByDeviceId(int deviceId) async {
    return await isar.maintenanceLogs.filter().device((q) => q.idEqualTo(deviceId)).sortByMaintenanceDateDesc().findAll();
  }
}
