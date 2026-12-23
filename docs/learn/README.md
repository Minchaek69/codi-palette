# 스스로 공부 지도 — 학습 자료 모음

가이드([docs/guide](../guide/README.md))에는 무엇을 만들지가 적혀 있고, 이 폴더에는 왜 그렇게 만드는지 스스로 찾아 읽을 자료를 모았습니다. 공식 문서와 공식 영상, 서지를 확인한 논문만 골랐습니다(2026-12 링크 확인).

## 공부하는 법

1. **공식 문서 먼저.** docs.flutter.dev · api.flutter.dev · dart.dev · pub.dev가 1순위입니다. 블로그 글과 AI 답은 버전이 다를 수 있습니다.
2. **바로 실습.** 읽은 예제를 따라 친 뒤 템플릿의 같은 코드(각 주제 문서에 경로를 적어 둠)와 비교합니다. 다른 부분이 보이면 그 부분부터 찾아 읽습니다.
3. **논문은 마지막에, 근거로.** 단계 7(AI 협업) · 8(다크패턴) · 10(사용자 리뷰)의 고찰을 쓸 때 "내 경험이 연구와 같은가 · 다른가"를 한 줄로 비교합니다. 초록과 결론, 그림만 먼저 읽어도 됩니다.
4. **출처 확인하는 법.** 링크가 공식 도메인인지, 글에 날짜 · 버전이 있는지 봅니다. 논문은 DOI(`https://doi.org/...`)나 arXiv 번호로 찾아 제목 · 저자 · 연도가 맞는지 확인합니다. json-server처럼 버전마다 사용법이 다른 도구는 템플릿 버전(0.17.4) 문서를 봅니다.
5. **AI 답을 출처로 쓰지 않기.** AI가 알려 준 내용은 공식 문서나 논문에서 다시 찾아 확인한 뒤 그 원문을 인용합니다. AI가 말한 논문 · 링크는 실제로 없을 수 있습니다. AI 답과 공식 문서가 다르면 공식 문서를 따릅니다(`AGENTS.md` 6절).

```mermaid
flowchart LR
  A["공식 문서 읽기"] --> B["예제 따라 치기"]
  B --> C["템플릿 코드와 비교"]
  C --> D["내 앱에 적용 · 커밋"]
  D --> E["논문으로 고찰 근거 찾기"]
  E --> F["README 보고서에 인용"]
```

## 주제 12개

| 주제 | 한 줄 | 관련 단계 | 링크 |
|---|---|---|---|
| Flutter 기초 | 위젯 · 레이아웃 · Stateless/Stateful · Navigator | 01, 10 | [flutter-basics.md](flutter-basics.md) |
| 비동기와 네트워킹 | Future · async/await · FutureBuilder · http · JSON | 02, 03 | [async-networking.md](async-networking.md) |
| 상태 관리 | provider · ChangeNotifier · 공식 state management 가이드 | 04 | [state-management.md](state-management.md) |
| 폼과 검증 | Form · TextFormField · validator · 오류 문구 | 05 | [forms-validation.md](forms-validation.md) |
| 움직임과 접근성 | Hero · Material motion · 동작 줄이기 · Semantics · WCAG | 06 | [motion-accessibility.md](motion-accessibility.md) |
| 테스트와 빌드 | widget test · finder · 빌드 모드 · 웹 빌드 | 09 | [testing.md](testing.md) |
| REST와 json-server | HTTP 메서드 · 상태 코드 · CORS · json-server 0.17.4 | 02, 05 | [rest-json-server.md](rest-json-server.md) |
| Git과 버전 | 커밋 · trailer · 태그 · semver · Pro Git 한국어판 | 07, 09 | [git-versioning.md](git-versioning.md) |
| AI 협업 코딩 | AI 페어 프로그래밍 연구 10편 — 생산성 · 검토 비용 · 보안 · 초보자 | 07 | [ai-pair-programming.md](ai-pair-programming.md) |
| 다크패턴과 윤리 | 분류 체계 · 대규모 측정 · 모바일 · 한국 규제 | 08 | [dark-patterns-ethics.md](dark-patterns-ethics.md) |
| UX 기초 | Nielsen 휴리스틱 · 사용성 평가 · 사용자 리뷰 · 고객 여정 | 08, 10 | [ux-heuristics.md](ux-heuristics.md) |
| 앱 출시 | 실기기 빌드 · 스토어 심사 · 가상 스토어 페이지 · ASO · 딥링크 | 10 | [app-release.md](app-release.md) |

