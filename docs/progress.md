# 진행 기록 (progress) — 커밋마다 한 줄 + AI 기록

> 형식: 날짜 · 한 일 · `AI: 도구 / 받아들임 / 고침 / 버림`

- 12/21 · 템플릿을 코디 팔레트로: Place→Item, 필드(아이템명·종류·품번·색상코드·메모)로 교체
  `AI: Claude / 3층 구조·fromJson 패턴 받아들임 / 필드를 옷·색 중심으로 고침 / 별점(rating)은 안 맞아 버림`
- 12/21 · 서버 데이터(items 10벌)와 Repository(GET/POST/PATCH) 교체
  `AI: Claude / http Repository 틀 받아들임 / 경로 /items로 고침 / -`
- 12/21 · 목록·상세·폼 화면: 색 견본 Hero, 색상코드 미리보기, 검증(#RRGGBB)
  `AI: Claude / FutureBuilder 4상태·Form 검증 받아들임 / 색상코드 검증 추가로 고침 / -`
- 12/21 · 내 코디·종류 통계 화면 추가 (Provider 공유 상태 읽기)
  `AI: Claude / 받아들임 / - / -`
- 12/21 · 색 매칭(비슷한 색 N개) — redmean 거리, 순수 Dart
  `AI: Claude / redmean 공식 받아들임 / 유사도% 표시 추가 / -`
- 12/21 · 어울리는 코디(보색·유사색) 추가 — HSL 색상환
  `AI: Claude / HSL 변환 받아들임 / 옷이 적을 때 겹치는 문제를 역할마다 제외로 고침 / 보색만 쓰자는 안은 버림`
- 12/21 · 테스트(목록 4상태·폼·메모리·색 매칭) + README(7장) + docs 정리
  `AI: Claude / 테스트 틀 받아들임 / 옷 도메인으로 고침 / -`
- 12/23 · 폼 검증 누락 충돌·안내 오타 수정, 회귀 테스트 추가, 템플릿 저장소에 합치고 확인 3종 통과
  `AI: Claude Code / 폼을 SingleChildScrollView로 바꾸는 수정 받아들임 / "종류을"→"종류를"·앱 표시 이름 고침 / SDK 버전을 3.9로 낮추는 안은 버림`

(이후 실제 커밋 때 이 줄들을 커밋 메시지 끝의 `AI:` 줄과 맞춥니다.)
