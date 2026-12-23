# UX 기초 — Nielsen 휴리스틱 · 사용성 평가 · 사용자 리뷰

**이 주제가 템플릿 어디에 쓰이나.** 최종 제출에는 사용자 리뷰 2~3명 기록("사용자 A"처럼, 실명 · 학번 · 연락처 금지)과 리뷰를 반영 · 보류 · 안 함으로 나눈 고찰이 들어갑니다([제출 체크리스트](../guide/submission-checklist.md)). 문제를 정할 때는 `docs/goal.md`의 "근거(리뷰 한 줄 또는 고객 여정의 최저점)"를 채웁니다. 다크패턴 비교([단계 8](../guide/08-dark-pattern.md))에서는 "정직한 버전이 어떤 휴리스틱을 지키는가"로 설명하고, 화면 4 · 5를 만들 때([단계 10](../guide/10-screens-4-5.md))는 휴리스틱 10개로 스스로 점검합니다. 템플릿 자체도 로딩 · 오류 · 빈 상태를 보여 주는 `lib/widgets/state_views.dart`(휴리스틱 1 "시스템 상태 보이기", 9 "오류 회복 돕기")를 예로 들 수 있습니다.

| 자료 | 출처(기관·저자·연도) | 왜 읽나(한 줄) | 난이도 | 가이드 단계 |
|---|---|---|---|---|
| [10 Usability Heuristics for User Interface Design](https://www.nngroup.com/articles/ten-usability-heuristics/) | Nielsen Norman Group, Jakob Nielsen(1994, 2020 갱신) | 휴리스틱 10개 원문 — 리뷰 · 점검의 공통 언어 | 입문 | [08](../guide/08-dark-pattern.md), [10](../guide/10-screens-4-5.md) |
| [How to Conduct a Heuristic Evaluation](https://www.nngroup.com/articles/how-to-conduct-a-heuristic-evaluation/) | Nielsen Norman Group | 휴리스틱 평가를 실제로 하는 절차 | 입문 | [10](../guide/10-screens-4-5.md) |
| [Usability 101: Introduction to Usability](https://www.nngroup.com/articles/usability-101-introduction-to-usability/) | Nielsen Norman Group | 사용성의 5요소(학습성 · 효율 · 기억 · 오류 · 만족) | 입문 | [10](../guide/10-screens-4-5.md) |
| [Usability Testing 101](https://www.nngroup.com/articles/usability-testing-101/) | Nielsen Norman Group | 사용자 리뷰를 '시켜 보고 관찰'하는 법 | 입문 | [10](../guide/10-screens-4-5.md) |
| [Thinking Aloud: The #1 Usability Tool](https://www.nngroup.com/articles/thinking-aloud-the-1-usability-tool/) | Nielsen Norman Group | 리뷰어에게 "생각을 소리 내 말해 달라"고 하는 방법 | 입문 | [10](../guide/10-screens-4-5.md) |
| [Why You Only Need to Test with 5 Users](https://www.nngroup.com/articles/why-you-only-need-to-test-with-5-users/) | Nielsen Norman Group | 적은 인원 리뷰도 의미 있는 이유(와 한계) | 입문 | [10](../guide/10-screens-4-5.md) |
| [Journey Mapping 101](https://www.nngroup.com/articles/journey-mapping-101/) | Nielsen Norman Group | 고객 여정과 '최저점' 찾기 — goal.md 근거 칸 | 입문 | [01](../guide/01-run-structure.md), [10](../guide/10-screens-4-5.md) |
| [Heuristic evaluation of user interfaces](https://doi.org/10.1145/97243.97281) | Nielsen, Molich, CHI 1990 | 휴리스틱 평가를 처음 제안한 논문 | 중급 | [10](../guide/10-screens-4-5.md) |
| [A mathematical model of the finding of usability problems](https://doi.org/10.1145/169059.169166) | Nielsen, Landauer, INTERCHI 1993 | '5명' 주장의 원래 근거가 된 모델 | 중급 | [10](../guide/10-screens-4-5.md) |
| [Enhancing the explanatory power of usability heuristics](https://doi.org/10.1145/191666.191729) | Nielsen, CHI 1994 | 지금의 휴리스틱 10개가 나온 분석 | 중급 | [08](../guide/08-dark-pattern.md), [10](../guide/10-screens-4-5.md) |
| [Material Design 3 — Foundations](https://m3.material.io/foundations) | Material Design 3(Google) | 접근성 · 레이아웃 · 상호작용의 플랫폼 기준 | 입문 | [10](../guide/10-screens-4-5.md) |
| [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/) | Apple Developer | iOS 사용자 기대에 맞는 화면 기준 | 입문 | [10](../guide/10-screens-4-5.md) |

> 1990 · 1993 · 1994 논문 DOI(dl.acm.org)는 자동 검사에서 봇 차단(403)이 나지만 브라우저로는 열립니다.

## 먼저 읽을 3개

1. [10 Usability Heuristics](https://www.nngroup.com/articles/ten-usability-heuristics/) — 내 화면 5개에 하나씩 대어 보기
2. [Thinking Aloud](https://www.nngroup.com/articles/thinking-aloud-the-1-usability-tool/) — 사용자 리뷰 전에
3. [Journey Mapping 101](https://www.nngroup.com/articles/journey-mapping-101/) — 문제 근거를 쓸 때

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
