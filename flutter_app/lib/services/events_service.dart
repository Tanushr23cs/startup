import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_model.dart';

class EventsService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Create event
  Future<String> createEvent({
    required String title,
    required String description,
    required DateTime date,
    required String mode,
    required String createdBy,
    required String createdByName,
    String? createdByImage,
    String? location,
    String? reward,
    String? imageUrl,
    List<String> tags = const [],
  }) async {
    try {
      final docRef = _firestore.collection('events').doc();
      final now = DateTime.now();
      
      await docRef.set({
        'id': docRef.id,
        'title': title,
        'description': description,
        'date': Timestamp.fromDate(date),
        'mode': mode,
        'createdBy': createdBy,
        'createdByName': createdByName,
        'createdByImage': createdByImage,
        'location': location,
        'reward': reward,
        'imageUrl': imageUrl,
        'tags': tags,
        'registrations': [],
        'createdAt': Timestamp.fromDate(now),
        'updatedAt': Timestamp.fromDate(now),
      });
      
      return docRef.id;
    } catch (e) {
      throw Exception('Failed to create event: $e');
    }
  }

  // Get event by ID
  Future<EventModel?> getEventById(String eventId) async {
    try {
      final doc = await _firestore.collection('events').doc(eventId).get();
      if (doc.exists) {
        return EventModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id});
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get event: $e');
    }
  }

  // Get event stream (real-time)
  Stream<EventModel?> getEventStream(String eventId) {
    return _firestore.collection('events').doc(eventId).snapshots().map((doc) {
      if (doc.exists) {
        return EventModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id});
      }
      return null;
    });
  }

  // Get all events (real-time)
  Stream<List<EventModel>> getAllEventsStream() {
    return _firestore
        .collection('events')
        .orderBy('date', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => EventModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id}))
              .toList();
        });
  }

  // Get events by investor
  Stream<List<EventModel>> getEventsByInvestor(String investorId) {
    return _firestore
        .collection('events')
        .where('createdBy', isEqualTo: investorId)
        .orderBy('date', descending: false)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => EventModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id}))
              .toList();
        });
  }

  // Register student for event
  Future<void> registerForEvent(String eventId, String studentId) async {
    try {
      await _firestore.collection('events').doc(eventId).update({
        'registrations': FieldValue.arrayUnion([studentId]),
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to register for event: $e');
    }
  }

  // Unregister student from event
  Future<void> unregisterFromEvent(String eventId, String studentId) async {
    try {
      await _firestore.collection('events').doc(eventId).update({
        'registrations': FieldValue.arrayRemove([studentId]),
        'updatedAt': Timestamp.now(),
      });
    } catch (e) {
      throw Exception('Failed to unregister from event: $e');
    }
  }

  // Get registered events for student
  Future<List<EventModel>> getStudentRegisteredEvents(String studentId) async {
    try {
      final snapshot = await _firestore
          .collection('events')
          .where('registrations', arrayContains: studentId)
          .get();
      
      return snapshot.docs
          .map((doc) => EventModel.fromMap({...doc.data() as Map<String, dynamic>, 'id': doc.id}))
          .toList();
    } catch (e) {
      throw Exception('Failed to get registered events: $e');
    }
  }

  // Update event
  Future<void> updateEvent({
    required String eventId,
    String? title,
    String? description,
    DateTime? date,
    String? mode,
    String? location,
    String? reward,
    String? imageUrl,
    List<String>? tags,
  }) async {
    try {
      final updateData = <String, dynamic>{
        'updatedAt': Timestamp.now(),
      };
      
      if (title != null) updateData['title'] = title as dynamic;
      if (description != null) updateData['description'] = description as dynamic;
      if (date != null) updateData['date'] = Timestamp.fromDate(date);
      if (mode != null) updateData['mode'] = mode as dynamic;
      if (location != null) updateData['location'] = location as dynamic;
      if (reward != null) updateData['reward'] = reward as dynamic;
      if (imageUrl != null) updateData['imageUrl'] = imageUrl as dynamic;
      if (tags != null) updateData['tags'] = tags as dynamic;
      
      await _firestore.collection('events').doc(eventId).update(updateData);
    } catch (e) {
      throw Exception('Failed to update event: $e');
    }
  }

  // Delete event
  Future<void> deleteEvent(String eventId) async {
    try {
      await _firestore.collection('events').doc(eventId).delete();
    } catch (e) {
      throw Exception('Failed to delete event: $e');
    }
  }
}
