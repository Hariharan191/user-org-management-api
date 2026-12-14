# User & Organization Management API

A small ASP.NET Core (.NET 8) Web API for managing **organizations**, **users** and **roles**, with **JWT authentication** and **role-based access control**.

I built it as a personal portfolio project to show the kind of user/organization management module that sits behind most enterprise and banking applications. It uses no employer or client code.

## Features

- JWT login (`POST /api/auth/login`) with signed, expiring tokens
- Three roles with different powers: **Admin**, **Manager**, **User**
- Multi-tenant style scoping: a Manager only sees and manages their own organization
- Organization CRUD with soft delete (deactivating an organization blocks its members from signing in)
- User creation, update, activation and deactivation
- Passwords hashed with ASP.NET Core's `PasswordHasher` (PBKDF2); never stored or returned in plain text
- Input validation with standard `ProblemDetails` error responses
- Swagger UI with a "Authorize" button for trying the API
- Integration tests (xUnit + `WebApplicationFactory`) that run the real API against a throw-away SQLite database
- Dockerfile and a GitHub Actions workflow that builds and tests on every push

## Tech stack

C# 12, .NET 8, ASP.NET Core minimal APIs, Entity Framework Core (SQLite), JWT Bearer authentication, Swagger / OpenAPI, xUnit, Docker, GitHub Actions.

## Who can do what

| Action | Admin | Manager | User |
|---|:---:|:---:|:---:|
| Sign in, view own profile (`GET /api/users/me`) | yes | yes | yes |
| Manage organizations (`/api/organizations`) | yes | no | no |
| List users | all organizations | own organization | no |
| Create users | any role, any organization | `User` role, own organization only | no |
| Update / deactivate users | anyone | `User`-role members of own organization | no |

Extra rules: nobody can deactivate their own account or change their own role, and a Manager can never create or promote someone to Manager or Admin.

## Getting started

Requirements: [.NET 8 SDK](https://dotnet.microsoft.com/download).

```bash
dotnet run --project src/UserOrgManagement.Api
```

Open the URL printed in the console and add `/swagger`, for example `http://localhost:5000/swagger`.

On first start the app creates a SQLite database (`app.db`) and seeds one organization and one admin:

| Email | Password |
|---|---|
| `admin@demo.local` | `Admin@12345` |

These are demo values from `appsettings.json`. Change them (and the JWT key) before using this anywhere real.

### Try it with curl

```bash
# 1. Sign in
TOKEN=$(curl -s -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"admin@demo.local","password":"Admin@12345"}' | python3 -c "import sys,json; print(json.load(sys.stdin)['token'])")

# 2. Create an organization
curl -X POST http://localhost:5000/api/organizations \
  -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
  -d '{"name":"Acme Bank"}'

# 3. Create a manager in it (use the organization id from step 2)
curl -X POST http://localhost:5000/api/users \
  -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" \
  -d '{"email":"manager@acme.test","fullName":"Mia Manager","password":"Passw0rd!x","role":"Manager","organizationId":2}'
```

### Run the tests

```bash
dotnet test
```

### Run with Docker

```bash
docker build -t user-org-api .
docker run -p 8080:8080 -v uom-data:/data user-org-api
# then open http://localhost:8080/swagger
```

Set `Jwt__Key` (at least 32 characters) as an environment variable instead of using the demo key:

```bash
docker run -p 8080:8080 -e Jwt__Key="a-long-random-secret-of-32-chars-or-more" user-org-api
```

## API overview

| Method | Route | Access |
|---|---|---|
| POST | `/api/auth/login` | public |
| GET | `/health` | public |
| GET / POST | `/api/organizations` | Admin |
| GET / PUT / DELETE | `/api/organizations/{id}` | Admin (DELETE deactivates) |
| POST | `/api/organizations/{id}/activate` | Admin |
| GET | `/api/users/me` | any signed-in user |
| GET / POST | `/api/users` | Admin, Manager |
| GET / PUT | `/api/users/{id}` | Admin, Manager (scoped) |
| POST | `/api/users/{id}/deactivate`, `/activate` | Admin, Manager (scoped) |

## Project layout

```
src/UserOrgManagement.Api
  Contracts/   request and response records
  Data/        EF Core DbContext and seed data
  Domain/      Organization, User, Roles
  Endpoints/   Auth, Organization and User endpoint groups
  Security/    JWT token creation and claim helpers
  Program.cs   service registration and pipeline
tests/UserOrgManagement.Tests   integration tests
```

## Design decisions

- **Minimal APIs, one file per feature.** Each endpoint group is small and easy to read; services can be extracted once the logic grows.
- **Authorization checks in two layers.** Policies (`AdminOnly`, `ManagerOrAdmin`) gate the route, then helper methods enforce *which* users a Manager may touch.
- **Same 401 for every failed login.** Unknown email, wrong password and disabled account look identical, so the endpoint doesn't reveal which emails exist.
- **Soft deletes.** Deactivating keeps history and can be undone.
- **SQLite + `EnsureCreated`** keeps the demo zero-setup.

## Known limitations / next steps

This is a learning and portfolio project, not production software. Things I would add next:

- EF Core migrations and PostgreSQL / SQL Server instead of `EnsureCreated` + SQLite
- Refresh tokens, token revocation and account lockout after repeated failures
- Rate limiting and audit logging of user changes
- Paging and search on list endpoints
- Secrets from a vault or environment instead of `appsettings.json`
- Splitting authentication and user management into separate services

## License

MIT, see [LICENSE](LICENSE).
