package com.classmemory.log;

import com.classmemory.common.BusinessException;
import com.classmemory.common.ForbiddenException;
import com.classmemory.common.PageResult;
import com.classmemory.security.SecurityUtils;
import com.classmemory.security.UserPrincipal;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

@Service
public class ClassLogService {
    private final ClassLogRepository repository;

    public ClassLogService(ClassLogRepository repository) {
        this.repository = repository;
    }

    public PageResult<ClassLogDTO> page(String keyword, int page, int pageSize) {
        UserPrincipal user = SecurityUtils.currentUser();
        if (user.getClassId() == null) {
            throw new BusinessException("当前用户未绑定班级");
        }
        int safePage = Math.max(page, 1);
        int safePageSize = Math.min(Math.max(pageSize, 1), 100);
        String safeKeyword = StringUtils.hasText(keyword) ? keyword.trim() : null;
        boolean includePending = SecurityUtils.hasAnyRole("ADMIN", "TEACHER");
        long total = repository.count(user.getClassId(), safeKeyword, includePending);
        return new PageResult<>(
                repository.findPage(user.getClassId(), safeKeyword, includePending, safePageSize, (safePage - 1) * safePageSize),
                total,
                safePage,
                safePageSize
        );
    }

    public ClassLogDTO detail(Long id) {
        ClassLogDTO log = getExisting(id);
        checkSameClass(log);
        if (log.status() != 2 && !SecurityUtils.hasAnyRole("ADMIN", "TEACHER") && !isOwner(log)) {
            throw new ForbiddenException("无权查看该日志");
        }
        return log;
    }

    public Long create(LogCreateRequest request) {
        UserPrincipal user = SecurityUtils.currentUser();
        if (!SecurityUtils.hasAnyRole("STUDENT", "ADMIN")) {
            throw new ForbiddenException("无权发布日志");
        }
        if (user.getClassId() == null) {
            throw new BusinessException("当前用户未绑定班级");
        }
        int status = request.status() == null ? 0 : request.status();
        if (status != 0 && status != 1) {
            throw new BusinessException("新建日志状态只能为草稿或待审核");
        }
        return repository.insert(request.title(), request.content(), user.getId(), user.getClassId(), status);
    }

    public void update(Long id, LogUpdateRequest request) {
        ClassLogDTO log = getExisting(id);
        checkSameClass(log);
        if (!isOwner(log) && !SecurityUtils.hasRole("ADMIN")) {
            throw new ForbiddenException("无权编辑该日志");
        }
        if (isOwner(log) && log.status() == 2) {
            throw new BusinessException("已审核通过的日志不能由作者直接修改");
        }
        repository.update(id, request.title(), request.content());
    }

    public void submit(Long id) {
        ClassLogDTO log = getExisting(id);
        checkSameClass(log);
        if (!isOwner(log) && !SecurityUtils.hasRole("ADMIN")) {
            throw new ForbiddenException("无权提交该日志");
        }
        repository.submit(id);
    }

    public void audit(Long id, AuditRequest request) {
        if (!SecurityUtils.hasRole("ADMIN")) {
            throw new ForbiddenException("只有班级管理员可以审核日志");
        }
        ClassLogDTO log = getExisting(id);
        checkSameClass(log);
        boolean approved = Boolean.TRUE.equals(request.approved());
        if (!approved && !StringUtils.hasText(request.rejectReason())) {
            throw new BusinessException("驳回时必须填写驳回原因");
        }
        repository.audit(id, approved, request.rejectReason(), SecurityUtils.currentUser().getId());
    }

    public void top(Long id, TopRequest request) {
        if (!SecurityUtils.hasAnyRole("ADMIN", "TEACHER")) {
            throw new ForbiddenException("无权置顶日志");
        }
        ClassLogDTO log = getExisting(id);
        checkSameClass(log);
        repository.top(id, Boolean.TRUE.equals(request.top()));
    }

    public void delete(Long id) {
        ClassLogDTO log = getExisting(id);
        checkSameClass(log);
        if (!isOwner(log) && !SecurityUtils.hasAnyRole("ADMIN", "TEACHER")) {
            throw new ForbiddenException("无权删除该日志");
        }
        repository.delete(id);
    }

    private ClassLogDTO getExisting(Long id) {
        return repository.findById(id).orElseThrow(() -> new BusinessException(404, "日志不存在"));
    }

    private void checkSameClass(ClassLogDTO log) {
        Long currentClassId = SecurityUtils.currentUser().getClassId();
        if (currentClassId == null || !currentClassId.equals(log.classId())) {
            throw new ForbiddenException("禁止跨班级访问数据");
        }
    }

    private boolean isOwner(ClassLogDTO log) {
        return SecurityUtils.currentUser().getId().equals(log.authorId());
    }
}
