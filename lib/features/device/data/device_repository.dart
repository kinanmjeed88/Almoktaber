import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../core/models/device.dart';
import '../../../core/models/lab.dart';
import '../../../core/models/maintenance_log.dart';
import '../../../core/models/phone_record.dart';
import '../../../core/models/photo_record.dart';
import '../../../core/providers/db_provider.dart';
import '../../../core/services/notification_service.dart';

final deviceRepositoryProvider = Provider<DeviceRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return DeviceRepository(isar);
});

final devicesByLabProvider = FutureProvider.family<List<Device>, int>((ref, labId) async {
  final repository = ref.watch(deviceRepositoryProvider);
  return repository.getDevicesByLabId(labId);
});

class DeviceRepository {
  final Isar isar;

  DeviceRepository(this.isar);

  Future<NotificationScheduleResult> addDevice(Device device, Lab lab) async {
    await _saveDevice(device, lab);
    return _scheduleDevice(device, lab.name);
  }

  Future<NotificationScheduleResult> addDeviceWithPhoto(
    Device device,
    Lab lab,
    PhotoRecord? photo,
  ) async {
    await _saveDevice(device, lab, photo: photo);
    return _scheduleDevice(device, lab.name);
  }

  Future<NotificationScheduleResult> updateDevice(Device device) async {
    await _updateDevice(device);
    return _scheduleDevice(device, device.lab.value?.name ?? '');
  }

  Future<NotificationScheduleResult> updateDeviceWithPhoto(
    Device device,
    PhotoRecord? newPhoto,
    PhotoRecord? existingPhoto,
  ) async {
    await _updateDevice(device, newPhoto: newPhoto, existingPhoto: existingPhoto);
    return _scheduleDevice(device, device.lab.value?.name ?? '');
  }

  Future<void> _saveDevice(
    Device device,
    Lab lab, {
    PhotoRecord? photo,
  }) async {
    await isar.writeTxn(() async {
      await isar.devices.put(device);
      device.lab.value = lab;
      await device.lab.save();
      await _upsertPhoneRecord(device, lab);

      if (photo != null) {
        await isar.photoRecords.put(photo);
        photo.device.value = device;
        await photo.device.save();
      }
    });
  }

  Future<void> _updateDevice(
    Device device, {
    PhotoRecord? newPhoto,
    PhotoRecord? existingPhoto,
  }) async {
    isar.writeTxnSync(() {
      isar.devices.putSync(device);
      device.lab.saveSync();

      final lab = device.lab.value;
      if (lab != null && device.phoneNumber.isNotEmpty) {
        final existingRecord = isar.phoneRecords
            .filter()
            .phoneNumberEqualTo(device.phoneNumber)
            .findFirstSync();
        if (existingRecord != null) {
          existingRecord.labName = lab.name;
          existingRecord.province = lab.location;
          isar.phoneRecords.putSync(existingRecord);
        } else {
          isar.phoneRecords.putSync(
            PhoneRecord(
              labName: lab.name,
              phoneNumber: device.phoneNumber,
              province: lab.location,
            ),
          );
        }
      }

      if (existingPhoto != null) {
        if (File(existingPhoto.imagePath).existsSync()) {
          File(existingPhoto.imagePath).deleteSync();
        }
        isar.photoRecords.deleteSync(existingPhoto.id);
      }

      if (newPhoto != null) {
        isar.photoRecords.putSync(newPhoto);
        newPhoto.device.value = device;
        newPhoto.device.saveSync();
      }
    });
  }

  Future<void> _upsertPhoneRecord(Device device, Lab lab) async {
    if (device.phoneNumber.isEmpty) return;

    final existingRecord = await isar.phoneRecords
        .filter()
        .phoneNumberEqualTo(device.phoneNumber)
        .findFirst();
    if (existingRecord != null) {
      existingRecord.labName = lab.name;
      existingRecord.province = lab.location;
      await isar.phoneRecords.put(existingRecord);
    } else {
      await isar.phoneRecords.put(
        PhoneRecord(
          labName: lab.name,
          phoneNumber: device.phoneNumber,
          province: lab.location,
        ),
      );
    }
  }

  Future<NotificationScheduleResult> _scheduleDevice(
    Device device,
    String labName,
  ) {
    return NotificationService().scheduleMaintenanceNotification(
      id: device.id,
      title: device.name,
      body: 'تذكير: جهاز ${device.name} في مختبر $labName يحتاج إلى صيانة غداً',
      scheduledDate: device.nextMaintenanceDate,
    );
  }

  Future<void> deleteDevice(int id) async {
    await isar.writeTxn(() async {
      final device = await isar.devices.get(id);
      if (device != null) {
        final photos = await isar.photoRecords
            .filter()
            .device((q) => q.idEqualTo(id))
            .findAll();
        for (final photo in photos) {
          if (File(photo.imagePath).existsSync()) {
            File(photo.imagePath).deleteSync();
          }
        }
        if (photos.isNotEmpty) {
          await isar.photoRecords.deleteAll(photos.map((e) => e.id).toList());
        }

        final logs = await isar.maintenanceLogs
            .filter()
            .device((q) => q.idEqualTo(id))
            .findAll();
        if (logs.isNotEmpty) {
          await isar.maintenanceLogs.deleteAll(logs.map((e) => e.id).toList());
        }

        await isar.devices.delete(id);
      }
    });
    await NotificationService().cancelDeviceNotifications(id);
  }

  Future<List<Device>> getDevicesByLabId(int labId) async {
    final lab = await isar.labs.get(labId);
    if (lab == null) return [];

    return isar.devices.filter().lab((q) => q.idEqualTo(labId)).findAll();
  }

  Future<Device?> getDeviceById(int id) async {
    return isar.devices.get(id);
  }
}
