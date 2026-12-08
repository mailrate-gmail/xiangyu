-- 开发环境种子数据
-- 默认账号密码均为：xiangyu

USE class_memory;

INSERT INTO class_info (id, class_name, grade, description)
VALUES (1, '示例班级', '2026级', '用于本地开发和联调的默认班级')
ON DUPLICATE KEY UPDATE class_name = VALUES(class_name), grade = VALUES(grade), description = VALUES(description);

SET @pwd = '$2a$10$n9FXgIGryLM148/EYRQis.wPdw0zig/tcopqDrCACwuB5ADDzRxH.';

INSERT INTO `user` (id, username, password, real_name, class_id, status)
VALUES
  (1, 'admin', @pwd, '班级管理员', 1, 1),
  (2, 'student', @pwd, '示例学生', 1, 1),
  (3, 'teacher', @pwd, '班主任', 1, 1)
ON DUPLICATE KEY UPDATE password = VALUES(password), real_name = VALUES(real_name), class_id = VALUES(class_id), status = VALUES(status);

UPDATE class_info SET teacher_id = 3 WHERE id = 1;

INSERT INTO user_role (user_id, role_id)
SELECT 1, id FROM role WHERE role_code = 'ADMIN'
ON DUPLICATE KEY UPDATE user_id = VALUES(user_id);

INSERT INTO user_role (user_id, role_id)
SELECT 2, id FROM role WHERE role_code = 'STUDENT'
ON DUPLICATE KEY UPDATE user_id = VALUES(user_id);

INSERT INTO user_role (user_id, role_id)
SELECT 3, id FROM role WHERE role_code = 'TEACHER'
ON DUPLICATE KEY UPDATE user_id = VALUES(user_id);

INSERT INTO class_log (id, title, content, author_id, class_id, status)
VALUES (1, '第一篇班级日志', '这是系统初始化生成的示例日志，可用于验证日志列表功能。', 2, 1, 2)
ON DUPLICATE KEY UPDATE title = VALUES(title), content = VALUES(content), status = VALUES(status), deleted = 0;
