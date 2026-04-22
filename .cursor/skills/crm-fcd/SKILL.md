---
name: crm-fcd
description: Feature-Sliced Design (FCD) for KZRN CRM (Vite + React). Use when structuring or adding features in the crm app.
---

# CRM — Feature-Sliced Design (FCD)

## Stack

Vite, React, Tailwind CSS, Ant Design. Open-source only.

## FCD Layers (top-down dependency)

1. **app** — App shell, providers, router.
2. **processes** — Multi-step flows (e.g. onboarding, complex wizards).
3. **pages** — Route-level screens; compose features and entities.
4. **features** — User-facing actions (e.g. “book appointment”, “scan QR”).
5. **entities** — Business entities (e.g. car, service, business).
6. **shared** — UI kit, utils, API client.

## Rules

- Upper layers can import lower layers; no circular deps.
- Slices within a layer are independent (no cross-import between slices).
- Keep features and entities small and focused.

## Example structure (crm/)

```
src/
  app/
  processes/
  pages/
  features/
  entities/
  shared/
```

Use Ant Design for components; Tailwind for layout and custom styling. Keep UX simple for low-skill business users.
