import 'package:flutter/material.dart';
import '../services/ai_chat_service.dart';
import '../widgets/app_background.dart';

class AiCoachScreen extends StatefulWidget {
  const AiCoachScreen({super.key});

  @override
  State<AiCoachScreen> createState() => _AiCoachScreenState();
}

class _AiCoachScreenState extends State<AiCoachScreen> {
  final inputCtrl = TextEditingController();
  final List<Map<String, String>> messages = [
    {
      'role': 'assistant',
      'text': 'Hi! I am your AI startup coach. Ask me about idea validation, tech stack, pitch decks, or growth.',
    }
  ];
  bool loading = false;

  @override
  Widget build(BuildContext context) {
    return AppBackground(
      child: SafeArea(
        child: Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome, color: Colors.white),
                  SizedBox(width: 8),
                  Text('AI Startup Coach', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: messages.length,
                itemBuilder: (context, i) {
                  final m = messages[i];
                  final isUser = m['role'] == 'user';
                  return Align(
                    alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.all(12),
                      constraints: const BoxConstraints(maxWidth: 700),
                      decoration: BoxDecoration(
                        color: isUser ? const Color(0xFF4F46E5) : Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                      ),
                      child: Text(m['text'] ?? '', style: const TextStyle(color: Colors.white)),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: inputCtrl,
                      style: const TextStyle(color: Colors.white),
                      decoration: const InputDecoration(hintText: 'Ask your startup question...'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: loading
                        ? null
                        : () async {
                            final q = inputCtrl.text.trim();
                            if (q.isEmpty) return;
                            setState(() {
                              messages.add({'role': 'user', 'text': q});
                              inputCtrl.clear();
                              loading = true;
                            });
                            final reply = await AiChatService.ask(q);
                            if (!mounted) return;
                            setState(() {
                              messages.add({'role': 'assistant', 'text': reply});
                              loading = false;
                            });
                          },
                    child: Text(loading ? '...' : 'Send'),
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

