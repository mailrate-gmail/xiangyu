# 技术实现文档

## 一、文档目的

本文档用于说明“班级日志与电子相册管理系统”的技术实现方案，重点解释系统架构中的技术术语、运行环境搭建过程、后端与前端模块化设计、系统组件划分、权限认证实现方式以及后续编码规范。

本文档面向开发人员、部署人员和项目评审人员，可作为系统编码、联调、部署和维护的技术依据。

---

## 二、总体技术架构

本系统采用前后端分离架构，后端使用 Spring Boot 开发 RESTful API，前端使用 Vue 3 构建单页面应用，数据库使用 MySQL 存储业务数据。

```text
浏览器用户
   |
   | HTTP / JSON
   v
Vue 前端应用
   |
   | Axios 请求 RESTful API
   v
Spring Boot 后端服务
   |
   | JDBC / SQL
   v
MySQL 数据库
```

当前项目目录结构如下：

```text
xiangyu
├── backend/   后端 Spring Boot 服务
├── frontend/  前端 Vue 应用
└── docs/      系统设计、数据库、接口、权限和技术实现文档
```

---

## 三、技术术语解释

### 1. 前后端分离

前后端分离是指前端页面和后端业务服务分开开发、分开部署。前端负责页面展示和用户交互，后端负责业务逻辑、权限校验和数据库操作。

在本系统中：

- 前端目录：`frontend/`
- 后端目录：`backend/`
- 前后端通信方式：HTTP + JSON
- 前端请求工具：Axios
- 后端接口风格：RESTful API

### 2. RESTful API

RESTful API 是一种接口设计风格，通常使用 HTTP 方法表达操作类型。

| HTTP 方法 | 含义 | 示例 |
|---|---|---|
| GET | 查询数据 | `GET /api/logs` |
| POST | 新增数据 | `POST /api/logs` |
| PUT | 修改数据 | `PUT /api/logs/{id}` |
| DELETE | 删除数据 | `DELETE /api/logs/{id}` |

### 3. Spring Boot

Spring Boot 是 Java 企业级开发框架，用于快速构建后端 Web 服务。它封装了大量常用配置，使开发人员可以更快搭建接口、连接数据库、处理安全认证和异常。

本系统中 Spring Boot 主要承担：

- 提供后端 API；
- 处理登录认证；
- 进行权限控制；
- 执行业务逻辑；
- 访问 MySQL 数据库；
- 返回统一 JSON 数据。

### 4. Spring Security

Spring Security 是 Spring 生态中的安全框架，用于实现登录认证、接口访问控制和角色权限校验。

本系统使用 Spring Security 实现：

- 登录用户认证；
- JWT Token 校验；
- 未登录请求拦截；
- 基于角色的访问控制。

### 5. JWT

JWT 全称 JSON Web Token，是一种常见的登录凭证机制。

登录成功后，后端生成 Token 返回给前端。前端将 Token 保存到浏览器本地存储中，之后每次请求接口时都在请求头中携带：

```http
Authorization: Bearer <token>
```

后端通过 Token 判断用户身份和角色。

### 6. RBAC 权限模型

RBAC 全称 Role-Based Access Control，即基于角色的访问控制。

本系统中的角色包括：

- `STUDENT`：班级成员；
- `ADMIN`：班级管理员；
- `TEACHER`：班主任。

权限判断过程：

```text
用户登录
   |
查询用户角色
   |
生成 JWT Token
   |
请求接口时携带 Token
   |
后端解析 Token 和用户角色
   |
判断是否允许访问接口
```

### 7. MVVM

MVVM 是前端常用设计模式，全称为 Model-View-ViewModel。

在 Vue 中：

- Model：接口返回的数据，例如日志、用户、相册；
- View：页面模板，例如登录页、日志列表页；
- ViewModel：Vue 组件中的响应式数据和方法。

本系统前端使用 Vue 的响应式机制实现 MVVM。

### 8. Vue

Vue 是前端 JavaScript 框架，用于构建页面和组件。本系统使用 Vue 3 开发前端页面。

当前前端已经实现：

- 登录页；
- 日志列表页；
- 日志发布表单；
- 路由拦截；
- Axios 请求封装。

### 9. Vite

Vite 是现代前端构建工具，用于启动开发服务器和打包前端项目。

常用命令：

```bash
npm run dev
npm run build
```

### 10. Axios

Axios 是前端 HTTP 请求库。本系统通过 Axios 调用后端接口。

