package com.xiaohua.classapp.service;

import com.xiaohua.classapp.dto.MathVideoVO;

import java.util.List;

public interface MathVideoService {
    List<MathVideoVO> listVideos(Integer userId, Integer grade);
    void markWatched(Integer userId, String videoId);
    String getSubtitleJson(String videoId);
}
