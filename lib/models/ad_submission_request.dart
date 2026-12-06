/// JSON payload sent to POST submit.php.
class AdSubmissionRequest {
  const AdSubmissionRequest({
    required this.adText,
    required this.city,
    required this.gender,
    required this.age,
    required this.maritalStatus,
    required this.phoneNumber,
    required this.phoneConsent,
    this.contactName,
    this.email,
  });

  final String adText;
  final String city;
  final String gender;
  final int age;
  final String maritalStatus;
  final String phoneNumber;
  final bool phoneConsent;
  final String? contactName;
  final String? email;

  Map<String, dynamic> toJson() {
    final payload = <String, dynamic>{
      'ad_text': adText.trim(),
      'city': city.trim(),
      'gender': gender.trim(),
      'age': age,
      'marital_status': maritalStatus.trim(),
      'phone_number': phoneNumber.trim(),
      'phone_consent': phoneConsent,
    };

    final trimmedName = contactName?.trim() ?? '';
    if (trimmedName.isNotEmpty) {
      payload['contact_name'] = trimmedName;
    }

    final trimmedEmail = email?.trim() ?? '';
    if (trimmedEmail.isNotEmpty) {
      payload['email'] = trimmedEmail;
    }

    return payload;
  }
}
