import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class PostEventScreen extends StatefulWidget {
  const PostEventScreen({super.key});

  @override
  State<PostEventScreen> createState() => _PostEventScreenState();
}

class _PostEventScreenState extends State<PostEventScreen> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final locationController = TextEditingController();
  final rewardController = TextEditingController();
  
  DateTime? selectedDate;
  String selectedMode = 'online'; // "online" or "offline"
  List<String> selectedTags = [];
  bool isLoading = false;
  String? errorMessage;
  String? successMessage;

  final eventTags = ['Pitch', 'Funding', 'Workshop', 'Networking', 'Hackathon', 'Mentorship'];

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    locationController.dispose();
    rewardController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
      });
    }
  }

  Future<void> _postEvent() async {
    if (titleController.text.isEmpty) {
      setState(() {
        errorMessage = 'Please enter event title';
      });
      return;
    }
    
    if (descriptionController.text.isEmpty) {
      setState(() {
        errorMessage = 'Please enter event description';
      });
      return;
    }
    
    if (selectedDate == null) {
      setState(() {
        errorMessage = 'Please select event date';
      });
      return;
    }

    if (selectedMode == 'offline' && locationController.text.isEmpty) {
      setState(() {
        errorMessage = 'Please enter location for offline event';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
      successMessage = null;
    });

    try {
      await context.read<AppState>().postEvent(
        title: titleController.text.trim(),
        description: descriptionController.text.trim(),
        date: selectedDate!,
        mode: selectedMode,
        location: selectedMode == 'offline' ? locationController.text.trim() : null,
        reward: rewardController.text.isEmpty ? null : rewardController.text.trim(),
        tags: selectedTags,
      );

      if (mounted) {
        setState(() {
          successMessage = 'Event posted successfully! Students will see it instantly.';
        });
        
        // Clear form
        titleController.clear();
        descriptionController.clear();
        locationController.clear();
        rewardController.clear();
        selectedDate = null;
        selectedTags.clear();
        selectedMode = 'online';
        
        // Show snackbar
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Event posted! Live now on student feeds.'),
            duration: Duration(seconds: 2),
            backgroundColor: Colors.green,
          ),
        );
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
        title: const Text('Post Event'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Create an Event',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Students will see this event instantly in their feed',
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
              label: 'Event Title',
              hintText: 'e.g., Startup Pitch Competition',
              controller: titleController,
            ),
            const SizedBox(height: 16),

            /// Description Field
            CustomTextfield(
              label: 'Description',
              hintText: 'What is this event about?',
              controller: descriptionController,
              maxLines: 4,
              minLines: 3,
            ),
            const SizedBox(height: 16),

            /// Event Date
            Text(
              'Event Date',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () => _selectDate(context),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1F2937),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFF374151)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today, size: 18, color: Color(0xFF9CA3AF)),
                    const SizedBox(width: 12),
                    Text(
                      selectedDate == null
                          ? 'Select date'
                          : '${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            /// Event Mode
            Text(
              'Event Mode',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedMode = 'online';
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: selectedMode == 'online'
                            ? const Color(0xFF4F46E5)
                            : const Color(0xFF1F2937),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Online',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedMode = 'offline';
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: selectedMode == 'offline'
                            ? const Color(0xFF4F46E5)
                            : const Color(0xFF1F2937),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Offline',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            /// Location (if offline)
            if (selectedMode == 'offline')
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomTextfield(
                    label: 'Location',
                    hintText: 'Event location',
                    controller: locationController,
                  ),
                  const SizedBox(height: 16),
                ],
              ),

            /// Reward Field
            CustomTextfield(
              label: 'Reward (Optional)',
              hintText: 'e.g., \$50,000 grant, Certificate',
              controller: rewardController,
            ),
            const SizedBox(height: 16),

            /// Tags
            Text(
              'Event Tags',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: eventTags.map((tag) {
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
                          ? const Color(0xFF4F46E5)
                          : const Color(0xFF4F46E5).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF4F46E5),
                        width: isSelected ? 2 : 0.5,
                      ),
                    ),
                    child: Text(
                      tag,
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
            const SizedBox(height: 32),

            /// Post Button
            CustomButton(
              label: 'Post Event',
              onPressed: _postEvent,
              isLoading: isLoading,
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}
