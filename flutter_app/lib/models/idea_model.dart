import 'package:cloud_firestore/cloud_firestore.dart';

class IdeaModel {
  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final String createdById;
  final String createdByName;
  final String? createdByImage;
  final List<String> techStack;
  final List<String> skills;
  final int likesCount;
  final List<String> likedBy;
  final int commentsCount;
  final String status; // draft, published, archived
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<String> tags;
  final String? lookingFor;
  final int views;

  IdeaModel({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.createdById,
    required this.createdByName,
    this.createdByImage,
    this.techStack = const [],
    this.skills = const [],
    this.likesCount = 0,
    this.likedBy = const [],
    this.commentsCount = 0,
    this.status = 'published',
    required this.createdAt,
    required this.updatedAt,
    this.tags = const [],
    this.lookingFor,
    this.views = 0,
  });

  factory IdeaModel.fromMap(Map<String, dynamic> map) {
    return IdeaModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'],
      createdById: map['createdById'] ?? '',
      createdByName: map['createdByName'] ?? '',
      createdByImage: map['createdByImage'],
      techStack: List<String>.from(map['techStack'] ?? []),
      skills: List<String>.from(map['skills'] ?? []),
      likesCount: map['likesCount'] ?? 0,
      likedBy: List<String>.from(map['likedBy'] ?? []),
      commentsCount: map['commentsCount'] ?? 0,
      status: map['status'] ?? 'published',
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      tags: List<String>.from(map['tags'] ?? []),
      lookingFor: map['lookingFor'],
      views: map['views'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'imageUrl': imageUrl,
    'createdById': createdById,
    'createdByName': createdByName,
    'createdByImage': createdByImage,
    'techStack': techStack,
    'skills': skills,
    'likesCount': likesCount,
    'likedBy': likedBy,
    'commentsCount': commentsCount,
    'status': status,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
    'tags': tags,
    'lookingFor': lookingFor,
    'views': views,
  };

  IdeaModel copyWith({
    String? id,
    String? title,
    String? description,
    String? imageUrl,
    String? createdById,
    String? createdByName,
    String? createdByImage,
    List<String>? techStack,
    List<String>? skills,
    int? likesCount,
    List<String>? likedBy,
    int? commentsCount,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<String>? tags,
    String? lookingFor,
    int? views,
  }) => IdeaModel(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    imageUrl: imageUrl ?? this.imageUrl,
    createdById: createdById ?? this.createdById,
    createdByName: createdByName ?? this.createdByName,
    createdByImage: createdByImage ?? this.createdByImage,
    techStack: techStack ?? this.techStack,
    skills: skills ?? this.skills,
    likesCount: likesCount ?? this.likesCount,
    likedBy: likedBy ?? this.likedBy,
    commentsCount: commentsCount ?? this.commentsCount,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    tags: tags ?? this.tags,
    lookingFor: lookingFor ?? this.lookingFor,
    views: views ?? this.views,
  );
}
