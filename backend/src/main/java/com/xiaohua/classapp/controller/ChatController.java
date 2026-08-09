package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.entity.ChatConversation;
import com.xiaohua.classapp.entity.ChatMessage;
import com.xiaohua.classapp.service.ChatService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/chat")
@RequiredArgsConstructor
public class ChatController {

    private final ChatService chatService;

    /**
     * 创建新对话
     */
    @PostMapping("/conversations")
    public ApiResponse<ChatConversation> createConversation(@RequestBody Map<String, String> body) {
        Integer userId = getCurrentUserId();
        String title = body.getOrDefault("title", "新对话");
        String language = body.getOrDefault("language", "zh"); // 默认中文
        return ApiResponse.ok(chatService.createConversation(userId, title, language));
    }

    /**
     * 获取当前用户的对话列表
     */
    @GetMapping("/conversations")
    public ApiResponse<List<ChatConversation>> getConversations() {
        Integer userId = getCurrentUserId();
        return ApiResponse.ok(chatService.getConversations(userId));
    }

    /**
     * 删除对话（同时删除关联消息）
     */
    @DeleteMapping("/conversations/{conversationId}")
    public ApiResponse<Void> deleteConversation(@PathVariable String conversationId) {
        Integer userId = getCurrentUserId();
        chatService.deleteConversation(userId, conversationId);
        return ApiResponse.ok(null);
    }

    /**
     * 获取对话中的消息列表
     */
    @GetMapping("/conversations/{conversationId}/messages")
    public ApiResponse<List<ChatMessage>> getMessages(@PathVariable String conversationId) {
        Integer userId = getCurrentUserId();
        return ApiResponse.ok(chatService.getMessages(conversationId, userId));
    }

    /**
     * 发送消息并获取 AI 回复
     */
    @PostMapping("/conversations/{conversationId}/messages")
    public ApiResponse<ChatMessage> sendMessage(
            @PathVariable String conversationId,
            @RequestBody Map<String, String> body) {
        Integer userId = getCurrentUserId();
        String content = body.get("content");
        if (content == null || content.isBlank()) {
            return ApiResponse.fail(400, "消息内容不能为空");
        }
        return ApiResponse.ok(chatService.sendMessage(conversationId, userId, content));
    }

    /**
     * 从 SecurityContext 中获取当前用户 ID
     */
    private Integer getCurrentUserId() {
        Object principal = SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        return Integer.valueOf(principal.toString());
    }
}
