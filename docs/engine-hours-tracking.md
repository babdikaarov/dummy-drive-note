# Engine Hours Tracking Strategy

KZRN must support **legit** engine-hours data across passenger cars, heavy-duty vehicles, and machinery. There is no single universal mobile-only source for total engine hours, so the platform needs a **tiered source model**.

## Core principle

Store every reading with:
- `source`: `user`, `service`, or `device`
- `user_id`
- `business_id` when applicable
- `recorded_at`
- optional evidence (future: photo, adapter/device metadata, receipt linkage)

This lets resale and data products distinguish between owner-reported, business-verified, and machine-assisted readings.

## Real-world source hierarchy

### 1. Business-verified engine hours
- Strongest near-term source without hardware partnerships.
- Recorded by service business after scanning the car/user QR.
- Best for resale trust and auditable history.
- Already implemented in backend via `POST /api/business/engine-hours`.

### 2. Owner-reported engine hours
- Needed because many vehicles and machines do not expose total hours to smartphones.
- Useful for personal maintenance, reminders, and continuity between visits.
- Should remain clearly labeled as owner-reported.
- Already implemented via `POST /api/engine-hours`.

### 3. Device-assisted capture (future)

#### Standard OBD-II / SAE J1979
- Standard OBD-II reliably exposes **runtime since engine start**.
- It does **not** universally expose **total lifetime engine hours** for passenger vehicles.
- Therefore mobile + generic ELM327 alone is not enough for a universal total-hours solution.

#### Heavy-duty / SAE J1939
- J1939 commonly exposes total engine hours and other stronger engine telemetry.
- This is the best path for trucks, buses, generators, and machinery where J1939 is present.
- Future integration should store adapter identity, protocol, and capture method.

#### BLE / OBD dongles
- Mobile apps can pair with BLE adapters for live reads.
- Feasible future flow:
  1. pair adapter
  2. detect protocol
  3. attempt engine-hours-capable query set
  4. save reading with `source=device`
  5. store adapter fingerprint and session metadata

## Scalable product recommendation

### MVP / near-term
- Owner-reported engine hours
- Business-verified engine hours
- Timeline labeling by source
- Service reminders derived from latest reading

### Next stage
- Add device-integration abstraction in backend and Flutter app:
  - `device_type`
  - `protocol` (`obd2`, `j1939`, `unknown`)
  - `device_id`
  - `raw_payload`
  - `confidence_level`
- Prefer BLE first because it is realistic for mobile.

### Advanced stage
- Vendor-specific integrations for fleets / machinery where total hours are available from OEM telematics.
- Keep this behind a provider abstraction because protocols differ heavily.

## Why this model fits KZRN

- Preserves the project goal that data must be **legit**.
- Works today without paid APIs or hardware vendors.
- Scales from consumer vehicles to trucks and machinery.
- Supports future device integrations without breaking the data model.
