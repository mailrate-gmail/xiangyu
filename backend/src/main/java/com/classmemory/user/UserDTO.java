package com.classmemory.user;

import java.util.List;

public record UserDTO(Long id, String username, String realName, Long classId, List<String> roles) {
}