项目中的封装文件：

```text
frontend/src/api.js
```

它负责：

- 设置基础请求路径；
- 自动添加 JWT Token；
- 统一处理接口错误。

### 11. MySQL

MySQL 是关系型数据库，用于保存用户、角色、班级、日志、相册、照片、评论、点赞、通知和月度回顾等数据。

本系统数据库名称：

```text
class_memory
```

### 12. JDBC

JDBC 是 Java 访问数据库的标准技术。本系统当前使用 Spring JDBC 执行 SQL 操作，优点是结构简单、便于初期快速开发。

后续如业务复杂度提升，可扩展为 MyBatis 或 MyBatis-Plus。

### 13. Maven

Maven 是 Java 项目构建工具，负责依赖管理、编译、测试和打包。

后端构建命令：

```bash
mvn package
```

### 14. Git

Git 是版本管理工具，用于管理代码变更。本项目代码托管在 GitHub。

仓库地址：

```text
https://github.com/mailrate-gmail/xiangyu
```

---

## 四、运行环境要求

### 1. 操作系统

推荐环境：

```text
Ubuntu 24.04 LTS
```

### 2. 后端环境

| 环境 | 版本建议 | 说明 |
|---|---|---|
| JDK | 17 | Spring Boot 3 推荐使用 Java 17+ |
| Maven | 3.8+ | Java 项目构建工具 |
| MySQL | 8.0+ | 业务数据库 |

### 3. 前端环境

| 环境 | 版本建议 | 说明 |
|---|---|---|
| Node.js | 18+ | 前端运行环境 |
| npm | 9+ | 前端依赖管理工具 |

### 4. 端口规划

| 服务 | 默认端口 | 说明 |
|---|---:|---|
| 后端服务 | 18080 | Spring Boot API 服务 |
| 前端服务 | 5173 | Vite 开发服务器 |
| MySQL | 3306 | 仅监听 127.0.0.1 |

说明：本项目后端默认端口使用 `18080`，是为了避免与服务器上已有的 `8080` 服务冲突。

---

## 五、运行环境搭建过程

### 1. 安装 JDK 17 和 Maven

Ubuntu 环境执行：

```bash
sudo apt-get update
sudo apt-get install -y openjdk-17-jdk maven
```

验证安装结果：

```bash
java -version
mvn -version
```

### 2. 安装 MySQL 8.0

```bash
sudo apt-get update
sudo apt-get install -y mysql-server
sudo systemctl enable --now mysql
```

验证 MySQL 状态：

```bash
systemctl status mysql
mysql --version
```

### 3. 限制 MySQL 只能本机访问

检查 MySQL 监听地址：

```bash
sudo ss -ltnp | grep 3306
```

应显示类似：

```text
127.0.0.1:3306
```

检查配置：

```bash
sudo grep -R "bind-address" /etc/mysql/mysql.conf.d
```

应包含：

```ini
bind-address = 127.0.0.1
```

这表示 MySQL 只能通过本机访问，不能通过公网 IP 访问。

### 4. 创建数据库用户

当前项目使用的数据库用户：

```text
用户名：sch
密码：xiangyu
```

创建命令：

```bash
sudo mysql -e "CREATE USER IF NOT EXISTS 'sch'@'localhost' IDENTIFIED BY 'xiangyu'; CREATE USER IF NOT EXISTS 'sch'@'127.0.0.1' IDENTIFIED BY 'xiangyu'; FLUSH PRIVILEGES;"
```

说明：只创建 `localhost` 和 `127.0.0.1` 用户，不创建 `'sch'@'%'`，避免公网远程访问数据库。

### 5. 初始化数据库表

在项目根目录执行：

```bash
sudo mysql < docs/database.sql
```

该脚本会创建：

- `class_memory` 数据库；
- 用户表；
- 角色表；
- 权限表；
- 班级表；
- 日志表；
- 相册表；
- 照片表；
- 评论表；
- 点赞表；
- 通知表；
- 月度回顾表；
- 操作日志表。

### 6. 初始化开发测试数据

```bash
sudo mysql < docs/dev-seed.sql
```

默认测试账号如下，密码均为 `xiangyu`：

| 用户名 | 角色 | 说明 |
|---|---|---|
| admin | ADMIN | 班级管理员 |
| student | STUDENT | 班级成员 |
| teacher | TEACHER | 班主任 |

### 7. 初始化演示数据

如果需要在页面中展示更完整的业务效果，可继续导入演示数据：

