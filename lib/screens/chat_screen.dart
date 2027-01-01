import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:uuid/uuid.dart';
import '../models/message.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

const _green = Color(0xFF00F5A0);
const _red = Color(0xFFFF2448);

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override State<ChatScreen> createState() => _ChatScreenState();
}
class _ChatScreenState extends State<ChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _storage = StorageService();
  final _api = ApiService();
  final _uuid = const Uuid();
  final List<ChatMessage> _messages = [];
  bool _busy = false;
  String _provider = 'gemini';

  @override
  void initState() { super.initState(); _loadProvider(); }
  Future<void> _loadProvider() async {
    final p = await _storage.getProvider();
    if (mounted) setState(() => _provider = p);
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty || _busy) return;
    final provider = await _storage.getProvider();
    final key = await _storage.getApiKey(provider);
    if (key == null || key.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Add your ${provider == 'openai' ? 'OpenAI' : 'Gemini'} API key in CONTROL settings first.')));
      return;
    }
    setState(() {
      _provider = provider;
      _messages.add(ChatMessage(id: _uuid.v4(), role: 'user', content: text, time: DateTime.now()));
      _busy = true;
    });
    _input.clear(); _scrollDown();
    try {
      final model = await _storage.getModel();
      final sys = await _storage.getSystemPrompt();
      final reply = await _api.sendChat(apiKey: key, provider: provider, model: model, history: _messages, systemPrompt: sys);
      if (!mounted) return;
      setState(() => _messages.add(ChatMessage(id: _uuid.v4(), role: 'assistant', content: reply, time: DateTime.now())));
    } catch (e) {
      if (!mounted) return;
      setState(() => _messages.add(ChatMessage(id: _uuid.v4(), role: 'assistant', content: '⚠ CONNECTION ERROR\n$e', time: DateTime.now())));
    } finally {
      if (mounted) { setState(() => _busy = false); _scrollDown(); }
    }
  }

  void _scrollDown() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_scroll.hasClients) _scroll.animateTo(_scroll.position.maxScrollExtent, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
  });
  @override
  void dispose() { _input.dispose(); _scroll.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Row(children: [
        Container(width: 38, height: 38, decoration: BoxDecoration(color: const Color(0xFF10241D), borderRadius: BorderRadius.circular(11), border: Border.all(color: _green.withOpacity(.7))),
          child: const Icon(Icons.security, color: _green, size: 23)),
        const SizedBox(width: 11),
        const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('CYBER HUSSAINE', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
          Text('AI COMMAND INTERFACE', style: TextStyle(fontSize: 9, color: _green, letterSpacing: 2)),
        ])),
        IconButton(tooltip: 'Clear session', onPressed: () => setState(_messages.clear), icon: const Icon(Icons.delete_sweep_outlined, color: _red)),
      ]),
    ),
    body: Column(children: [
      Container(margin: const EdgeInsets.fromLTRB(14, 4, 14, 10), padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 10),
        decoration: BoxDecoration(color: const Color(0xFF11151A), borderRadius: BorderRadius.circular(12), border: Border.all(color: _green.withOpacity(.25))),
        child: Row(children: [
          Container(width: 7, height: 7, decoration: const BoxDecoration(color: _green, shape: BoxShape.circle, boxShadow: [BoxShadow(color: _green, blurRadius: 7)])),
          const SizedBox(width: 9),
          Text('ENGINE: ${_provider.toUpperCase()}', style: const TextStyle(color: _green, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.6)),
          const Spacer(),
          const Text('SECURE KEY STORAGE', style: TextStyle(color: Colors.white38, fontSize: 8, letterSpacing: .8)),
        ])),
      Expanded(child: _messages.isEmpty ? const _Welcome() : ListView.builder(
        controller: _scroll, padding: const EdgeInsets.fromLTRB(14, 4, 14, 14),
        itemCount: _messages.length, itemBuilder: (_, i) => _Bubble(msg: _messages[i]))),
      if (_busy) const Padding(padding: EdgeInsets.all(10), child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: _green)),
        SizedBox(width: 10), Text('RUNNING NEURAL ENGINE...', style: TextStyle(color: _green, fontSize: 10, letterSpacing: 1.5))
      ])),
      SafeArea(top: false, child: Container(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 12), decoration: const BoxDecoration(color: Color(0xFF101116), border: Border(top: BorderSide(color: Color(0xFF242831)))),
        child: Row(children: [
          Expanded(child: TextField(controller: _input, minLines: 1, maxLines: 5, decoration: InputDecoration(
            hintText: 'Enter command or ask anything...', filled: true, fillColor: const Color(0xFF08090D),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF30343D))),
            enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF30343D))),
            focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: _green)),
          ))),
          const SizedBox(width: 9),
          SizedBox(width: 49, height: 49, child: ElevatedButton(
            onPressed: _busy ? null : _send, style: ElevatedButton.styleFrom(backgroundColor: _green, foregroundColor: Colors.black, padding: EdgeInsets.zero, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            child: const Icon(Icons.arrow_upward, size: 23)))
        ]))),
    ]),
  );
}

class _Welcome extends StatelessWidget {
  const _Welcome();
  @override Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(28), child: Column(
    mainAxisSize: MainAxisSize.min, children: [
      Container(width: 104, height: 104, decoration: BoxDecoration(shape: BoxShape.circle, color: const Color(0xFF10241D), border: Border.all(color: _green.withOpacity(.7), width: 1.5), boxShadow: [BoxShadow(color: _green.withOpacity(.12), blurRadius: 30)]),
        child: const Icon(Icons.security, size: 55, color: _green)),
      const SizedBox(height: 24),
      const Text('SYSTEM ONLINE', style: TextStyle(color: _green, fontWeight: FontWeight.w900, letterSpacing: 3, fontSize: 18)),
      const SizedBox(height: 9),
      const Text('Your AI command center is ready.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white70, fontSize: 14)),
      const SizedBox(height: 18),
      const Text('Connect Gemini or OpenAI in CONTROL settings to begin.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white38, fontSize: 12, height: 1.5)),
    ],
  )));
}

class _Bubble extends StatelessWidget {
  final ChatMessage msg;
  const _Bubble({required this.msg});
  @override Widget build(BuildContext context) {
    final user = msg.role == 'user';
    return Align(alignment: user ? Alignment.centerRight : Alignment.centerLeft, child: Container(
      margin: const EdgeInsets.symmetric(vertical: 6), padding: const EdgeInsets.all(14),
      constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * .86),
      decoration: BoxDecoration(color: user ? const Color(0xFF10241D) : const Color(0xFF151820),
        border: Border.all(color: user ? _green.withOpacity(.55) : const Color(0xFF30343D)),
        borderRadius: BorderRadius.circular(15)),
      child: user ? SelectableText(msg.content, style: const TextStyle(color: Colors.white, height: 1.45))
        : MarkdownBody(data: msg.content, styleSheet: MarkdownStyleSheet(
          p: const TextStyle(color: Colors.white, fontSize: 14, height: 1.5),
          code: const TextStyle(color: _green, backgroundColor: Color(0xFF08090D), fontFamily: 'monospace'),
          codeblockDecoration: BoxDecoration(color: const Color(0xFF08090D), borderRadius: BorderRadius.circular(9), border: Border.all(color: _green.withOpacity(.2))),
          h1: const TextStyle(color: _green), h2: const TextStyle(color: _green), h3: const TextStyle(color: _green),
        )),
    ));
  }
}
