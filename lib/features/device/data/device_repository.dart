import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';

import 'package:isar/isar.dart';

import '../../../core/models/device.dart';
import '../../../core/models/maintenance_log.dart';
import '../../../core/models/phone_record.dart';
import '../../../core/models/photo_record.dart';
import '../../../core/models/lab.dart';
import '../../../core/providers/db_provider.dart';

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

  Future<void> addDevice(Device device, Lab lab) async {
    await isar.writeTxn(() async {
      await isar.devices.put(device);
      device.lab.value = lab;
      await device.lab.save();

      if (device.phoneNumber.isNotEmpty) {
        var existingRecord = await isar.phoneRecords.filter().phoneNumberEqualTo(device.phoneNumber).findFirst();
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
    });
  }

  Future<void> addDeviceWithPhoto(Device device, Lab lab, PhotoRecord? photo) async {
    await isar.writeTxn(() async {
      await isar.devices.put(device);
      device.lab.value = lab;
      await device.lab.save();

      if (device.phoneNumber.isNotEmpty) {
        var existingRecord = await isar.phoneRecords.filter().phoneNumberEqualTo(device.phoneNumber).findFirst();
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

      if (photo != null) {
        await isar.photoRecords.put(photo);
        photo.device.value = device;
        await photo.device.save();
      }
    });
  }

  Future<void> updateDevice(Device device) async {
    await isar.writeTxn(() async {
      await isar.devices.put(device);
      await device.lab.save();

      if (device.phoneNumber.isNotEmpty && device.lab.value != null) {
        final lab = device.lab.value!;
        var existingRecord = await isar.phoneRecords.filter().phoneNumberEqualTo(device.phoneNumber).findFirst();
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
    });
  }

  Future<void> updateDeviceWithPhoto(Device device, PhotoRecord? newPhoto, PhotoRecord? existingPhoto) async {
    await isar.writeTxn(() async {
      await isar.devices.put(device);
      await device.lab.save();

      if (device.phoneNumber.isNotEmpty && device.lab.value != null) {
        final lab = device.lab.value!;
        var existingRecord = await isar.phoneRecords.filter().phoneNumberEqualTo(device.phoneNumber).findFirst();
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

      if (existingPhoto != null) {
        if (File(existingPhoto.imagePath).existsSync()) {
          File(existingPhoto.imagePath).deleteSync();
        }
        await isar.photoRecords.delete(existingPhoto.id);
      }

      if (newPhoto != null) {
        await isar.photoRecords.put(newPhoto);
        newPhoto.device.value = device;
        await newPhoto.device.save();
      }
    });
  }

  Future<void> deleteDevice(int id) async {
    await isar.writeTxn(() async {
      final device = await isar.devices.get(id);
      if (device != null) {
        final photos = await isar.photoRecords.filter().device((q) => q.idEqualTo(id)).findAll();
        for (var photo in photos) {
          if (File(photo.imagePath).existsSync()) {
            File(photo.imagePath).deleteSync();
          }
        }
        if (photos.isNotEmpty) {
           await isar.photoRecords.deleteAll(photos.map((e) => e.id).toList());
        }

        final logs = await isar.maintenanceLogs.filter().device((q) => q.idEqualTo(id)).findAll();
        if (logs.isNotEmpty) {
            await isar.maintenanceLogs.deleteAll(logs.map((e) => e.id).toList());
        }

        await isar.devices.delete(id);
      }
    });
  }

  Future<List<Device>> getDevicesByLabId(int labId) async {
    final lab = await isar.labs.get(labId);
    if (lab == null) return [];

    return await isar.devices.filter().lab((q) => q.idEqualTo(labId)).findAll();
  }

  Future<Device?> getDeviceById(int id) async {
    return await isar.devices.get(id);
  }
}
