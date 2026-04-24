import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// Color constants
const _kPrimary = Color(0xFF6C63FF);
const _kTeal = Color(0xFF00D4FF);
const _kGreen = Color(0xFF10B981);
const _kAmber = Color(0xFFF59E0B);
const _kSurface = Color(0xFF0A0E1A);
const _kCard = Color(0xFF131929);
const _kBorder = Color(0x10FFFFFF);

class HomeFeedScreen extends StatefulWidget {
  const HomeFeedScreen({super.key});

  @override
  State<HomeFeedScreen> createState() => _HomeFeedScreenState();
}

class _HomeFeedScreenState extends State<HomeFeedScreen>
    with SingleTickerProviderStateMixin {
  String _searchQuery = '';
  String? _selectedTag;
  bool _showSearchInput = false;
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kSurface,
      body: Stack(
        children: [
          CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 0,
                backgroundColor: _kSurface,
                elevation: 0,
                title: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [_kPrimary, _kTeal],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.hub_rounded,
                          color: Colors.white, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Text('InnovateHub',
                        style: GoogleFonts.syne(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 20)),
                  ],
                ),
                actions: [
                  IconButton(
                    onPressed: () {
                      setState(() {
                        _showSearchInput = !_showSearchInput;
                        if (!_showSearchInput) _searchQuery = '';
                      });
                    },
                    icon: const Icon(Icons.search, color: Colors.white),
                  ),
                ],
              ),

              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    if (_showSearchInput) _buildSearchBar(),

                    const SizedBox(height: 20),

                    _buildSectionHeader("YOUR STATS"),
                    const SizedBox(height: 10),
                    _buildStatsCards(),

                    const SizedBox(height: 20),

                    _buildSectionHeader("QUICK ACTIONS"),
                    const SizedBox(height: 10),
                    _buildQuickActions(),

                    const SizedBox(height: 20),

                    _buildSectionHeader("MORE TOOLS"),
                    const SizedBox(height: 10),
                    _buildMoreActions(),

                    const SizedBox(height: 20),

                    _buildSectionHeader("ACTIVITY FEED"),
                    const SizedBox(height: 10),
                    _buildActivityFeed(),

                    const SizedBox(height: 20),

                    _buildSectionHeader("TRENDING TAGS"),
                    const SizedBox(height: 10),
                    _buildTrendingTags(),

                    const SizedBox(height: 20),

                    _buildSectionHeader("PEOPLE TO FOLLOW"),
                    const SizedBox(height: 10),
                    _buildPeopleToFollow(),

                    const SizedBox(height: 20),

                    _buildSectionHeader("RECOMMENDED PROJECTS"),
                    const SizedBox(height: 10),
                    _buildRecommendedProjects(),

                    const SizedBox(height: 20),

                    _buildSectionHeader("UPCOMING EVENTS"),
                    const SizedBox(height: 10),
                    _buildUpcomingEvents(),

                    const SizedBox(height: 20),

                    _buildSectionHeader("RESOURCES"),
                    const SizedBox(height: 10),
                    _buildResources(),
                  ]),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: _kCard,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // ---------------- SEARCH ----------------
  Widget _buildSearchBar() {
    return TextField(
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: "Search...",
        hintStyle: const TextStyle(color: Colors.white54),
        filled: true,
        fillColor: _kCard,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onChanged: (val) {
        setState(() => _searchQuery = val);
      },
    );
  }

  // ---------------- HEADER ----------------
  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: GoogleFonts.dmSans(
          color: Colors.white70,
          fontSize: 14,
          fontWeight: FontWeight.bold),
    );
  }

  // ---------------- STATS ----------------
  Widget _buildStatsCards() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _statCard("Projects", "3"),
        _statCard("Connections", "12"),
        _statCard("Events", "5"),
      ],
    );
  }

  Widget _statCard(String title, String value) {
    return GestureDetector(
      onTap: () => _showSnack("$title opened"),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _kCard,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(value,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold)),
            Text(title,
                style: const TextStyle(color: Colors.white54, fontSize: 12)),
          ],
        ),
      ),
    );
  }

  // ---------------- QUICK ACTIONS ----------------
  Widget _buildQuickActions() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _action("🚀", "Idea"),
        _action("👥", "Team"),
        _action("📅", "Events"),
      ],
    );
  }

  Widget _action(String emoji, String text) {
    return GestureDetector(
      onTap: () => _showSnack("$text selected"),
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Text(emoji, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 5),
          Text(text, style: const TextStyle(color: Colors.white)),
        ],
      ),
    );
  }

  // ---------------- MORE ACTIONS ----------------
  Widget _buildMoreActions() {
    final actions = [
      _ActionItem(Icons.people_alt_rounded, "Mentors"),
      _ActionItem(Icons.chat_bubble_outline, "Messages"),
      _ActionItem(Icons.workspace_premium_outlined, "Challenges"),
      _ActionItem(Icons.menu_book_outlined, "Library"),
      _ActionItem(Icons.public, "Community"),
      _ActionItem(Icons.settings_outlined, "Settings"),
    ];

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: actions.map((item) {
        return GestureDetector(
          onTap: () => _showSnack("${item.label} opened"),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: _kCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _kBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(item.icon, color: Colors.white70, size: 18),
                const SizedBox(width: 8),
                Text(item.label,
                    style: const TextStyle(color: Colors.white)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // ---------------- ACTIVITY ----------------
  Widget _buildActivityFeed() {
    return Column(
      children: [
        ListTile(
          onTap: () => _showSnack("Opening activity: New idea posted"),
          title:
              const Text("New idea posted", style: TextStyle(color: Colors.white)),
          subtitle:
              const Text("2 hrs ago", style: TextStyle(color: Colors.white54)),
        ),
        ListTile(
          onTap: () => _showSnack("Opening activity: Hackathon soon"),
          title: const Text("Hackathon soon",
              style: TextStyle(color: Colors.white)),
          subtitle:
              const Text("Coming soon", style: TextStyle(color: Colors.white54)),
        ),
      ],
    );
  }

  // ---------------- TAGS ----------------
  Widget _buildTrendingTags() {
    final tags = ["#AI", "#Flutter", "#Hackathon"];

    return Wrap(
      spacing: 10,
      children: tags.map((tag) {
        return GestureDetector(
          onTap: () {
            setState(() => _selectedTag = tag);
            _showSnack("Tag selected: $tag");
          },
          child: Chip(
            label: Text(tag),
            backgroundColor: _kCard,
            labelStyle: const TextStyle(color: Colors.white),
          ),
        );
      }).toList(),
    );
  }

  // ---------------- PEOPLE ----------------
  Widget _buildPeopleToFollow() {
    final people = [
      _ProfileItem("Ava Carter", "Product Designer", "12 mutuals"),
      _ProfileItem("Noah Patel", "AI Engineer", "8 mutuals"),
      _ProfileItem("Liam Chen", "Growth Lead", "5 mutuals"),
    ];

    return SizedBox(
      height: 130,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: people.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, index) {
          final person = people[index];
          return GestureDetector(
            onTap: () => _showSnack("Viewing ${person.name}"),
            child: Container(
              width: 190,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _kCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: _kBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 18,
                        backgroundColor: _kPrimary.withOpacity(0.2),
                        child: Text(
                          person.initials,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          person.name,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(person.role,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12)),
                  const Spacer(),
                  Text(person.meta,
                      style:
                          const TextStyle(color: Colors.white54, fontSize: 11)),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ---------------- PROJECTS ----------------
  Widget _buildRecommendedProjects() {
    final projects = [
      _ProjectItem("Campus Ride Share", "Prototype", "#Sustainability"),
      _ProjectItem("Smart Study Coach", "MVP", "#AI"),
      _ProjectItem("Hackathon Toolkit", "Open", "#Community"),
    ];

    return Column(
      children: projects.map((project) {
        return GestureDetector(
          onTap: () => _showSnack("Opening ${project.title}"),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _kCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _kBorder),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: _kPrimary.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.lightbulb_outline,
                      color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(project.title,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(project.stage,
                          style: const TextStyle(
                              color: Colors.white54, fontSize: 12)),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _kSurface,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(project.tag,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 11)),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // ---------------- EVENTS ----------------
  Widget _buildUpcomingEvents() {
    final events = [
      _EventItem("Demo Day Pitch Prep", "Apr 18, 6:00 PM"),
      _EventItem("AI Builders Meetup", "Apr 24, 5:30 PM"),
      _EventItem("Startup Finance 101", "May 2, 4:00 PM"),
    ];

    return Column(
      children: events.map((event) {
        return ListTile(
          onTap: () => _showSnack("Viewing ${event.title}"),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.event, color: Colors.white70),
          title: Text(event.title, style: const TextStyle(color: Colors.white)),
          subtitle:
              Text(event.time, style: const TextStyle(color: Colors.white54)),
          trailing:
              const Icon(Icons.arrow_forward_ios, color: Colors.white30, size: 16),
        );
      }).toList(),
    );
  }

  // ---------------- RESOURCES ----------------
  Widget _buildResources() {
    final resources = [
      _ResourceItem(Icons.play_circle_outline, "Pitch Deck Guide"),
      _ResourceItem(Icons.analytics_outlined, "Market Research"),
      _ResourceItem(Icons.design_services_outlined, "Design Kit"),
      _ResourceItem(Icons.code, "API Docs"),
    ];

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: resources.map((resource) {
        return GestureDetector(
          onTap: () => _showSnack("Opening ${resource.label}"),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: _kCard,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _kBorder),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(resource.icon, color: Colors.white70, size: 18),
                const SizedBox(width: 8),
                Text(resource.label,
                    style: const TextStyle(color: Colors.white)),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ActionItem {
  final IconData icon;
  final String label;

  const _ActionItem(this.icon, this.label);
}

class _ProfileItem {
  final String name;
  final String role;
  final String meta;

  const _ProfileItem(this.name, this.role, this.meta);

  String get initials {
    final parts = name.split(' ');
    if (parts.length == 1) return parts.first[0];
    return "${parts.first[0]}${parts.last[0]}";
  }
}

class _ProjectItem {
  final String title;
  final String stage;
  final String tag;

  const _ProjectItem(this.title, this.stage, this.tag);
}

class _EventItem {
  final String title;
  final String time;

  const _EventItem(this.title, this.time);
}

class _ResourceItem {
  final IconData icon;
  final String label;

  const _ResourceItem(this.icon, this.label);
}
