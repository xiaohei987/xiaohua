package com.xiaohua.classapp.controller;

import com.xiaohua.classapp.common.ApiResponse;
import com.xiaohua.classapp.common.BusinessException;
import com.xiaohua.classapp.entity.BiologyFigureLibrary;
import com.xiaohua.classapp.entity.User;
import com.xiaohua.classapp.service.BiologyFigureLibraryService;
import com.xiaohua.classapp.service.UserService;
import lombok.RequiredArgsConstructor;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;
import java.util.Map;

/**
 * 生物识图题图库管理：生成/查看/审核/删除。
 * 生成后默认待审核（status=0），人工确认图片准确后再启用，启用后才会被生物试卷出题引用。
 */
@RestController
@RequestMapping("/api/admin/biology-figures")
@RequiredArgsConstructor
public class AdminBiologyFigureController {

    private final BiologyFigureLibraryService biologyFigureLibraryService;
    private final UserService userService;

    public record GenerateRequest(String name, String knowledgePoint, String semester,
                                  String prompt, String figureDesc) {}

    @PostMapping("/generate")
    public ApiResponse<BiologyFigureLibrary> generate(@RequestBody GenerateRequest request) {
        checkAdmin();
        BiologyFigureLibrary figure = biologyFigureLibraryService.generate(
                request.name(), request.knowledgePoint(), request.semester(),
                request.prompt(), request.figureDesc());
        return ApiResponse.ok(figure);
    }

    @GetMapping
    public ApiResponse<List<BiologyFigureLibrary>> list() {
        checkAdmin();
        return ApiResponse.ok(biologyFigureLibraryService.listAll());
    }

    @PutMapping("/{id}/status")
    public ApiResponse<Void> updateStatus(@PathVariable Long id, @RequestBody Map<String, Integer> body) {
        checkAdmin();
        Integer status = body.get("status");
        if (status == null) {
            throw new BusinessException(400, "status 不能为空");
        }
        biologyFigureLibraryService.updateStatus(id, status);
        return ApiResponse.ok(null);
    }

    @DeleteMapping("/{id}")
    public ApiResponse<Void> delete(@PathVariable Long id) {
        checkAdmin();
        biologyFigureLibraryService.delete(id);
        return ApiResponse.ok(null);
    }

    private void checkAdmin() {
        Integer userId = Integer.valueOf(
                SecurityContextHolder.getContext().getAuthentication().getPrincipal().toString()
        );
        User user = userService.getById(userId.longValue());
        if (user == null || !"admin".equals(user.getRole())) {
            throw new BusinessException(403, "无权限访问");
        }
    }
}
