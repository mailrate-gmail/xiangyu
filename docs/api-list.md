# 接口清单

## 一、通用约定

### 1. 基础路径

```text
/api
```

### 2. 认证方式

除登录、公开查看接口外，其他接口统一通过请求头传递 JWT：

```http
Authorization: Bearer <token>
```

### 3. 通用返回结构

```json
{
  "code": 200,
  "message": "success",
  "data": {}
}
```

### 4. 分页参数

```text
page=1&pageSize=10
```

### 5. 内容状态约定

日志状态：

| 值 | 含义 |
|---|---|
| 0 | 草稿 |
| 1 | 待审核 |
| 2 | 已通过 |
| 3 | 已驳回 |
| 4 | 已删除 |

照片状态：

| 值 | 含义 |
|---|---|
| 1 | 待审核 |
| 2 | 已通过 |
| 3 | 已驳回 |
| 4 | 已删除 |

---

## 二、认证与用户接口

| 方法 | 路径 | 功能 | 角色 |
|---|---|---|---|
| POST | `/api/auth/login` | 用户登录 | 公开 |
| POST | `/api/auth/logout` | 用户退出 | 已登录 |
| GET | `/api/users/me` | 获取当前用户信息 | 已登录 |
| PUT | `/api/users/me` | 修改当前用户信息 | 已登录 |
| PUT | `/api/users/me/password` | 修改当前用户密码 | 已登录 |
| GET | `/api/users` | 用户列表 | 班级管理员、班主任 |
| POST | `/api/users` | 新增用户 | 班级管理员、班主任 |
| PUT | `/api/users/{id}` | 修改用户 | 班级管理员、班主任 |
| PUT | `/api/users/{id}/status` | 启用或禁用用户 | 班级管理员、班主任 |
| DELETE | `/api/users/{id}` | 删除用户 | 班主任 |

### 登录请求示例

```json
{
  "username": "student01",
  "password": "123456"
}
```

### 登录响应示例

```json
{
  "code": 200,
  "message": "登录成功",
  "data": {
    "token": "jwt-token",
    "userId": 1,
    "username": "student01",
    "realName": "张三",
    "roles": ["STUDENT"]
  }
}
```

---

## 三、班级接口

| 方法 | 路径 | 功能 | 角色 |
|---|---|---|---|
| GET | `/api/classes/current` | 查看当前班级信息 | 已登录 |
| GET | `/api/classes` | 班级列表 | 班主任 |
| POST | `/api/classes` | 新建班级 | 班主任 |
| PUT | `/api/classes/{id}` | 修改班级 | 班主任 |
| DELETE | `/api/classes/{id}` | 删除班级 | 班主任 |

---

## 四、班级日志接口

| 方法 | 路径 | 功能 | 角色 |
|---|---|---|---|
| GET | `/api/logs` | 日志分页列表 | 已登录 |
| GET | `/api/logs/{id}` | 日志详情 | 已登录 |
| POST | `/api/logs` | 新增日志 | 班级成员、班级管理员 |
| PUT | `/api/logs/{id}` | 修改日志 | 作者本人、班级管理员 |
| DELETE | `/api/logs/{id}` | 删除日志 | 作者本人、班级管理员 |
| POST | `/api/logs/{id}/submit` | 提交审核 | 作者本人 |
| POST | `/api/logs/{id}/audit` | 审核通过或驳回 | 班级管理员 |
| PUT | `/api/logs/{id}/top` | 置顶或取消置顶 | 班级管理员 |
| GET | `/api/logs/pending` | 待审核日志列表 | 班级管理员 |

### 新增日志请求示例

```json
{
  "title": "运动会记录",
  "content": "今天我们班参加了校运动会……",
  "status": 1
}
```

### 审核日志请求示例

```json
{
  "approved": true,
  "rejectReason": ""
}
```

---

## 五、相册接口

| 方法 | 路径 | 功能 | 角色 |
|---|---|---|---|
| GET | `/api/albums` | 相册列表 | 已登录 |
| GET | `/api/albums/{id}` | 相册详情 | 已登录 |
| POST | `/api/albums` | 新建相册 | 班级管理员 |
| PUT | `/api/albums/{id}` | 修改相册 | 班级管理员 |
| DELETE | `/api/albums/{id}` | 删除相册 | 班级管理员 |
| PUT | `/api/albums/{id}/cover` | 设置相册封面 | 班级管理员 |
| PUT | `/api/albums/{id}/top` | 置顶或取消置顶 | 班级管理员 |

### 新建相册请求示例

```json
{
  "albumName": "运动会",
  "description": "2026 年秋季运动会活动照片"
}
```

---

## 六、照片接口

