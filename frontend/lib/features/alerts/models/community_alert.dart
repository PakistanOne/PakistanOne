import 'package:latlong2/latlong.dart';

const verificationLabels = {
  'confirmed': 'Confirmed',
  'unsure': 'Unsure',
  'rejected': 'Rejected',
};

class CommunityAlert {
  CommunityAlert.fromJson(Map<String, dynamic> json)
    : id = json['id'] as String,
      title = json['title'] as String,
      description = json['description'] as String,
      category = json['category'] as String,
      status = json['status'] as String,
      rejectionReason = json['rejectionReason'] as String?,
      kind = json['kind'] as String? ?? '',
      isOwn = json['isOwn'] == true,
      canReview = json['canReview'] == true,
      myVote = json['myVote'] as String?,
      verification = (json['verification'] as Map<String, dynamic>? ?? const {})
          .cast<String, int>(),
      canShare = json['canShare'] == true,
      media = (json['media'] as List<dynamic>? ?? const [])
          .cast<Map<String, dynamic>>(),
      anonymous = json['anonymous'] == true,
      location = json['location'] as Map<String, dynamic>?,
      distanceKm = (json['distanceKm'] as num?)?.toDouble(),
      publishedAt = DateTime.tryParse(json['publishedAt'] as String? ?? '');

  final String id, title, description, category, status, kind;
  final bool anonymous, canShare, isOwn, canReview;
  final String? rejectionReason;
  final String? myVote;
  final Map<String, int> verification;
  final List<Map<String, dynamic>> media;
  final Map<String, dynamic>? location;
  final double? distanceKm;
  final DateTime? publishedAt;

  String? get locationLabel => location?['label'] as String?;
  LatLng? get point {
    final lat = location?['latitude'] as num?;
    final lng = location?['longitude'] as num?;
    return lat == null || lng == null
        ? null
        : LatLng(lat.toDouble(), lng.toDouble());
  }
}

class AlertDetailsArguments {
  const AlertDetailsArguments(
    this.id, {
    this.viewer,
    this.ownSubmission = false,
    this.review = false,
  });

  final String id;
  final LatLng? viewer;
  final bool ownSubmission;
  final bool review;
}
