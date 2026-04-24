# InnovateHub - Student Collaboration & Innovation Platform

A Flutter + Firebase application where students, investors, and mentors collaborate on innovation projects.

## 🎯 Features

### 👥 Three User Roles
- **Students**: Browse ideas, collaborate, find mentors, build projects
- **Investors**: Post events, browse ideas, send funding offers, discover talent
- **Mentors**: Review projects, host mentorship sessions, provide feedback

### 🚀 Real-Time Features
- Live event feeds (events posted by investors appear instantly to students)
- Real-time notifications across all users
- Instant registration updates
- Live collaboration spaces

### 🎓 Student Features
- **Home Feed**: Mix of ideas, events, and project updates
- **Idea Studio**: Create and post ideas with AI-powered idea generation
- **Team Finder**: Search students by skills, send collaboration requests
- **Portfolio Builder**: Auto-generate and export portfolios
- **Notifications**: Real-time updates on collaboration requests, investor interest, mentor feedback

### 💼 Investor Features
- **Browse Ideas**: Real-time stream of student ideas with filtering
- **Post Events**: Create events (pitch competitions, funding rounds, workshops)
- **Funding Offers**: Send offers to specific students/teams
- **Talent Radar**: Discover students by skills and project history
- **Analytics**: Track event views, interest metrics, offer acceptance rates

### 🧑‍🏫 Mentor Features
- **Project Review**: Review student projects, add feedback
- **Host Sessions**: Schedule mentorship sessions with booking slots
- **Resource Library**: Organize and share educational materials
- **Leaderboard**: Endorse top students with mentor badges

## 🏗️ Project Structure

```
lib/
├── main.dart                 # App entry point
├── app.dart                  # App configuration & theme
├── models/                   # Data models
│   ├── user_model.dart      # User with role field
│   ├── idea_model.dart
│   ├── project_model.dart
│   ├── event_model.dart     # NEW: Investor events
│   ├── session_model.dart   # NEW: Mentor sessions
│   └── ...
├── services/                # Firebase services
│   ├── users_service.dart
│   ├── ideas_service.dart
│   ├── projects_service.dart
│   ├── events_service.dart  # NEW: Events CRUD & real-time
│   ├── sessions_service.dart# NEW: Sessions CRUD & real-time
│   └── ...
├── screens/
│   ├── auth_gate.dart       # Role-based routing (NEW)
│   ├── register_screen.dart # Updated with role selection (NEW)
│   ├── dashboards/          # NEW: Role-specific dashboards
│   │   ├── student_dashboard_shell.dart
│   │   ├── investor_dashboard_shell.dart
│   │   └── mentor_dashboard_shell.dart
│   ├── student/             # NEW: Student-specific screens
│   │   ├── student_home_feed_screen.dart
│   │   ├── idea_studio_screen.dart    # TODO
│   │   └── team_finder_screen.dart    # TODO
│   ├── investor/            # NEW: Investor-specific screens
│   │   ├── post_event_screen.dart
│   │   └── browse_ideas_screen.dart   # TODO
│   ├── mentor/              # NEW: Mentor-specific screens
│   │   ├── host_session_screen.dart   # TODO
│   │   └── project_review_screen.dart # TODO
│   └── ...
├── widgets/
│   ├── event_card.dart      # NEW: Event display widget
│   ├── idea_card.dart
│   ├── project_card.dart
│   └── ...
└── state/
    └── app_state.dart       # Updated with event & session methods
```

## 📦 Firestore Collections Structure

```
users/{uid}
├── name, email, role (student|investor|mentor)
├── skills[], bio, profilePic
├── followersCount, followingCount, projectsCompleted
└── ...

ideas/{ideaId}
├── title, description, techStack[], stage
├── createdBy, createdByName, createdByImage
├── likes, comments[], interestedInvestors[]
└── timestamp

projects/{projectId}
├── title, description, members[]
├── createdBy, status
├── githubLink, fileUrls[], feedbackIds[]
└── ...

events/{eventId}          ← NEW: Investor-created events
├── title, description, date
├── mode (online|offline), location, reward
├── createdBy (investorId), registrations[]
├── tags
└── timestamp

sessions/{sessionId}      ← NEW: Mentor-created sessions
├── topic, description, date, time
├── slots, bookedBy[]
├── mentorId, zoomLink
├── tags
└── ...

feedback/{feedbackId}
├── projectId, mentorId
├── text, voiceUrl
└── timestamp

offers/{offerId}
├── fromInvestor, toStudent
├── amount, equity, conditions, status
└── timestamp

notifications/{uid}/items/{notifId}
├── type, message, fromUid
├── relatedId, read, timestamp
└── ...
```

## 🔐 Firebase Security Rules

Security rules with role-based access control are in `firestore.rules`:
- Students can only read ideas/events, create ideas, manage projects
- Investors can post events, send offers, manage their events
- Mentors can create sessions, post feedback, manage their sessions
- Role validation is enforced at database level

## ⚙️ Setup Instructions

### 1. Prerequisites
- Flutter SDK (3.0+)
- Dart 3.0+
- Firebase Project configured
- Android Studio / Xcode for native development

### 2. Clone & Install
```bash
git clone <repo-url>
cd flutter_app
flutter pub get
```

### 3. Firebase Configuration

