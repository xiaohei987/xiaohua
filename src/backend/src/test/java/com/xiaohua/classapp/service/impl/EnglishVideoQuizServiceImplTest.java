package com.xiaohua.classapp.service.impl;

import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.dto.GeneratedQuizQuestion;
import com.xiaohua.classapp.entity.EnglishVideo;
import com.xiaohua.classapp.entity.UserVideoProgress;
import com.xiaohua.classapp.mapper.EnglishVideoMapper;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.mapper.UserVideoProgressMapper;
import com.xiaohua.classapp.service.AiService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class EnglishVideoQuizServiceImplTest {
    @Mock AiService aiService;
    @Mock EnglishVideoMapper videoMapper;
    @Mock UserVideoProgressMapper progressMapper;
    @Mock UserMapper userMapper;

    @Test
    void rejectsIntroVideo() {
        EnglishVideo video = video("en-grammar-01", 0);
        when(videoMapper.selectByVideoId(video.getVideoId())).thenReturn(video);
        EnglishVideoQuizServiceImpl service = service();
        BusinessException error = assertThrows(BusinessException.class,
                () -> service.generateQuiz(7, video.getVideoId()));
        assertEquals("先导视频无需答题", error.getMessage());
    }

    @Test
    void requiresFormalVideoToBeWatched() {
        EnglishVideo video = video("en-grammar-03", 1);
        when(videoMapper.selectByVideoId(video.getVideoId())).thenReturn(video);
        assertThrows(BusinessException.class, () -> service().generateQuiz(7, video.getVideoId()));
    }

    @Test
    void returnsExactlySevenChoicesAndThreeFillsAndFiltersBadOptions() {
        EnglishVideo video = video("en-grammar-03", 1);
        when(videoMapper.selectByVideoId(video.getVideoId())).thenReturn(video);
        UserVideoProgress progress = new UserVideoProgress();
        progress.setFirstWatched(1);
        when(progressMapper.selectByUserAndVideo(7, video.getVideoId())).thenReturn(progress);
        when(aiService.chatWithJson(anyList(), anyInt()))
                .thenReturn(response(6, 3, true),
                        "{\"questions\":[{\"content\":\"extra choice\",\"options\":[\"A. do\",\"B. be\",\"C. have\",\"D. can\"],\"correctAnswer\":\"B\"}]}");

        List<GeneratedQuizQuestion> questions = service().generateQuiz(7, video.getVideoId());
        assertEquals(10, questions.size());
        assertEquals(7, questions.stream().filter(q -> q.getQuestionType() == 1).count());
        assertEquals(3, questions.stream().filter(q -> q.getQuestionType() == 2).count());
    }

    private EnglishVideoQuizServiceImpl service() {
        return new EnglishVideoQuizServiceImpl(aiService, videoMapper, progressMapper, userMapper);
    }

    private EnglishVideo video(String id, int quizRequired) {
        EnglishVideo video = new EnglishVideo();
        video.setVideoId(id);
        video.setTitle("动词分类");
        video.setSection("动词篇");
        video.setQuizRequired(quizRequired);
        video.setTranscript("动词分为实义动词、助动词、系动词和情态动词。English examples are included.");
        return video;
    }

    private String response(int choices, int fills, boolean addInvalid) {
        StringBuilder json = new StringBuilder("{\"questions\":[");
        boolean comma = false;
        for (int i = 0; i < choices; i++) {
            if (comma) json.append(',');
            comma = true;
            json.append("{\"content\":\"choice").append(i).append("\",\"options\":[")
                    .append("\"A. do\",\"B. be\",\"C. have\",\"D. can\"],")
                    .append("\"correctAnswer\":\"B\"}");
        }
        for (int i = 0; i < fills; i++) {
            if (comma) json.append(',');
            comma = true;
            json.append("{\"content\":\"fill").append(i)
                    .append(" ____\",\"correctAnswer\":\"verb\"}");
        }
        if (addInvalid) {
            if (comma) json.append(',');
            json.append("{\"content\":\"bad\",\"options\":[\"A. x\",\"B. y\",\"C. z\"],\"correctAnswer\":\"A\"}");
        }
        return json.append("]}").toString();
    }
}
