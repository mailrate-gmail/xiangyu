-- 演示数据脚本
-- 目标：构造可用于前后端演示的完整业务数据，并保持数据之间的关联关系。
-- 可重复执行：使用固定 ID 与 ON DUPLICATE KEY UPDATE，避免重复插入。

USE class_memory;

START TRANSACTION;

-- 1. 班级数据
INSERT INTO class_info (id, class_name, grade, teacher_id, description, status)
VALUES
  (1, '计算机应用一班', '2026级', 3, '用于演示班级日志、电子相册、通知和月度回顾的主班级', 1),
  (2, '软件技术二班', '2026级', 13, '用于演示班级数据隔离的第二个班级', 1)
ON DUPLICATE KEY UPDATE
  class_name = VALUES(class_name),
  grade = VALUES(grade),
  teacher_id = VALUES(teacher_id),
  description = VALUES(description),
  status = VALUES(status),
  deleted = 0;

-- 2. 用户数据
-- 密码均为：xiangyu
SET @pwd = '$2a$10$n9FXgIGryLM148/EYRQis.wPdw0zig/tcopqDrCACwuB5ADDzRxH.';

INSERT INTO `user` (id, username, password, real_name, class_id, avatar, phone, email, status)
VALUES
  (1, 'admin', @pwd, '李明-管理员', 1, NULL, '13800000001', 'admin@class1.example', 1),
  (2, 'student', @pwd, '张小雨', 1, NULL, '13800000002', 'student@class1.example', 1),
  (3, 'teacher', @pwd, '王老师', 1, NULL, '13800000003', 'teacher@class1.example', 1),
  (4, 'chenhao', @pwd, '陈浩', 1, NULL, '13800000004', 'chenhao@class1.example', 1),
  (5, 'liuna', @pwd, '刘娜', 1, NULL, '13800000005', 'liuna@class1.example', 1),
  (6, 'zhaolei', @pwd, '赵磊', 1, NULL, '13800000006', 'zhaolei@class1.example', 1),
  (7, 'sunmei', @pwd, '孙美', 1, NULL, '13800000007', 'sunmei@class1.example', 1),
  (8, 'photo_admin', @pwd, '周航-相册管理员', 1, NULL, '13800000008', 'photo_admin@class1.example', 1),
  (11, 'admin2', @pwd, '高远-二班管理员', 2, NULL, '13800000011', 'admin2@class2.example', 1),
  (12, 'student2', @pwd, '韩雪', 2, NULL, '13800000012', 'student2@class2.example', 1),
  (13, 'teacher2', @pwd, '赵老师', 2, NULL, '13800000013', 'teacher2@class2.example', 1)
ON DUPLICATE KEY UPDATE
  password = VALUES(password),
  real_name = VALUES(real_name),
  class_id = VALUES(class_id),
  avatar = VALUES(avatar),
  phone = VALUES(phone),
  email = VALUES(email),
  status = VALUES(status),
  deleted = 0;

-- 3. 用户角色关联
INSERT INTO user_role (user_id, role_id)
SELECT 1, id FROM role WHERE role_code = 'ADMIN'
ON DUPLICATE KEY UPDATE user_id = VALUES(user_id);
INSERT INTO user_role (user_id, role_id)
SELECT 2, id FROM role WHERE role_code = 'STUDENT'
ON DUPLICATE KEY UPDATE user_id = VALUES(user_id);
INSERT INTO user_role (user_id, role_id)
SELECT 3, id FROM role WHERE role_code = 'TEACHER'
ON DUPLICATE KEY UPDATE user_id = VALUES(user_id);
INSERT INTO user_role (user_id, role_id)
SELECT 4, id FROM role WHERE role_code = 'STUDENT'
ON DUPLICATE KEY UPDATE user_id = VALUES(user_id);
INSERT INTO user_role (user_id, role_id)
SELECT 5, id FROM role WHERE role_code = 'STUDENT'
ON DUPLICATE KEY UPDATE user_id = VALUES(user_id);
INSERT INTO user_role (user_id, role_id)
SELECT 6, id FROM role WHERE role_code = 'STUDENT'
ON DUPLICATE KEY UPDATE user_id = VALUES(user_id);
INSERT INTO user_role (user_id, role_id)
SELECT 7, id FROM role WHERE role_code = 'STUDENT'
ON DUPLICATE KEY UPDATE user_id = VALUES(user_id);
INSERT INTO user_role (user_id, role_id)
SELECT 8, id FROM role WHERE role_code = 'ADMIN'
ON DUPLICATE KEY UPDATE user_id = VALUES(user_id);
INSERT INTO user_role (user_id, role_id)
SELECT 11, id FROM role WHERE role_code = 'ADMIN'
ON DUPLICATE KEY UPDATE user_id = VALUES(user_id);
INSERT INTO user_role (user_id, role_id)
SELECT 12, id FROM role WHERE role_code = 'STUDENT'
ON DUPLICATE KEY UPDATE user_id = VALUES(user_id);
INSERT INTO user_role (user_id, role_id)
SELECT 13, id FROM role WHERE role_code = 'TEACHER'
ON DUPLICATE KEY UPDATE user_id = VALUES(user_id);

