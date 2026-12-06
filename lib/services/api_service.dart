import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/message.dart';

class ApiService {
  static const String _base =
      'https://generativelanguage.googleapis.com/v1beta/models';

  Future<String> sendChat({
    required String apiKey,
    required String model,
    required List<ChatMessage> history,
    required String systemPrompt,
  }) async {
    final url = Uri.parse('$_base/$model:generateContent?key=$apiKey');

    final contents = history.map((m) {
      return {
        'role': m.role == 'assistant' ? 'model' : 'user',
        'parts': [
          {'text': m.content}
        ],
      };
    }).toList();

    final body = {
      'systemInstruction': {
        'parts': [
          {'text': systemPrompt}
        ]
      },
      'contents': contents,
      'generationConfig': {
        'temperature': 0.7,
        'maxOutputTokens': 8192,
      },
    };

    final res = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );

    if (res.statusCode != 200) {
      final err = jsonDecode(res.body);
      throw Exception(err['error']?['message'] ?? 'API error ${res.statusCode}');
    }

    final data = jsonDecode(res.body);
    final parts = data['candidates']?[0]?['content']?['parts'] as List?;
    if (parts == null || parts.isEmpty) {
      throw Exception('Empty response from Gemini');
    }
    return parts.map((p) => p['text'] ?? '').join();
  }
}
