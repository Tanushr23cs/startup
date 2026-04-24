import 'package:cloud_firestore/cloud_firestore.dart';

class ProjectModel {
  final String id;
  final String title;
  final String description;
  final String? imageUrl;
  final String createdById;
  final String createdByName;
  final String? createdByImage;
  final List<String> members;
  final List<String> techStack;
  final String status; // planning, in-progress, completed
  final String? githubLink;
  final String? liveLink;
  final List<String> tags;
  final int upvotesCount;
  final List<String> upvotedBy;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final String category;
  final int views;
  final List<String> attachments;

  ProjectModel({
    required this.id,
    required this.title,
    required this.description,
    this.imageUrl,
    required this.createdById,
    required this.createdByName,
    this.createdByImage,
    this.members = const [],
    this.techStack = const [],
    this.status = 'planning',
    this.githubLink,
    this.liveLink,
    this.tags = const [],
    this.upvotesCount = 0,
    this.upvotedBy = const [],
    required this.createdAt,
    required this.updatedAt,
    this.completedAt,
    this.category = 'General',
    this.views = 0,
    this.attachments = const [],
  });

  factory ProjectModel.fromMap(Map<String, dynamic> map) {
    return ProjectModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      imageUrl: map['imageUrl'],
      createdById: map['createdById'] ?? '',
      createdByName: map['createdByName'] ?? '',
      createdByImage: map['createdByImage'],
      members: List<String>.from(map['members'] ?? []),
      techStack: List<String>.from(map['techStack'] ?? []),
      status: map['status'] ?? 'planning',
      githubLink: map['githubLink'],
      liveLink: map['liveLink'],
      tags: List<String>.from(map['tags'] ?? []),
      upvotesCount: map['upvotesCount'] ?? 0,
      upvotedBy: List<String>.from(map['upvotedBy'] ?? []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      completedAt: (map['completedAt'] as Timestamp?)?.toDate(),
      category: map['category'] ?? 'General',
      views: map['views'] ?? 0,
      attachments: List<String>.from(map['attachments'] ?? []),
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
    'members': members,
    'techStack': techStack,
    'status': status,
    'githubLink': githubLink,
    'liveLink': liveLink,
    'tags': tags,
    'upvotesCount': upvotesCount,
    'upvotedBy': upvotedBy,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
    'completedAt': completedAt != null ? Timestamp.fromDate(completedAt!) : null,
    'category': category,
    'views': views,
    'attachments': attachments,
  };

  ProjectModel copyWith({
    String? id,
    String? title,
    String? description,
    String? imageUrl,
    String? createdById,
    String? createdByName,
    String? createdByImage,
    List<String>? members,
    List<String>? techStack,
    String? status,
    String? githubLink,
    String? liveLink,
    List<String>? tags,
    int? upvotesCount,
    List<String>? upvotedBy,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
    String? category,
    int? views,
    List<String>? attachments,
  }) => ProjectModel(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    imageUrl: imageUrl ?? this.imageUrl,
    createdById: createdById ?? this.createdById,
    createdByName: createdByName ?? this.createdByName,
    createdByImage: createdByImage ?? this.createdByImage,
    members: members ?? this.members,
    techStack: techStack ?? this.techStack,
    status: status ?? this.status,
    githubLink: githubLink ?? this.githubLink,
    liveLink: liveLink ?? this.liveLink,
    tags: tags ?? this.tags,
    upvotesCount: upvotesCount ?? this.upvotesCount,
    upvotedBy: upvotedBy ?? this.upvotedBy,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    completedAt: completedAt ?? this.completedAt,
    category: category ?? this.category,
    views: views ?? this.views,
    attachments: attachments ?? this.attachments,
  );
}
