package com.xiaohua.classapp.service.impl;

import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.dto.EnglishVideoVO;
import com.xiaohua.classapp.entity.EnglishVideo;
import com.xiaohua.classapp.entity.UserVideoProgress;
import com.xiaohua.classapp.mapper.EnglishVideoMapper;
import com.xiaohua.classapp.mapper.UserVideoProgressMapper;
import com.xiaohua.classapp.service.EnglishVideoService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class EnglishVideoServiceImpl implements EnglishVideoService {
    private final EnglishVideoMapper englishVideoMapper;
    private final UserVideoProgressMapper userVideoProgressMapper;

    @Override
    @Transactional(readOnly = true)
    public List<EnglishVideoVO> listVideos(Integer userId) {
        Set<String> watchedIds = userId == null
                ? Set.of()
                : new HashSet<>(userVideoProgressMapper.selectWatchedVideoIds(userId));
        return englishVideoMapper.selectAll().stream().map(video -> {
            EnglishVideoVO vo = new EnglishVideoVO();
            vo.setVideoId(video.getVideoId());
            vo.setTitle(video.getTitle());
            vo.setSection(video.getSection());
            vo.setSectionNo(video.getSectionNo());
            vo.setOrderNo(video.getOrderNo());
            vo.setQuizRequired(video.getQuizRequired() != null && video.getQuizRequired() == 1);
            vo.setDurationSec(video.getDurationSec());
            vo.setVideoUrl(video.getVideoUrl());
            vo.setWatched(watchedIds.contains(video.getVideoId()));
            return vo;
        }).toList();
    }

    @Override
    @Transactional
    public void markWatched(Integer userId, String videoId) {
        if (englishVideoMapper.selectByVideoId(videoId) == null) {
            throw new BusinessException(404, "视频不存在");
        }
        UserVideoProgress progress = userVideoProgressMapper.selectByUserAndVideo(userId, videoId);
        if (progress == null) {
            progress = new UserVideoProgress();
            progress.setUserId(userId);
            progress.setVideoId(videoId);
            progress.setFirstWatched(1);
            progress.setFirstWatchedAt(LocalDateTime.now());
            userVideoProgressMapper.insert(progress);
        } else if (progress.getFirstWatched() == null || progress.getFirstWatched() != 1) {
            progress.setFirstWatched(1);
            progress.setFirstWatchedAt(LocalDateTime.now());
            userVideoProgressMapper.updateById(progress);
        }
    }
}
