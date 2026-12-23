# 움직임과 접근성 — 애니메이션 · Hero · Material motion · 동작 줄이기 · Semantics · WCAG

**이 주제가 템플릿 어디에 쓰이나.** 목록 카드의 사진이 상세 화면으로 날아가는 전환은 `Hero`이고, 라우트는 `lib/widgets/motion.dart`의 `motionRoute`가 만듭니다. 이 파일의 `reduceMotion()`은 기기의 '동작 줄이기'(`MediaQuery.disableAnimationsOf`) 또는 앱 안 테스트 스위치(`lib/viewmodels/settings_view_model.dart`)가 켜져 있으면 전환 시간을 0으로 만듭니다. 상세 화면은 `lib/screens/place_detail_screen.dart`입니다. [단계 6. 화면 전환 애니메이션 + 동작 줄이기](../guide/06-animation-motion.md)의 바탕이고, 스크린리더 라벨(Semantics)은 [단계 10](../guide/10-screens-4-5.md)에서 새 화면을 만들 때도 챙깁니다.

| 자료 | 출처(기관·저자·연도) | 왜 읽나(한 줄) | 난이도 | 가이드 단계 |
|---|---|---|---|---|
| [Introduction to animations](https://docs.flutter.dev/ui/animations) | Flutter 공식 문서(Google) | 암시적 · 명시적 애니메이션, Hero가 어디에 속하는지 지도 | 입문 | [06](../guide/06-animation-motion.md) |
| [Hero animations](https://docs.flutter.dev/ui/animations/hero-animations) | Flutter 공식 문서(Google) | 같은 tag의 두 Hero가 어떻게 연결되는지 | 중급 | [06](../guide/06-animation-motion.md) |
| [Implicit animations](https://docs.flutter.dev/ui/animations/implicit-animations) | Flutter 공식 문서(Google) | AnimatedContainer 등 가장 쉬운 움직임 | 입문 | [06](../guide/06-animation-motion.md) |
| [MediaQuery.disableAnimationsOf](https://api.flutter.dev/flutter/widgets/MediaQuery/disableAnimationsOf.html) | Flutter API 레퍼런스(Google) | 템플릿이 '동작 줄이기'를 읽는 바로 그 API | 중급 | [06](../guide/06-animation-motion.md) |
| [Motion — overview](https://m3.material.io/styles/motion/overview) | Material Design 3(Google) | 화면 전환이 '의미'를 전달해야 한다는 원칙 | 입문 | [06](../guide/06-animation-motion.md) |
| [Motion — Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/motion) | Apple Developer | iOS의 Reduce Motion을 존중하라는 플랫폼 가이드 | 입문 | [06](../guide/06-animation-motion.md) |
| [Accessibility (Flutter)](https://docs.flutter.dev/ui/accessibility) | Flutter 공식 문서(Google) | 큰 글씨 · 대비 · 스크린리더 점검 목록 | 입문 | [06](../guide/06-animation-motion.md), [10](../guide/10-screens-4-5.md) |
| [Semantics class](https://api.flutter.dev/flutter/widgets/Semantics-class.html) | Flutter API 레퍼런스(Google) | 아이콘 버튼에 스크린리더 라벨 붙이기 | 중급 | [10](../guide/10-screens-4-5.md) |
| [Understanding SC 2.3.3: Animation from Interactions](https://www.w3.org/WAI/WCAG22/Understanding/animation-from-interactions.html) | W3C WAI(WCAG 2.2) | '동작 줄이기'를 지켜야 하는 근거가 되는 성공 기준 | 중급 | [06](../guide/06-animation-motion.md) |
| [WCAG 2.2](https://www.w3.org/TR/WCAG22/) · [WCAG 개요](https://www.w3.org/WAI/standards-guidelines/wcag/) | W3C, 2023 | 웹 · 앱 접근성의 국제 표준 원문 | 중급 | [06](../guide/06-animation-motion.md) |
| [접근성 소개(한국어)](https://www.w3.org/WAI/fundamentals/accessibility-intro/ko) | W3C WAI | 접근성이 왜 필요한지 한국어로 짧게 | 입문 | [06](../guide/06-animation-motion.md) |
| [Hero (Flutter Widget of the Week)](https://www.youtube.com/watch?v=Be9UH1kXFDw) · [MediaQuery (Widget of the Week)](https://www.youtube.com/watch?v=A3WrA4zAaPw) · [Semantics (Widget of the Week)](https://www.youtube.com/watch?v=NvtMt_DtFrQ) | Flutter · Google for Developers YouTube | 세 위젯을 각각 1~2분 영상으로 | 입문 | [06](../guide/06-animation-motion.md) |

## 먼저 읽을 3개

1. [Hero animations](https://docs.flutter.dev/ui/animations/hero-animations) — 앞부분 기본 구조까지
2. [Understanding SC 2.3.3](https://www.w3.org/WAI/WCAG22/Understanding/animation-from-interactions.html) — 왜 끄는 길이 있어야 하는지
3. [Accessibility (Flutter)](https://docs.flutter.dev/ui/accessibility) — 실기기에서 점검 목록대로 확인

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