-- 4. 班级日志
INSERT INTO class_log (id, title, content, author_id, class_id, status, reject_reason, is_top, audit_user_id, audit_time, create_time)
VALUES
  (1, '第一篇班级日志', '这是系统初始化生成的示例日志，可用于验证日志列表功能。', 2, 1, 2, NULL, 0, 1, '2026-12-01 09:00:00', '2026-12-01 08:30:00'),
  (101, '运动会开幕式记录', '今天学校运动会开幕，我们班同学一起完成入场式展示，口号整齐，精神饱满。', 2, 1, 2, NULL, 1, 1, '2026-12-02 18:00:00', '2026-12-02 17:20:00'),
  (102, '主题班会：时间管理', '本周主题班会围绕时间管理展开，同学们分享了学习计划、复习方法和互助小组经验。', 4, 1, 2, NULL, 0, 1, '2026-12-05 16:40:00', '2026-12-05 16:10:00'),
  (103, '图书馆学习打卡', '晚自习后几位同学到图书馆继续复习，大家互相讲题，学习氛围很好。', 5, 1, 2, NULL, 0, 8, '2026-12-07 21:30:00', '2026-12-07 21:00:00'),
  (104, '志愿服务活动随笔', '我们参加了校园清洁志愿服务，体会到公共环境维护需要每个人一起努力。', 6, 1, 1, NULL, 0, NULL, NULL, '2026-12-08 12:00:00'),
  (105, '班级辩论赛初稿', '辩论赛准备过程中，我们分工查资料、整理论点，后续还需要补充现场照片。', 7, 1, 0, NULL, 0, NULL, NULL, '2026-12-09 19:00:00'),
  (106, '不完整的日志示例', '内容较短，需要补充活动背景和参与人员。', 4, 1, 3, '请补充活动时间、地点和具体参与人员后重新提交。', 0, 1, '2026-12-10 10:00:00', '2026-12-10 09:30:00'),
  (201, '二班学习交流记录', '二班进行了学习经验交流会，用于验证班级数据隔离。', 12, 2, 2, NULL, 0, 11, '2026-12-06 18:00:00', '2026-12-06 17:30:00')
ON DUPLICATE KEY UPDATE
  title = VALUES(title),
  content = VALUES(content),
  author_id = VALUES(author_id),
  class_id = VALUES(class_id),
  status = VALUES(status),
  reject_reason = VALUES(reject_reason),
  is_top = VALUES(is_top),
  audit_user_id = VALUES(audit_user_id),
  audit_time = VALUES(audit_time),
  create_time = VALUES(create_time),
  deleted = 0;

-- 5. 相册
INSERT INTO album (id, album_name, class_id, cover_url, description, is_top, create_user_id, create_time)
VALUES
  (101, '2026 秋季运动会', 1, '/uploads/demo/sports-cover.jpg', '记录班级参加秋季运动会的精彩瞬间', 1, 8, '2026-12-02 18:20:00'),
  (102, '主题班会', 1, '/uploads/demo/meeting-cover.jpg', '主题班会、学习交流和班级讨论照片', 0, 1, '2026-12-05 17:00:00'),
  (103, '志愿服务', 1, '/uploads/demo/volunteer-cover.jpg', '班级志愿服务与校园公益活动照片', 0, 8, '2026-12-08 13:00:00'),
  (201, '二班学习交流', 2, '/uploads/demo/class2-cover.jpg', '二班活动相册，用于演示跨班级隔离', 0, 11, '2026-12-06 18:10:00')
