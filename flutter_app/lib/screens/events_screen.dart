import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../widgets/app_background.dart';
import '../widgets/glass_card.dart';

class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final uid = app.currentUser?.uid;
    return AppBackground(
      child: SafeArea(
        child: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: uid == null
              ? const Stream<DocumentSnapshot<Map<String, dynamic>>>.empty()
              : app.userProfileStream(uid),
          builder: (context, profileSnapshot) {
            final role = profileSnapshot.data?.data()?['role']?.toString() ?? '';
            final isInvestor = role == 'Investor';
            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: app.investorPostsStream(),
              builder: (context, snapshot) {
                final docs = [...(snapshot.data?.docs ?? [])]
                  ..sort((a, b) {
                    final at = (a.data()['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
                    final bt = (b.data()['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
                    return bt.compareTo(at);
                  });
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text(
                      'Investor Events & Live Sessions',
                      style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'This page shows only investor-posted events, live sessions, and updates.',
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 12),
                    if (isInvestor)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FilledButton.icon(
                          onPressed: () => _openPostDialog(context),
                          icon: const Icon(Icons.campaign),
                          label: const Text('Post Investor Update'),
                        ),
                      ),
                    if (isInvestor) const SizedBox(height: 12),
                    for (final d in docs)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                d['title'] ?? '',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${d['type'] ?? 'Investor Post'} by ${d['createdByName'] ?? 'Investor'}',
                                style: const TextStyle(color: Colors.white70),
                              ),
                              const SizedBox(height: 8),
                              Text(d['description'] ?? '', style: const TextStyle(color: Colors.white70)),
                              if ((d['eventDate'] ?? '').toString().isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text('When: ${d['eventDate']}', style: const TextStyle(color: Colors.white70)),
                              ],
                              if ((d['liveLink'] ?? '').toString().isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text('Link: ${d['liveLink']}', style: const TextStyle(color: Colors.white70)),
                              ],
                            ],
                          ),
                        ),
                      ),
                    if (docs.isEmpty)
                      const Text(
                        'No investor posts yet. Once an investor publishes an event or session, it will show here immediately.',
                        style: TextStyle(color: Colors.white70),
                      ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Future<void> _openPostDialog(BuildContext context) async {
    final app = context.read<AppState>();
    final title = TextEditingController();
    final description = TextEditingController();
    final eventDate = TextEditingController();
    final liveLink = TextEditingController();
    String type = 'Live Session';

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Post Investor Update'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                style: const TextStyle(color: Colors.white),
                controller: title,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 8),
              TextField(
                style: const TextStyle(color: Colors.white),
                controller: description,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Description'),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                initialValue: type,
                items: const ['Live Session', 'Event', 'Announcement']
                    .map((value) => DropdownMenuItem(value: value, child: Text(value)))
                    .toList(),
                onChanged: (value) => type = value ?? 'Live Session',
                decoration: const InputDecoration(labelText: 'Type'),
              ),
              const SizedBox(height: 8),
              TextField(
                style: const TextStyle(color: Colors.white),
                controller: eventDate,
                decoration: const InputDecoration(labelText: 'Date / Time'),
              ),
              const SizedBox(height: 8),
              TextField(
                style: const TextStyle(color: Colors.white),
                controller: liveLink,
                decoration: const InputDecoration(labelText: 'Live link'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () async {
              await app.createInvestorPost(
                title: title.text,
                description: description.text,
                type: type,
                eventDate: eventDate.text,
                liveLink: liveLink.text,
              );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Post'),
          ),
        ],
      ),
    );
  }
}
