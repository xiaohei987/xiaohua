package com.xiaohua.classapp.service;

import java.util.Map;

public interface KnowledgeReciteService {

    Map<String, Object> submitRecite(Integer userId, String pointId, String mode,
                                     String userSpeech, Integer matchedKeywords,
                                     Integer totalKeywords, Double accuracy);
}
