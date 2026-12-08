package com.classmemory.auth;

import java.util.List;

public record LoginResponse(String token, Long userId, String username, String realName, Long classId, List<String> roles) {
}
