package com.example.usermgmt.common;

/**
 * 结果码枚举：集中管理所有成功 / 失败码
 * 实验文档 1.5 第 3 步要求新增：UPDATE_USERINFO_ERROR(508, "updateUserInfoError")
 */
public enum ResultCodeEnum {

    SUCCESS(200, "success"),
    FAIL(500, "fail"),
    LOGIN_ERROR(501, "loginError"),
    REGISTER_ERROR(502, "registerError"),
    USER_NOT_EXIST(503, "userNotExist"),
    USER_EXIST(504, "userExist"),
    DELETE_USERINFO_ERROR(505, "deleteUserInfoError"),
    ADD_USERINFO_ERROR(506, "addUserInfoError"),
    PARAM_ERROR(507, "paramError"),
    // ↓ 文档 1.5 第 3 步新增的枚举项
    UPDATE_USERINFO_ERROR(508, "updateUserInfoError"),
    NOT_LOGIN(509, "notLogin"),
    QUERY_USERINFO_ERROR(510, "queryUserInfoError");

    private final Integer code;
    private final String message;

    ResultCodeEnum(Integer code, String message) {
        this.code = code;
        this.message = message;
    }

    public Integer getCode() {
        return code;
    }

    public String getMessage() {
        return message;
    }
}
