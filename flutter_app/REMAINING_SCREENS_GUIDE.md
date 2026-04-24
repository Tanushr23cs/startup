# InnovateHub - Remaining Screens Implementation Guide

This document outlines all remaining screens with architecture patterns and code templates.

## 📋 Overview

Total screens implemented: **7**
Total screens remaining: **12**

### Implemented ✅
1. AuthGate (role-based routing)
2. RegisterScreen (with role selection)
3. StudentDashboardShell
4. InvestorDashboardShell
5. MentorDashboardShell
6. StudentHomeFeedScreen
7. PostEventScreen

### Remaining 🔜

## 🎓 STUDENT SCREENS

### 1. IdeaStudioScreen
**Path**: `lib/screens/student/idea_studio_screen.dart`

**Purpose**: Create and publish startup ideas with AI assistance

**Key Features**:
- Form with title, description, tech stack (chips), stage (concept/prototype/launched)
- AI Idea Generator button → calls OpenAI
- Emoji picker for idea category
- Image upload option
- Auto-save as draft

**Data Model**:
```dart
class IdeaForm {
  String title;
  String description;
  List<String> techStack;
  String stage; // concept | prototype | launched
  String? imageUrl;
  List<String> tags;
  String? lookingFor; // e.g., "Designer & DevOps Engineer"
  DateTime updatedAt;
}
```

**Architecture**:
```
┌─ IdeaStudioScreen (StatefulWidget)
├─ initState: Load draft from Firestore (if exists)
├─ _saveAsDraft: Auto-save every 30 seconds
├─ _generateViaAI: Call AIService.generateIdea()
├─ _selectTechStack: Chip selection dialog
└─ _postIdea: Save to Firestore ideas collection
```

**Key Integration**:
```dart
// In _generateViaAI()
final aiService = AIService(apiKey: 'your-key');
final generatedIdea = await aiService.generateIdea(
  domain: selectedCategory,
  skills: userCurrentSkills,
);
// Auto-fill: titleController.text = generatedIdea['title']
```

---

### 2. TeamFinderScreen
**Path**: `lib/screens/student/team_finder_screen.dart`

**Purpose**: Search for teammates by skills, send collaboration requests

**Key Features**:
- Search bar + skill filter chips
- Student cards with skill badges
- Send collaboration request button → modal with message & role selection
- "My Requests" tab showing sent/received requests
- Request status tracking (pending/accepted/rejected)

**Data Flow**:
```
Search Input → UsersService.getUsersBySkills()
           ↓
Real-time FirestoreQuery: WHERE skills ARRAY-CONTAINS
           ↓
Display StudentCards with badges
           ↓
Tap "Request" → CollaborationService.sendRequest()
           ↓
Notification to receiver
```

**Code Template**:
```dart
class TeamFinderScreen extends StatefulWidget {
  @override
  State<TeamFinderScreen> createState() => _TeamFinderScreenState();
}

class _TeamFinderScreenState extends State<TeamFinderScreen> with TabsMixin {
  String searchQuery = '';
  List<String> selectedSkills = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Find Team')),
      body: Column(
        children: [
          // Search + Filter
          _buildSearchBar(),
          _buildSkillFilters(),
          
          // Tabs: All | Requests
          Expanded(
            child: TabBarView(
              children: [
                // All students
                _buildStudentList(),
                // My requests
                _buildRequestsList(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentList() {
    return StreamBuilder<List<UserModel>>(
      stream: context.read<AppState>().usersService.getUsersBySkills(
        selectedSkills,
        searchQuery: searchQuery,
      ),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return LoadingWidget();
        
        return ListView.builder(
          itemCount: snapshot.data!.length,
          itemBuilder: (context, i) => StudentCard(
            user: snapshot.data![i],
            onRequestTap: () => _sendRequest(snapshot.data![i]),
          ),
        );
      },
    );
  }

  Future<void> _sendRequest(UserModel student) async {
    // Show modal
    final message = await showDialog<String>(...);
    if (message != null) {
      await context.read<AppState>().sendCollaborationRequest(
        toUserId: student.id,
        message: message,
        role: 'Developer', // selected role
        ideaId: null, // or selected idea
      );
    }
  }
}
```

