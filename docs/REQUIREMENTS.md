# Product Requirements Document (PRD) — Travel Itinerary Platform

**Product Concept:** *Living Postcard & Door-to-Door Smart Planner*  
**Cost Constraint:** \$0/month lifetime infrastructure and APIs (no paid AI/LLM APIs, no credit-card-gated services).  
**Core Stack:** React (TypeScript + Vite) + Spring Boot 3 (Java 21) + PostgreSQL (Neon).

---

## 1. Product Vision & Differentiation

Most travel planners behave like spreadsheets with pins on a map or rely on paid AI wrappers. This platform differentiates on two pillars:

1. **Complete Door-to-Door Journey Modeling:** Covers every step from *leaving home* to *returning home*—trains, flights, cabs, car rentals, hotels, tourist spots, and meals—linked in one chronological chain.
2. **Sensory Immersion + Deterministic Intelligence (Zero AI Cost):** Feels like you are already traveling (dynamic destination palettes, 3D globe fly-to animations, live destination clock/weather/golden-hour pulse, optional ambient soundscapes) paired with deterministic algorithms (OSRM route optimization, conflict detection, weather-aware swaps, and OpenStreetMap/Wikipedia discovery).

---

## 2. User Personas

| Persona | Primary Goal | Key Needs |
| :--- | :--- | :--- |
| **Solo Planner** | Organize every ticket, stay, and sightseeing stop cleanly | Door-to-door timeline, PNR/booking vault, route optimization, offline access |
| **Group Organizer** | Coordinate a shared trip and split costs fairly | Multi-editor collaboration, public read-only link, multi-currency expense splitting |
| **Spontaneous Traveler** | Discover nearby spots and adapt to weather on the go | Weather-aware indoor backups, nearby hidden gems radar, mobile-friendly Travel Day mode |

---

## 3. Functional Requirements

### FR-1: Authentication & User Profile
* **FR-1.1:** Users can register and log in with email + password (Argon2/BCrypt hashing) or OAuth2 (**Google**, **GitHub**).
* **FR-1.2:** Authentication uses **Spring Security 6 + short-lived JWT Access Tokens + HttpOnly Secure Refresh Token rotation** (no Keycloak overhead; 100% native cinematic React Auth UI).
* **FR-1.3:** Users can reset passwords via email token (or local dev mailhog / free SMTP tier like Brevo/Resend free tier) and revoke active sessions.
* **FR-1.4:** User profile stores display name, avatar, **home city/airport/station**, **preferred home currency** (e.g., INR, USD, EUR), and **default travel pace** (`RELAXED`, `BALANCED`, `PACKED`).

### FR-2: Trip Workspace & Collaboration
* **FR-2.1:** Users can create, edit, duplicate, archive, and delete trips with title, start/end dates, origin city, destination(s), cover image, and visual theme preset.
* **FR-2.2:** Role-based access per trip:
  * `OWNER`: Full control, invite/remove members, delete trip, toggle public share link.
  * `EDITOR`: Add/edit/reorder segments, log expenses, update packing lists.
  * `VIEWER`: Read-only access to itinerary and map.
* **FR-2.3:** Invite collaborators via shareable invite token or email lookup.
* **FR-2.4:** Generate/revoke a public read-only **Visual Travel Story** link (`/share/:slug`) that hides sensitive personal data (PNRs, personal notes, private expenses) by default unless explicitly toggled.

### FR-3: Door-to-Door Chronological Segment Engine
Every event in a trip is modeled as a typed **Trip Segment** ordered chronologically from home departure to home return:

* **FR-3.1 — Long-Distance Transit (`FLIGHT`, `TRAIN`, `BUS`, `FERRY`):**
  * Fields: Origin & destination locations (name, station/airport code, lat/lng), departure & arrival timestamps + timezones, carrier/train name & number, terminal/platform, coach/seat, PNR/booking ref, baggage notes, booking status (`PLANNED`, `BOOKED`, `WAITLISTED`, `CANCELLED`).
* **FR-3.2 — Local & Intercity Transfers (`CAB`, `CAR_RENTAL`, `LOCAL_TRANSIT`):**
  * Fields: Pickup & drop-off coordinates, provider/agency or driver notes, pickup/return timestamps, estimated fare/fuel/toll.
