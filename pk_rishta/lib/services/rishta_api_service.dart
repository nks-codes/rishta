import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:http/http.dart' as http;

import '../core/config/api_config.dart';
import '../models/ad_filter.dart';
import '../models/ad_submission_request.dart';
import '../models/ad_submission_response.dart';
import '../models/ads_page_response.dart';
import '../models/phone_reveal_response.dart';
import 'api_exception.dart';

/// Centralized client for the Biah.pk Rishta Ads PHP REST API v1.
class RishtaApiService {
  RishtaApiService({
    http.Client? client,
    Connectivity? connectivity,
    bool checkConnectivity = true,
  })  : _client = client ?? http.Client(),
        _connectivity = connectivity ?? Connectivity(),
        _checkConnectivity = checkConnectivity;

  final http.Client _client;
  final Connectivity _connectivity;
  final bool _checkConnectivity;

  static const Map<String, String> _jsonHeaders = {
    'Accept': 'application/json',
    'Content-Type': 'application/json',
  };

  static const Map<String, String> _getHeaders = {
    'Accept': 'application/json',
  };

  Future<void> _ensureConnected() async {
    if (!_checkConnectivity) return;
    try {
      final results = await _connectivity.checkConnectivity();
      final isOffline =
          results.isEmpty || results.every((r) => r == ConnectivityResult.none);
      if (isOffline) {
        throw const ApiException(
          'No internet connection detected. Please check Wi-Fi or mobile data and try again.',
          isOffline: true,
        );
      }
    } catch (e) {
      if (e is ApiException) rethrow;
      // If the platform connectivity plugin cannot report status, fall through
      // to the actual HTTP request and handle socket errors there.
    }
  }

  /// Fetches paginated advertisements from GET ads.php preserving API ordering.
  Future<AdsPageResponse> fetchAds({
    int page = 1,
    int limit = ApiConfig.defaultPageSize,
    AdFilter filter = AdFilter.empty,
  }) async {
    await _ensureConnected();

    final safeLimit = limit.clamp(1, ApiConfig.maxPageSize);
    final safePage = page < 1 ? 1 : page;
    final uri = ApiConfig.endpointUri(
      ApiConfig.adsEndpoint,
      queryParameters: filter.toQueryParameters(
        page: safePage,
        limit: safeLimit,
      ),
    );

    final jsonMap = await _sendGet(uri);
    final parsed = AdsPageResponse.fromJson(
      jsonMap,
      requestedPage: safePage,
      requestedLimit: safeLimit,
    );

    if (!parsed.success) {
      throw ApiException(
        parsed.message.isNotEmpty
            ? parsed.message
            : 'Unable to load advertisements at the moment.',
      );
    }

    return parsed;
  }

  /// Dynamically fetches active cities from GET cities.php.
  Future<List<String>> fetchCities() async {
    await _ensureConnected();
    final uri = ApiConfig.endpointUri(ApiConfig.citiesEndpoint);
    final jsonMap = await _sendGet(uri);

    if (jsonMap['success'] == false) {
      final msg = (jsonMap['message'] ?? '').toString().trim();
      throw ApiException(
        msg.isNotEmpty ? msg : 'Unable to load city list from server.',
      );
    }

    final rawData = jsonMap['data'];
    final cities = <String>[];
    final seen = <String>{};

    if (rawData is List) {
      for (final item in rawData) {
        String? cityName;
        if (item is String) {
          cityName = item.trim();
        } else if (item is Map) {
          final raw = item['city'] ?? item['name'] ?? item['label'];
          cityName = raw?.toString().trim();
        }
        if (cityName != null && cityName.isNotEmpty) {
          final key = cityName.toLowerCase();
          if (seen.add(key)) {
            cities.add(cityName);
          }
        }
      }
    }

    return cities;
  }

  /// Submits a new advertisement via POST submit.php.
  Future<AdSubmissionResponse> submitAd(AdSubmissionRequest request) async {
    await _ensureConnected();
    final uri = ApiConfig.endpointUri(ApiConfig.submitEndpoint);
    final jsonMap = await _sendPost(uri, request.toJson());
    return AdSubmissionResponse.fromJson(jsonMap);
  }

  /// Reveals an advertiser's phone number via POST reveal-phone.php.
  Future<PhoneRevealResponse> revealPhone(String adId) async {
    final trimmedId = adId.trim();
    if (trimmedId.isEmpty) {
      throw const ApiException('Invalid advertisement identifier.');
    }

    await _ensureConnected();
    final uri = ApiConfig.endpointUri(ApiConfig.revealPhoneEndpoint);
    final jsonMap = await _sendPost(uri, {'ad_id': trimmedId});
    final parsed = PhoneRevealResponse.fromJson(jsonMap);

    if (!parsed.success || parsed.phoneNumber == null) {
      throw ApiException(
        parsed.message.isNotEmpty
            ? parsed.message
            : 'Phone number is unavailable for this advertisement.',
      );
    }
    return parsed;
  }

  Future<Map<String, dynamic>> _sendGet(Uri uri) async {
    try {
      final response = await _client
          .get(uri, headers: _getHeaders)
          .timeout(ApiConfig.requestTimeout);
      return _decodeResponse(response);
    } on TimeoutException {
      throw const ApiException(
        'Request timed out. Please check your internet connection and try again.',
        isTimeout: true,
      );
    } on SocketException {
      throw const ApiException(
        'Could not reach Biah.pk. Please check your internet connection.',
        isOffline: true,
      );
    } on http.ClientException {
      throw const ApiException(
        'Network error while connecting to Biah.pk.',
      );
    }
  }

  Future<Map<String, dynamic>> _sendPost(
    Uri uri,
    Map<String, dynamic> body,
  ) async {
    try {
      final response = await _client
          .post(
            uri,
            headers: _jsonHeaders,
            body: jsonEncode(body),
          )
          .timeout(ApiConfig.requestTimeout);
      return _decodeResponse(response);
    } on TimeoutException {
      throw const ApiException(
        'Request timed out. Please check your connection and try again.',
        isTimeout: true,
      );
    } on SocketException {
      throw const ApiException(
        'Could not reach Biah.pk. Please check your internet connection.',
        isOffline: true,
      );
    } on http.ClientException {
      throw const ApiException(
        'Network error while connecting to Biah.pk.',
      );
    }
  }

  Map<String, dynamic> _decodeResponse(http.Response response) {
    Map<String, dynamic>? decoded;
    try {
      final raw = jsonDecode(response.body);
      if (raw is Map<String, dynamic>) {
        decoded = raw;
      } else if (raw is Map) {
        decoded = raw.map((k, v) => MapEntry(k.toString(), v));
      }
    } on FormatException {
      decoded = null;
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      final serverMessage = decoded?['message']?.toString().trim();
      throw ApiException(
        (serverMessage != null && serverMessage.isNotEmpty)
            ? serverMessage
            : 'Server returned an error (HTTP ${response.statusCode}).',
        statusCode: response.statusCode,
      );
    }

    if (decoded == null) {
      throw const ApiException(
        'Received an unexpected response format from Biah.pk.',
      );
    }

    return decoded;
  }

  void dispose() {
    _client.close();
  }
}
