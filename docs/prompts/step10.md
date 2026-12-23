# 단계 10 프롬프트 4종 — 화면 4 · 5 확장

[← 단계 9 프롬프트](step09.md) | [프롬프트 목차](README.md) | (마지막 단계) →

이 단계 가이드: [단계 10. 화면 4 · 5 확장](../guide/10-screens-4-5.md)

쓰는 순서: 기획 → 구현 → 검증 → 리뷰 → 커밋 (검증 실패·리뷰 "꼭 고칠 것"이 나오면 구현으로 돌아갑니다). 각 코드 블록을 복사해 `[꺾쇠]`를 채운 뒤 한 번에 붙여 넣으세요.

---

## 1. 기획

화면 4·5를 무엇으로 할지 정할 때 씁니다. `[내 앱 주제]`와 `[화면 1~3 이름]`을 채우세요. 고른 두 화면을 `docs/goal.md` 4칸 표와 `docs/menu.md` 확장 표에 옮깁니다.

```text
너는 Flutter 앱 화면 흐름을 돕는 기획 도우미다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 정보]
- 내 앱 주제: [내 앱 주제]
- 화면 1~3(이미 동작): [화면 1~3 이름]
- 중간고사 화면 흐름에 있었지만 아직 없는 화면: [화면들]
- ViewModel에 이미 있는 값: [필드·getter 목록]
[할 일]
1) 화면 4·5 후보 각 2개: 이름 | 보여 줄 것 | 이미 있는 어떤 상태를 읽나 | 새로 필요한 것
2) 새 데이터 없이 이미 있는 상태(목록, 즐겨찾기 등)만으로 만들 수 있는 조합 추천
3) docs/menu.md "고른 확장 / 뺀 것" 표에 넣을 행(뺀 것과 이유 포함)
[출력 형식] docs/goal.md "4. 화면 5개 흐름" 표 갱신본 + menu.md 표 행.
[하지 말 것] 지도·차트·로그인처럼 새 패키지나 외부 서비스가 필요한 화면을 먼저 권하기.
```

## 2. 구현

`TodoScreen` 자리를 새 화면으로 바꿔 끼울 때 씁니다. 기획에서 고른 화면 1개와 파일들을 붙여 넣으세요. 한 화면씩 만들고 확인 3종 통과 후 커밋합니다.

```text
너는 수업 기본기만 배운 학생을 돕는 Flutter 페어 프로그래머다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[만들 화면] 이름: [화면 이름] / 보여 줄 것: [설명] / 읽을 상태: [ViewModel 값]
[현재 코드]
--- lib/screens/todo_screen.dart ---
[붙여 넣기]
--- lib/main.dart (routes 부분) ---
[붙여 넣기]
--- lib/widgets/app_drawer.dart ---
[붙여 넣기]
--- lib/viewmodels/place_view_model.dart ---
[붙여 넣기]
[할 일]
1) lib/screens/[새 파일].dart: StatelessWidget, context.watch로 이미 있는 상태만 읽어 기본 위젯(ListTile, Card, LinearProgressIndicator 등)으로 표시
2) 목록이 비었거나 로딩 중일 때도 화면이 깨지지 않게
3) main.dart routes에서 TodoScreen을 새 화면으로, app_drawer.dart 메뉴 이름 변경
4) 새 화면 위젯 테스트 1개(find.text로 제목 확인)
[출력 형식] 새 파일 전체 + 바뀐 부분 + 테스트 코드 + 확인 방법.
[하지 말 것] 새 Repository·새 Provider 만들기(꼭 필요하면 이유부터), 지도·차트 패키지, 다른 화면 구조 바꾸기.
```

## 3. 검증

화면 5개가 모두 이어지는지 최종 확인할 때 씁니다. 화면별 이동 결과와 확인 3종 출력을 붙여 넣으세요. 결과 표를 README 4장 "화면 5개 흐름"에 그대로 옮겨도 됩니다.

```text
너는 Flutter 수업의 QA 조교다. 단계 10(화면 4 · 5 확장)이 끝났는지 판정해 줘.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 결과]
- 화면 1~5 이름과 ☰에서 이동했을 때 보인 것: [화면마다 한 줄]
- 데이터가 0개일 때 화면 4·5: [설명]
- 서버를 끈 상태에서 화면 4·5: [설명]
- flutter analyze / flutter test / flutter build web 결과: [붙여 넣기]
[점검 항목]
1) 5개 화면 모두 이동 가능, 3개 이상이 실제 동작
2) 빈 목록·오류 상태에서도 화면 4·5가 깨지지 않는다
3) 새 화면 테스트가 있고 통과한다
4) README "화면 5개 흐름" 표와 docs/goal.md가 실제 화면과 같다
[출력 형식] 표: 화면 | 이동 | 실제 동작 | 빈/오류 상태 | 다음 행동. 마지막에 전체 판정 한 줄.
[하지 말 것] 이동 결과를 적지 않은 화면을 통과로 적기.
```

## 4. 리뷰

새 화면 diff를 커밋 전에 점검할 때 씁니다. `git diff`를 붙여 넣으세요. 받아들임·고침·버림을 AI 줄에 남깁니다.

```text
너는 깐깐하지만 친절한 Flutter 코드 리뷰어다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[이번 단계] 단계 10 — 화면 4 · 5 확장
[변경 내용] git diff 결과:
[git diff 붙여 넣기]
[공통 리뷰 기준]
1) 기본기: 위 제약을 지키는가, 화면에서 http를 직접 부르지 않는가, 새 패키지가 없는가
2) 접근성: 글자 대비·크기, 아이콘 버튼 tooltip, 오류 안내가 색만이 아니라 글자로도 보이는가
3) 다크패턴 윤리: 사용자를 속이는 기본값·문구·버튼 배치가 없는가
4) 개인정보: 실명·학번·연락처·API 키·비밀번호가 코드·db.json·주석에 없는가
[이 단계에서 특히 볼 것] 새 화면이 이미 있는 상태를 재사용하는가(중복 요청·중복 Provider 없음), 빈·오류 상태 처리, 큰 글자 설정에서 넘치지 않는가, 숫자·통계를 과장하거나 오해하게 보여 주지 않는가
[출력 형식]
- "꼭 고칠 것 / 고치면 좋은 것 / 잘한 것" 세 묶음, 항목마다 파일:줄과 이유 한 줄
- 마지막 줄에 커밋 기록 틀 `AI: [도구] / 받아들임: … / 고침: … / 버림: …`을 빈칸으로 남겨 줘(내가 채운다)
[하지 말 것] 코드 전체 다시 쓰기, 기준 밖 취향 지적, diff에 없는 내용 추측
```

---

[← 단계 9 프롬프트](step09.md) | [프롬프트 목차](README.md) | (마지막 단계) →

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
