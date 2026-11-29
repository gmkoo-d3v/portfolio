# Evidence: Senior Dashboard re-measurement (Front PR #137 + #139)

- issue_ref: team Front Issue #136/#138, PR #137 (phase 1–3) and PR #139 (phase 4)
- run_date: 2026-11-04 (local KST ~09:30–09:50)
- kind: runtime measurement — production builds (`vite build --base=/`, `vite preview`) driven by Playwright with system Chrome (headless), against a real local backend stack
- original claim: PR #137 description "대시보드 로딩 2.5초 ~ 4.0초 → 1.5초 (약 40~50% 단축)" and "탭 전환 1.5초 Spinner → 0초". Those numbers came from manual runs on two machines (MacBook, academy PC) against the deployed environment; no raw record was kept.

## Commits

| Label | Front commit | Meaning |
|---|---|---|
| before | `2150ada` | first parent of the PR #137 merge `515c8cf`, i.e. before phase 1 |
| after | `10c0607` | PR #139 merge, i.e. phases 1–4 applied |

`package.json` and `package-lock.json` are identical between the two commits, so the same `node_modules` was used.

## Setup

- **Backend**: the same backend for both builds, launched by `harness/stack.sh`.
  - Components: auth-service (8081), spring-boot core (8082, `dev` `71f5e44`), gateway (8080, `dev` profile).
  - Routing: browser → nginx `:80` → gateway, from the docker-compose dev setup.
  - Databases: copies `amapill_db_n1` and `mydb_n1`. The originals were not touched.
- **Account**: a local test SENIOR account (userId 24), created with the signup API on the copied DB. `harness/account.env.example` holds placeholders only.
- **Data** (`harness/seed.sql`):
  - 4 prescriptions, 10 medications, 3 schedules each.
  - Logs for the last 14 days including today, 420 in total. About 80% of past logs are marked taken.
- **Measurement** (`harness/measure.mjs`): log in once through the UI, then run the following in the same tab.
  1. **Initial load.** After hard navigation to `/dashboard` with the browser cache disabled (CDP), the harness polls the page text every 16 ms. Once it finds a seeded medication name and the loading text "불러오는 중" has cleared, it records `performance.now()` as `loadMs`. The request count includes `/api/*` calls through the following 2 seconds.
  2. **Tab return.** The harness navigates `/dashboard` → `/medication` → `/dashboard` through history and popstate. It starts the timer just before returning and records `tabReturnMs` once an animation-frame poll detects the same ready condition. A DOM observer sets `tabReturnSpinner` if it finds "불러오는 중". The observer and request counter run until 1.5 seconds after the page becomes ready.
- **Runs**: 7 runs per build with no added latency. Then 5 runs per build with `LATENCY_MS=150`, a CDP per-request round-trip latency used as a rough stand-in for the remote k8s deployment.

## Results (median, min–max)

| Condition | Metric | before `2150ada` | after `10c0607` | change |
|---|---|---|---|---|
| local, no added latency | initial load | 442 ms (439–451) | 432 ms (414–448) | −2% |
| | tab return until seeded drug text appears and loading text clears | 86 ms (71–97) | 44 ms (41–51) | −49% |
| 150 ms latency per request | initial load | 1043 ms (872–1065) | 886 ms (863–905) | −15% |
| | tab return until seeded drug text appears and loading text clears | 216 ms (207–225) | 43 ms (35–52) | −80% |
| both | `/api` requests on initial load | 20 | 20 | 0 |
| both | `/api` requests on tab return | 18 | 17 | −1 |
| both | tab returns with "불러오는 중" detected in the DOM | 7/7 local, 5/5 with latency | 7/7 local, 5/5 with latency | — |

## What the numbers say

- The store keys logs by date. On return to the senior dashboard, the screen requests today's key and reuses the cached logs. Median time to the ready condition was 44 ms with no added latency and 43 ms with 150 ms added per request. Before the change the medians were 86 ms and 216 ms respectively.
- **Not supported: "탭 전환 재요청 제거".**
  - In every run, one fewer request went to `/api/medications/logs/` (14 → 13). The other four requests account for the rest of the total (18 → 17). The post-change dashboard reuses today's cached logs on return.
  - At `10c0607`, `loadWeeklyStats` requests Monday–Sunday (7 days) and `loadHistoryTimeline` requests the preceding 3 days. Both use `getByDateRange`, which issues per-date requests. The saved request paths omit dates and callers, so the precise source and date of each of the 13 remaining requests are unresolved.
  - `/medications`, notifications and SSE subscribe are also re-requested.
- **Loading text on tab return.** In the measured build (`10c0607`, `SeniorDashboard.jsx:49`), `loading` starts as `true`. The DOM observer detected "불러오는 중" in all runs of both builds. At 150 ms of added latency, the median time from return navigation to ready data fell from 216 ms to 43 ms. The loading text's display duration and number of painted frames remain unmeasured.
- **Earlier manual timing.**
  - Absolute times depend on the network and the machine. Locally, initial load is about 0.44 s for both builds.
  - With 150 ms of latency added, the initial load improves by 15%, not 40–50%.
  - The PR's ratio may still have been real on the deployed environment. This run cannot confirm it.

## Files

- Each run records timing and `/api` request paths for the initial load and tab return. [Raw JSON results](./results/)
- The harness includes `stack.sh`, `seed.sql`, `measure.mjs` and `account.env.example`. [Test harness](./harness/)
- The team workspace copy (`docs/report/evidence/FRONT-137-dashboard-remeasure-01/`) also holds the gateway, auth and core logs, plus the real local test account file.
