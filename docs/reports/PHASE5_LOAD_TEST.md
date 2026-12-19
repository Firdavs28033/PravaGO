# Phase 5 — local load test (indicative only)

**This is not the ROADMAP acceptance run.** The criterion is "p95 ≤ 300 ms at
200 RPS **on staging**"; no staging server exists yet (needs the VPS in
`BUDGET.md` B2, not approved). This run only shows the code has headroom.

- Date: 2026-12-16. Tool: k6 v1.4.2, script `infra/load/k6_sync.js`.
- Machine: the cloud development container (4 vCPU, 15 GB RAM) running
  everything at once: k6, Gunicorn (4 sync workers, `--preload`),
  PostgreSQL 16 and Redis 7. No TLS, no reverse proxy.
- Data: `[SYNTHETIC]` content (220 questions), 50 test learners, ~40 000
  existing events from earlier runs.
- Mix: 50 % `GET /sync/state` (incremental per device), 35 %
  `POST /sync/events` (10 attempts each), 15 % `GET /progress/summary`;
  constant arrival rate 200 RPS for 60 s.

| Endpoint | p50 | p90 | p95 | max |
|---|---|---|---|---|
| `GET /sync/state` | 5.9 ms | 10.1 ms | 14.7 ms | 193 ms |
| `POST /sync/events` (10 events) | 17.3 ms | 25.4 ms | 31.2 ms | 151 ms |
| `GET /progress/summary` | 6.6 ms | 10.2 ms | 13.4 ms | 133 ms |

12 000 requests, 0 failed, 200.0 RPS sustained.

Before the batch-ingest optimisation (one savepoint and ~6 queries per event)
the same machine saturated at ~175 RPS with p95 ≈ 2.5 s (and the first script
version pulled from cursor 0 every time). Ingest now uses a constant number
of queries per batch (prefetch + bulk insert; a 500-event batch is checked
to use ≤ 25 queries in `test_sync.py`).

To run against staging later:
`k6 run -e BASE=https://<staging>/api/v1 -e SEED=seed.json -e RPS=200 -e DURATION=60s infra/load/k6_sync.js`
(seed = access tokens of synthetic test learners + synthetic question ids).
