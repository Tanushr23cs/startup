import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../widgets/project_card.dart';
import '../widgets/custom_button.dart';
import '../models/project_model.dart';
import 'student/idea_studio_screen.dart';

class ExploreProjectsScreen extends StatefulWidget {
  const ExploreProjectsScreen({super.key});

  @override
  State<ExploreProjectsScreen> createState() => _ExploreProjectsScreenState();
}

class _ExploreProjectsScreenState extends State<ExploreProjectsScreen> {
  String _searchQuery = '';
  String _statusFilter = 'All';
  static const List<String> _statusFilters = ['All', 'planning', 'in-progress', 'completed'];

  String _labelForStatus(String status) {
    switch (status) {
      case 'in-progress':
        return 'In Progress';
      case 'planning':
        return 'Planning';
      case 'completed':
        return 'Completed';
      default:
        return 'All';
    }
  }

  List<ProjectModel> _applySearch(List<ProjectModel> projects) {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return projects;
    return projects.where((p) {
      final haystack = [
        p.title,
        p.description,
        p.createdByName,
        p.category,
        ...p.tags,
        ...p.techStack,
      ].join(' ').toLowerCase();
      return haystack.contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();
    final isCompact = MediaQuery.of(context).size.width < 360;

    return Scaffold(
      appBar: AppBar(
        title: const Text('📂 Explore Projects', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20)),
        elevation: 0,
      ),
      body: Column(
        children: [
          /// Search & Filter
          Padding(
            padding: EdgeInsets.all(isCompact ? 12 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Search Bar
                TextField(
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Search projects...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                ),
                const SizedBox(height: 16),

                /// Status Filter
                Text(
                  'Filter by Status',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _statusFilters.map((status) {
                      final isSelected = status == _statusFilter;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              setState(() {
                                _statusFilter = status;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFF4F46E5) : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: const Color(0xFF4F46E5),
                                  width: isSelected ? 0 : 1,
                                ),
                              ),
                              child: Text(
                                _labelForStatus(status),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isSelected ? Colors.white : const Color(0xFF60A5FA),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
          ),

          /// Projects List
          Expanded(
            child: StreamBuilder<List<ProjectModel>>(
              stream: appState.projectsService.getAllProjects(
                status: _statusFilter == 'All' ? null : _statusFilter,
              ),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                final projects = snapshot.data ?? <ProjectModel>[];
                final filteredProjects = _applySearch(projects);

                if (filteredProjects.isEmpty) {
                  return Center(
                    child: TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOutCubic,
                      builder: (context, value, child) {
                        return Transform.scale(
                          scale: 0.8 + (0.2 * value),
                          child: Opacity(
                            opacity: value,
                            child: child,
                          ),
                        );
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text('📂 No projects found', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          const Text('Try adjusting your filters'),
                          const SizedBox(height: 24),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final buttonWidth = constraints.maxWidth < 320
                                  ? constraints.maxWidth * 0.8
                                  : 180.0;
                              return CustomButton(
                                label: 'Create a Project',
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const IdeaStudioScreen(),
                                    ),
                                  );
                                },
                                width: buttonWidth,
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.symmetric(horizontal: isCompact ? 12 : 16),
                  itemCount: filteredProjects.length,
                  itemBuilder: (context, index) {
                    final project = filteredProjects[index];
                    return ProjectCard(
                      id: project.id,
                      title: project.title,
                      description: project.description,
                      imageUrl: project.imageUrl,
                      createdByName: project.createdByName,
                      createdByImage: project.createdByImage,
                      techStack: project.techStack,
                      status: project.status,
                      upvotes: project.upvotesCount,
                      members: project.members.length,
                      onTap: () {
                        // Navigate to project detail
                      },
                      onUpvoteTap: () {
                        appState.projectsService.toggleUpvote(
                          project.id,
                          appState.currentUser!.uid,
                        );
                      },
                      onJoinTap: () {
                        // Show join dialog or navigate
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
