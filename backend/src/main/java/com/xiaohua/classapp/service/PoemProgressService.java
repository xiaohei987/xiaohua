package com.xiaohua.classapp.service;

public interface PoemProgressService {
    void saveProgress(Integer userId, String poemId, String type, double accuracy);
}
