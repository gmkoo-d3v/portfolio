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
  1. **Initial load**: hard navigation to `/dashboard` with the browser cache disabled (CDP). Measured as `performance.now()` at the first frame where the page shows a seeded medication name and no "불러오는 중" text. All `/api/*` requests until 2 s after that point are counted.
  2. **Tab return**: SPA navigation `/dashboard` → `/medication` → `/dashboard` through history and popstate. Measured as the time from the return navigation until the same ready condition. Also records whether "불러오는 중" appeared, and the `/api/*` requests in that window.
- **Runs**: 7 runs per build with no added latency. Then 5 runs per build with `LATENCY_MS=150`, a CDP per-request round-trip latency used as a rough stand-in for the remote k8s deployment.

## Results (median, min–max)

| Condition | Metric | before `2150ada` | after `10c0607` | change |
|---|---|---|---|---|
| local, no added latency | initial load | 442 ms (439–451) | 432 ms (414–448) | −2% |
| | tab return until data shown | 86 ms (71–97) | 44 ms (41–51) | −49% |
| 150 ms latency per request | initial load | 1043 ms (872–1065) | 886 ms (863–905) | −15% |
| | tab return until data shown | 216 ms (207–225) | 43 ms (35–52) | −80% |
| both | `/api` requests on initial load | 20 | 20 | 0 |
| both | `/api` requests on tab return | 18 | 17 | −1 |
| both | "불러오는 중" seen on tab return | yes (every run) | yes (every run, ~1 frame) | — |

## What the numbers say

- **Supported**: the `medicationLogStore` cache works for **today's** logs.
  - On tab return, the hero card no longer waits for the network. Data shows in about 44 ms whether latency is 0 or 150 ms.
  - Before the change, this time grows with latency (86 → 216 ms).
- **Not supported: "탭 전환 재요청 제거".**
  - Only 1 of 18 requests was removed, the `/medications/logs/{today}` call.
  - The weekly-history widget still calls `/api/medications/logs/{date}` **once per day for 13 days** on every mount. The cause is `getByDateRange` in `Front/src/core/services/api/medicationLogApiClient.js:58-70`, which loops over dates.
  - `/medications`, notifications and SSE subscribe are also re-requested.
- **Partly supported: "Spinner 제거".**
  - `loading` is local state that starts as `true` (`SeniorDashboard.jsx:49`). "불러오는 중" therefore still renders for about one frame before cached data resolves.
  - What changed is its length: about 216 ms before vs about 43 ms after at 150 ms latency. The text was not removed.
- **Not reproducible: "2.5~4.0 s → 1.5 s".**
  - Absolute times depend on the network and the machine. Locally, initial load is about 0.44 s for both builds.
  - With 150 ms of latency added, the initial load improves by 15%, not 40–50%.
  - The PR's ratio may still have been real on the deployed environment. This run cannot confirm it.

## Files

- `results/*.json`: per-run raw values, including the list of `/api` paths for initial load and for tab return
- `harness/`: `stack.sh`, `seed.sql`, `measure.mjs`, `account.env.example`
- The team workspace copy (`docs/report/evidence/FRONT-137-dashboard-remeasure-01/`) also holds the gateway, auth and core logs, plus the real local test account file.
