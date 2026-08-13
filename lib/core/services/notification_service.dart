import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/device.dart';
import 'app_logger.dart';

enum NotificationScheduleStatus {
  scheduledExact,
  scheduledInexact,
  invalidDate,
  notificationPermissionDenied,
  failed,
}

class NotificationScheduleResult {
  final NotificationScheduleStatus status;
  final String message;
  final List<int> scheduledIds;

  const NotificationScheduleResult({
    required this.status,
    required this.message,
    this.scheduledIds = const [],
  });

  bool get isSuccess =>
      status == NotificationScheduleStatus.scheduledExact ||
      status == NotificationScheduleStatus.scheduledInexact;

  bool get usesInexactAlarm =>
      status == NotificationScheduleStatus.scheduledInexact;
}

class NotificationPermissionResult {
  final bool notificationsGranted;
  final bool exactAlarmGranted;

  const NotificationPermissionResult({
    required this.notificationsGranted,
    required this.exactAlarmGranted,
  });

  bool get isFullyGranted => notificationsGranted && exactAlarmGranted;

  String get userMessage {
    if (!notificationsGranted && !exactAlarmGranted) {
      return 'تم رفض صلاحية الإشعارات والإنذارات الدقيقة. افتح إعدادات التطبيق لتفعيلهما.';
    }
    if (!notificationsGranted) {
      return 'تم رفض صلاحية الإشعارات. لن تظهر التذكيرات حتى يتم تفعيلها من إعدادات التطبيق.';
    }
    if (!exactAlarmGranted) {
      return 'لم تُمنح صلاحية التوقيت الدقيق. ستستخدم التذكيرات توقيتاً تقريبياً، ويمكن تفعيل الدقة من إعدادات التطبيق.';
    }
    return 'تم تفعيل صلاحيات الإشعارات.';
  }
}

class NotificationRescheduleResult {
  final int scheduledCount;
  final List<NotificationScheduleResult> failures;

  const NotificationRescheduleResult({
    required this.scheduledCount,
    required this.failures,
  });

  bool get isSuccess => failures.isEmpty;

  String get userMessage {
    if (failures.isEmpty && scheduledCount == 0) {
      return 'تمت استعادة البيانات. لا توجد مواعيد صيانة مستقبلية لجدولتها.';
    }
    if (failures.isEmpty) {
      return 'تمت استعادة البيانات وإعادة جدولة $scheduledCount إشعار صيانة.';
    }
    return 'تمت استعادة البيانات، لكن تعذرت جدولة ${failures.length} إشعاراً. تحقق من صلاحيات الإشعارات.';
  }
}

class NotificationId {
  static const int _maxBase = 1000000000;

  static int warningForDevice(int deviceId) => _base(deviceId) * 2;

  static int maintenanceForDevice(int deviceId) => _base(deviceId) * 2 + 1;

