namespace WangJengCarcare.Infrastructure.Services;

public sealed record EntityAuditInfo(DateTime? UpdatedAt, string? UpdatedBy);