```bash
sudo mysql < docs/demo-data.sql
```

`demo-data.sql` 会写入一组具有关联关系的演示数据，包括：

- 2 个班级，用于演示班级数据隔离；
- 多个学生、班级管理员、班主任账号；
- 用户与角色关联关系；
- 班级日志与日志作者、审核人关联；
- 相册与照片关联；
- 照片与上传人、审核人、所属相册关联；
- 通知与发布班主任关联；
- 评论与被评论对象关联；
- 点赞与被点赞对象关联；
- 月度回顾与班级、创建人关联；
- 操作日志与操作用户关联。

该脚本使用固定 ID 和 `ON DUPLICATE KEY UPDATE`，可重复执行，不会重复生成多份相同演示数据。

### 8. 授权数据库用户

```bash
sudo mysql -e "GRANT ALL PRIVILEGES ON class_memory.* TO 'sch'@'localhost'; GRANT ALL PRIVILEGES ON class_memory.* TO 'sch'@'127.0.0.1'; FLUSH PRIVILEGES;"
```

### 9. 启动后端服务

进入后端目录：

```bash
cd backend
```

启动：

```bash
DB_PASSWORD=xiangyu \
JWT_SECRET=please-change-this-secret-to-at-least-32-chars \
mvn spring-boot:run
```

健康检查：

```bash
curl http://127.0.0.1:18080/api/health
```

正常返回示例：

```json
{
  "code": 200,
  "message": "success",
  "data": {
    "status": "UP"
  }
}
```

### 10. 启动前端服务

进入前端目录：

```bash
cd frontend
```

安装依赖：

```bash
npm install
```

启动开发服务器：

```bash
npm run dev
```

访问地址：

```text
http://127.0.0.1:5173
```

### 11. 构建验证

后端构建：

```bash
cd backend
mvn -DskipTests package
```

前端构建：

```bash
cd frontend
npm run build
```

生产依赖安全检查：

```bash
npm audit --omit=dev
```

---

## 六、后端模块化设计

后端采用分层架构和按业务模块分包的方式组织代码。

当前后端目录：

```text
backend/src/main/java/com/classmemory
├── ClassMemoryApplication.java  启动类
├── auth/                        登录认证模块
├── common/                      通用响应、异常、健康检查
├── config/                      系统配置
├── log/                         班级日志模块
├── security/                    JWT、安全上下文、登录用户信息
└── user/                        用户模块
```

### 1. Controller 控制层

职责：

- 接收前端请求；
- 校验请求参数；
- 调用 Service；
- 返回统一结果。

示例：

```text
ClassLogController
AuthController
UserController
```

### 2. Service 业务层

职责：

- 处理业务规则；
- 判断用户权限；
- 校验数据范围；
- 调用 Repository 执行数据操作。

示例：

```text
ClassLogService
```

### 3. Repository 数据访问层

职责：

- 封装 SQL；
- 查询数据库；
- 新增、修改、删除数据。

示例：

```text
ClassLogRepository
UserRepository
```

### 4. DTO 请求与响应对象

DTO 用于接口数据传输，避免直接暴露数据库表结构。

示例：

```text
LoginRequest
LoginResponse
ClassLogDTO
LogCreateRequest
LogUpdateRequest
```

### 5. Common 通用模块

通用模块包含系统级工具与基础对象：

| 文件 | 作用 |
|---|---|
| `Result` | 统一接口返回结构 |
| `PageResult` | 分页返回结构 |
| `BusinessException` | 业务异常 |
| `ForbiddenException` | 权限异常 |
| `GlobalExceptionHandler` | 全局异常处理 |
| `HealthController` | 健康检查接口 |

---

## 七、前端模块化设计

当前前端目录：

```text
frontend/src
├── App.vue              根组件
├── api.js               Axios 请求封装
├── main.js              前端入口与路由配置
├── style.css            全局样式
└── views/
    ├── LoginView.vue    登录页面
    └── LogsView.vue     日志页面
```

### 1. 页面组件

页面组件放在：

```text
frontend/src/views/
```

目前包括：

- `LoginView.vue`：用户登录；
- `LogsView.vue`：日志列表和日志发布。

### 2. 请求封装

接口请求统一放在：

```text
frontend/src/api.js
```

功能包括：

- 设置 `/api` 基础路径；
- 自动读取本地 Token；
- 自动添加 `Authorization` 请求头；
- 统一处理接口错误。

### 3. 路由控制

路由在 `main.js` 中配置。

