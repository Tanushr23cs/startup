import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String id;
  final String name;
  final String email;
  final String role; // "student", "investor", "mentor"
  final String? profileImageUrl;
  final String? bio;
  final List<String> skills;
  final List<String> interests;
  final int followersCount;
  final int followingCount;
  final int projectsCompleted;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isVerified;
  final String? resumeUrl;
  final String? portfolioUrl;
  final List<String> connections;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.profileImageUrl,
    this.bio,
    this.skills = const [],
    this.interests = const [],
    this.followersCount = 0,
    this.followingCount = 0,
    this.projectsCompleted = 0,
    required this.createdAt,
    required this.updatedAt,
    this.isVerified = false,
    this.resumeUrl,
    this.portfolioUrl,
    this.connections = const [],
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'student',
      profileImageUrl: map['profileImageUrl'],
      bio: map['bio'],
      skills: List<String>.from(map['skills'] ?? []),
      interests: List<String>.from(map['interests'] ?? []),
      followersCount: map['followersCount'] ?? 0,
      followingCount: map['followingCount'] ?? 0,
      projectsCompleted: map['projectsCompleted'] ?? 0,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      isVerified: map['isVerified'] ?? false,
      resumeUrl: map['resumeUrl'],
      portfolioUrl: map['portfolioUrl'],
      connections: List<String>.from(map['connections'] ?? []),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'role': role,
    'profileImageUrl': profileImageUrl,
    'bio': bio,
    'skills': skills,
    'interests': interests,
    'followersCount': followersCount,
    'followingCount': followingCount,
    'projectsCompleted': projectsCompleted,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
    'isVerified': isVerified,
    'resumeUrl': resumeUrl,
    'portfolioUrl': portfolioUrl,
    'connections': connections,
  };

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    String? profileImageUrl,
    String? bio,
    List<String>? skills,
    List<String>? interests,
    int? followersCount,
    int? followingCount,
    int? projectsCompleted,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isVerified,
    String? resumeUrl,
    String? portfolioUrl,
    List<String>? connections,
  }) => UserModel(
    id: id ?? this.id,
    name: name ?? this.name,
    email: email ?? this.email,
    role: role ?? this.role,
    profileImageUrl: profileImageUrl ?? this.profileImageUrl,
    bio: bio ?? this.bio,
    skills: skills ?? this.skills,
    interests: interests ?? this.interests,
    followersCount: followersCount ?? this.followersCount,
    followingCount: followingCount ?? this.followingCount,
    projectsCompleted: projectsCompleted ?? this.projectsCompleted,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    isVerified: isVerified ?? this.isVerified,
    resumeUrl: resumeUrl ?? this.resumeUrl,
    portfolioUrl: portfolioUrl ?? this.portfolioUrl,
    connections: connections ?? this.connections,
  );
}
