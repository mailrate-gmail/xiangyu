# 班级日志与电子相册管理系统设计文档



## 项目代码结构

```text
xiangyu
├── backend/   Spring Boot 后端服务
├── frontend/  Vue 前端应用
└── docs/      需求、数据库、接口和权限文档
```

## 本地开发快速启动

### 1. 初始化数据库

```bash
sudo mysql < docs/database.sql
sudo mysql < docs/dev-seed.sql
sudo mysql < docs/demo-data.sql
sudo mysql -e "GRANT ALL PRIVILEGES ON class_memory.* TO 'sch'@'localhost'; GRANT ALL PRIVILEGES ON class_memory.* TO 'sch'@'127.0.0.1'; FLUSH PRIVILEGES;"
```

开发测试账号密码均为 `xiangyu`：

| 用户名 | 角色 |
|---|---|
| admin | 班级管理员 |
| student | 班级成员 |
| teacher | 班主任 |

### 2. 启动后端

```bash
cd backend
DB_PASSWORD=xiangyu \
JWT_SECRET=please-change-this-secret-to-at-least-32-chars \
mvn spring-boot:run
```

### 3. 启动前端

```bash
cd frontend
npm install
npm run dev
```

前端访问地址：`http://127.0.0.1:5173`。

---

## 开发落地文档

- [技术实现文档](docs/technical-implementation.md)
- [数据库初始化 SQL](docs/database.sql)
- [演示数据 SQL](docs/demo-data.sql)
- [接口清单](docs/api-list.md)
- [权限矩阵](docs/permission-matrix.md)

---

## 一、项目背景与意义

班级是学校教育与学生成长的重要组织单位，班级日志、活动照片、通知表扬等内容承载着班级文化与集体记忆。传统纸质班级日志存在内容形式单一、保存困难、查询不便等问题；而活动照片通常分散在学生个人设备中，难以统一管理和长期归档。

随着移动互联网、云存储和前后端分离技术的发展，建设一个集班级日志、电子相册、互动评论、内容审核、时间轴归档和智能提醒于一体的数字化班级管理平台具有现实意义。

本系统旨在实现班级记录的集中化、长期化和智能化沉淀，为班级成员提供便捷的内容发布与互动平台，为班级管理员提供内容审核与归档工具，为班主任提供了解班级动态和开展班级管理的辅助支持。

---

## 二、系统建设目标

### 1. 总体目标

建设一个基于 **Spring Boot + Vue + MySQL** 的班级日志与电子相册管理系统，实现班级日志在线编辑、活动照片集中上传、内容审核、点赞评论、时间轴归档、关键词检索、班级通知发布和月度回顾生成等功能。

### 2. 具体目标

1. 实现班级成员、班级管理员、班主任三类角色的权限管理。
2. 支持班级日志在线发布、编辑、审核、展示与检索。
3. 支持活动照片上传、分类、描述、时间标签和封面设置。
4. 支持点赞、评论等互动功能，增强班级成员参与感。
5. 支持管理员对日志与相册内容进行审核、置顶、归档。
6. 支持班主任查看班级动态，发布通知和表扬信息。
7. 系统自动按照时间轴组织内容，形成班级数字档案。
8. 支持按关键词、日期、类型等条件检索历史内容。
9. 保障系统数据安全性、一致性和可扩展性。

---

## 三、用户角色与权限设计

系统采用 **RBAC 权限控制模型**，即基于角色的访问控制。

### 1. 班级成员

- 发布班级日志、每日随笔、活动记录；
- 上传活动照片；
- 为照片添加描述、活动时间、标签；
- 浏览班级日志和相册；
- 对他人发布的内容进行点赞、评论；
- 查询历史日志、照片和通知；
- 查看班级时间轴。

### 2. 班级管理员

- 审核班级成员发布的日志；
- 审核上传的照片内容；
- 管理相册分类；
- 设置相册封面；
- 置顶重要日志或照片；
- 删除违规内容；
- 生成班级月度回顾；
- 管理普通成员的部分内容权限。

### 3. 班主任

