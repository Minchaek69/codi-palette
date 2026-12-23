# 가이드 목차 — 단계 1~10

> [저장소 README](../../README.md) | [프롬프트 40개](../prompts/README.md) | [더 공부하기](../learn/README.md) | [강의자료](../learn/lectures/README.md) | [막힐 때](troubleshooting.md) | [제출 체크리스트](submission-checklist.md)

예시 앱 "같이가자"를 내 중간고사 앱으로 바꿔 가며 기말 필수 요소를 하나씩 채우는 단계 1~10 안내서입니다. 단계마다 파일이 하나씩 있고, 파일 맨 위 링크로 그 단계의 프롬프트 4종(기획 · 구현 · 검증 · 리뷰)과 더 공부할 자료에 바로 갈 수 있습니다. 코드에는 수업에서 배운 기본기만 씁니다: StatelessWidget/StatefulWidget, Future·async/await, FutureBuilder, provider(ChangeNotifier), http, Form/TextFormField validator, Navigator.push, Hero + MediaQuery.disableAnimations. 패키지는 `provider`, `http` 두 개뿐입니다.

---

## 일정 한눈에 (12/10 → 12/23)

```mermaid
gantt
    title 기말 권장 일정 (12/10 → 12/23)
    dateFormat YYYY-MM-DD
    axisFormat %m/%d
    section 시작
    단계 1~3 실행 · GET · 4상태 :s13, 2026-12-10, 2d
    v0.3 태그 :milestone, m1, 2026-12-10, 0d
    section 핵심 기능
    단계 4 Provider 공유 :s4, 2026-12-12, 2d
    단계 5 폼 · POST · PATCH :s5, after s4, 2d
    단계 6 애니메이션 :s6, after s5, 1d
    단계 8 다크패턴 :s8, after s6, 1d
    section 마무리
    단계 10 화면 4 · 5 :s10, after s8, 2d
    실기기 · 사용자 리뷰 :rv, after s10, 2d
    단계 9 테스트 · 빌드 :s9, after rv, 1d
    발표 영상 · README :pr, after rv, 2d
    v2.0 태그 · 제출 :milestone, m2, 2026-12-23, 0d
    section 매 커밋
    단계 7 AI 협업 기록 :s7, 2026-12-10, 14d
```

위 순서는 권장안이므로 날짜는 내 상황에 맞게 옮겨도 됩니다. 단계 7(AI 기록)은 따로 날을 잡지 않고 모든 커밋에 붙입니다. 태그 `v2.0`은 12/23에 마지막으로 빌드가 성공한 커밋에 답니다.

---

## 0. 시작 5단계 (20분)

준비물: Flutter 3.44 이상, Node.js 18 이상.

```bash
# 1) 내 저장소로 복사: GitHub 위쪽 "Use this template" → Create a new repository
git clone https://github.com/<내 아이디>/<내 저장소>.git
cd <내 저장소>

# 2) 터미널 A — json-server 켜기 (http://localhost:3000/places)
cd server && npm i && npm run mock

# 3) 터미널 B — 앱 실행
flutter pub get
flutter run -d chrome          # 또는 -d macos, Android 에뮬레이터, 실기기

# 4) 확인 3종 — 모두 통과하면 커밋 (AGENTS.md 규칙)
flutter analyze && flutter test && flutter build web

# 5) docs/goal.md를 채우고 첫 커밋 (마지막 줄: AI: 도구 / 받아들임 / 고침 / 버림)
```

| 실행 대상 | 서버 주소 | 바꾸는 법 |
|---|---|---|
| Chrome · macOS · iOS 시뮬레이터 | `http://localhost:3000` | 기본값 |
| Android 에뮬레이터 | `http://10.0.2.2:3000` | 기본값 (자동) |
| 실기기 (같은 Wi-Fi) | `http://<PC IP>:3000` | `flutter run --dart-define=API_BASE=http://192.168.0.10:3000` |
| 서버 없이 (데모 모드) | 없음 | `flutter run -d chrome --dart-define=DEMO=true` |

> 데모 모드는 구경용입니다. 필수 요소 "json-server 읽기·쓰기"는 json-server를 켜고 확인하세요.

규칙 문서: [AGENTS.md](../../AGENTS.md) · 목표 양식: [docs/goal.md](../goal.md) · 화면 메뉴: [docs/menu.md](../menu.md) · 진행 기록: [docs/progress.md](../progress.md)

