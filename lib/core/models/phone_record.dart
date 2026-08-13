import 'package:isar/isar.dart';

part 'phone_record.g.dart';

@collection
class PhoneRecord {
  Id id = Isar.autoIncrement;

  @Index()
  late String labName;

  @Index()
  late String phoneNumber;

  @Index()
  late String province;

  @Index()
  int? deviceId;

  @Index()
  int? labId;

  @Index()
  String source = 'manual';

  @Index()
  bool orphaned = false;

  /// Stable application-level identity used to prevent duplicates.
  /// Examples: `device:<id>`, `manual:<normalized-phone>:<province>`.
  @Index()
  String sourceKey = '';

  PhoneRecord({
    required this.labName,
    required this.phoneNumber,
    required this.province,
    this.deviceId,
    this.labId,
    this.source = 'manual',
    this.orphaned = false,
    String sourceKey = '',
  }) : sourceKey = sourceKey.isEmpty
            ? _manualSourceKey(phoneNumber, province)
            : sourceKey;

  PhoneRecord.empty();

  static String _manualSourceKey(String phoneNumber, String province) {
    final normalizedPhone = phoneNumber.replaceAll(RegExp(r'\s+'), '');
    final normalizedProvince = province.trim().toLowerCase();
    return 'manual:$normalizedPhone:$normalizedProvince';
  }
}
