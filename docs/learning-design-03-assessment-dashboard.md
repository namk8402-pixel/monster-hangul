# 학습 설계 03 — 평가 · 숙달 · 대시보드

> "학습됨"의 **증거**를 모으고(스텔스 평가), **숙달**을 판정·정착(SRS)하고, 그 데이터로 **부모 대시보드**를 만든다.
> 원칙: 평가 = 별도 시험이 아니라 **학습 루프 안의 자연스러운 수행**. 근거: [00](learning-design-00-foundation.md), [02 루프](learning-design-02-loop.md)

---

## 1. 스텔스(임베디드) 평가 — 무엇을 기록하나
학습 루프의 각 능동 비트가 그대로 증거가 된다:

| 루프 비트 | 평가 유형 | 기록 이벤트 |
|---|---|---|
| 5 이해 확인 | ①수용 | `comprehend(expr, ok, attempts)` |
| 6 산출 | ②산출 | `produce(expr, ok, attempts)` |
| 6 🎤 말하기 | ④발음 | `pronounce(expr, recorded, sttScore?)` |
| 7 전이 | ③전이 | `transfer(expr, ok)` |
| 8 구출 | ⑤글자 | `jamoSeen(jamo)`, (복습) `jamoRecognize(jamo, ok)` |

> 아이에겐 "게임", 데이터엔 "평가". 시험 화면 없음.

## 2. 숙달 상태 모델 (표현별 3+1 상태)
```
표현 상태: 미노출 → 노출(seen) → 연습(practiced) → 숙달(mastered)
```
- **노출**: 루프에서 처음 입력됨(비트3).
- **연습**: 이해(비트5)+산출(비트6) 첫 통과.
- **숙달**: **전이(비트7) 통과 + 이후 간격복습 1회 이상 유지**. ← "할 수 있어"의 기준.
- 각 표현: `{state, successCount, lastSeenEpisode, srsBox}`

## 3. 간격 반복 (SRS) — Leitner 경량판
- 5세용으로 단순화: **상자 3개**(곧/조금후/나중).
- 통과하면 다음 상자로(간격↑), 틀리면 1상자로.
- 복습 노출 위치: **다음 에피소드의 비트1 Hook 또는 비트8 직전 '미니 복습'** 에 이전 표현 1–2개를 자연스럽게 재등장(나선형).
- 목표: 한 달 뒤 회상까지 정착(연구: 노래+간격복습 → 지연 회상↑).

## 4. 적응형 난이도
- 표현별 `successRate` 추적.
- 낮으면: 보기 수↓·힌트·모델 재시연(02의 스캐폴딩).
- 높으면: 전이 비중↑·보기 수↑·복습 간격↑.
- 세션 길이/이탈 신호 → 다음 세션 난이도 조정.

## 5. 부모 대시보드 — 토도·핑크퐁 사이 빈틈
**부모가 보는 화면(성과 가시화):**
1. **쓸 수 있는 표현 N개** (mastered 카운트) — 핵심 지표
2. **표현 숙달 맵**: 표현별 🟢숙달 / 🟡연습 / ⚪노출 (기능별 그룹)
3. **취약 표현 Top 3** + "오늘 이거 같이 해보세요" 추천
4. **자모 도감**: 인지한 자모 N/24
5. **꾸준함**: 연속일·주간 학습시간
6. **다음 목표**: 다음 유닛 can-do 미리보기
7. (후속) **주간 이메일 리포트** — 리텐션·결제 정당화

**아이 화면(보상):** 도감(수집 몬스터), 월드맵(색 복구 진행), 별/스티커.

## 6. 데이터 모델 (구현용 스케치)
```dart
ChildProfile {
  id, name, avatarColor, createdAt
  expressions: Map<exprId, ExprProgress>   // {state, successCount, lastSeenEp, srsBox, pronAttempts}
  jamo: Map<jamo, {seen, recognizeOk}>
  streakDays, weeklySeconds
  currentUnit, completedUnits:[..]
}
ExprProgress { state, successCount, lastSeenEpisode, srsBox }
```
- 저장: 로컬 우선(`shared_preferences`/sqlite) → (후속) 클라우드 동기화(멀티기기·이메일 리포트).
- 멀티 프로필(형제) + 부모 영역 **PIN 잠금**(아이가 설정 못 들어가게).

## 7. 성공 지표 (제품 차원)
- 학습: mastered 표현 수 / 전이 통과율 / 4주 retention.
- 참여: 세션 완료율·연속일·에피소드/주.
- 사업: 부모 대시보드 열람율 → 무료→구독 전환.

→ 이 데이터 규약을 04 시나리오가 각 비트에서 채운다.
