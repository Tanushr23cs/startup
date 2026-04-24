import 'package:flutter/material.dart';
import '../home_feed_screen.dart';
import '../profile_screen.dart';
import '../notifications_screen.dart';

class MentorDashboardShell extends StatefulWidget {
  const MentorDashboardShell({super.key});

  @override
  State<MentorDashboardShell> createState() => _MentorDashboardShellState();
}

class _MentorDashboardShellState extends State<MentorDashboardShell> {
  int _selectedIndex = 0;

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const HomeFeedScreen(),  // Project Review Queue
      const Placeholder(),     // Host Session – TBD
      const Placeholder(),     // Resource Library – TBD
      const NotificationsScreen(),
      const ProfileScreen(),
    ];
  }

  static const _navItems = [
    _NavItem(icon: Icons.assignment_outlined, activeIcon: Icons.assignment_rounded, label: 'Reviews'),
    _NavItem(icon: Icons.school_outlined, activeIcon: Icons.school_rounded, label: 'Sessions'),
    _NavItem(icon: Icons.menu_book_outlined, activeIcon: Icons.menu_book_rounded, label: 'Resources'),
    _NavItem(icon: Icons.notifications_none_rounded, activeIcon: Icons.notifications_rounded, label: 'Alerts'),
    _NavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profile'),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: _ProfessionalNavBar(
        selectedIndex: _selectedIndex,
        items: _navItems,
        accentColor: const Color(0xFFF59E0B), // amber for mentor
        onTap: (i) => setState(() => _selectedIndex = i),
      ),
    );
  }
}

// ─── Shared widgets ──────────────────────────────────────────────────────────

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem({required this.icon, required this.activeIcon, required this.label});
}

class _ProfessionalNavBar extends StatelessWidget {
  final int selectedIndex;
  final List<_NavItem> items;
  final ValueChanged<int> onTap;
  final Color accentColor;

  const _ProfessionalNavBar({
    required this.selectedIndex,
    required this.items,
    required this.onTap,
    this.accentColor = const Color(0xFF6C63FF),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF0F1626),
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.06), width: 1),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.4),
            blurRadius: 20,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: List.generate(items.length, (index) {
              final item = items[index];
              final isSelected = index == selectedIndex;
              return Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTap(index),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 200),
                        child: Icon(
                          isSelected ? item.activeIcon : item.icon,
                          key: ValueKey(isSelected),
                          size: 22,
                          color: isSelected ? accentColor : const Color(0xFF4A5568),
                        ),
                      ),
                      const SizedBox(height: 4),
                      AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 200),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                          color: isSelected ? accentColor : const Color(0xFF4A5568),
                        ),
                        child: Text(item.label),
                      ),
                      const SizedBox(height: 4),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: isSelected ? 20 : 0,
                        height: 2,
                        decoration: BoxDecoration(
                          color: accentColor,
                          borderRadius: BorderRadius.circular(1),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