ON DUPLICATE KEY UPDATE
  album_name = VALUES(album_name),
  class_id = VALUES(class_id),
  cover_url = VALUES(cover_url),
  description = VALUES(description),
  is_top = VALUES(is_top),
  create_user_id = VALUES(create_user_id),
  create_time = VALUES(create_time),
  deleted = 0;

-- 6. 照片
INSERT INTO photo (id, album_id, class_id, url, thumbnail_url, original_name, description, tag, photo_time, uploader_id, status, reject_reason, audit_user_id, audit_time, file_size, create_time)
VALUES
  (1001, 101, 1, '/uploads/demo/sports-entrance.jpg', '/uploads/demo/thumb-sports-entrance.jpg', 'sports-entrance.jpg', '运动会入场式，全班同学整齐列队。', '运动会,入场式,集体', '2026-12-02 09:00:00', 2, 2, NULL, 1, '2026-12-02 18:30:00', 2048000, '2026-12-02 17:50:00'),
  (1002, 101, 1, '/uploads/demo/sports-relay.jpg', '/uploads/demo/thumb-sports-relay.jpg', 'sports-relay.jpg', '接力赛最后一棒冲刺瞬间。', '运动会,接力赛,精彩瞬间', '2026-12-02 14:30:00', 4, 2, NULL, 1, '2026-12-02 18:35:00', 2531000, '2026-12-02 17:55:00'),
  (1003, 101, 1, '/uploads/demo/sports-cheer.jpg', '/uploads/demo/thumb-sports-cheer.jpg', 'sports-cheer.jpg', '啦啦队为参赛同学加油。', '运动会,加油,团队', '2026-12-02 15:10:00', 5, 2, NULL, 8, '2026-12-02 19:00:00', 1987000, '2026-12-02 18:05:00'),
  (1004, 102, 1, '/uploads/demo/meeting-discussion.jpg', '/uploads/demo/thumb-meeting-discussion.jpg', 'meeting-discussion.jpg', '主题班会小组讨论现场。', '班会,讨论,学习方法', '2026-12-05 15:20:00', 6, 2, NULL, 1, '2026-12-05 17:30:00', 1765000, '2026-12-05 17:10:00'),
  (1005, 103, 1, '/uploads/demo/volunteer-clean.jpg', '/uploads/demo/thumb-volunteer-clean.jpg', 'volunteer-clean.jpg', '校园清洁志愿服务合影。', '志愿服务,校园清洁,合影', '2026-12-08 10:30:00', 7, 1, NULL, NULL, NULL, 2244000, '2026-12-08 12:20:00'),
  (1006, 103, 1, '/uploads/demo/volunteer-blur.jpg', '/uploads/demo/thumb-volunteer-blur.jpg', 'volunteer-blur.jpg', '画面较模糊的活动照片。', '志愿服务,待优化', '2026-12-08 10:40:00', 7, 3, '图片较模糊，请重新上传更清晰的照片。', 8, '2026-12-08 13:10:00', 950000, '2026-12-08 12:25:00'),
  (2001, 201, 2, '/uploads/demo/class2-study.jpg', '/uploads/demo/thumb-class2-study.jpg', 'class2-study.jpg', '二班学习交流会现场。', '学习交流,二班', '2026-12-06 16:20:00', 12, 2, NULL, 11, '2026-12-06 18:30:00', 1800000, '2026-12-06 18:20:00')
ON DUPLICATE KEY UPDATE
  album_id = VALUES(album_id),
  class_id = VALUES(class_id),
  url = VALUES(url),
  thumbnail_url = VALUES(thumbnail_url),
  original_name = VALUES(original_name),
  description = VALUES(description),
  tag = VALUES(tag),
  photo_time = VALUES(photo_time),
  uploader_id = VALUES(uploader_id),
  status = VALUES(status),
  reject_reason = VALUES(reject_reason),
  audit_user_id = VALUES(audit_user_id),
  audit_time = VALUES(audit_time),
  file_size = VALUES(file_size),
  create_time = VALUES(create_time),
  deleted = 0;

