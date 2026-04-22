---
name: car-business-logic
description: Car diary and service tracker business logic — engine hours, services, parts, oil, tires, data integrity. Use when implementing or designing tracking, maintenance history, or verification of car/service data.
---

# Car Business Logic (KZRN)

## Purpose

KZRN is a car diary: track engine hours and all service events so data is **legit**, useful for maintenance, resale, and data products.

## What to Track

- **Engine hours** (from device or attested by service)
- **Services**: repairs, part changes, oil changes, tire changes, inspections, and any maintenance that affects car health or value
- **History**: sufficient for resale and for selling/sharing data

## Data Integrity (Mandatory)

- All data must be **attributable** (who recorded it, when, in what context).
- Prefer **verifiable** sources: e.g. service provider attestation, receipt reference, VIN/device linkage.
- Do **not** design flows that let users or businesses fabricate or arbitrarily edit historical records without business rules or audit.
- When adding new event types or APIs, ensure there is an actor and context (e.g. scan, appointment, receipt).

## Consumers

| Consumer | Apps | Needs |
|----------|------|--------|
| Car owner | User app | Log/view engine hours, services; share car profile (e.g. for resale); scan business/driver QR |
| Service business | Service app, CRM | Record services, look up car (e.g. VIN), manage appointments; scan user/car QR |
| Third party | Public API | Documented integrations only; no full core API exposure |

## UX Constraint

Flows must be **intuitive** for broad ages and low technical skill. Prefer simple, guided steps over complex logic in the UI.

## References

- AGENTS.md — goals and core idea
- `.cursor/rules/data-integrity.mdc`
- `docs/implementation-log.md` — for newly implemented logic
