import 'package:flutter_test/flutter_test.dart';
import 'package:lab_management/core/services/form_validators.dart';
import 'package:lab_management/core/services/maintenance_schedule_policy.dart';

void main() {
  group('MaintenanceSchedulePolicy', () {
    const policy = MaintenanceSchedulePolicy();

    test(
      'calculates the next date using the configured interval and default time',
      () {
        final result = policy.nextMaintenanceAfter(DateTime(2026, 8, 14, 16));

        expect(result, DateTime(2026, 9, 13, 9));
      },
    );

    test('normalizes a selected date to the default schedule time', () {
      expect(
        policy.atDefaultTime(DateTime(2026, 8, 20, 23, 45)),
        DateTime(2026, 8, 20, 9),
      );
    });

    test('checks schedule against an injected clock value', () {
      final now = DateTime(2026, 8, 14, 10);

      expect(policy.isInFuture(DateTime(2026, 8, 15, 9), now: now), isTrue);
      expect(policy.isInFuture(DateTime(2026, 8, 14, 9), now: now), isFalse);
    });
  });

  group('FormValidators', () {
    test('returns Arabic messages for invalid device fields', () {
      expect(
        FormValidators.requiredText('', fieldName: 'اسم الجهاز'),
        contains('اسم الجهاز'),
      );
      expect(
        FormValidators.positiveInteger('0', fieldName: 'العدد'),
        contains('أكبر من صفر'),
      );
      expect(
        FormValidators.nonNegativeDecimal('-2', fieldName: 'سعر المواد'),
        contains('غير سالب'),
      );
    });

    test('accepts valid optional phone and numeric values', () {
      expect(FormValidators.optionalPhone('+964 770 123 4567'), isNull);
      expect(
        FormValidators.nonNegativeInteger('4', fieldName: 'العدد'),
        isNull,
      );
      expect(
        FormValidators.nonNegativeDecimal('12.50', fieldName: 'السعر'),
        isNull,
      );
    });
  });
}
