package com.yb;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
@MapperScan("com.yb.mapper")
public class YbApplication {

    public static void main(String[] args) {
        SpringApplication.run(YbApplication.class, args);
        System.out.println("彼雅妆造后端已启动：http://localhost:8081");
    }
}
