import 'package:flutter_test/flutter_test.dart';

import 'package:lab_management/core/services/notification_service.dart';

void main() {
  test('notification ids are stable and distinct for a device', () {
    final warningId = NotificationId.warningForDevice(42);
    final maintenanceId = NotificationId.maintenanceForDevice(42);

    expect(warningId, 84);
    expect(maintenanceId, 85);
    expect(warningId, isNot(maintenanceId));
    expect(
      NotificationId.warningForDevice(42),
      warningId,
    );
  });

  test('notification ids remain non-negative for negative database ids', () {
    expect(NotificationId.warningForDevice(-7), 14);
    expect(NotificationId.maintenanceForDevice(-7), 15);
  });
}
