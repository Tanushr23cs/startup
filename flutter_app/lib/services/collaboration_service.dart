import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/collaboration_request_model.dart';

class CollaborationService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Send collaboration request
  Future<String> sendCollaborationRequest({
    required String ideaId,
    required String senderId,
    required String senderName,
    String? senderImage,
    required List<String> senderSkills,
    required String receiverId,
    String? message,
    String role = 'developer',
  }) async {
    try {
      final docRef = await _firestore.collection('collaboration_requests').add({
        'ideaId': ideaId,
        'senderId': senderId,
        'senderName': senderName,
        'senderImage': senderImage,
        'senderSkills': senderSkills,
        'receiverId': receiverId,
        'status': 'pending',
        'message': message,
        'createdAt': Timestamp.now(),
        'respondedAt': null,
        'role': role,
      });
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to send collaboration request: $e');
    }
  }

  // Get pending requests for user
  Stream<List<CollaborationRequestModel>> getPendingRequests(String userId) {
    return _firestore
        .collection('collaboration_requests')
        .where('receiverId', isEqualTo: userId)
        .where('status', isEqualTo: 'pending')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => CollaborationRequestModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id})).toList());
  }

  // Get all requests (sent and received)
  Stream<List<CollaborationRequestModel>> getAllRequests(String userId) {
    return _firestore
        .collection('collaboration_requests')
        .where('receiverId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => CollaborationRequestModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id})).toList());
  }

  // Accept collaboration request
  Future<void> acceptRequest(String requestId) async {
    try {
      await _firestore.collection('collaboration_requests').doc(requestId).update({
        'status': 'accepted',
        'respondedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to accept request: $e');
    }
  }

  // Reject collaboration request
  Future<void> rejectRequest(String requestId) async {
    try {
      await _firestore.collection('collaboration_requests').doc(requestId).update({
        'status': 'rejected',
        'respondedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to reject request: $e');
    }
  }

  // Get teammates based on skills
  Future<List<Map<String, dynamic>>> searchTeammatesBySkills(List<String> skills, String? excludeUserId) async {
    try {
      final query = await _firestore
          .collection('users')
          .orderBy('createdAt', descending: true)
          .limit(50)
          .get();

      List<Map<String, dynamic>> teammates = [];

      for (var doc in query.docs) {
        final data = doc.data();
        final userId = data['id'];

        if (excludeUserId != null && userId == excludeUserId) continue;

        final userSkills = List<String>.from(data['skills'] ?? []);
        final matchCount = skills.where((skill) => userSkills.contains(skill)).length;

        if (matchCount > 0) {
          teammates.add({
            ...data,
            'matchCount': matchCount,
            'id': doc.id,
          });
        }
      }

      teammates.sort((a, b) => b['matchCount'].compareTo(a['matchCount']));
      return teammates;
    } catch (e) {
      throw Exception('Failed to search teammates: $e');
    }
  }

  // Check if connection exists
  Future<bool> isConnected(String userId1, String userId2) async {
    try {
      final user = await _firestore.collection('users').doc(userId1).get();
      final connections = List<String>.from(user['connections'] ?? []);
      return connections.contains(userId2);
    } catch (e) {
      throw Exception('Failed to check connection: $e');
    }
  }

  // Add connection
  Future<void> addConnection(String userId1, String userId2) async {
    try {
      await _firestore.collection('users').doc(userId1).update({
        'connections': FieldValue.arrayUnion([userId2]),
      });
      await _firestore.collection('users').doc(userId2).update({
        'connections': FieldValue.arrayUnion([userId1]),
      });
    } catch (e) {
      throw Exception('Failed to add connection: $e');
    }
  }

  // Get user's connections
  Future<List<Map<String, dynamic>>> getUserConnections(String userId) async {
    try {
      final userDoc = await _firestore.collection('users').doc(userId).get();
      final connectionIds = List<String>.from(userDoc['connections'] ?? []);

      if (connectionIds.isEmpty) return [];

      final snapshot = await _firestore.collection('users').where(FieldPath.documentId, whereIn: connectionIds).get();
      return snapshot.docs.map((doc) => {...doc.data(), 'id': doc.id}).toList();
    } catch (e) {
      throw Exception('Failed to get connections: $e');
    }
  }
}
