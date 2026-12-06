/// Application-wide domain constants and copy for Pk Rishta.
class AppConstants {
  AppConstants._();

  static const String appName = 'Pk Rishta';
  static const String brandName = 'Biah.pk';
  static const String appTagline = 'Pakistani Matrimonial Classifieds';
  static const String appVersion = '1.0.0+1';
  static const String versionName = '1.0.0';
  static const String packageName = 'pk.biah.ads';

  static const int minAge = 18;
  static const int maxAge = 100;
  static const int maxAdTextLength = 300;
  static const int maxCityLength = 100;
  static const int maxContactNameLength = 100;
  static const int maxEmailLength = 190;
  static const int maxPhoneLength = 30;

  static const List<String> genders = ['Male', 'Female'];

  static const List<String> maritalStatuses = [
    'Never Married',
    'Divorced',
    'Widowed',
  ];

  static const List<String> reportReasons = [
    'Fake advertisement',
    'Incorrect phone number',
    'Misleading information',
    'Inappropriate content',
    'Fraud or suspicious activity',
    'Other',
  ];

  /// SharedPreferences key used solely for storing locally hidden ad IDs.
  static const String hiddenAdsPrefsKey = 'pk_rishta_hidden_ad_ids';
}
