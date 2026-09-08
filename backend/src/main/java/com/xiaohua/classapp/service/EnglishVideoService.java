package com.xiaohua.classapp.service;

import com.xiaohua.classapp.dto.EnglishVideoVO;

import java.util.List;

public interface EnglishVideoService {
    List<EnglishVideoVO> listVideos(Integer userId);
    void markWatched(Integer userId, String videoId);
}
