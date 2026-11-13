# AMAPill — 개인 기여 포트폴리오

![AMAPill 프로젝트 소개와 개인 기여: 3인 팀, 개발 기간, 가족·예약·건강관리, AI 검색·가드레일, 알림 안정화·최적화](../assets/amapill-contributions.png)

[← 포트폴리오 목록](../README.md)

[인포그래픽 13종 파일 목록](./images/infographics/)

> MSA 기반 가족 건강관리 플랫폼 · 3인 팀 · 2025.11 ~ 2025.12 (7주 MVP)
> 개인 기여를 중심으로 설명하며, 팀 전체 구성과 공동 ERD는 별도 표기합니다. [공개 프로젝트 문서](https://github.com/KOSA2025-FINAL-PROJECT-TEAM3/.github) · [공개 프론트 코드](https://github.com/KOSA2025-FINAL-PROJECT-TEAM3/Front)

백엔드·Spring Cloud 관련 저장소는 비공개입니다. 아래 백엔드 PR·이슈 번호는 당시 변경 이력을 식별하기 위한 기록이며, 공개 열람 링크가 아닙니다. 설계·화면·변경 설명은 이 문서에서, 공개 소스와 프론트 PR은 프론트 저장소에서 확인할 수 있습니다.

어르신의 복약 관리를 가족이 함께 모니터링하는 웹 플랫폼입니다. 보호자는 가족 그룹으로 어르신의 복약·식단·병원 일정을 확인하고, 미복약이나 예약 시간이 되면 앱과 카카오톡으로 알림을 받습니다.

| 구분 | 내용 |
| --- | --- |
| 담당 역할 | Frontend UI 설계 · AI 가드레일 설계 · 알림 Fail-Safe · 가족/병원예약/질병/약품검색 풀스택 |
| Frontend | React 19, Zustand, MUI, Vite, Kakao Maps API |
| Backend | Spring Boot, MyBatis, Spring AI |
| DB | MySQL, Redis, PostgreSQL(pgvector) |
| Infra | Docker Compose, Apache Kafka |
| AI | GPT-4o-mini(의도 분류), GPT-4o(본 응답) |

**핵심 결과**

- 알림: Kafka·Redis 다단계 구조, 예외 시 차단하는 Block-by-default Fail-Safe
- N+1 개선: 로그 90건·약 10개·처방전 4개 조건에서 요청당 SQL 29회 → 17회 (−41%, 2026-11-04 재측정)
- 대시보드 최적화: 홈 복귀 후 표시 216ms → 43ms (−80%, 요청당 150ms 지연·5회 중앙값, 2026-11-04 재측정)
- AI 보안: 입력·출력·감사 가드레일 설계 (의도 분류·Redis 차단·Canary 검사, 검출·복구 경로 보완 필요)

---

## 1. 시스템 구성

팀 전체 구성입니다. 복약·알림·예약·AI 기능은 별도 서비스가 아니라 `spring-boot` 코어 서비스 안의 도메인으로 나뉘어 있습니다.

![AMAPill 시스템 구조](./images/infographics/system-overview.png)

로그인 시 auth-service가 발급한 JWT가 Gateway를 거쳐 프론트엔드로 돌아옵니다. 이후 프론트엔드가 JWT를 포함해 업무 API를 요청하면 Gateway가 검증하고 코어로 전달합니다. 코어는 카카오 알림에 필요한 토큰을 auth-service에서 별도 HTTP 호출로 조회합니다.

```mermaid
flowchart LR
  FE["Frontend<br/>React · Vite · MUI"] <-->|"HTTP 요청·응답"| GW["Spring Cloud Gateway<br/>JWT 검증 · 라우팅"]
  GW <-->|"로그인 요청 · JWT 응답"| AUTH["auth-service<br/>로그인 · 토큰 발급"]
  GW -->|"JWT 검증 후 업무 API 전달"| CORE["spring-boot 코어<br/>가족 · 복약 · 알림 · 병원예약 · 질병 · AI"]
  CORE <-->|"HTTP · 카카오 토큰 조회·응답"| AUTH
  CORE --> MYSQL[("MySQL")]
  CORE --> REDIS[("Redis<br/>캐싱 · 알림 상태 · 차단")]
  CORE --> PG[("PostgreSQL<br/>pgvector")]
  CORE -. "Kafka · AI 영구 차단 이벤트" .-> AUTH
  CORE --> EXT["External API<br/>OpenAI · 공공데이터(이약은요) · Kakao"]
```

- 배포(팀원 담당): 팀원 PC를 묶은 Kubernetes 클러스터에서 서비스했고, 파일 저장은 AWS 스토리지를 썼습니다. 저장소 배포 설정에서 gateway·auth-service·spring-boot는 각각 replica 2입니다. 현재 클러스터의 실제 상태는 이번 검토에서 조회하지 않았습니다.
- 로컬 개발은 Docker Compose로 했습니다.

### 데이터베이스 ERD (팀 공동 산출물)

아래 전체 ERD와 도메인별 ERD는 팀이 공동으로 설계하고 정리한 산출물입니다. 2025년 12월 26일 기준 v7.2이며, MySQL과 PostgreSQL의 테이블 27개를 포함합니다.

<details>
<summary>팀 공동 설계 전체 ERD 보기</summary>

![AMAPill 전체 ERD v7.2](./images/erd/AMApill_ERD_v7_2_Grouped.png)

</details>

컬럼과 관계를 확대해서 보려면 도메인별 이미지를 열어보세요.

- [인증·가족](./images/erd/AMApill_ERD_v7_2_Part1_Family.png)
- [복약·질병](./images/erd/AMApill_ERD_v7_2_Part2_Medication_Disease.png)
- [보안·병원 예약·AI](./images/erd/AMApill_ERD_v7_2_Part3_Security_Appointment_AI.png)

## 2. 담당 역할

| Frontend | Backend | Infra / DB |
| --- | --- | --- |
| 초기 요구사항 정의, 화면 흐름(User Flow) 기획 | 보안·알림·예약 기능 요구사항 구체화 | Gateway / auth 보강 범위 확정 |
| 병원 예약 기능 범위와 UX 우선순위 확정 | AI 보안 구조 설계 (계층식 방어, Three-Strike 정책) | Redis 캐싱 전략 수립·적용 (초대 세션 24h, AI 약품 정보 7일) |
| 성능 병목 진단과 개선안 적용 | 알림 정책 버그 진단, Redis 기반 설정 구조 재설계 | |
| FAB UX 수정안 도출과 검증 | 병원 예약 스케줄링 API 시나리오 정의 | |
| 카카오 오픈초대 방안 설계 | 공공 API·AI 보완 검색 경로와 Three-Strike 설계 (자동 폴백 한계는 4-3 참고) | |

## 3. 화면

### 가족 관리 · 보호자 대시보드

![가족 돌봄 흐름과 이메일·카카오톡 초대](./images/infographics/family-care-flow.png)

초대장은 이메일 또는 카카오톡으로 전달합니다. 이메일은 수신자에게 초대 메일을 발송하고, 카카오톡 공유창에서는 사용자가 수신 대상을 선택합니다. 데모에서는 **나와의 채팅에 공유 → 사용자가 친구에게 직접 전달**하는 방식을 사용했으며, 코드가 이 전달 경로를 강제하는 것은 아닙니다. 받은 사람은 로그인 후 초대를 확인·수락합니다.

<details>
<summary>실제 가족 초대 화면 보기</summary>

이메일 입력, 시니어·보호자 역할 선택, 초대 링크 생성, 카카오톡 공유, 수동 입력 코드를 확인할 수 있습니다.

![가족 초대 화면](./images/screens/14-family-invitation-form.png)

</details>

프로젝트 당시 서비스형 카카오 발송에 필요한 비즈니스 계정·권한 제약을 고려한 전달 방식입니다. 아래는 카카오톡 공유로 '나와의 채팅'에 보내 받은 실제 초대장 캡처입니다.

![나와의 채팅에서 받은 실제 카카오톡 초대장 카드](./images/screens/13-kakao-invitation-card.png)

기존 링크형 초대 캡처도 함께 보존합니다.

![실제 카카오톡 가족 초대 캡처](./images/screens/12-kakao-family-invite.png)

| 가족 관리 | 보호자 대시보드 |
| --- | --- |
| ![가족 관리](./images/screens/01-family-management.png) | ![보호자 대시보드](./images/screens/02-caregiver-dashboard.png) |

- 보호자-어르신 가족 그룹 관리의 요구사항과 기능 흐름을 맡았습니다. 초대 링크·코드는 48시간 유효하고, 초대 세션은 Redis에 24시간 캐싱합니다.
- 보호자가 어르신의 복약 현황, 지난 7일 기록, 최근 활동 로그를 한 화면에서 보도록 구성했습니다.

### 병원 일정 등록 · 병원 검색

![병원 검색에서 진료 일정 등록까지](./images/infographics/hospital-search-registration.png)

| 진료 일정 캘린더 | 병원 검색 | 일정 등록 |
| --- | --- | --- |
| ![진료 일정](./images/screens/03-appointment-calendar.png) | ![병원 검색](./images/screens/04-hospital-search.png) | ![일정 등록](./images/screens/05-appointment-form.png) |

- 보호자가 병원을 검색해 진료 일정을 등록하고, 월별 캘린더로 가족 구성원의 일정을 확인합니다.
- Kakao Maps 검색 결과를 고르면 병원명·주소·전화번호가 자동으로 채워집니다.

### 알림 · 약품 검색

| 알림 | 약품 검색 |
| --- | --- |
| ![알림](./images/screens/06-notifications.png) | ![약품 검색](./images/screens/07-medication-search.png) |

- 알림: 중요 알림 우선 노출, 날짜별 그룹화, 읽음 처리, 무한 스크롤(Intersection Observer + 기본 페이지 크기 20).
- 약품 검색: 약품명으로 공공 API를 조회하고 처방전에 추가합니다. 정상 빈 결과에서는 `AI 검색` 버튼으로 직접 요청합니다. 프론트 요청 실패 시 자동 AI 재요청을 시도하지만, MFDS 클라이언트가 잡은 예외는 빈 목록으로 반환되므로 이 경로에서는 자동 전환되지 않습니다(상세 조건은 4-3 참고).

### 질병 관리 · PDF 리포트

![질병 관리와 PDF 출력 흐름](./images/infographics/disease-pdf-export.png)

![질병 관리와 PDF 리포트](./images/screens/08-disease-pdf.png)

- 질병 등록·수정·휴지통(soft delete)과 복원 흐름을 설계했습니다.
- 가족 권한을 검증한 뒤 질병 목록, 연관 약물, 최근 30일 복약 순응도 차트를 PDF로 출력합니다. OpenPDF와 한글 폰트를 쓰고, 법적 고지 문구와 접근 로그를 남깁니다.

---

## 4. 구현 및 트러블슈팅

### 4-1. AI 보안 — 입력·출력·감사 가드레일

![AI 보안의 8개 구성 요소와 구현 한계](./images/infographics/ai-guard-8-layers.png)

> 그림의 L1~L8은 포트폴리오의 구성 요소 구분이며 실행 순서가 아닙니다. 캐시 미적중 시 주요 경로는 의도 분류 → 정규화·Redis 차단 확인 → 위험 검사 → 본 응답 → 출력 검사입니다. L1은 Gateway가 아닌 코어 서비스의 Redis 조회입니다. 과거 PR의 계층 번호와 현재 코드의 L3·L7 표기가 달라, 아래에서는 구현 역할을 함께 설명합니다.

| 문제 | 설계 |
| --- | --- |
| 메인 LLM(GPT-4o)이 목적 외 질문까지 처리하면 API 비용과 지연이 커집니다. | **L5**에서 gpt-4o-mini로 의도(DRUG / SYMPTOM / GENERAL_CHAT)를 먼저 분류하고, 결과를 Redis에 1시간 캐싱합니다. 엔드포인트와 맞지 않는 요청은 L6에 도달하기 전에 막습니다. |
| 투명 문자(Zero-width)나 릿스피크(`1gn0r3`)로 정규식 필터를 우회합니다. | **L2**에서 ICU4J NFKC 정규화와 투명 문자 제거, **L3**에서 정규식으로 탐지합니다. 위반은 Redis 카운터 기반 Three-Strike(경고 → 1시간 차단 → 영구 차단)로 설계했고, 단계별 동작은 설정값으로 둡니다. 현재 저장소의 `application.properties`는 세 단계 모두 `WARNING`입니다. 실제 배포 시 적용값은 별도 확인이 필요합니다. |
| 시스템 프롬프트 유출을 탐지해야 합니다. | **L7**은 Canary 검출 시 횟수와 무관하게 영구 차단하도록 설계했습니다. 현재 증상 검색의 토큰 삽입 누락과 출력 정규화 후 원본 토큰 비교 문제를 확인해 보완 과제로 분리했습니다. |

- 영구 차단 시 Kafka 이벤트(`user.ai.ban.events`)를 발행하고 auth-service가 DB에 기록하는 코드가 있습니다. 실제 이벤트 전달·DB 반영은 이번 검토에서 실행 확인하지 않았습니다. 차단 판정은 Redis 키로 하며, DB 값을 다시 불러오는 복구 경로는 후속 과제입니다.
- 위반 이력은 `abuse_audit_log`에 저장을 시도합니다(L8). 저장 실패는 로그로 남기며, 관리자 초기화는 Redis 키만 삭제합니다. Auth DB 차단 이력과의 해제 동기화는 후속 과제입니다.
- 한계: AI 약품 결과 캐시는 약품명 기준이며 사용자 ID를 키에 포함하지 않습니다. Spring 캐시 프록시를 통한 적중 시 메서드 내부 입력·출력 가드가 생략됩니다. 출력 검사의 길이 제한 뒤에 있는 Canary도 탐지하지 못하며, Kafka 발행 실패 후 차단 이력을 자동 재동기화하는 경로는 확인되지 않았습니다.
- PR: `spring-boot #76` (비공개 변경 기록)

### 4-2. 병원 예약 스케줄링 — 3단계 알림과 중복 발송 방지

![병원 예약 3단계 알림](./images/infographics/hospital-reminder-3-stage.png)

![병원 예약 알림 중복 발송 방지](./images/infographics/hospital-reminder-claim.png)

- 기본 정책은 전날 오전 9시·2시간 전·30분 전의 세 시점입니다. 각 시점을 채널별로 확장하므로 기본 `SSE,KAKAO` 설정에서는 `SKIPPED`를 포함한 알림 객체 6개를 생성합니다. 이는 DB 저장 성공 건수나 수신자별 발송 횟수를 뜻하지 않습니다. 전날·2시간 전 시점이 지났으면 `SKIPPED_BY_POLICY`로 건너뜁니다. 30분 전 시점이 지났어도 진료 전이면 즉시 발송 대상으로 등록합니다.
- 예약 스케줄러는 기본 1분 주기로 발송 대상을 조회하고 SSE·Kakao 서비스를 직접 호출합니다. 복약 미복용의 Kafka 경로와 구분됩니다. 예약 정보는 `bulkFetchAppointments()`로 한 번에 조회해 N+1을 피했습니다.
- 다중 서버에서는 같은 알림이 여러 번 나갈 수 있습니다. 그래서 `UPDATE ... SET status = 'PROCESSING' WHERE status = 'PENDING'`으로 먼저 선점(Claim)한 서버만 발송하게 했습니다. 10분 이상 `PROCESSING`에 머문 알림은 기본 설정에 따라 다시 `PENDING`으로 되돌립니다. 외부 채널의 정확히 한 번 전달까지 보장하는 구조는 아닙니다.
- 저장소의 Kubernetes 배포 설정은 spring-boot Pod 2개입니다. 두 스케줄러가 같은 `PENDING` 알림을 동시에 선점하지 않도록 조건부 UPDATE를 사용합니다. 실제 운영 인스턴스 수는 이번 검토에서 조회하지 않았습니다.
- PR: `spring-boot #116` (비공개 변경 기록) (백엔드) · `spring-boot #129` (비공개 변경 기록) (30분 전 알림 누락 수정) · [Front #133](https://github.com/KOSA2025-FINAL-PROJECT-TEAM3/Front/pull/133) (프론트엔드)

### 4-3. 약품 검색과 AI 보완 Fallback

![약품 검색과 AI 보완 Fallback](./images/infographics/medication-search-fallback.png)

| 구분 | 내용 |
| --- | --- |
| Problem | 공공 API 장애·타임아웃에 대비해 AI 보완 검색 경로를 추가했습니다. 연동 다음날 장애를 경험했다는 회고와 별개로, 당시 사고의 원본 로그는 보관 근거가 없습니다. |
| Solution | 공공 API 클라이언트는 연결 5초·읽기 30초로 구성되어 있습니다. 프론트는 기본 검색 요청이 실패하면 AI 검색을 시도하고, 정상 빈 결과에서는 사용자가 `AI 검색` 버튼으로 요청합니다(`GET /api/medications/search/ai`). 자동 요청 조건은 `isTimeout` 또는 인증 오류(401/403)가 아닌 실패이며, AI 결과 캐시의 설정 TTL은 7일입니다. |
| 악용 방지 | 캐시 미적중 AI 생성 경로에서 의도·입력·출력 가드를 평가합니다. 코어 서비스의 자동 폴백 분기에는 선행 차단 확인이 있지만 프론트 자동 요청과 직접 AI 버튼은 AI 엔드포인트를 호출합니다. 약품명 기준 결과 캐시 적중 시 해당 메서드의 가드가 생략되는 한계가 있습니다. |
| 확인 결과 | AI 검색·캐시 경로는 코드로 확인했습니다. 그러나 현재 `MFDSApiClient`가 외부 호출 예외를 빈 목록으로 바꾸고 상위 서비스가 정상 빈 결과로 반환하므로, 이 예외가 백엔드 자동 폴백까지 전달되지 않습니다. 장애 시 연속 검색 성공·비용 절감은 실측 성과로 제시하지 않습니다. |

PR: `spring-boot #47` (비공개 변경 기록) (약품 검색·AI 엔드포인트) · `spring-boot #115` (비공개 변경 기록) (AI 약품 정보 캐싱)

### 4-4. N+1 쿼리 최적화

![N+1 쿼리 문제 해결](./images/infographics/n-plus-1.png)

| 구분 | 내용 |
| --- | --- |
| Problem | 복약 로그를 조회한 뒤 연관 Medication·Prescription을 ID마다 `findById`로 하나씩 조회했습니다. 약물 수(M)·처방전 수(P)만큼 DB 왕복이 늘어납니다. |
| Solution | 로그를 조회한 뒤 `medicationId`·`prescriptionId`를 Set으로 모아 MyBatis `IN` 절 `findByIds`로 한 번에 조회하고, 결과를 Map으로 바꿔 응답을 조립합니다. |
| Result | 로그 90건(약 10·처방전 4) 기준 요청당 SQL **29회 → 17회(−41%)**. 단건 조회 14회가 IN 절 2회로 줄었습니다. |
| Verify | 변경 전(`bd6e399`)·후(`bc0f66b`) 커밋을 같은 데이터로 띄워 요청 스레드의 SQL을 statement별로 셌고, MySQL general_log로 교차 확인했습니다. 일반식은 전 `1 + 2M + 2P`, 후 `3 + M + P`입니다. |
| 한계 | 남은 14회는 ResultMap의 nested select(약물별 스케줄, 처방전별 약물)입니다. PR에 후속 과제로 적어 두었고, nested 없는 ResultMap으로 분리하는 것이 다음 단계입니다. 응답 시간은 측정 근거가 부족해 적지 않았습니다. |

PR: `spring-boot #113` (비공개 변경 기록) · 측정 증거: [`evidence/n-plus-1-remeasure/`](./evidence/n-plus-1-remeasure/README.md)

> 당시 이슈·PR에는 "197 → 3"으로 적혀 있었습니다. 197은 이슈 작성 때의 추정치였고 3은 매퍼 호출 횟수였습니다. 2026-11-04 실측 결과로 바로잡았습니다.

### 4-5. 알림 시스템 안정화

![실시간 알림 구조](./images/infographics/realtime-notification.png)

![알림 시스템 안정화 및 개선](./images/infographics/notification-stability.png)

복약 미복용은 `medication.missed.aggregated` Kafka 이벤트를 소비해 알림·SSE와 카카오 발송으로 이어집니다. 병원 예약은 예약 스케줄러의 SSE·Kakao 직접 호출 경로입니다. SSE의 Pod 간 전달에는 Redis Pub/Sub를 사용합니다.

> 역할 구분: 실시간 알림의 기반 구조(SSE, Kafka→카카오 발송, Redis Pub/Sub 전달)는 팀장이 구현했습니다. 저는 버그 수정과 기능 추가(초대 수락 SSE 이벤트, 초기 401·SSE 루프 수정, 무한 스크롤, 스케줄러 500 에러 수정)를 맡았고, 아래의 Redis 기반 안정화를 설계·구현했습니다.

| 구분 | 내용 |
| --- | --- |
| Problem | 알림을 꺼도 발송되거나, 오프라인 상태에서 미복약 알림이 추적되지 않았습니다. 원인은 설정 조회 중 예외가 나면 "발송 허용"으로 넘어가는 정책 버그였습니다. 배포 중이라 MySQL 스키마를 바꿀 수 없었고, 프론트 API 경로도 유지해야 했습니다. |
| Solution | ① `shouldSend`가 예외 시 `true` 대신 `false`를 반환하도록 바꿨습니다(Block-by-default). ② DB를 건드리지 않고 다단계 상태(`step`/`lastSent`)와 시니어별 설정을 Redis에 올렸습니다. ③ `subjectUserId`를 추가해 식단·카카오 알림을 대상별로 제어합니다. ④ 오프라인 로그를 자동 생성하고, 30분 고정 cron이던 감시 주기와 재발송 간격을 설정값으로 뺐습니다. |
| Result | 설정 조회 예외 시 발송을 차단하고, 단계별 재알림과 시니어별 식단·카카오 알림 제어를 적용했습니다. 설정 예외 차단과 외부 전달 실패는 구분해야 하며, 전송·상태 저장 오류가 있는 경우의 전달 보장은 이번 검토에서 확인하지 않았습니다. |

**설정값 외부화** — 알림 횟수와 체크 주기를 코드 수정 없이 바꿀 수 있습니다.

```properties
# 첫 단계는 즉시 허용, 이후 값은 직전 발송 기준 대기 분. 목록 길이가 총 단계 수
amapill.notification.missed.intervals=0,5,30
# 미복용 체크 스케줄러 주기(밀리초, 기본 30초)
amapill.medication.check-interval-ms=30000
```

이 설정의 예시는 첫 처리 시 즉시 → 직전 발송 5분 후 → 다시 직전 발송 30분 후로, 누적 약 0·5·35분입니다. 복약 예정 시각부터 정확히 같은 시각에 도달한다는 뜻은 아니며, 체크·처리 지연이 누적될 수 있습니다.

다단계 상태 키 `medication:missed:step:{로그ID}`와 `medication:missed:lastSent:{로그ID}`에 각각 24시간 TTL을 설정합니다.

**Redis 기반 시니어별 설정** — DB 구조 변경을 피하려고 가족 알림 설정을 Redis Hash에 저장합니다. 화면에서 바꾼 설정이 `family:notif:settings:v2:{그룹}:{사용자}` 키의 `senior:{id}` 필드에 들어갑니다. 키의 사용자는 설정하는 보호자이며, 시니어별 값이 없으면 가족 기본 설정을 따릅니다.

| 가족 알림 설정 화면 | Redis에 저장된 설정 |
| --- | --- |
| ![가족 알림 설정](./images/screens/10-family-notification-settings.png) | ![Redis 설정 Hash](./images/screens/11-redis-settings-hash.png) |

PR: `spring-boot #141` (비공개 변경 기록) (Fail-Safe·다단계 알림·설정 외부화) · `spring-boot #143` (비공개 변경 기록) (시니어별 세부 제어)

**알림 목록의 무한 스크롤**

![알림 목록 무한 스크롤 흐름](./images/infographics/notification-infinite-scroll.png)

화면 하단의 감지 대상이 보이면 다음 페이지를 요청해 목록에 추가합니다. 페이지 크기의 기본값은 20이며 환경 설정으로 조정할 수 있습니다. 서버 응답이 마지막 페이지임을 알리면 추가 조회를 종료합니다.

### 4-6. 대시보드 성능 최적화

![프론트엔드 성능 최적화](./images/infographics/frontend-performance.png)

| 단계 | 내용 |
| --- | --- |
| 1 | Zustand 셀렉터에 `shallow` 비교를 적용해 불필요한 리렌더 방지 |
| 2 | 정적 위젯에 `React.memo` 적용 |
| 3 | SeniorDashboard API 호출 정리, `medicationLogStore`로 오늘 복약 로그 캐싱 (홈 복귀 시 API 요청 18 → 17건) |
| 4 | 깊은 컴포넌트 최적화 |

결과: 홈 복귀 후 데이터 표시 **216ms → 43ms(−80%)**, 초기 로딩 1043ms → 886ms(−15%). 요청당 150ms 지연·같은 데이터·각 5회 측정의 중앙값이며, PR #137 직전(`2150ada`)·PR #139 머지(`10c0607`)를 2026-11-04에 재측정했습니다([증거](./evidence/dashboard-remeasure/README.md)).

당시 PR에는 "2.5~4.0초 → 1.5초"로 적었지만, 수동으로 측정해서 원본 기록이 없습니다.

한계: 로딩 표시는 약 1프레임 남아 있어 제거된 것이 아닙니다. 캐시는 오늘 로그에만 적용되고, 주간 기록 위젯이 날짜별로 13번 다시 요청합니다(홈 복귀 시 API 18 → 17건). 날짜 범위 API로 묶는 것이 다음 단계입니다.

PR: [Front #137](https://github.com/KOSA2025-FINAL-PROJECT-TEAM3/Front/pull/137) (1~3단계) · [Front #139](https://github.com/KOSA2025-FINAL-PROJECT-TEAM3/Front/pull/139) (4단계)

---

## 5. 회고

- 여러 Pod에서 같은 스케줄러가 동시에 돌기 때문에, 중복 발송 방지와 Fail-Safe처럼 "동시에 실행되거나 설정 조회가 실패하는 경우"를 먼저 정의하고 구현했습니다.
- 구현에는 AI 페어 프로그래밍을 활용했고, 요구사항 정의와 정책 설계, 원인 진단과 검증을 직접 맡았습니다.