  static int _base(int deviceId) => deviceId.abs() % _maxBase;
}

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();

  factory NotificationService() => _instance;

  NotificationService._internal();

  static const String _notificationIcon = '@drawable/notification_icon';
  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    try {
      tz.initializeTimeZones();
      final String timeZoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timeZoneName));

      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings(_notificationIcon);

      const InitializationSettings initializationSettings =
          InitializationSettings(android: initializationSettingsAndroid);

      final initialized = await _notificationsPlugin.initialize(
        initializationSettings,
        onDidReceiveNotificationResponse: (details) {
          // The application currently has no notification deep-link target.
        },
      );

      if (initialized != true) {
        throw StateError('تعذر تهيئة مكوّن الإشعارات على أندرويد.');
      }

      _initialized = true;
    } catch (error, stackTrace) {
      appLogger.error(
        'Notification initialization failed',
        error: error,
        stackTrace: stackTrace,
      );
      rethrow;
    }
  }

  Future<void> _ensureInitialized() async {
    if (!_initialized) {
      await init();
    }
  }

  Future<NotificationPermissionResult> requestPermissions() async {
    await _ensureInitialized();

    final androidPlugin = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin == null) {
      return const NotificationPermissionResult(
        notificationsGranted: true,
        exactAlarmGranted: true,
      );
    }

    final notificationRequestResult =
        await androidPlugin.requestNotificationsPermission();
    var notificationsGranted = notificationRequestResult ?? true;

    final notificationsEnabled = await androidPlugin.areNotificationsEnabled();
    if (notificationsEnabled != null) {
      notificationsGranted = notificationsGranted && notificationsEnabled;
    }

    var exactAlarmGranted =
        await androidPlugin.canScheduleExactNotifications() ?? true;

    if (!exactAlarmGranted) {
      final exactAlarmRequestResult =
          await androidPlugin.requestExactAlarmsPermission();
      exactAlarmGranted = exactAlarmRequestResult ??
          (await androidPlugin.canScheduleExactNotifications() ?? false);
    }

    return NotificationPermissionResult(
      notificationsGranted: notificationsGranted,
      exactAlarmGranted: exactAlarmGranted,
    );
  }

  Future<_SchedulingAvailability> _getSchedulingAvailability() async {
    final androidPlugin = _notificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    if (androidPlugin == null) {
      return const _SchedulingAvailability(
        notificationsGranted: true,
        exactAlarmGranted: true,
      );
    }

    final notificationsEnabled =
        await androidPlugin.areNotificationsEnabled() ?? true;
    final exactAlarmGranted =
        await androidPlugin.canScheduleExactNotifications() ?? true;

    return _SchedulingAvailability(
      notificationsGranted: notificationsEnabled,
      exactAlarmGranted: exactAlarmGranted,
    );
  }

  Future<NotificationScheduleResult> scheduleMaintenanceNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    int advanceWarningDays = 1,
  }) async {
    await _ensureInitialized();

    final availability = await _getSchedulingAvailability();
    if (!availability.notificationsGranted) {
      return const NotificationScheduleResult(
        status: NotificationScheduleStatus.notificationPermissionDenied,
        message: 'صلاحية الإشعارات غير مفعلة. فعّلها من إعدادات التطبيق ثم أعد المحاولة.',
      );
    }

    final now = tz.TZDateTime.now(tz.local);
    final scheduledTzDate = _maintenanceDateAtDefaultTime(scheduledDate);

    if (!scheduledTzDate.isAfter(now)) {
      return const NotificationScheduleResult(
        status: NotificationScheduleStatus.invalidDate,
        message: 'موعد الصيانة المحدد مضى أو أصبح في الماضي. اختر تاريخاً مستقبلياً.',
      );
    }

    final warningTzDate = scheduledTzDate.subtract(
      Duration(days: advanceWarningDays),
    );
    final warningId = NotificationId.warningForDevice(id);
    final dayId = NotificationId.maintenanceForDevice(id);
    final scheduleMode = availability.exactAlarmGranted
        ? AndroidScheduleMode.exactAllowWhileIdle
        : AndroidScheduleMode.inexactAllowWhileIdle;
    final scheduledIds = <int>[];

    try {
      await _notificationsPlugin.cancel(warningId);
      await _notificationsPlugin.cancel(dayId);

      if (warningTzDate.isAfter(now)) {
        await _notificationsPlugin.zonedSchedule(
          warningId,
          'اقتراب موعد صيانة: $title',
          'موعد الصيانة الدورية بعد $advanceWarningDays أيام.',
          warningTzDate,
          _warningDetails,
          androidScheduleMode: scheduleMode,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
        );
        scheduledIds.add(warningId);
      }

      await _notificationsPlugin.zonedSchedule(
        dayId,
        title,
        body,
        scheduledTzDate,
        _maintenanceDetails,
        androidScheduleMode: scheduleMode,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      scheduledIds.add(dayId);

      final pendingRequests =
          await _notificationsPlugin.pendingNotificationRequests();
      final pendingIds = pendingRequests.map((request) => request.id).toSet();
      final allScheduled = scheduledIds.every(pendingIds.contains);

      if (!allScheduled) {
        await _cancelIds(scheduledIds);
        return const NotificationScheduleResult(
          status: NotificationScheduleStatus.failed,
          message: 'لم يؤكد النظام تسجيل إشعار الصيانة. لم يتم اعتبار العملية ناجحة.',
        );
      }

      return NotificationScheduleResult(
        status: availability.exactAlarmGranted
            ? NotificationScheduleStatus.scheduledExact
            : NotificationScheduleStatus.scheduledInexact,
        message: availability.exactAlarmGranted
            ? 'تمت جدولة إشعار الصيانة بالتوقيت الدقيق.'
            : 'تمت جدولة إشعار الصيانة بتوقيت تقريبي لعدم منح صلاحية الإنذارات الدقيقة.',
        scheduledIds: List.unmodifiable(scheduledIds),
      );
    } catch (error, stackTrace) {
      appLogger.error(
        'Notification scheduling failed',
        error: error,
        stackTrace: stackTrace,
      );
      await _cancelIds(scheduledIds);
      return NotificationScheduleResult(
        status: NotificationScheduleStatus.failed,
        message: 'تعذر إنشاء إشعار الصيانة: $error',
      );
    }
  }

  Future<NotificationRescheduleResult> rescheduleMaintenanceNotifications(
    Iterable<Device> devices,
  ) async {
    await _ensureInitialized();
    await _notificationsPlugin.cancelAll();

    final now = tz.TZDateTime.now(tz.local);
    final futureDevices = devices
        .where(
          (device) =>
              _maintenanceDateAtDefaultTime(device.nextMaintenanceDate)
                  .isAfter(now),
        )
        .toList(growable: false);
    if (futureDevices.isEmpty) {
      return const NotificationRescheduleResult(
        scheduledCount: 0,
        failures: [],
      );
    }

    var scheduledCount = 0;
    final failures = <NotificationScheduleResult>[];
    for (final device in futureDevices) {
      final result = await scheduleMaintenanceNotification(
        id: device.id,
        title: device.name,
        body: 'تذكير: جهاز ${device.name} يحتاج إلى صيانة غداً',
        scheduledDate: device.nextMaintenanceDate,
      );
      if (result.isSuccess) {
        scheduledCount++;
      } else {
        failures.add(result);
      }
    }

    return NotificationRescheduleResult(
      scheduledCount: scheduledCount,
      failures: List.unmodifiable(failures),
    );
  }

  tz.TZDateTime _maintenanceDateAtDefaultTime(DateTime date) {
    return tz.TZDateTime(
      tz.local,
      date.year,
      date.month,
      date.day,
      9,
    );
  }

  Future<void> cancelDeviceNotifications(int deviceId) async {
    await _ensureInitialized();
    await _notificationsPlugin.cancel(NotificationId.warningForDevice(deviceId));
    await _notificationsPlugin.cancel(NotificationId.maintenanceForDevice(deviceId));
  }

  Future<void> _cancelIds(Iterable<int> ids) async {
    for (final id in ids) {
      await _notificationsPlugin.cancel(id);
    }
  }

  static const NotificationDetails _warningDetails = NotificationDetails(
    android: AndroidNotificationDetails(
    'maintenance_warning_channel_v2',
    'تنبيهات اقتراب الصيانة',
    channelDescription: 'تنبيهات مبكرة لمواعيد صيانة الأجهزة',
    importance: Importance.high,
    priority: Priority.high,
    playSound: true,
    enableVibration: true,
    icon: _notificationIcon,
    category: AndroidNotificationCategory.event,
    ),
  );

  static const NotificationDetails _maintenanceDetails = NotificationDetails(
    android: AndroidNotificationDetails(
    'maintenance_channel_v2',
    'تذكيرات الصيانة',
    channelDescription: 'تذكيرات مواعيد صيانة الأجهزة',
    importance: Importance.high,
    priority: Priority.high,
    playSound: true,
    enableVibration: true,
    icon: _notificationIcon,
    category: AndroidNotificationCategory.event,
    ),
  );
}

class _SchedulingAvailability {
  final bool notificationsGranted;
  final bool exactAlarmGranted;

  const _SchedulingAvailability({
    required this.notificationsGranted,
    required this.exactAlarmGranted,
  });
}
