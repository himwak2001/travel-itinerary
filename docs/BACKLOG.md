# Jira-Style Backlog & GitHub Projects Workflow (`100% Free`)

Instead of paying for Jira, this project uses **GitHub Issues + GitHub Projects (v2) + GitHub Actions**—giving you structured ticket IDs, small Fibonacci estimations (`1–3 pts` max), milestones, and an automated 6-column Kanban workflow at **\$0 cost**.

---

## 1. Workflow Columns (GitHub Projects v2 Status Field)

Configure a GitHub Project (`Travel Itinerary Roadmap`) with these exact **6 Status columns**:

| Column | Meaning | How It Moves (Manual / Automated) |
| :--- | :--- | :--- |
| **`Open`** | Newly logged ticket not yet groomed | Default on Issue creation |
| **`Ready`** | Groomed, estimated, dependencies met; ready to pull | Move manually or apply label `status:ready` |
| **`In Progress`** | Active feature branch / Draft PR opened referencing `VOY-XXX` | **Automated** when Draft PR opens |
| **`Review`** | `ci-gate` green and PR marked *Ready for review* | **Automated** when PR changes from Draft $\rightarrow$ Ready |
| **`Done / Resolved`** | PR merged into `develop` / `main` & verified | **Automated** on PR merge / Issue closed as `completed` |
| **`Cancelled`** | Descoped, duplicate, or won't fix | **Automated** on Issue closed as `not_planned` |

### Estimation Policy (Small Increments Only — Max `3 pts`)
Every ticket is intentionally sliced so it can be completed, tested, and reviewed in a single focused session:
* **`1 pt`** (~1–2h): Config, small UI component, or simple query/migration
* **`2 pts`** (~2.5–3.5h): Self-contained API endpoint, UI screen/modal, or CI job
* **`3 pts`** (~4–5h): Complex algorithm, stateful UI interaction, or security/integration flow

---

## 2. Ordered Backlog (`VOY-001` $\rightarrow$ `VOY-060` — 60 Tickets / 139 Pts)

### Phase 0 — Foundation, Repo & CI/CD (`v0.1.0-alpha`) — *10 Tickets, 21 pts*

#### `VOY-001` — Initialize Monorepo Structure, GitFlow Branches & Editor Config
* **Phase:** Phase 0 | **Area:** `area:infra` | **Priority:** `P0-Critical` | **Estimate:** `2 pts` (~3h) | **Depends On:** None
* **Description:** Initialize the Git repository with `main` (production) and `develop` (staging) branches, create the top-level monorepo directories (`frontend/`, `backend/`, `deploy/`, `.github/workflows/`, `docs/`, `scripts/`), and configure a unified root `.gitignore` (Java/Maven, Node/Vite, IDE, OS, `.env` secrets) and `.editorconfig` for consistent formatting across tools.
* **Acceptance Criteria:**
  * Both `main` and `develop` branches exist locally and on GitHub with `develop` set as the default integration target for PRs.
  * `.gitignore` excludes `target/`, `node_modules/`, `dist/`, `.env*` (except `.env.example`).
  * Root `README.md` documents repo layout and local prerequisites.

#### `VOY-002` — Add Local Docker Compose for PostgreSQL 16 & Environment Template
* **Phase:** Phase 0 | **Area:** `area:infra` | **Priority:** `P0-Critical` | **Estimate:** `2 pts` (~2.5h) | **Depends On:** `VOY-001`
* **Description:** Create `deploy/docker-compose.yml` defining a PostgreSQL 16 Alpine container with named persistent volume, port mapping (`5432`), and `pg_isready` healthcheck, along with `.env.example` documenting all required local environment variables (DB URL/credentials, JWT secret placeholders, OAuth2 client IDs).
* **Acceptance Criteria:**
  * `docker compose -f deploy/docker-compose.yml up -d` brings PostgreSQL to `healthy` status within 10 seconds.
  * Stopping and restarting the container preserves database data via the named volume.
  * `.env.example` contains zero real secrets and documents every variable needed by backend and frontend.

#### `VOY-003` — Bootstrap Spring Boot 3 Backend Skeleton with Actuator & Flyway
* **Phase:** Phase 0 | **Area:** `area:backend` | **Priority:** `P0-Critical` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-002`
* **Description:** Generate the Maven-based Spring Boot 3 (Java 21) application in `backend/` (`com.voyageur`) including `spring-boot-starter-web`, `spring-boot-starter-data-jpa`, `spring-boot-starter-validation`, `spring-boot-starter-actuator`, `postgresql`, `flyway-core`, and `caffeine`. Configure `application.yml` with env-driven datasource properties and create `V1__init.sql` establishing schema metadata/extensions.
* **Acceptance Criteria:**
  * `./mvnw spring-boot:run` starts cleanly against local Docker PostgreSQL and applies `V1__init.sql`.
  * `GET /actuator/health` returns `200 OK` with `{"status":"UP"}`.
  * Sensitive actuator endpoints remain disabled/unexposed by default.

#### `VOY-004` — Configure ProblemDetail Handler, OpenAPI Docs, Spotless & Checkstyle
* **Phase:** Phase 0 | **Area:** `area:backend` | **Priority:** `P1-High` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-003`
* **Description:** Add industry-standard backend hygiene: a `@RestControllerAdvice` global exception handler returning RFC-7807 `ProblemDetail` payloads with trace/correlation IDs (`X-Request-Id` MDC filter), `springdoc-openapi-starter-webmvc-ui` for interactive Swagger docs, plus Maven **Spotless** (Google Java Format) and **Checkstyle** plugins so code quality is enforced automatically.
* **Acceptance Criteria:**
  * Invalid requests return structured `application/problem+json` responses without leaking stack traces.
  * `/swagger-ui.html` and `/v3/api-docs` render cleanly in `dev` profile.
  * `./mvnw spotless:check checkstyle:check` passes with zero violations.

