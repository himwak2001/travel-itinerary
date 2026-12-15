# Architecture, Auth & Repository Strategy

## 1. Chosen Authentication Architecture

**Decision:** **Spring Security 6 (Stateless JWT + HttpOnly Refresh Token Rotation + OAuth2 Client for Google/GitHub) with a Native React Auth UI.**

### Why This Beats Keycloak for This Project
1. **Visual Immersion:** Login, signup, and magic/reset flows live directly inside your React app with custom travel photography, glassmorphic cards, and smooth Framer Motion transitions—no jarring redirect to a third-party/enterprise login page.
2. **Zero-Cost Hosting Fit:** Keycloak requires ~1,000–1,250 MB RAM minimum and crashes (`OOMKilled`) on Render's 512 MB free tier. Keeping auth inside the Spring Boot service keeps backend RAM well within free limits and avoids double cold starts.
3. **Industry-Standard Security Practice:** Implements OAuth2 Authorization Code flow, JWT validation, refresh-token rotation with reuse detection, RBAC (`OWNER` / `EDITOR` / `VIEWER`), and method-level authorization (`@PreAuthorize`).

---

## 2. Repository Strategy: Monorepo vs. Multi-Repo

**Decision:** **Single Monorepo** with strict domain boundaries and path-filtered CI/CD workflows.

### Why Monorepo Fits Best Here
* **Frontend & Backend Stay in Sync:** API contract changes (OpenAPI spec -> TypeScript types) happen in one atomic PR.
* **Independent CI/CD via Path Filters:** GitHub Actions triggers `frontend-ci.yml` only when `frontend/**` changes and `backend-ci.yml` only when `backend/**` changes—giving multi-repo CI speed without multi-repo overhead.
* **Unified Local Dev:** One root `docker-compose.yml` spins up PostgreSQL + Backend + Frontend locally in one command.

### Proposed Repository Layout

```text
travel-itinerary/
├── .github/
│   ├── workflows/
│   │   ├── auto-draft-pr.yml        # Auto-creates Draft PR -> develop on first feature push
│   │   ├── ci.yml                   # Unified staged CI (path-filtered FE/BE + single CI Gate)
│   │   ├── deploy-develop.yml       # Full pipeline on develop merge -> staging deploy
│   │   └── deploy-main.yml          # Full pipeline on main merge -> prod deploy
│   └── dependabot.yml               # Automated dependency updates (npm, maven, docker, actions)
├── docs/
│   ├── REQUIREMENTS.md              # Full functional & non-functional PRD
│   ├── ARCHITECTURE_AND_REPO.md     # Repo structure, auth, hosting & CI/CD design
│   └── ROADMAP.md                   # Phased release plan (Phase 0 -> Phase 4)
├── frontend/                        # React + TypeScript + Vite SPA/PWA
│   ├── src/
│   │   ├── app/                     # Router, providers (QueryClient, Theme, Auth)
│   │   ├── features/                # Feature-sliced modules (auth, trips, segments, map, budget, packing)
│   │   ├── components/              # Shared UI primitives & sensory widgets (Soundscape, Pulse)
│   │   ├── lib/                     # API client, offline IndexedDB store, formatters
│   │   └── types/                   # Generated/shared API DTO types
│   ├── tests/                       # Vitest unit & Playwright E2E tests
│   └── package.json
├── backend/                         # Spring Boot 3 (Java 21 + Maven)
│   ├── src/main/java/com/voyageur/
│   │   ├── config/                  # Security, CORS, Caffeine Cache, OpenAPI, RateLimit
│   │   ├── auth/                    # JWT, RefreshToken, OAuth2 handlers, User entity
│   │   ├── trip/                    # Trip, Collaborator, PublicShare entities & services
│   │   ├── segment/                 # Door-to-door segments, booking metadata, chain validator
│   │   ├── intelligence/            # OSRM client, TSP optimizer, Open-Meteo, Overpass/Wiki
│   │   ├── budget/                  # Expenses, Frankfurter FX client, Debt simplifier
│   │   └── common/                  # ProblemDetail exception handler, auditing, pagination
│   ├── src/main/resources/
│   │   ├── application.yml
│   │   └── db/migration/            # Flyway versioned SQL migrations (V1__, V2__, ...)
│   ├── src/test/                    # JUnit 5 + Mockito + PostgreSQL Testcontainers
│   ├── Dockerfile                   # Multi-stage eclipse-temurin:21-jre-alpine build
│   └── pom.xml
├── deploy/                          # Deployment & local infra configs
│   ├── docker-compose.yml           # Local Postgres + Backend + Frontend
│   ├── render.yaml                  # Render Infrastructure-as-Code blueprint (Backend Docker)
│   └── vercel.json                  # SPA routing & security headers for Frontend
└── README.md
```

