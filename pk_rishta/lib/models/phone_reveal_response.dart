/// Parsed server response from POST reveal-phone.php.
class PhoneRevealResponse {
  const PhoneRevealResponse({
    required this.success,
    required this.message,
    this.phoneNumber,
  });

  final bool success;
  final String message;
  final String? phoneNumber;

  factory PhoneRevealResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    Map<String, dynamic>? dataMap;
    if (data is Map<String, dynamic>) {
      dataMap = data;
    } else if (data is Map) {
      dataMap = data.map((k, v) => MapEntry(k.toString(), v));
    }

    final rawPhone = json['phone'] ??
        json['phone_number'] ??
        dataMap?['phone'] ??
        dataMap?['phone_number'];

    final phoneStr = rawPhone?.toString().trim();
    final hasPhone = phoneStr != null && phoneStr.isNotEmpty;

    return PhoneRevealResponse(
      success: json['success'] == true && hasPhone,
      message: (json['message'] ?? '').toString().trim(),
      phoneNumber: hasPhone ? phoneStr : null,
    );
  }
}
