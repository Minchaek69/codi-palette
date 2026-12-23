# 단계 8 프롬프트 4종 — 다크패턴 1개 설계

[← 단계 7 프롬프트](step07.md) | [프롬프트 목차](README.md) | [단계 9 프롬프트 →](step09.md)

이 단계 가이드: [단계 8. 다크패턴 1개 설계](../guide/08-dark-pattern.md)

쓰는 순서: 기획 → 구현 → 검증 → 리뷰 → 커밋 (검증 실패·리뷰 "꼭 고칠 것"이 나오면 구현으로 돌아갑니다). 각 코드 블록을 복사해 `[꺾쇠]`를 채운 뒤 한 번에 붙여 넣으세요.

---

## 1. 기획

6유형 중 내 앱에 맞는 다크패턴 1개와 정직한 버전을 정할 때 씁니다. `[내 앱 주제]`와 `[화면 5개 이름]`을 채우세요. 고른 유형·위치·정직한 버전을 `docs/goal.md` 8칸에 옮깁니다.

```text
너는 서비스 디자인 윤리를 가르치는 기획 도우미다. 이 과제는 다크패턴을 "알아보고 피하는 능력"을 보이려고 1개를 일부러 설계해 표시하고 정직한 버전과 비교한다. 실제로 사용자를 속이거나 정보를 모으지 않는다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 정보]
- 내 앱 주제: [내 앱 주제]
- 화면 5개: [화면 5개 이름]
[할 일]
1) 6유형(숨은 갱신, 순차 공개 가격, 미리 체크된 선택, 잘못된 계층 구조, 취소·탈퇴 방해, 반복 간섭)마다 내 앱에서 생길 수 있는 장면 한 줄
2) 1개를 추천: 어느 화면 | 다크패턴 버전 | 정직한 버전 | 사용자가 잃는 것
3) "무엇이 사용자를 속이는지" 두세 문장 (README 5장용)
4) 기본은 꺼짐, 켜면 "다크패턴 예시" 표시와 정직한 버전이 함께 보이게 하는 방법
[출력 형식] docs/goal.md "8. 다크패턴 1개" 칸 마크다운 + README용 설명 문단.
[하지 말 것] 2개 이상 고르기, 실제 결제·수집·전송이 일어나는 설계, 특정 실제 서비스 이름을 들어 비난하기.
```

## 2. 구현

고른 다크패턴 예시와 정직한 버전을 나란히 만들 때 씁니다. 기획 결과와 현재 데모 파일을 붙여 넣으세요. 값이 어딘가에 저장·전송되는 제안이 오면 반드시 버리고 "버림"에 적습니다.

```text
너는 수업 기본기만 배운 학생을 돕는 Flutter 페어 프로그래머다. 교육용 비교 예시를 만든다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[고른 유형] [유형] / 화면: [화면] / 다크패턴 버전: [설명] / 정직한 버전: [설명]
[현재 코드]
--- lib/widgets/dark_pattern_demo.dart ---
[붙여 넣기]
[할 일]
1) 다크패턴 예시와 정직한 버전을 위아래(Column)로 나란히. 각 카드 위에 "다크패턴 예시" / "정직한 버전" 라벨
2) 상태는 이 위젯 안의 setState로만. 값은 어디에도 저장·전송하지 않는다
3) SettingsViewModel.showDarkPattern이 참일 때만 보인다(기본 꺼짐)
4) 코드 주석에 유형 이름과 "무엇이 속이는가" 한 줄
[출력 형식] 바뀐 파일 전체 코드 + 확인 방법.
[하지 말 것] 다크패턴을 기본으로 켜기, 라벨 없이 다크패턴만 두기, Repository·http 호출, 새 패키지.
```

## 3. 검증

다크패턴 예시가 안전하게 격리됐는지 확인할 때 씁니다. 처음 켠 화면과 스위치를 켠 화면 설명, `db.json` 변화를 붙여 넣으세요. 비교 캡처 1장을 `docs/screenshots/`에 남깁니다.

```text
너는 서비스 윤리 관점의 QA 조교다. 단계 8(다크패턴 1개 설계)이 끝났는지 판정해 줘.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[내 결과]
- 앱을 처음 켰을 때 다크패턴이 보이나: [예/아니오]
- ☰에서 켠 뒤 화면: [설명]
- 다크패턴 체크박스를 누르고 저장한 뒤 db.json 변화: [설명]
- README에 쓴 "무엇이 사용자를 속이는지": [붙여 넣기]
- flutter analyze / flutter test 결과: [붙여 넣기]
[점검 항목]
1) 기본 꺼짐
2) 켜면 "다크패턴 예시" 라벨과 정직한 버전이 함께 보인다
3) 값이 저장·전송되지 않는다(db.json 변화 없음)
4) 다크패턴이 정확히 1개
5) 설명이 "무엇이 · 왜 속이는지 · 정직한 버전은 무엇이 다른지"를 담는다
[출력 형식] 표: 항목 | 통과/실패/모름 | 근거 | 다음 행동.
[하지 말 것] db.json을 확인하지 않고 3번을 통과로 적기.
```

## 4. 리뷰

다크패턴 diff를 커밋 전에 윤리·개인정보 관점으로 점검할 때 씁니다. `git diff`를 붙여 넣으세요. 이 단계는 특히 "버림" 칸이 중요합니다.

```text
너는 깐깐하지만 친절한 Flutter 코드 리뷰어이자 서비스 윤리 검토자다.
[맥락]
- Flutter 기말 과제. 시작 템플릿 "같이가자"를 내 앱 [내 앱 주제]로 바꾸는 중.
- 구조: lib/screens(화면) → lib/viewmodels(provider ChangeNotifier) → lib/data(Repository) → server/db.json(json-server 0.17.4). 모델은 lib/models, 테스트 가짜는 test/fakes.dart.
- 제약: 수업 기본기만 쓴다 — StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form+TextFormField validator, Navigator, Hero/Animated* + MediaQuery.disableAnimations. 새 패키지 추가 금지, 폴더 구조 유지.
[이번 단계] 단계 8 — 교육용 다크패턴 예시 1개 + 정직한 버전 비교
[변경 내용] git diff 결과:
[git diff 붙여 넣기]
[공통 리뷰 기준]
1) 기본기: 위 제약을 지키는가, 화면에서 http를 직접 부르지 않는가, 새 패키지가 없는가
2) 접근성: 글자 대비·크기, 아이콘 버튼 tooltip, 오류 안내가 색만이 아니라 글자로도 보이는가
3) 다크패턴 윤리: 사용자를 속이는 기본값·문구·버튼 배치가 없는가
4) 개인정보: 실명·학번·연락처·API 키·비밀번호가 코드·db.json·주석에 없는가
[이 단계에서 특히 볼 것] 다크패턴이 기본으로 켜지는 경로, 라벨 없는 다크패턴, 값이 Repository·http로 흘러가는 경로, 다크패턴 2개 이상, 정직한 버전도 글씨 크기·대비·기본값이 정말 공정한가
[출력 형식]
- "꼭 고칠 것 / 고치면 좋은 것 / 잘한 것" 세 묶음, 항목마다 파일:줄과 이유 한 줄
- 마지막 줄에 커밋 기록 틀 `AI: [도구] / 받아들임: … / 고침: … / 버림: …`을 빈칸으로 남겨 줘(내가 채운다)
[하지 말 것] 코드 전체 다시 쓰기, 기준 밖 취향 지적, diff에 없는 내용 추측
```

---

[← 단계 7 프롬프트](step07.md) | [프롬프트 목차](README.md) | [단계 9 프롬프트 →](step09.md)

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
