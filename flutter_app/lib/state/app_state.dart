import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../models/user_model.dart';
import '../services/ideas_service.dart';
import '../services/projects_service.dart';
import '../services/collaboration_service.dart';
import '../services/users_service.dart';
import '../services/notifications_service.dart';
import '../services/storage_service.dart';
import '../services/events_service.dart';
import '../services/sessions_service.dart';

class AppState extends ChangeNotifier {
  final FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  
  // Lazy-initialize GoogleSignIn only for mobile platforms
  GoogleSignIn? _googleSignIn;
  GoogleSignIn get googleSignIn {
    if (_googleSignIn == null) {
      // Only initialize on mobile platforms (not web)
      try {
        _googleSignIn = GoogleSignIn();
      } catch (e) {
        // GoogleSignIn may fail on web, that's ok - we'll use Firebase directly
        debugPrint('GoogleSignIn initialization skipped: $e');
      }
    }
    return _googleSignIn ?? GoogleSignIn();
  }

  // Services
  late IdeasService ideasService = IdeasService();
  late ProjectsService projectsService = ProjectsService();
  late CollaborationService collaborationService = CollaborationService();
  late UsersService usersService = UsersService();
  late NotificationsService notificationsService = NotificationsService();
  late StorageService storageService = StorageService();
  late EventsService eventsService = EventsService();
  late SessionsService sessionsService = SessionsService();

  User? get currentUser => auth.currentUser;

  Stream<User?> authChanges() => auth.authStateChanges();

  Stream<UserModel?> currentUserStream() {
    final uid = auth.currentUser?.uid;
    debugPrint('currentUserStream called with uid: $uid');
    if (uid == null) {
      debugPrint('No UID found, returning null stream');
      return Stream.value(null);
    }
    debugPrint('Fetching user stream for uid: $uid');
    return usersService.getUserStream(uid).handleError((error) {
      debugPrint('Error in getUserStream: $error');
    });
  }

  Future<UserModel?> getCurrentUserData() async {
    final uid = currentUser?.uid;
    if (uid == null) return null;
    return usersService.getUserById(uid);
  }

