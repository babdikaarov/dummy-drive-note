---
name: qr-flows
description: QR code interaction flows between users and businesses — scanning, templates, selective information. Use when implementing QR generation, scanning, or configurable visibility of data.
---

# QR Code Flows (KZRN)

## Roles

- **User** (car owner): User app. Can scan business QR or another driver’s QR; has own QR (car/user profile).
- **Business** (service/parts): Service app + CRM. Can scan user QR or car QR; has business QR.

## Flows

### User scans business QR

- See business profile, services, optionally book appointments.
- Data written to DB as needed (e.g. “user X viewed business Y”).

### User scans another driver’s QR

- See **car details** that the other party chose to expose (e.g. for resale). Respect selective-information templates.

### Business scans user QR

- See **selective information** the user allowed (e.g. car list, VIN, service history summary).
- Can offer services/parts; actions (e.g. “service performed”) written to DB for that user/car.

### Business scans car/user QR (e.g. VIN)

- Get car info (VIN, model, etc.) to suggest correct parts or services.
- Any service performed is recorded with attribution (business, user, timestamp).

## QR Templates (Selective Information)

- **Both** users and businesses can **configure templates**: which data is visible when their QR is scanned.
- Implement templates as a set of allowed “views” or fields per template (e.g. “resale” template: make, model, year, last service date only).
- Do not expose full PII or full history unless the template allows it.

## Implementation Notes

- Mobile: use Flutter QR libraries (open-source). Backend: endpoints that return only the allowed subset of data for a given QR/template.
- Always tie scans to an actor and context for data integrity (see car-business-logic skill).
