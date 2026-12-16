package com.yb.controller;

import com.yb.common.BizException;
import com.yb.common.UserContext;
import com.yb.core.BaseServlet;
import com.yb.core.Config;
import com.yb.service.ServiceFactory;
import jakarta.servlet.annotation.MultipartConfig;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.Part;

import java.io.IOException;
import java.io.InputStream;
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
 * 图片上传：POST /api/upload（multipart，字段名 file）
 * <p>
 * 原来用 Spring 的 MultipartFile，现在用 Servlet 自带的 Part，
 * 所以类上要加 @MultipartConfig 才会解析 multipart 请求。
 */
@WebServlet("/api/upload")
@MultipartConfig(maxFileSize = 5L * 1024 * 1024, maxRequestSize = 6L * 1024 * 1024)
public class UploadServlet extends BaseServlet {

    private static final Set<String> ALLOWED = Set.of("jpg", "jpeg", "png", "webp");
    private static final DateTimeFormatter MONTH = DateTimeFormatter.ofPattern("yyyyMM");

    @Override
    protected void service(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        execute(resp, () -> {
            UserContext.requireUserId();
            Part part;
            try {
                part = req.getPart("file");
            } catch (Exception e) {
                throw new BizException("没选到图片，重新选一张");
            }
            if (part == null || part.getSize() <= 0) {
                throw new BizException("没选到图片，重新选一张");
            }
            String origin = part.getSubmittedFileName();
            String ext = "";
            if (origin != null && origin.lastIndexOf('.') >= 0) {
                ext = origin.substring(origin.lastIndexOf('.') + 1).toLowerCase();
            }
            if (!ALLOWED.contains(ext)) {
                throw new BizException("只收 jpg、png、webp 三种图，其它格式先转一下");
            }

            String sub = LocalDate.now().format(MONTH);
            Path folder = Paths.get(Config.uploadDir(), sub);
            Files.createDirectories(folder);
            String name = UUID.randomUUID().toString().replace("-", "") + "." + ext;
            try (InputStream in = part.getInputStream()) {
                Files.copy(in, folder.resolve(name));
            }

            Map<String, String> out = new LinkedHashMap<>();
            out.put("url", "/upload/" + sub + "/" + name);
            return out;
        });
    }
}
