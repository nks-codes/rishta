import 'package:flutter_test/flutter_test.dart';
import 'package:pk_rishta/models/ad_filter.dart';
import 'package:pk_rishta/models/ad_submission_response.dart';
import 'package:pk_rishta/models/ads_page_response.dart';
import 'package:pk_rishta/models/phone_reveal_response.dart';
import 'package:pk_rishta/models/rishta_ad.dart';

void main() {
  group('RishtaAd.fromJson', () {
    test('parses complete ad record safely', () {
      final ad = RishtaAd.fromJson({
        'id': 'RCA-000101',
        'ad_text': 'Educated family seeking match in Lahore.',
        'city': 'Lahore',
        'gender': 'Female',
        'age': '26',
        'marital_status': 'Never Married',
        'created_at': '2026-12-01 10:00:00',
        'expires_at': '2026-12-08 10:00:00',
        'days_remaining': 7,
      });

      expect(ad.id, 'RCA-000101');
      expect(ad.adText, 'Educated family seeking match in Lahore.');
      expect(ad.city, 'Lahore');
      expect(ad.gender, 'Female');
      expect(ad.age, 26);
      expect(ad.maritalStatus, 'Never Married');
      expect(ad.createdAt, '2026-12-01 10:00:00');
      expect(ad.expiresAt, '2026-12-08 10:00:00');
      expect(ad.daysRemaining, 7);
    });

    test('handles missing and nullable fields gracefully', () {
      final ad = RishtaAd.fromJson({
        'ad_id': 42,
        'ad_text': null,
        'age': null,
        'days_remaining': null,
      });

      expect(ad.id, '42');
      expect(ad.adText, '');
      expect(ad.age, isNull);
      expect(ad.daysRemaining, isNull);
    });
  });

  group('AdsPageResponse.fromJson', () {
    test('preserves server list ordering and pagination metadata', () {
      final res = AdsPageResponse.fromJson(
        {
          'success': true,
          'message': 'Advertisements retrieved successfully.',
          'pagination': {
            'current_page': 1,
            'per_page': 20,
            'total_ads': 25,
            'total_pages': 2,
          },
          'data': [
            {'id': 'RCA-000010', 'ad_text': 'First'},
            {'id': 'RCA-000003', 'ad_text': 'Second'},
          ],
        },
        requestedPage: 1,
        requestedLimit: 20,
      );

      expect(res.success, isTrue);
      expect(res.pagination.hasMore, isTrue);
      expect(res.ads.map((a) => a.id).toList(), ['RCA-000010', 'RCA-000003']);
    });
  });

  group('AdFilter', () {
    test('builds query parameters only for non-empty fields', () {
      const filter = AdFilter(
        city: 'Karachi',
        gender: 'Male',
        minAge: 24,
        maxAge: 34,
        maritalStatus: 'Never Married',
      );

      final params = filter.toQueryParameters(page: 2, limit: 20);
      expect(params, {
        'page': '2',
        'limit': '20',
        'city': 'Karachi',
        'gender': 'Male',
        'marital_status': 'Never Married',
        'min_age': '24',
        'max_age': '34',
      });
    });
  });

  group('Submission and Reveal Responses', () {
    test('parses verified submit.php response structure', () {
      final res = AdSubmissionResponse.fromJson({
        'success': true,
        'message': 'Your advertisement has been submitted for review.',
        'data': {
          'id': 'RCA-000008',
          'status': 'pending',
          'expires_at': '2026-12-09 10:05:05',
        },
      });

      expect(res.success, isTrue);
      expect(res.referenceId, 'RCA-000008');
      expect(res.status, 'pending');
      expect(res.expiresAt, '2026-12-09 10:05:05');
    });

    test('parses reveal-phone.php top-level and nested phone keys', () {
      final topLevel = PhoneRevealResponse.fromJson({
        'success': true,
        'phone': '03001234567',
      });
      final nested = PhoneRevealResponse.fromJson({
        'success': true,
        'data': {'phone_number': '+923001234567'},
      });
      final missing = PhoneRevealResponse.fromJson({
        'success': false,
        'message': 'Phone number is unavailable for this advertisement.',
      });

      expect(topLevel.success, isTrue);
      expect(topLevel.phoneNumber, '03001234567');
      expect(nested.success, isTrue);
      expect(nested.phoneNumber, '+923001234567');
      expect(missing.success, isFalse);
      expect(missing.phoneNumber, isNull);
    });
  });
}
