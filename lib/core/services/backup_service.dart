import 'dart:convert';
import 'dart:io';

import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/device.dart';
import '../models/lab.dart';
import '../models/maintenance_log.dart';
import "../models/phone_record.dart";
import '../models/photo_record.dart';

class BackupService {
  final Isar isar;

  BackupService(this.isar);

  Future<void> exportData() async {
    final labs = await isar.labs.where().findAll();
    final devices = await isar.devices.where().findAll();
    final logs = await isar.maintenanceLogs.where().findAll();
    final photos = await isar.photoRecords.where().findAll();
    final phoneRecords = await isar.phoneRecords.where().findAll();

    final data = {
      'labs': labs.map((l) => {
        'id': l.id,
        'name': l.name,
        'location': l.location,
      }).toList(),
      'devices': devices.map((d) => {
        'id': d.id,
        'name': d.name,
        'type': d.type,
        'quantity': d.quantity,
        'phoneNumber': d.phoneNumber,
        'materialCost': d.materialCost,
        'testsCount': d.testsCount,
        'creationDate': d.creationDate.toIso8601String(),
        'nextMaintenanceDate': d.nextMaintenanceDate.toIso8601String(),
        'notes': d.notes,
        'labId': d.lab.value?.id,
      }).toList(),
      'logs': logs.map((log) => {
        'id': log.id,
        'fault': log.fault,
        'solution': log.solution,
        'maintenanceDate': log.maintenanceDate.toIso8601String(),
        'deviceId': log.device.value?.id,
      }).toList(),
      'photos': photos.map((p) => {
        'id': p.id,
        'imagePath': p.imagePath,
        'note': p.note,
        'deviceId': p.device.value?.id,
        'logId': p.maintenanceLog.value?.id,
      }).toList(),
      "phone_records": phoneRecords.map((pr) => {
        "labName": pr.labName,
        "phoneNumber": pr.phoneNumber,
        "province": pr.province,
      }).toList(),
    };

    final jsonString = jsonEncode(data);
    final appDir = await getApplicationDocumentsDirectory();
    final file = File('${appDir.path}/backup.json');
    await file.writeAsString(jsonString);

    await Share.shareXFiles([XFile(file.path)], text: 'نسخة احتياطية من بيانات المختبر');
  }

  Future<void> importData(String filePath) async {
    final file = File(filePath);
    if (!await file.exists()) return;

    final jsonString = await file.readAsString();
    final data = jsonDecode(jsonString) as Map<String, dynamic>;

    final labsData = data['labs'] as List<dynamic>? ?? [];
    final phoneRecordsData = data["phone_records"] as List<dynamic>? ?? [];
    final devicesData = data['devices'] as List<dynamic>? ?? [];
    final logsData = data['logs'] as List<dynamic>? ?? [];
    final photosData = data['photos'] as List<dynamic>? ?? [];

    final labsToInsert = <Lab>[];
    final labMap = <int, Lab>{};
    for (var l in labsData) {
      final lab = Lab(name: l['name'], location: l['location'])..id = l['id'];
      labsToInsert.add(lab);
      labMap[lab.id] = lab;
    }

    final phoneRecordsToInsert = <PhoneRecord>[];
    for (var pr in phoneRecordsData) {
      phoneRecordsToInsert.add(PhoneRecord(
        labName: pr["labName"],
        phoneNumber: pr["phoneNumber"],
        province: pr["province"],
      ));
    }

    final devicesToInsert = <Device>[];
    final deviceMap = <int, Device>{};
    for (var d in devicesData) {
      final device = Device(
        name: d['name'],
        type: d['type'],
        quantity: d['quantity'],
        phoneNumber: d['phoneNumber'],
        materialCost: (d['materialCost'] as num).toDouble(),
        testsCount: d['testsCount'],
        creationDate: DateTime.parse(d['creationDate']),
        nextMaintenanceDate: DateTime.parse(d['nextMaintenanceDate']),
        notes: d['notes'],
      )..id = d['id'];

      if (d['labId'] != null && labMap.containsKey(d['labId'])) {
         device.lab.value = labMap[d['labId']];
      }
      devicesToInsert.add(device);
      deviceMap[device.id] = device;
    }

    final logsToInsert = <MaintenanceLog>[];
    final logMap = <int, MaintenanceLog>{};
    for (var l in logsData) {
      final log = MaintenanceLog(
        fault: l['fault'],
        solution: l['solution'],
        maintenanceDate: DateTime.parse(l['maintenanceDate']),
      )..id = l['id'];

      if (l['deviceId'] != null && deviceMap.containsKey(l['deviceId'])) {
        log.device.value = deviceMap[l['deviceId']];
      }
      logsToInsert.add(log);
      logMap[log.id] = log;
    }

    final photosToInsert = <PhotoRecord>[];
    for (var p in photosData) {
      final photo = PhotoRecord(
        imagePath: p['imagePath'],
        note: p['note'],
      )..id = p['id'];

      if (p['deviceId'] != null && deviceMap.containsKey(p['deviceId'])) {
         photo.device.value = deviceMap[p['deviceId']];
      }
      if (p['logId'] != null && logMap.containsKey(p['logId'])) {
         photo.maintenanceLog.value = logMap[p['logId']];
      }
      photosToInsert.add(photo);
    }

    await isar.writeTxn(() async {
      await isar.labs.clear();
      await isar.phoneRecords.clear();
      await isar.devices.clear();
      await isar.maintenanceLogs.clear();
      await isar.photoRecords.clear();

      await isar.labs.putAll(labsToInsert);
      await isar.phoneRecords.putAll(phoneRecordsToInsert);
      await isar.devices.putAll(devicesToInsert);
      await isar.maintenanceLogs.putAll(logsToInsert);
      await isar.photoRecords.putAll(photosToInsert);

      for (var device in devicesToInsert) {
        if (device.lab.value != null) {
          await device.lab.save();
        }
      }
      for (var log in logsToInsert) {
        if (log.device.value != null) {
          await log.device.save();
        }
      }
      for (var photo in photosToInsert) {
        if (photo.device.value != null) {
          await photo.device.save();
        }
        if (photo.maintenanceLog.value != null) {
          await photo.maintenanceLog.save();
        }
      }
    });
  }
}
