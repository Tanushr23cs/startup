import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../widgets/app_background.dart';
import '../widgets/glass_card.dart';
import 'chat_screen.dart';

class ProjectDetailScreen extends StatelessWidget {
  final String projectId;
  final Map<String, dynamic> data;
  const ProjectDetailScreen({super.key, required this.projectId, required this.data});

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final uid = app.currentUser?.uid;
    return Scaffold(
      appBar: AppBar(title: const Text('Project Details')),
      body: AppBackground(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: app.projectStream(projectId),
          builder: (context, snapshot) {
            final liveData = snapshot.data?.data() ?? data;
            final ownerId = liveData['createdBy'] as String? ?? '';
            final likeCount = (liveData['likesCount'] as num?)?.toInt() ?? (liveData['likes'] as num?)?.toInt() ?? 0;
            final projectTitle = (liveData['title'] ?? '').toString();
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                GlassCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        projectTitle,
                        style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(liveData['description'] ?? '', style: const TextStyle(color: Colors.white70)),
                      const SizedBox(height: 10),
                      Text(
                        'Posted by: ${liveData['createdByName'] ?? 'User'} (${liveData['createdByRole'] ?? ''})',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      Text('Status: ${liveData['status'] ?? 'Open'}', style: const TextStyle(color: Colors.white70)),
                      Text(
                        'Required roles: ${(liveData['requiredRoles'] as List? ?? []).join(', ')}',
                        style: const TextStyle(color: Colors.white70),
                      ),
                      Text('Tags: ${(liveData['tags'] as List? ?? []).join(', ')}', style: const TextStyle(color: Colors.white70)),
                      const SizedBox(height: 10),
                      StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                        stream: app.projectLikeStream(projectId),
                        builder: (context, likeSnapshot) {
                          final liked = likeSnapshot.data?.exists ?? false;
                          return Row(
                            children: [
                              FilledButton.icon(
                                onPressed: () => app.toggleProjectLike(
                                  projectId: projectId,
                                  ownerId: ownerId,
                                  projectTitle: projectTitle,
                                ),
                                icon: Icon(liked ? Icons.favorite : Icons.favorite_border),
                                label: Text('$likeCount Likes'),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (uid != null && uid != ownerId) ...[
                  FilledButton(
                    onPressed: () => app.sendJoinRequest(
                      projectId: projectId,
                      receiverId: ownerId,
                      projectTitle: projectTitle,
                    ),
                    child: const Text('Send Join Request'),
                  ),
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ChatScreen(peerUserId: ownerId)),
                      );
                    },
                    child: const Text('Open Chat'),
                  ),
                ]
              ],
            );
          },
        ),
      ),
    );
  }
}