---

### 3. PortfolioBuilderScreen
**Path**: `lib/screens/student/portfolio_builder_screen.dart`

**Purpose**: Auto-generate portfolio from completed projects, exportable as PDF/link

**Key Features**:
- Summary section: skills, completed projects count, endorsements
- Projects gallery from completed `projects` collection
- GitHub links auto-extracted
- Export as PDF button
- Share link: `innovatehub.app/u/{username}`
- Customizable layout (drag-to-reorder projects)

**Data Model**:
```dart
class Portfolio {
  String userId;
  List<String> featuredProjectIds; // Ordered list
  String? customHeader;
  String? customCSS;
  bool isPublic;
  String slug; // username-based URL
}
```

**Code Template**:
```dart
class PortfolioBuilderScreen extends StatefulWidget {
  @override
  State<PortfolioBuilderScreen> createState() => _PortfolioBuilderScreenState();
}

class _PortfolioBuilderScreenState extends State<PortfolioBuilderScreen> {
  late List<ProjectModel> _projects;
  late List<String> _featured;

  @override
  void initState() {
    super.initState();
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    _projects = await context.read<AppState>().projectsService
        .getProjectsByStatus('completed');
    setState(() {});
  }

  Future<void> _exportPDF() async {
    final pdf = Document();
    
    // Add user info
    // Add featured projects
    // Add skills
    
    final bytes = await pdf.save();
    
    // Share or download
    await Share.shareFiles([path], text: 'My Portfolio');
  }

  Future<void> _getShareLink() async {
    final slug = "${user.name.toLowerCase().replaceAll(' ', '-')}";
    final link = 'https://innovatehub.app/u/$slug';
    
    Share.share(link);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Portfolio'),
        actions: [
          IconButton(icon: Icon(Icons.download), onPressed: _exportPDF),
          IconButton(icon: Icon(Icons.share), onPressed: _getShareLink),
        ],
      ),
      body: Column(
        children: [
          // Preview
          PortfolioPreviewCard(projects: _featured),
          // Projects list with reorder
          ReorderableListView(
            onReorder: (oldIndex, newIndex) {
              setState(() {
                final item = _featured.removeAt(oldIndex);
                _featured.insert(newIndex, item);
              });
              // Save to Firestore
            },
            children: [
              for (final projectId in _featured)
                ProjectTile(key: ValueKey(projectId), projectId: projectId),
            ],
          ),
        ],
      ),
    );
  }
}
```

---

## 💼 INVESTOR SCREENS

### 4. BrowseIdeasScreen
**Path**: `lib/screens/investor/browse_ideas_screen.dart`

**Purpose**: Real-time stream of student ideas with advanced filtering

**Key Features**:
- Real-time ideas stream (live updates)
- Filters: stage, tech stack, domain tags, newest first
- Idea cards with "Express Interest" button
- Expand to see full description + creator profile
- Heart animation on interest

**Real-Time Logic**:
```
Firestore: ideas collection
             ↓
StreamBuilder listening to Firestore
             ↓
Applied filters (stage, tags)
             ↓
IdeaCard with Heart ❤️ animation
             ↓
Tap → ideasService.expressInterest(ideaId, investorId)
             ↓
Notification sent to student INSTANTLY
```

**Code Template**:
```dart
class BrowseIdeasScreen extends StatefulWidget {
  @override
  State<BrowseIdeasScreen> createState() => _BrowseIdeasScreenState();
}

class _BrowseIdeasScreenState extends State<BrowseIdeasScreen> {
  String _selectedStage = 'All'; // concept|prototype|launched
  List<String> _selectedTags = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Browse Ideas')),
      body: Column(
        children: [
          // Filters
          _buildStageFilter(),
          _buildTagFilter(),
          
          // Real-time stream
          Expanded(
            child: StreamBuilder<List<dynamic>>(
              stream: context.read<AppState>().ideasService.getAllIdeas(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) return CircularProgressIndicator();
                
                var ideas = (snapshot.data as List<dynamic>?)
                    ?.whereType<IdeaModel>()
                    .toList() ?? [];
                
                // Apply filters
                ideas = ideas.where((idea) {
                  if (_selectedStage != 'All' && idea.stage != _selectedStage)
                    return false;
                  if (_selectedTags.isNotEmpty &&
                      !_selectedTags.any((tag) => idea.tags.contains(tag)))
                    return false;
                  return true;
                }).toList();
                
                return ListView.builder(
                  itemCount: ideas.length,
                  itemBuilder: (context, i) => IdeaCard(
                    idea: ideas[i],
                    onInterest: () => _expressInterest(ideas[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _expressInterest(IdeaModel idea) async {
    await context.read<AppState>().ideasService.addInterestedInvestor(
      ideaId: idea.id,
      investorId: context.read<AppState>().currentUser!.uid,
    );
    
    // Show notification
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Interest notified to ${idea.createdByName}')),
    );
  }
}
```

