class ChatMessage {
  final String id;
  final String role;
  final String content;
  final DateTime time;

  ChatMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.time,
  });

  Map<String, dynamic> toApiJson() => {'role': role, 'content': content};
}
