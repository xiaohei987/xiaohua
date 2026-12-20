package com.xiaohua.classapp.service;

import com.xiaohua.classapp.entity.ChatConversation;
import com.xiaohua.classapp.entity.ChatMessage;

import java.util.List;

public interface ChatService {

    ChatConversation createConversation(Integer userId, String title, String language);

    List<ChatConversation> getConversations(Integer userId);

    void deleteConversation(Integer userId, String conversationId);

    List<ChatMessage> getMessages(String conversationId, Integer userId);

    ChatMessage sendMessage(String conversationId, Integer userId, String content);
}