---

### 5. FundingOffersScreen
**Path**: `lib/screens/investor/funding_offers_screen.dart`

**Purpose**: Create and track funding offers to students

**Key Features**:
- Form: select student/team, amount, equity%, vesting schedule, conditions
- Offers list with status badges (pending/accepted/declined)
- Send offer → notification to student
- Track acceptance rate in analytics

**Code Template**:
```dart
class FundingOffersScreen extends StatefulWidget {
  @override
  State<FundingOffersScreen> createState() => _FundingOffersScreenState();
}

class _FundingOffersScreenState extends State<FundingOffersScreen> with TabsMixin {
  String? selectedStudent;
  double amount = 50000;
  double equity = 5;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Funding Offers')),
      body: TabBarView(
        children: [
          // Create Offer
          SingleChildScrollView(
            child: Column(
              children: [
                // Student selector
                StudentSelectorField(
                  onSelected: (student) => setState(() => selectedStudent = student.id),
                ),
                // Amount
                AmountField(
                  initialValue: amount,
                  onChanged: (val) => setState(() => amount = val),
                ),
                // Equity
                EquityField(
                  initialValue: equity,
                  onChanged: (val) => setState(() => equity = val),
                ),
                // Conditions textarea
                // Send button
              ],
            ),
          ),
          
          // Active Offers
          StreamBuilder<List<OfferModel>>(
            stream: context.read<AppState>().offersService
                .getInvestorOffers(context.read<AppState>().currentUser!.uid),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return CircularProgressIndicator();
              
              return ListView.builder(
                itemCount: snapshot.data!.length,
                itemBuilder: (context, i) => OfferCard(offer: snapshot.data![i]),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _sendOffer() async {
    final offerId = await context.read<AppState>().offersService.createOffer(
      toStudentId: selectedStudent!,
      fromInvestorId: context.read<AppState>().currentUser!.uid,
      amount: amount,
      equity: equity,
      conditions: conditionsController.text,
    );
    
    // Notify student
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Offer sent!')),
    );
  }
}
```

---

### 6. TalentRadarScreen
**Path**: `lib/screens/investor/talent_radar_screen.dart`

**Purpose**: Discover and watchlist talented students

**Key Features**:
- Filter by: skills, min GPA, min projects, activity level
- Student discovery cards (similar to LinkedIn)
- Swipe left/right (skip/save to watchlist)
- Watchlists (private collections)
- Analytics: view profile button

**Code Template**:
```dart
class TalentRadarScreen extends StatefulWidget {
  @override
  State<TalentRadarScreen> createState() => _TalentRadarScreenState();
}

class _TalentRadarScreenState extends State<TalentRadarScreen> {
  List<String> filters = [];
  List<UserModel> _cards = [];
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    _cards = await context.read<AppState>().usersService
        .searchStudents(filters: filters);
    setState(() {});
  }

  void _swipeRight(UserModel student) {
    // Add to watchlist
    context.read<AppState>().usersService.addToWatchlist(
      investorId: context.read<AppState>().currentUser!.uid,
      studentId: student.id,
    );
    _nextCard();
  }

  void _nextCard() {
    setState(() => _currentIndex++);
    if (_currentIndex >= _cards.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No more students')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_currentIndex >= _cards.length) {
      return Center(child: Text('No more students'));
    }

    return Scaffold(
      appBar: AppBar(title: Text('Talent Radar')),
      body: Column(
        children: [
          // Filter chips
          FilterChips(onChanged: (f) {
            setState(() => filters = f);
            _loadStudents();
          }),
          
          // Card stack
          Expanded(
            child: Swipable(
              child: StudentDiscoveryCard(student: _cards[_currentIndex]),
              onSwipeLeft: () => _nextCard(),
              onSwipeRight: () => _swipeRight(_cards[_currentIndex]),
            ),
          ),
        ],
      ),
    );
  }
}
```

