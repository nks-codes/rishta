import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pk_rishta/app.dart';
import 'package:pk_rishta/services/hidden_ads_storage.dart';
import 'package:pk_rishta/services/rishta_api_service.dart';

class _InMemoryHiddenAdsStorage extends HiddenAdsStorage {
  final Set<String> _ids = {};

  @override
  Future<Set<String>> loadHiddenAdIds() async => Set<String>.from(_ids);

  @override
  Future<void> hideAd(String adId) async => _ids.add(adId);

  @override
  Future<void> unhideAd(String adId) async => _ids.remove(adId);

  @override
  Future<void> clearAllHiddenAds() async => _ids.clear();
}

void main() {
  testWidgets('renders 3 tabs, hides phone until Reveal Phone tap, and filters on Apply', (tester) async {
    var adsFetchCount = 0;
    final client = MockClient((request) async {
      if (request.url.path.endsWith('cities.php')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'data': ['Lahore', 'Karachi'],
          }),
          200,
        );
      }
      if (request.url.path.endsWith('ads.php')) {
        adsFetchCount++;
        return http.Response(
          jsonEncode({
            'success': true,
            'pagination': {
              'current_page': 1,
              'per_page': 20,
              'total_ads': 1,
              'total_pages': 1,
            },
            'data': [
              {
                'id': 'RCA-100',
                'ad_text': 'Respectable family seeking match in Lahore.',
                'city': 'Lahore',
                'gender': 'Male',
                'age': 29,
                'marital_status': 'Never Married',
                'created_at': '2026-12-01 09:00:00',
                'expires_at': '2026-12-08 09:00:00',
                'days_remaining': 7,
              },
            ],
          }),
          200,
        );
      }
      if (request.url.path.endsWith('reveal-phone.php')) {
        return http.Response(
          jsonEncode({
            'success': true,
            'phone': '03009998877',
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    final apiService = RishtaApiService(
      client: client,
      checkConnectivity: false,
    );

    await tester.pumpWidget(
      PkRishtaApp(
        apiService: apiService,
        hiddenAdsStorage: _InMemoryHiddenAdsStorage(),
      ),
    );
    await tester.pumpAndSettle();

    // 3 bottom navigation tabs present
    expect(find.text('Browse'), findsOneWidget);
    expect(find.text('Post Ad'), findsOneWidget);
    expect(find.text('More'), findsOneWidget);

    // Classified card rendered without exposing phone number upfront
    expect(find.text('Ad #RCA-100'), findsOneWidget);
    expect(find.text('Respectable family seeking match in Lahore.'), findsOneWidget);
    expect(find.text('03009998877'), findsNothing);
    expect(find.text('Reveal Phone'), findsOneWidget);

    // Tapping Reveal Phone fetches and displays the phone number
    await tester.tap(find.text('Reveal Phone'));
    await tester.pumpAndSettle();
    expect(find.text('03009998877'), findsOneWidget);

    // Open Filter sheet and select Male without triggering intermediate API fetch
    final initialCount = adsFetchCount;
    await tester.tap(find.text('Filters'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Male').last);
    await tester.pumpAndSettle();
    expect(adsFetchCount, initialCount);

    // Only triggers API fetch when Apply Filters is pressed
    await tester.tap(find.text('Apply Filters'));
    await tester.pumpAndSettle();
    expect(adsFetchCount, initialCount + 1);

    // Navigate to Post Ad and More tabs
    await tester.tap(find.text('Post Ad'));
    await tester.pumpAndSettle();
    expect(find.text('Post Rishta Ad'), findsOneWidget);
    expect(find.text('300 chars left'), findsOneWidget);

    await tester.tap(find.text('More'));
    await tester.pumpAndSettle();
    expect(find.text('About Pk Rishta'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Safety Guidelines'), findsOneWidget);
  });

  testWidgets('shows Retry button on network error and enforces consent on Post Ad', (tester) async {
    var shouldFail = true;
    final client = MockClient((request) async {
      if (request.url.path.endsWith('cities.php')) {
        return http.Response(jsonEncode({'success': true, 'data': []}), 200);
      }
      if (request.url.path.endsWith('ads.php')) {
        if (shouldFail) {
          return http.Response('Service Unavailable', 503);
        }
        return http.Response(
          jsonEncode({
            'success': true,
            'pagination': {
              'current_page': 1,
              'per_page': 20,
              'total_ads': 0,
              'total_pages': 0,
            },
            'data': [],
          }),
          200,
        );
      }
      return http.Response('{}', 404);
    });

    final apiService = RishtaApiService(
      client: client,
      checkConnectivity: false,
    );

    await tester.pumpWidget(
      PkRishtaApp(
        apiService: apiService,
        hiddenAdsStorage: _InMemoryHiddenAdsStorage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Unable to load advertisements'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('No active rishta ads available'), findsOneWidget);

    // Switch to Post Ad and verify explicit phone consent validation error
    await tester.tap(find.text('Post Ad'));
    await tester.pumpAndSettle();

    final submitBtn = find.text('Review & Submit Ad');
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(
      find.text('You must accept public phone display consent to submit.'),
      findsOneWidget,
    );
  });
}
