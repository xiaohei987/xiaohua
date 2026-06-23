class ChatMessage {
  final int id;
  final String messageId;
  final String conversationId;
  final String role; // 'user' or 'assistant'
  final String content;
  final String createdAt;

  const ChatMessage({
    required this.id,
    required this.messageId,
    required this.conversationId,
    required this.role,
    required this.content,
    required this.createdAt,
  });

  bool get isUser => role == 'user';

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: (json['id'] as num).toInt(),
      messageId: json['messageId'] as String,
      conversationId: json['conversationId'] as String,
      role: json['role'] as String? ?? 'user',
      content: json['content'] as String? ?? '',
      createdAt: json['createdAt'] as String,
    );
  }
}
