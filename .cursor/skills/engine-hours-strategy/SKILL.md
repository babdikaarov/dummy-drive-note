---
name: engine-hours-strategy
description: Engine-hours capture strategy for KZRN across manual, service-verified, OBD-II, BLE, J1939, and machinery scenarios. Use when designing engine-hours features, integrations, validation, or data-source trust models.
---

# Engine Hours Strategy

## Use this when
- Designing engine-hours tracking in mobile, backend, or CRM
- Evaluating OBD/BLE/J1939 feasibility
- Deciding how to label trust and attribution for hour readings

## Rules
- Always store `source`, `user_id`, `recorded_at`, and `business_id` when applicable.
- Treat business-verified readings as stronger than owner-reported readings.
- Generic OBD-II should not be treated as a universal source of total lifetime engine hours.
- Prefer a provider abstraction for future device integrations.

## Source model
- `user`: owner-reported; acceptable for maintenance, weaker for resale trust
- `service`: business-verified; strongest practical MVP path
- `device`: future adapter or OEM-derived reading; requires metadata

## Standards summary
- **OBD-II / J1979**: runtime since start is commonly available; total engine hours are not universally available.
- **J1939**: strong path for total engine hours in heavy-duty vehicles and machinery.
- **BLE adapters**: good mobile transport layer, not a guarantee of data availability.

## Recommended implementation path
1. MVP: manual + business-verified readings
2. Next: BLE/device integration abstraction
3. Later: OEM/fleet integrations where available

## Reference
- `docs/engine-hours-tracking.md`
