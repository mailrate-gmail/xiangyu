-- 班级日志与电子相册管理系统数据库初始化脚本
-- MySQL 8.0+

CREATE DATABASE IF NOT EXISTS class_memory
  DEFAULT CHARACTER SET utf8mb4
  DEFAULT COLLATE utf8mb4_0900_ai_ci;

USE class_memory;

-- 如需授权给本机应用用户，可执行：
-- GRANT ALL PRIVILEGES ON class_memory.* TO 'sch'@'localhost';
-- GRANT ALL PRIVILEGES ON class_memory.* TO 'sch'@'127.0.0.1';
-- FLUSH PRIVILEGES;

DROP TABLE IF EXISTS operation_log;
DROP TABLE IF EXISTS monthly_review;
DROP TABLE IF EXISTS notice;
DROP TABLE IF EXISTS like_record;
DROP TABLE IF EXISTS comment;
DROP TABLE IF EXISTS photo;
DROP TABLE IF EXISTS album;
DROP TABLE IF EXISTS class_log;
DROP TABLE IF EXISTS user_role;
DROP TABLE IF EXISTS role_permission;
DROP TABLE IF EXISTS permission;
DROP TABLE IF EXISTS user;
DROP TABLE IF EXISTS role;
DROP TABLE IF EXISTS class_info;

