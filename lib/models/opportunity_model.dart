import 'package:cloud_firestore/cloud_firestore.dart';

class OpportunityModel {
  final String id;
  final String title;
  final String description;
  final String startupId;
  final String startupName;
  final String? startupLogoUrl;
  final String category;
  final List<String> skillsRequired;
  final String type;
  final String location;
  final String? hoursPerWeek;
  final DateTime postedAt;
  final bool isActive;
  final int applicationCount;

  const OpportunityModel({
    required this.id,
    required this.title,
    required this.description,
    required this.startupId,
    required this.startupName,
    this.startupLogoUrl,
    required this.category,
    this.skillsRequired = const [],
    required this.type,
    required this.location,
    this.hoursPerWeek,
    required this.postedAt,
    this.isActive = true,
    this.applicationCount = 0,
  });

  String get timeAgo {
    final diff = DateTime.now().difference(postedAt);
    if (diff.inDays >= 7) return '${(diff.inDays / 7).floor()}w ago';
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    return 'just now';
  }

  String get typeLabel => type == 'part-time' ? 'Part-time' : 'Full-time';

  String get locationLabel {
    switch (location) {
      case 'on-campus': return 'On-campus';
      case 'remote': return 'Remote';
      default: return 'Hybrid';
    }
  }

  factory OpportunityModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return OpportunityModel(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      startupId: data['startupId'] ?? '',
      startupName: data['startupName'] ?? '',
      startupLogoUrl: data['startupLogoUrl'],
      category: data['category'] ?? 'Other',
      skillsRequired: List<String>.from(data['skillsRequired'] ?? []),
      type: data['type'] ?? 'part-time',
      location: data['location'] ?? 'on-campus',
      hoursPerWeek: data['hoursPerWeek'],
      postedAt: (data['postedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isActive: data['isActive'] ?? true,
      applicationCount: data['applicationCount'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'title': title,
    'description': description,
    'startupId': startupId,
    'startupName': startupName,
    'startupLogoUrl': startupLogoUrl,
    'category': category,
    'skillsRequired': skillsRequired,
    'type': type,
    'location': location,
    'hoursPerWeek': hoursPerWeek,
    'postedAt': FieldValue.serverTimestamp(),
    'isActive': isActive,
    'applicationCount': applicationCount,
  };
}