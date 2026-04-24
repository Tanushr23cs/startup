import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class IdeaStudioScreen extends StatefulWidget {
  const IdeaStudioScreen({super.key});

  @override
  State<IdeaStudioScreen> createState() => _IdeaStudioScreenState();
}

class _IdeaStudioScreenState extends State<IdeaStudioScreen> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final lookingForController = TextEditingController();
  
  List<String> selectedTechStack = [];
  String selectedStage = 'concept'; // concept | prototype | launched
  List<String> selectedTags = [];
  bool isLoading = false;
  String? errorMessage;
  String? successMessage;

  final allTechStack = [
    'Flutter', 'React', 'Node.js', 'Python', 'Java', 'JavaScript',
    'TypeScript', 'Kotlin', 'Swift', 'Go', 'Rust', 'SQL',
    'Firebase', 'MongoDB', 'AWS', 'GCP', 'Git', 'DevOps',
    'Machine Learning', 'AI', 'Data Science', 'Design', 'UI/UX',
  ];

  final ideaTags = [
    'SaaS', 'Mobile', 'Web', 'AI/ML', 'FinTech', 'HealthTech',
    'EdTech', 'E-Commerce', 'Social', 'Gaming', 'IoT', 'Blockchain',
  ];

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    lookingForController.dispose();
    super.dispose();
  }

  Future<void> _publishIdea() async {
    if (titleController.text.isEmpty) {
      setState(() {
        errorMessage = 'Please enter idea title';
      });
      return;
    }

    if (descriptionController.text.isEmpty) {
      setState(() {
        errorMessage = 'Please enter idea description';
      });
      return;
    }

    if (selectedTechStack.isEmpty) {
      setState(() {
        errorMessage = 'Please select at least one tech stack item';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      successMessage = null;
    });

    try {
      final appState = context.read<AppState>();
      final userData = await appState.getCurrentUserData();

      await appState.postIdea(
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        techStack: selectedTechStack,
        skills: userData?.skills ?? [],
        tags: selectedTags,
        lookingFor: lookingForController.text.isEmpty 
            ? null 
            : lookingForController.text.trim(),
      );

      if (mounted) {
        setState(() {
          successMessage = 'Idea published! ✨ It\'s now live on the feed.';
        });

        // Clear form
        titleController.clear();
        descriptionController.clear();
        lookingForController.clear();
        selectedTechStack.clear();
        selectedTags.clear();
        selectedStage = 'concept';

        // Show snackbar and navigate back after delay
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Idea published! Students & investors can now see it.'),
            duration: Duration(seconds: 2),
            backgroundColor: Colors.green,
          ),
        );

        Future.delayed(const Duration(seconds: 2), () {
          if (mounted) Navigator.pop(context);
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _toggleTech(String tech) {
    setState(() {
      if (selectedTechStack.contains(tech)) {
        selectedTechStack.remove(tech);
      } else {
        selectedTechStack.add(tech);
      }
    });
  }

  void _toggleTag(String tag) {
    setState(() {
      if (selectedTags.contains(tag)) {
        selectedTags.remove(tag);
      } else {
        selectedTags.add(tag);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Idea Studio'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Share Your Idea',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Investors and mentors are waiting to see what you\'re building',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 24),

            /// Error Message
            if (errorMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.withValues(alpha: 0.5)),
                ),
                child: Text(
                  errorMessage!,
                  style: const TextStyle(color: Colors.red, fontSize: 13),
                ),
              ),
            if (errorMessage != null) const SizedBox(height: 16),

            /// Success Message
            if (successMessage != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green.withValues(alpha: 0.5)),
                ),
                child: Text(
                  successMessage!,
                  style: const TextStyle(color: Colors.green, fontSize: 13),
                ),
              ),
            if (successMessage != null) const SizedBox(height: 16),

            /// Title Field
            CustomTextfield(
              label: 'Idea Title',
              hintText: 'e.g., AI-Powered Study Assistant',
              controller: titleController,
            ),
            const SizedBox(height: 16),

            /// Description Field
            CustomTextfield(
              label: 'Problem & Solution',
              hintText: 'What problem does this solve? How is your solution unique?',
              controller: descriptionController,
              maxLines: 5,
              minLines: 4,
            ),
            const SizedBox(height: 16),

            /// Stage Selection
            Text(
              'Development Stage',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildStageButton('💡 Concept', 'concept'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStageButton('⚙️ Prototype', 'prototype'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStageButton('🚀 Launched', 'launched'),
                ),
              ],
            ),
            const SizedBox(height: 24),

            /// Tech Stack Selection
            Text(
              'Tech Stack',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: allTechStack.map((tech) {
                final isSelected = selectedTechStack.contains(tech);
                return GestureDetector(
                  onTap: () => _toggleTech(tech),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF4F46E5)
                          : const Color(0xFF4F46E5).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF4F46E5),
                        width: isSelected ? 2 : 0.5,
                      ),
                    ),
                    child: Text(
                      tech,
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

            /// Category Tags
            Text(
              'Category',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: ideaTags.map((tag) {
                final isSelected = selectedTags.contains(tag);
                return GestureDetector(
                  onTap: () => _toggleTag(tag),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.amber.withValues(alpha: 0.3)
                          : Colors.grey.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isSelected ? Colors.amber : Colors.grey.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      tag,
                      style: TextStyle(
                        fontSize: 12,
                        color: isSelected ? Colors.amber : Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            /// Looking For Field
            CustomTextfield(
              label: 'Looking For (Optional)',
              hintText: 'e.g., Designer & Backend Engineer',
              controller: lookingForController,
              maxLines: 2,
              minLines: 1,
            ),
            const SizedBox(height: 32),

            /// Publish Button
            CustomButton(
              label: 'Publish Idea',
              onPressed: _publishIdea,
              isLoading: isLoading,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildStageButton(String label, String value) {
    final isSelected = selectedStage == value;
    return GestureDetector(
      onTap: () {
        setState(() {
          selectedStage = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF4F46E5)
              : const Color(0xFF1F2937),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: const Color(0xFF374151),
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : Colors.grey,
          ),
        ),
      ),
    );
  }
}
