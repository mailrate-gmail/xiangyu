package com.classmemory.user;

import com.classmemory.security.UserPrincipal;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.core.userdetails.UserDetailsService;
import org.springframework.security.core.userdetails.UsernameNotFoundException;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class UserRepository implements UserDetailsService {
    private final JdbcTemplate jdbcTemplate;

    public UserRepository(JdbcTemplate jdbcTemplate) {
        this.jdbcTemplate = jdbcTemplate;
    }

    @Override
    public UserDetails loadUserByUsername(String username) throws UsernameNotFoundException {
        List<UserPrincipal> users = jdbcTemplate.query("""
                SELECT id, username, password, real_name, class_id, status
                FROM `user`
                WHERE username = ? AND deleted = 0
                """, (rs, rowNum) -> {
            Long classId = rs.getObject("class_id") == null ? null : rs.getLong("class_id");
            List<String> roles = findRoleCodes(rs.getLong("id"));
            return new UserPrincipal(
                    rs.getLong("id"),
                    rs.getString("username"),
                    rs.getString("password"),
                    rs.getString("real_name"),
                    classId,
                    rs.getInt("status") == 1,
                    roles
            );
        }, username);
        if (users.isEmpty()) {
            throw new UsernameNotFoundException("用户不存在");
        }
        return users.get(0);
    }

    private List<String> findRoleCodes(Long userId) {
        return jdbcTemplate.queryForList("""
                SELECT r.role_code
                FROM role r
                JOIN user_role ur ON ur.role_id = r.id
                WHERE ur.user_id = ?
                """, String.class, userId);
    }
}
