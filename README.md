<div align="center">

# GAI3008 기말 프로젝트 Flutter 시작 템플릿

**한국어** · [English](i18n/README.en.md) · [日本語](i18n/README.ja.md) · [简体中文](i18n/README.zh-CN.md) · [繁體中文](i18n/README.zh-TW.md) · [Español](i18n/README.es.md) · [Français](i18n/README.fr.md) · [Deutsch](i18n/README.de.md) · [Português (BR)](i18n/README.pt-BR.md) · [Русский](i18n/README.ru.md) · [Italiano](i18n/README.it.md) · [Tiếng Việt](i18n/README.vi.md) · [Bahasa Indonesia](i18n/README.id.md) · [ไทย](i18n/README.th.md) · [Türkçe](i18n/README.tr.md) · [العربية](i18n/README.ar.md) · [हिन्दी](i18n/README.hi.md) · [Polski](i18n/README.pl.md) · [Nederlands](i18n/README.nl.md) · [Українська](i18n/README.uk.md) · [Bahasa Melayu](i18n/README.ms.md)

**Use this template**으로 복사한 뒤, 예시 앱 "같이가자"(Gachigaja, Let's go together)를 내 앱으로 바꿔 가며 GAI3008 기말 필수 요소를 채웁니다. 목록 · 상세 · 폼 3화면이 json-server에서 데이터를 읽고 씁니다.

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://docs.flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Demo](https://img.shields.io/badge/demo-GitHub%20Pages-2ea44f?logo=github)](https://hongsw.github.io/gai3008-final-starter/)
[![Deploy demo site](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml/badge.svg)](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml)
[![Use this template](https://img.shields.io/badge/Use%20this%20template-238636?logo=github&logoColor=white)](https://github.com/hongsw/gai3008-final-starter/generate)

[데모](https://hongsw.github.io/gai3008-final-starter/) · [기말 프로젝트 가이드](https://hongsw.github.io/gai3008-final-starter/guide/) · [5분 시작](#5분-시작) · [가이드](docs/guide/README.md) · [프롬프트](docs/prompts/README.md) · [학습 자료](docs/learn/README.md) · [강의자료](docs/learn/lectures/README.md)

<img src="docs/screenshots/hero.png" alt="목록 · 상세 · 추가 폼 3화면" width="860">

</div>

"같이가자"는 친구와 같이 가 보고 싶은 장소를 모아 두는 예시 앱입니다. 템플릿으로 만든 내 저장소에서 이 앱을 내 중간고사 앱으로 바꿔 가며 기말 필수 요소를 하나씩 채웁니다. 이 README에는 저장소 구성과 문서 위치를 모았고, 단계별 진행 방법은 [docs/guide/](docs/guide/README.md)에 있습니다.

목차: [기능](#기능) · [화면 갤러리](#화면-갤러리) · [5분 시작](#5분-시작) · [문서 지도](#문서-지도) · [기술 스택](#기술-스택과-기본기-원칙) · [기말 가이드 v2.3](#기말-가이드-v23과의-관계) · [개인정보](#개인정보-주의)

---

## 기능

| 화면 | 보여 주는 기본기 |
|---|---|
| 목록 | `FutureBuilder` 4상태(로딩 · 오류 · 빈 · 데이터), json-server GET |
| 상세 | Provider로 즐겨찾기 공유, `Hero` 전환, AI 제안 카드(미리 준비한 답) |
| 추가 · 수정 폼 | `Form` 검증, POST · PATCH, 다크패턴 예시와 정직한 버전 비교 |
| 화면 4 · 5 | 내 앱 화면으로 바꿔 끼울 빈 자리(`todo_screen.dart`) |

[데모 사이트](https://hongsw.github.io/gai3008-final-starter/)는 서버 없이 메모리에 든 목록(`DEMO=true`)으로 동작하므로, 새로고침하면 처음 데이터로 돌아갑니다. ☰ 메뉴에서 4상태, 다크패턴 예시, 움직임 줄이기를 직접 켜 볼 수 있습니다.

## 화면 갤러리

FutureBuilder 4상태 화면입니다. 앱이 지금 무엇을 하고 있는지 사용자가 늘 알 수 있습니다.

<table>
  <tr>
    <td align="center" width="25%"><img src="docs/screenshots/08_state_loading.png" alt="로딩" width="180"><br><sub>로딩</sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/06_state_error.png" alt="오류" width="180"><br><sub>오류 · 다시 시도</sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/07_state_empty.png" alt="빈 목록" width="180"><br><sub>빈 목록</sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/01_list_data.png" alt="데이터" width="180"><br><sub>데이터</sub></td>
  </tr>
</table>

<details>
<summary><b>쓰기, 상태 공유, 다크패턴 화면 6장 더 보기</b></summary>
<br>

<table>
  <tr>
    <td align="center" width="33%"><img src="docs/screenshots/03_form_validation.png" alt="폼 검증" width="220"><br><sub>폼 검증: 빈 칸이면 저장 안 됨</sub></td>
    <td align="center" width="33%"><img src="docs/screenshots/05_list_after_post.png" alt="POST 후 목록" width="220"><br><sub>POST 후 목록에 추가</sub></td>
    <td align="center" width="33%"><img src="docs/screenshots/05b_detail_after_patch.png" alt="PATCH 후 상세" width="220"><br><sub>PATCH 후 상세 반영</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="docs/screenshots/02_detail_favorite_ai.png" alt="상세 즐겨찾기와 AI 카드" width="220"><br><sub>상세: 즐겨찾기와 AI 예시 카드</sub></td>
    <td align="center"><img src="docs/screenshots/02b_list_shared_favorite.png" alt="목록에 공유된 즐겨찾기" width="220"><br><sub>Provider 공유: 목록 하트와 개수</sub></td>
    <td align="center"><img src="docs/screenshots/04_form_darkpattern.png" alt="다크패턴 비교" width="220"><br><sub>다크패턴 예시와 정직한 버전</sub></td>
  </tr>
</table>

</details>

---

## 5분 시작

준비물: Flutter 3.44 이상, Node.js 18 이상.

1. 내 저장소로 복사: GitHub 위쪽 **Use this template** → Create a new repository를 누른 뒤 `git clone`합니다.
2. 서버 켜기(터미널 A): `cd server && npm i && npm run mock`을 실행하면 http://localhost:3000/places 에서 데이터가 보입니다.
3. 앱 실행(터미널 B): `flutter pub get && flutter run -d chrome`을 실행합니다. macOS, Android 에뮬레이터, 실기기에서도 돌릴 수 있습니다.
4. 확인 3종: `flutter analyze && flutter test && flutter build web`이 모두 통과하면 커밋합니다.
5. 첫 커밋: [docs/goal.md](docs/goal.md)를 채우고, 커밋 마지막 줄에 `AI: 도구 / 받아들임 / 고침 / 버림`을 적습니다.

| 실행 대상 | 서버 주소 | 바꾸는 법 |
|---|---|---|
| Chrome · macOS · iOS 시뮬레이터 | `http://localhost:3000` | 기본값 |
| Android 에뮬레이터 | `http://10.0.2.2:3000` | 기본값 (자동) |
| 실기기 (같은 Wi-Fi) | `http://<PC IP>:3000` | `--dart-define=API_BASE=http://192.168.0.10:3000` |
| 서버 없이 (데모 모드) | 없음 | `--dart-define=DEMO=true` |

막히면 [docs/guide/troubleshooting.md](docs/guide/troubleshooting.md)부터 보세요. 그다음은 [가이드 단계 1](docs/guide/01-run-structure.md)입니다.

---

## 무엇이 들어 있나

<details>
<summary><b>폴더 구조 펼치기</b></summary>

```text
gai3008-final-starter/
├── README.md                 ← 지금 이 문서 (저장소 소개 · 문서 지도)
├── AGENTS.md                 ← AI 코딩 도구에게 주는 작업 규칙
├── lib/
│   ├── main.dart             ← 앱 시작, Repository 고르기(json-server / 데모)
│   ├── config.dart           ← 서버 주소는 여기 한 곳에서만
│   ├── models/               ← Place (fromJson · toJson)
│   ├── data/                 ← Repository: 서버와 이야기하는 유일한 층
│   ├── viewmodels/           ← ChangeNotifier: 화면들이 공유하는 상태
│   ├── screens/              ← 목록 · 상세 · 폼 · 화면 4·5 자리
│   └── widgets/              ← 4상태 화면, 움직임, 다크패턴 비교, AI 제안 카드, 메뉴
├── test/                     ← 위젯 테스트 + 가짜 Repository(fakes.dart)
├── server/                   ← json-server 0.17.4 (db.json, db.seed.json, npm run mock)
├── docs/
│   ├── guide/                ← 단계 1~10 진행 가이드, 막힐 때, 제출 체크리스트
│   ├── prompts/              ← 단계별 기획 · 구현 · 검증 · 리뷰 프롬프트 40개
│   ├── learn/                ← 주제별 학습 자료 (공식 문서 · 논문 · 영상)
│   │   └── lectures/         ← 주차별 강의자료 PDF (1~7주 · 11~14주 · 16주 마지막 강의 + 기말 가이드 v2.3)
│   ├── goal.md · menu.md · progress.md   ← 내가 채우는 양식 3종
│   ├── CHANGELOG.md          ← 템플릿이 바뀐 기록
│   └── screenshots/          ← 템플릿 실행 화면 11장 + hero.png
└── .github/workflows/pages.yml  ← 데모 사이트 배포 (원본 저장소에서만 동작)
```

</details>

`lib/`는 화면 → ViewModel → Repository 3층으로 나뉩니다. `server/`에는 json-server가, `docs/`에는 가이드와 프롬프트, 학습 자료, 양식이 있습니다.

---

## 문서 지도

```mermaid
flowchart LR
    R["README.md<br/>저장소 소개"] --> G["docs/guide<br/>단계 1~10 진행"]
    R --> P["docs/prompts<br/>프롬프트 40개"]
    R --> L["docs/learn<br/>학습 자료"]
    R --> F["docs 양식<br/>goal · menu · progress"]
    L --> K["docs/learn/lectures<br/>주차별 강의자료 PDF"]
    G -->|"강의자료 다시 보기"| K
    G <-->|"단계마다 링크"| P
    G -->|"더 공부하기"| L
    G -->|"채워서 커밋"| F
    P -->|"AI 기록 커밋 줄"| A["AGENTS.md<br/>AI 작업 규칙"]
    G --> C["제출 체크리스트<br/>12/23 v2.0"]
```

| 문서 | 무엇이 있나 | 언제 보나 |
|---|---|---|
| [docs/guide/README.md](docs/guide/README.md) | 일정(12/10 → 12/23), 필수 요소 12개 표, 단계 1~10 목차 | 처음 시작할 때, 오늘 할 단계를 고를 때 |
| [docs/guide/01-run-structure.md](docs/guide/01-run-structure.md) … [10-screens-4-5.md](docs/guide/10-screens-4-5.md) | 단계별 목표 · 그림 · 핵심 코드 · 바꿀 곳 · 스스로 확인 · 흔한 실수 | 그 단계를 할 때 |
| [docs/guide/troubleshooting.md](docs/guide/troubleshooting.md) | 증상 → 원인 → 해결 표 (에뮬레이터 주소, 포트, CORS 등) | 막혔을 때 |
| [docs/guide/submission-checklist.md](docs/guide/submission-checklist.md) | 12/23 제출 체크리스트 + 제출용 README 틀(가이드 4장 목차 7개) | 마무리할 때 |
| [docs/prompts/README.md](docs/prompts/README.md) | AI 프롬프트 쓰는 법, 기획 → 구현 → 검증 → 리뷰 순환, 단계 × 4종 표 | AI 도구를 쓰기 전에 |
| [docs/prompts/step01.md](docs/prompts/step01.md) … [step10.md](docs/prompts/step10.md) | 복사해서 붙여 넣는 1샷 프롬프트 (단계마다 4개) | 그 단계를 AI와 할 때 |
| [docs/learn/README.md](docs/learn/README.md) | 스스로 공부 지도: 주제 12개, 단계별 읽을거리, 논문 모음 | 왜 그렇게 하는지 더 알고 싶을 때 |
| [docs/learn/lectures/README.md](docs/learn/lectures/README.md) | 주차별 강의자료 PDF(주차 · 주제 · 쪽수 · 관련 단계 표), 16주 마지막 강의 [출시 · ASO · 딥링크](docs/learn/lectures/W16-launch-aso-deeplink.md) | 수업 내용을 다시 볼 때, 각 단계의 "강의자료 다시 보기"에서 |
| [docs/goal.md](docs/goal.md) · [menu.md](docs/menu.md) · [progress.md](docs/progress.md) | 기말 계획 · 고른 확장과 뺀 것 · 커밋마다 한 줄 기록 | 첫 커밋부터 매 커밋 |
| [AGENTS.md](AGENTS.md) | 확인 3종 후 커밋, AI 기록 줄, 기록 지우는 명령 금지, 코드 규칙 | AI 코딩 도구에 맡길 때 |
| [docs/CHANGELOG.md](docs/CHANGELOG.md) | 템플릿이 1차~4차로 어떻게 바뀌었나 | 원본 템플릿의 변경을 따라갈 때 |

학습 자료 주제: [Flutter 위젯 기초](docs/learn/flutter-basics.md) · [비동기와 네트워킹](docs/learn/async-networking.md) · [상태 관리](docs/learn/state-management.md) · [폼과 입력 검증](docs/learn/forms-validation.md) · [모션과 접근성](docs/learn/motion-accessibility.md) · [테스트](docs/learn/testing.md) · [REST와 json-server](docs/learn/rest-json-server.md) · [Git과 버전](docs/learn/git-versioning.md) · [AI 협업 코딩](docs/learn/ai-pair-programming.md) · [다크패턴과 윤리](docs/learn/dark-patterns-ethics.md) · [UX 휴리스틱](docs/learn/ux-heuristics.md) · [앱 출시](docs/learn/app-release.md)

---

## 기술 스택과 기본기 원칙

| 영역 | 쓰는 것 | 어디에 |
|---|---|---|
| 앱 | Flutter 3.44 · Dart 3 · Material 3 | `lib/` |
| 상태 | `provider` + `ChangeNotifier` | `lib/viewmodels/` |
| 네트워크 | `http` + `Future` · `async`/`await` | `lib/data/place_repository.dart` |
| 서버 | json-server 0.17.4 (GET · POST · PATCH) | `server/` |
| 테스트 | `flutter_test` 위젯 테스트 + 가짜 Repository | `test/` |
| 배포 | GitHub Actions → GitHub Pages (데모 모드 빌드) | `.github/workflows/pages.yml` |

코드에는 수업에서 배운 기본기만 씁니다. 외부 패키지는 `provider`, `http` 두 개뿐입니다.

1. 3층 구조: 화면은 서버를 모르고 ViewModel에 요청만 합니다. 서버와 통신하는 곳은 Repository 하나뿐이라서 테스트와 데모 모드에서는 Repository만 바꿔 끼웁니다.
2. 상태는 한 곳에서: 화면은 상태를 읽기만 하고, 바꿀 때는 ViewModel 메서드를 부릅니다. 상태가 바뀌면 `notifyListeners()`를 호출합니다.
3. 4상태를 숨기지 않기: 로딩 · 오류 · 빈 · 데이터 상태가 모두 화면에 나타납니다.
4. 움직임은 이유가 있을 때만: 애니메이션은 화면 사이 맥락을 잇는 1개만 두고, `MediaQuery.disableAnimations`(동작 줄이기)가 켜져 있으면 그대로 따릅니다.
5. 확인하고 커밋: `flutter analyze && flutter test && flutter build web`이 통과한 변경만 작게 나눠 커밋합니다. 기록을 지우는 명령(`--force`, `rebase`, `reset --hard`, `--amend`)은 쓰지 않습니다.

---

## 기말 가이드 v2.3과의 관계

이 템플릿에는 기말 가이드 v2.3의 필수 포함 요소(화면 5개 중 3개 이상 동작, Future · async/await, Stateless · Stateful 구분, Form 검증, FutureBuilder 4상태 등)가 이미 돌아가는 예시로 들어 있습니다. 요소 12개 전체와 확인 방법은 [가이드 목차의 필수 요소 표](docs/guide/README.md)에 있습니다. 가이드 v2.3은 "중간고사와 달라지는 점"으로 기말 강조 요소 4가지를 꼽았습니다. 각 요소를 템플릿 어디에서 확인할 수 있는지는 다음과 같습니다.

| 강조 | 템플릿에서 | 가이드 · 공부 |
|---|---|---|
| **① 실제로 도는 앱** | 목록 · 상세 · 폼 3페이지가 json-server에서 읽고(GET) 씀(POST · PATCH → `server/db.json` 변경). 로딩 · 오류 · 빈 · 데이터 4상태 표시. 상세에서 즐겨찾기를 누르면 목록 하트도 같이 바뀜(Provider 공유) | [단계 2](docs/guide/02-model-repository.md) · [단계 3](docs/guide/03-futurebuilder-states.md) · [단계 4](docs/guide/04-provider.md) · [단계 5](docs/guide/05-form-write.md) · [상태 관리](docs/learn/state-management.md) |
| **② 애니메이션** | 목록 → 상세 `Hero` 1개와 "왜 움직이나" 주석, ☰ → 움직임 줄이기(Reduce Motion)를 켜면 애니메이션 없이 바로 전환 | [단계 6](docs/guide/06-animation-motion.md) · [모션과 접근성](docs/learn/motion-accessibility.md) |
| **③ AI 협업** | `AGENTS.md` 규칙, 모든 커밋 마지막 줄 `AI: 도구 / 받아들임 / 고침 / 버림`, 앱 안 AI 제안 카드(미리 준비한 답) | [단계 7](docs/guide/07-ai-collaboration.md) · [프롬프트](docs/prompts/README.md) · [AI 협업 코딩](docs/learn/ai-pair-programming.md) |
| **④ 다크패턴 1개 있는 설계** | ☰ → 다크패턴 예시를 켜면 폼에 "다크패턴 예시"(미리 체크된 선택)와 정직한 버전이 나란히 보임 | [단계 8](docs/guide/08-dark-pattern.md) · [다크패턴과 윤리](docs/learn/dark-patterns-ethics.md) |

최종 제출(12/23, 태그 `v2.0`) 때는 이 README를 [제출용 README 틀](docs/guide/submission-checklist.md)의 목차 7개에 맞춰 내 앱 보고서로 바꿔 씁니다.

---

## 개인정보 주의

- 실명 · 학번 · 연락처를 README, 커밋, `docs/`, `server/db.json`, 스크린샷에 넣지 않습니다. 사용자 리뷰는 "사용자 A"처럼 적습니다.
- API 키 · 비밀번호를 코드나 커밋에 넣지 않습니다. 한 번 푸시한 비밀은 지워도 기록에 남으니, 키를 바꾸세요.
- AI 도구에 프롬프트를 보낼 때도 마찬가지입니다. 리뷰 원문에 든 개인 정보는 지운 뒤 붙여 넣습니다.

## 기여 · 라이선스 · 고지

- 오류나 개선 제안은 이 저장소의 Issues에 남겨 주세요. 수강생은 자기 저장소(템플릿 복사본)에서 작업하고, 이 원본 저장소에 직접 푸시하지 않습니다.
- 별도의 오픈소스 라이선스 파일은 없습니다. GAI3008-01 수강생은 기말 과제를 위해 자유롭게 복사해 고쳐 쓸 수 있고, 그 밖의 용도로 문서를 다시 쓰려면 Issues로 문의해 주세요.
- 주차별 강의자료 PDF는 GAI3008-01 수업에서 쓴 자료를 공개한 것입니다. 강의자료 안의 외부 이미지 · 인용은 원 출처 표기를 그대로 두었습니다.
- 학습 자료의 외부 문서 · 논문 · 영상의 저작권은 각 원저작자에게 있습니다. 이 저장소는 링크와 출처만 소개합니다.
- 앱 안의 "AI 생성 예시"는 AI를 실시간으로 호출하지 않고, 미리 준비한 문구를 보여 줍니다.

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
