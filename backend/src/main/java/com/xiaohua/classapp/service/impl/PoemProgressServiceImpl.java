package com.xiaohua.classapp.service.impl;

import com.xiaohua.classapp.entity.PoemProgress;
import com.xiaohua.classapp.mapper.PoemProgressMapper;
import com.xiaohua.classapp.service.PoemProgressService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@RequiredArgsConstructor
public class PoemProgressServiceImpl implements PoemProgressService {

    private final PoemProgressMapper poemProgressMapper;

    @Override
    public void saveProgress(Integer userId, String poemId, String type, double accuracy) {
        PoemProgress existing = poemProgressMapper.selectByUserPoemType(userId, poemId, type);
        if (existing != null) {
            if (accuracy > existing.getAccuracy()) {
                existing.setAccuracy(accuracy);
                poemProgressMapper.updateById(existing);
            }
            return;
        }
        PoemProgress record = new PoemProgress();
        record.setUserId(userId);
        record.setPoemId(poemId);
        record.setType(type);
        record.setAccuracy(accuracy);
        poemProgressMapper.insert(record);
    }
}
