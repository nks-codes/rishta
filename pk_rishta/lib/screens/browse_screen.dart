import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/config/api_config.dart';
import '../core/constants/app_constants.dart';
import '../core/theme/app_theme.dart';
import '../models/ad_filter.dart';
import '../models/ads_page_response.dart';
import '../models/rishta_ad.dart';
import '../services/api_exception.dart';
import '../services/hidden_ads_storage.dart';
import '../services/rishta_api_service.dart';
import '../widgets/ad_filter_sheet.dart';
import '../widgets/classified_ad_card.dart';
import '../widgets/report_ad_sheet.dart';
import '../widgets/state_views.dart';

/// Main Browse tab displaying newspaper-style rishta classifieds from Biah.pk.
class BrowseScreen extends StatefulWidget {
  const BrowseScreen({
    super.key,
    required this.apiService,
    required this.hiddenAdsStorage,
    required this.onSwitchToPostAd,
  });

  final RishtaApiService apiService;
  final HiddenAdsStorage hiddenAdsStorage;
  final VoidCallback onSwitchToPostAd;

  @override
  State<BrowseScreen> createState() => _BrowseScreenState();
}

class _BrowseScreenState extends State<BrowseScreen> {
  final ScrollController _scrollController = ScrollController();

  final List<RishtaAd> _ads = [];
  PaginationInfo? _pagination;
  AdFilter _activeFilter = AdFilter.empty;

  List<String> _cities = [];
  bool _isLoadingCities = false;
  String? _citiesError;

  Set<String> _hiddenAdIds = {};
  final Map<String, String> _revealedPhones = {};
  final Map<String, String> _revealErrors = {};
  final Set<String> _revealingAdIds = {};

  bool _isInitialLoading = true;
  bool _isLoadingMore = false;
  String? _initialError;
  String? _loadMoreError;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _initialize();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initialize() async {
    final hidden = await widget.hiddenAdsStorage.loadHiddenAdIds();
    if (!mounted) return;
    setState(() => _hiddenAdIds = hidden);
    await Future.wait([
      _fetchFirstPage(),
      _loadCities(),
    ]);
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (currentScroll >= maxScroll - 240) {
      _loadNextPage();
    }
  }

  Future<List<String>> _loadCities() async {
    setState(() {
      _isLoadingCities = true;
      _citiesError = null;
    });
    try {
      final fetched = await widget.apiService.fetchCities();
      if (!mounted) return fetched;
      setState(() {
        _cities = fetched;
        _isLoadingCities = false;
      });
      return fetched;
    } on ApiException catch (e) {
      if (!mounted) return const [];
      setState(() {
        _isLoadingCities = false;
        _citiesError = e.message;
      });
      return const [];
    } catch (_) {
      if (!mounted) return const [];
      setState(() {
        _isLoadingCities = false;
        _citiesError = 'Could not load cities.';
      });
      return const [];
    }
  }

