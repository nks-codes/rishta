import '../constants/app_constants.dart';

/// Client-side form and filter validators aligned with Biah.pk API constraints.
class Validators {
  Validators._();

  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );

  static String? validateAdText(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please write your rishta advertisement.';
    }
    if (trimmed.length > AppConstants.maxAdTextLength) {
      return 'Advertisement must not exceed ${AppConstants.maxAdTextLength} characters.';
    }
    return null;
  }

  static String? validateCity(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please select or enter a city.';
    }
    if (trimmed.length < 2) {
      return 'Please enter a valid city name.';
    }
    if (trimmed.length > AppConstants.maxCityLength) {
      return 'City name is too long.';
    }
    return null;
  }

  static String? validateGender(String? value) {
    final trimmed = value?.trim() ?? '';
    if (!AppConstants.genders.contains(trimmed)) {
      return 'Please select Male or Female.';
    }
    return null;
  }

  static String? validateMaritalStatus(String? value) {
    final trimmed = value?.trim() ?? '';
    if (!AppConstants.maritalStatuses.contains(trimmed)) {
      return 'Please select a marital status.';
    }
    return null;
  }

  static String? validateAge(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter age (${AppConstants.minAge}–${AppConstants.maxAge}).';
    }
    final age = int.tryParse(trimmed);
    if (age == null) {
      return 'Please enter a valid whole number for age.';
    }
    if (age < AppConstants.minAge || age > AppConstants.maxAge) {
      return 'Age must be between ${AppConstants.minAge} and ${AppConstants.maxAge}.';
    }
    return null;
  }

  static String? validateOptionalFilterAge(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    final age = int.tryParse(trimmed);
    if (age == null) {
      return 'Enter a whole number.';
    }
    if (age < AppConstants.minAge || age > AppConstants.maxAge) {
      return 'Must be ${AppConstants.minAge}–${AppConstants.maxAge}.';
    }
    return null;
  }

  static String? validatePhoneNumber(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter a contact phone number.';
    }
    if (trimmed.length > AppConstants.maxPhoneLength) {
      return 'Phone number must be ${AppConstants.maxPhoneLength} characters or fewer.';
    }
    final digitsOnly = trimmed.replaceAll(RegExp(r'[^\d]'), '');
    if (digitsOnly.length < 7 || digitsOnly.length > 15) {
      return 'Please enter a valid phone number (7–15 digits).';
    }
    if (!RegExp(r'^[+\d\s\-()]+$').hasMatch(trimmed)) {
      return 'Phone number contains invalid characters.';
    }
    return null;
  }

  static String? validateOptionalEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return null;
    if (trimmed.length > AppConstants.maxEmailLength) {
      return 'Email address is too long.';
    }
    if (!_emailRegex.hasMatch(trimmed)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  static String? validateOptionalContactName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.length > AppConstants.maxContactNameLength) {
      return 'Contact name must be ${AppConstants.maxContactNameLength} characters or fewer.';
    }
    return null;
  }
}
