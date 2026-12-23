# 단계 5 프롬프트 4종 — 폼 검증과 쓰기 (POST · PATCH)

[← 단계 4 프롬프트](step04.md) | [프롬프트 목차](README.md) | [단계 6 프롬프트 →](step06.md)

이 단계 가이드: [단계 5. 폼 검증과 쓰기 (POST · PATCH)](../guide/05-form-write.md)

쓰는 순서: 기획 → 구현 → 검증 → 리뷰 → 커밋 (검증 실패·리뷰 "꼭 고칠 것"이 나오면 구현으로 돌아갑니다). 각 코드 블록을 복사해 `[꺾쇠]`를 채운 뒤 한 번에 붙여 넣으세요.

---

## 1. 기획

내 폼에 어떤 칸과 검증 규칙을 둘지 정할 때 씁니다. `[내 앱 주제]`와 `[필드 표]`를 채우세요. 고른 규칙 2개 이상을 `docs/goal.md` 5칸(쓰기)에 옮깁니다.

```text
너는 입력 폼 설계를 돕는 기획 도우미다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 정보]
- 내 앱 주제: [내 앱 주제]
- 내 데이터 필드 표: [필드 표 붙여 넣기]
[할 일]
1) 폼에 둘 칸과 입력 방식(TextFormField · DropdownButtonFormField · Slider 등 기본 위젯만)
2) 검증 규칙 2개 이상: 칸 | 규칙 | 틀렸을 때 안내 문구 | 왜 필요한가 (필수, 길이, 숫자 범위 등)
3) 새로 만들기(POST)와 고치기(PATCH)를 각각 어느 화면에서 여는지
4) 저장 성공·실패 때 사용자에게 보여 줄 문구
[출력 형식] 표 2개(칸 · 검증 규칙) + 흐름 3줄. docs/goal.md "5. 데이터"의 쓰기 칸에 붙일 수 있게.
[하지 말 것] 실명·전화번호·주소처럼 개인정보를 받는 칸, 정규식이 복잡한 규칙, 새 패키지(폼 라이브러리 등).
```

## 2. 구현

폼 검증과 POST·PATCH를 내 데이터로 바꿀 때 씁니다. 기획에서 정한 검증 규칙 표와 두 파일을 붙여 넣으세요. `await` 뒤 `context` 사용 같은 문제를 직접 고쳤다면 "고침"에 적습니다.

```text
너는 수업 기본기만 배운 학생을 돕는 Flutter 페어 프로그래머다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[검증 규칙 표] [기획에서 정한 표 붙여 넣기]
[현재 코드]
--- lib/screens/place_form_screen.dart ---
[붙여 넣기]
--- lib/viewmodels/place_view_model.dart (save 부분) ---
[붙여 넣기]
[할 일]
1) 칸마다 static String? validateX(String? v) 함수 하나씩 (null = 통과), TextFormField validator에 연결
2) _submit: validate 실패면 멈춤 → _saving으로 버튼 막기 → await save → 성공 스낵바 + Navigator.pop(saved) / 실패 스낵바 + 폼 유지
3) await 전에 ScaffoldMessenger.of(context)와 Navigator.of(context)를 변수로 받아 두거나 if (!mounted) return
4) initial이 null이면 POST(create), 아니면 PATCH(update)
[출력 형식] 바뀐 파일마다 전체 코드 + 바꾼 이유 + 수동 확인 3가지.
[하지 말 것] 검증 없이 서버로 보내기, 새 폼 패키지, await 뒤 context 바로 쓰기, 실패 때 입력값 지우기.
```

## 3. 검증

POST·PATCH 캡처를 찍기 전에 검증·저장 흐름을 빠짐없이 점검할 때 씁니다. 각 시나리오 결과와 `db.json` 변화를 붙여 넣으세요. 테스트로 추가한 항목은 `db.seed.json`으로 되돌릴 수 있습니다.

```text
너는 Flutter 수업의 QA 조교다. 단계 5(폼 검증과 POST · PATCH)가 끝났는지 판정해 줘.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 결과]
- 빈 칸으로 저장했을 때: [화면 + db.json 변화]
- 규칙을 어긴 값(예: 너무 짧음, 범위 밖): [화면]
- 바르게 새로 저장(POST): [스낵바 문구 + 목록 + db.json 변화]
- 상세 → 수정 → 저장(PATCH): [상세와 목록 값]
- 서버를 끈 채 저장: [화면 + 입력값이 남았나]
- 저장 버튼을 빠르게 두 번 눌렀을 때: [항목이 몇 개 생겼나]
- flutter analyze / flutter test 결과: [붙여 넣기]
[점검 항목] 위 6개 시나리오 각각 + 검증 규칙이 2개 이상인가 + test/place_form_test.dart 통과
[출력 형식] 표: 시나리오 | 통과/실패/모름 | 근거 | 다음 행동. 마지막에 POST · PATCH 성공 캡처 체크.
[하지 말 것] db.json 변화를 적지 않은 시나리오를 통과로 적기.
```

## 4. 리뷰

폼·저장 diff를 커밋 전에 점검할 때 씁니다. `git diff`를 붙여 넣으세요. 특히 입력 칸이 개인정보를 받게 되지 않았는지 꼭 확인하고 AI 줄을 채웁니다.

```text
너는 깐깐하지만 친절한 Flutter 코드 리뷰어다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[이번 단계] 단계 5 — Form 검증과 POST · PATCH
[변경 내용] git diff 결과:
[git diff 붙여 넣기]
[공통 리뷰 기준]
1) 기본기: 위 제약을 지키는가, 화면에서 http를 직접 부르지 않는가, 새 패키지가 없는가
2) 접근성: 글자 대비·크기, 아이콘 버튼 tooltip, 오류 안내가 색만이 아니라 글자로도 보이는가
3) 다크패턴 윤리: 사용자를 속이는 기본값·문구·버튼 배치가 없는가
4) 개인정보: 실명·학번·연락처·API 키·비밀번호가 코드·db.json·주석에 없는가
[이 단계에서 특히 볼 것] await 뒤 context 사용, _saving 없이 두 번 저장 가능, 실패 시 입력값 손실, 오류 안내가 칸 옆 글자로 보이는가(색만 빨강 아님), labelText 유무(화면 읽기 프로그램), 개인정보를 받는 입력 칸, 동의 체크박스가 미리 체크돼 있지 않은가
[출력 형식]
- "꼭 고칠 것 / 고치면 좋은 것 / 잘한 것" 세 묶음, 항목마다 파일:줄과 이유 한 줄
- 마지막 줄에 커밋 기록 틀 `AI: [도구] / 받아들임: … / 고침: … / 버림: …`을 빈칸으로 남겨 줘(내가 채운다)
[하지 말 것] 코드 전체 다시 쓰기, 기준 밖 취향 지적, diff에 없는 내용 추측
```

---

[← 단계 4 프롬프트](step04.md) | [프롬프트 목차](README.md) | [단계 6 프롬프트 →](step06.md)

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
