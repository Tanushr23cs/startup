import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import 'home_feed_screen.dart';
import 'explore_projects_screen.dart';
import 'connect_screen.dart';
import 'profile_screen.dart';
import 'notifications_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    HomeFeedScreen(),
    ExploreProjectsScreen(),
    ConnectScreen(),
    NotificationsScreen(),
    ProfileScreen(),
  ];

  final List<String> _labels = ['Feed', 'Projects', 'Connect', 'Alerts', 'Profile'];
  final List<IconData> _icons = [
    Icons.home_rounded,
    Icons.rocket_launch_rounded,
    Icons.people_rounded,
    Icons.notifications_rounded,
    Icons.person_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: Colors.white.withValues(alpha: 0.1),
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() {
              _selectedIndex = index;
            });
          },
          backgroundColor: const Color(0xFF101435),
          indicatorColor: const Color(0xFF4F46E5).withValues(alpha: 0.2),
          destinations: List.generate(
            _labels.length,
            (index) => NavigationDestination(
              icon: Icon(_icons[index]),
              label: _labels[index],
              selectedIcon: Icon(
                _icons[index],
                color: const Color(0xFF60A5FA),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