- 查看所有日志、照片、评论和时间轴内容；
- 查看学生发布记录；
- 发布班级通知；
- 发布表扬信息；
- 查看班级月度回顾；
- 按时间、关键词检索班级动态；
- 对异常内容进行管理或提醒。

---

## 四、功能需求设计

### 4.1 用户登录与权限模块

系统支持用户注册、登录、身份认证和权限控制。

主要功能包括：

- 用户登录；
- 用户信息管理；
- 角色分配；
- JWT Token 身份认证；
- 登录状态保持；
- 权限校验；
- 修改密码；
- 退出登录。

权限控制方式：后端基于 Spring Security 或拦截器实现接口权限控制，前端根据用户角色动态渲染菜单和按钮。

### 4.2 班级日志模块

班级成员可发布每日随笔、活动记录、学习心得等内容，形成电子班级日志。

主要功能包括：

- 新增日志；
- 编辑日志；
- 删除本人未审核日志；
- 日志提交审核；
- 管理员审核日志；
- 日志列表展示；
- 日志详情查看；
- 日志置顶；
- 日志评论；
- 日志点赞；
- 按关键词、日期、作者检索日志。

日志状态包括：草稿、待审核、已通过、已驳回、已删除。

### 4.3 电子相册模块

班级成员可上传班级活动照片，并添加描述、时间标签和分类信息。

主要功能包括：

- 上传照片；
- 批量上传照片；
- 添加照片描述；
- 设置活动时间；
- 添加照片标签；
- 创建相册分类；
- 管理员审核照片；
- 设置相册封面；
- 照片点赞；
- 照片评论；
- 按日期、活动、标签检索照片；
- 相册分类展示。

相册分类示例：班级活动、运动会、主题班会、学习交流、毕业留念、日常生活。

### 4.4 评论与点赞模块

用户可对日志、照片、通知等内容进行互动。

主要功能包括：

- 发表评论；
- 删除本人评论；
- 管理员删除违规评论；
- 点赞日志；
- 点赞照片；
- 取消点赞；
- 查看点赞数量；
- 查看评论列表。

### 4.5 通知与表扬模块

班主任可发布班级通知和表扬信息，用于班级事务管理和正向激励。

主要功能包括：

- 发布班级通知；
- 发布表扬信息；
- 设置通知有效时间；
- 通知置顶；
- 通知查看；
- 通知搜索；
- 重要通知提醒。

### 4.6 时间轴归档模块

系统按照时间顺序自动组织日志、照片、通知和表扬信息，形成班级数字档案。

主要功能包括：

- 按日期生成时间轴；
- 按月份查看班级动态；
- 聚合日志、照片、通知内容；
- 支持时间范围筛选；
- 支持毕业归档；
- 支持导出班级档案。

### 4.7 月度回顾模块

班级管理员定期汇总班级动态，生成月度回顾内容。

主要功能包括：

- 自动统计本月日志数量；
- 自动统计上传照片数量；
- 汇总热门日志；
- 汇总热门照片；
- 生成月度回顾草稿；
- 管理员编辑回顾内容；
- 发布月度回顾；
- 查看历史月度回顾。

### 4.8 搜索与检索模块

系统支持用户对历史内容进行快速检索。

主要功能包括：关键词搜索、日期搜索、作者搜索、标签搜索、内容类型筛选、相册分类筛选和搜索结果分页展示。

### 4.9 文件上传与存储模块

系统支持图片文件上传、预览和存储。

主要功能包括：图片上传、图片格式校验、图片大小限制、图片访问地址生成、图片删除、图片压缩和图片预览。

存储方式：初期可采用服务器本地存储，后期可扩展至对象存储服务，例如 MinIO、阿里云 OSS、腾讯云 COS 等。

---

## 五、非功能需求

### 1. 安全性需求

- 用户密码加密存储；
- 接口访问权限控制；
- 防止未授权访问；
- 文件上传格式校验；
- 防止恶意脚本注入；
- 重要操作记录日志；
- 敏感数据禁止明文传输。

### 2. 性能需求

- 日志和照片列表分页加载；
- 常用查询字段建立索引；
- 图片采用缩略图展示；
- 高频接口支持缓存优化；
- 避免一次性加载大量图片。

### 3. 可维护性需求

