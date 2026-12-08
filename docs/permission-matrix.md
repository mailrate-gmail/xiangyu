# 权限矩阵

## 一、角色定义

| 角色编码 | 角色名称 | 说明 |
|---|---|---|
| STUDENT | 班级成员 | 班级普通成员，主要负责发布日志、上传照片和互动 |
| ADMIN | 班级管理员 | 负责日志与照片审核、相册整理、月度回顾生成 |
| TEACHER | 班主任 | 查看班级整体动态，发布通知和表扬，管理班级信息 |

## 二、权限原则

1. 所有业务接口默认要求登录。
2. 班级成员只能编辑、删除自己创建且未被管理员锁定的内容。
3. 班级管理员可审核和管理本班日志、照片、评论、相册和月度回顾。
4. 班主任可查看本班所有内容，并负责发布通知、表扬和班级管理。
5. 系统查询数据必须按 `class_id` 隔离，禁止跨班级访问。
6. 删除操作优先采用逻辑删除，即设置 `deleted = 1`。
7. 点赞操作通过唯一索引防止重复点赞。

---

## 三、功能权限矩阵

| 功能模块 | 操作 | STUDENT 班级成员 | ADMIN 班级管理员 | TEACHER 班主任 | 备注 |
|---|---|---:|---:|---:|---|
| 登录认证 | 登录 | ✅ | ✅ | ✅ | 公开接口 |
| 登录认证 | 退出登录 | ✅ | ✅ | ✅ | 需登录 |
| 个人信息 | 查看本人信息 | ✅ | ✅ | ✅ | 仅本人 |
| 个人信息 | 修改本人信息 | ✅ | ✅ | ✅ | 仅本人 |
| 用户管理 | 查看用户列表 | ❌ | ✅ | ✅ | 本班范围 |
| 用户管理 | 新增用户 | ❌ | ✅ | ✅ | 本班范围 |
| 用户管理 | 修改用户 | ❌ | ✅ | ✅ | 本班范围 |
| 用户管理 | 禁用用户 | ❌ | ✅ | ✅ | 本班范围 |
| 用户管理 | 删除用户 | ❌ | ❌ | ✅ | 建议仅班主任 |
| 班级管理 | 查看当前班级 | ✅ | ✅ | ✅ | 本班范围 |
| 班级管理 | 新建班级 | ❌ | ❌ | ✅ | 可扩展为系统管理员 |
| 班级管理 | 修改班级 | ❌ | ❌ | ✅ | 本班范围 |
| 班级日志 | 查看已通过日志 | ✅ | ✅ | ✅ | 本班范围 |
| 班级日志 | 查看待审核日志 | ❌ | ✅ | ✅ | 本班范围 |
| 班级日志 | 新增日志 | ✅ | ✅ | ❌ | 班主任一般不作为日志作者 |
| 班级日志 | 编辑本人日志 | ✅ | ✅ | ❌ | 草稿、驳回状态优先允许 |
| 班级日志 | 删除本人日志 | ✅ | ✅ | ❌ | 未审核或被驳回优先允许 |
| 班级日志 | 审核日志 | ❌ | ✅ | ❌ | 通过或驳回 |
| 班级日志 | 置顶日志 | ❌ | ✅ | ✅ | 重要内容展示 |
| 班级日志 | 删除任意日志 | ❌ | ✅ | ✅ | 管理或监督需要 |
| 相册管理 | 查看相册 | ✅ | ✅ | ✅ | 本班范围 |
| 相册管理 | 新建相册 | ❌ | ✅ | ❌ | 管理员整理分类 |
| 相册管理 | 修改相册 | ❌ | ✅ | ❌ | 包括名称、描述 |
| 相册管理 | 删除相册 | ❌ | ✅ | ❌ | 逻辑删除 |
| 相册管理 | 设置封面 | ❌ | ✅ | ❌ | 管理员维护 |
| 相册管理 | 置顶相册 | ❌ | ✅ | ✅ | 重要相册展示 |
| 照片管理 | 查看已通过照片 | ✅ | ✅ | ✅ | 本班范围 |
| 照片管理 | 查看待审核照片 | ❌ | ✅ | ✅ | 本班范围 |
| 照片管理 | 上传照片 | ✅ | ✅ | ❌ | 进入待审核 |
| 照片管理 | 编辑本人照片 | ✅ | ✅ | ❌ | 未审核或驳回优先允许 |
| 照片管理 | 删除本人照片 | ✅ | ✅ | ❌ | 逻辑删除 |
| 照片管理 | 审核照片 | ❌ | ✅ | ❌ | 通过或驳回 |
| 照片管理 | 删除任意照片 | ❌ | ✅ | ✅ | 管理或监督需要 |
| 评论 | 查看评论 | ✅ | ✅ | ✅ | 本班范围 |
| 评论 | 发表评论 | ✅ | ✅ | ✅ | 已登录 |
| 评论 | 删除本人评论 | ✅ | ✅ | ✅ | 仅本人 |
| 评论 | 删除任意评论 | ❌ | ✅ | ✅ | 违规内容管理 |
| 点赞 | 点赞 | ✅ | ✅ | ✅ | 已登录 |
| 点赞 | 取消点赞 | ✅ | ✅ | ✅ | 仅本人点赞记录 |
| 通知表扬 | 查看通知表扬 | ✅ | ✅ | ✅ | 本班范围 |
| 通知表扬 | 发布通知 | ❌ | ❌ | ✅ | 班主任 |
| 通知表扬 | 发布表扬 | ❌ | ❌ | ✅ | 班主任 |
| 通知表扬 | 修改通知表扬 | ❌ | ❌ | ✅ | 发布人或班主任 |
| 通知表扬 | 删除通知表扬 | ❌ | ❌ | ✅ | 逻辑删除 |
| 通知表扬 | 置顶通知表扬 | ❌ | ❌ | ✅ | 重要通知 |
| 时间轴 | 查看时间轴 | ✅ | ✅ | ✅ | 聚合本班内容 |
| 月度回顾 | 查看月度回顾 | ✅ | ✅ | ✅ | 已发布内容 |
| 月度回顾 | 生成回顾草稿 | ❌ | ✅ | ❌ | 管理员定期生成 |
| 月度回顾 | 编辑回顾 | ❌ | ✅ | ❌ | 草稿状态 |
| 月度回顾 | 发布回顾 | ❌ | ✅ | ❌ | 发布后进入时间轴 |
| 月度回顾 | 删除回顾 | ❌ | ✅ | ✅ | 管理或监督需要 |
| 文件上传 | 上传图片 | ✅ | ✅ | ✅ | 根据业务入口限制 |
| 系统日志 | 查看操作日志 | ❌ | ❌ | ✅ | 可选功能 |

