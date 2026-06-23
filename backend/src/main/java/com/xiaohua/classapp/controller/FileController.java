package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.core.io.Resource;
import org.springframework.core.io.UrlResource;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import jakarta.annotation.PostConstruct;
import java.io.IOException;
import java.net.MalformedURLException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.util.UUID;

/**
 * 文件上传/下载控制器
 * 用于处理试卷图片等静态资源
 */
@Slf4j
@RestController
@RequestMapping("/api/file")
@RequiredArgsConstructor
public class FileController {

    @Value("${xiaohua.file.upload-dir:uploads}")
    private String uploadDir;

    private Path rootPath;

    @PostConstruct
    public void init() {
        this.rootPath = Paths.get(uploadDir).toAbsolutePath().normalize();
        try {
            Files.createDirectories(rootPath);
            log.info("文件上传目录: {}", rootPath);
        } catch (IOException e) {
            log.error("无法创建上传目录: {}", rootPath, e);
            throw new RuntimeException("无法创建上传目录", e);
        }
    }

    /**
     * 上传图片
     */
    @PostMapping("/upload")
    public ApiResponse<String> uploadFile(@RequestParam("file") MultipartFile file) {
        try {
            if (file.isEmpty()) {
                return ApiResponse.error(400, "文件为空");
            }

            // 生成唯一文件名
            String originalFilename = file.getOriginalFilename();
            String extension = "";
            if (originalFilename != null && originalFilename.contains(".")) {
                extension = originalFilename.substring(originalFilename.lastIndexOf("."));
            }
            String filename = UUID.randomUUID().toString() + extension;

            // 保存文件
            Path targetPath = rootPath.resolve(filename);
            Files.copy(file.getInputStream(), targetPath, StandardCopyOption.REPLACE_EXISTING);

            log.info("文件上传成功: {} -> {}", originalFilename, filename);
            
            // 返回相对路径
            return ApiResponse.ok("/api/file/download/" + filename);
            
        } catch (IOException e) {
            log.error("文件上传失败", e);
            return ApiResponse.error(500, "文件上传失败: " + e.getMessage());
        }
    }

    /**
     * 下载/查看图片
     * 支持子目录，路径如 /download/math_figures/xxx.png
     */
    @GetMapping("/download/**")
    public ResponseEntity<Resource> downloadFile(jakarta.servlet.http.HttpServletRequest request) {
        // 从 URI 中提取文件路径（去掉 /api/file/download/ 前缀）
        String uri = request.getRequestURI();
        String prefix = "/api/file/download/";
        String filename = uri.substring(uri.indexOf(prefix) + prefix.length());

        try {
            Path filePath = rootPath.resolve(filename).normalize();

            // 安全检查：确保文件在根目录下
            if (!filePath.startsWith(rootPath)) {
                log.warn("非法文件访问: {}", filename);
                return ResponseEntity.badRequest().build();
            }

            Resource resource = new UrlResource(filePath.toUri());

            if (!resource.exists()) {
                log.warn("文件不存在: {}", filePath);
                return ResponseEntity.notFound().build();
            }

            // 自动检测Content-Type
            String contentType = Files.probeContentType(filePath);
            if (contentType == null) {
                contentType = MediaType.APPLICATION_OCTET_STREAM_VALUE;
            }

            return ResponseEntity.ok()
                    .contentType(MediaType.parseMediaType(contentType))
                    .header(HttpHeaders.CONTENT_DISPOSITION, "inline; filename=\"" + filePath.getFileName() + "\"")
                    .body(resource);

        } catch (MalformedURLException e) {
            log.error("文件路径错误: {}", filename, e);
            return ResponseEntity.badRequest().build();
        } catch (IOException e) {
            log.error("文件读取失败: {}", filename, e);
            return ResponseEntity.internalServerError().build();
        }
    }

    /**
     * 批量上传图片
     */
    @PostMapping("/upload/batch")
    public ApiResponse<java.util.List<String>> uploadFiles(@RequestParam("files") MultipartFile[] files) {
        java.util.List<String> urls = new java.util.ArrayList<>();
        
        for (MultipartFile file : files) {
            ApiResponse<String> response = uploadFile(file);
            if (response.getCode() == 200) {
                urls.add(response.getData());
            } else {
                log.warn("文件上传失败: {}", file.getOriginalFilename());
            }
        }
        
        return ApiResponse.ok(urls);
    }
}
