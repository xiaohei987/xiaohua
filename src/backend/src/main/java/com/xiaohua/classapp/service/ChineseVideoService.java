package com.xiaohua.classapp.service;

import com.xiaohua.classapp.dto.ChineseVideoVO;

import java.util.List;

public interface ChineseVideoService {

    List<ChineseVideoVO> listVideos(Integer userId);

    void markWatched(Integer userId, String videoId);

    String getSubtitleJson(String videoId);
}
