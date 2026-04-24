import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../state/app_state.dart';
import '../widgets/app_background.dart';

class ChatScreen extends StatefulWidget {
  final String peerUserId;
  const ChatScreen({super.key, required this.peerUserId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final msgCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final app = context.read<AppState>();
    final uid = app.currentUser?.uid ?? '';
    return Scaffold(
      appBar: AppBar(
        title: StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: app.userProfileStream(widget.peerUserId),
          builder: (context, snapshot) {
            final peerName = snapshot.data?.data()?['name']?.toString() ?? 'Chat';
            return Text(peerName);
          },
        ),
      ),
      body: AppBackground(
        child: Column(
          children: [
            Expanded(
            child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: app.oneToOneChatStream(widget.peerUserId),
              builder: (context, snapshot) {
                final docs = [...(snapshot.data?.docs ?? [])]
                  ..sort((a, b) {
                    final at = (a.data()['timestamp'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
                    final bt = (b.data()['timestamp'] as Timestamp?)?.millisecondsSinceEpoch ?? 0;
                    return at.compareTo(bt);
                  });
                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: docs.length,
                  itemBuilder: (context, i) {
                    final m = docs[i].data();
                    final isMe = m['senderId'] == uid;
                    final t = (m['timestamp'] as Timestamp?)?.toDate();
                    return Align(
                      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: isMe ? const Color(0xFF4F46E5) : Colors.black12,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(m['content'] ?? '', style: const TextStyle(color: Colors.white)),
                            if (t != null)
                              Text(
                                DateFormat('hh:mm a').format(t),
                                style: const TextStyle(color: Colors.white70, fontSize: 11),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: msgCtrl,
                        style: const TextStyle(color: Colors.white),
                        decoration: const InputDecoration(hintText: 'Type message'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilledButton(
                      onPressed: () async {
                        await app.sendMessage(receiverId: widget.peerUserId, content: msgCtrl.text);
                        msgCtrl.clear();
                      },
                      child: const Text('Send'),
                    )
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}

