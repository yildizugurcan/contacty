class ValidationHelper {
  static bool isNotEmpty(String? value) {
    return value != null && value.trim().isNotEmpty;
  }

  static bool isValidPhoneNumber(String? value) {
    if (value == null || value.isEmpty) return false;
    final cleaned = value.replaceAll(RegExp(r'[^\d+]'), '');
    return cleaned.length >= 10;
  }

  static bool isContactDataValid({required String firstName, required String lastName}) {
    return isNotEmpty(firstName) && isNotEmpty(lastName);
  }

  static String? getContactValidationError({required String firstName, required String lastName}) {
    if (!isNotEmpty(firstName)) {
      return 'First name is required';
    }
    if (!isNotEmpty(lastName)) {
      return 'Last name is required';
    }
    return null;
  }
}
