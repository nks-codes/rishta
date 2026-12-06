import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'screens/home_shell.dart';
import 'services/hidden_ads_storage.dart';
import 'services/rishta_api_service.dart';

/// Root MaterialApp widget for Pk Rishta.
class PkRishtaApp extends StatefulWidget {
  const PkRishtaApp({
    super.key,
    this.apiService,
    this.hiddenAdsStorage,
  });

  final RishtaApiService? apiService;
  final HiddenAdsStorage? hiddenAdsStorage;

  @override
  State<PkRishtaApp> createState() => _PkRishtaAppState();
}

class _PkRishtaAppState extends State<PkRishtaApp> {
  late final RishtaApiService _apiService;
  late final HiddenAdsStorage _hiddenAdsStorage;
  late final bool _ownsApiService;

  @override
  void initState() {
    super.initState();
    _ownsApiService = widget.apiService == null;
    _apiService = widget.apiService ?? RishtaApiService();
    _hiddenAdsStorage = widget.hiddenAdsStorage ?? HiddenAdsStorage();
  }

  @override
  void dispose() {
    if (_ownsApiService) {
      _apiService.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: ThemeMode.system,
      home: HomeShell(
        apiService: _apiService,
        hiddenAdsStorage: _hiddenAdsStorage,
      ),
    );
  }
}