---

## 3. Production Deployment Topology (100% Free Tier)

```text
  [ User Browser / PWA ]
          │
          ├── Static Assets + CDN ──▶ Vercel / Cloudflare Pages (React + Vite)
          │
          └── REST API (HTTPS/JWT) ─▶ Render Free Web Service (Spring Boot Docker)
                                          │
                                          ├── JDBC (SSL) ────▶ Neon PostgreSQL (Free 1 GB + Branching)
                                          └── Cached HTTP ───▶ Open-Meteo / OSRM / Frankfurter / OSM
```

* **Database Branching Bonus:** Neon supports Git-like database branches, allowing future PR staging tests without paying for a second database server.
* **Container Registry:** Backend Docker images are published to **GitHub Container Registry (`ghcr.io`)** for reproducible immutable builds.

---

## 4. Branching & GitLab-Style GitHub Actions Workflow

### Branching & PR Flow (`feature/*` -> `develop` -> `main`)
1. **Auto-Create Draft PR (`auto-draft-pr.yml`):**
   * Triggers on `push` to any working branch (`feature/**`, `fix/**`, `chore/**`, etc., excluding `develop` and `main`).
   * Checks if an open PR from that branch to `develop` already exists; if not (and the branch has at least 1 commit ahead of `develop`), automatically opens a **Draft PR** targeting `develop`.
   * *Note:* GitHub does not allow opening a PR with 0 commits difference from `develop`, so the Draft PR is created on your first commit push to the branch.
2. **Pipeline Runs Automatically on Every Push (`ci.yml`):**
   * Triggers on `push` (every commit pushed to feature branches) and `pull_request` targeting `develop` or `main`, using `concurrency` (`cancel-in-progress: true`) so rapid pushes cancel stale runs.
   * Uses `dorny/paths-filter` to detect changes in `frontend/**` and `backend/**` and runs only the relevant staged pipelines, finishing with a single required **`ci-gate`** job (`if: always()`).
3. **Strict Merge Gate (Branch Protection / Rulesets on `develop` & `main`):**
   * **Draft PRs cannot be merged** natively by GitHub until you click *Ready for review*.
   * Require Pull Request before merging + **Require status check `ci-gate` to pass** + Require branch to be up to date with `develop`.
   * Using a single `ci-gate` job avoids deadlocks when a PR only touches `frontend/` (skipping `backend/` cleanly still marks `ci-gate` green only if ran checks succeeded).
4. **Post-Merge Full Pipeline on `develop` (`deploy-develop.yml`) & `main` (`deploy-main.yml`):**
   * Merging into `develop` triggers the full pipeline (`validate` -> `test` -> `security` -> `package` Docker image tagged `develop-<sha>` to `ghcr.io` -> `deploy-staging` -> `/actuator/health` smoke test).
   * Merging `develop` into `main` runs the full pipeline and deploys to **Production** (`Vercel` + `Render` + `Neon`).

### Stage Breakdown (Mirrors GitLab CI `stages`)

#### Backend Stages
1. **`be-validate`:** Maven wrapper setup + Spotless formatting check + Checkstyle + `mvn -B compile`.
2. **`be-test`:** Unit tests (`mvn test`) + Integration tests against PostgreSQL via **Testcontainers** (`mvn verify`) + JaCoCo coverage report.
3. **`be-security`:** **Trivy** filesystem/dependency vulnerability scan (`CRITICAL`/`HIGH`).
4. **`be-package`** *(on `develop` & `main`)*: Multi-stage `Dockerfile` build with Buildx cache -> push to `ghcr.io` + Trivy image scan.
5. **`be-deploy`** *(on `develop` staging & `main` production)*: Trigger Render deploy hook + poll `/actuator/health` until `UP`.

#### Frontend Stages
1. **`fe-validate`:** ESLint + Prettier check + TypeScript strict check (`tsc --noEmit`).
2. **`fe-test`:** Vitest + React Testing Library + coverage report.
3. **`fe-security`:** `npm audit --audit-level=high` + Trivy repo scan.
4. **`fe-build`:** `npm run build` (`vite build`) + bundle size budget check.
5. **`fe-e2e`:** Playwright smoke suite against built preview.
6. **`fe-deploy`:** PR Preview URL on feature branches; Staging/Production deploy on `develop`/`main`.
