package com.classmemory.user;

import com.classmemory.security.UserPrincipal;

public final class UserMapper {
    private UserMapper() {}

    public static UserDTO toDto(UserPrincipal user) {
        return new UserDTO(user.getId(), user.getUsername(), user.getRealName(), user.getClassId(), user.getRoles());
    }
}
