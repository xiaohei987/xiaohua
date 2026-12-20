package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.entity.AppVersion;
import com.xiaohua.classapp.mapper.AppVersionMapper;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.LinkedHashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/app")
@RequiredArgsConstructor
public class AppVersionController {

    private final AppVersionMapper appVersionMapper;

    @GetMapping("/version")
    public ApiResponse<Map<String, Object>> getLatestVersion() {
        AppVersion latest = appVersionMapper.findLatest();
        if (latest == null) {
            return ApiResponse.fail(404, "暂无版本信息");
        }
        Map<String, Object> data = new LinkedHashMap<>();
        data.put("versionCode", latest.getVersionCode());
        data.put("versionName", latest.getVersionName());
        data.put("downloadUrl", latest.getDownloadUrl());
        data.put("changelog", latest.getChangelog());
        data.put("forceUpdate", latest.getForceUpdate());
        return ApiResponse.ok(data);
    }
}
