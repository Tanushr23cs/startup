import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/idea_model.dart';

class IdeasService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create a new idea
  Future<String> createIdea({
    required String title,
    required String description,
    required String createdById,
    required String createdByName,
    String? createdByImage,
    required List<String> techStack,
    required List<String> skills,
    List<String> tags = const [],
    String? lookingFor,
    String? imageUrl,
  }) async {
    try {
      final docRef = await _firestore.collection('ideas').add({
        'title': title,
        'description': description,
        'imageUrl': imageUrl,
        'createdById': createdById,
        'createdByName': createdByName,
        'createdByImage': createdByImage,
        'techStack': techStack,
        'skills': skills,
        'likesCount': 0,
        'likedBy': [],
        'commentsCount': 0,
        'status': 'published',
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
        'tags': tags,
        'lookingFor': lookingFor,
        'views': 0,
      });
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create idea: $e');
    }
  }

  // Get all ideas
  Stream<List<IdeaModel>> getAllIdeas({String? searchQuery, List<String>? filters}) {
    Query query = _firestore.collection('ideas').where('status', isEqualTo: 'published').orderBy('createdAt', descending: true);

    return query.snapshots().map((snapshot) {
      List<IdeaModel> ideas = snapshot.docs
          .map((doc) => IdeaModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id}))
          .toList();

      if (searchQuery != null && searchQuery.isNotEmpty) {
        ideas = ideas.where((idea) => idea.title.toLowerCase().contains(searchQuery.toLowerCase()) || idea.description.toLowerCase().contains(searchQuery.toLowerCase())).toList();
      }

      if (filters != null && filters.isNotEmpty) {
        ideas = ideas.where((idea) => filters.any((filter) => idea.tags.contains(filter) || idea.techStack.contains(filter))).toList();
      }

      return ideas;
    });
  }

  // Get idea by ID
  Future<IdeaModel?> getIdeaById(String ideaId) async {
    try {
      final doc = await _firestore.collection('ideas').doc(ideaId).get();
      if (doc.exists) {
        return IdeaModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id});
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get idea: $e');
    }
  }

  // Get ideas by user
  Stream<List<IdeaModel>> getIdeasByUser(String userId) {
    return _firestore
        .collection('ideas')
        .where('createdById', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => IdeaModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id})).toList());
  }

  // Like/Unlike an idea
  Future<void> toggleLike(String ideaId, String userId) async {
    try {
      final docRef = _firestore.collection('ideas').doc(ideaId);
      final doc = await docRef.get();
      final likedBy = List<String>.from(doc['likedBy'] ?? []);

      if (likedBy.contains(userId)) {
        likedBy.remove(userId);
      } else {
        likedBy.add(userId);
      }

      await docRef.update({
        'likedBy': likedBy,
        'likesCount': likedBy.length,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to toggle like: $e');
    }
  }

  // Increment views
  Future<void> incrementViews(String ideaId) async {
    try {
      await _firestore.collection('ideas').doc(ideaId).update({
        'views': FieldValue.increment(1),
      });
    } catch (e) {
      throw Exception('Failed to increment views: $e');
    }
  }

  // Add comment
  Future<void> addComment(String ideaId, String userId, String userName, String comment) async {
    try {
      await _firestore.collection('ideas').doc(ideaId).collection('comments').add({
        'userId': userId,
        'userName': userName,
        'comment': comment,
        'createdAt': Timestamp.now(),
      });

      await _firestore.collection('ideas').doc(ideaId).update({
        'commentsCount': FieldValue.increment(1),
      });
    } catch (e) {
      throw Exception('Failed to add comment: $e');
    }
  }

  // Get comments
  Stream<QuerySnapshot> getComments(String ideaId) {
    return _firestore.collection('ideas').doc(ideaId).collection('comments').orderBy('createdAt', descending: true).snapshots();
  }

  // Delete idea
  Future<void> deleteIdea(String ideaId) async {
    try {
      await _firestore.collection('ideas').doc(ideaId).delete();
    } catch (e) {
      throw Exception('Failed to delete idea: $e');
    }
  }

  // Update idea
  Future<void> updateIdea(String ideaId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('ideas').doc(ideaId).update({
        ...data,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to update idea: $e');
    }
  }
}
