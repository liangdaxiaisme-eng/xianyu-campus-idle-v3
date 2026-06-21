package com.campus.idle.controller;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.util.*;

@RestController
@RequestMapping("/api/upload")
public class UploadController {

    @Value("${file.upload-dir:./uploads}")
    private String uploadDir;

    @Value("${file.base-url:http://localhost:8080/uploads}")
    private String baseUrl;

    @PostMapping("/image")
    public ResponseEntity<Map<String, Object>> uploadImage(@RequestParam("file") MultipartFile file) {
        return upload(file, "images");
    }

    @PostMapping("/images")
    public ResponseEntity<Map<String, Object>> uploadImages(@RequestParam("files") MultipartFile[] files) {
        if (files.length > 9) {
            return ResponseEntity.badRequest().body(Map.of(
                    "code", 400,
                    "message", "最多上传9张图片"
            ));
        }

        List<String> urls = new ArrayList<>();
        for (MultipartFile file : files) {
            Map<String, Object> result = uploadFile(file, "images");
            if ((int) result.get("code") == 200) {
                @SuppressWarnings("unchecked")
                Map<String, Object> data = (Map<String, Object>) result.get("data");
                if (data != null) {
                    urls.add((String) data.get("url"));
                }
            }
        }

        return ResponseEntity.ok(Map.of(
                "code", 200,
                "message", "上传成功",
                "data", urls
        ));
    }

    @PostMapping("/avatar")
    public ResponseEntity<Map<String, Object>> uploadAvatar(@RequestParam("file") MultipartFile file) {
        return upload(file, "avatars");
    }

    private ResponseEntity<Map<String, Object>> upload(MultipartFile file, String subDir) {
        if (file.isEmpty()) {
            return ResponseEntity.badRequest().body(Map.of(
                    "code", 400,
                    "message", "请选择文件"
            ));
        }

        String contentType = file.getContentType();
        if (contentType == null || !isImageType(contentType)) {
            return ResponseEntity.badRequest().body(Map.of(
                    "code", 400,
                    "message", "只支持 jpg/png/gif/webp 格式"
            ));
        }

        if (file.getSize() > 10 * 1024 * 1024) {
            return ResponseEntity.badRequest().body(Map.of(
                    "code", 400,
                    "message", "文件大小不能超过10MB"
            ));
        }

        Map<String, Object> result = uploadFile(file, subDir);
        return ResponseEntity.ok(result);
    }

    private Map<String, Object> uploadFile(MultipartFile file, String subDir) {
        try {
            String datePath = java.time.LocalDate.now().toString().replace("-", "/");
            Path dirPath = Paths.get(uploadDir, subDir, datePath);
            Files.createDirectories(dirPath);

            String originalName = file.getOriginalFilename();
            String ext = originalName != null && originalName.contains(".")
                    ? originalName.substring(originalName.lastIndexOf("."))
                    : ".jpg";
            String fileName = UUID.randomUUID().toString().replace("-", "") + ext;

            Path filePath = dirPath.resolve(fileName);
            file.transferTo(filePath.toAbsolutePath().toFile());

            String url = baseUrl + "/" + subDir + "/" + datePath + "/" + fileName;

            return Map.of(
                    "code", 200,
                    "message", "上传成功",
                    "data", Map.of("url", url, "fileName", fileName)
            );
        } catch (IOException e) {
            e.printStackTrace();
            return Map.of(
                    "code", 500,
                    "message", "上传失败: " + e.getMessage(),
                    "data", Map.of("url", "", "fileName", "")
            );
        }
    }

    private boolean isImageType(String contentType) {
        return contentType.equals("image/jpeg")
                || contentType.equals("image/png")
                || contentType.equals("image/gif")
                || contentType.equals("image/webp");
    }
}