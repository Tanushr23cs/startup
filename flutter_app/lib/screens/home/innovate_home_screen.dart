import 'package:flutter/material.dart';
import 'home_widgets.dart';
import 'home_drawer.dart';

class InnovateHomeScreen extends StatefulWidget {
  const InnovateHomeScreen({super.key});

  @override
  State<InnovateHomeScreen> createState() => _InnovateHomeScreenState();
}

class _InnovateHomeScreenState extends State<InnovateHomeScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      drawer: const HomeDrawer(),
      appBar: AppBar(
        title: const Text(
          'Innovate Hub',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Search clicked')),
              );
            },
          ),
          Stack(
            alignment: Alignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Notifications opened')),
                  );
                },
              ),
              Positioned(
                right: 12,
                top: 12,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 12,
                    minHeight: 12,
                  ),
                  child: const Text(
                    '3',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 8,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16.0, left: 8.0),
            child: GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Profile opened')),
                );
              },
              child: const CircleAvatar(
                radius: 16,
                backgroundImage: NetworkImage(
                    'https://ui-avatars.com/api/?name=Tanush&background=random'),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Add new project')),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 360;
            final maxContentWidth = constraints.maxWidth > 980 ? 980.0 : constraints.maxWidth;
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxContentWidth),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(height: isCompact ? 12 : 16),
                      GreetingSection(isLoading: _isLoading),
                      SizedBox(height: isCompact ? 20 : 24),
                      const SearchBarWidget(),
                      SizedBox(height: isCompact ? 20 : 24),
                      CategoriesSection(
                        isLoading: _isLoading,
                        onCategoryTap: (name) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Category selected: $name')),
                          );
                        },
                      ),
                      SizedBox(height: isCompact ? 28 : 32),
                      FeaturedProjectsSection(
                        isLoading: _isLoading,
                        onSeeAllTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Viewing all featured projects')),
                          );
                        },
                        onProjectTap: (id) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Opening project: $id')),
                          );
                        },
                      ),
                      SizedBox(height: isCompact ? 28 : 32),
                      TrendingSection(
                        isLoading: _isLoading,
                        onProjectTap: (index) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Opening trending project #${index + 1}')),
                          );
                        },
                      ),
                      SizedBox(height: isCompact ? 28 : 32),
                      RecentActivitiesSection(
                        isLoading: _isLoading,
                        onActivityTap: (text) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(text)),
                          );
                        },
                      ),
                      const SizedBox(height: 88), // Padding for FAB + AI button
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
