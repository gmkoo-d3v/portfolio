# AMAPill — 개인 기여 포트폴리오

![AMAPill 프로젝트 소개와 개인 기여: 3인 팀, 개발 기간, 가족·예약·건강관리, AI 검색·가드레일, 알림 안정화·최적화](../assets/amapill-contributions.png)

[← 포트폴리오 목록](../README.md)

[인포그래픽 13종 파일 목록](./images/infographics/)

> MSA 기반 가족 건강관리 플랫폼 · 3인 팀 · 2025.11 ~ 2025.12 (7주 MVP)
> 이 문서는 제가 맡은 범위만 다룹니다. [공개 프로젝트 문서](https://github.com/KOSA2025-FINAL-PROJECT-TEAM3/.github) · [공개 프론트 코드](https://github.com/KOSA2025-FINAL-PROJECT-TEAM3/Front)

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
- N+1 개선: 쿼리 197개 → 3개 (98.5%↓)
- 대시보드 최적화: 초기 로딩 2.5초 → 1.5초 (40%↓)
- AI 보안: 8계층 가드레일 (Intent 분류 + Canary Token 자동 차단)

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

- 배포(팀원 담당): 팀원 PC를 묶은 Kubernetes 클러스터에서 서비스했고, 파일 저장은 AWS 스토리지를 썼습니다. gateway·auth-service·spring-boot는 각각 Pod 2개(replica)로 실행됩니다.
- 로컬 개발은 Docker Compose로 했습니다.

### 데이터베이스 ERD

2025년 12월 26일 기준 팀 프로젝트의 ERD v7.2입니다. MySQL과 PostgreSQL의 테이블 27개를 포함합니다.

<details>
<summary>전체 ERD 보기</summary>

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
| 카카오 오픈초대 방안 설계 | AI 약물 검색 2단 Fallback + Three-Strike 설계 | |

## 3. 화면

### 가족 관리 · 보호자 대시보드

![가족 돌봄 흐름과 이메일·카카오톡 초대](./images/infographics/family-care-flow.png)

초대장은 이메일 또는 카카오톡으로 전달합니다. 이메일은 수신자에게 초대 메일을 발송하고, 카카오톡은 데모에서 **나에게 보내기 → 사용자가 친구에게 직접 전달**하는 방식을 사용했습니다. 받은 사람은 로그인 후 초대를 확인·수락합니다.

프로젝트 당시 서비스형 카카오 발송에 필요한 비즈니스 계정·권한 제약을 고려한 전달 방식입니다. 아래는 실제 카카오톡 초대장 캡처입니다.

![실제 카카오톡 초대장 카드](./images/screens/13-kakao-invitation-card.png)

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

- 알림: 중요 알림 우선 노출, 날짜별 그룹화, 읽음 처리, 무한 스크롤(Intersection Observer + 페이지 크기 20).
- 약품 검색: 약품명으로 공공 API를 조회하고 처방전에 추가합니다. API가 실패하면 AI 보완 검색으로 자동 전환되고, 결과가 없으면 `AI 검색`으로 직접 요청할 수 있습니다.

### 질병 관리 · PDF 리포트

![질병 관리와 PDF 출력 흐름](./images/infographics/disease-pdf-export.png)

![질병 관리와 PDF 리포트](./images/screens/08-disease-pdf.png)

- 질병 등록·수정·휴지통(soft delete)과 복원 흐름을 설계했습니다.
- 가족 권한을 검증한 뒤 질병 목록, 연관 약물, 최근 30일 복약 순응도 차트를 PDF로 출력합니다. OpenPDF와 한글 폰트를 쓰고, 법적 고지 문구와 접근 로그를 남깁니다.

---

## 4. 구현 및 트러블슈팅

### 4-1. AI 프롬프트 가드 — 8계층 방어

![AI 가드 8계층](./images/infographics/ai-guard-8-layers.png)

| 문제 | 설계 |
| --- | --- |
| 메인 LLM(GPT-4o)이 목적 외 질문까지 처리하면 API 비용과 지연이 커집니다. | **L5**에서 gpt-4o-mini로 의도(DRUG / SYMPTOM / GENERAL_CHAT)를 먼저 분류하고, 결과를 Redis에 1시간 캐싱합니다. 엔드포인트와 맞지 않는 요청은 L6에 도달하기 전에 막습니다. |
| 투명 문자(Zero-width)나 릿스피크(`1gn0r3`)로 정규식 필터를 우회합니다. | **L2**에서 ICU4J NFKC 정규화와 투명 문자 제거, **L3**에서 정규식 탐지 후 Redis 카운터 기반 Three-Strike(경고 → 1시간 차단 → 영구 차단)를 적용합니다. |
| 앞 계층을 모두 뚫고 시스템 프롬프트가 유출될 수 있습니다. | **L7**에서 프롬프트에 무작위 Canary Token을 넣고, 응답에 그 토큰이 보이면 즉시 영구 차단합니다. |

- 영구 차단은 Kafka 이벤트(`user.ai.ban.events`)로 auth-service에 전달해 DB에 저장합니다. Redis가 재시작돼도 차단이 유지됩니다.
- 차단과 탐지 이력은 `abuse_audit_log`에 남기고(L8), 관리자 API로 상태를 복구할 수 있습니다.
- PR: `spring-boot #76` (비공개 변경 기록)

### 4-2. 병원 예약 스케줄링 — 3단계 알림과 중복 발송 방지

![병원 예약 3단계 알림](./images/infographics/hospital-reminder-3-stage.png)

![병원 예약 알림 중복 발송 방지](./images/infographics/hospital-reminder-claim.png)

- 예약을 만들면 알림 3건(전날 오전 9시, 2시간 전, 30분 전)을 자동 생성합니다. 이미 지난 시점은 `SKIPPED_BY_POLICY`로 건너뜁니다.
- 스케줄러가 1분마다 발송 대상을 조회해 SSE와 카카오톡으로 보냅니다. 예약 정보는 `bulkFetchAppointments()`로 한 번에 조회해 N+1을 피했습니다.
- 다중 서버에서는 같은 알림이 여러 번 나갈 수 있습니다. 그래서 `UPDATE ... SET status = 'PROCESSING' WHERE status = 'PENDING'`으로 먼저 선점(Claim)한 서버만 발송하게 했습니다. 오래 `PROCESSING`에 머문 알림은 다시 `PENDING`으로 되돌립니다.
- 운영 환경에서 spring-boot가 Pod 2개로 실행되므로, 두 스케줄러가 같은 알림을 동시에 집는 상황을 이 방식으로 막았습니다.
- PR: `spring-boot #116` (비공개 변경 기록) (백엔드) · `spring-boot #129` (비공개 변경 기록) (30분 전 알림 누락 수정) · [Front #133](https://github.com/KOSA2025-FINAL-PROJECT-TEAM3/Front/pull/133) (프론트엔드)

### 4-3. 약품 검색과 AI 보완 Fallback

![약품 검색과 AI 보완 Fallback](./images/infographics/medication-search-fallback.png)

| 구분 | 내용 |
| --- | --- |
| Problem | 공공 API(이약은요)에 장애나 타임아웃이 생기면 약품 검색 자체가 실패했습니다. 실제로 연동 다음날 API 서버가 다운됐습니다. |
| Solution | 공공 API 호출에 연결 5초 타임아웃을 두고, 실패하면 자동으로 OpenAI 보완 검색(Fallback)으로 넘어갑니다. 결과가 없을 때는 사용자가 `AI 검색` 버튼으로 직접 요청합니다(`GET /api/medications/search/ai`). AI 결과는 Redis에 7일 캐싱합니다(`aiDrugInfo`). |
| 악용 방지 | 4-1의 가드와 Three-Strike를 그대로 적용합니다. 차단된 사용자는 Fallback에서 제외되고, 화면에는 차단 대신 일반 검색 실패로 보입니다. |
| Result | 공공 API 장애에도 검색이 이어지고, 같은 약을 다시 물을 때는 캐시로 바로 응답해 AI 비용이 들지 않습니다. |

PR: `spring-boot #47` (비공개 변경 기록) (약품 검색·AI 엔드포인트) · `spring-boot #115` (비공개 변경 기록) (AI 약품 정보 캐싱)

### 4-4. N+1 쿼리 최적화

![N+1 쿼리 문제 해결](./images/infographics/n-plus-1.png)

| 구분 | 내용 |
| --- | --- |
| Problem | 복약 로그 90건을 조회할 때 연관 Medication·Prescription을 루프 안에서 하나씩 조회해 쿼리 197개가 실행됐습니다(메인 1 + Medication 최대 90 + Prescription 최대 90 + 기타). 로그가 늘수록 DB 왕복이 선형으로 증가합니다. |
| Solution | 로그를 조회한 뒤 `medicationId`·`prescriptionId`를 Set으로 모아 MyBatis `IN` 절 `findByIds`로 한 번에 조회하고, 결과를 Map으로 바꿔 응답을 조립합니다. |
| Result | 쿼리 197개 → 3개(98.5% 감소), 로그 수에 비례하던 쿼리 증가 제거 |

PR: `spring-boot #113` (비공개 변경 기록)

### 4-5. 알림 시스템 안정화

![실시간 알림 구조](./images/infographics/realtime-notification.png)

![알림 시스템 안정화 및 개선](./images/infographics/notification-stability.png)

| 구분 | 내용 |
| --- | --- |
| Problem | 알림을 꺼도 발송되거나, 오프라인 상태에서 미복약 알림이 추적되지 않았습니다. 원인은 설정 조회 중 예외가 나면 "발송 허용"으로 넘어가는 정책 버그였습니다. 배포 중이라 MySQL 스키마를 바꿀 수 없었고, 프론트 API 경로도 유지해야 했습니다. |
| Solution | ① `shouldSend`가 예외 시 `true` 대신 `false`를 반환하도록 바꿨습니다(Block-by-default). ② DB를 건드리지 않고 다단계 상태(`step`/`lastSent`)와 시니어별 설정을 Redis에 올렸습니다. ③ `subjectUserId`를 추가해 식단·카카오 알림을 대상별로 제어합니다. ④ 오프라인 로그를 자동 생성하고, 30분 고정 cron이던 감시 주기와 재발송 간격을 설정값으로 뺐습니다. |
| Result | 원치 않는 발송과 누락을 함께 해결했고, 식단·카카오 알림을 시니어별로 끌 수 있게 됐습니다. |

**설정값 외부화** — 알림 횟수와 체크 주기를 코드 수정 없이 바꿀 수 있습니다.

```properties
# 미복용 알림 재발송 간격(분 단위, 0=즉시). 숫자 개수만큼 재전송
amapill.notification.missed.intervals=0,5,30
# 미복용 체크 스케줄러 주기(밀리초, 기본 30초)
amapill.medication.check-interval-ms=30000
```

운영(prod) 설정에서는 재발송 간격을 `0,30`, 체크 주기를 10분(`600000`)으로 조정해 환경별로 다르게 운영했습니다. 다단계 상태 키(`medication:missed:step:{로그ID}`)는 24시간 TTL로 관리합니다.

**Redis 기반 시니어별 설정** — DB 구조 변경을 피하려고 가족 알림 설정을 Redis Hash에 저장합니다. 화면에서 바꾼 설정이 `family:notif:settings:v2:{그룹}:{사용자}` 키의 `senior:{id}` 필드에 그대로 들어갑니다.

| 가족 알림 설정 화면 | Redis에 저장된 설정 |
| --- | --- |
| ![가족 알림 설정](./images/screens/10-family-notification-settings.png) | ![Redis 설정 Hash](./images/screens/11-redis-settings-hash.png) |

PR: `spring-boot #141` (비공개 변경 기록) (Fail-Safe·다단계 알림·설정 외부화) · `spring-boot #143` (비공개 변경 기록) (시니어별 세부 제어)

**알림 목록의 무한 스크롤**

![알림 목록 무한 스크롤 흐름](./images/infographics/notification-infinite-scroll.png)

화면 하단의 감지 대상이 보이면 다음 페이지를 요청해 목록에 추가합니다. 페이지 크기는 20이며, 더 이상 데이터가 없으면 추가 조회를 종료합니다.

### 4-6. 대시보드 성능 최적화

![프론트엔드 성능 최적화](./images/infographics/frontend-performance.png)

| 단계 | 내용 |
| --- | --- |
| 1 | Zustand 셀렉터에 `shallow` 비교를 적용해 불필요한 리렌더 방지 |
| 2 | 정적 위젯에 `React.memo` 적용 |
| 3 | SeniorDashboard API 호출 정리, `medicationLogStore` 캐싱으로 탭 전환 시 재요청 제거 |
| 4 | 깊은 컴포넌트 최적화 |

결과: 초기 로딩 2.5초 → 1.5초, 탭 전환 시 1.5초 Spinner 제거.

PR: [Front #137](https://github.com/KOSA2025-FINAL-PROJECT-TEAM3/Front/pull/137) (1~3단계) · [Front #139](https://github.com/KOSA2025-FINAL-PROJECT-TEAM3/Front/pull/139) (4단계)

---

## 5. 회고

- 여러 Pod에서 같은 스케줄러가 동시에 돌기 때문에, 중복 발송 방지와 Fail-Safe처럼 "동시에 실행되거나 설정 조회가 실패하는 경우"를 먼저 정의하고 구현했습니다.
- 구현에는 AI 페어 프로그래밍을 활용했고, 요구사항 정의와 정책 설계, 원인 진단과 검증을 직접 맡았습니다.
