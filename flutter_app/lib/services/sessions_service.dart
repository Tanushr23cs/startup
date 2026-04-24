import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/session_model.dart';

class SessionsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create session
  Future<String> createSession({
    required String topic,
    required String description,
    required DateTime date,
    required TimeOfDay time,
    required int slots,
    required String mentorId,
    required String mentorName,
    String? mentorImage,
    String? zoomLink,
    List<String> tags = const [],
  }) async {
    try {
      final docRef = _firestore.collection('sessions').doc();
      final now = DateTime.now();
      
      await docRef.set({
        'id': docRef.id,
        'topic': topic,
        'description': description,
        'date': Timestamp.fromDate(date),
        'time': '${time.hour}:${time.minute.toString().padLeft(2, '0')}',
        'slots': slots,
        'bookedBy': [],
        'mentorId': mentorId,
        'mentorName': mentorName,
        'mentorImage': mentorImage,
        'zoomLink': zoomLink,
        'tags': tags,
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      });
      
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create session: $e');
    }
  }

  // Get session by ID
  Future<SessionModel?> getSessionById(String sessionId) async {
    try {
      final doc = await _firestore.collection('sessions').doc(sessionId).get();
      if (doc.exists) {
        return SessionModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id});
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get session: $e');
    }
  }

  // Get session stream (real-time)
  Stream<SessionModel?> getSessionStream(String sessionId) {
    return _firestore.collection('sessions').doc(sessionId).snapshots().map((doc) {
      if (doc.exists) {
        return SessionModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id});
      }
      return null;
    });
  }

  // Get all sessions (real-time)
  Stream<List<SessionModel>> getAllSessionsStream() {
    return _firestore
        .collection('sessions')
        .orderBy('date', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => SessionModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id}))
              .toList();
        });
  }

  // Get sessions by mentor
  Stream<List<SessionModel>> getSessionsByMentor(String mentorId) {
    return _firestore
        .collection('sessions')
        .where('mentorId', isEqualTo: mentorId)
        .orderBy('date', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => SessionModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id}))
              .toList();
        });
  }

  // Book session for student
  Future<void> bookSession(String sessionId, String studentId) async {
    try {
      await _firestore.collection('sessions').doc(sessionId).update({
        'bookedBy': FieldValue.arrayUnion([studentId]),
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to book session: $e');
    }
  }

  // Cancel booking for student
  Future<void> cancelSessionBooking(String sessionId, String studentId) async {
    try {
      await _firestore.collection('sessions').doc(sessionId).update({
        'bookedBy': FieldValue.arrayRemove([studentId]),
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to cancel session booking: $e');
    }
  }

  // Get booked sessions for student
  Future<List<SessionModel>> getStudentBookedSessions(String studentId) async {
    try {
      final snapshot = await _firestore
          .collection('sessions')
          .where('bookedBy', arrayContains: studentId)
          .get();
      
      return snapshot.docs
          .map((doc) => SessionModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id}))
          .toList();
    } catch (e) {
      throw Exception('Failed to get booked sessions: $e');
    }
  }

  // Update session
  Future<void> updateSession({
    required String sessionId,
    String? topic,
    String? description,
    DateTime? date,
    TimeOfDay? time,
    int? slots,
    String? zoomLink,
    List<String>? tags,
  }) async {
    try {
      final updateData = <String, dynamic>{
        'updatedAt': Timestamp.now(),
      };
      
      if (topic != null) updateData['topic'] = topic as dynamic;
      if (description != null) updateData['description'] = description as dynamic;
      if (date != null) updateData['date'] = Timestamp.fromDate(date);
      if (time != null) updateData['time'] = '${time.hour}:${time.minute.toString().padLeft(2, '0')}' as dynamic;
      if (slots != null) updateData['slots'] = slots as dynamic;
      if (zoomLink != null) updateData['zoomLink'] = zoomLink as dynamic;
      if (tags != null) updateData['tags'] = tags as dynamic;
      
      await _firestore.collection('sessions').doc(sessionId).update(updateData);
    } catch (e) {
      throw Exception('Failed to update session: $e');
    }
  }

  // Delete session
  Future<void> deleteSession(String sessionId) async {
    try {
      await _firestore.collection('sessions').doc(sessionId).delete();
    } catch (e) {
      throw Exception('Failed to delete session: $e');
    }
  }
}