* **FR-3.3 — Stays (`STAY` — Hotel, Hostel, Homestay, Resort):**
  * Fields: Property name, address, lat/lng, check-in & check-out timestamps, booking confirmation ID, room type, meal plan, **free-cancellation deadline**, front-desk contact, and voucher notes.
  * Anchored as the **Nightly Home Base** for covered dates.
* **FR-3.4 — Tourist Spots, Experiences & Meals (`SIGHTSEEING`, `EXPERIENCE`, `MEAL`):**
  * Fields: Place name, coordinates, category tags, planned start/end time, opening hours, entry ticket status (`FREE`, `TO_BOOK`, `BOOKED`), ticket reference, **environment tag** (`INDOOR`, `OUTDOOR`, `MIXED`), **energy level** (`LOW`, `MEDIUM`, `HIGH`), and estimated cost.
* **FR-3.5 — Drag-and-Drop & Gap Connectors:**
  * Users can reorder segments within a day or move them across days.
  * Between consecutive segments on the same day, the system computes distance and estimated travel time (`Walk`, `Cab`, `Drive`) via OSRM and highlights unlinked gaps.

### FR-4: Booking Vault & Travel Day Mode
* **FR-4.1:** Dedicated **Bookings & PNRs Tab** aggregating all confirmed transport and stay references in one searchable view, sorted by upcoming date.
* **FR-4.2:** **Cancellation Deadline Alerts** highlighting stays/tickets approaching free-cancellation cutoffs.
* **FR-4.3:** **Travel Day Mode** ("Right Now / Up Next" view) showing boarding-pass style cards with one-tap copy for PNR, address, and platform/terminal.

### FR-5: Interactive Map & Sensory Travel UX
* **FR-5.1:** Bi-directional sync between Day Timeline and **MapLibre GL JS** map (clicking/hovering a timeline card highlights and pans to the map pin; clicking a pin scrolls to the card).
* **FR-5.2:** Distinct map layers by segment type: curved great-circle arcs for flights, dashed lines for rail/bus, routed polylines for cab/walk/drive, home-base markers for stays, and numbered pins per day.
* **FR-5.3:** **3D Globe Intro & Fly-To Transitions** when opening a trip or switching days.
* **FR-5.4:** **Dynamic Destination Atmosphere** adapting UI accent colors and header visuals to destination mood/biome.
* **FR-5.5:** **Live Destination Pulse** widget displaying destination local time, sunrise/sunset golden-hour countdown, 7-day weather forecast (**Open-Meteo**), and live FX conversion rate (**Frankfurter**).
* **FR-5.6:** Optional **Ambient Soundscape** player (Web Audio API with bundled compressed loops and mute/volume control).
* **FR-5.7:** **Journey Playback Mode** animating the full trip chronologically across the map for the user or public viewers.

### FR-6: Smart Deterministic Engine (Zero AI Cost)
* **FR-6.1 — Chain Completeness & Conflict Checker:**
  * Flags missing hotel stays for any trip night.
  * Flags missing transfer legs when arrival point and next segment are >2 km apart.
  * Flags overlapping timestamps or tight connections (buffer < calculated OSRM travel time + configurable buffer).
* **FR-6.2 — Day Route Optimizer:**
  * Reorders flexible sightseeing stops within a day using Nearest-Neighbor + 2-opt TSP heuristics over the **OSRM Table API** distance/duration matrix, while keeping fixed-time bookings (trains, timed tickets, meals) pinned.
* **FR-6.3 — Weather-Aware Swapper:**
  * Fetches Open-Meteo hourly/daily rain probability & temperature for trip dates; flags `OUTDOOR` stops during rain windows and suggests one-click swaps from a user-curated **"Backup / Rainy-Day Pool"**.
* **FR-6.4 — Nearby Hidden Gems Radar:**
  * Queries **OSM Overpass API** and **Wikipedia Geosearch API** within a configurable radius (e.g., 800m / 10-min walk) around any selected stop to surface viewpoints, landmarks, parks, and cafés.
