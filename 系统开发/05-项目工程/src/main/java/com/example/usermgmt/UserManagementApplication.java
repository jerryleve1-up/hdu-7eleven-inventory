package com.example.usermgmt;

import org.mybatis.spring.annotation.MapperScan;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

/**
 * 用户管理信息系统启动类
 * 对应实验文档 1.5 第 1 步：在 WorkBuddy 中打开目标项目
 */
@SpringBootApplication
@MapperScan("com.example.usermgmt.mapper")
public class UserManagementApplication {
    public static void main(String[] args) {
        SpringApplication.run(UserManagementApplication.class, args);
    }
}
