package com.xiaohua.classapp.entity;

import com.baomidou.mybatisplus.annotation.IdType;
import com.baomidou.mybatisplus.annotation.TableId;
import com.baomidou.mybatisplus.annotation.TableName;
import lombok.Data;

import java.time.LocalDateTime;

@Data
@TableName("chat_conversations")
public class ChatConversation {

    @TableId(type = IdType.AUTO)
    private Integer id;

    private String conversationId;

    private Integer userId;

    private String title;

    private String language; // zh=中文 en=英文

    private LocalDateTime createdAt;

    private LocalDateTime updatedAt;
}
