package com.classmemory.user;

import com.classmemory.common.Result;
import com.classmemory.security.UserPrincipal;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/users")
public class UserController {
    @GetMapping("/me")
    public Result<UserDTO> me(@AuthenticationPrincipal UserPrincipal user) {
        return Result.success(UserMapper.toDto(user));
    }
}
