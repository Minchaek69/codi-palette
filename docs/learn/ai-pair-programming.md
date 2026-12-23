# AI 협업 코딩 — 연구로 보는 AI 페어 프로그래밍

**이 주제가 템플릿 어디에 쓰이나.** 이 과제는 AI를 써도 되지만 **무엇을 받아들이고 · 고치고 · 버렸는지** 기록해야 합니다. 규칙은 루트의 `AGENTS.md`(AI 도구에게 주는 작업 규칙, 커밋 마지막 줄 `AI: 도구 / 받아들임 / 고침 / 버림`)에 있고, 앱 안 AI 기능 자리는 `lib/widgets/ai_suggestion_card.dart`(미리 준비한 답 + 'AI 생성물' 표시)입니다. [단계 7. AI 협업 기록](../guide/07-ai-collaboration.md)의 바탕입니다. 아래 논문들은 "AI가 빠르게 해 주지만, 사람이 확인하지 않으면 틀리거나 안전하지 않은 코드가 남는다"는 점을 서로 다른 방법으로 보여 줍니다 — 기록이 왜 필요한지의 근거로 읽으세요.

| 자료 | 출처(기관·저자·연도) | 왜 읽나(한 줄) | 난이도 | 가이드 단계 |
|---|---|---|---|---|
| [Get started developing with AI](https://docs.flutter.dev/ai/get-started) | Flutter 공식 문서(Google) | Flutter 팀이 안내하는 AI 도구 사용법과 규칙 파일 | 입문 | [07](../guide/07-ai-collaboration.md) |
| [AGENTS.md](https://agents.md/) | agents.md(오픈 형식 소개 사이트) | 템플릿의 `AGENTS.md`가 따르는 공개 형식 | 입문 | [07](../guide/07-ai-collaboration.md) |
| [Expectation vs. Experience: Evaluating the Usability of Code Generation Tools Powered by Large Language Models](https://doi.org/10.1145/3491101.3519665) | Vaithilingam, Zhang, Glassman, CHI EA 2022 | Copilot 사용자 연구 — 선호는 높았지만 생성 코드를 이해 · 디버깅하는 데 애를 먹었다 | 입문 | [07](../guide/07-ai-collaboration.md) |
| [Grounded Copilot: How Programmers Interact with Code-Generating Models](https://doi.org/10.1145/3586030) ([arXiv](https://arxiv.org/abs/2206.15000)) | Barke, James, Polikarpova, PACMPL(OOPSLA) 2023 | 아는 일을 빨리 하는 '가속' 모드와 모르는 길을 찾는 '탐색' 모드 구분 | 중급 | [07](../guide/07-ai-collaboration.md) |
| [The Impact of AI on Developer Productivity: Evidence from GitHub Copilot](https://arxiv.org/abs/2302.06590) | Peng, Kalliamvakou, Cihon, Demirer, arXiv 2023 | 통제 실험 — Copilot 집단이 같은 과제를 약 56% 빨리 끝냄 | 입문 | [07](../guide/07-ai-collaboration.md) |
| [Productivity Assessment of Neural Code Completion](https://doi.org/10.1145/3520312.3534864) ([arXiv](https://arxiv.org/abs/2205.06537)) | Ziegler 외, MAPS 2022 | '제안 수락률'이 체감 생산성과 가장 잘 맞는다는 분석 | 중급 | [07](../guide/07-ai-collaboration.md) |
| [Reading Between the Lines: Modeling User Behavior and Costs in AI-Assisted Programming](https://doi.org/10.1145/3613904.3641936) ([arXiv](https://arxiv.org/abs/2210.14306)) | Mozannar, Bansal, Fourney, Horvitz, CHI 2024 | AI 제안을 '검토하는 시간'이 실제로 얼마나 큰지 측정 | 중급 | [07](../guide/07-ai-collaboration.md) |
| [Asleep at the Keyboard? Assessing the Security of GitHub Copilot's Code Contributions](https://doi.org/10.1109/SP46214.2022.9833571) ([arXiv](https://arxiv.org/abs/2108.09293)) | Pearce, Ahmad, Tan, Dolan-Gavitt, Karri, IEEE S&P 2022 | 보안 관련 시나리오에서 생성 코드의 약 40%가 취약 | 중급 | [07](../guide/07-ai-collaboration.md) |
| [Do Users Write More Insecure Code with AI Assistants?](https://doi.org/10.1145/3576915.3623157) ([arXiv](https://arxiv.org/abs/2211.03622)) | Perry, Srivastava, Kumar, Boneh, ACM CCS 2023 | AI 도움을 받은 참가자가 덜 안전한 코드를 쓰고도 더 안전하다고 믿음 | 중급 | [07](../guide/07-ai-collaboration.md) |
| ["It's Weird That it Knows What I Want": Usability and Interactions with Copilot for Novice Programmers](https://doi.org/10.1145/3617367) | Prather 외, ACM TOCHI 2023 | 초보자가 Copilot과 일할 때 생기는 패턴 — 수업 상황과 가장 가깝다 | 입문 | [07](../guide/07-ai-collaboration.md) |
| [Studying the effect of AI Code Generators on Supporting Novice Learners in Introductory Programming](https://doi.org/10.1145/3544548.3580919) | Kazemitabaar 외, CHI 2023 | 초보 학습자에게 AI 코드 생성기가 학습에 준 영향 실험 | 중급 | [07](../guide/07-ai-collaboration.md) |
| [Computing Education in the Era of Generative AI](https://doi.org/10.1145/3624720) ([arXiv](https://arxiv.org/abs/2306.02608)) | Denny 외, Communications of the ACM 2024 | 생성형 AI 시대 프로그래밍 교육의 기회와 위험을 짧게 정리 | 입문 | [07](../guide/07-ai-collaboration.md) |

> DOI 링크(dl.acm.org, ieeexplore)는 학교 밖에서 초록만 보일 수 있습니다. 괄호의 arXiv 링크는 누구나 전문을 볼 수 있는 사전 공개본입니다(최종 출판본과 세부가 다를 수 있음).

## 먼저 읽을 3개

1. [Prather 외 2023](https://doi.org/10.1145/3617367) — 초보자 관점, 내 경험과 비교하며 읽기
2. [Barke 외 2023 (arXiv)](https://arxiv.org/abs/2206.15000) — '가속'과 '탐색'으로 내 AI 기록 줄을 분류해 보기
3. [Perry 외 2023 (arXiv)](https://arxiv.org/abs/2211.03622) — "고침" 칸을 왜 성실히 써야 하는지

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
