import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String email;
  final String role;
  final String? profileImageUrl;
  final String? bio;
  final List<String> skills;
  final String? major;
  final bool isVerified;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.role,
    this.profileImageUrl,
    this.bio,
    this.skills = const [],
    this.major,
    this.isVerified = false,
  });

  bool get isStudent => role == 'student';
  bool get isStartup => role == 'startup';
  String get firstName => name.split(' ').first;

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return UserModel(
      uid: doc.id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      role: data['role'] ?? 'student',
      profileImageUrl: data['profileImageUrl'],
      bio: data['bio'],
      skills: List<String>.from(data['skills'] ?? []),
      major: data['major'],
      isVerified: data['isVerified'] ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'email': email,
    'role': role,
    'profileImageUrl': profileImageUrl,
    'bio': bio,
    'skills': skills,
    'major': major,
    'isVerified': isVerified,
  };
}