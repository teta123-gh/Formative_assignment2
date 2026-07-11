import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../core/theme/app_colors.dart';

class ApplicationModel {
  final String id;
  final String opportunityId;
  final String opportunityTitle;
  final String startupId;
  final String startupName;
  final String? startupLogoUrl;
  final String studentId;
  final String studentName;
  final String? coverLetter;
  final String status;
  final DateTime appliedAt;
  final DateTime updatedAt;

  static const String applied = 'applied';
  static const String underReview = 'under_review';
  static const String shortlisted = 'shortlisted';
  static const String accepted = 'accepted';
  static const String rejected = 'rejected';
  static const String closed = 'closed';

  const ApplicationModel({
    required this.id,
    required this.opportunityId,
    required this.opportunityTitle,
    required this.startupId,
    required this.startupName,
    this.startupLogoUrl,
    required this.studentId,
    required this.studentName,
    this.coverLetter,
    required this.status,
    required this.appliedAt,
    required this.updatedAt,
  });

  String get statusLabel {
    switch (status) {
      case underReview: return 'Under Review';
      case shortlisted: return 'Shortlisted';
      case accepted: return 'Accepted';
      case rejected: return 'Rejected';
      case closed: return 'Closed';
      default: return 'Applied';
    }
  }

  Color get statusColor {
    switch (status) {
      case underReview: return AppColors.warning;
      case shortlisted: return AppColors.catEngineering;
      case accepted: return AppColors.success;
      case rejected: return AppColors.error;
      case closed: return AppColors.textHint;
      default: return AppColors.primary;
    }
  }

  String get timeAgo {
    final diff = DateTime.now().difference(appliedAt);
    if (diff.inDays >= 7) return '${(diff.inDays / 7).floor()} week${(diff.inDays / 7).floor() > 1 ? 's' : ''} ago';
    if (diff.inDays > 0) return '${diff.inDays} day${diff.inDays > 1 ? 's' : ''} ago';
    return 'today';
  }

  factory ApplicationModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ApplicationModel(
      id: doc.id,
      opportunityId: data['opportunityId'] ?? '',
      opportunityTitle: data['opportunityTitle'] ?? '',
      startupId: data['startupId'] ?? '',
      startupName: data['startupName'] ?? '',
      startupLogoUrl: data['startupLogoUrl'],
      studentId: data['studentId'] ?? '',
      studentName: data['studentName'] ?? '',
      coverLetter: data['coverLetter'],
      status: data['status'] ?? applied,
      appliedAt: (data['appliedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'opportunityId': opportunityId,
    'opportunityTitle': opportunityTitle,
    'startupId': startupId,
    'startupName': startupName,
    'startupLogoUrl': startupLogoUrl,
    'studentId': studentId,
    'studentName': studentName,
    'coverLetter': coverLetter,
    'status': status,
    'appliedAt': FieldValue.serverTimestamp(),
    'updatedAt': FieldValue.serverTimestamp(),
  };
}