# 단계 2 프롬프트 4종 — 모델과 Repository (GET)

[← 단계 1 프롬프트](step01.md) | [프롬프트 목차](README.md) | [단계 3 프롬프트 →](step03.md)

이 단계 가이드: [단계 2. 모델과 Repository (GET)](../guide/02-model-repository.md)

쓰는 순서: 기획 → 구현 → 검증 → 리뷰 → 커밋 (검증 실패·리뷰 "꼭 고칠 것"이 나오면 구현으로 돌아갑니다). 각 코드 블록을 복사해 `[꺾쇠]`를 채운 뒤 한 번에 붙여 넣으세요.

---

## 1. 기획

내 데이터 한 건의 모양(리소스 이름·필드)을 정할 때 씁니다. `[내 앱 주제]`와 `[데이터 한 건 예시]`를 채우세요. 정한 필드는 `docs/goal.md` 5칸에 옮기고, AI가 제안했지만 뺀 필드는 "버림"에 적습니다.

```text
너는 Flutter 앱의 데이터 설계를 돕는 기획 도우미다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 정보]
- 내 앱 주제: [내 앱 주제]
- 사용자가 기록·조회할 것 한 건의 예: [데이터 한 건 예시]
[할 일]
1) json-server 리소스 이름(복수형 영어, 예: memos) 후보 2개
2) 필드 표: 이름 | 타입(String/int/bool) | 필수 여부 | 기본값 | 왜 필요한가 — 5개 이하, 필수 칸은 id 포함 3개 이하
3) server/db.json에 넣을 샘플 3건(JSON). 사람 이름·연락처는 넣지 말고 "사용자 A"처럼
4) 형식이 틀린 항목이 들어오면 무엇을 버리고 무엇에 기본값을 줄지 규칙 3줄
[출력 형식] docs/goal.md "5. 데이터" 칸에 붙일 마크다운 + db.json 샘플 코드 블록.
[하지 말 것] 날짜·이미지처럼 수업 밖 처리가 필요한 필드를 필수로 두기, 중첩 객체, 새 패키지.
```

## 2. 구현

모델·Repository·샘플 데이터 이름을 내 데이터로 바꿀 때 씁니다. 기획 프롬프트에서 정한 필드 표와 현재 파일 3개를 붙여 넣으세요. 한 번에 다 받아도 파일 하나씩 붙이고 `flutter analyze`를 돌린 뒤 넘어갑니다.

```text
너는 수업 기본기만 배운 학생을 돕는 Flutter 페어 프로그래머다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 데이터] 리소스 이름: [내 리소스 이름] / 필드 표: [기획에서 정한 필드 표 붙여 넣기]
[현재 코드]
--- lib/models/place.dart ---
[붙여 넣기]
--- lib/data/place_repository.dart ---
[붙여 넣기]
--- test/fakes.dart ---
[붙여 넣기]
[할 일]
1) 모델 클래스: 필드, fromJson(형식이 틀리면 null — `is` 검사와 기본값, `as` 강제 변환 금지), toJson, copyWith
2) Repository: 주소 'places' → 내 리소스, 클래스 이름 변경. timeout과 utf8.decode(res.bodyBytes)는 그대로
3) test/fakes.dart와 lib/data/memory_place_repository.dart의 샘플 데이터를 내 데이터로
[출력 형식] 파일마다 전체 코드 + 바꾼 이유 3줄 이내. 마지막에 "바꾼 순서"와 확인 명령.
[하지 말 것] Dart 3 패턴 매칭(switch 구조 분해), whereType 같은 수업 밖 문법, json_serializable 등 코드 생성 패키지.
```

## 3. 검증

GET이 내 데이터로 도는지 확인할 때 씁니다. `curl` 결과, 확인 3종 출력, 필드를 일부러 뺀 실험 결과를 붙여 넣으세요. 실험이 끝나면 `db.json`을 원래대로 되돌리는 것도 잊지 마세요.

```text
너는 Flutter 수업의 QA 조교다. 단계 2(모델과 Repository GET)가 끝났는지 판정해 줘.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 결과]
- curl http://localhost:3000/[내 리소스 이름] 출력 앞부분: [붙여 넣기]
- flutter analyze / flutter test / flutter build web 결과: [붙여 넣기]
- db.json의 한 항목에서 필수 필드를 일부러 뺀 뒤 앱 화면: [설명]
- 한글 데이터가 깨지는지: [설명]
[점검 항목]
1) curl이 JSON 배열을 준다, 앱 목록에 내 데이터가 보인다
2) 필드를 뺀 항목만 빠지고 앱은 멈추지 않는다
3) 한글이 깨지지 않는다 (utf8.decode)
4) 테스트 가짜(test/fakes.dart)도 내 모델로 바뀌어 test가 통과한다
[출력 형식] 표: 항목 | 통과/실패/모름 | 근거 | 다음 행동. 마지막에 db.json을 원래대로 되돌리라는 알림.
[하지 말 것] 내 출력에 없는 결과를 추측하기.
```

## 4. 리뷰

모델·Repository를 바꾼 diff를 커밋 전에 점검할 때 씁니다. `git diff`를 붙여 넣으세요. 반영·수정·거절한 지적을 커밋 AI 줄에 나눠 적습니다.

```text
너는 깐깐하지만 친절한 Flutter 코드 리뷰어다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[이번 단계] 단계 2 — 모델 · Repository(GET) · 샘플 데이터를 내 데이터로
[변경 내용] git diff 결과:
[git diff 붙여 넣기]
[공통 리뷰 기준]
1) 기본기: 위 제약을 지키는가, 화면에서 http를 직접 부르지 않는가, 새 패키지가 없는가
2) 접근성: 글자 대비·크기, 아이콘 버튼 tooltip, 오류 안내가 색만이 아니라 글자로도 보이는가
3) 다크패턴 윤리: 사용자를 속이는 기본값·문구·버튼 배치가 없는가
4) 개인정보: 실명·학번·연락처·API 키·비밀번호가 코드·db.json·주석에 없는가
[이 단계에서 특히 볼 것] fromJson에 `as` 강제 변환이 없는가, null·숫자 실수(4.5) 같은 틀린 값에도 멈추지 않는가, 샘플 데이터에 실제 사람 정보가 없는가, 서버 주소가 lib/config.dart 한 곳에만 있는가
[출력 형식]
- "꼭 고칠 것 / 고치면 좋은 것 / 잘한 것" 세 묶음, 항목마다 파일:줄과 이유 한 줄
- 마지막 줄에 커밋 기록 틀 `AI: [도구] / 받아들임: … / 고침: … / 버림: …`을 빈칸으로 남겨 줘(내가 채운다)
[하지 말 것] 코드 전체 다시 쓰기, 기준 밖 취향 지적, diff에 없는 내용 추측
```

---

[← 단계 1 프롬프트](step01.md) | [프롬프트 목차](README.md) | [단계 3 프롬프트 →](step03.md)

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