- 前后端分离；
- 模块化开发；
- 统一接口规范；
- 统一异常处理；
- 统一返回结果格式；
- 代码结构清晰，便于扩展。

### 4. 可扩展性需求

系统后期可扩展班级积分系统、成长档案导出、AI 自动生成班级回顾、多班级管理、家长查看端、微信小程序端和云端备份等功能。

---

## 六、系统架构设计

### 6.1 总体架构

系统采用前后端分离架构，前端基于 Vue-cli 构建，后端基于 Spring Boot 开发，数据库采用 MySQL，整体遵循 MVVM 设计模式。

```text
用户浏览器
   |
   | HTTP / HTTPS
   |
Vue 前端应用
   |
   | RESTful API
   |
Spring Boot 后端服务
   |
   | MyBatis / JPA
   |
MySQL 数据库
   |
文件存储服务
```

### 6.2 前端架构设计

技术选型：Vue.js、Vue-cli、Vue Router、Vuex 或 Pinia、Axios、Element UI / Element Plus、HTML5、CSS3。

前端目录结构：

```text
src
 ├── api          接口请求封装
 ├── assets       静态资源
 ├── components   公共组件
 ├── router       路由配置
 ├── store        状态管理
 ├── views        页面视图
 └── utils        工具函数
```

核心页面包括登录页、首页仪表盘、日志列表页、日志发布页、日志审核页、相册列表页、图片上传页、评论互动页、通知管理页、月度回顾页、时间轴页面和用户管理页。

### 6.3 后端架构设计

技术选型：Java、Spring Boot、Spring MVC、Spring Security / JWT、MyBatis / MyBatis-Plus、MySQL、Maven、Lombok、Swagger / Knife4j。

后端分层结构：

```text
com.classmemory
 ├── controller    控制层，处理前端请求
 ├── service       业务逻辑层
 ├── mapper        数据访问层
 ├── entity        实体类
 ├── dto           数据传输对象
 ├── vo            返回视图对象
 ├── config        系统配置
 ├── common        通用返回、异常、工具类
 └── security      权限认证模块
```

后端模块包括用户认证模块、权限管理模块、班级日志模块、电子相册模块、评论点赞模块、通知表扬模块、时间轴归档模块、月度回顾模块、文件上传模块和系统日志模块。

### 6.4 MVVM 模式设计

```text
View 页面视图
   |
   | 数据绑定
   |
ViewModel 视图模型
   |
   | API 调用
   |
Model 后端数据模型
```

- **Model**：对应后端接口返回的数据模型，如日志、照片、用户、评论等；
- **View**：前端页面展示层，如日志列表、相册页面、时间轴页面；
- **ViewModel**：负责处理页面状态、用户操作、表单校验和接口调用。

---

## 七、数据库设计

### 7.1 核心数据表

#### 1. 用户表 user

| 字段名 | 类型 | 说明 |
|---|---|---|
| id | bigint | 用户ID |
| username | varchar | 用户名 |
| password | varchar | 密码 |
| real_name | varchar | 真实姓名 |
| role_id | bigint | 角色ID |
| class_id | bigint | 班级ID |
| avatar | varchar | 头像 |
| status | tinyint | 状态 |
| create_time | datetime | 创建时间 |

#### 2. 角色表 role

| 字段名 | 类型 | 说明 |
|---|---|---|
| id | bigint | 角色ID |
| role_name | varchar | 角色名称 |
| role_code | varchar | 角色编码 |

角色示例：STUDENT（班级成员）、ADMIN（班级管理员）、TEACHER（班主任）。

#### 3. 班级表 class_info

| 字段名 | 类型 | 说明 |
|---|---|---|
| id | bigint | 班级ID |
| class_name | varchar | 班级名称 |
| grade | varchar | 年级 |
| teacher_id | bigint | 班主任ID |
| create_time | datetime | 创建时间 |

#### 4. 日志表 class_log

| 字段名 | 类型 | 说明 |
|---|---|---|
| id | bigint | 日志ID |
| title | varchar | 日志标题 |
| content | text | 日志内容 |
| author_id | bigint | 作者ID |
| class_id | bigint | 班级ID |
| status | tinyint | 审核状态 |
| is_top | tinyint | 是否置顶 |
| like_count | int | 点赞数 |
| comment_count | int | 评论数 |
| create_time | datetime | 创建时间 |
| update_time | datetime | 更新时间 |

