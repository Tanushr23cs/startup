import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show debugPrint;
import '../models/user_model.dart';

class UsersService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Get user by ID
  Future<UserModel?> getUserById(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return UserModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id});
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get user: $e');
    }
  }

  // Get user stream
  Stream<UserModel?> getUserStream(String userId) {
    debugPrint('[UsersService] Getting user stream for: $userId');
    return _firestore.collection('users').doc(userId).snapshots().map((doc) {
      debugPrint('[UsersService] User snapshot: exists=${doc.exists}, id=$userId');
      if (doc.exists) {
        try {
          final user = UserModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id});
          debugPrint('[UsersService] User loaded: ${user.name}, role: ${user.role}');
          return user;
        } catch (e) {
          debugPrint('[UsersService] Error parsing user: $e');
          rethrow;
        }
      }
      debugPrint('[UsersService] User document does not exist');
      return null;
    });
    // NOTE: errors are intentionally NOT swallowed here so the StreamBuilder
    // receives hasError=true (e.g. Firestore offline) and can show the UI.
  }

  // Create or update user profile
  Future<void> createUserProfile({
    required String userId,
    required String name,
    required String email,
    String role = 'student',
    String? profileImageUrl,
    String bio = '',
    List<String> skills = const [],
    List<String> interests = const [],
  }) async {
    try {
      await _firestore.collection('users').doc(userId).set({
        'id': userId,
        'name': name,
        'email': email,
        'role': role,
        'profileImageUrl': profileImageUrl,
        'bio': bio,
        'skills': skills,
        'interests': interests,
        'followersCount': 0,
        'followingCount': 0,
        'projectsCompleted': 0,
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
        'isVerified': false,
        'resumeUrl': null,
        'portfolioUrl': null,
        'connections': [],
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to create user profile: $e');
    }
  }

  // Update user profile
  Future<void> updateUserProfile({
    required String userId,
    required String name,
    required String bio,
    required List<String> skills,
    required List<String> interests,
    String? profileImageUrl,
  }) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'name': name,
        'bio': bio,
        'skills': skills,
        'interests': interests,
        'profileImageUrl': profileImageUrl,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to update user profile: $e');
    }
  }

  // Search users
  Future<List<UserModel>> searchUsers(String query) async {
    try {
      final snapshot = await _firestore.collection('users').limit(50).get();
      final users = snapshot.docs
          .map((doc) => UserModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id}))
          .where((user) => user.name.toLowerCase().contains(query.toLowerCase()) || user.email.toLowerCase().contains(query.toLowerCase()))
          .toList();
      return users;
    } catch (e) {
      throw Exception('Failed to search users: $e');
    }
  }

  // Get users by skills
  Future<List<UserModel>> getUsersBySkills(List<String> skills) async {
    try {
      final snapshot = await _firestore.collection('users').limit(100).get();
      final users = snapshot.docs
          .map((doc) => UserModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id}))
          .where((user) => skills.any((skill) => user.skills.contains(skill)))
          .toList();
      return users;
    } catch (e) {
      throw Exception('Failed to get users by skills: $e');
    }
  }

  // Follow user
  Future<void> followUser(String userId, String followingId) async {
    try {
      // Update current user's following list
      await _firestore.collection('users').doc(userId).update({
        'followingCount': FieldValue.increment(1),
      });

      // Update target user's followers list
      await _firestore.collection('users').doc(followingId).update({
        'followersCount': FieldValue.increment(1),
      });

      // Add to connections
      await _firestore.collection('users').doc(userId).update({
        'connections': FieldValue.arrayUnion([followingId]),
      });
    } catch (e) {
      throw Exception('Failed to follow user: $e');
    }
  }

  // Unfollow user
  Future<void> unfollowUser(String userId, String unfollowingId) async {
    try {
      // Update current user's following list
      await _firestore.collection('users').doc(userId).update({
        'followingCount': FieldValue.increment(-1),
      });

      // Update target user's followers list
      await _firestore.collection('users').doc(unfollowingId).update({
        'followersCount': FieldValue.increment(-1),
      });

      // Remove from connections
      await _firestore.collection('users').doc(userId).update({
        'connections': FieldValue.arrayRemove([unfollowingId]),
      });
    } catch (e) {
      throw Exception('Failed to unfollow user: $e');
    }
  }

  // Update resume URL
  Future<void> updateResumeUrl(String userId, String resumeUrl) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'resumeUrl': resumeUrl,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to update resume: $e');
    }
  }

  // Update portfolio URL
  Future<void> updatePortfolioUrl(String userId, String portfolioUrl) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'portfolioUrl': portfolioUrl,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to update portfolio: $e');
    }
  }

  // Get leaderboard
  Future<List<UserModel>> getLeaderboard({int limit = 50}) async {
    try {
      final snapshot = await _firestore
          .collection('users')
          .orderBy('projectsCompleted', descending: true)
          .orderBy('followersCount', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs
          .map((doc) => UserModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id}))
          .toList();
    } catch (e) {
      throw Exception('Failed to get leaderboard: $e');
    }
  }
}