## 수업 강의자료 다시 보기

1~7주 · 11~14주 · 16주(마지막 강의: 출시 · ASO · 딥링크) 강의자료와 위젯 치트시트, 기말 가이드 v2.3 PDF를 [lectures/](lectures/README.md)에 모으고 주차 · 주제 · 쪽수 · 관련 단계를 표로 정리했습니다. 외부 자료를 읽기 전에 수업 슬라이드부터 다시 펴 보세요. 가이드 각 단계 아래 "강의자료 다시 보기"에서 쪽 번호를 누르면 관련 주차 PDF의 그 쪽이 열립니다.

## 단계별로 읽을 자료

단계마다 하나만 읽는다면 굵은 글씨로 표시한 자료를 읽으세요.

- 단계 1. 실행과 3층 구조 ([가이드](../guide/01-run-structure.md)): **[Building user interfaces with Flutter](https://docs.flutter.dev/ui)**, [Adding interactivity](https://docs.flutter.dev/ui/interactivity), [Guide to app architecture](https://docs.flutter.dev/app-architecture/guide) → [flutter-basics](flutter-basics.md)
- 단계 2. 모델과 Repository (GET) ([가이드](../guide/02-model-repository.md)): **[Fetch data from the internet](https://docs.flutter.dev/cookbook/networking/fetch-data)**, [async/await](https://dart.dev/libraries/async/async-await), [json-server v0.17.4](https://github.com/typicode/json-server/tree/v0.17.4) → [async-networking](async-networking.md), [rest-json-server](rest-json-server.md)
- 단계 3. FutureBuilder 4상태 ([가이드](../guide/03-futurebuilder-states.md)): **[FutureBuilder class](https://api.flutter.dev/flutter/widgets/FutureBuilder-class.html)**, [AsyncSnapshot class](https://api.flutter.dev/flutter/widgets/AsyncSnapshot-class.html), [FutureBuilder 영상](https://www.youtube.com/watch?v=ek8ZPdWj4Qo) → [async-networking](async-networking.md)
- 단계 4. Provider로 상태 공유 ([가이드](../guide/04-provider.md)): **[Simple app state management](https://docs.flutter.dev/data-and-backend/state-mgmt/simple)**, [ephemeral vs app state](https://docs.flutter.dev/data-and-backend/state-mgmt/ephemeral-vs-app), [provider](https://pub.dev/packages/provider) → [state-management](state-management.md)
- 단계 5. 폼 검증과 쓰기 (POST · PATCH) ([가이드](../guide/05-form-write.md)): **[Build a form with validation](https://docs.flutter.dev/cookbook/forms/validation)**, [Send data](https://docs.flutter.dev/cookbook/networking/send-data), [HTTP 요청 메서드](https://developer.mozilla.org/ko/docs/Web/HTTP/Reference/Methods) → [forms-validation](forms-validation.md), [rest-json-server](rest-json-server.md)
- 단계 6. 화면 전환 애니메이션 + 동작 줄이기 ([가이드](../guide/06-animation-motion.md)): **[Hero animations](https://docs.flutter.dev/ui/animations/hero-animations)**, [MediaQuery.disableAnimationsOf](https://api.flutter.dev/flutter/widgets/MediaQuery/disableAnimationsOf.html), [WCAG SC 2.3.3](https://www.w3.org/WAI/WCAG22/Understanding/animation-from-interactions.html) → [motion-accessibility](motion-accessibility.md)
- 단계 7. AI 협업 기록 ([가이드](../guide/07-ai-collaboration.md)): **[Prather 외 2023](https://doi.org/10.1145/3617367)**, [Barke 외 2023](https://arxiv.org/abs/2206.15000), [git-interpret-trailers](https://git-scm.com/docs/git-interpret-trailers) → [ai-pair-programming](ai-pair-programming.md), [git-versioning](git-versioning.md)
- 단계 8. 다크패턴 1개 설계 ([가이드](../guide/08-dark-pattern.md)): **[Deceptive Patterns 유형 목록](https://www.deceptive.design/types)**, [Gray 외 2018](https://doi.org/10.1145/3173574.3174108), [공정위 가이드라인](https://eiec.kdi.re.kr/policy/materialView.do?num=287835), [10 Usability Heuristics](https://www.nngroup.com/articles/ten-usability-heuristics/) → [dark-patterns-ethics](dark-patterns-ethics.md), [ux-heuristics](ux-heuristics.md)
- 단계 9. 테스트 · 빌드 · 태그 ([가이드](../guide/09-test-build-tag.md)): **[An introduction to widget testing](https://docs.flutter.dev/cookbook/testing/widget/introduction)**, [Pro Git 2.6 태그](https://git-scm.com/book/ko/v2/Git%EC%9D%98-%EA%B8%B0%EC%B4%88-%ED%83%9C%EA%B7%B8), [유의적 버전](https://semver.org/lang/ko/) → [testing](testing.md), [git-versioning](git-versioning.md)
- 단계 10. 화면 4 · 5 확장 ([가이드](../guide/10-screens-4-5.md)): **[Thinking Aloud](https://www.nngroup.com/articles/thinking-aloud-the-1-usability-tool/)**, [How to Conduct a Heuristic Evaluation](https://www.nngroup.com/articles/how-to-conduct-a-heuristic-evaluation/), [Creating your product page](https://developer.apple.com/app-store/product-page/) → [ux-heuristics](ux-heuristics.md), [app-release](app-release.md)

## 논문 모음 (19편)

모두 Crossref(DOI) 또는 arXiv API로 제목 · 저자 · 연도를 확인했습니다. ACM · IEEE DOI는 자동 검사에서 봇 차단(403)이 나지만 브라우저로는 열립니다. 전문이 막히면 arXiv 판을 보세요.

| 저자 | 연도 | 제목 | 학회 · 저널 | 링크 | 주제 |
|---|---|---|---|---|---|
| Nielsen, Molich | 1990 | Heuristic evaluation of user interfaces | CHI '90 | [DOI](https://doi.org/10.1145/97243.97281) | [UX](ux-heuristics.md) |
| Nielsen, Landauer | 1993 | A mathematical model of the finding of usability problems | INTERCHI '93 | [DOI](https://doi.org/10.1145/169059.169166) | [UX](ux-heuristics.md) |
| Nielsen | 1994 | Enhancing the explanatory power of usability heuristics | CHI '94 | [DOI](https://doi.org/10.1145/191666.191729) | [UX](ux-heuristics.md) |
| Gray, Kou, Battles, Hoggatt, Toombs | 2018 | The Dark (Patterns) Side of UX Design | CHI 2018 | [DOI](https://doi.org/10.1145/3173574.3174108) | [다크패턴](dark-patterns-ethics.md) |
| Mathur, Acar, Friedman, Lucherini, Mayer, Chetty, Narayanan | 2019 | Dark Patterns at Scale: Findings from a Crawl of 11K Shopping Websites | PACM HCI (CSCW) | [DOI](https://doi.org/10.1145/3359183) · [arXiv](https://arxiv.org/abs/1907.07032) | [다크패턴](dark-patterns-ethics.md) |
| Di Geronimo, Braz, Fregnan, Palomba, Bacchelli | 2020 | UI Dark Patterns and Where to Find Them: A Study on Mobile Applications and User Perception | CHI 2020 | [DOI](https://doi.org/10.1145/3313831.3376600) | [다크패턴](dark-patterns-ethics.md) |
| Bongard-Blanchy, Rossi, Rivas, Doublet, Koenig, Lenzini | 2021 | "I am Definitely Manipulated, Even When I am Aware of it. It's Ridiculous!" — Dark Patterns from the End-User Perspective | DIS 2021 | [DOI](https://doi.org/10.1145/3461778.3462086) | [다크패턴](dark-patterns-ethics.md) |
| Luguri, Strahilevitz | 2021 | Shining a Light on Dark Patterns | Journal of Legal Analysis | [DOI](https://doi.org/10.1093/jla/laaa006) | [다크패턴](dark-patterns-ethics.md) |
| Gray, Santos, Bielova, Mildner | 2024 | An Ontology of Dark Patterns Knowledge: Foundations, Definitions, and a Pathway for Shared Knowledge-Building | CHI 2024 | [DOI](https://doi.org/10.1145/3613904.3642436) | [다크패턴](dark-patterns-ethics.md) |
| Vaithilingam, Zhang, Glassman | 2022 | Expectation vs. Experience: Evaluating the Usability of Code Generation Tools Powered by Large Language Models | CHI EA 2022 | [DOI](https://doi.org/10.1145/3491101.3519665) | [AI 협업](ai-pair-programming.md) |
| Ziegler, Kalliamvakou, Li, Rice, Rifkin, Simister, Sittampalam, Aftandilian | 2022 | Productivity Assessment of Neural Code Completion | MAPS 2022 | [DOI](https://doi.org/10.1145/3520312.3534864) · [arXiv](https://arxiv.org/abs/2205.06537) | [AI 협업](ai-pair-programming.md) |
| Pearce, Ahmad, Tan, Dolan-Gavitt, Karri | 2022 | Asleep at the Keyboard? Assessing the Security of GitHub Copilot's Code Contributions | IEEE S&P 2022 | [DOI](https://doi.org/10.1109/SP46214.2022.9833571) · [arXiv](https://arxiv.org/abs/2108.09293) | [AI 협업](ai-pair-programming.md) |
| Barke, James, Polikarpova | 2023 | Grounded Copilot: How Programmers Interact with Code-Generating Models | PACMPL (OOPSLA) | [DOI](https://doi.org/10.1145/3586030) · [arXiv](https://arxiv.org/abs/2206.15000) | [AI 협업](ai-pair-programming.md) |
| Peng, Kalliamvakou, Cihon, Demirer | 2023 | The Impact of AI on Developer Productivity: Evidence from GitHub Copilot | arXiv 사전 공개 | [arXiv](https://arxiv.org/abs/2302.06590) | [AI 협업](ai-pair-programming.md) |
| Perry, Srivastava, Kumar, Boneh | 2023 | Do Users Write More Insecure Code with AI Assistants? | ACM CCS 2023 | [DOI](https://doi.org/10.1145/3576915.3623157) · [arXiv](https://arxiv.org/abs/2211.03622) | [AI 협업](ai-pair-programming.md) |
| Prather, Reeves, Denny, Becker, Leinonen, Luxton-Reilly, Powell, Finnie-Ansley, Santos | 2023 | "It's Weird That it Knows What I Want": Usability and Interactions with Copilot for Novice Programmers | ACM TOCHI | [DOI](https://doi.org/10.1145/3617367) | [AI 협업](ai-pair-programming.md) |
| Kazemitabaar, Chow, Ma, Ericson, Weintrop, Grossman | 2023 | Studying the effect of AI Code Generators on Supporting Novice Learners in Introductory Programming | CHI 2023 | [DOI](https://doi.org/10.1145/3544548.3580919) | [AI 협업](ai-pair-programming.md) |
| Mozannar, Bansal, Fourney, Horvitz | 2024 | Reading Between the Lines: Modeling User Behavior and Costs in AI-Assisted Programming | CHI 2024 | [DOI](https://doi.org/10.1145/3613904.3641936) · [arXiv](https://arxiv.org/abs/2210.14306) | [AI 협업](ai-pair-programming.md) |
| Denny 외 | 2024 | Computing Education in the Era of Generative AI | Communications of the ACM | [DOI](https://doi.org/10.1145/3624720) · [arXiv](https://arxiv.org/abs/2306.02608) | [AI 협업](ai-pair-programming.md) |

논문이 아닌 공식 보고서 · 규제 자료로는 [OECD Dark commercial patterns (2022)](https://doi.org/10.1787/44f5e846-en)와 [공정위 다크패턴 가이드라인 (2026)](https://eiec.kdi.re.kr/policy/materialView.do?num=287835)이 있습니다. 두 자료는 [dark-patterns-ethics](dark-patterns-ethics.md)에서 다룹니다.

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
