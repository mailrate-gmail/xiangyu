package com.classmemory.log;

import java.time.LocalDateTime;

public record ClassLogDTO(
        Long id,
        String title,
        String content,
        Long authorId,
        String authorName,
        Long classId,
        Integer status,
        String rejectReason,
        Boolean isTop,
        Integer likeCount,
        Integer commentCount,
        Integer viewCount,
        LocalDateTime auditTime,
        LocalDateTime createTime,
        LocalDateTime updateTime
) {
}
