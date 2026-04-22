# KZRN Project Structure

Single root directory; each app/backend in its own folder with **own git history** (no submodules).

```
KZRN/
  AGENTS.md                 # Project goals, core idea, agent behavior (source of truth)
  docs/
    PROJECT_STRUCTURE.md    # This file
    implementation-log.md   # What was implemented and where
    learned-skills.md       # Researched patterns for agents to reuse
  .cursor/
    rules/                  # Cursor rules (.mdc)
    skills/                 # Project skills (car-business-logic, qr-flows, etc.)
  LOCAL_DOCKER_COMPOSE/    # Docker Compose to run all services locally
  keycloak/                 # Keycloak auth (Docker); can run standalone or via compose
  user-app/                 # Flutter — car owners (mobile); has Dockerfile
  service-app/              # Flutter — business staff (mobile); has Dockerfile
  crm/                      # Vite + React (FCD, Tailwind, Ant Design); has Dockerfile
  backend/                  # Go microservices; has Dockerfile
  super-crm/                # Support, analytics, ecosystem control (web); has Dockerfile
  api-docs/                 # Public API documentation for third parties (optional; may live under docs/)
```

- **Environments**: dev, staging, production — fully isolated (see `.cursor/rules/environments.mdc`).
- **Agent context**: Start from AGENTS.md and `.cursor/rules/` / `.cursor/skills/`.