#### 5. 相册表 album

| 字段名 | 类型 | 说明 |
|---|---|---|
| id | bigint | 相册ID |
| album_name | varchar | 相册名称 |
| class_id | bigint | 班级ID |
| cover_url | varchar | 封面图 |
| description | varchar | 描述 |
| create_user_id | bigint | 创建人 |
| create_time | datetime | 创建时间 |

#### 6. 照片表 photo

| 字段名 | 类型 | 说明 |
|---|---|---|
| id | bigint | 照片ID |
| album_id | bigint | 相册ID |
| class_id | bigint | 班级ID |
| url | varchar | 图片地址 |
| description | varchar | 图片描述 |
| tag | varchar | 标签 |
| photo_time | datetime | 拍摄时间 |
| uploader_id | bigint | 上传人 |
| status | tinyint | 审核状态 |
| like_count | int | 点赞数 |
| comment_count | int | 评论数 |
| create_time | datetime | 上传时间 |

#### 7. 评论表 comment

| 字段名 | 类型 | 说明 |
|---|---|---|
| id | bigint | 评论ID |
| target_id | bigint | 被评论内容ID |
| target_type | varchar | 内容类型 |
| user_id | bigint | 评论用户 |
| content | varchar | 评论内容 |
| create_time | datetime | 评论时间 |

#### 8. 点赞表 like_record

| 字段名 | 类型 | 说明 |
|---|---|---|
| id | bigint | 点赞ID |
| target_id | bigint | 点赞对象ID |
| target_type | varchar | 内容类型 |
| user_id | bigint | 点赞用户 |
| create_time | datetime | 点赞时间 |

#### 9. 通知表 notice

| 字段名 | 类型 | 说明 |
|---|---|---|
| id | bigint | 通知ID |
| title | varchar | 通知标题 |
| content | text | 通知内容 |
| class_id | bigint | 班级ID |
| publisher_id | bigint | 发布人 |
| type | varchar | 通知类型 |
| is_top | tinyint | 是否置顶 |
| create_time | datetime | 发布时间 |

#### 10. 月度回顾表 monthly_review

| 字段名 | 类型 | 说明 |
|---|---|---|
| id | bigint | 回顾ID |
| class_id | bigint | 班级ID |
| title | varchar | 标题 |
| content | text | 回顾内容 |
| month | varchar | 月份 |
| creator_id | bigint | 创建人 |
| create_time | datetime | 创建时间 |

### 7.2 索引设计

```sql
CREATE INDEX idx_log_class_time ON class_log(class_id, create_time);
CREATE INDEX idx_log_author ON class_log(author_id);
CREATE INDEX idx_photo_album ON photo(album_id);
CREATE INDEX idx_photo_time ON photo(photo_time);
CREATE INDEX idx_comment_target ON comment(target_id, target_type);
CREATE UNIQUE INDEX uk_like_user_target ON like_record(user_id, target_id, target_type);
```

---

## 八、核心业务流程设计

### 8.1 日志发布流程

```text
班级成员填写日志
       |
提交日志
       |
状态变为待审核
       |
管理员审核
   |           |
通过        驳回
   |           |
公开展示     返回修改
```

### 8.2 照片上传流程

```text
成员选择照片
       |
填写描述、标签、时间
       |
上传至文件服务器
       |
保存照片记录
       |
管理员审核
       |
审核通过后展示到相册
```

### 8.3 点赞流程

```text
用户点击点赞
       |
判断是否已经点赞
       |
未点赞则新增点赞记录
       |
对应内容点赞数 +1
       |
返回最新点赞状态
```

### 8.4 月度回顾生成流程

```text
管理员选择月份
       |
系统统计当月日志、照片、评论、点赞数据
       |
生成月度回顾草稿
       |
管理员编辑完善
       |
发布月度回顾
```

---

## 九、接口设计示例

### 9.1 登录接口

```http
POST /api/auth/login
```

请求参数：

