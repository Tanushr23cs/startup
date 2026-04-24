import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../widgets/app_background.dart';
import '../widgets/glass_card.dart';

class ResourcesScreen extends StatelessWidget {
  const ResourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance.collection('resources').snapshots(),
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
                const Text('Startup Resources', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                for (final d in docs)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(d['title'] ?? '', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
                          const SizedBox(height: 6),
                          Text(d['description'] ?? '', style: const TextStyle(color: Colors.white70)),
                          Text(d['url'] ?? '', style: const TextStyle(color: Colors.white70)),
                        ],
                      ),
                    ),
                  ),
                if (docs.isEmpty) const Text('Add resource docs in Firestore `resources`.', style: TextStyle(color: Colors.white70))
              ],
            );
          },
        ),
      ),
    );
  }
}

