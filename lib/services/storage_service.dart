import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _secure = FlutterSecureStorage();
  static const _geminiKey = 'gemini_api_key';
  static const _openaiKey = 'openai_api_key';
  static const _provider = 'ai_provider';
  static const _model = 'ai_model';
  static const _system = 'system_prompt';

  Future<String?> getApiKey([String? provider]) async =>
      _secure.read(key: (provider ?? await getProvider()) == 'openai' ? _openaiKey : _geminiKey);
  Future<void> setApiKey(String value, [String provider = 'gemini']) async =>
      _secure.write(key: provider == 'openai' ? _openaiKey : _geminiKey, value: value);
  Future<String> getProvider() async =>
      (await SharedPreferences.getInstance()).getString(_provider) ?? 'gemini';
  Future<void> setProvider(String value) async =>
      (await SharedPreferences.getInstance()).setString(_provider, value);
  Future<String> getModel() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_model) ?? 'gemini-2.5-flash';
  }
  Future<void> setModel(String value) async =>
      (await SharedPreferences.getInstance()).setString(_model, value);
  Future<String> getSystemPrompt() async =>
      (await SharedPreferences.getInstance()).getString(_system) ??
      'You are Cyber-Hussaine, a helpful AI assistant. Reply in the same language the user writes in.';
  Future<void> setSystemPrompt(String value) async =>
      (await SharedPreferences.getInstance()).setString(_system, value);
}