---

## 1. 필수 요소 한눈에 보기

가이드 v2.3의 필수 포함 요소와 기말 강조 요소 4가지(① 실제로 도는 앱 ② 애니메이션 ③ AI 협업 ④ 다크패턴 1개 있는 설계)를 내가 해야 할 일로 풀었습니다. 줄마다 "확인 방법"을 직접 해 보고, 되면 커밋하세요.

| # | 필수 요소 | 왜 필요한가 | 템플릿의 어느 파일 | 확인 방법 |
|---|---|---|---|---|
| 1 | 화면 5개, 3개 이상 실제 동작 | 기획만 있던 중간 앱이 "도는 앱"이 됐다는 증거 | [`lib/screens/`](../../lib/screens/) 4개 파일, [`lib/main.dart`](../../lib/main.dart) routes | ☰ 메뉴에서 화면 1~5로 모두 이동 |
| 2 | Future · async/await | 서버 응답을 기다리는 동안 앱이 멈추지 않게 | [`lib/data/place_repository.dart`](../../lib/data/place_repository.dart) | 저장 중 버튼이 "저장 중…"으로 바뀜 |
| 3 | Stateless · Stateful 구분 | 바뀌는 값이 어디에 사는지 설명할 수 있어야 함 | 목록(Stateless) · 상세·폼(Stateful) | 각 클래스 위 주석에 "왜 이 종류인지" 한 줄 |
| 4 | Form · 입력 검증 | 잘못된 값이 서버에 들어가지 않게 | [`lib/screens/place_form_screen.dart`](../../lib/screens/place_form_screen.dart) | 빈 칸 저장 → 빨간 안내, 저장 안 됨 |
| 5 | FutureBuilder 4상태 | 사용자가 지금 무슨 일이 일어나는지 알게 | [`lib/screens/place_list_screen.dart`](../../lib/screens/place_list_screen.dart) | ☰ → 데모 상태로 로딩·오류·빈·데이터 캡처 4장 |
| 6 | Provider로 두 화면 상태 공유 | 한 곳에서 바꾸면 모든 화면이 같이 바뀌게 | [`lib/viewmodels/place_view_model.dart`](../../lib/viewmodels/place_view_model.dart) | 상세에서 즐겨찾기 → 목록 하트·숫자 변경 |
| 7 | json-server 읽기·쓰기 | 서버와 데이터를 실제로 주고받는 앱 | [`server/`](../../server/), `HttpPlaceRepository` | 앱에서 추가 → `server/db.json`이 바뀜 |
| 8 | 애니메이션 1개 + 동작 줄이기(Reduce Motion) | 화면 사이 맥락을 잇고, 움직임이 불편한 사람도 배려 | [`lib/widgets/motion.dart`](../../lib/widgets/motion.dart), 목록·상세의 `Hero` | ☰ → 움직임 줄이기 켜면 전환이 즉시 |
| 9 | AI 협업 기록 | 무엇을 받아들이고 고치고 버렸는지가 평가 증거 | [`AGENTS.md`](../../AGENTS.md), 커밋 마지막 줄 | `git log`에서 모든 커밋 끝에 `AI:` 줄 |
| 10 | 다크패턴 1개 설계 + 정직한 비교 | 사용자를 속이는 설계를 알아보고 피하는 능력 | [`lib/widgets/dark_pattern_demo.dart`](../../lib/widgets/dark_pattern_demo.dart) | 기본 꺼짐, ☰ → 켜면 폼에 나쁜 예·정직한 예 |
| 11 | 설계 설명 (아키텍처·데이터 흐름) | 코드를 "그리고 설명"할 수 있어야 발표가 됨 | [단계 1](01-run-structure.md)·[단계 2](02-model-repository.md) 그림 | 화면 값 하나를 골라 화살표로 출처 설명 |
| 12 | 테스트·빌드·태그 | 마지막으로 빌드가 성공한 지점을 남김 | [`test/`](../../test/), 태그 `v0.3` → `v2.0` | `git tag`에 `v2.0`, GitHub에 푸시됨 |

실기기·리뷰·스토어 페이지는 코드 밖의 제출물입니다([제출 체크리스트](submission-checklist.md)).

---

## 2. 단계 1~10

