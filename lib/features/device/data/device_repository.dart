import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';

import '../../../core/models/device.dart';
import '../../../core/models/lab.dart';
import '../../../core/models/maintenance_log.dart';
import '../../../core/models/notification_sync_record.dart';
import '../../../core/models/phone_record.dart';
import '../../../core/models/photo_record.dart';
import '../../../core/providers/db_provider.dart';
import '../../../core/services/notification_service.dart';

final deviceRepositoryProvider = Provider<DeviceRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return DeviceRepository(isar);
});

final devicesByLabProvider = FutureProvider.family<List<Device>, int>((
  ref,
  labId,
) async {
  final repository = ref.watch(deviceRepositoryProvider);
  return repository.getDevicesByLabId(labId);
});

final notificationSyncByDeviceProvider =
    FutureProvider.family<NotificationSyncRecord?, int>((ref, deviceId) async {
      final repository = ref.watch(deviceRepositoryProvider);
      return repository.getNotificationSyncRecord(deviceId);
    });

class DeviceSaveResult {
  final bool dataSaved;
  final NotificationScheduleResult notification;

  const DeviceSaveResult({required this.dataSaved, required this.notification});

  bool get isSuccess => dataSaved && notification.isSuccess;

  String get userMessage {
    if (!dataSaved) {
      return 'تعذر حفظ بيانات الجهاز.';
    }
    if (notification.isSuccess) {
      return 'تم حفظ بيانات الجهاز وجدولة إشعار الصيانة.';
    }
    return 'تم حفظ بيانات الجهاز، لكن تعذرت جدولة إشعار الصيانة. يمكنك إعادة المحاولة لاحقاً.';
  }
}

class DeviceRepository {
  final Isar isar;

  DeviceRepository(this.isar);

  Future<DeviceSaveResult> addDevice(Device device, Lab lab) async {
    await _saveDevice(device, lab);
    final notification = await _scheduleDevice(device, lab.name);
    return DeviceSaveResult(dataSaved: true, notification: notification);
  }

  Future<DeviceSaveResult> addDeviceWithPhoto(
    Device device,
    Lab lab,
    PhotoRecord? photo,
  ) async {
    await _saveDevice(device, lab, photo: photo);
    final notification = await _scheduleDevice(device, lab.name);
    return DeviceSaveResult(dataSaved: true, notification: notification);
  }

  Future<DeviceSaveResult> updateDevice(Device device) async {
    await _updateDevice(device);
    await device.lab.load();
    final notification = await _scheduleDevice(
      device,
      device.lab.value?.name ?? '',
    );
    return DeviceSaveResult(dataSaved: true, notification: notification);
  }

  Future<DeviceSaveResult> updateDeviceWithPhoto(
    Device device,
    PhotoRecord? newPhoto,
    PhotoRecord? existingPhoto,
  ) async {
    await _updateDevice(
      device,
      newPhoto: newPhoto,
      existingPhoto: existingPhoto,
    );
    await device.lab.load();
    final notification = await _scheduleDevice(
      device,
      device.lab.value?.name ?? '',
    );
    return DeviceSaveResult(dataSaved: true, notification: notification);
  }

  Future<void> _saveDevice(Device device, Lab lab, {PhotoRecord? photo}) async {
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
    final obsoletePhotoPath = existingPhoto?.imagePath;

    await isar.writeTxn(() async {
      await isar.devices.put(device);
      await device.lab.save();

      final lab = device.lab.value;
      if (lab != null) {
        await _upsertPhoneRecord(device, lab);
      }

      if (existingPhoto != null) {
        await isar.photoRecords.delete(existingPhoto.id);
      }

      if (newPhoto != null) {
        await isar.photoRecords.put(newPhoto);
        newPhoto.device.value = device;
        await newPhoto.device.save();
      }
    });

    if (obsoletePhotoPath != null && newPhoto != null) {
      await _deleteFileIfPresent(obsoletePhotoPath);
    }
  }

  Future<void> _upsertPhoneRecord(Device device, Lab lab) async {
    final ownedRecord = await isar.phoneRecords
        .filter()
        .deviceIdEqualTo(device.id)
        .findFirst();

    if (device.phoneNumber.isEmpty) {
      if (ownedRecord != null) {
        ownedRecord.orphaned = true;
        await isar.phoneRecords.put(ownedRecord);
      }
      return;
    }

    final record =
        ownedRecord ??
        PhoneRecord(
          labName: lab.name,
          phoneNumber: device.phoneNumber,
          province: lab.location,
          deviceId: device.id,
          labId: lab.id,
          source: 'device',
          sourceKey: 'device:${device.id}',
        );

    record.labName = lab.name;
    record.phoneNumber = device.phoneNumber;
    record.province = lab.location;
    record.deviceId = device.id;
    record.labId = lab.id;
    record.source = 'device';
    record.sourceKey = 'device:${device.id}';
    record.orphaned = false;
    await isar.phoneRecords.put(record);
  }

