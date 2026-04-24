import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/project_model.dart';

class ProjectsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create a new project
  Future<String> createProject({
    required String title,
    required String description,
    required String createdById,
    required String createdByName,
    String? createdByImage,
    required List<String> techStack,
    List<String> tags = const [],
    String? imageUrl,
    String status = 'planning',
    String category = 'General',
  }) async {
    try {
      final docRef = await _firestore.collection('projects').add({
        'title': title,
        'description': description,
        'imageUrl': imageUrl,
        'createdById': createdById,
        'createdByName': createdByName,
        'createdByImage': createdByImage,
        'members': [createdById],
        'techStack': techStack,
        'status': status,
        'tags': tags,
        'upvotesCount': 0,
        'upvotedBy': [],
        'createdAt': Timestamp.now(),
        'updatedAt': Timestamp.now(),
        'category': category,
        'views': 0,
        'attachments': [],
      });
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create project: $e');
    }
  }

  // Get all projects
  Stream<List<ProjectModel>> getAllProjects({String? status, String? searchQuery}) {
    Query query = _firestore.collection('projects');

    if (status != null && status.isNotEmpty && status != 'All') {
      query = query.where('status', isEqualTo: status);
    }

    query = query.orderBy('createdAt', descending: true);

    return query.snapshots().map((snapshot) {
      List<ProjectModel> projects = snapshot.docs
          .map((doc) => ProjectModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id}))
          .toList();

      if (searchQuery != null && searchQuery.isNotEmpty) {
        projects = projects.where((project) => project.title.toLowerCase().contains(searchQuery.toLowerCase()) || project.description.toLowerCase().contains(searchQuery.toLowerCase())).toList();
      }

      return projects;
    });
  }

  // Get project by ID
  Future<ProjectModel?> getProjectById(String projectId) async {
    try {
      final doc = await _firestore.collection('projects').doc(projectId).get();
      if (doc.exists) {
        return ProjectModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id});
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get project: $e');
    }
  }

  // Get projects by user
  Stream<List<ProjectModel>> getProjectsByUser(String userId) {
    return _firestore
        .collection('projects')
        .where('createdById', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => ProjectModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id})).toList());
  }

  // Get projects the user is member of
  Stream<List<ProjectModel>> getMemberProjects(String userId) {
    return _firestore
        .collection('projects')
        .where('members', arrayContains: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => ProjectModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id})).toList());
  }

  // Add member to project
  Future<void> addMember(String projectId, String userId) async {
    try {
      await _firestore.collection('projects').doc(projectId).update({
        'members': FieldValue.arrayUnion([userId]),
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to add member: $e');
    }
  }

  // Remove member from project
  Future<void> removeMember(String projectId, String userId) async {
    try {
      await _firestore.collection('projects').doc(projectId).update({
        'members': FieldValue.arrayRemove([userId]),
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to remove member: $e');
    }
  }

  // Toggle upvote
  Future<void> toggleUpvote(String projectId, String userId) async {
    try {
      final docRef = _firestore.collection('projects').doc(projectId);
      final doc = await docRef.get();
      final upvotedBy = List<String>.from(doc['upvotedBy'] ?? []);

      if (upvotedBy.contains(userId)) {
        upvotedBy.remove(userId);
      } else {
        upvotedBy.add(userId);
      }

      await docRef.update({
        'upvotedBy': upvotedBy,
        'upvotesCount': upvotedBy.length,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to toggle upvote: $e');
    }
  }

  // Increment views
  Future<void> incrementViews(String projectId) async {
    try {
      await _firestore.collection('projects').doc(projectId).update({
        'views': FieldValue.increment(1),
      });
    } catch (e) {
      throw Exception('Failed to increment views: $e');
    }
  }

  // Update project
  Future<void> updateProject(String projectId, Map<String, dynamic> data) async {
    try {
      await _firestore.collection('projects').doc(projectId).update({
        ...data,
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to update project: $e');
    }
  }

  // Delete project
  Future<void> deleteProject(String projectId) async {
    try {
      await _firestore.collection('projects').doc(projectId).delete();
    } catch (e) {
      throw Exception('Failed to delete project: $e');
    }
  }

  // Add attachment
  Future<void> addAttachment(String projectId, String attachmentUrl) async {
    try {
      await _firestore.collection('projects').doc(projectId).update({
        'attachments': FieldValue.arrayUnion([attachmentUrl]),
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to add attachment: $e');
    }
  }
}
