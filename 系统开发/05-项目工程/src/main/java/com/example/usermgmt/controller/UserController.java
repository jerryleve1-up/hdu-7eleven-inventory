package com.example.usermgmt.controller;

import com.example.usermgmt.common.Result;
import com.example.usermgmt.entity.PageResult;
import com.example.usermgmt.entity.UserInfo;
import com.example.usermgmt.entity.UserQuery;
import com.example.usermgmt.service.UserService;
import jakarta.annotation.Resource;
import jakarta.servlet.http.HttpSession;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

/**
 * 用户接口控制器：只做参数接收与转发，业务判断交给 Service
 */
@RestController
@RequestMapping("/user")
public class UserController {

    @Resource
    private UserService userService;

    @PostMapping("/register")
    public Result<UserInfo> register(
            @RequestParam String username,
            @RequestParam String password,
            @RequestParam(required = false) Integer age,
            @RequestParam(required = false) String sex,
            @RequestParam(required = false) String phone,
            @RequestParam(required = false) String email) {
        UserInfo userInfo = new UserInfo();
        userInfo.setUsername(username);
        userInfo.setPassword(password);
        userInfo.setAge(age);
        userInfo.setSex(sex);
        userInfo.setPhone(phone);
        userInfo.setEmail(email);
        return userService.register(userInfo);
    }

    @PostMapping("/login")
    public Result<UserInfo> login(@RequestParam String username,
                                  @RequestParam String password,
                                  HttpSession session) {
        Result<UserInfo> result = userService.login(username, password);
        if (result.isSuccess()) {
            session.setAttribute("loginUser", result.getData().getUsername());
        }
        return result;
    }

    @PostMapping("/logout")
    public Result<Void> logout(HttpSession session) {
        session.invalidate();
        return Result.ok(null);
    }

    @GetMapping("/list")
    public Result<List<UserInfo>> list() {
        return userService.listUserInfo();
    }

    @PostMapping("/delete")
    public Result<Void> delete(@RequestParam String username) {
        return userService.deleteUserInfo(username);
    }

    /**
     * 文档 1.5 第 5 步：在 UserController 中新增 update 接口，
     * 接收 username、age、sex、phone、email 五个参数，调用 userService.updateUserInfo，返回 Result
     */
    @PostMapping("/update")
    public Result<Void> update(@RequestParam String username,
                               @RequestParam(required = false) Integer age,
                               @RequestParam(required = false) String sex,
                               @RequestParam(required = false) String phone,
                               @RequestParam(required = false) String email) {
        return userService.updateUserInfo(username, age, sex, phone, email);
    }

    /** 作业 2：新增用户信息 */
    @PostMapping("/add")
    public Result<Void> add(@RequestParam String username,
                            @RequestParam String password,
                            @RequestParam(required = false) Integer age,
                            @RequestParam(required = false) String sex,
                            @RequestParam(required = false) String phone,
                            @RequestParam(required = false) String email) {
        UserInfo userInfo = new UserInfo();
        userInfo.setUsername(username);
        userInfo.setPassword(password);
        userInfo.setAge(age);
        userInfo.setSex(sex);
        userInfo.setPhone(phone);
        userInfo.setEmail(email);
        return userService.addUserInfo(userInfo);
    }

    /** 进阶：分页条件检索 */
    @GetMapping("/page")
    public Result<PageResult<UserInfo>> page(
            @RequestParam(required = false, defaultValue = "1") int pageNum,
            @RequestParam(required = false, defaultValue = "5") int pageSize,
            @RequestParam(required = false) String keyword,
            @RequestParam(required = false) String sex) {
        return userService.pageUserInfo(new UserQuery(pageNum, pageSize, keyword, sex));
    }

    /** 进阶：当前登录用户 */
    @GetMapping("/info")
    public Result<UserInfo> info(HttpSession session) {
        Object username = session.getAttribute("loginUser");
        return userService.getUserInfo(username == null ? null : username.toString());
    }
}
