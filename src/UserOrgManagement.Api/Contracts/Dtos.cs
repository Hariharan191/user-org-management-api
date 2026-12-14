namespace UserOrgManagement.Api.Contracts;

public record LoginRequest(string Email, string Password);

public record LoginResponse(string Token, DateTime ExpiresAtUtc, string Role);

public record OrganizationRequest(string Name);

public record OrganizationResponse(int Id, string Name, bool IsActive);

public record CreateUserRequest(string Email, string FullName, string Password, string Role, int OrganizationId);

public record UpdateUserRequest(string FullName, string Role);

public record UserResponse(int Id, string Email, string FullName, string Role, int OrganizationId, bool IsActive);