当前路由：

| 路径 | 页面 | 说明 |
|---|---|---|
| `/login` | 登录页 | 未登录访问 |
| `/logs` | 日志页 | 需要登录 |
| `/` | 重定向 | 默认跳转到日志页 |

路由守卫逻辑：

```text
访问页面
   |
判断是否有 token
   |
没有 token 且不是登录页
   |
跳转到 /login
```

---

## 八、系统组件说明

### 1. 登录认证组件

涉及文件：

```text
backend/src/main/java/com/classmemory/auth/
backend/src/main/java/com/classmemory/security/
```

主要流程：

```text
用户提交用户名和密码
   |
AuthController 接收请求
   |
Spring Security 校验用户名密码
   |
UserRepository 查询用户和角色
   |
JwtService 生成 Token
   |
前端保存 Token
```

### 2. JWT 过滤器组件

涉及文件：

```text
JwtAuthenticationFilter.java
```

作用：

- 从请求头读取 Token；
- 校验 Token 是否有效；
- 根据 Token 中的用户名加载用户；
- 将用户身份写入 Spring Security 上下文。

### 3. 权限判断组件

涉及文件：

```text
SecurityConfig.java
SecurityUtils.java
```

`SecurityConfig` 负责全局安全配置，例如哪些接口公开、哪些接口必须登录。

`SecurityUtils` 用于业务代码中读取当前登录用户，并判断用户是否具有某个角色。

### 4. 日志业务组件

涉及文件：

```text
backend/src/main/java/com/classmemory/log/
```

当前已实现：

- 日志分页查询；
- 日志详情；
- 新增日志；
- 编辑日志；
- 提交审核；
- 管理员审核；
- 日志置顶；
- 日志删除。

### 5. 数据库组件

涉及文件：

```text
docs/database.sql
docs/dev-seed.sql
docs/demo-data.sql
```

`database.sql` 用于创建完整数据库结构。

`dev-seed.sql` 用于创建基础开发测试账号。

`demo-data.sql` 用于创建完整演示数据，覆盖班级、用户、日志、相册、照片、评论、点赞、通知、月度回顾和操作日志等关联业务场景。

---

## 九、权限实现说明

### 1. 登录认证实现

用户登录接口：

```text
POST /api/auth/login
```

请求参数：

```json
{
  "username": "admin",
  "password": "xiangyu"
}
```

登录成功后返回：

```json
{
  "code": 200,
  "message": "success",
  "data": {
    "token": "jwt-token",
    "userId": 1,
    "username": "admin",
    "realName": "班级管理员",
    "classId": 1,
    "roles": ["ADMIN"]
  }
}
```

### 2. 前端 Token 保存

前端登录成功后，将 Token 保存到浏览器：

```javascript
localStorage.setItem('token', res.data.token)
```

之后 Axios 每次请求都会自动携带：

```http
Authorization: Bearer <token>
```

### 3. 后端 Token 校验

后端通过 `JwtAuthenticationFilter` 校验 Token。

如果 Token 有效：

- 查询用户信息；
- 获取用户角色；
- 写入 Spring Security 上下文。

如果 Token 无效：

- 清理认证上下文；
- 后续访问受保护接口时返回未授权。

### 4. 接口访问控制

当前全局规则：

| 接口 | 是否公开 |
|---|---|
| `POST /api/auth/login` | 公开 |
| `GET /api/health` | 公开 |
| 其他接口 | 必须登录 |

后续可在 Controller 或 Service 中继续细化角色权限，例如：

```java
if (!SecurityUtils.hasRole("ADMIN")) {
    throw new ForbiddenException("只有班级管理员可以审核日志");
}
```

### 5. 业务权限控制

以日志模块为例：

| 操作 | 权限规则 |
|---|---|
| 查看已通过日志 | 所有登录用户 |
| 查看待审核日志 | 管理员、班主任、作者本人 |
| 新增日志 | 班级成员、班级管理员 |
| 编辑日志 | 作者本人、班级管理员 |
| 提交审核 | 作者本人、班级管理员 |
| 审核日志 | 班级管理员 |
| 置顶日志 | 班级管理员、班主任 |
| 删除日志 | 作者本人、班级管理员、班主任 |

### 6. 数据范围控制

系统按照 `class_id` 进行班级数据隔离。

也就是说：

- 用户只能访问自己班级的数据；
- 管理员只能管理本班数据；
- 班主任只能查看或管理自己负责班级的数据；
- 禁止跨班级访问日志、照片、相册、通知等数据。

