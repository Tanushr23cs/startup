import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class SessionModel {
  final String id;
  final String topic;
  final String description;
  final DateTime date;
  final TimeOfDay time;
  final int slots;
  final List<String> bookedBy; // Student UIDs
  final String mentorId;
  final String mentorName;
  final String? mentorImage;
  final String? zoomLink; // For online sessions
  final List<String> tags;
  final DateTime createdAt;
  final DateTime updatedAt;

  SessionModel({
    required this.id,
    required this.topic,
    required this.description,
    required this.date,
    required this.time,
    required this.slots,
    this.bookedBy = const [],
    required this.mentorId,
    required this.mentorName,
    this.mentorImage,
    this.zoomLink,
    this.tags = const [],
    required this.createdAt,
    required this.updatedAt,
  });

  factory SessionModel.fromMap(Map<String, dynamic> map) {
    final timeParts = (map['time'] as String?)?.split(':') ?? ['0', '0'];
    
    return SessionModel(
      id: map['id'] ?? '',
      topic: map['topic'] ?? '',
      description: map['description'] ?? '',
      date: (map['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      time: TimeOfDay(
        hour: int.tryParse(timeParts[0]) ?? 0,
        minute: int.tryParse(timeParts[1]) ?? 0,
      ),
      slots: map['slots'] ?? 5,
      bookedBy: List<String>.from(map['bookedBy'] ?? []),
      mentorId: map['mentorId'] ?? '',
      mentorName: map['mentorName'] ?? '',
      mentorImage: map['mentorImage'],
      zoomLink: map['zoomLink'],
      tags: List<String>.from(map['tags'] ?? []),
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (map['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'topic': topic,
    'description': description,
    'date': Timestamp.fromDate(date),
    'time': '${time.hour}:${time.minute.toString().padLeft(2, '0')}',
    'slots': slots,
    'bookedBy': bookedBy,
    'mentorId': mentorId,
    'mentorName': mentorName,
    'mentorImage': mentorImage,
    'zoomLink': zoomLink,
    'tags': tags,
    'createdAt': Timestamp.fromDate(createdAt),
    'updatedAt': Timestamp.fromDate(updatedAt),
  };

  SessionModel copyWith({
    String? id,
    String? topic,
    String? description,
    DateTime? date,
    TimeOfDay? time,
    int? slots,
    List<String>? bookedBy,
    String? mentorId,
    String? mentorName,
    String? mentorImage,
    String? zoomLink,
    List<String>? tags,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => SessionModel(
    id: id ?? this.id,
    topic: topic ?? this.topic,
    description: description ?? this.description,
    date: date ?? this.date,
    time: time ?? this.time,
    slots: slots ?? this.slots,
    bookedBy: bookedBy ?? this.bookedBy,
    mentorId: mentorId ?? this.mentorId,
    mentorName: mentorName ?? this.mentorName,
    mentorImage: mentorImage ?? this.mentorImage,
    zoomLink: zoomLink ?? this.zoomLink,
    tags: tags ?? this.tags,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );

  // Helper getter for available slots
  int get availableSlots => slots - bookedBy.length;
  
  bool get isFull => availableSlots <= 0;
}
