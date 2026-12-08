package com.classmemory.log;

public record AuditRequest(Boolean approved, String rejectReason) {
}
