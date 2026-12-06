/// Filter criteria passed to GET ads.php.
class AdFilter {
  const AdFilter({
    this.city = '',
    this.gender = '',
    this.maritalStatus = '',
    this.minAge,
    this.maxAge,
  });

  final String city;
  final String gender;
  final String maritalStatus;
  final int? minAge;
  final int? maxAge;

  static const AdFilter empty = AdFilter();

  bool get isEmpty =>
      city.trim().isEmpty &&
      gender.trim().isEmpty &&
      maritalStatus.trim().isEmpty &&
      minAge == null &&
      maxAge == null;

  bool get isNotEmpty => !isEmpty;

  int get activeFilterCount {
    var count = 0;
    if (city.trim().isNotEmpty) count++;
    if (gender.trim().isNotEmpty) count++;
    if (maritalStatus.trim().isNotEmpty) count++;
    if (minAge != null || maxAge != null) count++;
    return count;
  }

  Map<String, String> toQueryParameters({
    required int page,
    required int limit,
  }) {
    final params = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };
    if (city.trim().isNotEmpty) params['city'] = city.trim();
    if (gender.trim().isNotEmpty) params['gender'] = gender.trim();
    if (maritalStatus.trim().isNotEmpty) {
      params['marital_status'] = maritalStatus.trim();
    }
    if (minAge != null) params['min_age'] = minAge.toString();
    if (maxAge != null) params['max_age'] = maxAge.toString();
    return params;
  }

  AdFilter copyWith({
    String? city,
    String? gender,
    String? maritalStatus,
    int? minAge,
    int? maxAge,
    bool clearMinAge = false,
    bool clearMaxAge = false,
  }) {
    return AdFilter(
      city: city ?? this.city,
      gender: gender ?? this.gender,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      minAge: clearMinAge ? null : (minAge ?? this.minAge),
      maxAge: clearMaxAge ? null : (maxAge ?? this.maxAge),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AdFilter &&
        other.city == city &&
        other.gender == gender &&
        other.maritalStatus == maritalStatus &&
        other.minAge == minAge &&
        other.maxAge == maxAge;
  }

  @override
  int get hashCode => Object.hash(city, gender, maritalStatus, minAge, maxAge);
}