#### Android
Update `android/app/build.gradle.kts`:
```gradle
android {
    compileSdk = 34
    defaultConfig {
        minSdk = 21
        targetSdk = 34
    }
}
```

#### iOS
Generated via FlutterFire:
```bash
cd ios && pod install && cd ..
```

#### Web (Optional)
Update `web/index.html` with your Firebase config

### 4. Generate Firebase Code
```bash
flutter pub global activate flutterfire_cli
flutterfire configure
```

This will auto-update `lib/firebase/firebase_config.dart` with your credentials.

### 5. Deploy Firestore Security Rules
```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login to Firebase
firebase login

# Deploy rules
firebase deploy --only firestore:rules
```

The `firestore.rules` file in the project root will be deployed.

### 6. Environment Variables (Optional)
For CI/CD, set these environment variables:
```bash
export FIREBASE_API_KEY=your_api_key
export FIREBASE_AUTH_DOMAIN=your_auth_domain
export FIREBASE_PROJECT_ID=your_project_id
```

### 7. Run App
```bash
flutter run
```

For web:
```bash
flutter run -d chrome
```

## 🔄 Real-Time Updates Flow

### Event Creation → Student Feed (Example)
1. Investor opens PostEventScreen
2. Fills event details and taps "Post Event"
3. Event saved to Firestore `events` collection
4. **StudentHomeFeedScreen has real-time listener** on `events` collection
5. New event appears **INSTANTLY** on all students' feeds (no refresh needed)
6. Student taps "Register Interest"
7. Registration state updates in real-time (all listeners notified)
8. **Investor receives notification instantly**

### Session Booking → Student Dashboard (Example)
1. Mentor creates session via HostSessionScreen
2. Session saved to `sessions` collection
3. **StudentHomeFeedScreen listens** to `sessions` stream
4. Session appears in students' feeds
5. Student books a slot
6. `bookedBy` array updated in Firestore
7. **All students and mentor see updated slot count instantly**

## 🤖 AI Features (To Implement)

### Idea Generator
```dart
// In IdeaStudioScreen
final idea = await OpenAIService.generateIdea(
  domain: 'healthcare',
  skills: ['Flutter', 'Firebase']
);
// Auto-fill form with title, description, tech stack
```

### Peer Recommendation
```dart
// Find best teammates for an idea
final teammates = await AIService.recommendTeammates(ideaDescription);
```

## 📱 FCM Push Notifications (To Implement)

Firebase Cloud Messaging setup:
```dart
// In main.dart or app startup
final fcm = FirebaseMessaging.instance;
final token = await fcm.getToken();

fcm.onMessage.listen((RemoteMessage message) {
  // Handle foreground notification
  if (message.data['type'] == 'event_posted') {
    showNotification('New event: ${message.data['title']}');
  }
});
```

## 📊 Database Indexes

Create these indexes in Firestore for optimal query performance:

1. **ideas**: `createdAt` (descending), `status`
2. **projects**: `createdById`, `status`, `createdAt`
3. **events**: `createBy`, `date`
4. **sessions**: `mentorId`, `date`
5. **notifications**: `userId`, `createdAt`

Firestore will auto-suggest these when you run necessary queries.

## 🐛 Troubleshooting

### Auth State Not Updating?
- Ensure `AuthGate` uses `currentUserStream()` not just `authChanges()`
- Check Firestore rules allow user document reads

### Events Not Showing in Feed?
- Verify event created by investor account
- Check Firestore rules: `allow read: if isAuthenticated();`
- Ensure real-time listener is active in StudentHomeFeedScreen

### Registration Not Updating?
- Check Firestore rules allow array updates
- Verify `registrations` field is initialized as empty array `[]`

### Permission Denied Errors?
- Deploy firestore.rules using: `firebase deploy --only firestore:rules`
- Verify your user role is correctly saved in Firestore
- Check browser console for specific Firestore path being denied

## 📚 Next Steps

1. **Complete Student Screens**
   - IdeaStudioScreen (idea creation)
   - TeamFinderScreen (skill-based search)
   - PortfolioBuilder

2. **Complete Investor Screens**
   - BrowseIdeasScreen (with filters)
   - FundingOffersScreen
   - TalentRadar

3. **Complete Mentor Screens**
   - HostSessionScreen
   - ProjectReviewScreen
   - ResourceLibrary

4. **AI Integrations**
   - OpenAI API for idea generation
   - Skill-based teammate matching
   - Trend radar using news APIs

5. **Push Notifications**
   - FCM setup and handlers
   - Cross-app notifications
   - Notification digest

6. **Analytics**
   - Firebase Analytics events
   - User journey tracking
   - Funnel analysis

7. **Polish & Release**
   - Dark/light theme toggle
   - Offline support with Firestore cache
   - Image compression
   - Performance monitoring

## 📄 License

MIT License - See LICENSE file for details

## 🤝 Contributing

1. Create a feature branch: `git checkout -b feature/amazing-feature`
2. Commit changes: `git commit -m 'Add amazing feature'`
3. Push branch: `git push origin feature/amazing-feature`
4. Open a Pull Request

## 📞 Support

For issues or questions:
- Create an issue on GitHub
- Email: support@innovatehub.app
- Discord: (community link)

---

**Built with ❤️ using Flutter + Firebase**
