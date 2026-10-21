package com.xiaohua.classapp.service.impl;

import com.xiaohua.classapp.dto.GeneratedQuizQuestion;
import com.xiaohua.classapp.entity.ChineseVideo;
import com.xiaohua.classapp.entity.UserVideoProgress;
import com.xiaohua.classapp.mapper.ChineseVideoMapper;
import com.xiaohua.classapp.mapper.UserMapper;
import com.xiaohua.classapp.mapper.UserVideoProgressMapper;
import com.xiaohua.classapp.service.AiService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.mockito.ArgumentMatchers.anyInt;
import static org.mockito.ArgumentMatchers.anyList;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class ChineseVideoQuizServiceImplTest {
    @Mock AiService aiService;
    @Mock ChineseVideoMapper videoMapper;
    @Mock UserVideoProgressMapper progressMapper;
    @Mock UserMapper userMapper;

    @Test
    void sameStemWithDifferentOptionsIsNotDuplicate() {
        // 成语题常见形态：7 道选择题干只有 2 种（"使用正确/有误的一项是"），选项各不相同。
        // 修复前仅按题干去重，7 道选择题只剩 2 道，重试也无法补齐导致出题失败。
        ChineseVideo video = video("ch-zh-05");
        when(videoMapper.selectByVideoId(video.getVideoId())).thenReturn(video);
        UserVideoProgress progress = new UserVideoProgress();
        progress.setFirstWatched(1);
        when(progressMapper.selectByUserAndVideo(7, video.getVideoId())).thenReturn(progress);
        StringBuilder choices = new StringBuilder();
        for (int i = 0; i < 7; i++) {
            String stem = i % 2 == 0 ? "下列成语使用正确的一项是" : "下列成语使用有误的一项是";
            if (i > 0) choices.append(',');
            choices.append("{\"content\":\"").append(stem).append("\",\"options\":[")
                    .append("\"A. 句子").append(i).append("\",\"B. 句子b").append(i)
                    .append("\",\"C. 句子c").append(i).append("\",\"D. 句子d").append(i)
                    .append("\"],\"correctAnswer\":\"A\"}");
        }
        when(aiService.chatWithJson(anyList(), anyInt()))
                .thenReturn("{\"questions\":[" + choices + ",{\"content\":\"填空____\",\"correctAnswer\":\"答案\"},"
                        + "{\"content\":\"填空2____\",\"correctAnswer\":\"答案\"},"
                        + "{\"content\":\"填空3____\",\"correctAnswer\":\"答案\"}]}");

        List<GeneratedQuizQuestion> questions = service().generateQuiz(7, video.getVideoId());

        assertEquals(10, questions.size());
        assertEquals(7, questions.stream().filter(q -> q.getQuestionType() == 1).count());
        assertEquals(3, questions.stream().filter(q -> q.getQuestionType() == 2).count());
    }

    @Test
    void exactDuplicateStemAndOptionsStillFiltered() {
        ChineseVideo video = video("ch-zh-02");
        when(videoMapper.selectByVideoId(video.getVideoId())).thenReturn(video);
        UserVideoProgress progress = new UserVideoProgress();
        progress.setFirstWatched(1);
        when(progressMapper.selectByUserAndVideo(7, video.getVideoId())).thenReturn(progress);
        // 第一批：6 道选择题（含 1 道题干与选项完全相同的重复题）+ 3 道填空
        String duplicated = choice(0);
        StringBuilder first = new StringBuilder();
        for (int i = 0; i < 6; i++) {
            if (i > 0) first.append(',');
            first.append(i == 1 ? duplicated : choice(i));
        }
        String firstBatch = "{\"questions\":[" + first
                + ",{\"content\":\"填空____\",\"correctAnswer\":\"a\"},"
                + "{\"content\":\"填空2____\",\"correctAnswer\":\"b\"},"
                + "{\"content\":\"填空3____\",\"correctAnswer\":\"c\"}]}";
        // 第二批：2 道新题 + 1 道与第一批完全相同的重复题
        String secondBatch = "{\"questions\":[" + choice(6) + "," + choice(7) + "," + duplicated + "]}";
        when(aiService.chatWithJson(anyList(), anyInt())).thenReturn(firstBatch, secondBatch);

        List<GeneratedQuizQuestion> questions = service().generateQuiz(7, video.getVideoId());

        assertEquals(10, questions.size());
        assertEquals(7, questions.stream().filter(q -> q.getQuestionType() == 1).count());
    }

    private ChineseVideoQuizServiceImpl service() {
        return new ChineseVideoQuizServiceImpl(aiService, videoMapper, progressMapper, userMapper);
    }

    private ChineseVideo video(String id) {
        ChineseVideo video = new ChineseVideo();
        video.setVideoId(id);
        video.setTitle("成语题（基础篇）");
        video.setTranscript("本视频讲解成语题的解题方法。");
        return video;
    }

    private String choice(int i) {
        return "{\"content\":\"下列成语使用正确的一项是\",\"options\":["
                + "\"A. 句子" + i + "\",\"B. 句子b" + i + "\",\"C. 句子c" + i + "\",\"D. 句子d" + i
                + "\"],\"correctAnswer\":\"A\"}";
    }
}
