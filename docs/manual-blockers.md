# Manual Blockers

## Host runtime blockers observed

### Go binary runtime on this macOS host
- `go build ./...` succeeds.
- Running the produced binary fails with:
  - `dyld: missing LC_UUID load command`
- This appears to be a host/runtime issue rather than a compile error in the project.
- Impact: direct local execution of the backend binary could not be verified on-host.

### Docker daemon not running
- Docker CLI is installed.
- `docker compose build ...` failed because the Docker daemon was not available.
- Attempted to launch Docker Desktop automatically, but the daemon still did not become ready.
- Impact: container-based end-to-end verification is pending until Docker Desktop is fully running.

## Once available, run

```bash
# Backend
cd backend && go run ./cmd/api

# Or Docker stack
open -a Docker
# wait until Docker is ready
cd /Users/beksultanabdikaarov/Desktop/KZRN
docker compose -f LOCAL_DOCKER_COMPOSE/docker-compose.yml build
docker compose -f LOCAL_DOCKER_COMPOSE/docker-compose.yml up -d
```
