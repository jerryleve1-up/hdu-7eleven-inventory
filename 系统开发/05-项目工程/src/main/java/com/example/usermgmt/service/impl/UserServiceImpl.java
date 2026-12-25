package com.example.usermgmt.service.impl;

import com.example.usermgmt.common.Result;
import com.example.usermgmt.common.ResultCodeEnum;
import com.example.usermgmt.entity.PageResult;
import com.example.usermgmt.entity.UserInfo;
import com.example.usermgmt.entity.UserQuery;
import com.example.usermgmt.mapper.UserMapper;
import com.example.usermgmt.service.UserService;
import jakarta.annotation.Resource;
import org.springframework.stereotype.Service;

import java.util.List;
import java.util.regex.Pattern;

/**
 * 用户业务实现：所有业务判断集中在此层，成功 Result.ok / 失败 Result.build
 */
@Service
public class UserServiceImpl implements UserService {

    private static final Pattern PHONE_PATTERN = Pattern.compile("^1[3-9]\\d{9}$");
    private static final Pattern EMAIL_PATTERN = Pattern.compile("^[\\w.-]+@[\\w.-]+\\.\\w+$");

    @Resource
    private UserMapper userMapper;

    @Override
    public Result<UserInfo> register(UserInfo userInfo) {
        if (userInfo == null || isBlank(userInfo.getUsername()) || isBlank(userInfo.getPassword())) {
            return Result.build(null, ResultCodeEnum.PARAM_ERROR, "用户名和密码不能为空");
        }
        String username = userInfo.getUsername().trim();
        if (username.length() < 3 || username.length() > 20) {
            return Result.build(null, ResultCodeEnum.PARAM_ERROR, "用户名长度需为 3~20 位");
        }
        String checkMsg = checkUserInfo(userInfo.getAge(), userInfo.getSex(), userInfo.getPhone(), userInfo.getEmail());
        if (checkMsg != null) {
            return Result.build(null, ResultCodeEnum.PARAM_ERROR, checkMsg);
        }
        try {
            if (userMapper.selectByUsername(username) != null) {
                return Result.build(null, ResultCodeEnum.USER_EXIST);
            }
            userInfo.setUsername(username);
            int rows = userMapper.insertUserInfo(userInfo);
            if (rows != 1) {
                return Result.build(null, ResultCodeEnum.REGISTER_ERROR);
            }
            return Result.ok(userInfo);
        } catch (Exception e) {
            return Result.build(null, ResultCodeEnum.REGISTER_ERROR);
        }
    }

    @Override
    public Result<UserInfo> login(String username, String password) {
        if (isBlank(username) || isBlank(password)) {
            return Result.build(null, ResultCodeEnum.PARAM_ERROR, "用户名和密码不能为空");
        }
        UserInfo userInfo = userMapper.selectByUsernameAndPassword(username.trim(), password);
        if (userInfo == null) {
            return Result.build(null, ResultCodeEnum.LOGIN_ERROR);
        }
        return Result.ok(userInfo);
    }

    @Override
    public Result<List<UserInfo>> listUserInfo() {
        try {
            return Result.ok(userMapper.selectAllUserInfo());
        } catch (Exception e) {
            return Result.build(null, ResultCodeEnum.QUERY_USERINFO_ERROR);
        }
    }

    @Override
    public Result<Void> deleteUserInfo(String username) {
        if (isBlank(username)) {
            return Result.build(null, ResultCodeEnum.PARAM_ERROR, "username 不能为空");
        }
        try {
            if (userMapper.selectByUsername(username) == null) {
                return Result.build(null, ResultCodeEnum.USER_NOT_EXIST);
            }
            if (userMapper.deleteUserInfo(username) != 1) {
                return Result.build(null, ResultCodeEnum.DELETE_USERINFO_ERROR);
            }
            return Result.ok(null);
        } catch (Exception e) {
            return Result.build(null, ResultCodeEnum.DELETE_USERINFO_ERROR);
        }
    }

