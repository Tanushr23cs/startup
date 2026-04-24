# InnovateHub API Integration Guide

This guide covers integrations with external APIs for InnovateHub features.

## 🤖 OpenAI API - Idea Generation

### Setup

1. **Get API Key**
   - Visit [OpenAI Platform](https://platform.openai.com/api-keys)
   - Create new API key
   - Add to environment variables or Firebase config

2. **Install Package**
   ```bash
   flutter pub add openai_flutter
   # OR use http package for custom implementation
   ```

### Implementation

#### Create `lib/services/ai_service.dart`

```dart
import 'package:http/http.dart' as http;
import 'dart:convert';

class AIService {
  static const String _baseUrl = 'https://api.openai.com/v1';
  final String _apiKey;

  AIService({required String apiKey}) : _apiKey = apiKey;

  /// Generate startup idea based on domain and skills
  /// Example: domain="healthcare", skills=["Flutter", "ML"]
  /// Returns: {"title": "...", "description": "...", "techStack": [...]}
  Future<Map<String, dynamic>> generateIdea({
    required String domain,
    required List<String> skills,
  }) async {
    final prompt = '''
    Generate a startup idea for a tech product in the $domain domain.
    The team has these skills: ${skills.join(', ')}.
    
    Respond in JSON format with these exact fields:
    {
      "title": "Catchy startup name",
      "description": "2-3 sentence problem & solution",
      "techStack": ["tech1", "tech2", "tech3"],
      "targetMarket": "Who are the users?",
      "businessModel": "How to generate revenue?",
      "mvpFeatures": ["feature1", "feature2", "feature3"]
    }
    ''';

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': 'gpt-4-turbo-preview', // or gpt-3.5-turbo for cost
          'messages': [
            {
              'role': 'system',
              'content': 'You are an expert startup advisor. Generate creative, actionable startup ideas.'
            },
            {
              'role': 'user',
              'content': prompt
            }
          ],
          'temperature': 0.7,
          'max_tokens': 400,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];
        
        // Parse JSON from response
        final jsonStart = content.indexOf('{');
        final jsonEnd = content.lastIndexOf('}') + 1;
        final jsonStr = content.substring(jsonStart, jsonEnd);
        
        return jsonDecode(jsonStr);
      } else {
        throw Exception('OpenAI API Error: ${response.body}');
      }
    } catch (e) {
      throw Exception('Failed to generate idea: $e');
    }
  }

  /// Get AI feedback on an idea pitch
  Future<String> getPitchFeedback({
    required String ideaTitle,
    required String ideaDescription,
    required List<String> techStack,
  }) async {
    final prompt = '''
    Analyze this startup pitch and provide constructive feedback on 3 things to improve:
    
    Title: $ideaTitle
    Description: $ideaDescription
    Tech Stack: ${techStack.join(', ')}
    
    Provide feedback in 2-3 sentences focusing on:
    1. Problem validation
    2. Market opportunity
    3. Technical feasibility
    ''';

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'system',
              'content': 'You are an experienced venture capitalist providing pitch feedback.'
            },
            {'role': 'user', 'content': prompt}
          ],
          'temperature': 0.5,
          'max_tokens': 250,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        throw Exception('Failed to get feedback');
      }
    } catch (e) {
      throw Exception('Error getting AI feedback: $e');
    }
  }

  /// Get teammate recommendations based on an idea
  Future<List<String>> recommendSkills({
    required String ideaDescription,
    required List<String> currentSkills,
  }) async {
    final prompt = '''
    For a startup with this idea: $ideaDescription
    Current team skills: ${currentSkills.join(', ')}
    
    What 3-5 additional skills would the team need to succeed?
    Respond as a JSON array: ["skill1", "skill2", "skill3"]
    ''';

    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Authorization': 'Bearer $_apiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': 'gpt-3.5-turbo',
          'messages': [
            {
              'role': 'user',
              'content': prompt
            }
          ],
          'temperature': 0.6,
          'max_tokens': 150,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];
        
        // Extract JSON array
        final jsonStart = content.indexOf('[');
        final jsonEnd = content.lastIndexOf(']') + 1;
        final jsonStr = content.substring(jsonStart, jsonEnd);
        
        return List<String>.from(jsonDecode(jsonStr));
      } else {
        throw Exception('Failed to get recommendations');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
```

#### Usage in IdeaStudioScreen

```dart
class IdeaStudioScreen extends StatefulWidget {
  @override
  State<IdeaStudioScreen> createState() => _IdeaStudioScreenState();
}

class _IdeaStudioScreenState extends State<IdeaStudioScreen> {
  late AIService _aiService;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    // Initialize with API key from environment or Firebase config
    _aiService = AIService(
      apiKey: const String.fromEnvironment(
        'OPENAI_API_KEY',
        defaultValue: 'your-api-key',
      ),
    );
  }

  Future<void> _generateIdea() async {
    setState(() => _isGenerating = true);

    try {
      final idea = await _aiService.generateIdea(
        domain: selectedDomain,
        skills: selectedSkills,
      );

      // Auto-fill form fields
      titleController.text = idea['title'] ?? '';
      descriptionController.text = idea['description'] ?? '';
      techStackController.text = (idea['techStack'] as List).join(', ');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Idea generated! ✨')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    } finally {
      setState(() => _isGenerating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Page(
      floatingActionButton: FloatingActionButton(
        onPressed: _isGenerating ? null : _generateIdea,
        child: _isGenerating
            ? const SizedBox(
                height: 24,
                width: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.auto_awesome),
      ),
    );
  }
}
```

## 🔔 FCM - Push Notifications

### Setup

1. **Firebase Cloud Messaging**
   ```bash
   # Already included with firebase_messaging package
   flutter pub add firebase_messaging
   ```

2. **Android Setup** (`android/app/build.gradle.kts`)
   ```gradle
   dependencies {
     implementation 'com.google.firebase:firebase-messaging:'
   }
   ```

3. **iOS Setup** (`ios/Podfile` - automatically configured)

### Implementation

#### Create `lib/services/notification_service.dart`

```dart
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static final FirebaseMessaging _firebaseMessaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    // Request user permission
    final settings = await _firebaseMessaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission');
    }

    // Get FCM token
    final token = await _firebaseMessaging.getToken();
    print('FCM Token: $token');

    // Handle foreground messages
    FirebaseMessaging.onMessage.listen(_handleForegroundMessage);

    // Handle background messages
    FirebaseMessaging.onBackgroundMessage(_handleBackgroundMessage);

    // Handle notification tap when app was in background
    FirebaseMessaging.onMessageOpenedApp.listen(_handleNotificationTap);

    // Initialize local notifications
    _initializeLocalNotifications();
  }

  static void _initializeLocalNotifications() {
    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const DarwinInitializationSettings iOSSettings = DarwinInitializationSettings();

    _localNotifications.initialize(
      const InitializationSettings(android: androidSettings, iOS: iOSSettings),
      onDidReceiveNotificationResponse: (response) {
        _handleNotificationTap(RemoteMessage());
      },
    );
  }

  static Future<void> _handleForegroundMessage(RemoteMessage message) async {
    print('Foreground message: ${message.messageId}');

    if (message.notification != null) {
      _showLocalNotification(
        title: message.notification!.title ?? 'InnovateHub',
        body: message.notification!.body ?? '',
        data: message.data,
      );
    }
  }

  @pragma('vm:entry-point')
  static Future<void> _handleBackgroundMessage(RemoteMessage message) async {
    print('Background message: ${message.messageId}');
    // Handle background notification
  }

  static void _handleNotificationTap(RemoteMessage message) {
    final type = message.data['type'];
    print('Notification tapped, type: $type');

    // Navigate based on type
    switch (type) {
      case 'event_posted':
        // Navigate to events
        break;
      case 'collaboration_request':
        // Navigate to connection request
        break;
      case 'mentor_feedback':
        // Navigate to project feedback
        break;
    }
  }

  static Future<void> _showLocalNotification({
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      'innovatehub_channel',
      'InnovateHub Notifications',
      channelDescription: 'Notifications for events, collaborations, and feedback',
      importance: Importance.max,
      priority: Priority.high,
    );

    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    await _localNotifications.show(
      DateTime.now().millisecond,
      title,
      body,
      notificationDetails,
      payload: data != null ? jsonEncode(data) : null,
    );
  }
}
```

#### Usage in main.dart

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: firebaseOptions);
  
  // Initialize notifications
  await NotificationService.initialize();

  runApp(const StartupCollabApp());
}
```

### Trigger Notifications from Firestore

#### Cloud Function (Firebase Console or Local CLI)

```javascript
const functions = require('firebase-functions');
const admin = require('firebase-admin');