#### `VOY-005` — Create Multi-Stage Backend Dockerfile & Testcontainers Base Setup
* **Phase:** Phase 0 | **Area:** `area:backend` | **Priority:** `P0-Critical` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-003`
* **Description:** Author an optimized multi-stage `backend/Dockerfile` (`eclipse-temurin:21-jdk-alpine` build stage $\rightarrow$ `eclipse-temurin:21-jre-alpine` non-root runtime stage with JVM heap/tiering flags suitable for 512 MB containers) and configure a reusable `AbstractIntegrationTest` class using **Testcontainers (`postgres:16-alpine`)** with JaCoCo coverage reporting.
* **Acceptance Criteria:**
  * `docker build -t voyageur-backend backend/` succeeds and runs as a non-root user.
  * `./mvnw verify` executes at least one Testcontainers integration test verifying Flyway migration + `/actuator/health`.

#### `VOY-006` — Bootstrap React + TypeScript + Vite + Tailwind + Linting Skeleton
* **Phase:** Phase 0 | **Area:** `area:frontend` | **Priority:** `P0-Critical` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-001`
* **Description:** Scaffold the React 18+ TypeScript project in `frontend/` using Vite, Tailwind CSS (with design-token CSS variables for theming), ESLint (strict TypeScript + React Hooks rules), Prettier, and path aliases (`@/`). Add `deploy/vercel.json` with SPA rewrite rules and baseline security headers.
* **Acceptance Criteria:**
  * `npm run lint`, `npm run format:check`, `npm run typecheck`, and `npm run build` pass cleanly.
  * Production `dist/` bundle builds without warnings.

#### `VOY-007` — Configure Frontend Router, TanStack Query, Vitest & Health Banner
* **Phase:** Phase 0 | **Area:** `area:frontend` | **Priority:** `P1-High` | **Estimate:** `2 pts` (~2.5h) | **Depends On:** `VOY-006`, `VOY-003`
* **Description:** Set up React Router v6/v7, TanStack Query (`QueryClient` with smart retry/backoff for cold starts), Vitest + React Testing Library, and a typed API client (`VITE_API_BASE_URL`). Create a temporary Landing/Health view displaying live backend connectivity status from `/actuator/health`.
* **Acceptance Criteria:**
  * `npm test` runs and passes unit tests for the API health hook using mocked fetch.
  * Running frontend + backend locally displays a live green *"Engine Connected"* indicator.

