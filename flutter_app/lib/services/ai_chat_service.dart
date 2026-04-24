import 'dart:convert';
import 'package:http/http.dart' as http;

class AiChatService {
  static const _apiKey = String.fromEnvironment('AI_API_KEY', defaultValue: '');
  static const _baseUrl = String.fromEnvironment(
    'AI_API_BASE_URL',
    defaultValue: 'https://api.openai.com/v1/chat/completions',
  );
  static const _model = String.fromEnvironment('AI_MODEL', defaultValue: 'gpt-4o-mini');

  static Future<String> ask(String prompt) async {
    if (_apiKey.isEmpty) {
      return _offlineCoach(prompt);
    }

    final body = {
      'model': _model,
      'messages': [
        {
          'role': 'system',
          'content':
              'You are a startup mentor assistant for students. Give practical and concise guidance.',
        },
        {'role': 'user', 'content': prompt}
      ],
      'temperature': 0.7,
    };

    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      },
      body: jsonEncode(body),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      return 'AI request failed (${response.statusCode}). Check API key/model/base URL.\n\n${_offlineCoach(prompt)}';
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final choices = (data['choices'] as List?) ?? [];
    if (choices.isEmpty) return 'No AI response.';
    return ((choices.first as Map<String, dynamic>)['message'] as Map<String, dynamic>)['content']
            as String? ??
        'No AI response.';
  }

  static String _offlineCoach(String prompt) {
    final p = prompt.toLowerCase();
    if (p.contains('pitch')) {
      return 'Quick pitch template:\n1) Problem in one line\n2) Your solution\n3) Why now\n4) Target users\n5) Traction/prototype\n6) What you need (team/funding/mentorship).';
    }
    if (p.contains('team') || p.contains('member')) {
      return 'Team plan: pick 1 builder, 1 domain expert, 1 growth/ops person; define weekly deliverables; use demo-driven reviews every 3 days.';
    }
    if (p.contains('mvp') || p.contains('build')) {
      return 'MVP strategy: choose one core user journey, ship in 2 weeks, test with 10 users, measure activation and retention before adding features.';
    }
    return 'Coach mode (offline): Start with a clear problem statement, identify your target users, build a small MVP, validate fast, then iterate with mentor feedback.';
  }
}

