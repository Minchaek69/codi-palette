# 12/23 제출 체크리스트 + 제출용 README 틀

> [가이드 목차](README.md) | [막힐 때](troubleshooting.md)

## 12/23 제출 체크리스트

- [ ] 저장소 URL + 태그 `v2.0` (마지막으로 빌드가 성공한 커밋)
- [ ] README 목차 7개를 내 앱 내용으로 채움(아래 틀)
- [ ] [`AGENTS.md`](../../AGENTS.md), [`docs/goal.md`](../goal.md), [`docs/menu.md`](../menu.md), [`docs/progress.md`](../progress.md)(커밋마다 한 줄)
- [ ] 화면 5개, 3개 이상 동작, 4상태 캡처, POST·PATCH 캡처
- [ ] 애니메이션 1개 + "왜 움직이나" 한 문장 + 동작 줄이기(Reduce Motion) 확인
- [ ] 다크패턴 1개 + 정직한 버전 비교 + 설명
- [ ] 모든 커밋 마지막 줄 `AI: 도구 / 받아들임 / 고침 / 버림`
- [ ] 실기기 설치 사진 + 30초 데모 영상 (안 되면 이유 + 에뮬레이터 영상)
- [ ] 사용자 리뷰 2~3명 기록 (**실명·학번·연락처 금지**, "사용자 A"처럼)
- [ ] 가상 스토어 페이지 1장 (이름, 부제, 짧은 설명, 스크린샷 3장)
- [ ] 6분 발표 영상 + 발표 자료, 포트폴리오(11~15주 기록과 회고)
- [ ] 코드·`db.json`·커밋에 API 키·비밀번호·개인정보 없음

## 강의자료 다시 보기 (연관 주제)

- [16주 마지막 강의 본문 2절](../learn/lectures/W16-launch-aso-deeplink.md#2-aso-스토어에서-찾게-하고-고르게-하기) · [PDF p.17](../learn/lectures/W16-launch-aso-deeplink.pdf#page=17) — 가상 스토어 페이지(이름 · 부제 · 짧은 설명 · 스크린샷 3장)를 공식 글자 수 안에서 쓰는 실습
- [16주 PDF p.28](../learn/lectures/W16-launch-aso-deeplink.pdf#page=28) — 6분 발표 영상 "알리기"(4:00–5:00)에 넣을 출시 · 홍보 계획 1장
- [기말 가이드 v2.3 p.1](../learn/lectures/W15-final-guide-v2.3.pdf#page=1) — 제출물과 일정

전체 목록: [주차별 강의자료](../learn/lectures/README.md)

---

## 제출용 README 틀 (가이드 4장 목차)

제출 전에 저장소 README를 아래 목차로 바꾸고 내 앱 내용으로 채우세요.

1. **앱 소개**: 앱 이름, 한 줄 목적, 스크린샷 (200~300자)
2. **문제와 목적**: 누구의 어떤 순간, 근거(리뷰 한 줄 또는 고객 여정 최저점), 이뤘는지 판단하는 기준
3. **사용 기술**: 최소 기술 4가지와 Provider·json-server를 어느 파일에 썼는지 정리한 표
4. **설계와 구현**: 시스템 아키텍처 그림([단계 1](01-run-structure.md)의 3층 그림을 내 클래스 이름으로), 데이터 흐름 뷰(가져오기 → 정리 → 보여 주기 → 가공·쓰기 → 공유), 화면 5개 흐름 표
5. **검증과 고찰**: 실기기 결과, 사용자 리뷰(반영·보류·안 함), 다크패턴 비교, 알려진 한계
6. **실행 방법**: 설치, `cd server && npm i && npm run mock`, 서버 주소 표
7. **참고 자료와 AI 사용 기록**: 공식 문서 링크, AI 도구별 받아들임·고침·버림 요약

템플릿 스크린샷은 [`docs/screenshots/`](../screenshots/)에 있습니다. 목록(01), 상세·AI(02), 즐겨찾기 공유(02b), 폼 검증(03), 다크패턴(04), POST 후 목록(05), PATCH 후 상세(05b), 오류(06), 빈(07), 로딩(08).

참고: Flutter 공식 문서 https://docs.flutter.dev · provider https://pub.dev/packages/provider · http https://pub.dev/packages/http · json-server 0.17.4 https://github.com/typicode/json-server/tree/v0.17.4 · 기말 가이드 https://hongsw.github.io/gai3008-final-starter/guide/

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
