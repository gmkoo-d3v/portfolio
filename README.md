# 안녕하세요, gmkoo입니다.

**AI와 함께 서비스를 구현하고, 설계·의사결정·검증을 직접 주도하는 개발자입니다.**

Java·Spring Boot 기반 백엔드와 React 기반 화면을 연결하고, LLM·벡터 검색을 서비스 흐름에 적용해 왔습니다. 기능 구현 과정에서 만난 성능 병목과 장애를 해결하고, 그 판단과 근거를 다음 작업에서도 이어갈 수 있도록 CodeGuide를 만들고 있습니다.

이 포트폴리오는 팀 전체 기능과 **제가 맡은 범위**를 구분합니다. 아래 링크에서 개인 기여와 공개된 구현 근거를 확인할 수 있습니다. AMAPill은 개인 기여 문서와 조직의 공개 프론트·문서 저장소로, DocuMind·ZeniManager는 개인 기여 README를 작성한 포크로, CodeGuide는 본인 저장소로 연결합니다.

## 사용한 기술

아래 프로젝트에서 사용한 기술입니다. 프로젝트별 적용 범위는 각 소개와 상세 문서에 표시했습니다.

| Category | Technologies |
| --- | --- |
| **Backend** | ![Java](https://img.shields.io/badge/Java-ED8B00?style=flat-square&logo=openjdk&logoColor=white) ![Spring Boot](https://img.shields.io/badge/Spring_Boot-6DB33F?style=flat-square&logo=springboot&logoColor=white) ![MyBatis](https://img.shields.io/badge/MyBatis-242424?style=flat-square) ![Python](https://img.shields.io/badge/Python-3776AB?style=flat-square&logo=python&logoColor=white) |
| **Frontend / Desktop** | ![React](https://img.shields.io/badge/React-61DAFB?style=flat-square&logo=react&logoColor=black) ![TypeScript](https://img.shields.io/badge/TypeScript-3178C6?style=flat-square&logo=typescript&logoColor=white) ![JavaScript](https://img.shields.io/badge/JavaScript-F7DF1E?style=flat-square&logo=javascript&logoColor=black) ![Vite](https://img.shields.io/badge/Vite-646CFF?style=flat-square&logo=vite&logoColor=white) ![Zustand](https://img.shields.io/badge/Zustand-443E38?style=flat-square) ![MUI](https://img.shields.io/badge/MUI-007FFF?style=flat-square&logo=mui&logoColor=white) ![Streamlit](https://img.shields.io/badge/Streamlit-FF4B4B?style=flat-square&logo=streamlit&logoColor=white) ![Electron](https://img.shields.io/badge/Electron-47848F?style=flat-square&logo=electron&logoColor=white) |
| **AI / Retrieval** | ![Spring AI](https://img.shields.io/badge/Spring_AI-6DB33F?style=flat-square&logo=spring&logoColor=white) ![LangChain](https://img.shields.io/badge/LangChain-1C3C3C?style=flat-square&logo=langchain&logoColor=white) ![OpenAI Embedding](https://img.shields.io/badge/OpenAI_Embedding-412991?style=flat-square) ![ChromaDB](https://img.shields.io/badge/ChromaDB-FF6B35?style=flat-square) ![BM25](https://img.shields.io/badge/BM25-445B78?style=flat-square) ![pgvector](https://img.shields.io/badge/pgvector-336791?style=flat-square) |
| **Database / Cache** | ![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=flat-square&logo=mysql&logoColor=white) ![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=flat-square&logo=postgresql&logoColor=white) ![SQLite](https://img.shields.io/badge/SQLite-003B57?style=flat-square&logo=sqlite&logoColor=white) ![Redis](https://img.shields.io/badge/Redis-DC382D?style=flat-square&logo=redis&logoColor=white) |
| **Infra / BaaS** | ![Docker Compose](https://img.shields.io/badge/Docker_Compose-2496ED?style=flat-square&logo=docker&logoColor=white) ![Apache Kafka](https://img.shields.io/badge/Apache_Kafka-231F20?style=flat-square&logo=apachekafka&logoColor=white) ![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=flat-square&logo=supabase&logoColor=black) |
| **Workflow / Test** | ![Markdown](https://img.shields.io/badge/Markdown-242424?style=flat-square&logo=markdown&logoColor=white) ![Bash](https://img.shields.io/badge/Bash-4EAA25?style=flat-square&logo=gnubash&logoColor=white) ![Git](https://img.shields.io/badge/Git-F05032?style=flat-square&logo=git&logoColor=white) ![Bats](https://img.shields.io/badge/Bats-4EAA25?style=flat-square) ![pytest](https://img.shields.io/badge/pytest-0A9EDC?style=flat-square&logo=pytest&logoColor=white) |

## 프로젝트 한눈에 보기

| 프로젝트 | 해결하려던 문제 | 내가 맡은 핵심 | 상세 설명·구현 근거 |
| --- | --- | --- | --- |
| [AMAPill](#amapill) | 가족이 어르신의 복약과 병원 일정을 함께 관리 | 가족·예약·질병·약품검색, AI 가드레일, 알림 안정화 | [개인 기여](./amapill/README.md) · [공개 문서](https://github.com/KOSA2025-FINAL-PROJECT-TEAM3/.github) · [프론트](https://github.com/KOSA2025-FINAL-PROJECT-TEAM3/Front) |
| [DocuMind](#documind) | 같은 문서를 독자 수준에 맞게 재작성 | 최적화 제어·최고 결과 복원, 우수사례 검색, 데이터 탐색·출력 | [개인 기여 README·코드](https://github.com/gmkoo-d3v/AIPOC#readme) |
| [ZeniManager](#zenimanager) | 흩어진 상담 업무와 참고 사례를 연결 | 상담사 대시보드, 유사 취업사례 검색, Electron 인증 안정화 | [개인 기여 README·코드](https://github.com/gmkoo-d3v/ZeniManager#readme) |
| [CodeGuide](#codeguide) | AI 협업 중 맥락·계획·검증 근거가 끊기는 문제 | 문서 기반 작업 계약, 계획 검토, 검증 gate와 인수인계 | [스킬 README·코드](https://github.com/gmkoo-d3v/codeguide#readme) |

## AMAPill

### 가족이 함께 관리하는 복약·건강관리 플랫폼

**3인 팀 · 2025.11 ~ 2025.12 · 7주 MVP**

![Java](https://img.shields.io/badge/Java-ED8B00?style=flat-square&logo=openjdk&logoColor=white) ![Spring Boot](https://img.shields.io/badge/Spring_Boot-6DB33F?style=flat-square&logo=springboot&logoColor=white) ![Spring AI](https://img.shields.io/badge/Spring_AI-6DB33F?style=flat-square&logo=spring&logoColor=white) ![MyBatis](https://img.shields.io/badge/MyBatis-242424?style=flat-square) ![React](https://img.shields.io/badge/React-61DAFB?style=flat-square&logo=react&logoColor=black) ![Zustand](https://img.shields.io/badge/Zustand-443E38?style=flat-square) ![MUI](https://img.shields.io/badge/MUI-007FFF?style=flat-square&logo=mui&logoColor=white) ![MySQL](https://img.shields.io/badge/MySQL-4479A1?style=flat-square&logo=mysql&logoColor=white) ![Redis](https://img.shields.io/badge/Redis-DC382D?style=flat-square&logo=redis&logoColor=white) ![Apache Kafka](https://img.shields.io/badge/Apache_Kafka-231F20?style=flat-square&logo=apachekafka&logoColor=white) ![Docker Compose](https://img.shields.io/badge/Docker_Compose-2496ED?style=flat-square&logo=docker&logoColor=white)

[![AMAPill 프로젝트 소개와 개인 기여: 3인 팀, 개발 기간, 가족·예약·건강관리, AI 검색·가드레일, 알림 안정화·최적화](./assets/amapill-contributions.png)](./amapill/README.md)

어르신의 복약·식단·병원 일정을 보호자가 함께 확인하는 서비스입니다. 가족 그룹·병원예약·질병·약품검색의 풀스택 구현과 Frontend UI 설계, AI 가드레일 설계, 알림 Fail-Safe를 맡았습니다.

| 문제 | 설계와 구현 |
| --- | --- |
| 공공 약품 검색을 보완할 AI 경로 필요 | MFDS 오류가 빈 목록으로 돌아오면 사용자가 AI 검색을 선택. 프론트의 기본 요청이 타임아웃이거나 401·403 이외의 오류로 실패하면 AI 검색을 자동 요청. AI 결과는 약품명으로 캐싱 |
| 목적 외 AI 요청과 프롬프트 인젝션에 대한 대응 필요 | 입력 정규화·패턴 탐지·의도 분류·Canary Token·감사 로그 설계 (검출·복구 경로 보완 과제 명시) |
| 알림 정책 조회 실패 시 원치 않는 발송 가능 | 앱 필터까지 전파된 예외는 발송을 차단하고 시니어별 미복용·식단 앱 설정은 Redis에 저장. 앱과 카카오가 공유하는 미복용 처리 표시와 카카오의 시니어별 설정 연결은 보완 과제 |
| 여러 서버의 예약 알림 중복 처리 가능성 | DB 상태를 선점한 서버가 예약과 설정을 확인한 뒤 발송을 시도하도록 구현 |
| 복약 로그 조회 시 약물·처방 정보를 ID마다 단건 조회 | ID를 모아 일괄 조회하고 Map으로 결합하는 방식으로 변경 |

**2026-11-04 재측정**

- **복약 로그 조회 SQL**은 요청당 **29회 → 17회(−41%)**였습니다. 날짜 지정 없이 같은 로그 90건(약품 ID 10개·처방전 ID 4개)을 변경 전후 각 3회 조회했습니다. [SQL 집계표·원시 로그](./amapill/evidence/n-plus-1-remeasure/README.md)
- **시니어 홈 복귀** 후 테스트 약품명이 보이고 ‘불러오는 중’ 문구가 사라질 때까지 **216ms → 43ms(−80%)**였습니다. 같은 데이터에 요청당 150ms 지연을 더해 변경 전후 각 5회의 중앙값을 비교했습니다. 추가 지연이 없는 조건에서는 각 7회 중앙값이 86ms → 44ms였습니다. [측정 조건·회차별 결과](./amapill/evidence/dashboard-remeasure/README.md)

조직 프로젝트이며 **백엔드·Spring Cloud 관련 저장소는 비공개**입니다. 백엔드 구현은 아래 개인 기여 문서의 설계·화면·변경 내역으로 설명하고, 공개 코드 확인은 프론트 저장소로 안내합니다.

[개인 기여 상세](./amapill/README.md) · [공개 프로젝트 문서](https://github.com/KOSA2025-FINAL-PROJECT-TEAM3/.github) · [공개 프론트 코드](https://github.com/KOSA2025-FINAL-PROJECT-TEAM3/Front) · [대시보드 개선 PR](https://github.com/KOSA2025-FINAL-PROJECT-TEAM3/Front/pull/137)

## DocuMind

### 독자에 맞게 문서를 고치고, 결과를 확인하며 개선하는 LLM 앱

**3인 팀 · 로컬 실행 PoC**

![Python](https://img.shields.io/badge/Python-3776AB?style=flat-square&logo=python&logoColor=white) ![Streamlit](https://img.shields.io/badge/Streamlit-FF4B4B?style=flat-square&logo=streamlit&logoColor=white) ![LangChain](https://img.shields.io/badge/LangChain-1C3C3C?style=flat-square&logo=langchain&logoColor=white) ![ChromaDB](https://img.shields.io/badge/ChromaDB-FF6B35?style=flat-square) ![BM25](https://img.shields.io/badge/BM25-445B78?style=flat-square) ![SQLite](https://img.shields.io/badge/SQLite-003B57?style=flat-square&logo=sqlite&logoColor=white)

[![DocuMind 프로젝트 소개와 개인 기여: 3인 팀 PoC, 최적화 실행 제어, 우수사례 검색·저장, 데이터 탐색·출력](./assets/documind-contributions.png)](https://github.com/gmkoo-d3v/AIPOC#readme)

일반인·대학생·실무자·전문가에 맞춰 문서를 재작성합니다. 생성 결과를 평가한 뒤 사용자가 수락하거나 재시도할 수 있고, 추가 개선 중 점수가 떨어지면 최고 결과로 복원합니다.

**초기 Actor-Critic 루프는 팀의 기존 구현입니다.** 저는 그 위에 상태 관리·사용자 제어·복원·검색 연결을 확장했습니다.

- **최적화 실행 제어:** 상태 모델과 generator 기반 흐름, 수락·1회 재시도·자동 진행, 최적화 세션 연결과 최고 결과 복원.
- **우수사례 검색:** Target Optimizer의 참고 예시에 임베딩 유사도와 BM25를 결합한 Hybrid 검색 적용. 프로젝트 전체 RAG 검색으로 일반화하지 않습니다.
- **저장 분리:** OpenAI·Gemini·Ollama 임베딩 provider별 Best Practice 컬렉션 분리. 같은 provider의 모델 변경 호환성은 별도 관리가 필요합니다.
- **탐색과 출력:** ChromaDB 문서·메타데이터, SQLite 분석 이력·사용자 조회와 TXT/PDF 내보내기 연결. UTF-8 BOM과 한글 폰트 처리 보완.

평가 점수는 앱 내부 정책값이며, 외부에서 검증한 문서 품질 지표를 뜻하지 않습니다.

[개인 기여 README·코드](https://github.com/gmkoo-d3v/AIPOC#readme) · [최적화 제어 확장 커밋](https://github.com/gmkoo-d3v/AIPOC/commit/76aaf60) · [원본 팀 저장소](https://github.com/Bjs-coder-kr/AIPOC)

## ZeniManager

### 상담사 업무와 유사 취업 성공사례를 연결하는 관리 앱

**5인 팀 · 2026.03.25 ~ 03.31 PoC · 데스크탑 / 웹**

![React](https://img.shields.io/badge/React-61DAFB?style=flat-square&logo=react&logoColor=black) ![TypeScript](https://img.shields.io/badge/TypeScript-3178C6?style=flat-square&logo=typescript&logoColor=white) ![Vite](https://img.shields.io/badge/Vite-646CFF?style=flat-square&logo=vite&logoColor=white) ![Electron](https://img.shields.io/badge/Electron-47848F?style=flat-square&logo=electron&logoColor=white) ![Supabase](https://img.shields.io/badge/Supabase-3ECF8E?style=flat-square&logo=supabase&logoColor=black) ![PostgreSQL](https://img.shields.io/badge/PostgreSQL-4169E1?style=flat-square&logo=postgresql&logoColor=white) ![pgvector](https://img.shields.io/badge/pgvector-336791?style=flat-square) ![OpenAI Embedding](https://img.shields.io/badge/OpenAI_Embedding-412991?style=flat-square)

[![ZeniManager 개인 기여: 상담사 대시보드, 유사 취업사례 검색, Electron 세션 안정화](./assets/zenimanager-contributions.png)](https://github.com/gmkoo-d3v/ZeniManager#readme)

상담사가 담당 내담자의 현황·점수·일정·메모를 확인하고, 비슷한 배경의 취업 성공사례를 참고하도록 구현했습니다.

- **대시보드:** 상담사별 KPI·통계, 캘린더·개인 메모의 실제 DB 연결. 단계명 정규화와 대시보드 API 모듈 분리.
- **유사 사례 검색:** 내담자 프로필을 임베딩해 pgvector로 후보 검색 후 연령대·학력·전공으로 재정렬. 동일 연령대 결과를 우선 반환하고 적합도·일치 사유 표시.
- **결과 노출 최소화:** 검색 결과에는 이름을 `성 + OO`, 나이를 연령대로 표시하고 검색용 snapshot을 원본 내담자 데이터와 분리.
- **인증 안정화:** Electron 세션 불일치에 따른 401·무한 로딩을 분석하고 세션 재검증, 이전 인증 응답 무시, 보호 요청 timeout과 공통 만료 처리 적용.

PoC 구현 범위입니다. 검색 정확도와 동시 접속 규모는 별도 검증이 필요하며, 서버 측 검증 강화와 스키마 분리는 운영 전환 과제로 남아 있습니다.

[개인 기여 README·코드](https://github.com/gmkoo-d3v/ZeniManager#readme) · [유사 사례 검색 커밋](https://github.com/gmkoo-d3v/ZeniManager/commit/8402691) · [원본 팀 저장소](https://github.com/SuranS2/ZeniManager)

## CodeGuide

### AI 협업의 계획·결정·검증을 문서로 이어가는 엔지니어링 스킬

**개인 프로젝트 · LLM 협업 규칙과 자동화 도구**

![Markdown](https://img.shields.io/badge/Markdown-242424?style=flat-square&logo=markdown&logoColor=white) ![Bash](https://img.shields.io/badge/Bash-4EAA25?style=flat-square&logo=gnubash&logoColor=white) ![Python](https://img.shields.io/badge/Python-3776AB?style=flat-square&logo=python&logoColor=white) ![Bats](https://img.shields.io/badge/Bats-4EAA25?style=flat-square) ![pytest](https://img.shields.io/badge/pytest-0A9EDC?style=flat-square&logo=pytest&logoColor=white) ![Git](https://img.shields.io/badge/Git-F05032?style=flat-square&logo=git&logoColor=white)

[![CodeGuide History — AI 협업 방식의 발전사](./assets/codeguide-workflow.png)](https://github.com/gmkoo-d3v/codeguide#readme)

현재 공개된 구현은 **[CodeGuide README](https://github.com/gmkoo-d3v/codeguide#readme)**에서 확인할 수 있습니다. 위 그림은 협업 방식의 변화 개요이며, 별도 [codeguide-history](https://github.com/gmkoo-d3v/codeguide-history) 에서 발전 과정을 확인할 수 있습니다.

서비스를 AI와 함께 구현하면서 세션이 바뀌면 맥락이 끊기고, 계획과 구현·문서가 어긋나는 문제를 겪었습니다. 이를 줄이기 위해 **파일 기반 문서를 작업의 기준 기록으로 삼는 협업 규칙과 검증 도구**를 설계했습니다.

- **기록의 역할 분리:** Task는 현재 작업, Shadow는 시스템 상태, Decision은 선택의 이유를 기록하고 인수인계 자료로 다음 세션에 연결.
- **계획 검토:** 작업 크기와 위험에 따라 리뷰를 적용. 새로운 결함·근거·위험 변화가 있을 때 수정하고, 실질적인 변화가 없으면 검토 종료.
- **역할과 범위 관리:** 실제 위임이 필요한 경우 감독·계획·리뷰·구현·검증 역할과 담당 범위를 기록. 모든 작업에 멀티 에이전트를 강제하지 않음.
- **근거 확인 gate:** 리뷰 요청·응답·계획과 provenance·SHA-256의 일관성을 확인하고, 필요한 조건이 충족되지 않으면 작업 상태 전환을 차단.
- **검증 자동화:** 문서 정합성·영어 정책·패키징 검사와 Bats·pytest 회귀 검증을 CLI로 연결.

**2026-10-29 선별 실험 기록:** fast gate 5회 **250/250 통과**, 증거 변조·잘못된 waiver **28/28 차단**, 대규모 입력 시나리오 **20/20 통과**. 전체 테스트나 실제 팀 생산성 향상을 증명하는 수치는 아닙니다.

[스킬 README·코드](https://github.com/gmkoo-d3v/codeguide#readme) · [실험 범위와 원시 근거](https://github.com/gmkoo-d3v/codeguide/blob/main/case-studies/portfolio-metrics-2026-10-29.md)

## AI와 일하는 방식

요구사항과 작업 범위를 정하고, AI가 제안한 설계·코드를 비교해 선택합니다. 구현 결과는 코드·로그·테스트로 확인하고, 확인하지 못한 부분은 남은 과제로 기록합니다. AI는 구현을 돕는 도구이고, **무엇을 만들고 어떤 근거로 완료를 판단할지는 직접 책임집니다.**

[GitHub 프로필](https://github.com/gmkoo-d3v)
