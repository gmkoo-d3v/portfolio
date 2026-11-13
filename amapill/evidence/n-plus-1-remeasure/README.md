# Evidence: ISSUE-112-n1-remeasure-01

- issue_ref: team repo Issue #112, PR #113 (private). Original copy: `docs/report/evidence/ISSUE-112-n1-remeasure-01/` in the team workspace (paths in "Reproduce" are relative to that workspace root)
- source_repo: spring-boot (origin KOSA2025-FINAL-PROJECT-TEAM3/spring-boot)
- run_date: 2026-11-04 (local KST ~09:03–09:10)
- kind: runtime measurement — real Spring Boot app, real MyBatis mappers, local MySQL 8.0 (docker-compose `amapill-mysql`)
- immutable: yes — logs and SQL lists copied byte-identical from the run directory (verified with `cmp` at copy time)

## Why this exists

Issue #112 and PR #113 state "queries 197 → 3 (98.5%)". Neither number was measured:

- **197** is the estimate written in the issue ("예상 개선 효과": 1 + 90 medication + 90 prescription + misc). The pre-fix code already deduplicated IDs with `Collectors.toSet()`, so lookups scale with distinct medications/prescriptions, not with log count. Nested selects were not counted.
- **3** is the number of mapper *calls* the PR checked (`findByUserIdAndDate`, `MedicationMapper.findByIds`, `PrescriptionMapper.findByIds`). The PR itself warned that `MedicationResultMap` nested selects could add queries.

This run measures both sides under the issue's reproduction conditions.

## Layout

| Path | Source commit | Contents |
|---|---|---|
| `before-bd6e399/` | `bd6e399` (= `bc0f66b^1`, pre-fix) | `app.log` (full stdout), `req{1,2,3}.sql` (SQL on the HTTP thread per request), `resp{1,2,3}.json` |
| `after-bc0f66b/` | `bc0f66b` (PR #113 merge, post-fix) | same files |
| `harness/seed.sql` | — | test data (user 9001) |
| `harness/run.sh` | — | app launch (port 18082, DB `mydb_n1`, MyBatis via SLF4J with thread name in pattern) |
| `harness/measure.sh` | — | 3 requests, counts `Preparing:` lines on `http-nio` threads per statement |

## Setup

- DB: `mydb_n1`, a full copy of local `mydb` (mysqldump as root), so `mydb` was not modified.
- Data (`harness/seed.sql`): user 9001, 4 prescriptions, 10 medications (3/3/2/2 per prescription), 3 schedules each (08/13/19h), 3 days → **90 logs**.
- Request: `GET /medications/logs` with header `X-User-Id: 9001`, no `date` (→ `findByUserId`, no on-demand insert). 3 requests per commit.
- Counting: only lines from `http-nio-*` threads, so scheduler/batch SQL is excluded. MyBatis logs `Preparing:` only for statements that reach JDBC (local-cache hits are not logged).
- Cross-check (post-fix, 1 extra request): MySQL `general_log` (log_output=TABLE) counted **17** SELECTs on medication/prescription tables — same as MyBatis. `general_log` was turned off and `log_output` restored to FILE afterwards. The general_log rows were not saved; the count is recorded here only.

## Results

All 3 requests per commit returned HTTP 200 with 90 items and identical SQL counts.

| Statement | before `bd6e399` | after `bc0f66b` |
|---|---|---|
| `MedicationLogMapper.findByUserId` | 1 | 1 |
| `MedicationMapper.findById` → `findByIds` | **10** | **1** |
| `PrescriptionMapper.findById` → `findByIds` | **4** | **1** |
| `MedicationMapper.findSchedulesByMedicationId` (nested) | 10 | 10 |
| `PrescriptionMapper.findMedicationsByPrescriptionId` (nested) | 4 | 4 |
| **Total SQL per request** | **29** | **17** (−41%) |

General form for this endpoint (M = distinct medications, P = distinct prescriptions):

- before: `1 + 2M + 2P`
- after: `3 + M + P`

The remaining `M + P` comes from nested selects in `MedicationResultMap` (`schedules`) and `PrescriptionResultMap` (`medications`). Schedules of medications re-loaded through the prescription path were not queried again (10, not 20); this matches MyBatis session-level caching of the same `findSchedulesByMedicationId` parameter.

Response time (curl `time_total`, local, 3 samples each): before 0.165 / 0.038 / 0.037 s, after 0.158 / 0.029 / 0.020 s. Too few samples and too small a dataset to support the issue's "3–5 s → 0.5 s"; that claim stays unmeasured.

## Conclusion

- PR #113 did remove the per-ID lookup loops (14 → 2 calls). The fix works for its stated scope.
- "197 → 3" is not supported. Measured under the issue's own conditions: **29 → 17**.
- Follow-up still open (as the PR noted): a lightweight result map without nested selects for the logs API. `PrescriptionSimpleResultMap` already exists and would remove the P nested queries, since the service reads only `getActive()`.

## Reproduce

```bash
git -C spring-boot worktree add ../.worktrees/spring-boot-after-n1 bc0f66b   # before: bd6e399
(cd .worktrees/spring-boot-after-n1 && ./gradlew bootJar -x test)
docker exec -i amapill-mysql mysql -umysql -p<pw> mydb_n1 < harness/seed.sql
harness/run.sh <worktree> after     # wait for "Started AmaPillBackendApplication"
harness/measure.sh after
```

`run.sh`/`measure.sh` write next to themselves; copy them into a scratch directory before running.
