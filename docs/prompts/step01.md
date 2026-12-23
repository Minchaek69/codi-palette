# 단계 1 프롬프트 4종 — 실행과 3층 구조

← (첫 단계) | [프롬프트 목차](README.md) | [단계 2 프롬프트 →](step02.md)

이 단계 가이드: [단계 1. 실행과 3층 구조](../guide/01-run-structure.md)

쓰는 순서: 기획 → 구현 → 검증 → 리뷰 → 커밋 (검증 실패·리뷰 "꼭 고칠 것"이 나오면 구현으로 돌아갑니다). 각 코드 블록을 복사해 `[꺾쇠]`를 채운 뒤 한 번에 붙여 넣으세요.

---

## 1. 기획

단계 1을 시작하기 전, 템플릿을 내 앱으로 어떻게 바꿀지 정할 때 씁니다. `[내 앱 주제]`, `[누구]`, `[어떤 순간]`, `[중간고사 화면들]`을 채우세요. 고른 이름·화면은 `docs/goal.md` 1·4칸에 옮기고, 버린 후보는 커밋 AI 줄의 "버림"에 적습니다.

```text
너는 대학 Flutter 수업의 기획 도우미다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 정보]
- 내 앱 주제: [내 앱 주제]
- 누구의 어떤 순간: [누구]가 [어떤 순간]에 겪는 불편
- 중간고사 때 그린 화면: [중간고사 화면들]
[할 일]
템플릿의 3층 구조(화면 → ViewModel → Repository → json-server)에 내 앱을 얹는 첫 계획을 세워 줘.
1) 앱 이름 후보 3개와 한 줄 목적 "(누구의) (어떤 순간을) (어떻게) 바꾼다"
2) 화면 5개 흐름 표: # | 화면 | 실제 동작 여부 | 쓰는 기술 (3개 이상은 실제 동작)
3) 이름 바꾸기 표: Place · places · PlaceViewModel · PlaceListScreen → 내 이름
[출력 형식] docs/goal.md의 "1. 앱 이름 / 한 줄 목적"과 "4. 화면 5개 흐름"에 그대로 붙일 마크다운만.
[하지 말 것] 코드 작성, 새 패키지 제안, 실명·학번·연락처가 들어간 예시.
```

## 2. 구현

앱이 도는 상태를 유지한 채 겉모습(앱 이름·색·메뉴 이름)만 먼저 바꿀 때 씁니다. 두 파일의 현재 내용을 붙여 넣으세요. 받아들인 줄·직접 고친 줄을 구분해 두었다가 커밋 AI 줄에 남깁니다.

```text
너는 수업 기본기만 배운 학생을 돕는 Flutter 페어 프로그래머다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[할 일] 앱이 계속 실행되게 유지하면서 겉모습만 내 앱 [내 앱 주제]로 바꿔 줘.
- lib/main.dart: MaterialApp의 title, ThemeData의 colorSchemeSeed 색
- lib/widgets/app_drawer.dart: 메뉴에 보이는 글자
[현재 코드]
--- lib/main.dart ---
[lib/main.dart 내용 붙여 넣기]
--- lib/widgets/app_drawer.dart ---
[lib/widgets/app_drawer.dart 내용 붙여 넣기]
[출력 형식] 파일마다 ① 경로 ② 바뀐 부분만 "전 → 후" ③ 왜 바꿨는지 한 줄. 마지막에 확인 방법 3줄.
[하지 말 것] 클래스·파일 이름 일괄 변경(단계 2에서 한다), routes 구조 변경, 화면에서 http 직접 호출, 새 패키지.
```

## 3. 검증

단계 1을 끝냈다고 커밋하기 직전에 씁니다. 확인 3종의 실제 출력과 서버를 켜고 끈 화면 설명을 붙여 넣으세요. "실패"로 나온 항목은 고친 뒤 다시 돌리고, AI 판정을 그대로 믿지 말고 직접 화면으로 확인합니다.

```text
너는 Flutter 수업의 QA 조교다. 아래 결과만 보고 단계 1(실행과 3층 구조)이 끝났는지 판정해 줘.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 결과]
- flutter analyze 출력: [붙여 넣기]
- flutter test 출력 마지막 5줄: [붙여 넣기]
- flutter build web: [성공 / 실패 + 오류 메시지]
- 서버 켠 상태와 끈 상태(새로고침 후)에서 본 화면: [설명]
- 화면 값 하나의 출처 설명: [값 하나 + "화면 → ViewModel → Repository → db.json" 설명]
[점검 항목]
1) analyze "No issues found", test 전부 통과, build web 성공
2) 서버 켜면 목록, 끄고 새로고침하면 오류 화면 + 다시 시도 버튼
3) 출처 설명이 실제 파일 이름과 맞는가
[출력 형식] 표: 항목 | 통과/실패/모름 | 근거(내 출력에서 인용) | 다음 행동. 실패가 있으면 가장 먼저 고칠 1개를 맨 아래에.
[하지 말 것] 출력에 없는 내용을 추측해 "통과"로 적기.
```

## 4. 리뷰

커밋 전 `git diff`를 붙여 넣어 스스로 놓친 것을 찾을 때 씁니다. 리뷰 결과 중 반영한 것은 "받아들임", 내 판단으로 바꾼 것은 "고침", 동의하지 않아 뺀 것은 "버림"에 적습니다.

```text
너는 깐깐하지만 친절한 Flutter 코드 리뷰어다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[이번 단계] 단계 1 — 앱 이름·색·메뉴 바꾸기, 3층 구조 유지
[변경 내용] git diff 결과:
[git diff 붙여 넣기]
[공통 리뷰 기준]
1) 기본기: 위 제약을 지키는가, 화면에서 http를 직접 부르지 않는가, 새 패키지가 없는가
2) 접근성: 글자 대비·크기, 아이콘 버튼 tooltip, 오류 안내가 색만이 아니라 글자로도 보이는가
3) 다크패턴 윤리: 사용자를 속이는 기본값·문구·버튼 배치가 없는가
4) 개인정보: 실명·학번·연락처·API 키·비밀번호가 코드·db.json·주석에 없는가
[이 단계에서 특히 볼 것] 화면 파일에 서버 주소·http가 새로 들어오지 않았는가, 바꾼 색에서 글자 대비가 충분한가
[출력 형식]
- "꼭 고칠 것 / 고치면 좋은 것 / 잘한 것" 세 묶음, 항목마다 파일:줄과 이유 한 줄
- 마지막 줄에 커밋 기록 틀 `AI: [도구] / 받아들임: … / 고침: … / 버림: …`을 빈칸으로 남겨 줘(내가 채운다)
[하지 말 것] 코드 전체 다시 쓰기, 기준 밖 취향 지적, diff에 없는 내용 추측
```

---

← (첫 단계) | [프롬프트 목차](README.md) | [단계 2 프롬프트 →](step02.md)

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
