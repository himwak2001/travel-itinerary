# Voyageur — Door-to-Door Travel Itinerary Platform

A **\$0-infrastructure** full-stack travel itinerary planner built with **React + TypeScript + Vite** and **Spring Boot 3 (Java 21) + PostgreSQL**, designed to plan every leg from leaving home to returning home—without paid AI APIs.

---

## Repository Layout

```text
travel-itinerary/
├── .github/
│   ├── ISSUE_TEMPLATE/      # Jira-style issue forms
│   └── workflows/           # GitHub Actions CI/CD pipelines (auto-draft PR, ci-gate, deploy)
├── backend/                 # Spring Boot 3 (Java 21 + Maven + Flyway + JPA)
├── frontend/                # React + TypeScript + Vite + Tailwind + MapLibre GL
├── deploy/                  # Docker Compose (local), Render & Vercel configs
├── docs/                    # PRD, Architecture & CI/CD, Roadmap, Backlog
└── scripts/                 # Developer & GitHub automation helpers
```

---

## Local Prerequisites

* **Java 21** (JDK, e.g., Eclipse Temurin 21)
* **Node.js 20+** & **npm 10+**
* **Docker Desktop** (for PostgreSQL 16 & Testcontainers)
* **Git 2.40+**

---

## Documentation

* [Product Requirements (`docs/REQUIREMENTS.md`)](docs/REQUIREMENTS.md)
* [Architecture, Auth & CI/CD (`docs/ARCHITECTURE_AND_REPO.md`)](docs/ARCHITECTURE_AND_REPO.md)
* [Phased Release Roadmap (`docs/ROADMAP.md`)](docs/ROADMAP.md)
* [60-Ticket Backlog & Workflow (`docs/BACKLOG.md`)](docs/BACKLOG.md)

---

## Branching & Workflow

1. Create a branch from `develop` (`feature/VOY-XXX-short-name`).
2. Push commits to open/update the Draft PR targeting `develop` and trigger staged CI checks.
3. Mark the PR **Ready for review** once `ci-gate` is green, approve, and merge into `develop` (staging) and later into `main` (production).
