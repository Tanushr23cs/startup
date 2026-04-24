import 'package:cloud_firestore/cloud_firestore.dart';

class CollaborationRequestModel {
  final String id;
  final String ideasId;
  final String senderId;
  final String senderName;
  final String? senderImage;
  final List<String> senderSkills;
  final String receiverId;
  final String status; // pending, accepted, rejected
  final String? message;
  final DateTime createdAt;
  final DateTime? respondedAt;
  final String role; // developer, designer, manager, etc

  CollaborationRequestModel({
    required this.id,
    required this.ideasId,
    required this.senderId,
    required this.senderName,
    this.senderImage,
    this.senderSkills = const [],
    required this.receiverId,
    this.status = 'pending',
    this.message,
    required this.createdAt,
    this.respondedAt,
    this.role = 'developer',
  });

  factory CollaborationRequestModel.fromMap(Map<String, dynamic> map) {
    return CollaborationRequestModel(
      id: map['id'] ?? '',
      ideasId: map['ideasId'] ?? '',
      senderId: map['senderId'] ?? '',
      senderName: map['senderName'] ?? '',
      senderImage: map['senderImage'],
      senderSkills: List<String>.from(map['senderSkills'] ?? []),
      receiverId: map['receiverId'] ?? '',
      status: map['status'] ?? 'pending',
      message: map['message'],
      createdAt: (map['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      respondedAt: (map['respondedAt'] as Timestamp?)?.toDate(),
      role: map['role'] ?? 'developer',
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'ideasId': ideasId,
    'senderId': senderId,
    'senderName': senderName,
    'senderImage': senderImage,
    'senderSkills': senderSkills,
    'receiverId': receiverId,
    'status': status,
    'message': message,
    'createdAt': Timestamp.fromDate(createdAt),
    'respondedAt': respondedAt != null ? Timestamp.fromDate(respondedAt!) : null,
    'role': role,
  };
}
