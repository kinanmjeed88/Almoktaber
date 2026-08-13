import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';

import 'package:isar/isar.dart';

import '../../../core/models/lab.dart';
import '../../../core/models/device.dart';
import '../../../core/models/maintenance_log.dart';
import '../../../core/models/phone_record.dart';
import '../../../core/models/photo_record.dart';
import '../../../core/models/notification_sync_record.dart';
import '../../../core/providers/db_provider.dart';
import '../../../core/services/app_logger.dart';
import '../../../core/services/notification_service.dart';

final labRepositoryProvider = Provider<LabRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return LabRepository(isar);
});

final labsProvider = FutureProvider<List<Lab>>((ref) async {
  final repository = ref.watch(labRepositoryProvider);
  return repository.getAllLabs();
});

class LabRepository {
  final Isar isar;

  LabRepository(this.isar);

  Future<void> addLab(Lab lab) async {
    await isar.writeTxn(() async {
      await isar.labs.put(lab);
    });
  }

  Future<void> updateLab(Lab lab) async {
    await isar.writeTxn(() async {
      await isar.labs.put(lab);

      final devices = await isar.devices
          .filter()
          .lab((q) => q.idEqualTo(lab.id))
          .findAll();
      for (var device in devices) {
        if (device.phoneNumber.isNotEmpty) {
          var existingRecord = await isar.phoneRecords
              .filter()
              .phoneNumberEqualTo(device.phoneNumber)
              .findFirst();
          if (existingRecord != null) {
            existingRecord.labName = lab.name;
            existingRecord.province = lab.location;
            await isar.phoneRecords.put(existingRecord);
          } else {
            final newRecord = PhoneRecord(
              labName: lab.name,
              phoneNumber: device.phoneNumber,
              province: lab.location,
            );
            await isar.phoneRecords.put(newRecord);
          }
        }
      }
    });
  }

  Future<void> deleteLab(int id) async {
    final deviceIds = <int>[];
    final imagePaths = <String>[];
    var labWasDeleted = false;

    await isar.writeTxn(() async {
      final lab = await isar.labs.get(id);
      if (lab == null) return;

      final devices = await isar.devices
          .filter()
          .lab((query) => query.idEqualTo(id))
          .findAll();
      deviceIds.addAll(devices.map((device) => device.id));

      for (final device in devices) {
        final photos = await isar.photoRecords
            .filter()
            .device((query) => query.idEqualTo(device.id))
            .findAll();
        imagePaths.addAll(photos.map((photo) => photo.imagePath));
        if (photos.isNotEmpty) {
          await isar.photoRecords.deleteAll(
            photos.map((photo) => photo.id).toList(),
          );
        }

        final logs = await isar.maintenanceLogs
            .filter()
            .device((query) => query.idEqualTo(device.id))
            .findAll();
        if (logs.isNotEmpty) {
          await isar.maintenanceLogs.deleteAll(
            logs.map((log) => log.id).toList(),
          );
        }

        final syncRecord = await isar.notificationSyncRecords
            .filter()
            .deviceIdEqualTo(device.id)
            .findFirst();
        if (syncRecord != null) {
          await isar.notificationSyncRecords.delete(syncRecord.id);
        }

        final devicePhoneRecords = await isar.phoneRecords
            .filter()
            .deviceIdEqualTo(device.id)
            .findAll();
        for (final phoneRecord in devicePhoneRecords) {
          if (phoneRecord.source == 'device') {
            await isar.phoneRecords.delete(phoneRecord.id);
          } else {
            phoneRecord.orphaned = true;
            phoneRecord.deviceId = null;
            phoneRecord.labId = null;
            await isar.phoneRecords.put(phoneRecord);
          }
        }
      }

      if (deviceIds.isNotEmpty) {
        await isar.devices.deleteAll(deviceIds);
      }
      await isar.labs.delete(id);
      labWasDeleted = true;
    });

    if (!labWasDeleted) return;

    for (final deviceId in deviceIds) {
      try {
        await NotificationService().cancelDeviceNotifications(deviceId);
      } catch (error, stackTrace) {
        appLogger.warning(
          'Unable to cancel notifications after lab deletion',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }

    for (final imagePath in imagePaths) {
      try {
        final file = File(imagePath);
        if (await file.exists()) {
          await file.delete();
        }
      } catch (error, stackTrace) {
        appLogger.warning(
          'Unable to delete lab asset after database commit',
          error: error,
          stackTrace: stackTrace,
        );
      }
    }
  }

  Future<List<Lab>> getAllLabs() async {
    return await isar.labs.where().findAll();
  }

  Future<Lab?> getLabById(int id) async {
    return await isar.labs.get(id);
  }

  Future<void> clearAll() async {
    await isar.writeTxn(() async {
      await isar.labs.clear();
    });
  }

  Future<void> putAll(List<Lab> labs) async {
    await isar.writeTxn(() async {
      await isar.labs.putAll(labs);
    });
  }
}
