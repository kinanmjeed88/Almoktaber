class MaintenanceSchedulePolicy {
  final Duration interval;
  final int defaultHour;
  final int defaultMinute;

  const MaintenanceSchedulePolicy({
    this.interval = const Duration(days: 30),
    this.defaultHour = 9,
    this.defaultMinute = 0,
  }) : assert(defaultHour >= 0 && defaultHour <= 23),
       assert(defaultMinute >= 0 && defaultMinute <= 59);

  DateTime nextMaintenanceAfter(DateTime completedAt) {
    final nextDate = completedAt.add(interval);
    return atDefaultTime(nextDate);
  }

  DateTime atDefaultTime(DateTime date) {
    return DateTime(
      date.year,
      date.month,
      date.day,
      defaultHour,
      defaultMinute,
    );
  }

  bool isInFuture(DateTime scheduledDate, {DateTime? now}) {
    return scheduledDate.isAfter(now ?? DateTime.now());
  }
}