  // AUTH Methods
  Future<void> login(String email, String password) async {
    try {
      debugPrint('[AppState] Logging in with: $email');
      final result = await auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      debugPrint('[AppState] Login successful! UID: ${result.user?.uid}');
      
      // Check if user profile exists, if not create it
      final existingUser = await usersService.getUserById(result.user!.uid);
      if (existingUser == null) {
        debugPrint('[AppState] No profile found for user, creating default profile...');
        await usersService.createUserProfile(
          userId: result.user!.uid,
          name: result.user?.displayName ?? email.split('@')[0],
          email: email.trim(),
          bio: 'Welcome to InnovateHub!',
          role: 'student',
        );
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('[AppState] Login failed: $e');
      throw Exception('Login failed: $e');
    }
  }

  Future<void> registerWithEmail({
    required String name,
    required String email,
    required String password,
    required List<String> skills,
    required String bio,
    String role = 'student',
  }) async {
    try {
      final cred = await auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      
      await cred.user?.updateDisplayName(name.trim());
      
      await usersService.createUserProfile(
        userId: cred.user!.uid,
        name: name.trim(),
        email: email.trim(),
        bio: bio.trim(),
        skills: skills,
        role: role,
      );
      
      notifyListeners();
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      // For web, use Firebase's signInWithPopup instead
      if (kIsWeb) {
        try {
          final userCredential = await auth.signInWithPopup(GoogleAuthProvider());
          
          // Check if user profile exists, if not create it
          if (userCredential.user != null) {
            final existingUser = await usersService.getUserById(userCredential.user!.uid);
            if (existingUser == null) {
              debugPrint('[AppState] Web: No profile found, creating default profile...');
              await usersService.createUserProfile(
                userId: userCredential.user!.uid,
                name: userCredential.user?.displayName ?? 'User',
                email: userCredential.user?.email ?? '',
                profileImageUrl: userCredential.user?.photoURL,
              );
            }
          }
          
          notifyListeners();
          return;
        } catch (e) {
          throw Exception('Web Sign-In failed: $e');
        }
      }
      
      // For mobile, use GoogleSignIn
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();
      if (googleUser == null) return;

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await auth.signInWithCredential(credential);
      
      // Check if user exists, if not create profile
      final existingUser = await usersService.getUserById(userCredential.user!.uid);
      if (existingUser == null) {
        await usersService.createUserProfile(
          userId: userCredential.user!.uid,
          name: googleUser.displayName ?? 'User',
          email: googleUser.email,
          profileImageUrl: googleUser.photoUrl,
        );
      }
      
      notifyListeners();
    } catch (e) {
      throw Exception('Google Sign-In failed: $e');
    }
  }

  Future<void> logout() async {
    try {
      await auth.signOut();
      // Only signOut from GoogleSignIn if on mobile
      if (!kIsWeb && _googleSignIn != null) {
        await _googleSignIn!.signOut();
      }
      notifyListeners();
    } catch (e) {
      throw Exception('Logout failed: $e');
    }
  }

  // USER Methods
  Future<void> updateUserProfile({
    required String name,
    required String bio,
    required List<String> skills,
    required List<String> interests,
    String? profileImageUrl,
  }) async {
    final uid = currentUser?.uid;
    if (uid == null) return;
    
    await usersService.updateUserProfile(
      userId: uid,
      name: name,
      bio: bio,
      skills: skills,
      interests: interests,
      profileImageUrl: profileImageUrl,
    );
    
    notifyListeners();
  }

  Future<List<UserModel>> searchTeammates(List<String> skills) async {
    return usersService.getUsersBySkills(skills);
  }

  Future<List<UserModel>> getLeaderboard() async {
    return usersService.getLeaderboard();
  }

  // IDEAS Methods
  Future<String> postIdea({
    required String title,
    required String description,
    required List<String> techStack,
    required List<String> skills,
    List<String> tags = const [],
    String? lookingFor,
    String? imageUrl,
  }) async {
    final uid = currentUser?.uid;
    if (uid == null) throw Exception('User not authenticated');

    final userData = await getCurrentUserData();
    return ideasService.createIdea(
      title: title,
      description: description,
      createdById: uid,
      createdByName: userData?.name ?? 'User',
      createdByImage: userData?.profileImageUrl,
      techStack: techStack,
      skills: skills,
      tags: tags,
      lookingFor: lookingFor,
      imageUrl: imageUrl,
    );
  }

  Stream<List<dynamic>> getAllIdeas({String? searchQuery, List<String>? filters}) {
    return ideasService.getAllIdeas(searchQuery: searchQuery, filters: filters).cast();
  }

  // PROJECTS Methods
  Future<String> createProject({
    required String title,
    required String description,
    required List<String> techStack,
    List<String> tags = const [],
    String? imageUrl,
    String status = 'planning',
    String category = 'General',
  }) async {
    final uid = currentUser?.uid;
    if (uid == null) throw Exception('User not authenticated');

    final userData = await getCurrentUserData();
    return projectsService.createProject(
      title: title,
      description: description,
      createdById: uid,
      createdByName: userData?.name ?? 'User',
      createdByImage: userData?.profileImageUrl,
      techStack: techStack,
      tags: tags,
      imageUrl: imageUrl,
      status: status,
      category: category,
    );
  }

  Stream<List<dynamic>> getAllProjects({String? status, String? searchQuery}) {
    return projectsService.getAllProjects(status: status, searchQuery: searchQuery).cast();
  }

  Stream<List<dynamic>> getUserProjects(String userId) {
    return projectsService.getProjectsByUser(userId).cast();
  }

  // COLLABORATION Methods
  Future<String> sendCollaborationRequest({
    required String ideaId,
    required String receiverId,
    String? message,
    String role = 'developer',
  }) async {
    final uid = currentUser?.uid;
    if (uid == null) throw Exception('User not authenticated');

    final userData = await getCurrentUserData();
    return collaborationService.sendCollaborationRequest(
      ideaId: ideaId,
      senderId: uid,
      senderName: userData?.name ?? 'User',
      senderImage: userData?.profileImageUrl,
      senderSkills: userData?.skills ?? [],
      receiverId: receiverId,
      message: message,
      role: role,
    );
  }

  Stream<List<dynamic>> getPendingRequests() {
    final uid = currentUser?.uid;
    if (uid == null) return Stream.value([]);
    return collaborationService.getPendingRequests(uid).cast();
  }

  // NOTIFICATION Methods
  Future<void> createNotification({
    required String userId,
    required String type,
    required String title,
    required String message,
    String? actionUserId,
    String? actionUserName,
    String? actionUserImage,
    String? relatedId,
  }) async {
    await notificationsService.createNotification(
      userId: userId,
      type: type,
      title: title,
      message: message,
      actionUserId: actionUserId,
      actionUserName: actionUserName,
      actionUserImage: actionUserImage,
      relatedId: relatedId,
    );
  }

  Stream<List<dynamic>> getUserNotifications() {
    final uid = currentUser?.uid;
    if (uid == null) return Stream.value([]);
    return notificationsService.getUserNotifications(uid).cast();
  }

  Future<void> markNotificationAsRead(String notificationId) async {
    await notificationsService.markAsRead(notificationId);
  }

  // STREAM Methods for other screens
  Stream<DocumentSnapshot<Map<String, dynamic>>> userProfileStream(String userId) {
    return firestore.collection('users').doc(userId).snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> oneToOneChatStream(String otherUserId) {
    final uid = currentUser?.uid;
    if (uid == null) return const Stream<QuerySnapshot<Map<String, dynamic>>>.empty();
    final chatId = uid.compareTo(otherUserId) < 0 ? '$uid-$otherUserId' : '$otherUserId-$uid';
    return firestore.collection('chats').doc(chatId).collection('messages').orderBy('createdAt', descending: false).snapshots();
  }

  Future<void> sendMessage({
    required String receiverId,
    required String content,
  }) async {
    final uid = currentUser?.uid;
    if (uid == null) return;
    final chatId = uid.compareTo(receiverId) < 0 ? '$uid-$receiverId' : '$receiverId-$uid';
    await firestore.collection('chats').doc(chatId).collection('messages').add({
      'senderId': uid,
      'senderName': currentUser?.displayName ?? 'User',
      'message': content,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> projectsStream({String? tag}) {
    Query<Map<String, dynamic>> query = firestore.collection('projects');
    if (tag != null && tag.isNotEmpty && tag != 'All') {
      query = query.where('tags', arrayContains: tag);
    }
    return (query).snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> investorPostsStream() {
    return firestore.collection('investorPosts').orderBy('createdAt', descending: true).snapshots();
  }

  Future<void> createInvestorPost({
    required String title,
    required String description,
    String? type,
    String? eventDate,
    String? liveLink,
  }) async {
    final uid = currentUser?.uid;
    if (uid == null) return;
    await firestore.collection('investorPosts').add({
      'title': title,
      'description': description,
      'type': type ?? 'Event',
      'eventDate': eventDate,
      'liveLink': liveLink,
      'createdById': uid,
      'createdByName': currentUser?.displayName ?? 'User',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // PROJECT Detail Stream Methods
  Stream<DocumentSnapshot<Map<String, dynamic>>> projectStream(String projectId) {
    return firestore.collection('projects').doc(projectId).snapshots();
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> projectLikeStream(String projectId) {
    final uid = currentUser?.uid;
    if (uid == null) return const Stream<DocumentSnapshot<Map<String, dynamic>>>.empty();
    return firestore.collection('projects').doc(projectId).collection('likes').doc(uid).snapshots();
  }

  Future<void> toggleProjectLike({
    required String projectId,
    required String ownerId,
    required String projectTitle,
  }) async {
    final uid = currentUser?.uid;
    if (uid == null) return;
    final likeRef = firestore.collection('projects').doc(projectId).collection('likes').doc(uid);
    final liked = await likeRef.get();
    if (liked.exists) {
      await likeRef.delete();
      await firestore.collection('projects').doc(projectId).update({
        'likesCount': FieldValue.increment(-1),
      });
    } else {
      await likeRef.set({'timestamp': FieldValue.serverTimestamp()});
      await firestore.collection('projects').doc(projectId).update({
        'likesCount': FieldValue.increment(1),
      });
      // Create notification
      await createNotification(
        userId: ownerId,
        type: 'upvote',
        title: 'New upvote!',
        message: 'Your project "$projectTitle" was upvoted!',
        actionUserId: uid,
        actionUserName: currentUser?.displayName,
      );
    }
  }

  Future<void> sendJoinRequest({
    required String projectId,
    required String receiverId,
    required String projectTitle,
  }) async {
    final uid = currentUser?.uid;
    if (uid == null) return;
    final userData = await getCurrentUserData();
    await firestore.collection('collaboration_requests').add({
      'projectId': projectId,
      'projectTitle': projectTitle,
      'senderId': uid,
      'senderName': userData?.name ?? 'User',
      'receiverId': receiverId,
      'status': 'pending',
      'createdAt': FieldValue.serverTimestamp(),
    });
    //  Create notification
    await createNotification(
      userId: receiverId,
      type: 'request',
      title: 'Collaboration request',
      message: '${userData?.name ?? "A user"} wants to join your project "$projectTitle"',
      actionUserId: uid,
      actionUserName: userData?.name,
      relatedId: projectId,
    );
  }

  // EVENTS Methods
  Future<String> postEvent({
    required String title,
    required String description,
    required DateTime date,
    required String mode,
    String? location,
    String? reward,
    String? imageUrl,
    List<String> tags = const [],
  }) async {
    final uid = currentUser?.uid;
    if (uid == null) throw Exception('User not authenticated');

    final userData = await getCurrentUserData();
    return eventsService.createEvent(
      title: title,
      description: description,
      date: date,
      mode: mode,
      createdBy: uid,
      createdByName: userData?.name ?? 'User',
      createdByImage: userData?.profileImageUrl,
      location: location,
      reward: reward,
      imageUrl: imageUrl,
      tags: tags,
    );
  }

  Stream<List<dynamic>> getAllEventsStream() {
    return eventsService.getAllEventsStream().cast();
  }

  Stream<List<dynamic>> getInvestorEventsStream(String investorId) {
    return eventsService.getEventsByInvestor(investorId).cast();
  }

  Future<void> registerForEvent(String eventId) async {
    final uid = currentUser?.uid;
    if (uid == null) throw Exception('User not authenticated');
    await eventsService.registerForEvent(eventId, uid);
  }

  Future<void> unregisterFromEvent(String eventId) async {
    final uid = currentUser?.uid;
    if (uid == null) throw Exception('User not authenticated');
    await eventsService.unregisterFromEvent(eventId, uid);
  }

  Future<List<dynamic>> getStudentRegisteredEvents() async {
    final uid = currentUser?.uid;
    if (uid == null) return [];
    return await eventsService.getStudentRegisteredEvents(uid);
  }

  // SESSIONS Methods
  Future<String> postSession({
    required String topic,
    required String description,
    required DateTime date,
    required TimeOfDay time,
    required int slots,
    String? zoomLink,
    List<String> tags = const [],
  }) async {
    final uid = currentUser?.uid;
    if (uid == null) throw Exception('User not authenticated');

    final userData = await getCurrentUserData();
    return sessionsService.createSession(
      topic: topic,
      description: description,
      date: date,
      time: time,
      slots: slots,
      mentorId: uid,
      mentorName: userData?.name ?? 'Mentor',
      mentorImage: userData?.profileImageUrl,
      zoomLink: zoomLink,
      tags: tags,
    );
  }

  Stream<List<dynamic>> getAllSessionsStream() {
    return sessionsService.getAllSessionsStream().cast();
  }

  Stream<List<dynamic>> getMentorSessionsStream(String mentorId) {
    return sessionsService.getSessionsByMentor(mentorId).cast();
  }

  Future<void> bookSession(String sessionId) async {
    final uid = currentUser?.uid;
    if (uid == null) throw Exception('User not authenticated');
    await sessionsService.bookSession(sessionId, uid);
  }

  Future<void> cancelSessionBooking(String sessionId) async {
    final uid = currentUser?.uid;
    if (uid == null) throw Exception('User not authenticated');
    await sessionsService.cancelSessionBooking(sessionId, uid);
  }

  Future<List<dynamic>> getStudentBookedSessions() async {
    final uid = currentUser?.uid;
    if (uid == null) return [];
    return await sessionsService.getStudentBookedSessions(uid);
  }
}
