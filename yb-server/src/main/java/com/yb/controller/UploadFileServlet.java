package com.yb.controller;

import com.yb.core.Config;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.io.OutputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

/**
 * 上传图片的读取入口：GET /upload/202612/xxx.jpg
 * <p>
 * 图片存在项目外的磁盘目录（yb.upload.dir），不在 war 里，
 * 所以没法交给 Tomcat 的默认静态资源处理，这里自己读文件写回响应。
 * 原来这是 WebConfig 里 addResourceHandlers 干的活。
 */
@WebServlet("/upload/*")
public class UploadFileServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String path = req.getRequestURI();
        String ctx = req.getContextPath();
        if (ctx != null && !ctx.isEmpty() && path.startsWith(ctx)) {
            path = path.substring(ctx.length());
        }
        String relative = path.substring("/upload/".length());
        // 防目录穿越：不允许出现 .. 或绝对路径
        if (relative.isEmpty() || relative.contains("..") || relative.startsWith("/") || relative.contains("\\")) {
            notFound(resp);
            return;
        }
        Path file = Paths.get(Config.uploadDir(), relative.split("/"));
        if (!Files.isRegularFile(file)) {
            notFound(resp);
            return;
        }
        String lower = relative.toLowerCase();
        if (lower.endsWith(".png")) {
            resp.setContentType("image/png");
        } else if (lower.endsWith(".webp")) {
            resp.setContentType("image/webp");
        } else if (lower.endsWith(".jpg") || lower.endsWith(".jpeg")) {
            resp.setContentType("image/jpeg");
        } else {
            resp.setContentType("application/octet-stream");
        }
        resp.setContentLengthLong(Files.size(file));
        resp.setHeader("Cache-Control", "public, max-age=86400");
        try (OutputStream out = resp.getOutputStream()) {
            Files.copy(file, out);
        }
    }

    /**
     * 图片不存在时只回 404 状态与一句纯文本。
     * 不用 sendError：那会触发 web.xml 里给页面准备的错误页，
     * 让浏览器把 HTML 当成图片去解析，控制台报一堆解码错。
     */
    private void notFound(HttpServletResponse resp) throws IOException {
        resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
        resp.setContentType("text/plain;charset=UTF-8");
        resp.getWriter().write("图片不存在");
    }
}
