import 'package:cloud_firestore/cloud_firestore.dart';

class EventModel {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String mode; // "online" or "offline"
  final String? location; // For offline events
  final String? reward; // Reward details
  final String createdBy; // Investor UID
  final String createdByName;
  final String? createdByImage;
  final List<String> registrations; // Student UIDs
  final String? imageUrl;
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  EventModel({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.mode,
    this.location,
    this.reward,
    required this.createdBy,
    required this.createdByName,
    this.createdByImage,
    this.registrations = const [],
    this.imageUrl,
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory EventModel.fromMap(Map<String, dynamic> map) {
    return EventModel(
      id: map['id'] ?? '',
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      mode: map['mode'] ?? 'online',
      location: map['location'],
      reward: map['reward'],
      createdBy: map['createdBy'] ?? '',
      createdByName: map['createdByName'] ?? '',
      createdByImage: map['createdByImage'],
      registrations: List<String>.from(map['registrations'] ?? []),
      imageUrl: map['imageUrl'],
      tags: List<String>.from(map['tags'] ?? []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'description': description,
    'date': Timestamp.fromDate(date),
    'mode': mode,
    'location': location,
    'reward': reward,
    'createdBy': createdBy,
    'createdByName': createdByName,
    'createdByImage': createdByImage,
    'registrations': registrations,
    'imageUrl': imageUrl,
    'tags': tags,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  EventModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? date,
    String? mode,
    String? location,
    String? reward,
    String? createdBy,
    String? createdByName,
    String? createdByImage,
    List<String>? registrations,
    String? imageUrl,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => EventModel(
    id: id ?? this.id,
    title: title ?? this.title,
    description: description ?? this.description,
    date: date ?? this.date,
    mode: mode ?? this.mode,
    location: location ?? this.location,
    reward: reward ?? this.reward,
    createdBy: createdBy ?? this.createdBy,
    createdByName: createdByName ?? this.createdByName,
    createdByImage: createdByImage ?? this.createdByImage,
    registrations: registrations ?? this.registrations,
    imageUrl: imageUrl ?? this.imageUrl,
    tags: tags ?? this.tags,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
}
