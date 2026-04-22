---
name: go-microservices-structure
description: Scalable Go microservices layout and conventions for KZRN backend. Use when creating or modifying backend services, APIs, or shared packages.
---

# Go Microservices Structure (KZRN Backend)

## Principles

- **Scalable conventions**: Clear service boundaries; each service owns its domain (e.g. users, cars, services, engine-hours).
- **No monolith**: Prefer small services that can be deployed and scaled independently; shared code in internal packages or a shared library.
- **Config**: Environment-specific (dev/staging/prod); no secrets in repo. Use env vars or config files loaded per environment.
- **Data**: PostgreSQL; migrations versioned. Asset storage: S3 in prod, local folder in dev.

## Suggested Layout (adapt as the codebase grows)

```
backend/
  cmd/                    # Entrypoints per service
    users/
    cars/
    services/
    ...
  internal/               # Private code per service or shared
    users/
    cars/
    ...
  pkg/                    # Shared, importable packages (if any)
  configs/                # Env-specific config
  migrations/             # DB migrations
  Dockerfile(s)           # Per service or multi-stage
```

- **Naming**: Use clear, domain-driven names. Keep HTTP/gRPC handlers thin; put business logic in internal packages.
- **API**: Internal services can use gRPC or HTTP; Nginx as single entry for external clients. Public third-party API is a subset; document only in the API docs app.

## References

- `.cursor/rules/backend-go-microservices.mdc`
- AGENTS.md (environments, data integrity)
