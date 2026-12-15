package com.yb.controller;

import com.yb.common.BizException;
import com.yb.common.R;
import com.yb.common.UserContext;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.LinkedHashMap;
import java.util.Map;
import java.util.Set;
import java.util.UUID;

/**
 * 图片上传：定制单参考图、心愿配图都用它
 */
@RestController
@RequestMapping("/api/upload")
public class UploadController {

    private static final Set<String> ALLOWED = Set.of("jpg", "jpeg", "png", "webp");
    private static final DateTimeFormatter MONTH = DateTimeFormatter.ofPattern("yyyyMM");

    @Value("${yb.upload.dir:D:/yb/uploads}")
    private String uploadDir;

    @PostMapping
    public R<Map<String, String>> upload(@RequestParam("file") MultipartFile file) {
        UserContext.requireUserId();
        if (file == null || file.isEmpty()) {
            throw new BizException("没选到图片，重新选一张");
        }
        String origin = file.getOriginalFilename();
        String ext = StringUtils.getFilenameExtension(origin);
        ext = ext == null ? "" : ext.toLowerCase();
        if (!ALLOWED.contains(ext)) {
            throw new BizException("只收 jpg、png、webp 三种图，其它格式先转一下");
        }
        if (file.getSize() > 5L * 1024 * 1024) {
            throw new BizException("图片别超过 5MB，压一下再传");
        }
        try {
            String sub = LocalDate.now().format(MONTH);
            Path folder = Paths.get(uploadDir, sub);
            Files.createDirectories(folder);
            String name = UUID.randomUUID().toString().replace("-", "") + "." + ext;
            file.transferTo(folder.resolve(name).toFile());
            Map<String, String> out = new LinkedHashMap<>();
            out.put("url", "/upload/" + sub + "/" + name);
            return R.ok(out);
        } catch (IOException e) {
            throw new BizException("图片存不下来，检查一下上传目录的权限");
        }
    }
}
