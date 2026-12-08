# 后端服务

## 技术栈

- Java 17
- Spring Boot 3.3
- Spring Security + JWT
- Spring JDBC
- MySQL 8.0

## 本地启动

先初始化数据库：

```bash
sudo mysql < ../docs/database.sql
sudo mysql < ../docs/dev-seed.sql
sudo mysql < ../docs/demo-data.sql
sudo mysql -e "GRANT ALL PRIVILEGES ON class_memory.* TO 'sch'@'localhost'; GRANT ALL PRIVILEGES ON class_memory.* TO 'sch'@'127.0.0.1'; FLUSH PRIVILEGES;"
```

启动服务：

```bash
DB_PASSWORD=xiangyu \
JWT_SECRET=please-change-this-secret-to-at-least-32-chars \
mvn spring-boot:run
```

健康检查：

```bash
curl http://127.0.0.1:18080/api/health
```
