# LOCAL_DOCKER_COMPOSE

Composes all KZRN Docker services for local development.

## Services and ports (defaults)

| Service      | Port | Description              |
|-------------|------|--------------------------|
| postgres    | 5432 | PostgreSQL               |
| keycloak    | 8180 | Keycloak (auth)          |
| backend     | 8080 | Go API                   |
| crm         | 8081 | CRM web app              |
| super-crm   | 8082 | Super CRM web app        |
| user-app    | 8083 | User app (Flutter web)   |
| service-app | 8084 | Service app (Flutter web)|

## Run

From repository root:

```bash
cp LOCAL_DOCKER_COMPOSE/.env.example LOCAL_DOCKER_COMPOSE/.env   # optional
docker compose -f LOCAL_DOCKER_COMPOSE/docker-compose.yml up -d
```

From this directory:

```bash
cp .env.example .env
docker compose up -d
```

## Build only

```bash
docker compose -f LOCAL_DOCKER_COMPOSE/docker-compose.yml build
```

## Stop

```bash
docker compose -f LOCAL_DOCKER_COMPOSE/docker-compose.yml down
```

## Notes

- Each app is built from its own folder Dockerfile (see `../user-app`, `../crm`, etc.).
- Keycloak runs in dev mode (`start-dev`). Postgres is started first for healthcheck; Keycloak can use its built-in DB in dev if preferred (current setup still starts postgres for backend).
- Backend does not connect to Postgres until you set `DATABASE_URL` in backend code and uncomment in compose.
