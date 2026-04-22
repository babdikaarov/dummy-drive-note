# Implementation Log

Record here **what** was implemented, **where** (app/service/path), and the **main design choice**. Agents use this to stay in context. When you add a non-obvious or researched pattern, also add it to `learned-skills.md` or a skill under `.cursor/skills/`.

---

## Format for new entries

```markdown
### [Short title] — YYYY-MM-DD
- **What**: ...
- **Where**: ...
- **Design choice**: ...
```

---

### Car tracking backend (API, entities, policies) — 2025-03-12
- **What**: Backend entities (Car, EngineHoursReading, ServiceEvent), in-memory store, HTTP API with attribution (recorded_by, source), VIN format+checksum validation, policies: user cannot edit/delete business-recorded or device-recorded entries.
- **Where**: `backend/internal/domain/`, `backend/internal/store/`, `backend/internal/api/`, `backend/internal/vin/`, `backend/cmd/api/main.go`, `backend/migrations/*.sql`.
- **Design choice**: In-memory store for local dev; Postgres migrations provided for future. API uses `X-User-ID` header for user identity until auth is added. Update/delete handlers return 403 when entry source is not user.

### User app (Add car, Log service, Log engine hours, History, Car QR) — 2025-03-12
- **What**: Flutter screens: Home (list cars), Add car (VIN, make, model, year, odometer, optional engine hours), Car detail (service history + engine hours lists, “Recorded by you” vs “Recorded by business”), Log service, Log engine hours; Car QR (qr_flutter) with payload `kzrn:car:{id}`.
- **Where**: `user-app/lib/screens/`, `user-app/lib/models/`, `user-app/lib/services/api_client.dart`, `user-app/lib/app_router.dart`.
- **Design choice**: go_router for routes; ApiClient with configurable baseUrl and X-User-ID; simple forms with validation; history shows source label for data legitimacy.

### Business verification + timeline + engine-hours strategy — 2026-03-31
- **What**: Added business-verified backend endpoints for service events and engine-hours, timeline aggregation endpoints for owner and business flows, browser CORS middleware, CRM business workflow UI, persisted user-app settings, timeline-based car detail, selective QR templates, and partner-facing API docs plus engine-hours strategy docs.
- **Where**: `backend/internal/api/business.go`, `backend/internal/api/timeline.go`, `backend/internal/api/middleware.go`, `backend/cmd/api/main.go`, `crm/src/pages/home/ui.tsx`, `crm/src/shared/api/kzrnApi.ts`, `user-app/lib/services/app_settings.dart`, `user-app/lib/models/timeline_item.dart`, `user-app/lib/screens/settings_screen.dart`, `user-app/lib/screens/car_detail_screen.dart`, `docs/engine-hours-tracking.md`, `api-docs/openapi.yaml`.
- **Design choice**: Keep trust levels explicit through `source` and `business_id`; use business-specific endpoints so verified writes do not bypass owner edit/delete protections; use local settings in Flutter for API host/user identity to support development across emulators and devices.



### Service mobile app workflows + user mobile polish — 2026-03-31
- **What**: Implemented service mobile app business settings, QR payload/car-id lookup, car detail timeline, verified service submission, and verified engine-hours submission. Also improved user app with timeline filtering and raw selective-QR payload preview.
- **Where**: `service-app/lib/`, especially `service-app/lib/screens/`, `service-app/lib/services/api_client.dart`, `service-app/lib/services/app_settings.dart`; and `user-app/lib/screens/car_detail_screen.dart`.
- **Design choice**: Service app uses a mobile-friendly business flow built on the business API endpoints and accepts pasted QR payload JSON as a scanner-compatible fallback. User app exposes selective QR payloads and timeline filters so the owner can control visibility and inspect history more easily on mobile.
