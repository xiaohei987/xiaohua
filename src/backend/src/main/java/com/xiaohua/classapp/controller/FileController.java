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
import java.util.Locale;
import java.util.Set;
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

    /** 允许上传的扩展名（本项目所有上传均为图片：头像/打卡截图/收款码）。
     *  下载接口 permitAll 且以 inline 方式渲染，放行 html/svg 会形成存储型 XSS。 */
    private static final Set<String> ALLOWED_EXTENSIONS =
            Set.of(".jpg", ".jpeg", ".png", ".webp", ".gif", ".bmp", ".heic");

    /** 校验原始文件扩展名是否在白名单内，返回小写扩展名（含点）；不合法返回 null */
    public static String safeImageExtension(String originalFilename) {
        if (originalFilename == null || !originalFilename.contains(".")) {
            return null;
        }
        String ext = originalFilename
                .substring(originalFilename.lastIndexOf("."))
                .toLowerCase(Locale.ROOT);
        return ALLOWED_EXTENSIONS.contains(ext) ? ext : null;
    }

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

            // 生成唯一文件名（扩展名白名单校验，防止上传可执行/可脚本内容后经 inline 渲染）
            String extension = safeImageExtension(file.getOriginalFilename());
            if (extension == null) {
                return ApiResponse.error(400, "仅支持图片格式（jpg/jpeg/png/webp/gif/bmp/heic）");
            }
            String filename = UUID.randomUUID().toString() + extension;

            // 保存文件
            Path targetPath = rootPath.resolve(filename);
            Files.copy(file.getInputStream(), targetPath, StandardCopyOption.REPLACE_EXISTING);

            log.info("文件上传成功: {} -> {}", file.getOriginalFilename(), filename);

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
                    // 禁止浏览器嗅探为其他类型，配合扩展名白名单杜绝存储型 XSS
                    .header("X-Content-Type-Options", "nosniff")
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
