import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/message.dart';

class ApiService {
  static const String endpoint = 'https://api.groq.com/openai/v1/chat/completions';

  Future<String> sendChat({
    required String apiKey,
    required String model,
    required List<ChatMessage> history,
    required String systemPrompt,
  }) async {
    final body = {
      'model': model,
      'messages': [
        {'role': 'system', 'content': systemPrompt},
        ...history.map((m) => m.toApiJson()),
      ],
      'temperature': 0.7,
      'max_tokens': 4096,
    };

    final res = await http.post(
      Uri.parse(endpoint),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      },
      body: jsonEncode(body),
    );

    if (res.statusCode != 200) {
      final err = jsonDecode(res.body);
      throw Exception(err['error']?['message'] ?? 'API error ${res.statusCode}');
    }

    final data = jsonDecode(res.body);
    return data['choices'][0]['message']['content'] as String;
  }
}