| 方法 | 路径 | 功能 | 角色 |
|---|---|---|---|
| GET | `/api/photos` | 照片分页列表 | 已登录 |
| GET | `/api/photos/{id}` | 照片详情 | 已登录 |
| POST | `/api/photos/upload` | 上传照片 | 班级成员、班级管理员 |
| PUT | `/api/photos/{id}` | 修改照片描述、标签、时间 | 上传者本人、班级管理员 |
| DELETE | `/api/photos/{id}` | 删除照片 | 上传者本人、班级管理员 |
| POST | `/api/photos/{id}/audit` | 审核照片 | 班级管理员 |
| GET | `/api/photos/pending` | 待审核照片列表 | 班级管理员 |

### 上传照片请求说明

请求类型：`multipart/form-data`

| 字段 | 类型 | 必填 | 说明 |
|---|---|---|---|
| file | file | 是 | 图片文件 |
| albumId | number | 是 | 相册ID |
| description | string | 否 | 图片描述 |
| tag | string | 否 | 标签，逗号分隔 |
| photoTime | string | 否 | 活动时间，格式 yyyy-MM-dd HH:mm:ss |

---

## 七、评论接口

| 方法 | 路径 | 功能 | 角色 |
|---|---|---|---|
| GET | `/api/comments` | 查询评论列表 | 已登录 |
| POST | `/api/comments` | 发表评论 | 已登录 |
| DELETE | `/api/comments/{id}` | 删除评论 | 评论本人、班级管理员、班主任 |

### 发表评论请求示例

```json
{
  "targetId": 1,
  "targetType": "LOG",
  "parentId": null,
  "content": "写得很好！"
}
```

---

## 八、点赞接口

| 方法 | 路径 | 功能 | 角色 |
|---|---|---|---|
| POST | `/api/likes` | 点赞 | 已登录 |
| DELETE | `/api/likes` | 取消点赞 | 已登录 |
| GET | `/api/likes/status` | 查询当前用户点赞状态 | 已登录 |

### 点赞请求示例

```json
{
  "targetId": 1,
  "targetType": "PHOTO"
}
```

---

## 九、通知与表扬接口

| 方法 | 路径 | 功能 | 角色 |
|---|---|---|---|
| GET | `/api/notices` | 通知列表 | 已登录 |
| GET | `/api/notices/{id}` | 通知详情 | 已登录 |
| POST | `/api/notices` | 发布通知或表扬 | 班主任 |
| PUT | `/api/notices/{id}` | 修改通知或表扬 | 班主任 |
| DELETE | `/api/notices/{id}` | 删除通知或表扬 | 班主任 |
| PUT | `/api/notices/{id}/top` | 置顶或取消置顶 | 班主任 |

### 发布通知请求示例

```json
{
  "title": "周五班会通知",
  "content": "本周五下午召开主题班会。",
  "type": "NOTICE",
  "isTop": true,
  "validStartTime": "2026-12-01 00:00:00",
  "validEndTime": "2026-12-31 23:59:59"
}
```

---

## 十、时间轴接口

| 方法 | 路径 | 功能 | 角色 |
|---|---|---|---|
| GET | `/api/timeline` | 查询班级时间轴 | 已登录 |

### 查询参数

| 参数 | 必填 | 说明 |
|---|---|---|
| startDate | 否 | 开始日期，格式 yyyy-MM-dd |
| endDate | 否 | 结束日期，格式 yyyy-MM-dd |
| type | 否 | 内容类型：LOG、PHOTO、NOTICE、PRAISE、REVIEW |
| keyword | 否 | 关键词 |
| page | 否 | 页码 |
| pageSize | 否 | 每页数量 |

---

## 十一、月度回顾接口

| 方法 | 路径 | 功能 | 角色 |
|---|---|---|---|
| GET | `/api/monthly-reviews` | 月度回顾列表 | 已登录 |
| GET | `/api/monthly-reviews/{id}` | 月度回顾详情 | 已登录 |
| POST | `/api/monthly-reviews/generate` | 生成月度回顾草稿 | 班级管理员 |
| POST | `/api/monthly-reviews` | 新增月度回顾 | 班级管理员 |
| PUT | `/api/monthly-reviews/{id}` | 编辑月度回顾 | 班级管理员 |
| POST | `/api/monthly-reviews/{id}/publish` | 发布月度回顾 | 班级管理员 |
| DELETE | `/api/monthly-reviews/{id}` | 删除月度回顾 | 班级管理员 |

### 生成月度回顾请求示例

```json
{
  "month": "2026-12"
}
```

---

## 十二、文件上传接口

| 方法 | 路径 | 功能 | 角色 |
|---|---|---|---|
| POST | `/api/files/upload` | 通用文件上传 | 已登录 |
| DELETE | `/api/files` | 删除文件 | 上传者本人、班级管理员 |

### 上传限制建议

- 图片格式：jpg、jpeg、png、webp；
- 单张图片大小：不超过 10MB；
- 批量上传数量：单次不超过 20 张。