CREATE TABLE class_info (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '班级ID',
  class_name VARCHAR(100) NOT NULL COMMENT '班级名称',
  grade VARCHAR(50) DEFAULT NULL COMMENT '年级',
  teacher_id BIGINT DEFAULT NULL COMMENT '班主任用户ID',
  description VARCHAR(500) DEFAULT NULL COMMENT '班级描述',
  status TINYINT NOT NULL DEFAULT 1 COMMENT '状态：0禁用，1启用',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除：0否，1是'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='班级表';

CREATE TABLE role (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '角色ID',
  role_name VARCHAR(50) NOT NULL COMMENT '角色名称',
  role_code VARCHAR(50) NOT NULL COMMENT '角色编码',
  description VARCHAR(255) DEFAULT NULL COMMENT '角色说明',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  UNIQUE KEY uk_role_code (role_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色表';

CREATE TABLE permission (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '权限ID',
  permission_name VARCHAR(100) NOT NULL COMMENT '权限名称',
  permission_code VARCHAR(100) NOT NULL COMMENT '权限编码',
  resource_type VARCHAR(30) NOT NULL DEFAULT 'API' COMMENT '资源类型：API、MENU、BUTTON',
  resource_path VARCHAR(255) DEFAULT NULL COMMENT '资源路径',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  UNIQUE KEY uk_permission_code (permission_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='权限表';

CREATE TABLE role_permission (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
  role_id BIGINT NOT NULL COMMENT '角色ID',
  permission_id BIGINT NOT NULL COMMENT '权限ID',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  UNIQUE KEY uk_role_permission (role_id, permission_id),
  CONSTRAINT fk_rp_role FOREIGN KEY (role_id) REFERENCES role(id),
  CONSTRAINT fk_rp_permission FOREIGN KEY (permission_id) REFERENCES permission(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='角色权限关联表';

CREATE TABLE user (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '用户ID',
  username VARCHAR(50) NOT NULL COMMENT '用户名',
  password VARCHAR(255) NOT NULL COMMENT '加密密码',
  real_name VARCHAR(50) NOT NULL COMMENT '真实姓名',
  class_id BIGINT DEFAULT NULL COMMENT '所属班级ID',
  avatar VARCHAR(500) DEFAULT NULL COMMENT '头像地址',
  phone VARCHAR(30) DEFAULT NULL COMMENT '手机号',
  email VARCHAR(100) DEFAULT NULL COMMENT '邮箱',
  status TINYINT NOT NULL DEFAULT 1 COMMENT '状态：0禁用，1启用',
  last_login_time DATETIME DEFAULT NULL COMMENT '最后登录时间',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除：0否，1是',
  UNIQUE KEY uk_user_username (username),
  KEY idx_user_class (class_id),
  CONSTRAINT fk_user_class FOREIGN KEY (class_id) REFERENCES class_info(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户表';

CREATE TABLE user_role (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '主键ID',
  user_id BIGINT NOT NULL COMMENT '用户ID',
  role_id BIGINT NOT NULL COMMENT '角色ID',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  UNIQUE KEY uk_user_role (user_id, role_id),
  CONSTRAINT fk_ur_user FOREIGN KEY (user_id) REFERENCES user(id),
  CONSTRAINT fk_ur_role FOREIGN KEY (role_id) REFERENCES role(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='用户角色关联表';

CREATE TABLE class_log (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '日志ID',
  title VARCHAR(150) NOT NULL COMMENT '日志标题',
  content TEXT NOT NULL COMMENT '日志内容',
  author_id BIGINT NOT NULL COMMENT '作者ID',
  class_id BIGINT NOT NULL COMMENT '班级ID',
  status TINYINT NOT NULL DEFAULT 0 COMMENT '审核状态：0草稿，1待审核，2已通过，3已驳回，4已删除',
  reject_reason VARCHAR(500) DEFAULT NULL COMMENT '驳回原因',
  is_top TINYINT NOT NULL DEFAULT 0 COMMENT '是否置顶：0否，1是',
  like_count INT NOT NULL DEFAULT 0 COMMENT '点赞数',
  comment_count INT NOT NULL DEFAULT 0 COMMENT '评论数',
  view_count INT NOT NULL DEFAULT 0 COMMENT '浏览数',
  audit_user_id BIGINT DEFAULT NULL COMMENT '审核人ID',
  audit_time DATETIME DEFAULT NULL COMMENT '审核时间',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除：0否，1是',
  KEY idx_log_class_time (class_id, create_time),
  KEY idx_log_author (author_id),
  KEY idx_log_status (status),
  KEY idx_log_title (title),
  CONSTRAINT fk_log_author FOREIGN KEY (author_id) REFERENCES user(id),
  CONSTRAINT fk_log_class FOREIGN KEY (class_id) REFERENCES class_info(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='班级日志表';

CREATE TABLE album (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '相册ID',
  album_name VARCHAR(100) NOT NULL COMMENT '相册名称',
  class_id BIGINT NOT NULL COMMENT '班级ID',
  cover_url VARCHAR(500) DEFAULT NULL COMMENT '封面图地址',
  description VARCHAR(500) DEFAULT NULL COMMENT '相册描述',
  is_top TINYINT NOT NULL DEFAULT 0 COMMENT '是否置顶：0否，1是',
  create_user_id BIGINT NOT NULL COMMENT '创建人ID',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除：0否，1是',
  KEY idx_album_class (class_id),
  KEY idx_album_creator (create_user_id),
  CONSTRAINT fk_album_class FOREIGN KEY (class_id) REFERENCES class_info(id),
  CONSTRAINT fk_album_creator FOREIGN KEY (create_user_id) REFERENCES user(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='相册表';

CREATE TABLE photo (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '照片ID',
  album_id BIGINT NOT NULL COMMENT '相册ID',
  class_id BIGINT NOT NULL COMMENT '班级ID',
  url VARCHAR(500) NOT NULL COMMENT '图片地址',
  thumbnail_url VARCHAR(500) DEFAULT NULL COMMENT '缩略图地址',
  original_name VARCHAR(255) DEFAULT NULL COMMENT '原始文件名',
  description VARCHAR(500) DEFAULT NULL COMMENT '图片描述',
  tag VARCHAR(255) DEFAULT NULL COMMENT '标签，逗号分隔',
  photo_time DATETIME DEFAULT NULL COMMENT '拍摄或活动时间',
  uploader_id BIGINT NOT NULL COMMENT '上传人ID',
  status TINYINT NOT NULL DEFAULT 1 COMMENT '审核状态：1待审核，2已通过，3已驳回，4已删除',
  reject_reason VARCHAR(500) DEFAULT NULL COMMENT '驳回原因',
  like_count INT NOT NULL DEFAULT 0 COMMENT '点赞数',
  comment_count INT NOT NULL DEFAULT 0 COMMENT '评论数',
  file_size BIGINT DEFAULT NULL COMMENT '文件大小，单位字节',
  audit_user_id BIGINT DEFAULT NULL COMMENT '审核人ID',
  audit_time DATETIME DEFAULT NULL COMMENT '审核时间',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '上传时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除：0否，1是',
  KEY idx_photo_album (album_id),
  KEY idx_photo_class_time (class_id, photo_time),
  KEY idx_photo_uploader (uploader_id),
  KEY idx_photo_status (status),
  CONSTRAINT fk_photo_album FOREIGN KEY (album_id) REFERENCES album(id),
  CONSTRAINT fk_photo_class FOREIGN KEY (class_id) REFERENCES class_info(id),
  CONSTRAINT fk_photo_uploader FOREIGN KEY (uploader_id) REFERENCES user(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='照片表';

CREATE TABLE comment (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '评论ID',
  target_id BIGINT NOT NULL COMMENT '被评论内容ID',
  target_type VARCHAR(30) NOT NULL COMMENT '内容类型：LOG、PHOTO、NOTICE、REVIEW',
  user_id BIGINT NOT NULL COMMENT '评论用户ID',
  parent_id BIGINT DEFAULT NULL COMMENT '父评论ID',
  content VARCHAR(1000) NOT NULL COMMENT '评论内容',
  status TINYINT NOT NULL DEFAULT 1 COMMENT '状态：0隐藏，1正常',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '评论时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除：0否，1是',
  KEY idx_comment_target (target_id, target_type),
  KEY idx_comment_user (user_id),
  KEY idx_comment_parent (parent_id),
  CONSTRAINT fk_comment_user FOREIGN KEY (user_id) REFERENCES user(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='评论表';

CREATE TABLE like_record (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '点赞ID',
  target_id BIGINT NOT NULL COMMENT '点赞对象ID',
  target_type VARCHAR(30) NOT NULL COMMENT '内容类型：LOG、PHOTO、NOTICE、REVIEW',
  user_id BIGINT NOT NULL COMMENT '点赞用户ID',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '点赞时间',
  UNIQUE KEY uk_like_user_target (user_id, target_id, target_type),
  KEY idx_like_target (target_id, target_type),
  CONSTRAINT fk_like_user FOREIGN KEY (user_id) REFERENCES user(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='点赞记录表';

CREATE TABLE notice (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '通知ID',
  title VARCHAR(150) NOT NULL COMMENT '通知标题',
  content TEXT NOT NULL COMMENT '通知内容',
  class_id BIGINT NOT NULL COMMENT '班级ID',
  publisher_id BIGINT NOT NULL COMMENT '发布人ID',
  type VARCHAR(30) NOT NULL DEFAULT 'NOTICE' COMMENT '类型：NOTICE通知、PRAISE表扬',
  is_top TINYINT NOT NULL DEFAULT 0 COMMENT '是否置顶：0否，1是',
  valid_start_time DATETIME DEFAULT NULL COMMENT '有效开始时间',
  valid_end_time DATETIME DEFAULT NULL COMMENT '有效结束时间',
  view_count INT NOT NULL DEFAULT 0 COMMENT '浏览数',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '发布时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除：0否，1是',
  KEY idx_notice_class_time (class_id, create_time),
  KEY idx_notice_publisher (publisher_id),
  KEY idx_notice_type (type),
  CONSTRAINT fk_notice_class FOREIGN KEY (class_id) REFERENCES class_info(id),
  CONSTRAINT fk_notice_publisher FOREIGN KEY (publisher_id) REFERENCES user(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='通知与表扬表';

CREATE TABLE monthly_review (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '月度回顾ID',
  class_id BIGINT NOT NULL COMMENT '班级ID',
  title VARCHAR(150) NOT NULL COMMENT '标题',
  content TEXT NOT NULL COMMENT '回顾内容',
  review_month CHAR(7) NOT NULL COMMENT '月份，格式YYYY-MM',
  log_count INT NOT NULL DEFAULT 0 COMMENT '日志数量',
  photo_count INT NOT NULL DEFAULT 0 COMMENT '照片数量',
  comment_count INT NOT NULL DEFAULT 0 COMMENT '评论数量',
  like_count INT NOT NULL DEFAULT 0 COMMENT '点赞数量',
  creator_id BIGINT NOT NULL COMMENT '创建人ID',
  status TINYINT NOT NULL DEFAULT 0 COMMENT '状态：0草稿，1已发布',
  publish_time DATETIME DEFAULT NULL COMMENT '发布时间',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  update_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  deleted TINYINT NOT NULL DEFAULT 0 COMMENT '逻辑删除：0否，1是',
  UNIQUE KEY uk_review_class_month (class_id, review_month),
  KEY idx_review_creator (creator_id),
  CONSTRAINT fk_review_class FOREIGN KEY (class_id) REFERENCES class_info(id),
  CONSTRAINT fk_review_creator FOREIGN KEY (creator_id) REFERENCES user(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='月度回顾表';

CREATE TABLE operation_log (
  id BIGINT PRIMARY KEY AUTO_INCREMENT COMMENT '操作日志ID',
  user_id BIGINT DEFAULT NULL COMMENT '操作用户ID',
  module VARCHAR(50) NOT NULL COMMENT '业务模块',
  operation VARCHAR(100) NOT NULL COMMENT '操作名称',
  request_method VARCHAR(10) DEFAULT NULL COMMENT '请求方法',
  request_uri VARCHAR(255) DEFAULT NULL COMMENT '请求路径',
  request_ip VARCHAR(50) DEFAULT NULL COMMENT '请求IP',
  success TINYINT NOT NULL DEFAULT 1 COMMENT '是否成功：0否，1是',
  error_message VARCHAR(1000) DEFAULT NULL COMMENT '错误信息',
  create_time DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  KEY idx_op_user_time (user_id, create_time),
  KEY idx_op_module_time (module, create_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='系统操作日志表';

-- 初始化角色
INSERT INTO role (role_name, role_code, description) VALUES
('班级成员', 'STUDENT', '班级普通成员'),
('班级管理员', 'ADMIN', '负责内容审核、相册整理和月度回顾'),
('班主任', 'TEACHER', '查看班级动态并发布通知表扬');

-- 初始化权限，可根据后端接口继续细化
INSERT INTO permission (permission_name, permission_code, resource_type, resource_path) VALUES
('登录', 'auth:login', 'API', 'POST /api/auth/login'),
('查看个人信息', 'user:profile:view', 'API', 'GET /api/users/me'),
('管理用户', 'user:manage', 'API', '/api/users/**'),
('发布日志', 'log:create', 'API', 'POST /api/logs'),
('编辑本人日志', 'log:edit:own', 'API', 'PUT /api/logs/{id}'),
('审核日志', 'log:audit', 'API', 'POST /api/logs/{id}/audit'),
('查看日志', 'log:view', 'API', 'GET /api/logs/**'),
('管理日志', 'log:manage', 'API', '/api/logs/**'),
('创建相册', 'album:create', 'API', 'POST /api/albums'),
('管理相册', 'album:manage', 'API', '/api/albums/**'),
('上传照片', 'photo:upload', 'API', 'POST /api/photos/upload'),
('审核照片', 'photo:audit', 'API', 'POST /api/photos/{id}/audit'),
('查看照片', 'photo:view', 'API', 'GET /api/photos/**'),
('评论', 'comment:create', 'API', 'POST /api/comments'),
('管理评论', 'comment:manage', 'API', '/api/comments/**'),
('点赞', 'like:create', 'API', 'POST /api/likes'),
('发布通知表扬', 'notice:create', 'API', 'POST /api/notices'),
('管理通知表扬', 'notice:manage', 'API', '/api/notices/**'),
('查看时间轴', 'timeline:view', 'API', 'GET /api/timeline'),
('管理月度回顾', 'review:manage', 'API', '/api/monthly-reviews/**'),
('上传文件', 'file:upload', 'API', 'POST /api/files/upload');
