# 다크패턴과 윤리 — 기만적 디자인을 알아보고, 정직한 버전과 비교하기

**이 주제가 템플릿 어디에 쓰이나.** 과제는 내 앱에 다크패턴을 **딱 1개** 일부러 설계하고, 정직한 버전과 나란히 비교해 설명하는 것입니다. 템플릿 예시는 `lib/widgets/dark_pattern_demo.dart`의 **미리 체크된 선택(Preselection)** — 사용자가 고르지 않았는데 동의한 상태로 시작합니다(값은 저장 · 전송하지 않음, 기본은 꺼짐, ☰ 메뉴 `lib/widgets/app_drawer.dart`에서 켬). [단계 8. 다크패턴 1개 설계](../guide/08-dark-pattern.md)의 바탕입니다. 유형 이름은 아래 분류(Brignull, Gray 외, Mathur 외)에서 골라 근거로 인용하세요.

| 자료 | 출처(기관·저자·연도) | 왜 읽나(한 줄) | 난이도 | 가이드 단계 |
|---|---|---|---|---|
| [Deceptive Patterns](https://www.deceptive.design/) · [유형 목록](https://www.deceptive.design/types) | deceptive.design, Harry Brignull(용어 '다크패턴'을 처음 쓴 사람) | 유형별 정의와 실제 사례 모음 — 유형 이름 고를 때 | 입문 | [08](../guide/08-dark-pattern.md) |
| [Preselection](https://www.deceptive.design/types/preselection) | deceptive.design, Harry Brignull | 템플릿 예시 유형의 정의와 사례 | 입문 | [08](../guide/08-dark-pattern.md) |
| [Deceptive Patterns in UX: How to Recognize and Avoid Them](https://www.nngroup.com/articles/deceptive-patterns/) | Nielsen Norman Group | UX 실무 관점의 짧은 정리 | 입문 | [08](../guide/08-dark-pattern.md) |
| [The Dark (Patterns) Side of UX Design](https://doi.org/10.1145/3173574.3174108) | Gray, Kou, Battles, Hoggatt, Toombs, CHI 2018 | 잔소리 · 방해 · 몰래 하기 · 인터페이스 간섭 · 강요 5전략 분류 | 중급 | [08](../guide/08-dark-pattern.md) |
| [Dark Patterns at Scale: Findings from a Crawl of 11K Shopping Websites](https://doi.org/10.1145/3359183) ([arXiv](https://arxiv.org/abs/1907.07032)) | Mathur, Acar, Friedman, Lucherini, Mayer, Chetty, Narayanan, PACM HCI(CSCW) 2019 | 쇼핑몰 약 1.1만 곳을 자동 수집해 다크패턴이 얼마나 흔한지 측정 | 중급 | [08](../guide/08-dark-pattern.md) |
| [UI Dark Patterns and Where to Find Them: A Study on Mobile Applications and User Perception](https://doi.org/10.1145/3313831.3376600) | Di Geronimo, Braz, Fregnan, Palomba, Bacchelli, CHI 2020 | **모바일 앱** 240개 분석 — 대부분에 다크패턴이 있고 사용자는 잘 알아채지 못함 | 중급 | [08](../guide/08-dark-pattern.md) |
| ["I am Definitely Manipulated, Even When I am Aware of it. It's Ridiculous!" — Dark Patterns from the End-User Perspective](https://doi.org/10.1145/3461778.3462086) | Bongard-Blanchy 외, DIS 2021 | 알아도 당한다 — 사용자 리뷰에서 무엇을 물을지 힌트 | 중급 | [08](../guide/08-dark-pattern.md) |
| [Shining a Light on Dark Patterns](https://doi.org/10.1093/jla/laaa006) | Luguri, Strahilevitz, Journal of Legal Analysis 2021 | 실험으로 본 효과 — 약한 다크패턴만으로도 가입률이 크게 오름 | 중급 | [08](../guide/08-dark-pattern.md) |
| [An Ontology of Dark Patterns Knowledge](https://doi.org/10.1145/3613904.3642436) | Gray, Santos, Bielova, Mildner, CHI 2024 | 여러 분류 체계를 하나로 묶은 최신 정리 — 용어 근거 | 중급 | [08](../guide/08-dark-pattern.md) |
| [공정위, 「다크패턴 방지를 위한 온라인 인터페이스 운영 가이드라인」 배포](https://eiec.kdi.re.kr/policy/materialView.do?num=287835) | 공정거래위원회(KDI 경제교육·정보센터 게재), 2026 | 한국 규제 기준 — 13개 유형별 금지 · 권고 예시(한국어) | 입문 | [08](../guide/08-dark-pattern.md) |
| [전자상거래 등에서의 소비자보호에 관한 법률](https://www.law.go.kr/%EB%B2%95%EB%A0%B9/%EC%A0%84%EC%9E%90%EC%83%81%EA%B1%B0%EB%9E%98%EB%93%B1%EC%97%90%EC%84%9C%EC%9D%98%EC%86%8C%EB%B9%84%EC%9E%90%EB%B3%B4%ED%98%B8%EC%97%90%EA%B4%80%ED%95%9C%EB%B2%95%EB%A5%A0) | 국가법령정보센터(법제처) | 다크패턴 규제 조항이 들어 있는 법 원문 | 중급 | [08](../guide/08-dark-pattern.md) |
| [Dark commercial patterns](https://doi.org/10.1787/44f5e846-en) | OECD, 2022 | 각국 규제 흐름을 정리한 국제기구 보고서 | 중급 | [08](../guide/08-dark-pattern.md) |

> ACM · OECD의 DOI 링크는 자동 검사에서 봇 차단(403)이 나지만 브라우저로는 열립니다. 학교 밖에서 전문이 막히면 괄호의 arXiv 판을 보세요.

## 먼저 읽을 3개

1. [Deceptive Patterns 유형 목록](https://www.deceptive.design/types) — 내 다크패턴 유형 이름 고르기
2. [Gray 외 2018](https://doi.org/10.1145/3173574.3174108) — 5전략 중 어디에 속하는지 한 문장으로 쓰기
3. [공정위 가이드라인 배포 자료](https://eiec.kdi.re.kr/policy/materialView.do?num=287835) — 한국에서는 무엇이 금지인지 확인

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