admin.initializeApp();

// Trigger when event is created
exports.notifyEventCreated = functions.firestore
  .document('events/{eventId}')
  .onCreate(async (snap, context) => {
    const event = snap.data();
    
    // Get all students
    const usersSnapshot = await admin.firestore()
      .collection('users')
      .where('role', '==', 'student')
      .get();

    const messages = usersSnapshot.docs.map(doc => ({
      token: doc.data().fcmToken,
      notification: {
        title: 'New Event: ' + event.title,
        body: event.description.substring(0, 100) + '...',
      },
      data: {
        type: 'event_posted',
        eventId: context.params.eventId,
      },
    }));

    // Send to all tokens
    const response = await admin.messaging().sendAll(messages);
    console.log(response.successCount + ' messages sent');
  });

// Trigger when session is created
exports.notifySessionCreated = functions.firestore
  .document('sessions/{sessionId}')
  .onCreate(async (snap, context) => {
    const session = snap.data();
    
    // Similar notification logic
  });
```

## 📊 Analytics Integration

### Firebase Analytics

```dart
// In app_state.dart or analytics service
import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  // Track event creation
  Future<void> trackEventPosted(String eventId, String investorId) async {
    await _analytics.logEvent(
      name: 'event_posted',
      parameters: {
        'event_id': eventId,
        'user_id': investorId,
        'timestamp': DateTime.now().toString(),
      },
    );
  }

  // Track user registration
  Future<void> trackUserRegistration(String role) async {
    await _analytics.logSignUp(signUpMethod: role);
  }

  // Track idea posted
  Future<void> trackIdeaPosted(String ideaId) async {
    await _analytics.logEvent(
      name: 'idea_posted',
      parameters: {'idea_id': ideaId},
    );
  }

  // Track event registration
  Future<void> trackEventRegistration(String eventId) async {
    await _analytics.logEvent(
      name: 'event_registered',
      parameters: {'event_id': eventId},
    );
  }
}
```

## 🔗 External Links

- [OpenAI API Docs](https://platform.openai.com/docs/api-reference)
- [Firebase Cloud Messaging](https://firebase.google.com/docs/cloud-messaging)
- [Firebase Analytics](https://firebase.google.com/docs/analytics)
- [Google Cloud Functions](https://cloud.google.com/functions/docs)

## 💰 Cost Estimates

### OpenAI API
- **GPT-4 Turbo**: $0.01 per 1K input tokens, $0.03 per 1K output tokens
- **GPT-3.5 Turbo**: $0.0005 per 1K input, $0.0015 per 1K output
- Recommendation: Use GPT-3.5-turbo for MVP, upgrade to GPT-4 for premium

### FCM
- **First 100 messages/day**: FREE
- **After that**: $1 per million messages
- Recommendation: Not a cost concern for most apps

### Firebase Analytics
- **FREE tier**: 500 events per app per day
- **Blaze plan**: $0.35 per 100K events over limit
- Recommendation: More than sufficient for initial growth
