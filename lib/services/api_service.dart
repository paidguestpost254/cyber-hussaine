import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/message.dart';

class ApiService {
  Future<String> sendChat({
    required String apiKey,
    required String provider,
    required String model,
    required List<ChatMessage> history,
    required String systemPrompt,
  }) async {
    if (provider == 'openai') return _openAi(apiKey, model, history, systemPrompt);
    return _gemini(apiKey, model, history, systemPrompt);
  }

  Future<String> _gemini(String key, String model, List<ChatMessage> history, String system) async {
    final contents = history.map((m) => {
      'role': m.role == 'assistant' ? 'model' : 'user',
      'parts': [{'text': m.content}]
    }).toList();
    final response = await http.post(
      Uri.parse('https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=${Uri.encodeQueryComponent(key)}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'systemInstruction': {'parts': [{'text': system}]},
        'contents': contents,
        'generationConfig': {'temperature': 0.7, 'maxOutputTokens': 8192}
      }),
    ).timeout(const Duration(seconds: 90));
    final data = jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(data['error']?['message'] ?? 'Gemini error ${response.statusCode}');
    }
    final parts = data['candidates']?[0]?['content']?['parts'] as List?;
    if (parts == null || parts.isEmpty) throw Exception('Gemini returned an empty response');
    return parts.map((p) => p['text'] ?? '').join();
  }

  Future<String> _openAi(String key, String model, List<ChatMessage> history, String system) async {
    final messages = <Map<String, String>>[{'role': 'system', 'content': system}];
    messages.addAll(history.map((m) => {
      'role': m.role == 'assistant' ? 'assistant' : 'user',
      'content': m.content
    }));
    final response = await http.post(
      Uri.parse('https://api.openai.com/v1/chat/completions'),
      headers: {'Content-Type': 'application/json', 'Authorization': 'Bearer $key'},
      body: jsonEncode({'model': model, 'messages': messages, 'temperature': 0.7}),
    ).timeout(const Duration(seconds: 90));
    final data = jsonDecode(response.body);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(data['error']?['message'] ?? 'OpenAI error ${response.statusCode}');
    }
    final answer = data['choices']?[0]?['message']?['content'];
    if (answer == null || answer.toString().isEmpty) throw Exception('OpenAI returned an empty response');
    return answer.toString();
  }
}
