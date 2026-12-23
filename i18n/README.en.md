<div align="center">

# GAI3008 Final Project Flutter Starter Template

[한국어](../README.md) · **English** · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (BR)](README.pt-BR.md) · [Русский](README.ru.md) · [Italiano](README.it.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md) · [Polski](README.pl.md) · [Nederlands](README.nl.md) · [Українська](README.uk.md) · [Bahasa Melayu](README.ms.md)

Copy it with **Use this template**, then turn the example app "Gachigaja" (같이가자, meaning "Let's go together") into your own app while you fill in the required elements for the GAI3008 final. The three screens (list · detail · form) read and write data through json-server.

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://docs.flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Demo](https://img.shields.io/badge/demo-GitHub%20Pages-2ea44f?logo=github)](https://hongsw.github.io/gai3008-final-starter/)
[![Deploy demo site](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml/badge.svg)](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml)
[![Use this template](https://img.shields.io/badge/Use%20this%20template-238636?logo=github&logoColor=white)](https://github.com/hongsw/gai3008-final-starter/generate)

[Demo](https://hongsw.github.io/gai3008-final-starter/) · [Final Project Guide](https://hongsw.github.io/gai3008-final-starter/guide/) · [5-Minute Start](#5-minute-start) · [Guide](../docs/guide/README.md) · [Prompts](../docs/prompts/README.md) · [Learning Resources](../docs/learn/README.md) · [Lecture Slides](../docs/learn/lectures/README.md) (docs in Korean)

<img src="../docs/screenshots/hero.png" alt="Three screens: list · detail · add form" width="860">

</div>

"Gachigaja" is an example app for collecting places you'd like to visit together. In the repository you create from the template, you gradually replace this app with your midterm app and fill in the required elements for the final one by one. This README describes how the repository is organized and where the docs live; the step-by-step walkthrough is in [docs/guide/](../docs/guide/README.md) (docs in Korean).

Contents: [Features](#features) · [Screen Gallery](#screen-gallery) · [5-Minute Start](#5-minute-start) · [Documentation Map](#documentation-map) · [Tech Stack](#tech-stack-and-fundamentals) · [Final Guide v2.3](#relation-to-the-final-project-guide-v23) · [Privacy](#mind-your-personal-data)

---

## Features

| Screen | Fundamentals it shows |
|---|---|
| List | `FutureBuilder` four states (loading · error · empty · data), json-server GET |
| Detail | Favorites shared through Provider, `Hero` transition, AI suggestion card (pre-written answer) |
| Add · edit form | `Form` validation, POST · PATCH, dark-pattern example compared with the honest version |
| Screens 4 · 5 | Empty placeholders to swap for your own app's screens (`todo_screen.dart`) |

The [demo site](https://hongsw.github.io/gai3008-final-starter/) runs without a server on an in-memory list (`DEMO=true`), so refreshing the page resets it to the initial data. From the ☰ menu you can toggle the four states, the dark-pattern example, and Reduce Motion yourself.

## Screen Gallery

These are the four FutureBuilder states. The user can always tell what the app is doing right now.

<table>
  <tr>
    <td align="center" width="25%"><img src="../docs/screenshots/08_state_loading.png" alt="Loading" width="180"><br><sub>Loading</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/06_state_error.png" alt="Error" width="180"><br><sub>Error · Retry</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/07_state_empty.png" alt="Empty list" width="180"><br><sub>Empty list</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/01_list_data.png" alt="Data" width="180"><br><sub>Data</sub></td>
  </tr>
</table>

<details>
<summary><b>Show 6 more screens: writing, shared state, dark pattern</b></summary>
<br>

<table>
  <tr>
    <td align="center" width="33%"><img src="../docs/screenshots/03_form_validation.png" alt="Form validation" width="220"><br><sub>Form validation: empty fields can't be saved</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05_list_after_post.png" alt="List after POST" width="220"><br><sub>Added to the list after POST</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05b_detail_after_patch.png" alt="Detail after PATCH" width="220"><br><sub>Detail updated after PATCH</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="../docs/screenshots/02_detail_favorite_ai.png" alt="Detail with favorite and AI card" width="220"><br><sub>Detail: favorite and AI example card</sub></td>
    <td align="center"><img src="../docs/screenshots/02b_list_shared_favorite.png" alt="Favorite shared to the list" width="220"><br><sub>Shared via Provider: hearts and count in the list</sub></td>
    <td align="center"><img src="../docs/screenshots/04_form_darkpattern.png" alt="Dark pattern comparison" width="220"><br><sub>Dark-pattern example and honest version</sub></td>
  </tr>
</table>

</details>

---

## 5-Minute Start

You need: Flutter 3.44 or later, Node.js 18 or later.

1. Copy to your own repository: at the top of GitHub, click **Use this template** → Create a new repository, then `git clone` it.
2. Start the server (terminal A): run `cd server && npm i && npm run mock`, and the data shows up at http://localhost:3000/places .
3. Run the app (terminal B): run `flutter pub get && flutter run -d chrome`. It also runs on macOS, the Android emulator, and physical devices.
4. The three checks: commit once `flutter analyze && flutter test && flutter build web` all pass.
5. First commit: fill in [docs/goal.md](../docs/goal.md), and write `AI: 도구 / 받아들임 / 고침 / 버림` (tool / accepted / changed / rejected) on the last line of the commit message.

| Run target | Server address | How to change it |
|---|---|---|
| Chrome · macOS · iOS Simulator | `http://localhost:3000` | Default |
| Android emulator | `http://10.0.2.2:3000` | Default (automatic) |
| Physical device (same Wi-Fi) | `http://<PC IP>:3000` | `--dart-define=API_BASE=http://192.168.0.10:3000` |
| No server (demo mode) | None | `--dart-define=DEMO=true` |

If you get stuck, start with [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md). After that, go to [guide step 1](../docs/guide/01-run-structure.md).

---

## What's Inside

<details>
<summary><b>Expand the folder structure</b></summary>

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
│   │   └── lectures/         ← 주차별 강의자료 PDF (1~7주 · 11~14주 + 기말 가이드 v2.3)
│   ├── goal.md · menu.md · progress.md   ← 내가 채우는 양식 3종
│   ├── CHANGELOG.md          ← 템플릿이 바뀐 기록
│   └── screenshots/          ← 템플릿 실행 화면 11장 + hero.png
└── .github/workflows/pages.yml  ← 데모 사이트 배포 (원본 저장소에서만 동작)
```

</details>

(The comments in the tree are in Korean.) `lib/` is split into three layers: screen → ViewModel → Repository. `server/` holds json-server, and `docs/` holds the guide, prompts, learning resources, and forms.

---

## Documentation Map

All documents below are written in Korean. Your browser's translate feature can help.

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

(The labels in the diagram are in Korean.)

| Document | What's in it | When to read it |
|---|---|---|
| [docs/guide/README.md](../docs/guide/README.md) | Schedule (12/10 → 12/23), table of the 12 required elements, contents of steps 1–10 | When you first start, and when picking today's step |
| [docs/guide/01-run-structure.md](../docs/guide/01-run-structure.md) … [10-screens-4-5.md](../docs/guide/10-screens-4-5.md) | Per step: goal · diagram · key code · what to change · self-check · common mistakes | While working on that step |
| [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) | Symptom → cause → fix table (emulator address, ports, CORS, etc.) | When you're stuck |
| [docs/guide/submission-checklist.md](../docs/guide/submission-checklist.md) | 12/23 submission checklist + README template for submission (the 7 headings from chapter 4 of the guide) | When wrapping up |
| [docs/prompts/README.md](../docs/prompts/README.md) | How to write AI prompts, the plan → implement → verify → review cycle, a step × 4 types table | Before using AI tools |
| [docs/prompts/step01.md](../docs/prompts/step01.md) … [step10.md](../docs/prompts/step10.md) | Copy-and-paste one-shot prompts (4 per step) | When doing that step with AI |
| [docs/learn/README.md](../docs/learn/README.md) | Self-study map: 12 topics, readings per step, a collection of papers | When you want to know why things are done this way |
| [docs/learn/lectures/README.md](../docs/learn/lectures/README.md) | Weekly lecture slides as PDF (table of week · topic · page count · related step) | When reviewing class material, or from each step's "Review the lecture slides" |
| [docs/goal.md](../docs/goal.md) · [menu.md](../docs/menu.md) · [progress.md](../docs/progress.md) | Final plan · extensions you picked and left out · a one-line log per commit | From the first commit, on every commit |
| [AGENTS.md](../AGENTS.md) | Commit after the three checks, the AI log line, no history-rewriting commands, code rules | When handing work to AI coding tools |
| [docs/CHANGELOG.md](../docs/CHANGELOG.md) | How the template changed across revisions 1 to 4 | When following changes to the original template |

Learning resource topics: [Flutter Widget Basics](../docs/learn/flutter-basics.md) · [Async and Networking](../docs/learn/async-networking.md) · [State Management](../docs/learn/state-management.md) · [Forms and Input Validation](../docs/learn/forms-validation.md) · [Motion and Accessibility](../docs/learn/motion-accessibility.md) · [Testing](../docs/learn/testing.md) · [REST and json-server](../docs/learn/rest-json-server.md) · [Git and Versioning](../docs/learn/git-versioning.md) · [AI Pair Programming](../docs/learn/ai-pair-programming.md) · [Dark Patterns and Ethics](../docs/learn/dark-patterns-ethics.md) · [UX Heuristics](../docs/learn/ux-heuristics.md) · [Releasing an App](../docs/learn/app-release.md)

---

## Tech Stack and Fundamentals

| Area | What it uses | Where |
|---|---|---|
| App | Flutter 3.44 · Dart 3 · Material 3 | `lib/` |
| State | `provider` + `ChangeNotifier` | `lib/viewmodels/` |
| Network | `http` + `Future` · `async`/`await` | `lib/data/place_repository.dart` |
| Server | json-server 0.17.4 (GET · POST · PATCH) | `server/` |
| Testing | `flutter_test` widget tests + fake Repository | `test/` |
| Deployment | GitHub Actions → GitHub Pages (demo-mode build) | `.github/workflows/pages.yml` |

The code uses only the fundamentals covered in class. There are just two external packages: `provider` and `http`.

1. Three-layer structure: screens know nothing about the server and only send requests to the ViewModel. The Repository is the only place that talks to the server, so tests and demo mode simply swap in a different Repository.
2. State lives in one place: screens only read state, and call ViewModel methods to change it. When state changes, `notifyListeners()` is called.
3. Don't hide the four states: loading · error · empty · data all appear on screen.
4. Motion only when there's a reason: keep a single animation that carries context between screens, and follow `MediaQuery.disableAnimations` (Reduce Motion) when it's on.
5. Check, then commit: commit only changes that pass `flutter analyze && flutter test && flutter build web`, in small pieces. Don't use history-rewriting commands (`--force`, `rebase`, `reset --hard`, `--amend`).

---

## Relation to the Final Project Guide v2.3

This template already contains working examples of the required elements from Final Project Guide v2.3 (at least 3 of 5 screens working, Future · async/await, the Stateless vs. Stateful distinction, Form validation, the four FutureBuilder states, and more). The full list of 12 elements and how to check each one is in [the required-elements table in the guide's contents](../docs/guide/README.md). Under "What's different from the midterm," Guide v2.3 names the four emphases of the final. Here is where you can find each one in the template.

| Emphasis | In the template | Guide · study |
|---|---|---|
| **① An app that actually runs** | The three pages (list · detail · form) read (GET) and write (POST · PATCH → changes `server/db.json`) through json-server. Shows the four states: loading · error · empty · data. Tapping favorite on the detail page also updates the heart in the list (shared via Provider) | [Step 2](../docs/guide/02-model-repository.md) · [Step 3](../docs/guide/03-futurebuilder-states.md) · [Step 4](../docs/guide/04-provider.md) · [Step 5](../docs/guide/05-form-write.md) · [State Management](../docs/learn/state-management.md) |
| **② Animation** | One `Hero` from list → detail with a "why does it move" comment; turn on ☰ → Reduce Motion and screens switch instantly without animation | [Step 6](../docs/guide/06-animation-motion.md) · [Motion and Accessibility](../docs/learn/motion-accessibility.md) |
| **③ AI collaboration** | `AGENTS.md` rules, `AI: 도구 / 받아들임 / 고침 / 버림` (tool / accepted / changed / rejected) on the last line of every commit, an in-app AI suggestion card (pre-written answer) | [Step 7](../docs/guide/07-ai-collaboration.md) · [Prompts](../docs/prompts/README.md) · [AI Pair Programming](../docs/learn/ai-pair-programming.md) |
| **④ A design that includes one dark pattern** | Turn on ☰ → dark-pattern example and the form shows the "dark-pattern example" (pre-checked option) side by side with the honest version | [Step 8](../docs/guide/08-dark-pattern.md) · [Dark Patterns and Ethics](../docs/learn/dark-patterns-ethics.md) |

For the final submission (12/23, tag `v2.0`), rewrite this README as a report on your app, following the 7 headings in the [README template for submission](../docs/guide/submission-checklist.md).

---

## Mind Your Personal Data

- Don't put real names · student IDs · contact info in the README, commits, `docs/`, `server/db.json`, or screenshots. Refer to user reviewers as "User A".
- Don't put API keys or passwords in code or commits. A secret you've pushed once stays in the history even after you delete it, so rotate the key.
- The same applies to prompts you send to AI tools. Remove personal information from the original review text before pasting it in.

## Contributing · License · Notices

- Please report bugs or suggestions in this repository's Issues. Enrolled students work in their own repository (a copy of the template) and don't push directly to this original repository.
- There is no separate open-source license file. GAI3008-01 students may freely copy and modify it for the final project; to reuse the documents for any other purpose, please ask through Issues.
- The weekly lecture slide PDFs are the materials used in the GAI3008-01 class, made public. Attributions for external images and quotations inside the slides are kept as they were.
- Copyright of the external documents, papers, and videos in the learning resources belongs to their original authors. This repository only introduces links and sources.
- The "AI-generated examples" in the app don't call an AI in real time; they show pre-written text.

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
(ⓒ 2026 Baryon Labs · Yonsei University GAI3008-01 course material)
