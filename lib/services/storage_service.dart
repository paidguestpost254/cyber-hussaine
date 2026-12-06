import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const _keyApi = 'openai_api_key';
  static const _keyModel = 'openai_model';
  static const _keySystem = 'system_prompt';

  Future<String?> getApiKey() async =>
      (await SharedPreferences.getInstance()).getString(_keyApi);

  Future<void> setApiKey(String v) async =>
      (await SharedPreferences.getInstance()).setString(_keyApi, v);

  Future<String> getModel() async =>
      (await SharedPreferences.getInstance()).getString(_keyModel) ?? 'llama-3.3-70b-versatile';

  Future<void> setModel(String v) async =>
      (await SharedPreferences.getInstance()).setString(_keyModel, v);

  Future<String> getSystemPrompt() async =>
      (await SharedPreferences.getInstance()).getString(_keySystem) ??
      'You are Cyber-Hussaine, a helpful AI assistant. Reply in the same language the user writes in.';

  Future<void> setSystemPrompt(String v) async =>
      (await SharedPreferences.getInstance()).setString(_keySystem, v);
}