#### `VOY-008` — Implement Auto-Draft PR & Staged CI Pipeline (`ci.yml` + `ci-gate`)
* **Phase:** Phase 0 | **Area:** `area:cicd` | **Priority:** `P0-Critical` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-004`, `VOY-005`, `VOY-007`
* **Description:** Create `.github/workflows/auto-draft-pr.yml` (on first commit push to `feature/*`, `fix/*`, `chore/*`, auto-creates a Draft PR targeting `develop`) and `.github/workflows/ci.yml` using `concurrency`, `dorny/paths-filter`, sequential GitLab-style jobs (`be-validate` $\rightarrow$ `be-test` $\rightarrow$ `be-security`; `fe-validate` $\rightarrow$ `fe-test` $\rightarrow$ `fe-security` $\rightarrow$ `fe-build`), and a final `ci-gate` job.
* **Acceptance Criteria:**
  * Pushing a commit to a new `feature/*` branch automatically opens a Draft PR targeting `develop`.
  * Every subsequent push runs `ci.yml` and outputs `ci-gate` status cleanly regardless of which folder changed.

#### `VOY-009` — Implement Staging (`develop`) & Production (`main`) Deploy Pipelines
* **Phase:** Phase 0 | **Area:** `area:cicd` | **Priority:** `P0-Critical` | **Estimate:** `3 pts` (~5h) | **Depends On:** `VOY-008`
* **Description:** Create `.github/workflows/deploy-develop.yml` (`on: push: branches: [develop]`) and `.github/workflows/deploy-main.yml` (`on: push: branches: [main]`) plus `deploy/render.yaml`. Each runs full FE+BE stages unconditionally, builds & pushes the backend Docker image to `ghcr.io` with Trivy scan, triggers Render + Vercel deployments, and polls `/actuator/health` until `UP`.
* **Acceptance Criteria:**
  * Merging to `develop` deploys staging (Vercel preview/staging + Render + Neon branch/DB) and passes smoke check.
  * Merging `develop` $\rightarrow$ `main` deploys production cleanly.

#### `VOY-010` — Configure GitHub Projects v2 Board Automation & Branch Rulesets
* **Phase:** Phase 0 | **Area:** `area:cicd` | **Priority:** `P1-High` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-008`
* **Description:** Document and configure GitHub Branch Rulesets on `develop` and `main` (require PR, require `ci-gate`, require up-to-date branch, block force-push/direct-push) and set up the free 6-column GitHub Project (`Open`, `Ready`, `In Progress`, `Review`, `Done / Resolved`, `Cancelled`) with workflow automations on PR/Issue events.
* **Acceptance Criteria:**
  * Draft PRs cannot be merged until marked Ready for review and `ci-gate` passes.
  * Opening, readying, and merging a PR automatically updates the linked Issue's Project column.

---

### Phase 1 — Core Door-to-Door Trip & Auth MVP (`v1.0.0`) — *19 Tickets, 46 pts*

#### `VOY-011` — Add Flyway `V2__users_auth.sql` Migration & User/Token Entities
* **Phase:** Phase 1 | **Area:** `area:backend` | **Priority:** `P0-Critical` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-003`
* **Description:** Write `V2__users_auth.sql` creating `users` (UUID PK, email unique, password_hash nullable for OAuth-only, display_name, avatar_url, home_city, home_currency, travel_pace, auth_provider, timestamps) and `refresh_tokens` (token_hash, family_id, expires_at, revoked_at, user_id FK). Implement JPA entities and Spring Data repositories.
* **Acceptance Criteria:**
  * Flyway applies `V2__users_auth.sql` cleanly in Testcontainers PostgreSQL.
  * Unique email constraint and cascading indexes on `refresh_tokens(user_id, family_id)` are verified.

#### `VOY-012` — Implement Registration, Login & Password Hashing Service
* **Phase:** Phase 1 | **Area:** `area:backend` | **Priority:** `P0-Critical` | **Estimate:** `3 pts` (~4.5h) | **Depends On:** `VOY-011`
* **Description:** Implement `AuthService` and `/api/v1/auth/register` & `/api/v1/auth/login` endpoints using Spring Security `BCryptPasswordEncoder` (strength 12), Bean Validation (`@Email`, password complexity), and duplicate-email conflict (`409 ProblemDetail`) handling.
* **Acceptance Criteria:**
  * Passwords are never stored or logged in plaintext.
  * Invalid credentials return `401`; duplicate email returns `409`; unit & MockMvc tests pass.

#### `VOY-013` — Implement Stateless JWT Filter & Refresh Token Rotation
* **Phase:** Phase 1 | **Area:** `area:backend` | **Priority:** `P0-Critical` | **Estimate:** `3 pts` (~5h) | **Depends On:** `VOY-012`
* **Description:** Configure Spring Security 6 stateless `SecurityFilterChain`, short-lived JWT access token generation/validation (15-min TTL), `JwtAuthenticationFilter`, and `/api/v1/auth/refresh` + `/api/v1/auth/logout` setting `HttpOnly`, `Secure`, `SameSite=Lax` cookies with family-based refresh-token rotation and reuse detection.
* **Acceptance Criteria:**
  * Presenting an already-rotated refresh token revokes the entire token family (`401`).
  * Protected endpoints reject missing/expired JWTs with `401`.

#### `VOY-014` — Integrate Google & GitHub OAuth2 Login Flow
* **Phase:** Phase 1 | **Area:** `area:backend` | **Priority:** `P1-High` | **Estimate:** `3 pts` (~4.5h) | **Depends On:** `VOY-013`
* **Description:** Configure `spring-boot-starter-oauth2-client` for Google and GitHub providers with a custom `OAuth2SuccessHandler` that upserts the user by verified email/provider ID, issues a refresh cookie + short-lived exchange/access token, and redirects cleanly to the React callback route.
* **Acceptance Criteria:**
  * Existing email user logging in via OAuth2 links cleanly without creating duplicate accounts.
  * Disabled/missing OAuth env vars in local dev do not crash application boot.

#### `VOY-015` — Build User Profile API (`/api/v1/users/me`)
* **Phase:** Phase 1 | **Area:** `area:backend` | **Priority:** `P1-High` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-013`
* **Description:** Implement `GET /api/v1/users/me` and `PATCH /api/v1/users/me` allowing authenticated users to view and update display name, home city/airport/station, preferred ISO currency code (e.g., `INR`, `USD`, `EUR`), and default travel pace (`RELAXED`, `BALANCED`, `PACKED`).
* **Acceptance Criteria:**
  * Currency codes are validated against ISO-4217; responses exclude sensitive password/token fields.
  * Integration tests verify partial updates persist correctly.

#### `VOY-016` — Build Cinematic Travel Login & Registration UI
* **Phase:** Phase 1 | **Area:** `area:frontend` | **Priority:** `P0-Critical` | **Estimate:** `3 pts` (~4.5h) | **Depends On:** `VOY-007`, `VOY-012`, `VOY-014`
* **Description:** Design and build a split-screen travel-themed Login & Register experience in React featuring evocative destination imagery, glassmorphic form cards, `react-hook-form` + `zod` validation, password visibility toggle, and Google/GitHub OAuth2 buttons.
* **Acceptance Criteria:**
  * Form shows clear field-level validation and server `ProblemDetail` errors.
  * Responsive layout renders cleanly on mobile (375px) and desktop (1440px); component tests pass.

#### `VOY-017` — Implement Frontend Auth Context, Protected Routes & Silent Refresh
* **Phase:** Phase 1 | **Area:** `area:frontend` | **Priority:** `P0-Critical` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-016`, `VOY-013`
* **Description:** Build `AuthProvider` holding the short-lived access token in memory (never `localStorage`), an OAuth2 `/auth/callback` handler, `<ProtectedRoute>` wrapper, and a single-flight HTTP client interceptor that silently refreshes expired tokens via cookie before retrying failed `401` requests.
* **Acceptance Criteria:**
  * Concurrent `401` responses trigger only one `/auth/refresh` call.
  * Reloading the browser restores session cleanly via refresh cookie; logout clears state and redirects.

#### `VOY-018` — Add Flyway `V3__trips.sql` & Trip CRUD API
* **Phase:** Phase 1 | **Area:** `area:backend` | **Priority:** `P0-Critical` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-013`
* **Description:** Create `V3__trips.sql` (`trips` table with UUID PK, owner_id FK, title, origin_name, origin_lat/lng, primary_destination, start_date, end_date, cover_image_url, theme_preset, status `PLANNING/ACTIVE/COMPLETED/ARCHIVED`, notes) and REST endpoints (`POST`, `GET` paginated, `GET /{id}`, `PATCH /{id}`, `POST /{id}/duplicate`, `DELETE /{id}`) enforcing owner access.
* **Acceptance Criteria:**
  * Date validation rejects `end_date < start_date` with `400`.
  * Accessing another user's trip returns `403`/`404` in integration tests.

#### `VOY-019` — Build Trip Dashboard UI & Cold-Start Warmup Indicator
* **Phase:** Phase 1 | **Area:** `area:frontend` | **Priority:** `P0-Critical` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-017`, `VOY-018`
* **Description:** Create the authenticated Trip Dashboard displaying upcoming, active, and archived trip cards with countdown badges, cover imagery, and quick actions (open, duplicate, archive, delete). Include a friendly *"Waking up your travel engine…"* progress banner if initial API ping exceeds 2.5 seconds (Render free-tier cold start).
* **Acceptance Criteria:**
  * Dashboard handles loading, cold-start delay, empty onboarding state, and populated grids smoothly.

#### `VOY-020` — Build Create & Edit Trip Wizard Modal
* **Phase:** Phase 1 | **Area:** `area:frontend` | **Priority:** `P0-Critical` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-019`, `VOY-024`
* **Description:** Build a multi-step or clean modal wizard to create/edit trips: trip title, home origin city (pre-filled from user profile), primary destination (via Place Autocomplete), date range picker, and cover/theme selector.
* **Acceptance Criteria:**
  * Submitting creates the trip via TanStack Query mutation, invalidates dashboard cache, and navigates directly into the new trip workspace.

#### `VOY-021` — Add Flyway `V4__segments.sql` & Unified Door-to-Door Domain Model
* **Phase:** Phase 1 | **Area:** `area:backend` | **Priority:** `P0-Critical` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-018`
* **Description:** Create `V4__segments.sql` (`trip_segments` table) modeling the full door-to-door journey: `segment_type` (`FLIGHT`, `TRAIN`, `BUS`, `FERRY`, `CAB`, `CAR_RENTAL`, `LOCAL_TRANSIT`, `STAY`, `SIGHTSEEING`, `EXPERIENCE`, `MEAL`), origin/destination names + coordinates, start/end timestamps + IANA timezones, `sort_order`, `day_index`, `environment` (`INDOOR`/`OUTDOOR`/`MIXED`), `energy_level`, `booking_status`, `cost_amount`, `cost_currency`, and structured `booking_details` JSONB (PNR, flight/train no., terminal/platform, coach/seat, room type, cancellation deadline, contact).
* **Acceptance Criteria:**
  * Flyway applies `V4__segments.sql` cleanly; Jackson maps typed polymorphic/record `BookingDetails` DTOs cleanly to/from PostgreSQL JSONB.

#### `VOY-022` — Implement Door-to-Door Segment CRUD & Reorder API
* **Phase:** Phase 1 | **Area:** `area:backend` | **Priority:** `P0-Critical` | **Estimate:** `3 pts` (~4.5h) | **Depends On:** `VOY-021`
* **Description:** Implement `/api/v1/trips/{tripId}/segments` (`POST`, `GET` sorted chronologically by `day_index` + `sort_order`, `PATCH /{segId}`, `DELETE /{segId}`) and `PATCH /api/v1/trips/{tripId}/segments/reorder` for atomic drag-and-drop ordering within or across trip days.
* **Acceptance Criteria:**
  * Reorder transaction updates `day_index` and `sort_order` atomically without index collisions.
  * Segment timestamps/dates are validated against trip ownership; integration tests pass.

#### `VOY-023` — Implement Bookings Vault & Cancellation-Deadline Query API
* **Phase:** Phase 1 | **Area:** `area:backend` | **Priority:** `P1-High` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-022`
* **Description:** Implement `GET /api/v1/trips/{tripId}/bookings` returning all transit and stay segments that have booking statuses/PNRs, enriched with computed `cancellationUrgency` flags (`URGENT_48H`, `UPCOMING_7D`, `NONE`) and grouped by category (`TRANSIT`, `STAYS`, `TICKETS`).
* **Acceptance Criteria:**
  * Unit tests verify urgency calculations across timezones; endpoint only returns bookings for authorized trip members.

#### `VOY-024` — Build Cached Place Autocomplete Proxy (Photon + Nominatim)
* **Phase:** Phase 1 | **Area:** `area:backend` | **Priority:** `P1-High` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-003`
* **Description:** Implement `GET /api/v1/places/search?q=&lat=&lon=` calling **Photon (Komoot)** with automatic fallback to **Nominatim** (with compliant `User-Agent` header), backed by a 24-hour **Caffeine** cache normalized to `(placeId, name, city, country, lat, lng, category)`.
* **Acceptance Criteria:**
  * Mocked HTTP tests verify Photon parsing, Nominatim fallback on 5xx/timeout, and Caffeine cache hit on repeated queries.

#### `VOY-025` — Build Day-by-Day Chronological Timeline UI with Drag-and-Drop
* **Phase:** Phase 1 | **Area:** `area:frontend` | **Priority:** `P0-Critical` | **Estimate:** `3 pts` (~5h) | **Depends On:** `VOY-020`, `VOY-022`
* **Description:** Build the core Trip Workspace split view: left scrollable Day-by-Day timeline using `@dnd-kit` so users can reorder segments within a day or drag stops between days with optimistic UI updates, distinct visual cards per segment category (Transit, Stay, Sightseeing, Meal), and day selector tabs (`All Days`, `Day 1..N`).
* **Acceptance Criteria:**
  * Reordering sends `PATCH .../reorder`, updates optimistically, and rolls back cleanly on network error.

#### `VOY-026` — Build Typed Segment Creation & Editing Drawer Forms
* **Phase:** Phase 1 | **Area:** `area:frontend` | **Priority:** `P0-Critical` | **Estimate:** `3 pts` (~4.5h) | **Depends On:** `VOY-025`, `VOY-024`
* **Description:** Build a responsive slide-over drawer for adding/editing any door-to-door leg with dynamic form sections based on `segment_type`:
  * *Transit (Flight/Train/Bus/Cab/Rental):* origin/destination autocomplete, carrier/train no., PNR, terminal/platform, seat/coach, departure/arrival times.
  * *Stay (Hotel/Hostel):* property search, check-in/out, confirmation ID, room type, free-cancellation deadline, contact.
  * *Sightseeing/Meal:* place search, time window, ticket status, indoor/outdoor & energy tags.
* **Acceptance Criteria:**
  * Users can log an entire home-to-home itinerary without leaving the workspace; Zod validates times and required fields.

#### `VOY-027` — Build Bookings & PNRs Vault Tab with Filter & One-Tap Copy
* **Phase:** Phase 1 | **Area:** `area:frontend` | **Priority:** `P1-High` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-023`, `VOY-025`
* **Description:** Add a dedicated **Bookings & PNRs** tab inside the trip workspace summarizing all flights, trains, cabs, hotels, and pre-booked tickets with status pills (`Booked`, `Waitlisted`, `To Book`), cancellation deadline warning badges, and one-tap clipboard copy for PNRs and addresses.
* **Acceptance Criteria:**
  * Filtering by category (`All`, `Transit`, `Stays`, `Tickets`) and copying confirmation codes show toast feedback.

#### `VOY-028` — Build Mobile-First "Travel Day" Boarding-Pass Mode
* **Phase:** Phase 1 | **Area:** `area:frontend` | **Priority:** `P1-High` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-027`
* **Description:** Create a focused **Travel Day** view designed for phone screens while on the move: highlights *"Happening Now"* and *"Up Next"* as sleek boarding-pass/hotel-key cards showing gate/platform, seat, PNR, check-in code, and a one-tap *"Open in Maps"* deep link.
* **Acceptance Criteria:**
  * Automatically selects today's trip day when active (or Day 1 when previewing) with large touch-friendly controls.

#### `VOY-029` — Integrate MapLibre GL JS with Bi-Directional Timeline Sync
* **Phase:** Phase 1 | **Area:** `area:frontend` | **Priority:** `P0-Critical` | **Estimate:** `3 pts` (~5h) | **Depends On:** `VOY-025`
* **Description:** Mount **MapLibre GL JS** (with free OpenFreeMap/OSM vector tiles) in the right pane of the Trip Workspace. Render numbered markers for daily stops and connect hovering/clicking timeline cards to map pin highlights/panning, and clicking map pins to scroll/highlight the matching timeline card.
* **Acceptance Criteria:**
  * Switching days auto-fits map bounds to that day's coordinates (`fitBounds`).
  * Bi-directional selection works smoothly with zero console errors or memory leaks on unmount.

---

### Phase 2 — Immersive Travel Vibe & Collaboration (`v1.1.0`) — *11 Tickets, 23 pts*

#### `VOY-030` — Upgrade MapLibre to 3D Globe Intro & Camera `flyTo` Transitions
* **Phase:** Phase 2 | **Area:** `area:frontend` | **Priority:** `P1-High` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-029`
* **Description:** Enable MapLibre globe projection on initial trip open, zooming smoothly from earth view down to the trip's origin/destination, and animate camera `flyTo` transitions with subtle pitch/bearing when stepping between stops or switching days.
* **Acceptance Criteria:**
  * Respects `prefers-reduced-motion` by falling back to instant camera jumps when reduced motion is enabled.

#### `VOY-031` — Render Distinct Map Layers by Segment Type (Arcs, Rail, Routes, Stays)
* **Phase:** Phase 2 | **Area:** `area:frontend` | **Priority:** `P1-High` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-029`
* **Description:** Style the trip map like a custom travel atlas: curved great-circle GeoJSON arcs for `FLIGHT`, dashed line layers for `TRAIN`/`BUS`/`FERRY`, solid colored lines for local transfers, distinct home-base icons for `STAY`, and numbered pins for `SIGHTSEEING`/`MEAL`.
* **Acceptance Criteria:**
  * Interactive legend lets users toggle layers (`Flights`, `Transit`, `Stays`, `Sightseeing`) independently.

#### `VOY-032` — Implement Dynamic Destination Atmosphere Theme Presets
* **Phase:** Phase 2 | **Area:** `area:frontend` | **Priority:** `P2-Medium` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-020`
* **Description:** Build 5 curated CSS-variable theme presets (*Sakura Paper*, *Mediterranean Sun*, *Alpine Slate*, *Desert Dusk*, *Tropical Lagoon*) that shift typography accents, card surfaces, map tint, and trip banner styling dynamically per trip.
* **Acceptance Criteria:**
  * All 5 presets maintain WCAG AA text contrast and persist per trip via `theme_preset`.

#### `VOY-033` — Build Optional Web Audio Ambient Soundscape Player
* **Phase:** Phase 2 | **Area:** `area:frontend` | **Priority:** `P2-Medium` | **Estimate:** `2 pts` (~2.5h) | **Depends On:** `VOY-032`
* **Description:** Add an unobtrusive header audio toggle playing lightweight, bundled royalty-free ambient loops (e.g., *Station & Rain*, *Coastal Breeze*, *Mountain Wind*, *Café Hum*) via Web Audio API with smooth fade-in/out and volume slider. Strictly muted by default.
* **Acceptance Criteria:**
  * Audio never auto-plays before user click; pausing/unmounting cleanly stops audio streams.

#### `VOY-034` — Implement Open-Meteo Forecast & Sunrise/Sunset Service
* **Phase:** Phase 2 | **Area:** `area:backend` | **Priority:** `P1-High` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-003`
* **Description:** Build `WeatherService` querying **Open-Meteo** (keyless, free) for 7-day forecast, precipitation probability, min/max temperature, weather codes, sunrise/sunset times, and destination IANA timezone, cached for 3 hours in Caffeine keyed by rounded `(lat, lng)`.
* **Acceptance Criteria:**
  * WireMock unit tests verify JSON mapping, Caffeine caching, and graceful degradation if Open-Meteo is unreachable.

#### `VOY-035` — Implement Frankfurter FX Service & Trip Pulse Endpoint
* **Phase:** Phase 2 | **Area:** `area:backend` | **Priority:** `P1-High` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-034`, `VOY-018`
* **Description:** Build `CurrencyService` calling **Frankfurter API** (ECB rates, keyless, 12h Caffeine cache) and expose `GET /api/v1/trips/{tripId}/pulse` combining destination local timezone, sunrise/sunset, 7-day weather forecast, and live exchange rate between user's home currency and destination currency.
* **Acceptance Criteria:**
  * Handles same-currency trips (`1.0` rate without external call) and unsupported currencies gracefully.

#### `VOY-036` — Build Live Destination Pulse Header Widget
* **Phase:** Phase 2 | **Area:** `area:frontend` | **Priority:** `P1-High` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-035`, `VOY-025`
* **Description:** Render a compact, tactile **Destination Pulse** strip in the trip header showing live destination local time (ticking per minute), golden-hour/sunset countdown, today's weather icon & temp range, and an inline mini currency converter.
* **Acceptance Criteria:**
  * Typing an amount in the quick FX box instantly converts using the live cached rate.

#### `VOY-037` — Add Flyway `V5__collaborators_shares.sql` & Invite API
* **Phase:** Phase 2 | **Area:** `area:backend` | **Priority:** `P1-High` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-018`
* **Description:** Create `V5__collaborators_shares.sql` (`trip_collaborators` with `OWNER`/`EDITOR`/`VIEWER` role + invite status/token, and `trip_shares` with unique `slug`, `is_enabled`, `hide_sensitive_bookings`) and implement invite creation, acceptance (`/api/v1/invites/{token}/accept`), role updates, and member removal endpoints.
* **Acceptance Criteria:**
  * Inviting an existing user or generating an invite link enforces `OWNER`-only permissions.

#### `VOY-038` — Enforce Collaborative RBAC & Public Share Slug API
* **Phase:** Phase 2 | **Area:** `area:backend` | **Priority:** `P0-Critical` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-037`, `VOY-022`
* **Description:** Update Trip & Segment authorization checks via a dedicated `TripAuthorizationService` (`@PreAuthorize`) supporting `OWNER`, `EDITOR`, and `VIEWER` roles, and implement unauthenticated `GET /api/v1/public/trips/{slug}` returning a sanitized read-only DTO that masks PNRs, phone numbers, and private notes when `hide_sensitive_bookings = true`.
* **Acceptance Criteria:**
  * Integration tests confirm `VIEWER` gets `403` on mutations and public endpoint never leaks masked booking fields.

#### `VOY-039` — Build Collaborator Invite & Share Settings Modal
* **Phase:** Phase 2 | **Area:** `area:frontend` | **Priority:** `P1-High` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-038`, `VOY-025`
* **Description:** Add a **Share & Crew** modal in the trip header allowing owners to invite friends by link/email, change member roles (`Editor` / `Viewer`), remove members, and toggle the public **Visual Travel Story** link (with privacy toggle for hiding PNRs).
* **Acceptance Criteria:**
  * Non-owners see read-only member list; `VIEWER` users see edit/drag controls cleanly disabled across the workspace.

#### `VOY-040` — Build Public Visual Travel Story (`/share/:slug`) & Journey Playback
* **Phase:** Phase 2 | **Area:** `area:frontend` | **Priority:** `P1-High` | **Estimate:** `3 pts` (~5h) | **Depends On:** `VOY-038`, `VOY-030`, `VOY-031`
* **Description:** Build an unauthenticated magazine-style public route `/share/:slug` presenting the trip's destination theme, full route map, day-by-day story timeline, and an interactive **Play Journey** mode that steps chronologically through each leg while flying the MapLibre camera along the route.
* **Acceptance Criteria:**
  * Works completely logged out; Play/Pause/Next/Prev controls animate smoothly across all segments.

---

### Phase 3 — Smart Deterministic Engine & Budget Splitter (`v1.2.0`) — *12 Tickets, 31 pts*

#### `VOY-041` — Integrate OSRM Routing & Distance Matrix Client
* **Phase:** Phase 3 | **Area:** `area:backend` | **Priority:** `P1-High` | **Estimate:** `3 pts` (~4.5h) | **Depends On:** `VOY-021`
* **Description:** Build `OsrmClient` querying public **OSRM** `/route/v1/{profile}` and `/table/v1/{profile}` endpoints (`driving`, `foot`) with 24-hour Caffeine caching, Haversine straight-line fallback on timeout, and expose `GET /api/v1/trips/{tripId}/days/{dayIndex}/connectors` returning travel time, distance, and route geometry between consecutive stops.
* **Acceptance Criteria:**
  * WireMock tests verify OSRM route & matrix parsing and Haversine fallback resilience.

#### `VOY-042` — Implement Door-to-Door Chain Completeness Checker
* **Phase:** Phase 3 | **Area:** `area:backend` | **Priority:** `P1-High` | **Estimate:** `3 pts` (~4.5h) | **Depends On:** `VOY-041`
* **Description:** Implement deterministic chain-integrity rules in `TripDiagnosticsService`:
  1. **Missing Stay Alert:** Any night between `start_date` and `end_date - 1` not covered by a `STAY` (or overnight transit).
  2. **Missing Transfer Alert:** Arrival location of a `FLIGHT`/`TRAIN`/`BUS` and next segment > 2 km away with no `CAB`/`LOCAL_TRANSIT`/`CAR_RENTAL` leg in between.
* **Acceptance Criteria:**
  * Unit tests cover overnight train exceptions, multi-night stays, and gap thresholds accurately.

#### `VOY-043` — Implement Timing Overlap & Tight-Connection Validator
* **Phase:** Phase 3 | **Area:** `area:backend` | **Priority:** `P1-High` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-042`
* **Description:** Extend `TripDiagnosticsService` to detect overlapping segment time windows and tight transitions where `(next.startTime - prev.endTime) < (osrmTravelMinutes + configurableBuffer)` and expose all diagnostics via `GET /api/v1/trips/{tripId}/diagnostics`.
* **Acceptance Criteria:**
  * Returns structured warning codes (`OVERLAP`, `TIGHT_CONNECTION`, `MISSING_STAY`, `MISSING_TRANSFER`), severity, and affected segment IDs.

#### `VOY-044` — Implement Deterministic Day Route Optimizer (TSP + Fixed Pins)
* **Phase:** Phase 3 | **Area:** `area:backend` | **Priority:** `P1-High` | **Estimate:** `3 pts` (~5h) | **Depends On:** `VOY-041`
* **Description:** Build `POST /api/v1/trips/{tripId}/days/{dayIndex}/optimize` using Nearest-Neighbor + 2-opt TSP heuristics over the OSRM duration matrix. Segments marked `BOOKED` or with locked times (trains, flights, hotel check-in, timed tickets) stay anchored while flexible sightseeing stops between anchors are reordered to minimize total travel time.
* **Acceptance Criteria:**
  * Returns non-destructive preview (`originalOrder`, `optimizedOrder`, `minutesSaved`, `metersSaved`) before user confirms; unit tests prove fixed anchors never move.

#### `VOY-045` — Implement Weather-Aware Rainy-Day Swap Suggestion Engine
* **Phase:** Phase 3 | **Area:** `area:backend` | **Priority:** `P2-Medium` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-034`, `VOY-022`
* **Description:** Add `is_backup` boolean support on segments (user's "Rainy-Day Backup Pool") and implement `GET /api/v1/trips/{tripId}/weather-alerts` cross-referencing `OUTDOOR` segments with Open-Meteo rain probability >= 50%, pairing each flagged stop with available `INDOOR` backup ideas.
* **Acceptance Criteria:**
  * Correctly flags outdoor stops on rainy days and skips indoor or unscheduled dates.

#### `VOY-046` — Implement Nearby Hidden Gems Radar API (Overpass + Wikipedia)
* **Phase:** Phase 3 | **Area:** `area:backend` | **Priority:** `P2-Medium` | **Estimate:** `3 pts` (~4.5h) | **Depends On:** `VOY-003`
* **Description:** Build `GET /api/v1/places/nearby?lat=&lng=&radius=800` querying **OSM Overpass API** (viewpoints, historic monuments, parks, cafés, museums) enriched with **Wikipedia Geosearch + Summary REST API** extracts, cached 24h in Caffeine.
* **Acceptance Criteria:**
  * Deduplicates results by proximity/name and caps payload cleanly; mocked HTTP tests pass.

#### `VOY-047` — Build Smart Assistant UI (Warnings, Connectors & Optimizer Modal)
* **Phase:** Phase 3 | **Area:** `area:frontend` | **Priority:** `P1-High` | **Estimate:** `3 pts` (~4.5h) | **Depends On:** `VOY-043`, `VOY-044`, `VOY-025`
* **Description:** Enhance the Day Timeline with transit duration pills between consecutive stops (`14 min walk · 1.1 km`), a collapsible **Trip Health** warning banner (missing nights, unlinked transfers, tight connections with 1-click *"Add Transfer"* shortcut), and an **Optimize Day** diff-preview modal showing time saved before applying.
* **Acceptance Criteria:**
  * Applying an optimized day calls `PATCH .../reorder` and redraws map polylines immediately.

#### `VOY-048` — Build Rainy-Day Backup Pool & Hidden Gems Slide-Over Drawer
* **Phase:** Phase 3 | **Area:** `area:frontend` | **Priority:** `P2-Medium` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-045`, `VOY-046`, `VOY-047`
* **Description:** Display rainy-day alert badges on affected outdoor cards with 1-click swap from the **Backup Pool**, plus a *"Discover Nearby Gems"* button on any stop opening a drawer of Overpass/Wikipedia landmarks with distance and *"Add to Day"* action.
* **Acceptance Criteria:**
  * Clicking *"Add to Day"* inserts the selected gem directly into the active day's timeline.

#### `VOY-049` — Add Flyway `V6__packing_budget.sql` & Packing Generator API
* **Phase:** Phase 3 | **Area:** `area:backend` | **Priority:** `P2-Medium` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-034`, `VOY-021`
* **Description:** Create `V6__packing_budget.sql` (`packing_items`, `trip_budgets`, `expenses`, `expense_splits`) and implement deterministic packing-list generation rules using trip duration, Open-Meteo min/max temp & rain forecast, flight segments (liquids/passport reminders), and activity tags (`hiking`, `beach`, `formal`), plus CRUD endpoints.
* **Acceptance Criteria:**
  * Re-generating merges smart suggestions without deleting user-checked or custom items.

#### `VOY-050` — Build Interactive Packing Checklist UI
* **Phase:** Phase 3 | **Area:** `area:frontend` | **Priority:** `P2-Medium` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-049`, `VOY-025`
* **Description:** Add a **Packing** tab inside the trip workspace grouped by category (`Documents & Tech`, `Clothing`, `Weather Gear`, `Toiletries`, `Health`) with completion progress bar, *"Auto-Generate from Forecast"* button, check-off toggles, and quick-add input.
* **Acceptance Criteria:**
  * Optimistic toggle updates persist cleanly and show category completion percentages.

#### `VOY-051` — Implement Multi-Currency Expense Ledger & Debt Simplifier API
* **Phase:** Phase 3 | **Area:** `area:backend` | **Priority:** `P1-High` | **Estimate:** `3 pts` (~5h) | **Depends On:** `VOY-049`, `VOY-035`, `VOY-038`
* **Description:** Implement `/api/v1/trips/{tripId}/budget` and `/expenses` endpoints storing amount + original currency + converted home-currency snapshot via Frankfurter FX, equal/custom/share splits among collaborators, and a greedy minimum-transfer **Debt Simplifier** returning exact settlement pairs (`fromUser -> toUser: amount`).
* **Acceptance Criteria:**
  * Unit tests verify multi-currency conversion rounding (`BigDecimal`) and minimum-transfer graph correctness.

#### `VOY-052` — Build Budget Dashboard, Expense Log & Split Settlement UI
* **Phase:** Phase 3 | **Area:** `area:frontend` | **Priority:** `P1-High` | **Estimate:** `3 pts` (~4.5h) | **Depends On:** `VOY-051`, `VOY-039`
* **Description:** Build the **Budget & Splits** tab featuring planned vs. actual spend progress bar, category breakdown chart, multi-currency expense logging modal (linking optionally to a segment), and a **Who Owes Whom** simplified settlement panel.
* **Acceptance Criteria:**
  * Logging an expense in foreign currency displays converted home-currency total and updates settlement balances live.

---

### Phase 4 — Offline Pocket Pass, Exports & Hardening (`v2.0.0`) — *8 Tickets, 18 pts*

#### `VOY-053` — Configure `vite-plugin-pwa`, Web Manifest & Workbox Asset Caching
* **Phase:** Phase 4 | **Area:** `area:frontend` | **Priority:** `P1-High` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-006`
* **Description:** Configure `vite-plugin-pwa` with custom app icons, `manifest.webmanifest` (standalone installable app), and Workbox precaching for JS/CSS/fonts plus `StaleWhileRevalidate` runtime caching for static assets and safe update prompt banner.
* **Acceptance Criteria:**
  * App is installable as a PWA on desktop & mobile Chrome with zero Service Worker registration errors.

#### `VOY-054` — Implement IndexedDB Offline Trip Store & Pocket Boarding-Pass Sync
* **Phase:** Phase 4 | **Area:** `area:frontend` | **Priority:** `P1-High` | **Estimate:** `3 pts` (~4.5h) | **Depends On:** `VOY-053`, `VOY-028`, `VOY-050`
* **Description:** Persist loaded trip details, chronological segments, PNRs, hotel addresses, packing checklists, and OSRM route summaries in IndexedDB (`idb`) whenever a trip is viewed or *"Save Offline"* is clicked. Display an *"Offline Mode — Showing Cached Boarding Pass"* banner when `navigator.onLine === false` and queue packing check-off toggles for background replay on reconnect.
* **Acceptance Criteria:**
  * Switching browser DevTools to **Offline** still renders the full itinerary, Travel Day PNRs, and packing checklist.

#### `VOY-055` — Implement RFC-5545 `.ics` Calendar Export
* **Phase:** Phase 4 | **Area:** `area:fullstack` | **Priority:** `P2-Medium` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-022`
* **Description:** Add `GET /api/v1/trips/{tripId}/export.ics` generating standard RFC-5545 calendar events (`VEVENT`) with accurate `TZID`, PNR/confirmation numbers in `DESCRIPTION`, and addresses in `LOCATION`, plus a frontend *"Export to Calendar (.ics)"* button.
* **Acceptance Criteria:**
  * Exported `.ics` validates against iCalendar syntax and imports cleanly into Google Calendar / Outlook.

#### `VOY-056` — Build Print-Optimized PDF Itinerary Sheet (`@media print`)
* **Phase:** Phase 4 | **Area:** `area:frontend` | **Priority:** `P2-Medium` | **Estimate:** `2 pts` (~2.5h) | **Depends On:** `VOY-027`
* **Description:** Create a clean print stylesheet and dedicated printable itinerary view hiding interactive sidebars/map chrome, formatting day-by-day schedules, PNR summary table, and hotel addresses cleanly onto A4/Letter pages with page-break controls.
* **Acceptance Criteria:**
  * Clicking *"Print / Save PDF"* produces a crisp multi-page itinerary without clipped cards.

#### `VOY-057` — Write Playwright Critical-Path E2E Suite & Wire into CI
* **Phase:** Phase 4 | **Area:** `area:qa` | **Priority:** `P1-High` | **Estimate:** `3 pts` (~5h) | **Depends On:** `VOY-029`, `VOY-047`, `VOY-052`
* **Description:** Implement Playwright E2E specs covering critical flows: Register/Login $\rightarrow$ Create Trip $\rightarrow$ Add Flight/Hotel/Sightseeing $\rightarrow$ Reorder & Optimize $\rightarrow$ Log Expense $\rightarrow$ Open Public `/share/:slug` view. Add `fe-e2e` job into `.github/workflows/ci.yml` with trace upload on failure.
* **Acceptance Criteria:**
  * All E2E specs pass deterministically in headless Chromium inside GitHub Actions.

#### `VOY-058` — Optimize Bundle Splitting, Lazy MapLibre & Lighthouse >= 90
* **Phase:** Phase 4 | **Area:** `area:frontend` | **Priority:** `P1-High` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-057`
* **Description:** Audit Vite rollup chunks (`manualChunks` separating `maplibre-gl`, `dnd-kit`, and route-level `React.lazy` splits), enforce bundle-size check in `ci.yml`, compress bundled images/audio to WebP/Opus, and fix any accessibility/CLS/LCP issues flagged by Lighthouse.
* **Acceptance Criteria:**
  * Lighthouse scores >= 90 on Performance, Accessibility, Best Practices, and SEO on production build.

#### `VOY-059` — Add Bucket4j Rate Limiting, OWASP Headers & Trivy Audit Pass
* **Phase:** Phase 4 | **Area:** `area:security` | **Priority:** `P1-High` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-046`, `VOY-013`
* **Description:** Configure **Bucket4j** token-bucket rate limiting on auth (`/api/v1/auth/**`) and external proxy (`/api/v1/places/**`, `/pulse`) endpoints returning `429 Too Many Requests` + `Retry-After`, harden CORS/CSP/HSTS headers, and resolve any `HIGH`/`CRITICAL` findings from Trivy & `npm audit`.
* **Acceptance Criteria:**
  * Automated tests verify `429` enforcement; Trivy reports 0 `CRITICAL` vulnerabilities.

#### `VOY-060` — Tune Render Free-Tier JVM Cold-Start & Production Release Sign-Off
* **Phase:** Phase 4 | **Area:** `area:infra` | **Priority:** `P1-High` | **Estimate:** `2 pts` (~3h) | **Depends On:** `VOY-057`, `VOY-058`, `VOY-059`
* **Description:** Benchmark and tune `backend/Dockerfile` JVM startup flags (`-XX:+UseSerialGC` or G1 tuning for 512 MB RAM, Spring Boot `spring.main.lazy-initialization` evaluation / CDS AppCDS class data sharing, HikariCP `minimum-idle=1`), verify Neon Postgres connection pooling under cold starts, and tag `v2.0.0` release.
* **Acceptance Criteria:**
  * Cold-start boot time on Render stays reliably under 35s within 512 MB RAM without OOM errors; production smoke tests pass.
