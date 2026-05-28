class ChatConversation {
  final int id;
  final String conversationId;
  final int userId;
  final String title;
  final String createdAt;
  final String updatedAt;

  const ChatConversation({
    required this.id,
    required this.conversationId,
    required this.userId,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ChatConversation.fromJson(Map<String, dynamic> json) {
    return ChatConversation(
      id: (json['id'] as num).toInt(),
      conversationId: json['conversationId'] as String,
      userId: (json['userId'] as num).toInt(),
      title: json['title'] as String? ?? '新对话',
      createdAt: json['createdAt'] as String,
      updatedAt: json['updatedAt'] as String,
    );
  }
}
