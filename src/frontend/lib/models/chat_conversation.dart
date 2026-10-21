class ChatConversation {
  final int id;
  final String conversationId;
  final int userId;
  final String title;
  final String language; // zh=中文 en=英文
  final String createdAt;
  final String updatedAt;

  const ChatConversation({
    required this.id,
    required this.conversationId,
    required this.userId,
    required this.title,
    required this.language,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChatConversation.fromJson(Map<String, dynamic> json) {
    return ChatConversation(
      id: (json['id'] as num).toInt(),
      conversationId: json['conversationId'] as String,
      userId: (json['userId'] as num).toInt(),
      title: json['title'] as String? ?? '新对话',
      language: json['language'] as String? ?? 'zh', // 默认中文
      createdAt: json['createdAt'] as String,
      updatedAt: json['updatedAt'] as String,
    );
  }
}
