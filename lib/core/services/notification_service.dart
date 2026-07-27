import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();
    final String timeZoneName = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZoneName));

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: initializationSettingsAndroid,
    );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (details) {
        // Handle notification tap
      },
    );
  }

  Future<void> requestPermissions() async {
    await Permission.notification.request();
    await Permission.scheduleExactAlarm.request();

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestExactAlarmsPermission();

    try {
      await _notificationsPlugin.show(
        'proof_of_life'.hashCode,
        'النظام متصل',
        'قنوات الإشعارات تعمل بنجاح وبصلاحيات كاملة!',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'proof_of_life_channel',
            'Proof of Life',
            importance: Importance.max,
            fullScreenIntent: true,
            audioAttributesUsage: AudioAttributesUsage.alarm,
          ),
        ),
      );
    } catch (e) {
      debugPrint('Notification Error Type: ${e.runtimeType} - Details: $e');
    }
  }

  Future<void> scheduleMaintenanceNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    int advanceWarningDays = 1,
  }) async {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);

    tz.TZDateTime scheduledTzDate = tz.TZDateTime.from(scheduledDate, tz.local);
    // Set hour to 9 AM to ensure it triggers during the day and not exactly at midnight (which might be in the past)
    scheduledTzDate = tz.TZDateTime(tz.local, scheduledTzDate.year, scheduledTzDate.month, scheduledTzDate.day, 9, 0);

    final tz.TZDateTime warningTzDate = scheduledTzDate.subtract(Duration(days: advanceWarningDays));

    // Generate unique IDs safely within 32-bit integer limits
    final int warningId = "warning_$id".hashCode.abs() % 2147483647;
    final int dayId = "day_$id".hashCode.abs() % 2147483647;

    // Schedule advance warning notification
    if (warningTzDate.isAfter(now)) {
      try {
        await _notificationsPlugin.zonedSchedule(
          warningId, // Distinct ID for advance warning
          'اقتراب موعد صيانة: $title',
          'موعد الصيانة الدورية بعد $advanceWarningDays أيام.',
          warningTzDate,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'maintenance_warning_channel_v_pro',
              'Maintenance Warnings Pro',
              channelDescription: 'Advance warnings for scheduled device maintenance',
              importance: Importance.max,
              priority: Priority.high,
              playSound: true,
              enableVibration: true,
              fullScreenIntent: true,
              audioAttributesUsage: AudioAttributesUsage.alarm,
              category: AndroidNotificationCategory.alarm,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      } catch (e) {
        debugPrint('Notification Error: $e');
      }
    }

    // Schedule the actual day notification
    if (scheduledTzDate.isAfter(now)) {
      try {
        await _notificationsPlugin.zonedSchedule(
          dayId,
          title,
          body,
          scheduledTzDate,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'maintenance_channel_v_pro',
              'Maintenance Notifications Pro',
              channelDescription: 'Notifications for scheduled device maintenance',
              importance: Importance.max,
              priority: Priority.high,
              playSound: true,
              enableVibration: true,
              fullScreenIntent: true,
              audioAttributesUsage: AudioAttributesUsage.alarm,
              category: AndroidNotificationCategory.alarm,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      } catch (e) {
        debugPrint('Notification Error: $e');
      }
    }

    // إشعار فحص مؤقت (QA Test)
    final testTime = tz.TZDateTime.now(tz.local).add(const Duration(minutes: 5));
    final testId = 'test_$id'.hashCode.abs() % 2147483647;

    try {
      await _notificationsPlugin.zonedSchedule(
        testId,
        'فحص الجدولة (5 دقائق)',
        'تمت جدولة هذا الإشعار بنجاح للتأكد من عمل النظام لجهاز $title',
        testTime,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'qa_test_channel',
            'QA Test Channel',
            importance: Importance.max,
            priority: Priority.high,
            category: AndroidNotificationCategory.alarm,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (e) {
      debugPrint('Notification Error: $e');
    }
  }

  Future<void> cancelDeviceNotifications(int deviceId) async {
    final int warningId = "warning_$deviceId".hashCode.abs() % 2147483647;
    final int dayId = "day_$deviceId".hashCode.abs() % 2147483647;
    await _notificationsPlugin.cancel(warningId);
    await _notificationsPlugin.cancel(dayId);
    // Also cancel the raw id just in case there are old notifications scheduled with it
    await _notificationsPlugin.cancel(deviceId);
  }
}
