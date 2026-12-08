package com.classmemory.log;

import com.classmemory.common.PageResult;
import com.classmemory.common.Result;
import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/logs")
public class ClassLogController {
    private final ClassLogService service;

    public ClassLogController(ClassLogService service) {
        this.service = service;
    }

    @GetMapping
    public Result<PageResult<ClassLogDTO>> page(
            @RequestParam(required = false) String keyword,
            @RequestParam(defaultValue = "1") int page,
            @RequestParam(defaultValue = "10") int pageSize) {
        return Result.success(service.page(keyword, page, pageSize));
    }

    @GetMapping("/{id}")
    public Result<ClassLogDTO> detail(@PathVariable Long id) {
        return Result.success(service.detail(id));
    }

    @PostMapping
    public Result<Long> create(@Valid @RequestBody LogCreateRequest request) {
        return Result.success(service.create(request));
    }

    @PutMapping("/{id}")
    public Result<Void> update(@PathVariable Long id, @Valid @RequestBody LogUpdateRequest request) {
        service.update(id, request);
        return Result.success();
    }

    @PostMapping("/{id}/submit")
    public Result<Void> submit(@PathVariable Long id) {
        service.submit(id);
        return Result.success();
    }

    @PostMapping("/{id}/audit")
    public Result<Void> audit(@PathVariable Long id, @RequestBody AuditRequest request) {
        service.audit(id, request);
        return Result.success();
    }

    @PutMapping("/{id}/top")
    public Result<Void> top(@PathVariable Long id, @RequestBody TopRequest request) {
        service.top(id, request);
        return Result.success();
    }

    @DeleteMapping("/{id}")
    public Result<Void> delete(@PathVariable Long id) {
        service.delete(id);
        return Result.success();
    }
}
