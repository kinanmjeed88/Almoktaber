import 'package:isar/isar.dart';

part 'notification_sync_record.g.dart';

@collection
class NotificationSyncRecord {
  Id id = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  late int deviceId;

  late int notificationId;
  late String status;
  String? lastError;
  DateTime? scheduledFor;
  DateTime updatedAt = DateTime.now();
  int retryCount = 0;

  NotificationSyncRecord({
    required this.deviceId,
    required this.notificationId,
    required this.status,
    this.lastError,
    this.scheduledFor,
    this.retryCount = 0,
  });

  NotificationSyncRecord.empty();
}
