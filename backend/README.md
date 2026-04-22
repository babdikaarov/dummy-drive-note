# KZRN Backend

Go microservices. Nginx proxy, Docker, PostgreSQL. Assets: S3 (production), local folder (dev).

## Layout

- `cmd/` — service entrypoints
- `internal/` — private packages per domain
- `configs/` — env-specific config
- `migrations/` — DB migrations

## Setup

```bash
go mod download
```

## Project context

See repository root `AGENTS.md` and `docs/PROJECT_STRUCTURE.md`. Structure: `.cursor/skills/go-microservices-structure/`.