---

## 🧑‍🏫 MENTOR SCREENS

### 7. HostSessionScreen
**Path**: `lib/screens/mentor/host_session_screen.dart`

**Purpose**: Create mentorship sessions with booking slots

**Features**:
- Form: topic, description, date, time, slots
- Zoom link input (optional)
- Tag selection (AI, Flutter, etc.)
- Sessions list showing booked count / total slots
- Real-time updates on registrations

**Code Template**:
```dart
class HostSessionScreen extends StatefulWidget {
  @override
  State<HostSessionScreen> createState() => _HostSessionScreenState();
}

class _HostSessionScreenState extends State<HostSessionScreen> {
  final topicController = TextEditingController();
  final descriptionController = TextEditingController();
  final zoomLinkController = TextEditingController();
  
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  int slots = 10;
  List<String> selectedTags = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Host Session')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Topic
            TextField(
              controller: topicController,
              decoration: InputDecoration(labelText: 'Topic'),
            ),
            // Description
            TextField(
              controller: descriptionController,
              decoration: InputDecoration(labelText: 'Description'),
              maxLines: 3,
            ),
            // Date + Time
            DateTimeSelector(
              onDateChanged: (date) => setState(() => selectedDate = date),
              onTimeChanged: (time) => setState(() => selectedTime = time),
            ),
            // Slots
            Slider(
              value: slots.toDouble(),
              min: 1,
              max: 20,
              onChanged: (val) => setState(() => slots = val.toInt()),
            ),
            // Zoom link
            TextField(
              controller: zoomLinkController,
              decoration: InputDecoration(labelText: 'Zoom Link (optional)'),
            ),
            // Tags
            TagSelector(tags: selectedTags, onChanged: (t) =>
              setState(() => selectedTags = t)
            ),
            // Post button
            ElevatedButton(
              onPressed: _postSession,
              child: Text('Post Session'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _postSession() async {
    if (selectedDate == null || selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please select date and time')),
      );
      return;
    }

    final sessionId = await context.read<AppState>().postSession(
      topic: topicController.text,
      description: descriptionController.text,
      date: selectedDate!,
      time: selectedTime!,
      slots: slots,
      zoomLink: zoomLinkController.text.isEmpty ? null : zoomLinkController.text,
      tags: selectedTags,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Session posted! Students can now book.')),
    );
  }
}
```

---

### 8. ProjectReviewScreen
**Path**: `lib/screens/mentor/project_review_screen.dart`

**Purpose**: Review student projects, provide feedback

**Features**:
- Queue of projects requesting review
- Accept/decline buttons
- Feedback form: text + voice note upload
- Feedback appears on student's project instantly
- History of reviewed projects

