import 'rishta_ad.dart';

/// Pagination metadata returned by GET ads.php.
class PaginationInfo {
  const PaginationInfo({
    required this.currentPage,
    required this.perPage,
    required this.totalAds,
    required this.totalPages,
  });

  final int currentPage;
  final int perPage;
  final int totalAds;
  final int totalPages;

  bool get hasMore => currentPage < totalPages;

  factory PaginationInfo.fromJson(
    Map<String, dynamic>? json, {
    required int fallbackPage,
    required int fallbackPerPage,
    required int itemCount,
  }) {
    if (json == null) {
      return PaginationInfo(
        currentPage: fallbackPage,
        perPage: fallbackPerPage,
        totalAds: itemCount,
        totalPages: itemCount >= fallbackPerPage ? fallbackPage + 1 : fallbackPage,
      );
    }

    final currentPage = _toInt(json['current_page']) ?? fallbackPage;
    final perPage = _toInt(json['per_page']) ?? fallbackPerPage;
    final totalAds = _toInt(json['total_ads']) ?? itemCount;
    final totalPages = _toInt(json['total_pages']) ??
        (perPage > 0 ? (totalAds / perPage).ceil() : 0);

    return PaginationInfo(
      currentPage: currentPage,
      perPage: perPage,
      totalAds: totalAds,
      totalPages: totalPages,
    );
  }

  static int? _toInt(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString().trim());
  }
}

/// Complete parsed response from GET ads.php.
class AdsPageResponse {
  const AdsPageResponse({
    required this.success,
    required this.message,
    required this.ads,
    required this.pagination,
  });

  final bool success;
  final String message;
  final List<RishtaAd> ads;
  final PaginationInfo pagination;

  factory AdsPageResponse.fromJson(
    Map<String, dynamic> json, {
    required int requestedPage,
    required int requestedLimit,
  }) {
    final rawData = json['data'];
    final parsedAds = <RishtaAd>[];
    if (rawData is List) {
      for (final item in rawData) {
        if (item is Map<String, dynamic>) {
          parsedAds.add(RishtaAd.fromJson(item));
        } else if (item is Map) {
          parsedAds.add(
            RishtaAd.fromJson(
              item.map((k, v) => MapEntry(k.toString(), v)),
            ),
          );
        }
      }
    }

    final rawPagination = json['pagination'];
    Map<String, dynamic>? paginationMap;
    if (rawPagination is Map<String, dynamic>) {
      paginationMap = rawPagination;
    } else if (rawPagination is Map) {
      paginationMap = rawPagination.map((k, v) => MapEntry(k.toString(), v));
    }

    return AdsPageResponse(
      success: json['success'] == true,
      message: (json['message'] ?? '').toString().trim(),
      ads: parsedAds,
      pagination: PaginationInfo.fromJson(
        paginationMap,
        fallbackPage: requestedPage,
        fallbackPerPage: requestedLimit,
        itemCount: parsedAds.length,
      ),
    );
  }
}
