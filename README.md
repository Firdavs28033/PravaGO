# PravaGO

AI-powered driving theory education platform for Uzbekistan (working name).

> **Status: Phase 0 — planning.** No application code exists yet. See [`docs/PROGRESS.md`](docs/PROGRESS.md).

PravaGO helps learners understand traffic rules, prepare for the driving theory exam and build safe-driving knowledge in **Uzbek Latin, Uzbek Cyrillic and Russian**, on Android and iOS, with an offline-first experience, an AI instructor grounded in verified rules, and a dashboard for driving schools.

![Approved UI reference](docs/design/pravago-ui-reference-v1.png)

## Planned stack
- **Mobile:** Flutter, Dart, Riverpod, GoRouter, Dio, Drift/SQLite, Freezed, Secure Storage
- **Backend:** Python, Django, Django REST Framework, PostgreSQL (+pgvector), Redis, Celery, OpenAPI
- **Infra:** Docker Compose, GitHub Actions, Sentry, Firebase Cloud Messaging

## Repository layout (planned)
```
mobile/      Flutter app
backend/     Django modular monolith
admin_web/   Flutter Web dashboard for driving schools
content/     synthetic development fixtures, test vectors
infra/       Docker and deployment files
docs/        product and engineering documentation
```

## Documentation
| Document | Purpose |
|---|---|
| [PRD](docs/PRD.md) | Product requirements, MVP scope, decisions |
| [Architecture](docs/ARCHITECTURE.md) | System, mobile, backend, AI, infrastructure |
| [Database schema](docs/DATABASE_SCHEMA.md) | PostgreSQL and on-device SQLite |
| [API specification](docs/API_SPECIFICATION.md) | REST conventions and endpoints |
| [Security](docs/SECURITY.md) / [Threat model](docs/THREAT_MODEL.md) | Controls and threats |
| [Design system](docs/DESIGN_SYSTEM.md) | Tokens and components from the approved design |
| [Monetization](docs/MONETIZATION.md) | Plans, prices, payments |
| [Roadmap](docs/ROADMAP.md) | Phases and acceptance criteria |
| [Test plan](docs/TEST_PLAN.md) | Testing strategy |
| [Content policy](docs/CONTENT_POLICY.md) | Content sourcing, licensing, validation |
| [Deployment](docs/DEPLOYMENT.md) | Environments, CI/CD, backups |
| [Environment](docs/ENVIRONMENT.md) | Dev tooling inspection |
| [Legal references](docs/LEGAL_REFERENCES.md) | Verified traffic-rule and exam-regulation sources, exam configs |
| [Competitor analysis](docs/COMPETITOR_ANALYSIS.md) / [Feature matrix](docs/FEATURE_MATRIX.md) / [Competitive advantages](docs/COMPETITIVE_ADVANTAGES.md) | Research, P0/P1/P2 classification, measurable advantages |
| [Smart Learning Engine](docs/SMART_LEARNING_ENGINE.md) / [Traffic Lab & Drive 3D](docs/INTERACTIVE_SIMULATOR.md) / [Differentiation](docs/PRODUCT_DIFFERENTIATION.md) | Module designs and positioning |
| [Budget](docs/BUDGET.md) | Expense ledger and approvals |
| [Progress](docs/PROGRESS.md) / [Changelog](docs/CHANGELOG.md) | Status and history |
| [Phase 0 xulosasi (UZ)](docs/PHASE0_XULOSA.md) | Summary for the Product Owner in Uzbek |

## Contributing
Feature branches, Conventional Commits, PRs reviewed and approved by the Product Owner before merge. See [`CLAUDE.md`](CLAUDE.md).
