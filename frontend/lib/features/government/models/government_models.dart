class GovernmentFee {
  final String tier;
  final num amount;
  final String currency;

  const GovernmentFee({
    required this.tier,
    required this.amount,
    required this.currency,
  });

  factory GovernmentFee.fromJson(Map<String, dynamic> json) => GovernmentFee(
    tier: json['tier']?.toString() ?? '',
    amount: json['amount'] as num? ?? 0,
    currency: json['currency']?.toString() ?? 'PKR',
  );
}

class GovernmentServiceItem {
  final String id;
  final String title;
  final String department;
  final String category;
  final String serviceType;
  final String shortDescription;
  final String description;
  final List<String> eligibility;
  final List<String> requiredDocuments;
  final List<GovernmentFee> fees;
  final int? processingMin;
  final int? processingMax;
  final String processingUnit;
  final List<String> workflow;
  final String officialLink;
  final String contactEmail;
  final String dataSource;

  const GovernmentServiceItem({
    required this.id,
    required this.title,
    required this.department,
    required this.category,
    required this.serviceType,
    required this.shortDescription,
    required this.description,
    required this.eligibility,
    required this.requiredDocuments,
    required this.fees,
    required this.processingMin,
    required this.processingMax,
    required this.processingUnit,
    required this.workflow,
    required this.officialLink,
    required this.contactEmail,
    required this.dataSource,
  });

  bool get isTransactional => serviceType == 'transactional';

  factory GovernmentServiceItem.fromJson(Map<String, dynamic> json) {
    final processing =
        json['processingTime'] as Map<String, dynamic>? ?? const {};
    List<String> strings(String key) => (json[key] as List? ?? const [])
        .map((value) => value.toString())
        .toList();
    return GovernmentServiceItem(
      id: json['serviceId']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      department: json['department']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      serviceType: json['serviceType']?.toString() ?? 'informational',
      shortDescription: json['shortDescription']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      eligibility: strings('eligibility'),
      requiredDocuments: strings('requiredDocuments'),
      fees: (json['fees'] as List? ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(GovernmentFee.fromJson)
          .toList(),
      processingMin: (processing['min'] as num?)?.toInt(),
      processingMax: (processing['max'] as num?)?.toInt(),
      processingUnit: processing['unit']?.toString() ?? '',
      workflow: strings('workflow'),
      officialLink: json['officialLink']?.toString() ?? '',
      contactEmail: (json['contactEmail'] ?? json['email'])?.toString() ?? '',
      dataSource: json['dataSource']?.toString() ?? 'seed',
    );
  }
}

class GovernmentOfficeItem {
  final String id;
  final String name;
  final String address;
  final String city;
  final String province;
  final double latitude;
  final double longitude;
  final String phone;
  final double distanceKm;
  final bool isOpen;
  final bool hoursKnown;
  final String locationStatus;
  final int? estimatedWaitTime;
  final String insiderTip;

  const GovernmentOfficeItem({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.province,
    required this.latitude,
    required this.longitude,
    required this.phone,
    required this.distanceKm,
    required this.isOpen,
    this.hoursKnown = false,
    this.locationStatus = '',
    required this.estimatedWaitTime,
    required this.insiderTip,
  });

  bool get hasApproximateLocation => locationStatus == 'approximate';

  String get displayAddress {
    final normalized = address.toLowerCase();
    return [
      address,
      for (final region in [city, province])
        if (!normalized.contains(region.toLowerCase())) region,
    ].where((part) => part.isNotEmpty).join(', ');
  }

  factory GovernmentOfficeItem.fromJson(Map<String, dynamic> json) {
    final location = json['location'] as Map<String, dynamic>? ?? const {};
    return GovernmentOfficeItem(
      id: json['_id']?.toString() ?? '',
      name: (json['name']?.toString() ?? 'Government office').replaceFirst(
        RegExp(r'^DEMO\s*-\s*', caseSensitive: false),
        '',
      ),
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      province: json['province']?.toString() ?? '',
      latitude: (location['lat'] as num?)?.toDouble() ?? 0,
      longitude: (location['lng'] as num?)?.toDouble() ?? 0,
      phone: json['phone']?.toString() ?? '',
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0,
      isOpen: json['isOpen'] == true,
      hoursKnown: (json['openingHours'] as List?)?.isNotEmpty == true,
      locationStatus: json['locationStatus']?.toString() ?? '',
      estimatedWaitTime: (json['estimatedWaitTime'] as num?)?.toInt(),
      insiderTip: _cleanOfficeTip(json['insiderTip']?.toString() ?? ''),
    );
  }
}

String _cleanOfficeTip(String raw) {
  final value = raw
      .replaceFirst(RegExp(r'^Demo listing:\s*', caseSensitive: false), '')
      .trim();
  if (value.startsWith(
        'Confirm the service and opening hours before visiting.',
      ) ||
      value.startsWith(
        'confirm location, capability, accessibility and opening hours',
      )) {
    return '';
  }
  return value;
}

class GovernmentApplicationItem {
  final String id;
  final String serviceId;
  final String trackingId;
  final String status;
  final List<String> workflow;
  final DateTime? createdAt;

  const GovernmentApplicationItem({
    required this.id,
    required this.serviceId,
    required this.trackingId,
    required this.status,
    required this.workflow,
    required this.createdAt,
  });

  factory GovernmentApplicationItem.fromJson(Map<String, dynamic> json) =>
      GovernmentApplicationItem(
        id: json['_id']?.toString() ?? '',
        serviceId: json['serviceId']?.toString() ?? '',
        trackingId: json['trackingId']?.toString() ?? '',
        status: json['status']?.toString() ?? '',
        workflow: (json['workflowSnapshot'] as List? ?? const [])
            .map((value) => value.toString())
            .toList(),
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      );
}

class GovernmentDocumentRequirement {
  final String type;
  final String label;
  final bool permanent;
  const GovernmentDocumentRequirement({
    required this.type,
    required this.label,
    required this.permanent,
  });
  factory GovernmentDocumentRequirement.fromJson(Map<String, dynamic> json) =>
      GovernmentDocumentRequirement(
        type: json['type']?.toString() ?? '',
        label: json['label']?.toString() ?? 'Document',
        permanent: json['permanent'] == true,
      );
}

class GovernmentApplicationField {
  final String key;
  final String label;
  final String placeholder;
  final List<String> options;
  const GovernmentApplicationField({
    required this.key,
    required this.label,
    required this.placeholder,
    required this.options,
  });
  factory GovernmentApplicationField.fromJson(Map<String, dynamic> json) =>
      GovernmentApplicationField(
        key: json['key']?.toString() ?? '',
        label: json['label']?.toString() ?? '',
        placeholder: json['placeholder']?.toString() ?? '',
        options: (json['options'] as List? ?? const [])
            .map((value) => value.toString())
            .toList(),
      );
}

class GovernmentApplicationRequirements {
  final List<GovernmentDocumentRequirement> documents;
  final List<GovernmentApplicationField> fields;
  const GovernmentApplicationRequirements({
    required this.documents,
    required this.fields,
  });
  factory GovernmentApplicationRequirements.fromJson(
    Map<String, dynamic> json,
  ) => GovernmentApplicationRequirements(
    documents: (json['documents'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(GovernmentDocumentRequirement.fromJson)
        .toList(),
    fields: (json['fields'] as List? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(GovernmentApplicationField.fromJson)
        .toList(),
  );
}