```json
{
  "username": "student01",
  "password": "123456"
}
```

返回结果：

```json
{
  "code": 200,
  "message": "登录成功",
  "data": {
    "token": "xxxxxx",
    "role": "STUDENT"
  }
}
```

### 9.2 发布日志接口

```http
POST /api/logs
```

请求参数：

```json
{
  "title": "运动会记录",
  "content": "今天我们班参加了校运动会……"
}
```

### 9.3 上传照片接口

```http
POST /api/photos/upload
```

请求类型：`multipart/form-data`

### 9.4 查询时间轴接口

```http
GET /api/timeline?startDate=2025-01-01&endDate=2025-12-31
```

---

## 十、实现步骤

### 第一阶段：需求分析与原型设计

1. 明确系统用户角色；
2. 梳理班级日志、相册、通知、审核等核心业务；
3. 绘制用例图、流程图；
4. 设计页面原型；
5. 确定技术架构和开发规范。

### 第二阶段：数据库设计

1. 设计用户、角色、班级、日志、相册、照片等核心表；
2. 明确表之间关系；
3. 设置主键、外键和索引；
4. 设计审核状态、内容类型等枚举字段；
5. 编写数据库建表 SQL。

### 第三阶段：后端基础框架搭建

1. 创建 Spring Boot 项目；
2. 配置 MySQL 数据源；
3. 集成 MyBatis 或 MyBatis-Plus；
4. 设计统一返回结果；
5. 设计全局异常处理；
6. 配置跨域访问；
7. 集成 JWT 登录认证；
8. 实现 RBAC 权限控制。

### 第四阶段：核心业务接口开发

1. 开发用户登录与权限接口；
2. 开发日志新增、编辑、审核、查询接口；
3. 开发相册创建、照片上传、分类展示接口；
4. 开发评论与点赞接口；
5. 开发通知与表扬发布接口；
6. 开发时间轴归档接口；
7. 开发月度回顾生成接口；
8. 开发文件上传接口。

### 第五阶段：前端页面开发

1. 创建 Vue 项目；
2. 配置路由和状态管理；
3. 封装 Axios 请求；
4. 开发登录页面；
5. 开发日志管理页面；
6. 开发相册展示页面；
7. 开发图片上传组件；
8. 开发评论点赞组件；
9. 开发通知管理页面；
10. 开发时间轴页面；
11. 根据角色动态控制页面权限。

### 第六阶段：系统联调与测试

1. 前后端接口联调；
2. 测试用户登录与权限控制；
3. 测试日志发布与审核流程；
4. 测试照片上传与展示效果；
5. 测试评论点赞功能；
6. 测试关键词和日期检索；
7. 测试月度回顾生成；
8. 测试异常输入和非法访问；
9. 优化系统性能和页面体验。

### 第七阶段：部署与维护

1. 后端项目打包部署；
2. 前端项目构建部署；
3. 配置 Nginx 反向代理；
4. 配置 MySQL 数据库；
5. 配置文件上传目录；
6. 设置日志监控；
7. 定期备份数据库和图片文件；
8. 根据实际使用反馈进行功能优化。

---

## 十一、开发工具与环境

| 类型 | 工具 |
|---|---|
| 编程语言 | Java |
| 前端语言 | JavaScript、HTML、CSS |
| 前端框架 | Vue、Vue-cli |
| 后端框架 | Spring Boot |
| 数据库 | MySQL |
| ORM 框架 | MyBatis / MyBatis-Plus |
| 权限认证 | JWT / Spring Security |
| 版本管理 | Git |
| 接口测试 | Postman / Apifox |
| 项目构建 | Maven |
| 开发工具 | IntelliJ IDEA、VS Code |
| 部署工具 | Nginx、Linux 服务器 |

---

## 十二、预期成果

系统完成后，可实现班级日志、活动照片、通知表扬和班级回顾的统一管理，形成完整的班级数字档案。通过角色权限控制和内容审核机制，保障系统内容安全有序；通过时间轴、搜索和归档功能，提升班级文化资料的查询、保存和传承效率。该系统能够有效解决传统班级记录分散、易丢失、难整理的问题，为班级管理和校园文化建设提供数字化支持。