-- 7. 通知与表扬
INSERT INTO notice (id, title, content, class_id, publisher_id, type, is_top, valid_start_time, valid_end_time, create_time)
VALUES
  (101, '周五主题班会通知', '本周五下午第三节课召开“时间管理”主题班会，请同学们提前准备个人学习计划。', 1, 3, 'NOTICE', 1, '2026-12-01 00:00:00', '2026-12-05 23:59:59', '2026-12-01 10:00:00'),
  (102, '运动会表扬名单', '表扬接力赛、跳远和后勤保障中表现突出的同学，感谢大家为班级荣誉共同努力。', 1, 3, 'PRAISE', 0, '2026-12-02 00:00:00', '2026-12-31 23:59:59', '2026-12-02 20:00:00'),
  (103, '月度回顾材料征集', '请同学们将本月活动照片和日志补充完整，管理员将汇总生成班级月度回顾。', 1, 3, 'NOTICE', 0, '2026-12-08 00:00:00', '2026-12-20 23:59:59', '2026-12-08 09:00:00'),
  (201, '二班学习交流通知', '二班本周进行学习交流活动，请相关同学按时参加。', 2, 13, 'NOTICE', 0, '2026-12-06 00:00:00', '2026-12-08 23:59:59', '2026-12-06 09:00:00')
ON DUPLICATE KEY UPDATE
  title = VALUES(title),
  content = VALUES(content),
  class_id = VALUES(class_id),
  publisher_id = VALUES(publisher_id),
  type = VALUES(type),
  is_top = VALUES(is_top),
  valid_start_time = VALUES(valid_start_time),
  valid_end_time = VALUES(valid_end_time),
  create_time = VALUES(create_time),
  deleted = 0;

-- 8. 评论，target_type 与业务对象对应：LOG、PHOTO、NOTICE、REVIEW
INSERT INTO comment (id, target_id, target_type, user_id, parent_id, content, status, create_time)
VALUES
  (10001, 101, 'LOG', 3, NULL, '运动会记录很完整，体现了班级凝聚力。', 1, '2026-12-02 20:10:00'),
  (10002, 101, 'LOG', 4, NULL, '入场式大家配合得很好，辛苦记录！', 1, '2026-12-02 20:20:00'),
  (10003, 101, 'LOG', 2, 10002, '谢谢，后面我会继续补充照片。', 1, '2026-12-02 20:25:00'),
  (10004, 1002, 'PHOTO', 5, NULL, '这张接力赛照片太有冲刺感了。', 1, '2026-12-02 20:30:00'),
  (10005, 1003, 'PHOTO', 6, NULL, '啦啦队加油声很有气势。', 1, '2026-12-02 20:35:00'),
  (10006, 102, 'LOG', 2, NULL, '时间管理方法很实用，我准备试试番茄钟。', 1, '2026-12-05 18:00:00'),
  (10007, 101, 'NOTICE', 2, NULL, '已收到通知，会提前准备。', 1, '2026-12-01 11:00:00'),
  (10008, 201, 'LOG', 13, NULL, '二班数据用于验证不同班级之间的数据隔离。', 1, '2026-12-06 19:00:00')
ON DUPLICATE KEY UPDATE
  target_id = VALUES(target_id),
  target_type = VALUES(target_type),
  user_id = VALUES(user_id),
  parent_id = VALUES(parent_id),
  content = VALUES(content),
  status = VALUES(status),
  create_time = VALUES(create_time),
  deleted = 0;

-- 9. 点赞记录，与日志、照片、通知建立关联
INSERT INTO like_record (id, target_id, target_type, user_id, create_time)
VALUES
  (10001, 101, 'LOG', 3, '2026-12-02 20:11:00'),
  (10002, 101, 'LOG', 4, '2026-12-02 20:12:00'),
  (10003, 101, 'LOG', 5, '2026-12-02 20:13:00'),
  (10004, 101, 'LOG', 6, '2026-12-02 20:14:00'),
  (10005, 102, 'LOG', 2, '2026-12-05 18:01:00'),
  (10006, 102, 'LOG', 5, '2026-12-05 18:02:00'),
  (10007, 1001, 'PHOTO', 3, '2026-12-02 20:15:00'),
  (10008, 1001, 'PHOTO', 4, '2026-12-02 20:16:00'),
  (10009, 1002, 'PHOTO', 2, '2026-12-02 20:17:00'),
  (10010, 1002, 'PHOTO', 5, '2026-12-02 20:18:00'),
  (10011, 1003, 'PHOTO', 6, '2026-12-02 20:19:00'),
  (10012, 102, 'NOTICE', 1, '2026-12-02 21:00:00'),
  (10013, 102, 'NOTICE', 2, '2026-12-02 21:01:00'),
  (10014, 201, 'LOG', 11, '2026-12-06 19:10:00')
