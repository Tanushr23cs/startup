import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../models/user_model.dart';

// COLORS
const _kPrimary = Color(0xFF6C63FF);
const _kGreen = Color(0xFF10B981);
const _kCard = Color(0xFF1A2235);
const _kBorder = Color(0x10FFFFFF);

class StudentHomeFeedScreen extends StatelessWidget {
  const StudentHomeFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E1A),
      body: Consumer<AppState>(
        builder: (context, appState, _) {
          return StreamBuilder<UserModel?>(
            stream: appState.currentUserStream(),
            builder: (context, snapshot) {
              final user = snapshot.data;

              return SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: _StatsStrip(
                    skillCount: user?.skills.length ?? 0,
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ───────── STATS STRIP ─────────
class _StatsStrip extends StatelessWidget {
  final int skillCount;

  const _StatsStrip({required this.skillCount});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'Projects',
            target: 3,
            icon: Icons.folder,
            accentColor: _kPrimary,
            trend: '+1',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _StatCard(
            label: 'Skills',
            target: skillCount,
            icon: Icons.star,
            accentColor: _kGreen,
            trend: 'Active',
          ),
        ),
      ],
    );
  }
}

// ───────── STAT CARD ─────────
class _StatCard extends StatelessWidget {
  final String label;
  final int target;
  final IconData icon;
  final Color accentColor;
  final String trend;

  const _StatCard({
    required this.label,
    required this.target,
    required this.icon,
    required this.accentColor,
    required this.trend,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _kCard,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _kBorder),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: Container(
              width: 4,
              color: accentColor,
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 14, 14, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(icon, color: accentColor),
                const SizedBox(height: 8),

                Text(
                  '$target',
                  style: GoogleFonts.syne(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  label,
                  style: GoogleFonts.dmSans(
                    color: Colors.grey,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 6),

                Text(
                  trend,
                  style: GoogleFonts.dmSans(
                    color: accentColor,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}