import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../models/user_model.dart';
import 'login_screen.dart';
import 'dashboards/student_dashboard_shell.dart';
import 'dashboards/investor_dashboard_shell.dart';
import 'dashboards/mentor_dashboard_shell.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        debugPrint('[AuthGate] Auth state: ${authSnapshot.connectionState}, user: ${authSnapshot.data?.email}');

        // 1. Still connecting – show branded loading
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScreen(message: 'Initializing...');
        }

        final firebaseUser = authSnapshot.data;

        // 2. No user – show login
        if (firebaseUser == null) {
          return const LoginScreen();
        }

        // 3. User is signed in – stream their Firestore profile
        // Pass the uid directly from the firebase user (avoids timing issues
        // with auth.currentUser not being updated in AppState yet).
        return _ProfileRouter(uid: firebaseUser.uid);
      },
    );
  }
}

/// Separate widget to stream the Firestore user profile for a given [uid].
class _ProfileRouter extends StatelessWidget {
  final String uid;
  const _ProfileRouter({required this.uid});

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();

    return StreamBuilder<UserModel?>(
      stream: appState.usersService.getUserStream(uid),
      builder: (context, userSnapshot) {
        debugPrint('[AuthGate] User profile state: ${userSnapshot.connectionState}, '
            'hasData: ${userSnapshot.hasData}, data: ${userSnapshot.data?.name}');

        // Loading
        if (userSnapshot.connectionState == ConnectionState.waiting) {
          return const _LoadingScreen(message: 'Loading profile...');
        }

        // Error
        if (userSnapshot.hasError) {
          debugPrint('[AuthGate] Error: ${userSnapshot.error}');
          return _ErrorScreen(
            message: 'Could not load profile.\n${userSnapshot.error}',
            onSignOut: () => FirebaseAuth.instance.signOut(),
          );
        }

        final user = userSnapshot.data;

        if (user != null) {
          debugPrint('[AuthGate] User found with role: ${user.role}');
          switch (user.role) {
            case 'investor':
              return const InvestorDashboardShell();
            case 'mentor':
              return const MentorDashboardShell();
            case 'student':
            default:
              return const StudentDashboardShell();
          }
        }

        // Firebase user exists but Firestore profile is missing.
        // Auto-create a default profile and wait for the stream to update.
        debugPrint('[AuthGate] No profile found – attempting auto-create');
        _ensureProfile(context, uid);

        return const _LoadingScreen(message: 'Setting up your profile...');
      },
    );
  }

  Future<void> _ensureProfile(BuildContext context, String uid) async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) return;
    try {
      final appState = context.read<AppState>();
      final existing = await appState.usersService.getUserById(uid);
      if (existing == null) {
        await appState.usersService.createUserProfile(
          userId: uid,
          name: firebaseUser.displayName ?? firebaseUser.email?.split('@').first ?? 'User',
          email: firebaseUser.email ?? '',
          bio: 'Welcome to InnovateHub!',
          role: 'student',
          profileImageUrl: firebaseUser.photoURL,
        );
        debugPrint('[AuthGate] Auto-created profile for $uid');
      }
    } catch (e) {
      debugPrint('[AuthGate] Profile auto-create failed: $e');
    }
  }
}

// ─── Loading Screen ──────────────────────────────────────────────────────────

class _LoadingScreen extends StatelessWidget {
  final String message;
  const _LoadingScreen({required this.message});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A0E1A), Color(0xFF0D1B35)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFF00D4FF)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(Icons.hub_rounded, color: Colors.white, size: 32),
              ),
              const SizedBox(height: 24),
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                message,
                style: const TextStyle(
                  color: Color(0xFF8896A9),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Error Screen ─────────────────────────────────────────────────────────────

class _ErrorScreen extends StatelessWidget {
  final String message;
  final VoidCallback onSignOut;

  const _ErrorScreen({required this.message, required this.onSignOut});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0A0E1A), Color(0xFF0D1B35)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.3)),
                  ),
                  child: const Icon(Icons.error_outline_rounded, color: Color(0xFFEF4444), size: 32),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Something went wrong',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Color(0xFF8896A9), fontSize: 13),
                ),
                const SizedBox(height: 28),
                GestureDetector(
                  onTap: onSignOut,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFEF4444).withValues(alpha: 0.3)),
                    ),
                    child: const Text(
                      'Sign Out',
                      style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.w600, fontSize: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
