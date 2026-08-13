class FormValidators {
  const FormValidators._();

  static String? requiredText(
    String? value, {
    required String fieldName,
    int minimumLength = 1,
  }) {
    final normalized = value?.trim() ?? '';
    if (normalized.isEmpty) {
      return 'يرجى إدخال $fieldName.';
    }
    if (normalized.length < minimumLength) {
      return '$fieldName يجب ألا يقل عن $minimumLength أحرف.';
    }
    return null;
  }

  static String? nonNegativeInteger(
    String? value, {
    required String fieldName,
    int defaultValue = 0,
  }) {
    final normalized = value?.trim() ?? '';
    if (normalized.isEmpty) return null;
    final parsed = int.tryParse(normalized);
    if (parsed == null || parsed < 0) {
      return 'يرجى إدخال $fieldName كرقم صحيح غير سالب.';
    }
    return null;
  }

  static String? positiveInteger(String? value, {required String fieldName}) {
    final normalized = value?.trim() ?? '';
    if (normalized.isEmpty) {
      return 'يرجى إدخال $fieldName.';
    }
    final parsed = int.tryParse(normalized);
    if (parsed == null || parsed <= 0) {
      return 'يرجى إدخال $fieldName كرقم صحيح أكبر من صفر.';
    }
    return null;
  }

  static String? nonNegativeDecimal(
    String? value, {
    required String fieldName,
  }) {
    final normalized = value?.trim() ?? '';
    if (normalized.isEmpty) return null;
    final parsed = double.tryParse(normalized);
    if (parsed == null || parsed < 0) {
      return 'يرجى إدخال $fieldName كرقم غير سالب.';
    }
    return null;
  }

  static String? optionalPhone(String? value) {
    final normalized = value?.trim() ?? '';
    if (normalized.isEmpty) return null;
    final valid = RegExp(r'^[+0-9][0-9()\- ]{5,24}$').hasMatch(normalized);
    return valid ? null : 'يرجى إدخال رقم هاتف صحيح.';
  }
}
