import '../models/chat_conversation.dart';
import '../models/chat_message.dart';
import 'api_client.dart';

class ChatService {
  ChatService._();
  static final ChatService I = ChatService._();

  Future<List<ChatConversation>> getConversations() async {
    final res = await ApiClient.I.dio.get('/chat/conversations');
    final list = (res.data as Map)['data'] as List<dynamic>;
    return list.map((e) => ChatConversation.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ChatConversation> createConversation({String? title, String? language}) async {
    final res = await ApiClient.I.dio.post('/chat/conversations', data: {
      if (title != null) 'title': title,
      if (language != null) 'language': language,
    });
    final data = (res.data as Map)['data'] as Map<String, dynamic>;
    return ChatConversation.fromJson(data);
  }

  Future<void> deleteConversation(String id) async {
    await ApiClient.I.dio.delete('/chat/conversations/$id');
  }

  Future<List<ChatMessage>> getMessages(String conversationId) async {
    final res = await ApiClient.I.dio.get('/chat/conversations/$conversationId/messages');
    final list = (res.data as Map)['data'] as List<dynamic>;
    return list.map((e) => ChatMessage.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<ChatMessage> sendMessage(String conversationId, String content) async {
    final res = await ApiClient.I.dio.post('/chat/conversations/$conversationId/messages', data: {
      'content': content,
    });
    final data = (res.data as Map)['data'] as Map<String, dynamic>;
    return ChatMessage.fromJson(data);
  }
}
