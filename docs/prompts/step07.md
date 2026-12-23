# 단계 7 프롬프트 4종 — AI 협업 기록

[← 단계 6 프롬프트](step06.md) | [프롬프트 목차](README.md) | [단계 8 프롬프트 →](step08.md)

이 단계 가이드: [단계 7. AI 협업 기록](../guide/07-ai-collaboration.md)

쓰는 순서: 기획 → 구현 → 검증 → 리뷰 → 커밋 (검증 실패·리뷰 "꼭 고칠 것"이 나오면 구현으로 돌아갑니다). 각 코드 블록을 복사해 `[꺾쇠]`를 채운 뒤 한 번에 붙여 넣으세요.

---

## 1. 기획

앱 안의 AI 기능(mock)을 무엇으로 할지 정할 때 씁니다. `[내 앱 주제]`와 `[AI가 도와줄 순간]`을 채우세요. 고른 기능은 `docs/goal.md` 9칸에, 미리 준비한 답은 다음 구현 프롬프트에 씁니다.

```text
너는 AI 기능 기획 도우미다. 이 과제의 AI 기능은 실시간 연동 없이 "미리 준비한 답을 로딩 뒤 보여 주는 방식(mock)"도 허용된다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 정보]
- 내 앱 주제: [내 앱 주제]
- AI가 도와줄 순간: [AI가 도와줄 순간]
- 내 데이터의 분류 칸(예: category): [칸 이름과 값들]
[할 일]
1) AI 기능 후보 2개: 어느 화면 | 사용자가 누르는 것 | 보여 줄 답 | 왜 도움이 되나
2) 1개를 추천하고, 분류 값마다 미리 준비할 답 1~2문장씩(lib/widgets/ai_suggestion_card.dart의 _presets 자리)
3) 화면에 "AI 생성 예시"를 어떻게 표시할지, 답이 틀릴 수 있다는 안내 문구
[출력 형식] docs/goal.md "9. AI 기능" 칸 마크다운 + _presets에 넣을 표.
[하지 말 것] API 키가 필요한 실제 연동을 필수로 두기, 건강·법률·금융 판단을 단정하는 답, 사용자 개인정보를 AI에 보내는 설계.
```

## 2. 구현

미리 준비한 AI 답을 내 앱에 넣을 때 씁니다. 기획에서 만든 `_presets` 표와 카드 파일을 붙여 넣으세요. 이 커밋의 AI 줄에는 "어떤 답을 그대로 썼고 어떤 답을 내가 고쳤는지"를 남깁니다.

```text
너는 수업 기본기만 배운 학생을 돕는 Flutter 페어 프로그래머다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[미리 준비한 답 표] [기획에서 만든 표 붙여 넣기]
[현재 코드]
--- lib/widgets/ai_suggestion_card.dart ---
[붙여 넣기]
[할 일]
1) _presets를 내 분류 값과 답으로 바꾼다. 맞는 값이 없을 때의 기본 답도 하나
2) 버튼 → 로딩(FutureBuilder) → 답 표시 흐름은 그대로
3) 답 위나 아래에 "AI 생성 예시" 표시와 "참고용, 틀릴 수 있어요" 안내
[출력 형식] 바뀐 파일 전체 코드 + 바꾼 이유 3줄 + 확인 방법.
[하지 말 것] http로 실제 AI API 부르기, API 키를 코드에 넣기, 새 패키지, "AI 생성 예시" 표시 지우기.
```

## 3. 검증

제출 전 AI 협업 기록이 빠짐없는지 점검할 때 씁니다. `git log` 결과를 붙여 넣으세요. 빠진 커밋은 기록을 지우거나 고치지 말고, 다음 커밋과 `docs/progress.md`에 사실대로 보충합니다.

```text
너는 과제 제출 전 기록을 점검하는 조교다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 결과]
- git log --format='%h %s%n%b' 출력: [붙여 넣기]
- 커밋 수: git rev-list --count HEAD → [숫자]
- AI 줄 수: git log --format=%B | grep -c '^AI:' → [숫자]
- 앱 안 AI 기능 화면 설명: [설명]
[점검 항목]
1) 모든 커밋 마지막 줄에 `AI: 도구 / 받아들임 / 고침 / 버림` (AI를 안 쓴 커밋은 `AI: 사용 안 함`)
2) 받아들임·고침·버림이 "코드 받음"처럼 뭉뚱그려지지 않고 무엇인지 구체적인가
3) 마지막 날 한꺼번에 몰린 커밋이 아니라 단계마다 나뉘었는가
4) 앱 화면에 "AI 생성 예시" 표시가 있는가
[출력 형식] 표: 항목 | 통과/실패 | 근거(커밋 해시) | 다음 행동. 구체적이지 않은 AI 줄은 더 나은 예로 다시 써 줘(다음 커밋에 쓸 수 있게).
[하지 말 것] --amend, rebase, reset --hard, push --force로 과거 커밋을 고치라고 권하기.
```

## 4. 리뷰

AI 기능 diff 또는 커밋 메시지 초안을 점검할 때 씁니다. `git diff`와 쓰려는 커밋 메시지를 함께 붙여 넣으세요. 리뷰 결과를 반영해 AI 줄을 고칩니다.

```text
너는 깐깐하지만 친절한 Flutter 코드 리뷰어이자 AI 사용 기록 점검자다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[이번 단계] 단계 7 — 앱의 AI 기능(mock) + AI 협업 기록
[변경 내용] git diff 결과:
[git diff 붙여 넣기]
[쓰려는 커밋 메시지] [붙여 넣기]
[공통 리뷰 기준]
1) 기본기: 위 제약을 지키는가, 화면에서 http를 직접 부르지 않는가, 새 패키지가 없는가
2) 접근성: 글자 대비·크기, 아이콘 버튼 tooltip, 오류 안내가 색만이 아니라 글자로도 보이는가
3) 다크패턴 윤리: 사용자를 속이는 기본값·문구·버튼 배치가 없는가
4) 개인정보: 실명·학번·연락처·API 키·비밀번호가 코드·db.json·주석에 없는가
[이 단계에서 특히 볼 것] "AI 생성 예시" 표시가 있는가, AI 답이 사실처럼 단정하지 않는가, API 키·토큰이 없는가, 커밋 AI 줄이 이번 diff 내용과 맞는가
[출력 형식]
- "꼭 고칠 것 / 고치면 좋은 것 / 잘한 것" 세 묶음, 항목마다 파일:줄과 이유 한 줄
- 마지막 줄에 커밋 기록 틀 `AI: [도구] / 받아들임: … / 고침: … / 버림: …`을 빈칸으로 남겨 줘(내가 채운다)
[하지 말 것] 코드 전체 다시 쓰기, 기준 밖 취향 지적, diff에 없는 내용 추측
```

---

[← 단계 6 프롬프트](step06.md) | [프롬프트 목차](README.md) | [단계 8 프롬프트 →](step08.md)

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
