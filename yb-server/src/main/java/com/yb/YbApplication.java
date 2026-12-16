package com.yb;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.builder.SpringApplicationBuilder;
import org.springframework.boot.web.servlet.support.SpringBootServletInitializer;

/**
 * 启动类，两种跑法都支持：
 * <p>
 * 1. 内嵌 Tomcat：直接运行 main 方法，端口取 application.yml 的 server.port（8081）
 * 2. 外部 Tomcat 10.1：打成 war 包放进 webapps（或 IDEA 里配 Tomcat 服务器部署），
 *    由下方 configure 方法把应用注册进外部容器
 */
@SpringBootApplication
@MapperScan("com.yb.dao")
public class YbApplication extends SpringBootServletInitializer {

    public static void main(String[] args) {
        SpringApplication.run(YbApplication.class, args);
        System.out.println("彼雅妆造后端已启动：http://localhost:8081");
    }

    /** 打成 war 部署到外部 Tomcat 时，容器通过这个方法加载应用 */
    @Override
    protected SpringApplicationBuilder configure(SpringApplicationBuilder builder) {
        return builder.sources(YbApplication.class);
    }
}
