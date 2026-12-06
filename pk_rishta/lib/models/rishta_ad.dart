/// Matrimonial classified advertisement returned by GET ads.php.
class RishtaAd {
  const RishtaAd({
    required this.id,
    required this.adText,
    required this.city,
    required this.gender,
    required this.age,
    required this.maritalStatus,
    this.createdAt,
    this.expiresAt,
    this.daysRemaining,
  });

  final String id;
  final String adText;
  final String city;
  final String gender;
  final int? age;
  final String maritalStatus;
  final String? createdAt;
  final String? expiresAt;
  final int? daysRemaining;

  factory RishtaAd.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? json['ad_id'] ?? '';
    final rawText =
        json['ad_text'] ?? json['text'] ?? json['description'] ?? '';
    final rawCity = json['city'] ?? '';
    final rawGender = json['gender'] ?? '';
    final rawMarital = json['marital_status'] ?? '';
    final rawCreated =
        json['created_at'] ?? json['created_date'] ?? json['posted_at'];
    final rawExpires = json['expires_at'] ?? json['expiry_date'];

    return RishtaAd(
      id: rawId.toString().trim(),
      adText: rawText.toString().trim(),
      city: rawCity.toString().trim(),
      gender: rawGender.toString().trim(),
      age: _parseNullableInt(json['age']),
      maritalStatus: rawMarital.toString().trim(),
      createdAt: _parseNullableString(rawCreated),
      expiresAt: _parseNullableString(rawExpires),
      daysRemaining: _parseNullableInt(json['days_remaining']),
    );
  }

  static int? _parseNullableInt(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value.toString().trim());
  }

  static String? _parseNullableString(Object? value) {
    if (value == null) return null;
    final str = value.toString().trim();
    return str.isEmpty ? null : str;
  }
}
