package com.classmemory.log;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;

public record LogCreateRequest(
        @NotBlank(message = "日志标题不能为空")
        @Size(max = 150, message = "日志标题不能超过150个字符")
        String title,
        @NotBlank(message = "日志内容不能为空")
        String content,
        Integer status
) {
}
