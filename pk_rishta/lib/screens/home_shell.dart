import 'package:flutter/material.dart';

import '../services/hidden_ads_storage.dart';
import '../services/rishta_api_service.dart';
import 'browse_screen.dart';
import 'more_screen.dart';
import 'post_ad_screen.dart';

/// Root 3-tab bottom navigation shell: Browse, Post Ad, and More.
class HomeShell extends StatefulWidget {
  const HomeShell({
    super.key,
    required this.apiService,
    required this.hiddenAdsStorage,
  });

  final RishtaApiService apiService;
  final HiddenAdsStorage hiddenAdsStorage;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _currentIndex = 0;

  void _switchTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      BrowseScreen(
        apiService: widget.apiService,
        hiddenAdsStorage: widget.hiddenAdsStorage,
        onSwitchToPostAd: () => _switchTab(1),
      ),
      PostAdScreen(
        apiService: widget.apiService,
      ),
      MoreScreen(
        hiddenAdsStorage: widget.hiddenAdsStorage,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Theme.of(context).dividerColor,
              width: 1,
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: _switchTab,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.newspaper_outlined),
              selectedIcon: Icon(Icons.newspaper_rounded),
              label: 'Browse',
            ),
            NavigationDestination(
              icon: Icon(Icons.add_box_outlined),
              selectedIcon: Icon(Icons.add_box_rounded),
              label: 'Post Ad',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_rounded),
              selectedIcon: Icon(Icons.menu_open_rounded),
              label: 'More',
            ),
          ],
        ),
      ),
    );
  }
}
