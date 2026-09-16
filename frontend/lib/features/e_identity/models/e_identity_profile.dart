class EIdentityProfile {
  final Map<String, dynamic> personalInfo;
  final Map<String, dynamic> nationalIdentity;
  final Map<String, dynamic> contactInfo;

  const EIdentityProfile({
    required this.personalInfo,
    required this.nationalIdentity,
    required this.contactInfo,
  });

  factory EIdentityProfile.empty() => const EIdentityProfile(
    personalInfo: {},
    nationalIdentity: {},
    contactInfo: {},
  );

  factory EIdentityProfile.fromJson(Map<String, dynamic> json) =>
      EIdentityProfile(
        personalInfo: Map<String, dynamic>.from(json['personalInfo'] ?? {}),
        nationalIdentity: Map<String, dynamic>.from(
          json['nationalIdentity'] ?? {},
        ),
        contactInfo: Map<String, dynamic>.from(json['contactInfo'] ?? {}),
      );

  Map<String, dynamic> toJson() => {
    'personalInfo': personalInfo,
    'nationalIdentity': nationalIdentity,
    'contactInfo': contactInfo,
  };

  String value(Map<String, dynamic> section, String key) {
    final raw = section[key]?.toString() ?? '';
    return raw.length >= 10 && raw[4] == '-' ? raw.substring(0, 10) : raw;
  }
}
