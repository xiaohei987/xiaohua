package com.xiaohua.classapp.service.impl;

import com.xiaohua.classapp.dto.GeneratedQuizQuestion;
import com.xiaohua.classapp.entity.MathVideo;
import com.xiaohua.classapp.entity.UserVideoProgress;
import com.xiaohua.classapp.mapper.MathVideoMapper;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.mapper.UserVideoProgressMapper;
import com.xiaohua.classapp.service.AiService;
import com.xiaohua.classapp.service.MathVideoImageService;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.core.context.SecurityContextHolder;

import java.util.List;
import java.util.Map;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class MathVideoQuizServiceImplTest {

    @Mock
    private AiService aiService;
    @Mock
    private MathVideoMapper mathVideoMapper;
    @Mock
    private UserVideoProgressMapper userVideoProgressMapper;
    @Mock
    private UserMapper userMapper;
    @Mock
    private MathVideoImageService mathVideoImageService;

    @AfterEach
    void clearSecurityContext() {
        SecurityContextHolder.clearContext();
    }

    @Test
    void keepsValidQuestionsAndOnlyGeneratesMissingTypeOnRetry() {
        MathVideo video = new MathVideo();
        video.setVideoId("mv001");
        video.setTitle("有理数");
        video.setTranscript("介绍有理数的概念和基本运算。");
        when(mathVideoMapper.selectByVideoId("mv001")).thenReturn(video);

        UserVideoProgress progress = new UserVideoProgress();
        progress.setFirstWatched(1);
        when(userVideoProgressMapper.selectByUserAndVideo(7, "mv001")).thenReturn(progress);

        when(aiService.chatWithJson(anyList(), anyInt()))
                .thenReturn(firstPartialResponse(), missingChoiceResponse());

        MathVideoQuizServiceImpl service = new MathVideoQuizServiceImpl(
                aiService, mathVideoMapper, userVideoProgressMapper, userMapper, mathVideoImageService);

        List<GeneratedQuizQuestion> result = service.generateQuiz(7, "mv001");

        assertEquals(10, result.size());
        assertEquals(7, result.stream().filter(q -> q.getQuestionType() == 1).count());
        assertEquals(3, result.stream().filter(q -> q.getQuestionType() == 2).count());
        assertEquals("B. 正确", result.get(0).getCorrectAnswer());

        @SuppressWarnings("unchecked")
        ArgumentCaptor<List<Map<String, String>>> messages = ArgumentCaptor.forClass(List.class);
        verify(aiService, org.mockito.Mockito.times(2)).chatWithJson(messages.capture(), anyInt());
        String retryPrompt = messages.getAllValues().get(1).get(1).get("content");
        assertTrue(retryPrompt.contains("1道单选题 + 0道填空题"));
    }

    private String firstPartialResponse() {
        StringBuilder questions = new StringBuilder();
        for (int i = 1; i <= 6; i++) {
            if (!questions.isEmpty()) questions.append(',');
            String answer = i == 1 ? "答案为 B" : "B";
            questions.append("{\"content\":\"选择题")
                    .append(i)
                    .append("\",\"options\":[\"A. 错误1\",\"B. 正确\",\"C. 错误2\",\"D. 错误3\"],")
                    .append("\"correctAnswer\":\"").append(answer).append("\"}");
        }
        for (int i = 1; i <= 3; i++) {
            questions.append(",{\"content\":\"填空题")
                    .append(i)
                    .append("：____\",\"correctAnswer\":\"")
                    .append(i)
                    .append("\"}");
        }
        return "{\"questions\":[" + questions + "]}";
    }

    private String missingChoiceResponse() {
        return "{\"questions\":[{\"content\":\"补充选择题\","
                + "\"options\":[\"A. 40\",\"B. 41\",\"C. 42\",\"D. 43\"],"
                + "\"correctAnswer\":\"42\"}]}";
    }
}