---

## 四、接口权限映射

| 接口 | STUDENT | ADMIN | TEACHER |
|---|---:|---:|---:|
| `POST /api/auth/login` | ✅ | ✅ | ✅ |
| `POST /api/auth/logout` | ✅ | ✅ | ✅ |
| `GET /api/users/me` | ✅ | ✅ | ✅ |
| `PUT /api/users/me` | ✅ | ✅ | ✅ |
| `PUT /api/users/me/password` | ✅ | ✅ | ✅ |
| `GET /api/users` | ❌ | ✅ | ✅ |
| `POST /api/users` | ❌ | ✅ | ✅ |
| `PUT /api/users/{id}` | ❌ | ✅ | ✅ |
| `PUT /api/users/{id}/status` | ❌ | ✅ | ✅ |
| `DELETE /api/users/{id}` | ❌ | ❌ | ✅ |
| `GET /api/classes/current` | ✅ | ✅ | ✅ |
| `GET /api/classes` | ❌ | ❌ | ✅ |
| `POST /api/classes` | ❌ | ❌ | ✅ |
| `PUT /api/classes/{id}` | ❌ | ❌ | ✅ |
| `DELETE /api/classes/{id}` | ❌ | ❌ | ✅ |
| `GET /api/logs` | ✅ | ✅ | ✅ |
| `GET /api/logs/{id}` | ✅ | ✅ | ✅ |
| `POST /api/logs` | ✅ | ✅ | ❌ |
| `PUT /api/logs/{id}` | 本人 | ✅ | ❌ |
| `DELETE /api/logs/{id}` | 本人 | ✅ | ✅ |
| `POST /api/logs/{id}/submit` | 本人 | ✅ | ❌ |
| `POST /api/logs/{id}/audit` | ❌ | ✅ | ❌ |
| `PUT /api/logs/{id}/top` | ❌ | ✅ | ✅ |
| `GET /api/logs/pending` | ❌ | ✅ | ✅ |
| `GET /api/albums` | ✅ | ✅ | ✅ |
| `GET /api/albums/{id}` | ✅ | ✅ | ✅ |
| `POST /api/albums` | ❌ | ✅ | ❌ |
| `PUT /api/albums/{id}` | ❌ | ✅ | ❌ |
| `DELETE /api/albums/{id}` | ❌ | ✅ | ❌ |
| `PUT /api/albums/{id}/cover` | ❌ | ✅ | ❌ |
| `PUT /api/albums/{id}/top` | ❌ | ✅ | ✅ |
| `GET /api/photos` | ✅ | ✅ | ✅ |
| `GET /api/photos/{id}` | ✅ | ✅ | ✅ |
| `POST /api/photos/upload` | ✅ | ✅ | ❌ |
| `PUT /api/photos/{id}` | 本人 | ✅ | ❌ |
| `DELETE /api/photos/{id}` | 本人 | ✅ | ✅ |
| `POST /api/photos/{id}/audit` | ❌ | ✅ | ❌ |
| `GET /api/photos/pending` | ❌ | ✅ | ✅ |
| `GET /api/comments` | ✅ | ✅ | ✅ |
| `POST /api/comments` | ✅ | ✅ | ✅ |
| `DELETE /api/comments/{id}` | 本人 | ✅ | ✅ |
| `POST /api/likes` | ✅ | ✅ | ✅ |
| `DELETE /api/likes` | ✅ | ✅ | ✅ |
| `GET /api/likes/status` | ✅ | ✅ | ✅ |
| `GET /api/notices` | ✅ | ✅ | ✅ |
| `GET /api/notices/{id}` | ✅ | ✅ | ✅ |
| `POST /api/notices` | ❌ | ❌ | ✅ |
| `PUT /api/notices/{id}` | ❌ | ❌ | ✅ |
| `DELETE /api/notices/{id}` | ❌ | ❌ | ✅ |
| `PUT /api/notices/{id}/top` | ❌ | ❌ | ✅ |
| `GET /api/timeline` | ✅ | ✅ | ✅ |
| `GET /api/monthly-reviews` | ✅ | ✅ | ✅ |
| `GET /api/monthly-reviews/{id}` | ✅ | ✅ | ✅ |
| `POST /api/monthly-reviews/generate` | ❌ | ✅ | ❌ |
| `POST /api/monthly-reviews` | ❌ | ✅ | ❌ |
| `PUT /api/monthly-reviews/{id}` | ❌ | ✅ | ❌ |
| `POST /api/monthly-reviews/{id}/publish` | ❌ | ✅ | ❌ |
| `DELETE /api/monthly-reviews/{id}` | ❌ | ✅ | ✅ |
| `POST /api/files/upload` | ✅ | ✅ | ✅ |
| `DELETE /api/files` | 本人 | ✅ | ✅ |

