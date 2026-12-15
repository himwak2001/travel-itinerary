# Phased Release Roadmap

Each phase is shippable, independently testable, and adds a distinct layer of product value. A phase is only marked complete when its **Exit Criteria** and **CI/CD Gates** pass in production.

---

## Phase 0 — Foundation, Repo & CI/CD Skeleton (`v0.1.0-alpha`)
**Goal:** Establish industry-standard engineering hygiene, local Docker workflow, and green CI/CD pipelines before writing business features.

### Deliverables
* Monorepo structure (`frontend/`, `backend/`, `deploy/`, `.github/workflows/`, `docs/`).
* Backend skeleton: Spring Boot 3 (Java 21, Maven), PostgreSQL driver, Flyway (`V1__init.sql`), Spring Boot Actuator (`/actuator/health`), RFC-7807 `ProblemDetail` global exception handler, OpenAPI (`/swagger-ui.html`), Spotless + Checkstyle.
* Frontend skeleton: React + TypeScript + Vite + Tailwind CSS + ESLint + Prettier + Vitest + Playwright setup.
* Local `deploy/docker-compose.yml` running PostgreSQL 16 + Backend + Frontend.
* **GitHub Actions CI/CD & Branch Rulesets:**
  * `auto-draft-pr.yml`: Automatically opens a Draft PR -> `develop` on the first commit pushed to any `feature/*`, `fix/*`, or `chore/*` branch.
  * `ci.yml`: Runs staged Frontend & Backend checks on every push + outputs a single `ci-gate` status check required to merge into `develop`/`main`.
  * `deploy-develop.yml` & `deploy-main.yml`: Runs full validation, builds/scans Docker images (`ghcr.io`), and deploys to staging (`develop`) and production (`main`).

### Exit Criteria
* Creating a feature branch and pushing a commit auto-opens a Draft PR targeting `develop`, blocks merge until `ci-gate` is green, and merging to `develop` / `main` deploys the live health-checked app to Vercel + Render + Neon.

---

## Phase 1 — Core Door-to-Door Trip & Auth (`v1.0.0` MVP)
**Goal:** A complete, usable end-to-end trip planner from leaving home to returning home, with booking storage and interactive map sync.

### Features Included
* **Auth & Profile (FR-1):**
  * Cinematic split-screen Login / Signup UI in React.
  * JWT access tokens + HttpOnly refresh token rotation + Google/GitHub OAuth2 login.
  * User profile (home city, home currency, default pace).
* **Trip CRUD (FR-2.1):** Create/edit/archive trips with dates, origin, destination(s), and cover image.
* **Door-to-Door Segment Engine (FR-3.1 to FR-3.5):**
  * Full CRUD and drag-and-drop reordering for `FLIGHT`, `TRAIN`, `CAB`, `CAR_RENTAL`, `BUS_FERRY`, `STAY`, `SIGHTSEEING`, and `MEAL`.
  * Place autocomplete via **Photon/Nominatim** (cached in Caffeine).
* **Booking Vault & Travel Day View (FR-4):**
  * Structured PNR, flight/train number, platform/terminal, seat, hotel check-in/out, cancellation deadline, and ticket status.
  * Unified **Bookings & PNRs Tab** + mobile-friendly **Travel Day** cards with one-tap copy.
* **Interactive 2D/3D Map Sync (FR-5.1, FR-5.2):**
  * MapLibre GL JS rendering flight arcs, transit paths, hotel base pins, and numbered daily stops synced with timeline hover/click.

### Exit Criteria
* A user can sign up, plan a multi-day trip starting from home -> train/flight -> cab -> hotel -> tourist spots -> return home, store all PNRs, view the full route on the map, and access it on production URLs.

---

## Phase 2 — Immersive Travel Vibe, Live Pulse & Collaboration (`v1.1.0`)
**Goal:** Transform the app from a functional planner into an atmospheric, shareable experience that makes users feel like they are traveling.

### Features Included
* **Sensory Travel UX (FR-5.3 to FR-5.7):**
  * 3D Globe intro & smooth camera `flyTo` transitions across days and stops.
  * Dynamic destination atmosphere presets (color palettes & typography moods).
  * **Live Destination Pulse:** local clock, sunrise/sunset golden-hour countdown, 7-day **Open-Meteo** weather strip, and **Frankfurter** live currency rate.
  * Optional **Ambient Soundscape** toggle (Web Audio API loops).
* **Collaboration & Visual Travel Story (FR-2.2 to FR-2.4):**
  * Invite members with `OWNER`, `EDITOR`, `VIEWER` roles.
  * Public read-only **Visual Travel Story** (`/share/:slug`) with **Journey Playback Mode** (PNRs/private notes masked by default).

### Exit Criteria
* Opening a trip delivers a full sensory destination experience; multiple users can co-edit a trip; a public postcard story link can be shared safely without exposing private booking codes.

---

## Phase 3 — Smart Deterministic Engine & Budget Splitter (`v1.2.0`)
**Goal:** Deliver high-value "smart assistant" planning and financial tracking using 100% free algorithms and open data (zero AI fees).

### Features Included
* **Chain & Conflict Intelligence (FR-6.1):**
  * Missing hotel night alerts, unlinked airport/station transfer alerts, and tight-connection warnings using OSRM travel times.
* **Day Route Optimizer (FR-6.2):**
  * Nearest-Neighbor + 2-opt TSP route reordering via **OSRM Table API**, pinning fixed-time trains/flights/bookings.
* **Weather-Aware Swapper (FR-6.3):**
  * Flags `OUTDOOR` activities during Open-Meteo rain windows and suggests one-click swaps from the trip's **Rainy-Day Backup Pool**.
* **Hidden Gems Radar & Auto Packing (FR-6.4, FR-6.5):**
  * Nearby POI discovery around any stop via **OSM Overpass + Wikipedia Geosearch**.
  * Rule-based packing checklist driven by weather forecast, duration, and activity tags.
* **Multi-Currency Budget & Group Split (FR-7):**
  * Category budgets, ECB FX conversion via Frankfurter, and Splitwise-style minimum-transfer settlement calculator.

### Exit Criteria
* Users can optimize a cluttered sightseeing day in one click, catch missing nights/transfers automatically, discover nearby landmarks, and settle group trip expenses across currencies.

---

## Phase 4 — Offline Pocket Pass, Exports & Production Hardening (`v2.0.0`)
**Goal:** Make the app reliable in low-connectivity travel conditions (airplanes, tunnels, roaming off) and harden performance/security.

### Features Included
* **Offline-First PWA (FR-8.1):**
  * Service Worker + IndexedDB sync of active itineraries, PNRs, hotel addresses, packing checklists, and OSRM route summaries.
* **Exports (FR-8.2, FR-8.3):**
  * `.ics` calendar export for all flights, trains, stays, and timed tickets.
  * Print-optimized PDF itinerary sheet (`@media print`).
* **Hardening & Optimization (NFR-1 to NFR-3):**
  * Complete Playwright E2E test suite in CI.
  * Lighthouse audit optimization (`LCP < 2.5s`, bundle splitting, image compression).
  * Cold-start UX polish and Bucket4j rate-limit tuning.

### Exit Criteria
* Turning on airplane mode after loading a trip still allows viewing the full timeline, PNRs, hotel details, and packing list; Lighthouse Performance & Accessibility scores >= 90.
