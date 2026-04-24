import 'package:cloud_firestore/cloud_firestore.dart';

class NotificationModel {
  final String id;
  final String userId;
  final String type; // request, comment, upvote, follow
  final String title;
  final String message;
  final String? actionUserId;
  final String? actionUserName;
  final String? actionUserImage;
  final String? relatedId; // ideaId, projectId, etc
  final bool isRead;
  final DateTime createdAt;

  NotificationModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.title,
    required this.message,
    this.actionUserId,
    this.actionUserName,
    this.actionUserImage,
    this.relatedId,
    this.isRead = false,
    required this.createdAt,
  });

  factory NotificationModel.fromMap(Map<String, dynamic> map) {
    return NotificationModel(
      id: map['id'] ?? '',
      userId: map['userId'] ?? '',
      type: map['type'] ?? '',
      title: map['title'] ?? '',
      message: map['message'] ?? '',
      actionUserId: map['actionUserId'],
      actionUserName: map['actionUserName'],
      actionUserImage: map['actionUserImage'],
      relatedId: map['relatedId'],
      isRead: map['isRead'] ?? false,
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'userId': userId,
    'type': type,
    'title': title,
    'message': message,
    'actionUserId': actionUserId,
    'actionUserName': actionUserName,
    'actionUserImage': actionUserImage,
    'relatedId': relatedId,
    'isRead': isRead,
    'createdAt': Timestamp.fromDate(createdAt),
  };
}
