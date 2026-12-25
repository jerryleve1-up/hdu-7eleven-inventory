# 用户管理信息系统（第 4 章 Vibe Coding 课程项目）

按实验文档《第 4 章 Vibe Coding》完成的完整可运行项目，包含两个阶段：

- **系统设计阶段**：`../docs/系统设计说明书.md`（完整设计说明）与 `../docs/系统设计说明书.html`（可视化版，双击即可打开）
- **系统开发阶段**：基础功能（对应文档 1.5 六步）+ 进阶开发（作业 1~3 与工程化补充）

## 快速开始

```bash
# 本机已备好 Maven 便携版；若系统已装 Maven，直接用 mvn 即可
cd user-management-system
../tools/apache-maven-3.9.11/bin/mvn clean package -DskipTests
java -jar target/user-management-system-1.0.0.jar
```

浏览器打开 `http://localhost:8080/`，演示账号 **admin / 123456**（登录页已预填）。

> 数据库为 H2 内存库（MODE=MySQL），启动时自动执行 `schema.sql` 建表并插入 6 条种子数据，**无需安装 MySQL**，重启后数据回到初始状态，便于反复验收。切换到 MySQL 只需修改 `application.yml` 的 datasource 并执行 `schema.sql`。

## 技术栈

| 项 | 版本/技术 |
|---|---|
| 语言/编译 | JDK 25 运行，`--release 17` 编译 |
| 框架 | Spring Boot 3.5.16（内嵌 Tomcat） |
| 持久层 | MyBatis 3.0.5 + `UserMapper.xml` |
| 数据库 | H2 2.3.232（MODE=MySQL） |
| 前端 | 原生 HTML5 + CSS3 + ES6 Fetch，无构建链 |
| 构建 | Maven 3.9.11 |

## 目录结构

```
src/main/java/com/example/usermgmt/
├── UserManagementApplication.java        启动类
├── common/Result.java                    统一响应 {code,message,data}
├── common/ResultCodeEnum.java            结果码（含 508 UPDATE_USERINFO_ERROR）
├── entity/UserInfo.java                  POJO
├── entity/UserQuery.java                 分页查询入参（进阶）
├── entity/PageResult.java                分页出参（进阶）
├── mapper/UserMapper.java                Mapper 接口
├── service/UserService.java              业务接口
├── service/impl/UserServiceImpl.java     业务实现
├── controller/UserController.java        REST 接口
├── config/WebConfig.java                 拦截器注册（进阶）
├── interceptor/LoginInterceptor.java     登录态校验（进阶）
└── exception/GlobalExceptionHandler.java 统一异常（进阶）
src/main/resources/
├── application.yml / schema.sql / data.sql
├── mapper/UserMapper.xml                 全部 SQL（#{} 预编译）
└── static/                               登录/注册/用户管理三页 + css + js
```

## 与实验文档的对应关系

| 文档要求 | 落地位置 |
|---|---|
| 1.5 第 2 步：仿照 deleteUserInfo 新增 updateUserInfo SQL 与 Mapper 方法 | `UserMapper.xml` `<update id="updateUserInfo">`、`UserMapper.java` |
| 1.5 第 3 步：新增 `UPDATE_USERINFO_ERROR(508, "updateUserInfoError")` | `ResultCodeEnum.java` |
| 1.5 第 4 步：Service 新增 updateUserInfo，成功 `Result.ok(null)`，失败返回 508 | `UserServiceImpl.updateUserInfo` |
| 1.5 第 5 步：Controller 新增 update 接口，接收五个参数返回 Result | `UserController.update` |
| 1.5 第 6 步：验收 | 下方「验收记录」 |
| 作业 1：修改用户信息前端 | `user.html` 修改按钮 + `user.js` `openForm('edit')` 回填与提交 |
| 作业 2：新增用户信息 | `/user/add` + `ADD_USERINFO_ERROR(506)` + `openForm('add')` |
| 作业 3：注册/登录/用户管理页面美化 | `index.html` / `register.html` / `user.html` / `css/common.css` |
| 1.6 协作技巧：小步迭代、风格一致、不盲目信任 | 设计说明书第 8 节分步路线；每步均可独立验收 |

**额外进阶能力**：分页 + 关键字/性别检索、参数校验、登录态拦截（509）、统一异常处理、统计卡片、Toast、共用表单弹窗、删除确认。

## 接口速查

统一响应：`{ "code": 200, "message": "success", "data": ... }`；除登录/注册外均需登录态。

| 方法 | 路径 | 说明 |
|---|---|---|
| POST | `/user/register` | 注册 |
| POST | `/user/login` | 登录（写 session） |
| POST | `/user/logout` | 退出 |
| GET | `/user/info` | 当前登录用户 |
| GET | `/user/list` | 全部用户 |
| GET | `/user/page?pageNum=1&pageSize=5&keyword=&sex=` | 分页条件检索 |
| POST | `/user/add` | 新增用户 |
| POST | `/user/update` | 修改用户信息（username,age,sex,phone,email） |
| POST | `/user/delete` | 删除用户 |

前端以 `application/x-www-form-urlencoded` 提交，与 Controller 的 `@RequestParam` 对应。
主要错误码：200 成功 / 501 登录失败 / 502 注册失败 / 503 用户不存在 / 504 用户名已存在 / 505 删除失败 / 506 新增失败 / 507 参数错误 / **508 修改失败** / 509 未登录 / 510 查询失败。

## 验收记录（已实测通过）

- **构建**：`mvn clean package` 成功，生成 26 MB 可执行 jar；JDK 25 + Spring Boot 3.5.16 启动正常（约 2 秒）。
- **接口**（Python + curl 逐条验证）：未登录 509、登录 200、`/user/info` 200、分页 6 条 / 2 页、关键字 `zhang` 命中 1 条、性别「女」命中 2 条、新增 200、重名 504、修改 200 且数据确实变更、修改不存在用户 508、缺参数 507、手机号格式 507、删除 200、退出后再访问 509；响应体不含 password 字段。
- **页面**（Edge headless 实际渲染 + 交互流程）：登录页/注册页/用户管理页样式正常；修改按钮正确回填（username 禁用、密码字段隐藏）；新增表单为空且密码可见；新增提交后统计 6→7、搜索命中 1 行、删除确认后回到 6 并显示空状态。
- 截图见 `../docs/验收截图/`。

## 注意事项

- 教学演示中密码为明文存储；生产环境应加密（如 BCrypt）并使用参数化的数据库连接配置。
- 所有 SQL 使用 `#{}` 占位符；模糊检索的 `%keyword%` 在 Java 侧拼接后以参数传入，避免 SQL 注入。
- 修改接口按文档约束**不涉及密码与用户名变更**，username 在修改弹窗中禁用。
- 遵循文档 1.6.2 红线：不一次性生成整个系统、保持既有代码风格、不提交未经审查的代码；本项目按设计说明书第 8 节的分步路线逐步实现与验收。
