/// Parsed server response from POST submit.php.
class AdSubmissionResponse {
  const AdSubmissionResponse({
    required this.success,
    required this.message,
    this.referenceId,
    this.status,
    this.expiresAt,
  });

  final bool success;
  final String message;
  final String? referenceId;
  final String? status;
  final String? expiresAt;

  factory AdSubmissionResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'];
    Map<String, dynamic>? dataMap;
    if (data is Map<String, dynamic>) {
      dataMap = data;
    } else if (data is Map) {
      dataMap = data.map((k, v) => MapEntry(k.toString(), v));
    }

    String? pickStr(String key) {
      final v = dataMap?[key];
      if (v == null) return null;
      final s = v.toString().trim();
      return s.isEmpty ? null : s;
    }

    return AdSubmissionResponse(
      success: json['success'] == true,
      message: (json['message'] ?? '').toString().trim(),
      referenceId: pickStr('id') ?? pickStr('ad_id'),
      status: pickStr('status'),
      expiresAt: pickStr('expires_at'),
    );
  }
}
