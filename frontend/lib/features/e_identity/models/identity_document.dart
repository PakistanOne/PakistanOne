class IdentityDocumentItem {
  final String id;
  final String type;
  final String displayName;
  final Map<String, dynamic> extractedData;
  final int fileCount;
  final DateTime? retentionExpiresAt;
  final DateTime? inUseUntil;

  const IdentityDocumentItem({
    required this.id,
    required this.type,
    required this.displayName,
    required this.extractedData,
    required this.fileCount,
    required this.retentionExpiresAt,
    required this.inUseUntil,
  });

  bool get isPermanent => type == 'cnic';
  bool get isExpired => retentionExpiresAt != null && retentionExpiresAt!.isBefore(DateTime.now());

  factory IdentityDocumentItem.fromJson(Map<String, dynamic> json) => IdentityDocumentItem(
    id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
    type: json['type']?.toString() ?? '',
    displayName: json['displayName']?.toString() ?? 'Document',
    extractedData: Map<String, dynamic>.from(json['extractedData'] as Map? ?? const {}),
    fileCount: (json['fileCount'] as num?)?.toInt() ?? 0,
    retentionExpiresAt: DateTime.tryParse(json['retentionExpiresAt']?.toString() ?? ''),
    inUseUntil: DateTime.tryParse(json['inUseUntil']?.toString() ?? ''),
  );

  String maskedValue(String key) {
    final value = extractedData[key]?.toString() ?? '';
    if (value.isEmpty) return '';
    if (key == 'cnic' && value.length >= 5) return '*****-*******-${value[value.length - 1]}';
    if (key.toLowerCase().contains('number') && value.length > 4) {
      return '${List.filled(value.length - 4, '*').join()}${value.substring(value.length - 4)}';
    }
    return value;
  }
}

class DocumentConsentItem {
  final String id;
  final DateTime? expiresAt;
  const DocumentConsentItem({required this.id, required this.expiresAt});
}

class IdentityNotificationItem {
  final String id;
  final String type;
  final String title;
  final String message;
  final String? documentId;
  final DateTime? readAt;
  final DateTime? createdAt;

  const IdentityNotificationItem({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    required this.documentId,
    required this.readAt,
    required this.createdAt,
  });

  bool get isUnread => readAt == null;

  factory IdentityNotificationItem.fromJson(Map<String, dynamic> json) =>
      IdentityNotificationItem(
        id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
        type: json['type']?.toString() ?? '',
        title: json['title']?.toString() ?? 'Document update',
        message: json['message']?.toString() ?? '',
        documentId: json['documentId']?.toString(),
        readAt: DateTime.tryParse(json['readAt']?.toString() ?? ''),
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
      );
}
