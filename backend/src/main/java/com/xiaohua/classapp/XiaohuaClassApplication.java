package com.xiaohua.classapp;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * 小桦补习班 后端启动类
 */
@SpringBootApplication
@MapperScan("com.xiaohua.classapp.mapper")
public class XiaohuaClassApplication {

    public static void main(String[] args) {
        SpringApplication.run(XiaohuaClassApplication.class, args);
    }
}
