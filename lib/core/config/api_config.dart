/// Centralized API and website URL configuration for Pk Rishta (Biah.pk).
///
/// All network endpoints are kept strictly here so no hardcoded URLs leak
/// across services or UI widgets.
class ApiConfig {
  ApiConfig._();

  /// Base URL of the existing Biah.pk Rishta Ads PHP REST API v1.
  static const String baseUrl = 'https://biah.pk/ads/api/v1/';

  /// Relative API endpoint paths.
  static const String adsEndpoint = 'ads.php';
  static const String submitEndpoint = 'submit.php';
  static const String revealPhoneEndpoint = 'reveal-phone.php';
  static const String citiesEndpoint = 'cities.php';

  /// Default and maximum pagination limits supported by ads.php.
  static const int defaultPageSize = 20;
  static const int maxPageSize = 50;

  /// Request timeout applied to every HTTP call.
  static const Duration requestTimeout = Duration(seconds: 15);

  /// Verified public Biah.pk website URLs (checked for HTTP 200 availability).
  static const String websiteUrl = 'https://biah.pk/';
  static const String webAdsUrl = 'https://biah.pk/ads/';
  static const String webAboutUrl = 'https://biah.pk/ads/about.php';
  static const String webSafetyUrl = 'https://biah.pk/ads/safety.php';
  static const String webPrivacyUrl = 'https://biah.pk/privacy';
  static const String webTermsUrl = 'https://biah.pk/terms';
  static const String webContactUrl = 'https://biah.pk/contact';

  /// Public support email displayed on https://biah.pk/contact.
  static const String supportEmail = 'support@biah.pk';

  /// Builds a full [Uri] for an API endpoint with optional query parameters.
  static Uri endpointUri(
    String endpoint, {
    Map<String, String>? queryParameters,
  }) {
    final base = Uri.parse(baseUrl).resolve(endpoint);
    if (queryParameters == null || queryParameters.isEmpty) {
      return base;
    }
    final cleaned = <String, String>{};
    queryParameters.forEach((key, value) {
      final trimmed = value.trim();
      if (trimmed.isNotEmpty) {
        cleaned[key] = trimmed;
      }
    });
    return base.replace(queryParameters: cleaned.isEmpty ? null : cleaned);
  }
}