当前日志模块中已经实现同班级校验：

```text
当前用户 class_id == 日志 class_id
```

不满足时返回无权访问。

---

## 十、规范化与模块化编码要求

### 1. 统一接口返回格式

所有后端接口统一返回：

```json
{
  "code": 200,
  "message": "success",
  "data": {}
}
```

禁止各接口自行定义不同格式，便于前端统一处理。

### 2. 统一异常处理

业务异常统一抛出：

```java
throw new BusinessException("错误信息");
```

权限异常统一抛出：

```java
throw new ForbiddenException("无权访问该资源");
```

最终由 `GlobalExceptionHandler` 统一转换为 JSON 响应。

### 3. 分层职责明确

禁止在 Controller 中直接写复杂 SQL 或复杂业务判断。

推荐职责划分：

```text
Controller：接收请求、返回响应
Service：业务逻辑、权限校验、事务控制
Repository：数据库访问
DTO：接口数据传输
```

### 4. 命名规范

后端命名建议：

| 类型 | 命名示例 |
|---|---|
| Controller | `ClassLogController` |
| Service | `ClassLogService` |
| Repository | `ClassLogRepository` |
| 请求对象 | `LogCreateRequest` |
| 响应对象 | `ClassLogDTO` |
| 异常类 | `BusinessException` |

前端命名建议：

| 类型 | 命名示例 |
|---|---|
| 页面组件 | `LoginView.vue` |
| 通用组件 | `UploadImage.vue` |
| API 文件 | `api.js` 或 `logApi.js` |
| 样式类名 | 使用语义化英文命名 |

### 5. 配置规范

数据库密码、JWT 密钥等敏感配置不应写死在代码中，应通过环境变量传入。

示例：

```bash
DB_PASSWORD=xiangyu \
JWT_SECRET=please-change-this-secret-to-at-least-32-chars \
mvn spring-boot:run
```

### 6. SQL 规范

- 表名使用小写加下划线；
- 主键统一使用 `id`；
- 创建时间字段统一为 `create_time`；
- 更新时间字段统一为 `update_time`；
- 逻辑删除字段统一为 `deleted`；
- 高频查询字段建立索引；
- 删除业务数据优先使用逻辑删除。

### 7. Git 提交规范

建议提交信息使用简短英文描述，例如：

```text
Add class log audit API
Implement album upload page
Fix JWT authentication filter
```

一次提交只做一类修改，避免把多个不相关功能混在一起。

---

## 十一、当前已实现功能

### 1. 后端已实现

- Spring Boot 项目骨架；
- MySQL 数据库连接；
- JWT 登录认证；
- Spring Security 安全过滤；
- 统一返回结构；
- 全局异常处理；
- 当前用户查询接口；
- 班级日志模块初版。

### 2. 前端已实现

- Vue 项目骨架；
- 登录页面；
- 日志页面；
- 日志提交表单；
- Axios 请求封装；
- 路由守卫。

### 3. 已验证接口

- `GET /api/health`
- `POST /api/auth/login`
- `GET /api/users/me`
- `GET /api/logs`

---

## 十二、后续实现建议

建议后续按照以下顺序继续开发：

1. 完善用户管理模块；
2. 完善班级管理模块；
3. 实现相册模块；
4. 实现照片上传与审核；
5. 实现评论模块；
6. 实现点赞模块；
7. 实现通知与表扬模块；
8. 实现时间轴聚合接口；
9. 实现月度回顾模块；
10. 完善前端页面与交互体验；
11. 增加单元测试和接口测试；
12. 增加部署脚本和生产环境配置。

---

## 十三、常见问题

### 1. 为什么后端默认端口不是 8080？

因为当前服务器上 `8080` 已被其他服务占用，所以本项目默认使用 `18080`。

### 2. 为什么数据库密码不写在配置文件里？

数据库密码属于敏感信息，不建议提交到公开仓库。因此后端通过环境变量 `DB_PASSWORD` 读取。

### 3. 为什么 MySQL 只允许 127.0.0.1 访问？

为了降低数据库暴露风险。后端服务和数据库部署在同一台服务器时，只允许本机访问即可，不需要开放公网数据库端口。

### 4. 当前是否已经可以继续编码？

可以。当前项目已经具备基础工程结构、数据库脚本、认证流程和日志模块初版，可以在此基础上继续实现相册、照片、评论、点赞、通知和时间轴等模块。
