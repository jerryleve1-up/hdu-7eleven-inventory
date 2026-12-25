package com.example.usermgmt.common;

import com.fasterxml.jackson.annotation.JsonIgnore;

/**
 * 统一响应结果封装：{code, message, data}
 * 沿用第 3 章项目的 Result.ok(data) / Result.build(data, ResultCodeEnum) 风格
 */
public class Result<T> {

    private Integer code;
    private String message;
    private T data;

    public Result() {
    }

    public Result(Integer code, String message, T data) {
        this.code = code;
        this.message = message;
        this.data = data;
    }

    /** 成功：Result.ok(null) */
    public static <T> Result<T> ok(T data) {
        return build(data, ResultCodeEnum.SUCCESS);
    }

    /** 指定结果码：Result.build(null, ResultCodeEnum.UPDATE_USERINFO_ERROR) */
    public static <T> Result<T> build(T data, ResultCodeEnum resultCodeEnum) {
        return new Result<>(resultCodeEnum.getCode(), resultCodeEnum.getMessage(), data);
    }

    /** 指定结果码 + 自定义提示信息（用于参数校验等场景） */
    public static <T> Result<T> build(T data, ResultCodeEnum resultCodeEnum, String message) {
        return new Result<>(resultCodeEnum.getCode(), message, data);
    }

    @JsonIgnore
    public boolean isSuccess() {
        return ResultCodeEnum.SUCCESS.getCode().equals(this.code);
    }

    public Integer getCode() {
        return code;
    }

    public void setCode(Integer code) {
        this.code = code;
    }

    public String getMessage() {
        return message;
    }

    public void setMessage(String message) {
        this.message = message;
    }

    public T getData() {
        return data;
    }

    public void setData(T data) {
        this.data = data;
    }
}
