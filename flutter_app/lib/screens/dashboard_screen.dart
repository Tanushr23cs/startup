import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../widgets/app_background.dart';
import '../widgets/glass_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String filter = 'All';

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    return AppBackground(
      child: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: app.projectsStream(tag: filter),
          builder: (context, projectSnapshot) {
            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: app.investorPostsStream(),
              builder: (context, investorSnapshot) {
                final docs = [...(projectSnapshot.data?.docs ?? [])]
                  ..sort((a, b) {
                    final al = (a.data()['likesCount'] as num?)?.toInt() ?? (a.data()['likes'] as num?)?.toInt() ?? 0;
                    final bl = (b.data()['likesCount'] as num?)?.toInt() ?? (b.data()['likes'] as num?)?.toInt() ?? 0;
                    if (bl != al) return bl.compareTo(al);
                    final at = (a.data()['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
                    final bt = (b.data()['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
                    return bt.compareTo(at);
                  });
                final investorDocs = [...(investorSnapshot.data?.docs ?? [])]
                  ..sort((a, b) {
                    final at = (a.data()['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
                    final bt = (b.data()['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
                    return bt.compareTo(at);
                  });
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text(
                      'Mentor & Investor Dashboard',
                      style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: ['All', 'AI', 'Web', 'IoT']
                          .map(
                            (t) => ChoiceChip(
                              label: Text(t),
                              selected: filter == t,
                              onSelected: (_) => setState(() => filter = t),
                            ),
                          )
                          .toList(),
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Trending by Likes',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18),
                    ),
                    const SizedBox(height: 10),
                    for (final d in docs)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                d['title'] ?? '',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 17),
                              ),
                              const SizedBox(height: 6),
                              Text(d['description'] ?? '', style: const TextStyle(color: Colors.white70)),
                              const SizedBox(height: 6),
                              Text(
                                'Tags: ${(d['tags'] as List? ?? []).join(', ')}',
                                style: const TextStyle(color: Colors.white70),
                              ),
                              Text(
                                'Likes: ${(d['likesCount'] as num?)?.toInt() ?? (d['likes'] as num?)?.toInt() ?? 0}',
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ),
                    const SizedBox(height: 6),
                    const Text(
                      'Recent Investor Posts',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18),
                    ),
                    const SizedBox(height: 10),
                    for (final d in investorDocs.take(5))
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: GlassCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                d['title'] ?? '',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                              ),
                              const SizedBox(height: 6),
                              Text(d['description'] ?? '', style: const TextStyle(color: Colors.white70)),
                              const SizedBox(height: 6),
                              Text(
                                '${d['type'] ?? 'Investor Post'} by ${d['createdByName'] ?? 'Investor'}',
                                style: const TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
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
}

