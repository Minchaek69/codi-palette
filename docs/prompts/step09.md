# 단계 9 프롬프트 4종 — 테스트 · 빌드 · 태그

[← 단계 8 프롬프트](step08.md) | [프롬프트 목차](README.md) | [단계 10 프롬프트 →](step10.md)

이 단계 가이드: [단계 9. 테스트 · 빌드 · 태그](../guide/09-test-build-tag.md)

쓰는 순서: 기획 → 구현 → 검증 → 리뷰 → 커밋 (검증 실패·리뷰 "꼭 고칠 것"이 나오면 구현으로 돌아갑니다). 각 코드 블록을 복사해 `[꺾쇠]`를 채운 뒤 한 번에 붙여 넣으세요.

---

## 1. 기획

내 앱에서 무엇을 테스트할지 고를 때 씁니다. `[화면 5개 이름]`과 `[핵심 흐름]`을 채우세요. 고른 테스트 목록은 `docs/progress.md` 다음 할 일 칸에 적습니다.

```text
너는 Flutter 테스트 계획을 돕는 조교다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 정보]
- 화면 5개: [화면 5개 이름]
- 사용자가 가장 자주 할 핵심 흐름: [핵심 흐름]
- 지금 있는 테스트 파일: test/place_list_test.dart, test/place_form_test.dart, test/memory_repository_test.dart (내 앱에 맞게 바꿨는지: [예/아니오])
[할 일]
1) 서버 없이(test/fakes.dart의 가짜 Repository로) 돌릴 위젯 테스트 후보 5개: 이름 | 무엇을 확인 | 어느 파일 | 우선순위
2) 꼭 필요한 3개 추천: 4상태, 공유 상태 반영, 폼 검증·저장
3) 12/23까지 태그 일정: v0.3(12/10), v2.0(마지막으로 빌드가 성공한 커밋)
[출력 형식] 표 1개 + 일정 3줄.
[하지 말 것] 실제 json-server가 필요한 테스트, mockito 등 새 패키지, 통합 테스트(integration_test) 권하기.
```

## 2. 구현

내 모델로 바뀐 테스트를 고치거나 새 화면 테스트를 추가할 때 씁니다. 실패한 테스트 출력과 관련 파일을 붙여 넣으세요. 테스트를 "통과하게 지우자"는 제안은 버리고 그 사실을 AI 줄에 남깁니다.

```text
너는 수업 기본기만 배운 학생을 돕는 Flutter 테스트 페어 프로그래머다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[현재 상태]
- flutter test 실패 출력: [붙여 넣기, 없으면 "없음"]
- 추가하고 싶은 테스트: [테스트 이름과 확인할 것]
[현재 코드]
--- test/fakes.dart ---
[붙여 넣기]
--- 고칠 또는 본뜰 테스트 파일 ---
[붙여 넣기]
[할 일]
1) 실패 원인을 한 줄로 짚고, 모델이 바뀌어서라면 test/fakes.dart의 샘플·가짜를 고친다
2) 새 테스트는 AppRoot(repository: FakeXxxRepository(seed: ...))로 서버 없이, pumpAndSettle 후 find.text로 확인
3) 테스트 이름은 한국어로 "무엇을 하면 무엇이 보인다"
[출력 형식] 바뀐 테스트 파일 전체 코드 + 실패 원인 설명 + 실행 명령.
[하지 말 것] 실패하는 테스트를 지우거나 skip으로 덮기, expect를 약하게 바꾸기, 새 패키지.
```

## 3. 검증

태그를 달기 직전, 확인 3종과 태그 상태를 최종 점검할 때 씁니다. 세 명령 출력과 `git tag`·`git status` 결과를 붙여 넣으세요. 모두 통과일 때만 태그를 달고 `git push --tags`까지 합니다.

```text
너는 제출 직전 빌드를 점검하는 조교다. 지금 커밋에 태그를 달아도 되는지 판정해 줘.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 결과]
- flutter analyze 출력: [붙여 넣기]
- flutter test 출력 마지막 5줄: [붙여 넣기]
- flutter build web 출력 마지막 3줄: [붙여 넣기]
- git status: [붙여 넣기]
- git tag: [붙여 넣기]
- git log --oneline -5: [붙여 넣기]
[점검 항목]
1) analyze "No issues found", test "All tests passed", build web 성공
2) 커밋 안 된 변경이 없다(git status 깨끗)
3) 달려는 태그 이름: [v0.3 또는 v2.0] — 이미 있으면 새 이름 제안이 아니라 멈추라고 알려 줘
4) 마지막 커밋 메시지 끝에 AI 줄이 있다
[출력 형식] "태그 달아도 됨 / 아직 안 됨" 한 줄 + 표: 항목 | 통과/실패 | 근거 | 다음 행동 + 실행할 명령(git tag, git push --tags).
[하지 말 것] 태그 지우기·옮기기(git tag -d, -f), push --force 권하기.
```

## 4. 리뷰

테스트 diff를 커밋 전에 점검할 때 씁니다. `git diff`를 붙여 넣으세요. 테스트가 정말 무언가를 확인하는지가 핵심입니다.

```text
너는 깐깐하지만 친절한 Flutter 테스트 리뷰어다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[이번 단계] 단계 9 — 테스트 · 빌드 · 태그
[변경 내용] git diff 결과:
[git diff 붙여 넣기]
[공통 리뷰 기준]
1) 기본기: 위 제약을 지키는가, 화면에서 http를 직접 부르지 않는가, 새 패키지가 없는가
2) 접근성: 글자 대비·크기, 아이콘 버튼 tooltip, 오류 안내가 색만이 아니라 글자로도 보이는가
3) 다크패턴 윤리: 사용자를 속이는 기본값·문구·버튼 배치가 없는가
4) 개인정보: 실명·학번·연락처·API 키·비밀번호가 코드·db.json·주석에 없는가
[이 단계에서 특히 볼 것] 지워지거나 skip된 테스트, 항상 통과하는 약한 expect, 실제 서버에 기대는 테스트, 테스트 샘플 데이터 속 실제 사람 정보, 테스트 이름이 확인 내용을 설명하는가
[출력 형식]
- "꼭 고칠 것 / 고치면 좋은 것 / 잘한 것" 세 묶음, 항목마다 파일:줄과 이유 한 줄
- 마지막 줄에 커밋 기록 틀 `AI: [도구] / 받아들임: … / 고침: … / 버림: …`을 빈칸으로 남겨 줘(내가 채운다)
[하지 말 것] 코드 전체 다시 쓰기, 기준 밖 취향 지적, diff에 없는 내용 추측
```

---

[← 단계 8 프롬프트](step08.md) | [프롬프트 목차](README.md) | [단계 10 프롬프트 →](step10.md)

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