ON DUPLICATE KEY UPDATE
  target_id = VALUES(target_id),
  target_type = VALUES(target_type),
  user_id = VALUES(user_id),
  create_time = VALUES(create_time);

-- 10. 月度回顾
INSERT INTO monthly_review (id, class_id, title, content, review_month, log_count, photo_count, comment_count, like_count, creator_id, status, publish_time, create_time)
VALUES
  (101, 1, '2026年12月班级月度回顾', '本月班级围绕运动会、主题班会、志愿服务等活动形成了丰富记录。运动会展现了集体荣誉感，主题班会促进了学习方法交流，志愿服务提升了同学们的责任意识。', '2026-12', 6, 6, 7, 13, 1, 1, '2026-12-31 18:00:00', '2026-12-31 16:00:00'),
  (201, 2, '2026年12月二班月度回顾', '二班完成学习交流活动，形成日志与相册记录，用于演示多班级数据隔离。', '2026-12', 1, 1, 1, 1, 11, 1, '2026-12-31 18:10:00', '2026-12-31 16:10:00')
ON DUPLICATE KEY UPDATE
  title = VALUES(title),
  content = VALUES(content),
  log_count = VALUES(log_count),
  photo_count = VALUES(photo_count),
  comment_count = VALUES(comment_count),
  like_count = VALUES(like_count),
  creator_id = VALUES(creator_id),
  status = VALUES(status),
  publish_time = VALUES(publish_time),
  create_time = VALUES(create_time),
  deleted = 0;

-- 11. 操作日志
INSERT INTO operation_log (id, user_id, module, operation, request_method, request_uri, request_ip, success, error_message, create_time)
VALUES
  (10001, 2, '班级日志', '发布运动会日志', 'POST', '/api/logs', '127.0.0.1', 1, NULL, '2026-12-02 17:20:00'),
  (10002, 1, '班级日志', '审核通过日志', 'POST', '/api/logs/101/audit', '127.0.0.1', 1, NULL, '2026-12-02 18:00:00'),
  (10003, 8, '电子相册', '创建运动会相册', 'POST', '/api/albums', '127.0.0.1', 1, NULL, '2026-12-02 18:20:00'),
  (10004, 3, '通知表扬', '发布运动会表扬', 'POST', '/api/notices', '127.0.0.1', 1, NULL, '2026-12-02 20:00:00')
ON DUPLICATE KEY UPDATE
  user_id = VALUES(user_id),
  module = VALUES(module),
  operation = VALUES(operation),
  request_method = VALUES(request_method),
  request_uri = VALUES(request_uri),
  request_ip = VALUES(request_ip),
  success = VALUES(success),
  error_message = VALUES(error_message),
  create_time = VALUES(create_time);

-- 12. 根据评论和点赞记录回写统计字段，保证展示数据与关联数据一致
UPDATE class_log l
SET
  comment_count = (SELECT COUNT(*) FROM comment c WHERE c.target_type = 'LOG' AND c.target_id = l.id AND c.deleted = 0 AND c.status = 1),
  like_count = (SELECT COUNT(*) FROM like_record lr WHERE lr.target_type = 'LOG' AND lr.target_id = l.id)
WHERE l.id IN (1, 101, 102, 103, 104, 105, 106, 201);

UPDATE photo p
SET
  comment_count = (SELECT COUNT(*) FROM comment c WHERE c.target_type = 'PHOTO' AND c.target_id = p.id AND c.deleted = 0 AND c.status = 1),
  like_count = (SELECT COUNT(*) FROM like_record lr WHERE lr.target_type = 'PHOTO' AND lr.target_id = p.id)
WHERE p.id IN (1001, 1002, 1003, 1004, 1005, 1006, 2001);

UPDATE notice n
SET
  view_count = CASE n.id
    WHEN 101 THEN 15
    WHEN 102 THEN 22
    WHEN 103 THEN 9
    WHEN 201 THEN 6
    ELSE view_count
  END
WHERE n.id IN (101, 102, 103, 201);

COMMIT;
