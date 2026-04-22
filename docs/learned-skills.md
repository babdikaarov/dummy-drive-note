# Learned Skills

When a **researched or non-obvious** approach is successfully implemented, add a short entry here (or create/update a skill under `.cursor/skills/`) so future agents can reuse it.

---

## Format for new entries

```markdown
### [Topic / pattern name]
- **When to use**: ...
- **Approach**: ...
- **Where documented**: (file or skill path)
```

---

### VIN validation (format + check digit)
- **When to use**: Validating VIN on car create/update in backend or client.
- **Approach**: 17 chars, no I/O/Q; transliterate to numbers, apply position weights, sum mod 11 = 9th character (X for 10). See `backend/internal/vin/vin.go`.
- **Where documented**: `backend/internal/vin/vin.go`.

### Engine-hours source hierarchy
- **When to use**: Designing engine-hours features, telemetry integrations, verification rules, or resale trust logic.
- **Approach**: Treat business-verified readings as strongest practical MVP source; allow owner-reported readings but label them; do not assume generic OBD-II yields total lifetime engine hours; use J1939/provider abstractions for heavy-duty and machinery scenarios.
- **Where documented**: `docs/engine-hours-tracking.md`, `.cursor/skills/engine-hours-strategy/SKILL.md`.

