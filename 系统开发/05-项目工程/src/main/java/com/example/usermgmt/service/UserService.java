package com.example.usermgmt.service;

import com.example.usermgmt.common.Result;
import com.example.usermgmt.entity.PageResult;
import com.example.usermgmt.entity.UserInfo;
import com.example.usermgmt.entity.UserQuery;

import java.util.List;

/**
 * 用户业务接口
 * 文档 1.5 第 4 步：新增 updateUserInfo 方法
 */
public interface UserService {

    /** 注册 */
    Result<UserInfo> register(UserInfo userInfo);

    /** 登录 */
    Result<UserInfo> login(String username, String password);

    /** 查询全部用户 */
    Result<List<UserInfo>> listUserInfo();

    /** 删除用户（沿用已有 delete 功能风格） */
    Result<Void> deleteUserInfo(String username);

    /**
     * 文档 1.5 第 4 步：修改用户信息
     * 成功返回 Result.ok(null)，失败返回 Result.build(null, ResultCodeEnum.UPDATE_USERINFO_ERROR)
     */
    Result<Void> updateUserInfo(String username, Integer age, String sex, String phone, String email);

    /** 作业 2：新增用户信息 */
    Result<Void> addUserInfo(UserInfo userInfo);

    /** 进阶：分页条件检索 */
    Result<PageResult<UserInfo>> pageUserInfo(UserQuery query);

    /** 进阶：当前登录用户信息 */
    Result<UserInfo> getUserInfo(String username);
}
