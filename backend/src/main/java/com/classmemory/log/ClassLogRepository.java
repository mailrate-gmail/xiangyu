package com.classmemory.log;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.RowMapper;
import org.springframework.stereotype.Repository;

import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

@Repository
public class ClassLogRepository {
    private final JdbcTemplate jdbcTemplate;

    public ClassLogRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    private final RowMapper<ClassLogDTO> mapper = (rs, rowNum) -> new ClassLogDTO(
            rs.getLong("id"),
            rs.getString("title"),
            rs.getString("content"),
            rs.getLong("author_id"),
            rs.getString("author_name"),
            rs.getLong("class_id"),
            rs.getInt("status"),
            rs.getString("reject_reason"),
            rs.getInt("is_top") == 1,
            rs.getInt("like_count"),
            rs.getInt("comment_count"),
            rs.getInt("view_count"),
            toLocalDateTime(rs.getTimestamp("audit_time")),
            toLocalDateTime(rs.getTimestamp("create_time")),
            toLocalDateTime(rs.getTimestamp("update_time"))
    );

    public long count(Long classId, String keyword, boolean includePending) {
        String sql = """
                SELECT COUNT(*)
                FROM class_log l
                WHERE l.class_id = ? AND l.deleted = 0
                  AND (? IS NULL OR l.title LIKE CONCAT('%', ?, '%') OR l.content LIKE CONCAT('%', ?, '%'))
                  AND (? = TRUE OR l.status = 2)
                """;
        return jdbcTemplate.queryForObject(sql, Long.class, classId, keyword, keyword, keyword, includePending);
    }

    public List<ClassLogDTO> findPage(Long classId, String keyword, boolean includePending, int limit, int offset) {
        String sql = """
                SELECT l.*, u.real_name AS author_name
                FROM class_log l
                JOIN `user` u ON u.id = l.author_id
                WHERE l.class_id = ? AND l.deleted = 0
                  AND (? IS NULL OR l.title LIKE CONCAT('%', ?, '%') OR l.content LIKE CONCAT('%', ?, '%'))
                  AND (? = TRUE OR l.status = 2)
                ORDER BY l.is_top DESC, l.create_time DESC
                LIMIT ? OFFSET ?
                """;
        return jdbcTemplate.query(sql, mapper, classId, keyword, keyword, keyword, includePending, limit, offset);
    }

    public Optional<ClassLogDTO> findById(Long id) {
        String sql = """
                SELECT l.*, u.real_name AS author_name
                FROM class_log l
                JOIN `user` u ON u.id = l.author_id
                WHERE l.id = ? AND l.deleted = 0
                """;
        List<ClassLogDTO> list = jdbcTemplate.query(sql, mapper, id);
        return list.stream().findFirst();
    }

    public Long insert(String title, String content, Long authorId, Long classId, int status) {
        jdbcTemplate.update("""
                INSERT INTO class_log (title, content, author_id, class_id, status)
                VALUES (?, ?, ?, ?, ?)
                """, title, content, authorId, classId, status);
        return jdbcTemplate.queryForObject("SELECT LAST_INSERT_ID()", Long.class);
    }

    public int update(Long id, String title, String content) {
        return jdbcTemplate.update("""
                UPDATE class_log
                SET title = ?, content = ?, update_time = CURRENT_TIMESTAMP
                WHERE id = ? AND deleted = 0
                """, title, content, id);
    }

    public int submit(Long id) {
        return jdbcTemplate.update("""
                UPDATE class_log
                SET status = 1, reject_reason = NULL, update_time = CURRENT_TIMESTAMP
                WHERE id = ? AND deleted = 0
                """, id);
    }

    public int audit(Long id, boolean approved, String rejectReason, Long auditUserId) {
        return jdbcTemplate.update("""
                UPDATE class_log
                SET status = ?, reject_reason = ?, audit_user_id = ?, audit_time = CURRENT_TIMESTAMP, update_time = CURRENT_TIMESTAMP
                WHERE id = ? AND deleted = 0
                """, approved ? 2 : 3, approved ? null : rejectReason, auditUserId, id);
    }

    public int top(Long id, boolean top) {
        return jdbcTemplate.update("UPDATE class_log SET is_top = ?, update_time = CURRENT_TIMESTAMP WHERE id = ? AND deleted = 0", top ? 1 : 0, id);
    }

    public int delete(Long id) {
        return jdbcTemplate.update("UPDATE class_log SET deleted = 1, status = 4, update_time = CURRENT_TIMESTAMP WHERE id = ?", id);
    }

    private static LocalDateTime toLocalDateTime(Timestamp timestamp) {
        return timestamp == null ? null : timestamp.toLocalDateTime();
    }
}
