# KZRN — Car Service Tracker (Car Diary) — Agent Context

This document is the single source of truth for project goals, core idea, and agent behavior. Agents must refer to it and must not contradict it unless the user explicitly confirms a change of goals or core idea.

---

## Core Idea (Do Not Change Without Explicit User Confirmation)

**KZRN is a car service tracker that acts as a car diary.** The main goal is to help users and businesses maintain car health, keep verifiable history (for resale or reuse), and provide legitimate data that can be sold or shared—**all data must be legit and not made up.**

- **Data integrity**: Every tracked event (engine hours, services, parts, oil, tires, repairs) must be attributable and verifiable where possible (e.g. service provider attestation, receipts, device/VIN linkage). Do not design or implement flows that allow fabricating or arbitrarily editing historical data without audit or business rules.
- **Value**: The system is valuable for (1) maintaining the car, (2) building a solid history for resale, and (3) selling or sharing that data as a product.

---

## Project Goals

1. **Track car health and history**
   - Engine hours
   - Services: repairs, part changes, oil changes, tire changes, and anything useful for maintenance
   - History suitable for resale and for data products

2. **Serve multiple consumers**
   - **Car owners** — primary: user app (mobile)
   - **Service business providers** — oil services, repair shops, spare parts shops: service app (mobile) + CRM (web)
   - **Third parties** — integrations via public API; document only possible interactions, not full core API

3. **Keep UX intuitive**
   - Broad age range and low technical skill
   - Car owners and business entities may not perform complex operations; always prefer simple, guided flows

4. **QR-based interaction**
   - User scans business QR → see services, book appointments
   - User scans another driver’s QR → see car details (e.g. for buying)
   - Business scans user QR → see allowed info, provide services; data written to DB for that user
   - Business scans car/user QR → e.g. VIN/car info for correct parts/services
   - Both sides can configure QR templates with **selective information** (what is visible when scanned)

5. **Environments**
   - Fully isolated: **development**, **staging**, **production** (separate configs, DBs, and deployment)

6. **Future-proofing**
   - Third-party authentication (e.g. Bank ID) is planned; no social/email-only assumption. Not to be implemented until partnerships exist; keep in design considerations only.

---

## Applications (Repos / Folders)

| App            | Purpose                         | Stack                    | Git |
|----------------|----------------------------------|--------------------------|-----|
| **User app**   | Car owners                      | Flutter (mobile)         | Own history in `user-app/` |
| **Service app**| Business staff (field)          | Flutter (mobile)         | Own history in `service-app/` |
| **CRM**        | Business back-office            | Vite + React, Tailwind, Ant Design, FCD | Own history in `crm/` |
| **Backend**    | APIs, business logic, data      | Go microservices         | Own history in `backend/` |
| **Super CRM**  | Support, analytics, ecosystem   | Web (stack TBD; align with ecosystem) | Own history in `super-crm/` |
| **API docs app** | Public API for third parties  | Web; documents **only possible integrations**, not full core API | Own or under `docs/` |

- **Single parent directory**, separate folders per app/backend; **no submodules** — each folder has its own git history.
- **Proxy**: Nginx. **Containers**: Docker. **DB**: PostgreSQL. **Assets**: S3 in production; local folder in dev. **Only open-source packages.**

---

## Agent Behavior

### When a prompt may conflict with project goals

- If the user’s request seems **against** the stated project goals (e.g. allowing fake data, removing verification, breaking isolation of environments), the agent must:
  - **Ask**: “This goes against [specific goal]. Is this intentional, or should we keep the current goal?”
  - Do not implement the conflicting change until the user confirms.

### When a prompt may change the core idea

- If the request would **change the core idea** (e.g. turning the product into something other than a car diary / service tracker, or relaxing “data must be legit”), the agent must:
  - **Ask**: “This would change the core idea of KZRN ([brief summary]). Is this an intentional pivot?”
  - Do not implement until the user confirms.

### After implementing new or researched logic

- **Document** the logic in the agents context (see rule on “Implementation documentation and learned skills”).
- When a **researched approach** is successfully implemented, **add or update a project skill** (or learned-skills doc) so future agents can reuse it. See `.cursor/rules/` and `docs/` for where to record this.

---

## Where to Find More

- **Project structure**: `docs/PROJECT_STRUCTURE.md`
- **Business logic (car, services, data integrity)**: `.cursor/skills/car-business-logic/`, `.cursor/rules/`
- **QR flows and templates**: `.cursor/skills/qr-flows/`
- **Tech stack and structure**: `.cursor/rules/` (Flutter, CRM FCD, Go microservices, envs); `.cursor/skills/go-microservices-structure/`, `.cursor/skills/crm-fcd/`
- **Learned skills / implementation log**: `docs/implementation-log.md`, `docs/learned-skills.md`, and `.cursor/skills/`
- **API for third parties**: Only document in the API docs app (or dedicated api-docs); keep core/internal APIs out of public docs.