  Future<void> _fetchFirstPage({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _isInitialLoading = true;
        _initialError = null;
        _loadMoreError = null;
      });
    } else {
      setState(() {
        _initialError = null;
        _loadMoreError = null;
      });
    }

    try {
      final response = await widget.apiService.fetchAds(
        page: 1,
        limit: ApiConfig.defaultPageSize,
        filter: _activeFilter,
      );
      if (!mounted) return;
      setState(() {
        _ads
          ..clear()
          ..addAll(response.ads);
        _pagination = response.pagination;
        _isInitialLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isInitialLoading = false;
        if (_ads.isEmpty) {
          _initialError = e.message;
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.message)),
          );
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isInitialLoading = false;
        if (_ads.isEmpty) {
          _initialError = 'An unexpected error occurred while loading ads.';
        }
      });
    }
  }

  Future<void> _loadNextPage() async {
    if (_isInitialLoading || _isLoadingMore) return;
    final pagination = _pagination;
    if (pagination == null || !pagination.hasMore) return;

    setState(() {
      _isLoadingMore = true;
      _loadMoreError = null;
    });

    try {
      final response = await widget.apiService.fetchAds(
        page: pagination.currentPage + 1,
        limit: ApiConfig.defaultPageSize,
        filter: _activeFilter,
      );
      if (!mounted) return;
      setState(() {
        final existingIds = _ads.map((a) => a.id).toSet();
        for (final ad in response.ads) {
          if (ad.id.isEmpty || existingIds.add(ad.id)) {
            _ads.add(ad);
          }
        }
        _pagination = response.pagination;
        _isLoadingMore = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoadingMore = false;
        _loadMoreError = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingMore = false;
        _loadMoreError = 'Could not load more advertisements.';
      });
    }
  }

  Future<void> _openFilterSheet() async {
    final result = await showModalBottomSheet<AdFilter>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) => AdFilterSheet(
        initialFilter: _activeFilter,
        cities: _cities,
        isLoadingCities: _isLoadingCities,
        citiesError: _citiesError,
        onRefreshCities: _loadCities,
      ),
    );

    if (!mounted || result == null) return;
    if (result == _activeFilter) return;

    setState(() {
      _activeFilter = result;
      _ads.clear();
    });
    await _fetchFirstPage();
  }

  Future<void> _clearFilters() async {
    setState(() {
      _activeFilter = AdFilter.empty;
      _ads.clear();
    });
    await _fetchFirstPage();
  }

  Future<void> _revealPhone(RishtaAd ad) async {
    if (_revealingAdIds.contains(ad.id)) return;
    setState(() {
      _revealingAdIds.add(ad.id);
      _revealErrors.remove(ad.id);
    });

    try {
      final result = await widget.apiService.revealPhone(ad.id);
      if (!mounted) return;
      setState(() {
        _revealingAdIds.remove(ad.id);
        if (result.phoneNumber != null) {
          _revealedPhones[ad.id] = result.phoneNumber!;
        }
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _revealingAdIds.remove(ad.id);
        _revealErrors[ad.id] = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _revealingAdIds.remove(ad.id);
        _revealErrors[ad.id] = 'Could not retrieve the phone number.';
      });
    }
  }

  Future<void> _dialPhone(String phoneNumber) async {
    final sanitized = phoneNumber.replaceAll(RegExp(r'[^\d+]'), '');
    if (sanitized.isEmpty) return;
    final uri = Uri(scheme: 'tel', path: sanitized);
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!mounted) return;
    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No phone dialer app is available on this device.'),
        ),
      );
    }
  }

  Future<void> _hideAd(RishtaAd ad) async {
    if (ad.id.isEmpty) return;
    await widget.hiddenAdsStorage.hideAd(ad.id);
    if (!mounted) return;
    setState(() => _hiddenAdIds.add(ad.id));

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(
          'Hidden on this device only. This does not remove the ad from Biah.pk.',
        ),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            await widget.hiddenAdsStorage.unhideAd(ad.id);
            if (!mounted) return;
            setState(() => _hiddenAdIds.remove(ad.id));
          },
        ),
      ),
    );
  }

  Future<void> _restoreHiddenAds() async {
    await widget.hiddenAdsStorage.clearAllHiddenAds();
    if (!mounted) return;
    setState(() => _hiddenAdIds.clear());
  }

  Future<void> _openReportSheet(RishtaAd ad) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (context) => ReportAdSheet(ad: ad),
    );
  }

  String _activeFilterSummary() {
    final parts = <String>[];
    if (_activeFilter.city.isNotEmpty) parts.add(_activeFilter.city);
    if (_activeFilter.gender.isNotEmpty) parts.add(_activeFilter.gender);
    if (_activeFilter.minAge != null || _activeFilter.maxAge != null) {
      final minLabel = _activeFilter.minAge?.toString() ?? '${AppConstants.minAge}';
      final maxLabel = _activeFilter.maxAge?.toString() ?? '${AppConstants.maxAge}';
      parts.add('Age $minLabel–$maxLabel');
    }
    if (_activeFilter.maritalStatus.isNotEmpty) {
      parts.add(_activeFilter.maritalStatus);
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final muted = isDark ? AppTheme.darkMutedInk : AppTheme.lightMutedInk;

    final visibleAds = _ads
        .where((ad) => ad.id.isEmpty || !_hiddenAdIds.contains(ad.id))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/images/pk_rishta_mark.png',
                width: 28,
                height: 28,
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  AppConstants.appName,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                Text(
                  'Biah.pk Classifieds · 18+',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: muted,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: TextButton.icon(
              onPressed: _openFilterSheet,
              icon: const Icon(Icons.tune_rounded, size: 19),
              label: Text(
                _activeFilter.activeFilterCount > 0
                    ? 'Filters (${_activeFilter.activeFilterCount})'
                    : 'Filters',
              ),
              style: TextButton.styleFrom(
                foregroundColor: _activeFilter.isNotEmpty
                    ? AppTheme.deepRose
                    : theme.colorScheme.onSurface,
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(_activeFilter.isNotEmpty ? 43 : 1),
          child: Column(
            children: [
              if (_activeFilter.isNotEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  color: isDark ? AppTheme.darkSurface : AppTheme.roseTint,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Active: ${_activeFilterSummary()}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isDark ? AppTheme.darkInk : AppTheme.deepRose,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _clearFilters,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: const Size(0, 28),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                ),
              const Divider(),
            ],
          ),
        ),
      ),
      body: _buildBody(visibleAds, theme, isDark, muted),
    );
  }

  Widget _buildBody(
    List<RishtaAd> visibleAds,
    ThemeData theme,
    bool isDark,
    Color muted,
  ) {
    if (_isInitialLoading) {
      return const LoadingStateView();
    }

    if (_initialError != null && _ads.isEmpty) {
      return ErrorStateView(
        message: _initialError!,
        onRetry: () => _fetchFirstPage(),
      );
    }

    if (visibleAds.isEmpty) {
      if (_ads.isNotEmpty && visibleAds.isEmpty) {
        return EmptyStateView(
          title: 'All loaded ads are hidden on this device',
          description:
              'You hid the advertisements currently fetched on this page. You can restore hidden ads or load more listings.',
          primaryLabel: 'Restore hidden ads',
          onPrimaryPressed: _restoreHiddenAds,
          secondaryLabel:
              (_pagination?.hasMore ?? false) ? 'Load more ads' : 'Refresh',
          onSecondaryPressed: (_pagination?.hasMore ?? false)
              ? _loadNextPage
              : () => _fetchFirstPage(),
        );
      }

      if (_activeFilter.isNotEmpty) {
        return EmptyStateView(
          title: 'No matching ads found',
          description:
              'No approved rishta advertisements matched your selected filters. Try clearing or widening your criteria.',
          primaryLabel: 'Clear Filters',
          onPrimaryPressed: _clearFilters,
          secondaryLabel: 'Refresh',
          onSecondaryPressed: () => _fetchFirstPage(),
        );
      }

      return EmptyStateView(
        title: 'No active rishta ads available',
        description:
            'There are currently no approved advertisements published on Biah.pk. Pull down to check again or submit an ad for review.',
        primaryLabel: 'Refresh Listings',
        onPrimaryPressed: () => _fetchFirstPage(),
        secondaryLabel: 'Post a Free Ad',
        onSecondaryPressed: widget.onSwitchToPostAd,
      );
    }

    final hasMore = _pagination?.hasMore ?? false;
    final totalAds = _pagination?.totalAds ?? visibleAds.length;

    return RefreshIndicator(
      color: AppTheme.primaryRose,
      onRefresh: () => _fetchFirstPage(showLoader: false),
      child: ListView.separated(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
        itemCount: visibleAds.length + 2,
        separatorBuilder: (_, index) {
          if (index == 0) return const SizedBox(height: 10);
          return const SizedBox(height: 12);
        },
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Text(
                'Showing ${visibleAds.length} of $totalAds approved classifieds',
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            );
          }

          if (index == visibleAds.length + 1) {
            return _buildPaginationFooter(hasMore, theme, muted);
          }

          final ad = visibleAds[index - 1];
          return ClassifiedAdCard(
            ad: ad,
            isRevealingPhone: _revealingAdIds.contains(ad.id),
            revealedPhone: _revealedPhones[ad.id],
            revealError: _revealErrors[ad.id],
            onRevealPhone: () => _revealPhone(ad),
            onDialPhone: _dialPhone,
            onHideAd: () => _hideAd(ad),
            onReportAd: () => _openReportSheet(ad),
          );
        },
      ),
    );
  }

  Widget _buildPaginationFooter(bool hasMore, ThemeData theme, Color muted) {
    if (_isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppTheme.primaryRose,
            ),
          ),
        ),
      );
    }

    if (_loadMoreError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text(
              _loadMoreError!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppTheme.errorCrimson,
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: _loadNextPage,
              child: const Text('Retry loading more'),
            ),
          ],
        ),
      );
    }

    if (hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: _loadNextPage,
            child: const Text('Load More Ads'),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: Text(
          'End of listings',
          style: theme.textTheme.bodySmall?.copyWith(color: muted),
        ),
      ),
    );
  }
}
