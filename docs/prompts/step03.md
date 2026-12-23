# 단계 3 프롬프트 4종 — FutureBuilder 4상태

[← 단계 2 프롬프트](step02.md) | [프롬프트 목차](README.md) | [단계 4 프롬프트 →](step04.md)

이 단계 가이드: [단계 3. FutureBuilder 4상태](../guide/03-futurebuilder-states.md)

쓰는 순서: 기획 → 구현 → 검증 → 리뷰 → 커밋 (검증 실패·리뷰 "꼭 고칠 것"이 나오면 구현으로 돌아갑니다). 각 코드 블록을 복사해 `[꺾쇠]`를 채운 뒤 한 번에 붙여 넣으세요.

---

## 1. 기획

4상태 화면의 문구와 다음 행동을 내 앱 말투로 정할 때 씁니다. `[내 앱 주제]`와 `[사용자가 처음 할 일]`을 채우세요. 고른 문구를 `state_views.dart`에 옮기고, 쓰지 않은 문구 후보는 "버림"에 적습니다.

```text
너는 UX 라이터 겸 기획 도우미다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 정보]
- 내 앱 주제: [내 앱 주제]
- 사용자가 앱을 처음 켜서 할 일: [사용자가 처음 할 일]
[할 일] FutureBuilder 4상태(로딩 · 오류 · 빈 목록 · 데이터)마다 화면 문구를 정해 줘.
1) 상태별: 제목 한 줄 | 설명 한 줄 | 버튼(있으면) | 왜 이 문구인가
2) 오류 문구는 "무엇이 잘못됐는지 + 사용자가 할 수 있는 일", 빈 목록은 "다음에 할 일"을 담는다
3) 로딩이 3초 넘게 걸릴 때 사용자가 불안하지 않게 할 문구
4) 4상태 캡처 4장을 찍는 순서(☰ → 데모 상태)
[출력 형식] 표 1개 + 캡처 순서 목록.
[하지 말 것] 사용자를 탓하는 문구("잘못 입력하셨습니다"), 기술 용어(Exception, 500), 겁주거나 재촉하는 문구.
```

## 2. 구현

4상태 화면을 내 문구로 바꾸거나, 내 화면에 FutureBuilder를 새로 붙일 때 씁니다. 기획에서 정한 문구 표와 두 파일을 붙여 넣으세요. Future를 `build()` 안에서 만들자는 제안이 오면 버리고 그 사실을 AI 줄에 남깁니다.

```text
너는 수업 기본기만 배운 학생을 돕는 Flutter 페어 프로그래머다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 문구 표] [기획에서 정한 4상태 문구 표 붙여 넣기]
[현재 코드]
--- lib/widgets/state_views.dart ---
[붙여 넣기]
--- lib/screens/place_list_screen.dart (FutureBuilder 부분) ---
[붙여 넣기]
[할 일]
1) LoadingView · ErrorView · EmptyView의 문구를 내 표대로 바꾼다
2) ErrorView의 "다시 시도"는 vm.load()를 부른다
3) FutureBuilder의 순서(로딩 → 오류 → 빈 → 데이터)는 그대로 둔다
[출력 형식] 바뀐 파일마다 전체 코드 + 바꾼 이유 3줄 이내 + 확인 방법.
[하지 말 것] build() 안에서 repository.fetchAll()처럼 Future를 새로 만들기, StreamBuilder·상태관리 패키지로 바꾸기, 새 패키지.
```

## 3. 검증

4상태 캡처를 찍기 전·후에 빠진 상태가 없는지 확인할 때 씁니다. 각 상태를 어떻게 만들었는지와 화면 설명을 붙여 넣으세요. 캡처 4장은 `docs/screenshots/`에 넣고 이름을 적어 두세요.

```text
너는 Flutter 수업의 QA 조교다. 단계 3(FutureBuilder 4상태)이 끝났는지 판정해 줘.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 결과]
- 로딩: [어떻게 만들었나(☰ → 데모 상태 느리게 / DEMO_STATE=slow) + 화면 설명]
- 오류: [어떻게 만들었나 + 화면 설명 + 다시 시도 눌렀을 때]
- 빈 목록: [어떻게 만들었나 + 화면 설명]
- 데이터: [화면 설명]
- flutter analyze / flutter test 결과: [붙여 넣기]
[점검 항목]
1) 4상태가 서로 다른 화면으로 보인다 (캡처 4장 파일 이름: [파일 이름들])
2) 오류 화면에 원인 설명과 "다시 시도"가 있고, 누르면 다시 불러온다
3) 빈 목록에 다음 할 일이 있다
4) 화면을 다시 그려도 요청이 반복되지 않는다 (로딩이 끝없이 돌지 않는다)
5) test/place_list_test.dart의 4상태 테스트가 통과한다
[출력 형식] 표: 항목 | 통과/실패/모름 | 근거 | 다음 행동.
[하지 말 것] 캡처를 보지 않은 항목을 통과로 적기.
```

## 4. 리뷰

4상태 관련 diff를 커밋 전에 점검할 때 씁니다. `git diff`를 붙여 넣으세요. 지적 중 받아들인 것과 버린 것을 AI 줄에 나눠 적습니다.

```text
너는 깐깐하지만 친절한 Flutter 코드 리뷰어다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[이번 단계] 단계 3 — FutureBuilder 4상태 문구·동작
[변경 내용] git diff 결과:
[git diff 붙여 넣기]
[공통 리뷰 기준]
1) 기본기: 위 제약을 지키는가, 화면에서 http를 직접 부르지 않는가, 새 패키지가 없는가
2) 접근성: 글자 대비·크기, 아이콘 버튼 tooltip, 오류 안내가 색만이 아니라 글자로도 보이는가
3) 다크패턴 윤리: 사용자를 속이는 기본값·문구·버튼 배치가 없는가
4) 개인정보: 실명·학번·연락처·API 키·비밀번호가 코드·db.json·주석에 없는가
[이 단계에서 특히 볼 것] Future를 build() 안에서 만들지 않는가, 오류 문구가 사용자를 탓하지 않고 해결 방법을 주는가, 로딩 표시에 화면 읽기 프로그램용 글자가 있는가, 오류 메시지에 서버 주소·내부 정보가 그대로 노출되지 않는가
[출력 형식]
- "꼭 고칠 것 / 고치면 좋은 것 / 잘한 것" 세 묶음, 항목마다 파일:줄과 이유 한 줄
- 마지막 줄에 커밋 기록 틀 `AI: [도구] / 받아들임: … / 고침: … / 버림: …`을 빈칸으로 남겨 줘(내가 채운다)
[하지 말 것] 코드 전체 다시 쓰기, 기준 밖 취향 지적, diff에 없는 내용 추측
```

---

[← 단계 2 프롬프트](step02.md) | [프롬프트 목차](README.md) | [단계 4 프롬프트 →](step04.md)

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
