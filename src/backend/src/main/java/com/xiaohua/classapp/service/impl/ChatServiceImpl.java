package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.ChatConversation;
import com.xiaohua.classapp.entity.ChatMessage;
import com.xiaohua.classapp.mapper.ChatConversationMapper;
import com.xiaohua.classapp.mapper.ChatMessageMapper;
import com.xiaohua.classapp.service.AiService;
import com.xiaohua.classapp.service.ChatService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.Collections;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@Service
@RequiredArgsConstructor
public class ChatServiceImpl implements ChatService {

    private final ChatConversationMapper conversationMapper;
    private final ChatMessageMapper messageMapper;
    private final AiService aiService;

    @Override
    public ChatConversation createConversation(Integer userId, String title, String language) {
        ChatConversation conversation = new ChatConversation();
        conversation.setConversationId(UUID.randomUUID().toString());
        conversation.setUserId(userId);
        conversation.setTitle(title != null ? title : "新对话");
        conversation.setLanguage(language != null ? language : "zh"); // 默认中文
        conversation.setCreatedAt(LocalDateTime.now());
        conversation.setUpdatedAt(LocalDateTime.now());
        conversationMapper.insert(conversation);
        return conversation;
    }

    @Override
    public List<ChatConversation> getConversations(Integer userId) {
        LambdaQueryWrapper<ChatConversation> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(ChatConversation::getUserId, userId)
               .orderByDesc(ChatConversation::getUpdatedAt);
        return conversationMapper.selectList(wrapper);
    }

    @Override
    @Transactional
    public void deleteConversation(Integer userId, String conversationId) {
        // 校验归属
        LambdaQueryWrapper<ChatConversation> ownershipCheck = new LambdaQueryWrapper<>();
        ownershipCheck.eq(ChatConversation::getConversationId, conversationId)
                      .eq(ChatConversation::getUserId, userId);
        ChatConversation conversation = conversationMapper.selectOne(ownershipCheck);
        if (conversation == null) {
            throw new BusinessException(404, "对话不存在或无权操作");
        }

        // 先删除关联的所有消息
        LambdaQueryWrapper<ChatMessage> msgWrapper = new LambdaQueryWrapper<>();
        msgWrapper.eq(ChatMessage::getConversationId, conversationId);
        messageMapper.delete(msgWrapper);

        // 再删除会话
        conversationMapper.deleteById(conversation.getId());
    }

    @Override
    public List<ChatMessage> getMessages(String conversationId, Integer userId) {
        // 校验归属
        LambdaQueryWrapper<ChatConversation> ownershipCheck = new LambdaQueryWrapper<>();
        ownershipCheck.eq(ChatConversation::getConversationId, conversationId)
                      .eq(ChatConversation::getUserId, userId);
        if (conversationMapper.selectOne(ownershipCheck) == null) {
            throw new BusinessException(404, "对话不存在或无权操作");
        }

        LambdaQueryWrapper<ChatMessage> wrapper = new LambdaQueryWrapper<>();
        wrapper.eq(ChatMessage::getConversationId, conversationId)
               .orderByAsc(ChatMessage::getCreatedAt);
        return messageMapper.selectList(wrapper);
    }

    @Override
    @Transactional
    public ChatMessage sendMessage(String conversationId, Integer userId, String content) {
        // 校验归属
        LambdaQueryWrapper<ChatConversation> ownershipCheck = new LambdaQueryWrapper<>();
        ownershipCheck.eq(ChatConversation::getConversationId, conversationId)
                      .eq(ChatConversation::getUserId, userId);
        ChatConversation conversation = conversationMapper.selectOne(ownershipCheck);
        if (conversation == null) {
            throw new BusinessException(404, "对话不存在或无权操作");
        }

        // 在插入用户消息前判断是否为首条消息
        LambdaQueryWrapper<ChatMessage> countCheck = new LambdaQueryWrapper<>();
        countCheck.eq(ChatMessage::getConversationId, conversationId);
        long existingCount = messageMapper.selectCount(countCheck);
        boolean isFirstMessage = existingCount == 0;

        // 1. 保存用户消息
        ChatMessage userMessage = new ChatMessage();
        userMessage.setMessageId(UUID.randomUUID().toString());
        userMessage.setConversationId(conversationId);
        userMessage.setRole("user");
        userMessage.setContent(content);
        userMessage.setCreatedAt(LocalDateTime.now());
        messageMapper.insert(userMessage);

        // 2. 获取该会话最近20条历史消息作为上下文
        LambdaQueryWrapper<ChatMessage> historyWrapper = new LambdaQueryWrapper<>();
        historyWrapper.eq(ChatMessage::getConversationId, conversationId)
                      .orderByDesc(ChatMessage::getCreatedAt)
                      .last("LIMIT 20");
        List<ChatMessage> recentMessages = messageMapper.selectList(historyWrapper);
        // 反转使时间从旧到新
        Collections.reverse(recentMessages);

        // 3. 构建消息列表发送给 AI
        List<Map<String, String>> aiMessages = new ArrayList<>();

        // 系统提示词 - 根据会话语言设置
        Map<String, String> systemMsg = new HashMap<>();
        systemMsg.put("role", "system");
        if ("en".equals(conversation.getLanguage())) {
            systemMsg.put("content", "You are a patient middle school teacher named Teacher Xiaohua. Please answer students' questions in a friendly and easy-to-understand manner, and encourage them appropriately. Always respond in English.");
        } else {
            systemMsg.put("content", "你是一名有耐心的初中语文老师，名叫小桦老师。请用亲切、易懂的语言回答学生的问题，适当鼓励学生。");
        }
        aiMessages.add(systemMsg);

        // 历史消息
        for (ChatMessage msg : recentMessages) {
            Map<String, String> historyMsg = new HashMap<>();
            historyMsg.put("role", msg.getRole());
            historyMsg.put("content", msg.getContent());
            aiMessages.add(historyMsg);
        }

        // 4. 调用 AI 服务获取回复
        String aiContent = aiService.chat(aiMessages);

        // 5. 保存 AI 回复
        ChatMessage assistantMessage = new ChatMessage();
        assistantMessage.setMessageId(UUID.randomUUID().toString());
        assistantMessage.setConversationId(conversationId);
        assistantMessage.setRole("assistant");
        assistantMessage.setContent(aiContent);
        assistantMessage.setCreatedAt(LocalDateTime.now());
        messageMapper.insert(assistantMessage);

        // 6. 如果是第一条消息，更新会话标题为用户消息前20字符
        if (isFirstMessage) {
            String title = content.length() > 20 ? content.substring(0, 20) + "..." : content;
            conversation.setTitle(title);
        }

        // 无论是否首条，都更新 updatedAt
        conversation.setUpdatedAt(LocalDateTime.now());
        conversationMapper.updateById(conversation);

        return assistantMessage;
    }
}
