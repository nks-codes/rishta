import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';

/// Persists advertisement IDs hidden locally on this device.
///
/// Hiding an advertisement removes it only from the local user's browse feed
/// and does not alter data on the Biah.pk server.
class HiddenAdsStorage {
  Future<Set<String>> loadHiddenAdIds() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList(AppConstants.hiddenAdsPrefsKey) ?? const [];
    return list.where((id) => id.trim().isNotEmpty).toSet();
  }

  Future<void> hideAd(String adId) async {
    final trimmed = adId.trim();
    if (trimmed.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final current =
        (prefs.getStringList(AppConstants.hiddenAdsPrefsKey) ?? const [])
            .toSet();
    current.add(trimmed);
    await prefs.setStringList(AppConstants.hiddenAdsPrefsKey, current.toList());
  }

  Future<void> unhideAd(String adId) async {
    final trimmed = adId.trim();
    if (trimmed.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final current =
        (prefs.getStringList(AppConstants.hiddenAdsPrefsKey) ?? const [])
            .toSet();
    current.remove(trimmed);
    await prefs.setStringList(AppConstants.hiddenAdsPrefsKey, current.toList());
  }

  Future<void> clearAllHiddenAds() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.hiddenAdsPrefsKey);
  }
}