---

## 五、数据范围控制

| 数据类型 | 数据范围规则 |
|---|---|
| 用户 | 只能查看和管理本班用户，班主任可管理自己负责的班级 |
| 日志 | 普通成员只能查看已通过日志；管理员和班主任可查看待审核与驳回日志 |
| 照片 | 普通成员只能查看已通过照片；管理员和班主任可查看待审核与驳回照片 |
| 相册 | 按班级隔离，不允许跨班级访问 |
| 评论 | 跟随目标内容的数据范围 |
| 点赞 | 用户只能操作自己的点赞记录 |
| 通知 | 按班级隔离，班主任发布到自己负责班级 |
| 月度回顾 | 按班级和月份隔离 |

---

## 六、后端实现建议

### 1. Spring Security 权限注解示例

```java
@PreAuthorize("hasAnyRole('STUDENT', 'ADMIN')")
@PostMapping("/api/logs")
public Result<Long> createLog(@RequestBody LogCreateDTO dto) {
    // 创建日志
}
```

### 2. 本人或管理员校验示例

```java
boolean isOwner = Objects.equals(resource.getAuthorId(), currentUserId);
boolean isAdmin = currentUserRoles.contains("ADMIN");
if (!isOwner && !isAdmin) {
    throw new ForbiddenException("无权操作该资源");
}
```

### 3. 班级隔离校验示例

```java
if (!Objects.equals(resource.getClassId(), currentUser.getClassId())) {
    throw new ForbiddenException("禁止跨班级访问数据");
}
```
