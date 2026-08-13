import 'package:isar/isar.dart';

import '../models/app_metadata.dart';
import '../models/device.dart';
import '../models/lab.dart';
import '../models/phone_record.dart';

class SchemaMigrationService {
  static const currentSchemaVersion = 2;

  final Isar isar;

  SchemaMigrationService(this.isar);

  Future<void> run() async {
    final metadata = await isar.appMetadatas.get(1);
    if (metadata?.schemaVersion == currentSchemaVersion) {
      return;
    }

    await isar.writeTxn(() async {
      final labs = await isar.labs.where().findAll();
      final devices = await isar.devices.where().findAll();
      final labById = {for (final lab in labs) lab.id: lab};
      final deviceByPhone = <String, Device>{};

      for (final device in devices) {
        final phone = _normalizePhone(device.phoneNumber);
        if (phone.isNotEmpty) {
          deviceByPhone.putIfAbsent(phone, () => device);
        }
      }

      final phoneRecords = await isar.phoneRecords.where().findAll();
      final usedKeys = <String>{};
      for (final record in phoneRecords) {
        final phone = _normalizePhone(record.phoneNumber);
        final matchedDevice = record.deviceId == null && phone.isNotEmpty
            ? deviceByPhone[phone]
            : null;
        final matchedLab = record.labId == null && matchedDevice != null
            ? labById[matchedDevice.lab.value?.id]
            : null;

        if (record.source.isEmpty) {
          record.source = matchedDevice == null ? 'manual' : 'device';
        }
        if (record.deviceId == null && matchedDevice != null) {
          record.deviceId = matchedDevice.id;
        }
        if (record.labId == null && matchedLab != null) {
          record.labId = matchedLab.id;
        }

        final hasOwner = record.deviceId != null || record.labId != null;
        record.orphaned = record.source != 'manual' && !hasOwner;

        var key = record.sourceKey;
        if (key.isEmpty) {
          key = record.deviceId != null
              ? 'device:${record.deviceId}'
              : 'manual:$phone:${record.province.trim().toLowerCase()}';
        }
        if (!usedKeys.add(key)) {
          key = 'legacy:${record.id}:$key';
          usedKeys.add(key);
        }
        record.sourceKey = key;
        await isar.phoneRecords.put(record);
      }

      final nextMetadata = metadata ?? AppMetadata();
      nextMetadata.schemaVersion = currentSchemaVersion;
      nextMetadata.updatedAt = DateTime.now();
      await isar.appMetadatas.put(nextMetadata);
    });
  }

  String _normalizePhone(String value) =>
      value.replaceAll(RegExp(r'[^0-9+]'), '').trim();
}
