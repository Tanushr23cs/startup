import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../state/app_state.dart';
import '../models/user_model.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_textfield.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final nameController = TextEditingController();
  final bioController = TextEditingController();
  final portfolioController = TextEditingController();
  final resumeController = TextEditingController();
  List<String> selectedSkills = [];
  List<String> selectedInterests = [];
  bool isEditing = false;
  bool isSaving = false;

  final allSkills = [
    'Flutter', 'React', 'Node.js', 'Python', 'Java', 'JavaScript',
    'TypeScript', 'Kotlin', 'Swift', 'Go', 'Rust', 'SQL',
    'Firebase', 'MongoDB', 'AWS', 'GCP', 'Git', 'DevOps',
    'Machine Learning', 'AI', 'Data Science', 'Design', 'UI/UX',
  ];

  final allInterests = [
    'Web Development', 'Mobile Development', 'AI/ML', 'Data Science',
    'Game Dev', 'Blockchain', 'IoT', 'DevOps', 'Security', 'Startups',
    'Open Source', 'Teaching', 'Mentoring',
  ];

  @override
  dispose() {
    nameController.dispose();
    bioController.dispose();
    portfolioController.dispose();
    resumeController.dispose();
    super.dispose();
  }

  void _toggleSkill(String skill) {
    setState(() {
      if (selectedSkills.contains(skill)) {
        selectedSkills.remove(skill);
      } else {
        selectedSkills.add(skill);
      }
    });
  }

  void _toggleInterest(String interest) {
    setState(() {
      if (selectedInterests.contains(interest)) {
        selectedInterests.remove(interest);
      } else {
        selectedInterests.add(interest);
      }
    });
  }

  void _saveProfile() async {
    setState(() => isSaving = true);
    try {
      await context.read<AppState>().updateUserProfile(
        name: nameController.text,
        bio: bioController.text,
        skills: selectedSkills,
        interests: selectedInterests,
      );
      setState(() => isEditing = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Profile updated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.read<AppState>();
    final currentUser = appState.currentUser;

    if (currentUser == null) {
      return const Scaffold(
        body: Center(child: Text('No user logged in')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('👤 Profile', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20)),
        elevation: 0,
        actions: [
          if (!isEditing)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => setState(() => isEditing = true),
            )
          else
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => setState(() => isEditing = false),
            ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await appState.logout();
            },
          ),
        ],
      ),
      body: StreamBuilder<UserModel?>(
        stream: appState.currentUserStream(),
        builder: (context, snapshot) {
          final user = snapshot.data;

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (user == null) {
            return const Center(child: Text('Failed to load profile'));
          }

          if (!isEditing) {
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Header Card
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1a1f3a),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 40,
                                backgroundImage: user.profileImageUrl != null
                                    ? CachedNetworkImageProvider(user.profileImageUrl!)
                                    : null,
                                child: user.profileImageUrl == null
                                    ? Text(user.name[0].toUpperCase(), style: const TextStyle(fontSize: 32))
                                    : null,
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      user.name,
                                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      user.email,
                                      style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.6)),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          if (user.bio != null && user.bio!.isNotEmpty)
                            Text(
                              user.bio!,
                              style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.8), height: 1.5),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    /// Stats
                    Row(
                      children: [
                        Expanded(
                          child: _StatBox(
                            label: 'Projects',
                            value: user.projectsCompleted.toString(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatBox(
                            label: 'Followers',
                            value: user.followersCount.toString(),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _StatBox(
                            label: 'Following',
                            value: user.followingCount.toString(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    /// Skills
                    if (user.skills.isNotEmpty) ...[
                      Text(
                        'Skills',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: user.skills.map((skill) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF4F46E5).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xFF4F46E5), width: 0.5),
                            ),
                            child: Text(
                              skill,
                              style: const TextStyle(fontSize: 12, color: Color(0xFF60A5FA), fontWeight: FontWeight.w500),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),
                    ],

                    /// Interests
                    if (user.interests.isNotEmpty) ...[
                      Text(
                        'Interests',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: user.interests.map((interest) {
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                            decoration: BoxDecoration(
                              color: const Color(0xFF10B981).withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: const Color(0xFF10B981), width: 0.5),
                            ),
                            child: Text(
                              interest,
                              style: const TextStyle(fontSize: 12, color: Color(0xFF6EE7B7), fontWeight: FontWeight.w500),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }

          /// EDITING MODE
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Name
                  CustomTextfield(
                    label: 'Full Name',
                    controller: nameController..text = user.name,
                  ),
                  const SizedBox(height: 16),

                  /// Bio
                  CustomTextfield(
                    label: 'Bio',
                    controller: bioController..text = user.bio ?? '',
                    maxLines: 3,
                    minLines: 3,
                  ),
                  const SizedBox(height: 24),

                  /// Skills
                  Text(
                    'Select Your Skills',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: allSkills.map((skill) {
                      selectedSkills = user.skills;
                      final isSelected = selectedSkills.contains(skill);
                      return GestureDetector(
                        onTap: () => _toggleSkill(skill),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF4F46E5) : const Color(0xFF4F46E5).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFF4F46E5), width: isSelected ? 2 : 0.5),
                          ),
                          child: Text(
                            skill,
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected ? Colors.white : const Color(0xFF60A5FA),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  /// Interests
                  Text(
                    'Select Your Interests',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: allInterests.map((interest) {
                      selectedInterests = user.interests;
                      final isSelected = selectedInterests.contains(interest);
                      return GestureDetector(
                        onTap: () => _toggleInterest(interest),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF10B981) : const Color(0xFF10B981).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFF10B981), width: isSelected ? 2 : 0.5),
                          ),
                          child: Text(
                            interest,
                            style: TextStyle(
                              fontSize: 12,
                              color: isSelected ? Colors.white : const Color(0xFF6EE7B7),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 32),

                  /// Save Button
                  CustomButton(
                    label: 'Save Changes',
                    onPressed: _saveProfile,
                    isLoading: isSaving,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;

  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1a1f3a),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: Color(0xFF60A5FA)),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.6)),
          ),
        ],
      ),
    );
  }
}
