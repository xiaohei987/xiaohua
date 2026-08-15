package com.xiaohua.classapp.service.impl;

import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.dto.MathVideoVO;
import com.xiaohua.classapp.entity.MathVideo;
import com.xiaohua.classapp.entity.UserVideoProgress;
import com.xiaohua.classapp.mapper.MathVideoMapper;
import com.xiaohua.classapp.mapper.UserVideoProgressMapper;
import com.xiaohua.classapp.service.MathVideoService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.HashSet;
import java.util.List;
import java.util.Set;

@Service
@RequiredArgsConstructor
public class MathVideoServiceImpl implements MathVideoService {

    private final MathVideoMapper mathVideoMapper;
    private final UserVideoProgressMapper userVideoProgressMapper;

    @Override
    @Transactional(readOnly = true)
    public List<MathVideoVO> listVideos(Integer userId, Integer grade) {
        List<MathVideo> videos = mathVideoMapper.selectByGrade(grade);
        Set<String> watchedIds = userId == null
                ? Set.of()
                : new HashSet<>(userVideoProgressMapper.selectWatchedVideoIds(userId));
        return videos.stream().map(v -> {
            MathVideoVO vo = new MathVideoVO();
            vo.setVideoId(v.getVideoId());
            vo.setTitle(v.getTitle());
            vo.setChapterNo(v.getChapterNo());
            vo.setOrderNo(v.getOrderNo());
            vo.setDurationSec(v.getDurationSec());
            vo.setVideoUrl(v.getVideoUrl());
            vo.setWatched(watchedIds.contains(v.getVideoId()));
            return vo;
        }).toList();
    }

    @Override
    @Transactional(readOnly = true)
    public String getSubtitleJson(String videoId) {
        MathVideo video = mathVideoMapper.selectByVideoId(videoId);
        if (video == null) {
            throw new BusinessException(404, "视频不存在");
        }
        return video.getSubtitleJson() == null ? "[]" : video.getSubtitleJson();
    }

    @Override
    @Transactional
    public void markWatched(Integer userId, String videoId) {
        MathVideo video = mathVideoMapper.selectByVideoId(videoId);
        if (video == null) {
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