  Future<NotificationScheduleResult> _scheduleDevice(
    Device device,
    String labName,
  ) async {
    await _savePendingNotificationSync(device);

    NotificationScheduleResult result;
    try {
      result = await NotificationService().scheduleMaintenanceNotification(
        id: device.id,
        title: device.name,
        body:
            'تذكير: جهاز ${device.name} في مختبر $labName يحتاج إلى صيانة غداً',
        scheduledDate: device.nextMaintenanceDate,
      );
    } catch (error) {
      result = NotificationScheduleResult(
        status: NotificationScheduleStatus.failed,
        message: 'تعذر إنشاء إشعار الصيانة: $error',
      );
    }

    await _updateNotificationSync(device, result);
    return result;
  }

  Future<void> _savePendingNotificationSync(Device device) async {
    await isar.writeTxn(() async {
      final existing = await isar.notificationSyncRecords
          .filter()
          .deviceIdEqualTo(device.id)
          .findFirst();
      final record =
          existing ??
          NotificationSyncRecord(
            deviceId: device.id,
            notificationId: NotificationId.maintenanceForDevice(device.id),
            status: 'pending',
          );
      record.status = 'pending';
      record.lastError = null;
      record.scheduledFor = device.nextMaintenanceDate;
      record.updatedAt = DateTime.now();
      await isar.notificationSyncRecords.put(record);
    });
  }

  Future<void> _updateNotificationSync(
    Device device,
    NotificationScheduleResult result,
  ) async {
    await isar.writeTxn(() async {
      final existing = await isar.notificationSyncRecords
          .filter()
          .deviceIdEqualTo(device.id)
          .findFirst();
      final record =
          existing ??
          NotificationSyncRecord(
            deviceId: device.id,
            notificationId: NotificationId.maintenanceForDevice(device.id),
            status: 'failed',
          );
      record.status = result.isSuccess ? 'scheduled' : 'failed';
      record.lastError = result.isSuccess ? null : result.message;
      record.scheduledFor = device.nextMaintenanceDate;
      record.updatedAt = DateTime.now();
      if (!result.isSuccess) {
        record.retryCount += 1;
      }
      await isar.notificationSyncRecords.put(record);
    });
  }

  Future<NotificationScheduleResult> retryNotificationSync(int deviceId) async {
    final device = await isar.devices.get(deviceId);
    if (device == null) {
      return const NotificationScheduleResult(
        status: NotificationScheduleStatus.failed,
        message: 'تعذر إعادة جدولة الإشعار لأن الجهاز غير موجود.',
      );
    }

    await device.lab.load();
    return _scheduleDevice(device, device.lab.value?.name ?? '');
  }

  Future<NotificationSyncRecord?> getNotificationSyncRecord(int deviceId) {
    return isar.notificationSyncRecords
        .filter()
        .deviceIdEqualTo(deviceId)
        .findFirst();
  }

  Future<List<NotificationSyncRecord>> getFailedNotificationSyncRecords() {
    return isar.notificationSyncRecords
        .filter()
        .statusEqualTo('failed')
        .sortByUpdatedAt()
        .findAll();
  }

  Future<void> deleteDevice(int id) async {
    final photoPaths = <String>[];
    var deviceWasDeleted = false;

    await isar.writeTxn(() async {
      final device = await isar.devices.get(id);
      if (device == null) return;

      final photos = await isar.photoRecords
          .filter()
          .device((q) => q.idEqualTo(id))
          .findAll();
      photoPaths.addAll(photos.map((photo) => photo.imagePath));
      if (photos.isNotEmpty) {
        await isar.photoRecords.deleteAll(
          photos.map((photo) => photo.id).toList(),
        );
      }

      final logs = await isar.maintenanceLogs
          .filter()
          .device((q) => q.idEqualTo(id))
          .findAll();
      if (logs.isNotEmpty) {
        await isar.maintenanceLogs.deleteAll(
          logs.map((log) => log.id).toList(),
        );
      }

      await isar.notificationSyncRecords
          .filter()
          .deviceIdEqualTo(id)
          .deleteAll();
      await isar.devices.delete(id);
      deviceWasDeleted = true;
    });

    if (!deviceWasDeleted) return;

    for (final path in photoPaths) {
      await _deleteFileIfPresent(path);
    }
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

  Future<void> _deleteFileIfPresent(String path) async {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}
