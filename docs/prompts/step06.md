# 단계 6 프롬프트 4종 — 화면 전환 애니메이션 + 동작 줄이기

[← 단계 5 프롬프트](step05.md) | [프롬프트 목차](README.md) | [단계 7 프롬프트 →](step07.md)

이 단계 가이드: [단계 6. 화면 전환 애니메이션 + 동작 줄이기](../guide/06-animation-motion.md)

쓰는 순서: 기획 → 구현 → 검증 → 리뷰 → 커밋 (검증 실패·리뷰 "꼭 고칠 것"이 나오면 구현으로 돌아갑니다). 각 코드 블록을 복사해 `[꺾쇠]`를 채운 뒤 한 번에 붙여 넣으세요.

---

## 1. 기획

움직임 1개를 고르고 "왜 움직이나" 한 문장을 정할 때 씁니다. `[내 앱 주제]`와 `[화면 5개 이름]`을 채우세요. 고른 움직임과 이유 문장을 `docs/goal.md` 7칸에 옮깁니다.

```text
너는 모션 디자인을 아는 기획 도우미다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 정보]
- 내 앱 주제: [내 앱 주제]
- 화면 5개: [화면 5개 이름]
[할 일]
1) 움직임 후보 3개: 어디서 | 무엇이 | 어떤 위젯(Hero · AnimatedContainer · AnimatedOpacity · AnimatedSwitcher 중) | 왜 움직이나(맥락을 잇는다 / 결과를 알린다 중 하나)
2) 1개를 추천하고 "왜 움직이나" 한 문장
3) 동작 줄이기가 켜졌을 때 그 움직임이 어떻게 바뀌는지(즉시 전환 · 투명도만 등)
4) 움직임이 불편한 사용자(어지럼증 등)를 위해 피해야 할 것 3가지
[출력 형식] docs/goal.md "7. 애니메이션 1개 + 왜 움직이나" 칸에 붙일 마크다운.
[하지 말 것] 움직임 2개 이상 권하기, Lottie·rive 등 새 패키지, 반복·깜빡이는 움직임.
```

## 2. 구현

고른 움직임을 넣고 동작 줄이기를 존중하게 만들 때 씁니다. 기획의 움직임 1개와 관련 파일을 붙여 넣으세요. 움직임을 더 넣자는 제안은 버리고 "버림"에 적습니다.

```text
너는 수업 기본기만 배운 학생을 돕는 Flutter 페어 프로그래머다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[고른 움직임] [어디서 · 무엇이 · 위젯] / 왜 움직이나: [한 문장]
[현재 코드]
--- lib/widgets/motion.dart ---
[붙여 넣기]
--- 움직임을 넣을 화면 파일 ---
[붙여 넣기]
[할 일]
1) 움직임 1개 구현. Hero면 목록·상세에 같은 tag('이름-$id'), Animated*면 duration을 변수로
2) reduceMotion(context)이 참이면 duration을 Duration.zero로
3) 움직이는 코드 바로 위 주석에 "왜 움직이나" 한 문장
[출력 형식] 바뀐 파일마다 바뀐 부분 + 이유 + 확인 방법(앱 안 스위치, 기기 설정 두 가지).
[하지 말 것] AnimationController를 직접 다루는 복잡한 구현, 반복 애니메이션, 새 패키지, 움직임 2개 이상.
```

## 3. 검증

움직임과 동작 줄이기를 둘 다 확인할 때 씁니다. 스위치를 켜고 끈 결과와 (가능하면) 실기기 설정 결과를 붙여 넣으세요. 실기기를 못 썼다면 그 이유를 그대로 적어 README 5장에 옮깁니다.

```text
너는 Flutter 수업의 접근성 QA 조교다. 단계 6(애니메이션 + 동작 줄이기)이 끝났는지 판정해 줘.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 결과]
- 움직임: [어디서 · 무엇이] / 왜 움직이나 문장: [붙여 넣기]
- 앱 안 스위치(☰ → 움직임 줄이기) 끔 / 켬 때 화면: [설명]
- 기기 설정(iOS 동작 줄이기 / Android 애니메이션 제거) 켬 때 화면: [설명 또는 "못 함 + 이유"]
- flutter analyze / flutter test 결과: [붙여 넣기]
[점검 항목]
1) 움직임이 정확히 1개이고, 이유 문장이 코드 주석과 README에 있다
2) 스위치·기기 설정 중 하나라도 켜면 즉시 바뀐다
3) Hero tag가 항목마다 다르다 (같으면 오류)
4) 반복·깜빡임이 없다
[출력 형식] 표: 항목 | 통과/실패/모름 | 근거 | 다음 행동.
[하지 말 것] 기기 설정을 시험하지 않았는데 통과로 적기.
```

## 4. 리뷰

애니메이션 diff를 커밋 전에 점검할 때 씁니다. `git diff`를 붙여 넣으세요. 받아들임·고침·버림을 AI 줄에 남깁니다.

```text
너는 깐깐하지만 친절한 Flutter 코드 리뷰어다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[이번 단계] 단계 6 — 애니메이션 1개 + 동작 줄이기
[변경 내용] git diff 결과:
[git diff 붙여 넣기]
[공통 리뷰 기준]
1) 기본기: 위 제약을 지키는가, 화면에서 http를 직접 부르지 않는가, 새 패키지가 없는가
2) 접근성: 글자 대비·크기, 아이콘 버튼 tooltip, 오류 안내가 색만이 아니라 글자로도 보이는가
3) 다크패턴 윤리: 사용자를 속이는 기본값·문구·버튼 배치가 없는가
4) 개인정보: 실명·학번·연락처·API 키·비밀번호가 코드·db.json·주석에 없는가
[이 단계에서 특히 볼 것] reduceMotion을 거치지 않는 duration, 움직임 2개 이상, 겹칠 수 있는 Hero tag, 이유 주석 누락, 움직임으로만 전달되는 정보(움직임이 없으면 알 수 없는 상태 변화)
[출력 형식]
- "꼭 고칠 것 / 고치면 좋은 것 / 잘한 것" 세 묶음, 항목마다 파일:줄과 이유 한 줄
- 마지막 줄에 커밋 기록 틀 `AI: [도구] / 받아들임: … / 고침: … / 버림: …`을 빈칸으로 남겨 줘(내가 채운다)
[하지 말 것] 코드 전체 다시 쓰기, 기준 밖 취향 지적, diff에 없는 내용 추측
```

---

[← 단계 5 프롬프트](step05.md) | [프롬프트 목차](README.md) | [단계 7 프롬프트 →](step07.md)

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