    /**
     * 文档 1.5 第 4 步：在 UserService 和 UserServiceImpl 中新增 updateUserInfo 方法，
     * 调用 UserMapper 的对应方法，成功时返回 Result.ok(null)，
     * 失败时返回 Result.build(null, ResultCodeEnum 中新增的 UPDATE_USERINFO_ERROR 错误码)
     */
    @Override
    public Result<Void> updateUserInfo(String username, Integer age, String sex, String phone, String email) {
        if (isBlank(username)) {
            return Result.build(null, ResultCodeEnum.PARAM_ERROR, "username 不能为空");
        }
        String checkMsg = checkUserInfo(age, sex, phone, email);
        if (checkMsg != null) {
            return Result.build(null, ResultCodeEnum.PARAM_ERROR, checkMsg);
        }
        try {
            if (userMapper.selectByUsername(username) == null) {
                return Result.build(null, ResultCodeEnum.UPDATE_USERINFO_ERROR);
            }
            userMapper.updateUserInfo(username, age, sex, phone, email);
            return Result.ok(null);
        } catch (Exception e) {
            return Result.build(null, ResultCodeEnum.UPDATE_USERINFO_ERROR);
        }
    }

    /**
     * 作业 2：新增用户信息。与注册共用 insertUserInfo，但失败返回独立的 ADD_USERINFO_ERROR 错误码
     */
    @Override
    public Result<Void> addUserInfo(UserInfo userInfo) {
        if (userInfo == null || isBlank(userInfo.getUsername()) || isBlank(userInfo.getPassword())) {
            return Result.build(null, ResultCodeEnum.PARAM_ERROR, "用户名和密码不能为空");
        }
        String username = userInfo.getUsername().trim();
        if (username.length() < 3 || username.length() > 20) {
            return Result.build(null, ResultCodeEnum.PARAM_ERROR, "用户名长度需为 3~20 位");
        }
        String checkMsg = checkUserInfo(userInfo.getAge(), userInfo.getSex(), userInfo.getPhone(), userInfo.getEmail());
        if (checkMsg != null) {
            return Result.build(null, ResultCodeEnum.PARAM_ERROR, checkMsg);
        }
        try {
            if (userMapper.selectByUsername(username) != null) {
                return Result.build(null, ResultCodeEnum.USER_EXIST);
            }
            userInfo.setUsername(username);
            if (userMapper.insertUserInfo(userInfo) != 1) {
                return Result.build(null, ResultCodeEnum.ADD_USERINFO_ERROR);
            }
            return Result.ok(null);
        } catch (Exception e) {
            return Result.build(null, ResultCodeEnum.ADD_USERINFO_ERROR);
        }
    }

    /** 进阶：分页条件检索 */
    @Override
    public Result<PageResult<UserInfo>> pageUserInfo(UserQuery query) {
        UserQuery q = query == null ? new UserQuery() : query;
        try {
            String keyword = isBlank(q.getKeyword()) ? null : "%" + q.getKeyword().trim() + "%";
            String sex = isBlank(q.getSex()) ? null : q.getSex().trim();
            int total = userMapper.countByCondition(keyword, sex);
            List<UserInfo> list = userMapper.selectByCondition(keyword, sex, q.getOffset(), q.getPageSize());
            return Result.ok(new PageResult<>(total, list, q.getPageNum(), q.getPageSize()));
        } catch (Exception e) {
            return Result.build(null, ResultCodeEnum.QUERY_USERINFO_ERROR);
        }
    }

    /** 进阶：当前登录用户信息 */
    @Override
    public Result<UserInfo> getUserInfo(String username) {
        UserInfo userInfo = userMapper.selectByUsername(username);
        if (userInfo == null) {
            return Result.build(null, ResultCodeEnum.USER_NOT_EXIST);
        }
        return Result.ok(userInfo);
    }

    /** 公共参数校验，返回错误信息；通过则返回 null */
    private String checkUserInfo(Integer age, String sex, String phone, String email) {
        if (age != null && (age < 0 || age > 120)) {
            return "年龄需在 0~120 之间";
        }
        if (!isBlank(sex) && !"男".equals(sex) && !"女".equals(sex)) {
            return "性别只能为「男」或「女」";
        }
        if (!isBlank(phone) && !PHONE_PATTERN.matcher(phone).matches()) {
            return "手机号格式不正确";
        }
        if (!isBlank(email) && !EMAIL_PATTERN.matcher(email).matches()) {
            return "邮箱格式不正确";
        }
        return null;
    }

    private boolean isBlank(String s) {
        return s == null || s.trim().isEmpty();
    }
}
