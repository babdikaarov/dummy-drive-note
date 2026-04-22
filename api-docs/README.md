# KZRN API Docs

This directory documents the **public integration surface** for partners and third parties. It intentionally excludes the full internal core API.

## Current public-facing concepts
- Car lookup by shared QR-derived identifier (future controlled exposure)
- Read selected car profile fields depending on QR template
- Submit service and maintenance records as an authorized business
- Submit verified engine-hours readings as an authorized business
- Read timeline/history for authorized business workflows

## Current local implementation status
The current backend already exposes local development endpoints for owner and business workflows. The long-term public API should be a narrower, partner-safe subset with stronger auth and scope controls.

See `openapi.yaml` for the initial documented surface.