* **FR-6.5 — Rule-Based Packing List Generator:**
  * Generates categorized packing checklists based on trip length, forecasted min/max temp & rain (Open-Meteo), international vs. domestic transit, and segment tags (e.g., `hiking`, `beach`, `formal`).

### FR-7: Multi-Currency Budget & Group Expense Ledger
* **FR-7.1:** Set overall trip budget and per-category targets (`TRANSIT`, `STAY`, `FOOD`, `ACTIVITIES`, `SHOPPING`, `MISC`) in user's home currency.
* **FR-7.2:** Log planned vs. actual expenses in any currency; automatically convert to home currency using **Frankfurter API** ECB exchange rates (cached per date).
* **FR-7.3:** Group expense splitting (equal, exact amounts, or shares) with a **Debt Simplification** summary showing minimum transfers required to settle up.

### FR-8: Offline PWA & Exports
* **FR-8.1:** Progressive Web App (PWA) caching active trip timelines, PNRs, hotel addresses, packing checklists, and route summaries in **IndexedDB** via Service Worker for offline access.
* **FR-8.2:** Export trip segments to **`.ics` calendar** file.
* **FR-8.3:** Print-optimized **PDF Itinerary Sheet** via CSS print media queries (zero server PDF-rendering cost).

---

## 4. Non-Functional Requirements

### NFR-1: Performance & Optimization
* **Frontend:** Route-based code splitting (`React.lazy`), vendor chunking for MapLibre, virtualized lists for long timelines, WebP/AVIF media with blur placeholders, Core Web Vitals targets (`LCP < 2.5s`, `CLS < 0.1`, `INP < 200ms`).
* **Backend:** Spring Boot **Caffeine** in-memory caching for external API responses (geocoding: 24h, FX rates: 12h, weather: 3h, OSRM routes: 24h) to minimize latency and respect free API fair-use limits.
* **Cold-Start Resilience (Free Tier):** Optimize backend JVM startup (layered Docker image, `-XX:TieredStopAtLevel=1` or Spring AOT, HikariCP lazy pool tuning) and show a graceful *"Waking up your travel engine…"* progress state in React if the Render free instance is waking from idle sleep.

### NFR-2: Security & Data Protection
* Passwords hashed with BCrypt/Argon2; JWT signed with RS256/HS256 using environment-injected secrets.
* HttpOnly, `SameSite=Lax/Strict`, `Secure` refresh token cookies with token rotation and reuse detection.
* Strict CORS allowlist, **Bucket4j** rate limiting on auth and external-proxy endpoints, Bean Validation (`@Valid`), RFC-7807 `ProblemDetail` error responses (no stack traces leaked in prod).
* Encrypted/masked display of PNR/confirmation details on public share views.

### NFR-3: Reliability, Observability & Maintainability
* Schema changes strictly managed via **Flyway** versioned SQL migrations.
* Structured JSON logging with correlation ID (`X-Request-Id`), Spring Boot Actuator `/actuator/health` & `/actuator/metrics`.
* Automated test coverage targets: >= 80% service-layer unit/integration coverage (with PostgreSQL **Testcontainers**), plus Playwright smoke tests for critical user journeys.

---

## 5. Free External APIs Matrix (Zero Credit Card)

| Capability | Provider | Auth / Card | Caching Strategy |
| :--- | :--- | :--- | :--- |
| Map Tiles | OpenFreeMap / OSM Vector Tiles | Keyless / No Card | Browser + CDN cache |
| Place Geocoding | Photon (Komoot) / Nominatim | Keyless / No Card | Caffeine 24h + DB place cache |
| Routing & Matrix | OSRM Public API | Keyless / No Card | Caffeine 24h per coordinate pair |
| Weather Forecast | Open-Meteo | Keyless / No Card (10k/day) | Caffeine 3h per lat/lng/date |
| Currency FX | Frankfurter (ECB) | Keyless / No Card | Caffeine 12h + DB daily rate snapshot |
| Nearby POIs / Info | OSM Overpass + Wikipedia API | Keyless / No Card | Caffeine 24h |
| Cover Photos | Wikimedia Commons (keyless) / Unsplash Free | Optional free key | Stored URL + attribution in DB |