**Code Template**:
```dart
class ProjectReviewScreen extends StatefulWidget {
  @override
  State<ProjectReviewScreen> createState() => _ProjectReviewScreenState();
}

class _ProjectReviewScreenState extends State<ProjectReviewScreen> with TabsMixin {
  final feedbackController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Project Reviews')),
      body: TabBarView(
        children: [
          // Pending reviews
          StreamBuilder<List<ProjectModel>>(
            stream: context.read<AppState>().projectsService
                .getPendingReviews(mentorId: context.read<AppState>().currentUser!.uid),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return CircularProgressIndicator();
              
              return ListView.builder(
                itemCount: snapshot.data!.length,
                itemBuilder: (context, i) {
                  final project = snapshot.data![i];
                  return ProjectReviewCard(
                    project: project,
                    onAccept: () => _acceptReview(project),
                    onDecline: () => _declineReview(project),
                  );
                },
              );
            },
          ),
          
          // Completed reviews
          StreamBuilder<List<FeedbackModel>>(
            stream: context.read<AppState>().feedbackService
                .getMentorFeedback(mentorId: context.read<AppState>().currentUser!.uid),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return CircularProgressIndicator();
              
              return ListView.builder(
                itemCount: snapshot.data!.length,
                itemBuilder: (context, i) => FeedbackCard(
                  feedback: snapshot.data![i],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> _acceptReview(ProjectModel project) async {
    // Show feedback modal
    showDialog(
      context: context,
      builder: (context) => FeedbackDialog(
        onSubmit: (feedback, voiceUrl) {
          _submitFeedback(project.id, feedback, voiceUrl);
        },
      ),
    );
  }

  Future<void> _submitFeedback(
    String projectId,
    String feedbackText,
    String? voiceUrl,
  ) async {
    await context.read<AppState>().feedbackService.createFeedback(
      projectId: projectId,
      mentorId: context.read<AppState>().currentUser!.uid,
      text: feedbackText,
      voiceUrl: voiceUrl,
    );

    // Notify student
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Feedback sent to student!')),
    );
  }
}
```

---

### 9. ResourceLibraryScreen
**Path**: `lib/screens/mentor/resource_library_screen.dart`

**Purpose**: Organize and share educational resources

**Features**:
- Upload PDFs, videos, links
- Organize by topic tags
- Students can browse by tag
- Download/share options
- Analytics: view count per resource

---

## 🎯 OPTIMIZATION & PERFORMANCE

### Real-Time Updates Pattern
```dart
// ✅ DO: Use StreamBuilder with proper key management
StreamBuilder<List<EventModel>>(
  stream: eventsService.getAllEventsStream(),
  builder: (context, snapshot) {
    if (snapshot.data == null) return Placeholder();
    return ListView.builder(
      key: ValueKey('events-${snapshot.data!.length}'),
      itemBuilder: ...
    );
  },
)

// ❌ DON'T: Rebuild entire screen on each event
StreamBuilder<User?>(
  stream: authChanges(),
  builder: (context, snapshot) {
    return YourScreen(); // Rebuilds everything!
  },
)
```

### Pagination for Large Lists
```dart
class PaginatedEventsList extends StatefulWidget {
  @override
  State<PaginatedEventsList> createState() => _PaginatedEventsListState();
}

class _PaginatedEventsListState extends State<PaginatedEventsList> {
  int _pageSize = 20;
  DocumentSnapshot? _lastDocument;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemBuilder: (context, i) {
        if (i == _events.length - 2) {
          _loadMoreEvents();
        }
        return EventCard(event: _events[i]);
      },
    );
  }

  Future<void> _loadMoreEvents() async {
    final newDocuments = await eventsService.getEventsPage(
      pageSize: _pageSize,
      startAfter: _lastDocument,
    );
    setState(() {
      _lastDocument = newDocuments.last;
      _events.addAll(newDocuments);
    });
  }
}
```

---

## 📊 Services to Create

### 1. OffersService
```dart
class OffersService {
  // createOffer()
  // getInvestorOffers()
  // getStudentOffers()
  // acceptOffer()
  // declineOffer()
}
```

### 2. FeedbackService
```dart
class FeedbackService {
  // createFeedback(projectId, mentorId, text, voiceUrl)
  // getFeedbackByProject()
  // getMentorFeedback()
}
```

### 3. WatchlistService
```dart
class WatchlistService {
  // addToWatchlist()
  // removeFromWatchlist()
  // getWatchlist()
}
```

---

## ✅ Implementation Checklist

- [ ] IdeaStudioScreen
- [ ] TeamFinderScreen
- [ ] PortfolioBuilderScreen
- [ ] BrowseIdeasScreen
- [ ] FundingOffersScreen
- [ ] TalentRadarScreen
- [ ] HostSessionScreen
- [ ] ProjectReviewScreen
- [ ] ResourceLibraryScreen
- [ ] OffersService
- [ ] FeedbackService
- [ ] WatchlistService
- [ ] AI Integration (OpenAI)
- [ ] FCM Notifications
- [ ] Analytics Events

---

**Happy Building! 🚀**
