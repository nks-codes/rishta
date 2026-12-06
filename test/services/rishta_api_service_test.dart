import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pk_rishta/models/ad_filter.dart';
import 'package:pk_rishta/models/ad_submission_request.dart';
import 'package:pk_rishta/services/api_exception.dart';
import 'package:pk_rishta/services/rishta_api_service.dart';

void main() {
  group('RishtaApiService', () {
    test('fetchAds passes query parameters and preserves response order', () async {
      late Uri capturedUri;
      final client = MockClient((request) async {
        capturedUri = request.url;
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Advertisements retrieved successfully.',
            'pagination': {
              'current_page': 1,
              'per_page': 20,
              'total_ads': 2,
              'total_pages': 1,
            },
            'data': [
              {
                'id': 'RCA-2',
                'ad_text': 'Ad two',
                'city': 'Lahore',
                'gender': 'Male',
                'age': 28,
                'marital_status': 'Never Married',
              },
              {
                'id': 'RCA-1',
                'ad_text': 'Ad one',
                'city': 'Lahore',
                'gender': 'Male',
                'age': 30,
                'marital_status': 'Never Married',
              },
            ],
          }),
          200,
        );
      });

      final service = RishtaApiService(
        client: client,
        checkConnectivity: false,
      );

      final result = await service.fetchAds(
        page: 1,
        limit: 99, // should clamp to 50
        filter: const AdFilter(city: 'Lahore', gender: 'Male', minAge: 25),
      );

      expect(capturedUri.path, contains('ads.php'));
      expect(capturedUri.queryParameters['limit'], '50');
      expect(capturedUri.queryParameters['city'], 'Lahore');
      expect(capturedUri.queryParameters['gender'], 'Male');
      expect(capturedUri.queryParameters['min_age'], '25');
      expect(result.ads.map((e) => e.id).toList(), ['RCA-2', 'RCA-1']);
    });

    test('fetchCities handles string and map city payloads dynamically', () async {
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': [
              'Lahore',
              {'city': 'Karachi'},
              'lahore', // duplicate case-insensitive
              {'name': 'Islamabad'},
            ],
          }),
          200,
        );
      });

      final service = RishtaApiService(
        client: client,
        checkConnectivity: false,
      );

      final cities = await service.fetchCities();
      expect(cities, ['Lahore', 'Karachi', 'Islamabad']);
    });

    test('revealPhone sends ad_id and throws ApiException on failure', () async {
      late Map<String, dynamic> sentBody;
      final client = MockClient((request) async {
        sentBody = jsonDecode(request.body) as Map<String, dynamic>;
        if (sentBody['ad_id'] == 'RCA-000001') {
          return http.Response(
            jsonEncode({'success': true, 'phone': '03001112233'}),
            200,
          );
        }
        return http.Response(
          jsonEncode({
            'success': false,
            'message': 'Phone number is unavailable for this advertisement.',
          }),
          200,
        );
      });

      final service = RishtaApiService(
        client: client,
        checkConnectivity: false,
      );

      final revealed = await service.revealPhone('RCA-000001');
      expect(sentBody['ad_id'], 'RCA-000001');
      expect(revealed.phoneNumber, '03001112233');

      expect(
        () => service.revealPhone('RCA-999999'),
        throwsA(isA<ApiException>()),
      );
    });

    test('submitAd sends JSON payload and parses pending moderation response', () async {
      late Map<String, dynamic> sentBody;
      final client = MockClient((request) async {
        sentBody = jsonDecode(request.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'success': true,
            'message': 'Your advertisement has been submitted for review.',
            'data': {
              'id': 'RCA-000008',
              'status': 'pending',
              'expires_at': '2026-12-09 10:05:05',
            },
          }),
          200,
        );
      });

      final service = RishtaApiService(
        client: client,
        checkConnectivity: false,
      );

      final response = await service.submitAd(
        const AdSubmissionRequest(
          adText: 'Seeking educated match in Rawalpindi.',
          city: 'Rawalpindi',
          gender: 'Female',
          age: 24,
          maritalStatus: 'Never Married',
          phoneNumber: '03001234567',
          phoneConsent: true,
        ),
      );

      expect(sentBody['phone_consent'], isTrue);
      expect(sentBody['city'], 'Rawalpindi');
      expect(response.success, isTrue);
      expect(response.referenceId, 'RCA-000008');
      expect(response.status, 'pending');
    });

    test('throws ApiException on HTTP 500 or malformed JSON', () async {
      final serverErrorClient = MockClient(
        (_) async => http.Response('Internal Server Error', 500),
      );
      final malformedClient = MockClient(
        (_) async => http.Response('<html>not json</html>', 200),
      );

      final errorService = RishtaApiService(
        client: serverErrorClient,
        checkConnectivity: false,
      );
      final malformedService = RishtaApiService(
        client: malformedClient,
        checkConnectivity: false,
      );

      expect(() => errorService.fetchAds(), throwsA(isA<ApiException>()));
      expect(() => malformedService.fetchAds(), throwsA(isA<ApiException>()));
    });
  });
}
