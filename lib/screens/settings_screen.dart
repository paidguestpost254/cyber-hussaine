import 'package:flutter/material.dart';
import '../services/storage_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _storage = StorageService();
  final _gemini = TextEditingController();
  final _openai = TextEditingController();
  final _system = TextEditingController();
  String _provider = 'gemini';
  String _model = 'gemini-2.5-flash';
  bool _loading = true;
  bool _showGemini = false, _showOpenAi = false;

  static const _models = {
    'gemini': ['gemini-2.5-flash', 'gemini-2.5-pro', 'gemini-2.0-flash'],
    'openai': ['gpt-4o-mini', 'gpt-4.1-mini', 'gpt-4.1', 'gpt-4o']
  };

  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    _gemini.text = await _storage.getApiKey('gemini') ?? '';
    _openai.text = await _storage.getApiKey('openai') ?? '';
    _system.text = await _storage.getSystemPrompt();
    _provider = await _storage.getProvider();
    _model = await _storage.getModel();
    if (!(_models[_provider] ?? []).contains(_model)) _model = _models[_provider]!.first;
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    await _storage.setApiKey(_gemini.text.trim(), 'gemini');
    await _storage.setApiKey(_openai.text.trim(), 'openai');
    await _storage.setProvider(_provider);
    await _storage.setModel(_model);
    await _storage.setSystemPrompt(_system.text.trim());
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('SECURE SETTINGS SAVED')));
  }

  @override
  void dispose() { _gemini.dispose(); _openai.dispose(); _system.dispose(); super.dispose(); }

  InputDecoration _dec(String label, String hint) => InputDecoration(
    labelText: label, hintText: hint, filled: true,
    fillColor: const Color(0xFF101116),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF30343D))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: const BorderSide(color: Color(0xFF00F5A0), width: 1.5)),
  );

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return Scaffold(
      appBar: AppBar(title: const Text('CONTROL PANEL', style: TextStyle(letterSpacing: 2, fontWeight: FontWeight.bold))),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        const Text('AI PROVIDER KEYS', style: TextStyle(color: Color(0xFF00F5A0), letterSpacing: 2, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        TextField(controller: _gemini, obscureText: !_showGemini, decoration: _dec('Gemini API key', 'Paste Gemini key').copyWith(prefixIcon: const Icon(Icons.auto_awesome), suffixIcon: IconButton(icon: Icon(_showGemini ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _showGemini = !_showGemini)))),
        const SizedBox(height: 12),
        TextField(controller: _openai, obscureText: !_showOpenAi, decoration: _dec('OpenAI API key', 'Paste OpenAI key').copyWith(prefixIcon: const Icon(Icons.hub_outlined), suffixIcon: IconButton(icon: Icon(_showOpenAi ? Icons.visibility_off : Icons.visibility), onPressed: () => setState(() => _showOpenAi = !_showOpenAi)))),
        const SizedBox(height: 24),
        const Text('ACTIVE AI ENGINE', style: TextStyle(color: Color(0xFF00F5A0), letterSpacing: 2, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          value: _provider, decoration: _dec('Provider', 'Choose AI'),
          items: const [DropdownMenuItem(value: 'gemini', child: Text('GOOGLE GEMINI')), DropdownMenuItem(value: 'openai', child: Text('OPENAI'))],
          onChanged: (v) => setState(() { _provider = v!; _model = _models[_provider]!.first; }),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _model, decoration: _dec('Model', 'Choose model'),
          items: _models[_provider]!.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
          onChanged: (v) => setState(() => _model = v!),
        ),
        const SizedBox(height: 24),
        const Text('SYSTEM DIRECTIVE', style: TextStyle(color: Color(0xFF00F5A0), letterSpacing: 2, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        TextField(controller: _system, maxLines: 4, decoration: _dec('Assistant behaviour', 'Set your assistant instructions')),
        const SizedBox(height: 24),
        SizedBox(height: 54, child: ElevatedButton.icon(
          onPressed: _save, icon: const Icon(Icons.shield_outlined),
          label: const Text('SAVE ENCRYPTED SETTINGS', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00F5A0), foregroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
        )),
        const SizedBox(height: 14),
        const Text('Keys are stored using Android secure storage. For a public multi-user app, route requests through your own backend; never ship a shared API key inside the APK.', style: TextStyle(color: Colors.white54, fontSize: 12)),
      ]),
    );
  }
}