| 단계 | 한 줄 소개 | 가이드 | 프롬프트 | 더 공부하기 |
|---|---|---|---|---|
| 1 | 앱을 돌리고 화면 → ViewModel → Repository 3층을 화살표로 설명 | [실행과 3층 구조](01-run-structure.md) | [step01](../prompts/step01.md) | [Flutter 기초](../learn/flutter-basics.md) |
| 2 | 서버 JSON을 내 데이터 클래스로 바꾸고 목록을 읽어 오기(GET) | [모델과 Repository (GET)](02-model-repository.md) | [step02](../prompts/step02.md) | [비동기와 네트워킹](../learn/async-networking.md) · [REST와 json-server](../learn/rest-json-server.md) |
| 3 | 로딩 · 오류 · 빈 · 데이터 4상태를 모두 보여 주기 | [FutureBuilder 4상태](03-futurebuilder-states.md) | [step03](../prompts/step03.md) | [비동기와 네트워킹](../learn/async-networking.md) |
| 4 | 한 곳에서 바꾼 값이 두 화면에 같이 반영되게 | [Provider로 상태 공유](04-provider.md) | [step04](../prompts/step04.md) | [상태 관리](../learn/state-management.md) |
| 5 | 입력을 검증하고 서버에 추가(POST) · 수정(PATCH) | [폼 검증과 쓰기 (POST · PATCH)](05-form-write.md) | [step05](../prompts/step05.md) | [폼과 입력 검증](../learn/forms-validation.md) · [REST와 json-server](../learn/rest-json-server.md) |
| 6 | 맥락을 잇는 전환 1개 + 동작 줄이기 설정 존중 | [화면 전환 애니메이션 + 동작 줄이기](06-animation-motion.md) | [step06](../prompts/step06.md) | [모션과 접근성](../learn/motion-accessibility.md) |
| 7 | 모든 커밋에 AI 받아들임 · 고침 · 버림 기록 | [AI 협업 기록](07-ai-collaboration.md) | [step07](../prompts/step07.md) | [AI 협업 코딩](../learn/ai-pair-programming.md) · [Git과 버전 관리](../learn/git-versioning.md) |
| 8 | 다크패턴 1개를 표시 · 비교 · 설명과 함께 설계 | [다크패턴 1개 설계](08-dark-pattern.md) | [step08](../prompts/step08.md) | [다크패턴과 윤리](../learn/dark-patterns-ethics.md) · [UX 휴리스틱](../learn/ux-heuristics.md) |
| 9 | 확인 3종 통과 후 태그로 빌드 성공 지점 남기기 | [테스트 · 빌드 · 태그](09-test-build-tag.md) | [step09](../prompts/step09.md) | [테스트와 빌드](../learn/testing.md) · [Git과 버전 관리](../learn/git-versioning.md) |
| 10 | 화면 4 · 5를 내 앱 기능으로 채워 5화면 완성 | [화면 4 · 5 확장](10-screens-4-5.md) | [step10](../prompts/step10.md) | [UX 휴리스틱](../learn/ux-heuristics.md) · [앱 출시](../learn/app-release.md) |

프롬프트 쓰는 법(순서 · `[꺾쇠]` 채우기 · 개인정보 금지 · 기록)은 [프롬프트 안내](../prompts/README.md)를 먼저 읽으세요.

### 각 단계 읽는 순서

단계 파일은 모두 아래 순서를 따릅니다. 그림은 GitHub에서 바로 그려지는 Mermaid이고, 코드는 실제 파일에서 짧게 뽑았습니다.

1. **목표**: 이 단계가 끝나면 할 수 있어야 하는 것 한 줄
2. **그림**: Mermaid로 그린 구조 · 흐름 · 상태
3. **핵심 코드**: 실제 파일에서 뽑은 짧은 발췌와 설명
4. **내 앱으로 바꿀 곳**: 템플릿에서 고쳐야 할 파일과 자리
5. **스스로 확인**: 직접 해 보고 체크하는 목록
6. **흔한 실수**: 자주 막히는 지점
7. **프롬프트 4종 링크**: 기획 · 구현 · 검증 · 리뷰 ([docs/prompts/](../prompts/README.md))

---

## 3. 막힐 때 · 제출

- 실행이 안 되거나 연결이 안 될 때 → [막힐 때](troubleshooting.md)
- 12/23 제출 전에 → [제출 체크리스트 + 제출용 README 틀](submission-checklist.md)
- 문서가 어떻게 바뀌어 왔는지 → [바꾼 점](../CHANGELOG.md)

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
