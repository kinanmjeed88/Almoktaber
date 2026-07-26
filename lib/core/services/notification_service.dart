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
    final warningDate = scheduledDate.subtract(Duration(days: advanceWarningDays));

    // Schedule advance warning notification
    if (warningDate.isAfter(DateTime.now())) {
      try {
        await _notificationsPlugin.zonedSchedule(
          "warning_$id".hashCode, // Distinct ID for advance warning
          'اقتراب موعد صيانة: $title',
          'موعد الصيانة الدورية بعد $advanceWarningDays أيام.',
          tz.TZDateTime.from(warningDate, tz.local),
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
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      } catch (e) {
        debugPrint('Notification Error Type: ${e.runtimeType} - Details: $e');
      }
    }

    // Schedule the actual day notification
    if (scheduledDate.isAfter(DateTime.now())) {
      try {
        await _notificationsPlugin.zonedSchedule(
          id,
          title,
          body,
          tz.TZDateTime.from(scheduledDate, tz.local),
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
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
      } catch (e) {
        debugPrint('Notification Error Type: ${e.runtimeType} - Details: $e');
      }
    }
  }

  Future<void> cancelNotification(int id) async {
    await _notificationsPlugin.cancel(id);
  }
}
