package com.xiaohua.classapp.service.impl;

import com.baomidou.mybatisplus.core.conditions.query.LambdaQueryWrapper;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.BiologyFigureLibrary;
import com.xiaohua.classapp.mapper.BiologyFigureLibraryMapper;
import com.xiaohua.classapp.service.AiService;
import com.xiaohua.classapp.service.BiologyFigureLibraryService;
import jakarta.annotation.PostConstruct;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.List;
import java.util.Locale;

@Slf4j
@Service
@RequiredArgsConstructor
public class BiologyFigureLibraryServiceImpl implements BiologyFigureLibraryService {

    private static final String IMAGE_DIRECTORY = "biology_figure_library";

    private final AiService aiService;
    private final BiologyFigureLibraryMapper figureLibraryMapper;

    @Value("${xiaohua.file.upload-dir:uploads}")
    private String uploadDir;

    private Path imageRoot;

    @PostConstruct
    public void init() {
        imageRoot = Paths.get(uploadDir).toAbsolutePath().normalize().resolve(IMAGE_DIRECTORY);
        try {
            Files.createDirectories(imageRoot);
        } catch (IOException e) {
            throw new IllegalStateException("无法创建生物图库目录: " + imageRoot, e);
        }
    }

    @Override
    public BiologyFigureLibrary generate(String name, String knowledgePoint, String semester,
                                         String prompt, String figureDesc) {
        if (name == null || name.isBlank()) throw new BusinessException(400, "图名不能为空");
        if (prompt == null || prompt.isBlank()) throw new BusinessException(400, "画面描述不能为空");

        Long existing = figureLibraryMapper.selectCount(
                new LambdaQueryWrapper<BiologyFigureLibrary>().eq(BiologyFigureLibrary::getName, name));
        if (existing != null && existing > 0) {
            throw new BusinessException(400, "图名已存在：" + name);
        }

        String fullPrompt = "绘制一张初中生物教材风格的结构示意图：\n" + prompt + "\n"
                + "要求：白色背景、彩绘教材插图风格，色彩清晰、结构比例科学准确；"
                + "如描述中包含①②③等标号，必须将标号符号清晰绘制在对应结构的准确位置上，与描述严格一致；"
                + "除标号符号外禁止出现任何其他文字、字母、数字或箭头标注。";

        log.info("开始生成生物图库图片: name={}", name);
        AiService.ImageResult result = aiService.generateImage(fullPrompt);
        String filename = System.currentTimeMillis() + "-"
                + Integer.toHexString(name.hashCode()) + extensionFor(result.mimeType());
        Path target = imageRoot.resolve(filename).normalize();
        if (!target.startsWith(imageRoot)) {
            throw new IllegalStateException("图片路径非法");
        }
        try {
            Files.write(target, result.bytes());
        } catch (IOException e) {
            throw new BusinessException(500, "图库图片保存失败：" + e.getMessage());
        }

        BiologyFigureLibrary figure = new BiologyFigureLibrary();
        figure.setName(name);
        figure.setKnowledgePoint(knowledgePoint == null ? "" : knowledgePoint);
        figure.setSemester(semester);
        figure.setImagePath("/api/file/download/" + IMAGE_DIRECTORY + "/" + filename);
        figure.setFigureDesc(figureDesc == null || figureDesc.isBlank() ? prompt : figureDesc);
        figure.setStatus(0);
        figureLibraryMapper.insert(figure);
        log.info("生物图库图片生成成功: name={}, path={}, bytes={}", name, figure.getImagePath(), result.bytes().length);
        return figure;
    }

    @Override
    public List<BiologyFigureLibrary> listAll() {
        return figureLibraryMapper.selectList(
                new LambdaQueryWrapper<BiologyFigureLibrary>().orderByDesc(BiologyFigureLibrary::getId));
    }

    @Override
    public void updateStatus(Long id, int status) {
        if (status != 0 && status != 1) {
            throw new BusinessException(400, "status 只能为 0（待审核）或 1（启用）");
        }
        BiologyFigureLibrary figure = figureLibraryMapper.selectById(id);
        if (figure == null) {
            throw new BusinessException(404, "图库条目不存在");
        }
        figure.setStatus(status);
        figureLibraryMapper.updateById(figure);
    }

    @Override
    public void delete(Long id) {
        BiologyFigureLibrary figure = figureLibraryMapper.selectById(id);
        if (figure == null) {
            throw new BusinessException(404, "图库条目不存在");
        }
        figureLibraryMapper.deleteById(id);
        String prefix = "/api/file/download/";
        if (figure.getImagePath() != null && figure.getImagePath().startsWith(prefix)) {
            Path file = Paths.get(uploadDir).toAbsolutePath().normalize()
                    .resolve(figure.getImagePath().substring(prefix.length())).normalize();
            try {
                Files.deleteIfExists(file);
            } catch (IOException e) {
                log.warn("删除生物图库图片文件失败: path={}, error={}", figure.getImagePath(), e.getMessage());
            }
        }
    }

    private String extensionFor(String mimeType) {
        String normalized = mimeType == null ? "" : mimeType.toLowerCase(Locale.ROOT);
        if (normalized.contains("jpeg") || normalized.contains("jpg")) return ".jpg";
        if (normalized.contains("webp")) return ".webp";
        return ".png";
    }
}
