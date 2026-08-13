import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../models/app_metadata.dart';
import '../models/device.dart';
import '../models/lab.dart';
import '../models/maintenance_log.dart';
import '../models/notification_sync_record.dart';
import '../models/photo_record.dart';
import '../models/phone_record.dart';
import '../services/schema_migration_service.dart';

final isarProvider = Provider<Isar>((ref) {
  throw UnimplementedError('isarProvider must be overridden in main.dart');
});

Future<Isar> initIsar() async {
  final dir = await getApplicationDocumentsDirectory();
  final isar = await Isar.open(
    [
      AppMetadataSchema,
      LabSchema,
      DeviceSchema,
      MaintenanceLogSchema,
      NotificationSyncRecordSchema,
      PhotoRecordSchema,
      PhoneRecordSchema,
    ],
    directory: dir.path,
  );

  await SchemaMigrationService(isar).run();
  return isar;
}

final refreshProvider = StateProvider<int>((ref) => 0);
