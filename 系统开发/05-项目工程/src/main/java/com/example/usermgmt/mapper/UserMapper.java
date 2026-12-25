package com.example.usermgmt.mapper;

import com.example.usermgmt.entity.UserInfo;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/**
 * 用户数据访问接口（SQL 统一写在 resources/mapper/UserMapper.xml）
 * 文档 1.5 第 2 步：新增 updateUserInfo 方法，参数包含 username、age、sex、phone、email，不需要返回值
 */
public interface UserMapper {

    /** 查询全部用户 */
    List<UserInfo> selectAllUserInfo();

    /** 按用户名查询（唯一性校验、修改前存在性校验） */
    UserInfo selectByUsername(@Param("username") String username);

    /** 登录校验 */
    UserInfo selectByUsernameAndPassword(@Param("username") String username,
                                         @Param("password") String password);

    /** 注册 / 新增用户（作业 2 复用） */
    int insertUserInfo(UserInfo userInfo);

    /** 已有的删除功能，作为新增 SQL 的风格参照 */
    int deleteUserInfo(@Param("username") String username);

    /** 文档 1.5 第 2 步：仿照 deleteUserInfo 的写法新增的修改方法 */
    void updateUserInfo(@Param("username") String username,
                        @Param("age") Integer age,
                        @Param("sex") String sex,
                        @Param("phone") String phone,
                        @Param("email") String email);

    /** 进阶：按条件分页查询 */
    List<UserInfo> selectByCondition(@Param("keyword") String keyword,
                                     @Param("sex") String sex,
                                     @Param("offset") int offset,
                                     @Param("pageSize") int pageSize);

    /** 进阶：按条件统计总数 */
    int countByCondition(@Param("keyword") String keyword, @Param("sex") String sex);
}
