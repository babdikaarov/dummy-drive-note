# Keycloak (KZRN Auth)

Keycloak for identity and access. Can be run standalone via Docker from this directory.

## Run with Docker Compose

```bash
cp .env.example .env   # optional: adjust credentials
docker compose up -d
```

- Admin console: http://localhost:8180 (or `KEYCLOAK_PORT` from `.env`)
- Default admin: `admin` / `admin` (change in production)

## Development mode

Uses `start-dev` for local use. For production, use a built image with PostgreSQL and `start --optimized` (see Keycloak docs).

## Project context

See repo root `AGENTS.md`. Future: Bank ID or other solid auth may be added; Keycloak is the initial auth provider.
