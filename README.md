# 포트폴리오

프로젝트별로 제가 맡은 범위와 구현 근거를 정리했습니다. 각 문서는 팀 전체 소개가 아니라 **개인 기여**만 다루며, 코드·PR·커밋 링크로 확인할 수 있습니다.

| 프로젝트 | 한 줄 소개 | 형태 | 주요 기술 |
| --- | --- | --- | --- |
| [AMAPill](#amapill) | 어르신 복약을 가족이 함께 관리하는 MSA 플랫폼 | 3인 팀 · 2025.11~12 | Spring Boot · React · Kafka · Redis |
| [DocuMind](#documind) | 문서를 독자 수준에 맞게 재작성하는 Actor-Critic LLM 앱 | 3인 팀 | Python · Streamlit · ChromaDB · LangChain |
| [ZeniManager](#zenimanager) | 취업 상담사 업무 대시보드와 유사 성공사례 검색 | 5인 팀 · 2026.03 PoC | React · Electron · Supabase · pgvector |

---

## AMAPill

**MSA 기반 가족 건강관리 플랫폼** — 3인 팀 · 2025.11 ~ 2025.12 (7주 MVP)

- **담당**: Frontend UI 설계, AI 가드레일 설계, 알림 Fail-Safe, 가족·병원예약·질병·약품검색 풀스택
- **AI 보안**: 8계층 프롬프트 가드(의도 분류 + Canary Token 자동 차단, Three-Strike)
- **병원 예약 알림**: 3단계 리마인더, 여러 Pod에서 중복 발송을 막는 Claim 패턴
- **성능**: N+1 쿼리 197개 → 3개, 대시보드 초기 로딩 2.5초 → 1.5초
- **알림**: 예외 시 발송을 막는 Block-by-default, Redis 기반 다단계 재알림과 시니어별 설정

[개인 기여 문서](./amapill/README.md) · [팀 저장소](https://github.com/KOSA2025-FINAL-PROJECT-TEAM3)

## DocuMind

**문서 대상 맞춤 최적화** — 3인 팀

- **담당**: Actor-Critic 대화형 제어와 최고 결과 복원, Best Practice 검색과 provider별 저장 분리, DB 탐색기·결과 내보내기
- **최적화 흐름**: 생성·평가 LLM을 나눠 `public / student / worker / expert` 대상별로 재작성하고, 점수가 떨어지면 최고 결과로 복원
- **검색**: Best Practice를 Hybrid 검색으로 참고 예시로 제공, 임베딩 provider별 컬렉션 분리
- **데이터**: SQLite 이력·사용자 조회, TXT/PDF 내보내기(UTF-8 BOM, 한글 폰트)

[개인 기여 문서](https://github.com/gmkoo-d3v/AIPOC) · [원본 팀 저장소](https://github.com/Bjs-coder-kr/AIPOC)

## ZeniManager

**취업 지원 상담 관리 앱** — 5인 팀 · 2026.03.25 ~ 03.31 PoC

- **담당**: 상담사 업무 대시보드(현황·점수 KPI·캘린더·메모), 유사 취업 성공사례 검색
- **유사 사례 검색**: Supabase pgvector + OpenAI Embedding, 연령대·학력·전공 rerank, 이름·나이 마스킹
- **트러블슈팅**: Electron 세션 401·무한 로딩 해결(세션 재검증, 보호 요청 사전 차단), RLS·스키마 불일치 수정

[개인 기여 문서](https://github.com/gmkoo-d3v/ZeniManager) · [원본 팀 저장소](https://github.com/SuranS2/ZeniManager)
