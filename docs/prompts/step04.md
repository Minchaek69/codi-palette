# 단계 4 프롬프트 4종 — Provider로 상태 공유

[← 단계 3 프롬프트](step03.md) | [프롬프트 목차](README.md) | [단계 5 프롬프트 →](step05.md)

이 단계 가이드: [단계 4. Provider로 상태 공유](../guide/04-provider.md)

쓰는 순서: 기획 → 구현 → 검증 → 리뷰 → 커밋 (검증 실패·리뷰 "꼭 고칠 것"이 나오면 구현으로 돌아갑니다). 각 코드 블록을 복사해 `[꺾쇠]`를 채운 뒤 한 번에 붙여 넣으세요.

---

## 1. 기획

내 앱에서 "두 화면이 같이 봐야 하는 값"을 고를 때 씁니다. `[내 앱 주제]`와 `[화면 5개 이름]`을 채우세요. 고른 값과 두 화면을 `docs/goal.md` 6칸에 옮깁니다.

```text
너는 Flutter 상태 설계를 돕는 기획 도우미다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 정보]
- 내 앱 주제: [내 앱 주제]
- 화면 5개: [화면 5개 이름]
- 내 데이터 필드: [필드 목록]
[할 일]
1) 두 화면 이상이 같이 봐야 하는 값 후보 3개: 값 | 바꾸는 화면 | 보는 화면 | 사용자에게 왜 중요한가
2) 그중 1개를 추천하고 이유 2줄
3) 반대로 Provider에 넣으면 안 되는(그 화면 안에서만 쓰는) 값 3개와 StatefulWidget/StatelessWidget 중 무엇이 맞는지
4) 앱을 껐다 켜도 남아야 하는가? 남아야 하면 PATCH로 서버에 쓰는 방법 한 줄
[출력 형식] docs/goal.md "6. 공유 상태 (Provider)" 칸에 붙일 마크다운.
[하지 말 것] Riverpod·Bloc·GetX 같은 다른 상태관리 제안, 전역 변수 사용, 코드 작성.
```

## 2. 구현

고른 공유 값을 ViewModel과 두 화면에 연결할 때 씁니다. 기획에서 고른 값과 세 파일을 붙여 넣으세요. `onPressed` 안에서 `watch`를 쓰는 제안이 오면 버리고 `read`로 고친 뒤 "고침"에 남깁니다.

```text
너는 수업 기본기만 배운 학생을 돕는 Flutter 페어 프로그래머다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[공유할 값] [기획에서 고른 값] — 바꾸는 화면: [화면], 보는 화면: [화면]
[현재 코드]
--- lib/viewmodels/place_view_model.dart ---
[붙여 넣기]
--- 바꾸는 화면 파일 ---
[붙여 넣기]
--- 보는 화면 파일 ---
[붙여 넣기]
[할 일]
1) ViewModel에 값(private 필드 + getter)과 바꾸는 메서드 추가, 끝에 notifyListeners()
2) 그릴 때는 context.watch, 버튼 onPressed 안에서는 context.read
3) 각 클래스 위 주석에 "왜 StatelessWidget/StatefulWidget인가" 한 줄
[출력 형식] 바뀐 파일마다 바뀐 부분 + 이유. 마지막에 두 화면에서 확인하는 순서.
[하지 말 것] 새 ChangeNotifierProvider를 화면 안에서 만들기(앱 맨 위 MultiProvider에만), 다른 상태관리 패키지, setState로 화면 간 값 넘기기.
```

## 3. 검증

공유 상태가 실제로 두 화면에 반영되는지 확인할 때 씁니다. 수동 확인 결과와 테스트 출력을 붙여 넣으세요. 반영 전·후 화면 캡처를 함께 남기면 발표 자료로도 씁니다.

```text
너는 Flutter 수업의 QA 조교다. 단계 4(Provider 상태 공유)가 끝났는지 판정해 줘.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 결과]
- 공유 값: [값] / 바꾸는 화면: [화면] / 보는 화면: [화면]
- 수동 확인: [바꾸는 화면에서 무엇을 눌렀고, 뒤로 갔을 때 보는 화면에 무엇이 보였나]
- 앱을 새로고침했을 때 값이 남는가: [예/아니오]
- flutter analyze / flutter test 결과: [붙여 넣기]
[점검 항목]
1) 한 화면에서 바꾸면 다른 화면이 새로고침 없이 바뀐다
2) 버튼 안에서 context.read, 그릴 때 context.watch를 쓴다 (내 코드 줄: [붙여 넣기])
3) notifyListeners()를 빼먹은 메서드가 없다
4) 이 흐름을 확인하는 위젯 테스트가 있다 (없으면 test/place_list_test.dart 첫 테스트를 본뜬 테스트 초안 제안)
5) 새로고침 후 사라지는 게 의도인지 README에 적었는가
[출력 형식] 표: 항목 | 통과/실패/모름 | 근거 | 다음 행동.
[하지 말 것] 수동 확인 설명이 없는 항목을 통과로 적기.
```

## 4. 리뷰

공유 상태 diff를 커밋 전에 점검할 때 씁니다. `git diff`를 붙여 넣으세요. 받아들임·고침·버림을 커밋 AI 줄에 남깁니다.

```text
너는 깐깐하지만 친절한 Flutter 코드 리뷰어다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[이번 단계] 단계 4 — Provider로 두 화면 상태 공유
[변경 내용] git diff 결과:
[git diff 붙여 넣기]
[공통 리뷰 기준]
1) 기본기: 위 제약을 지키는가, 화면에서 http를 직접 부르지 않는가, 새 패키지가 없는가
2) 접근성: 글자 대비·크기, 아이콘 버튼 tooltip, 오류 안내가 색만이 아니라 글자로도 보이는가
3) 다크패턴 윤리: 사용자를 속이는 기본값·문구·버튼 배치가 없는가
4) 개인정보: 실명·학번·연락처·API 키·비밀번호가 코드·db.json·주석에 없는가
[이 단계에서 특히 볼 것] onPressed 안의 context.watch, notifyListeners 누락, 화면 안에서 만든 Provider, 그 화면 안에서만 쓰는 값을 Provider에 넣은 곳, 하트처럼 색만 바뀌는 표시에 tooltip·글자 안내가 있는가
[출력 형식]
- "꼭 고칠 것 / 고치면 좋은 것 / 잘한 것" 세 묶음, 항목마다 파일:줄과 이유 한 줄
- 마지막 줄에 커밋 기록 틀 `AI: [도구] / 받아들임: … / 고침: … / 버림: …`을 빈칸으로 남겨 줘(내가 채운다)
[하지 말 것] 코드 전체 다시 쓰기, 기준 밖 취향 지적, diff에 없는 내용 추측
```

---

[← 단계 3 프롬프트](step03.md) | [프롬프트 목차](README.md) | [단계 5 프롬프트 →](step05.md)

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
