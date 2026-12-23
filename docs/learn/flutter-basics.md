# Flutter 기초 — 위젯 · 레이아웃 · Stateless/Stateful · Navigator

**이 주제가 템플릿 어디에 쓰이나.** "같이가자"의 세 화면(목록 · 상세 · 폼)은 모두 위젯 트리입니다. 앱의 시작점은 `lib/main.dart`, 화면은 `lib/screens/place_list_screen.dart` · `place_detail_screen.dart` · `place_form_screen.dart`, 화면 4 · 5 자리표시는 `lib/screens/todo_screen.dart`(StatelessWidget 예시)에 있습니다. 화면 이동은 `Navigator.push`로 하고, 전환 라우트는 `lib/widgets/motion.dart`가 만듭니다. [단계 1. 실행과 3층 구조](../guide/01-run-structure.md)에서 처음 만나고, [단계 10. 화면 4 · 5 확장](../guide/10-screens-4-5.md)에서 새 화면을 직접 만들 때 다시 씁니다.

| 자료 | 출처(기관·저자·연도) | 왜 읽나(한 줄) | 난이도 | 가이드 단계 |
|---|---|---|---|---|
| [Building user interfaces with Flutter](https://docs.flutter.dev/ui) | Flutter 공식 문서(Google) | 위젯 · build() · 위젯 트리 개념을 처음부터 잡는다 | 입문 | [01](../guide/01-run-structure.md) |
| [Layouts in Flutter](https://docs.flutter.dev/ui/layout) | Flutter 공식 문서(Google) | Row · Column · Padding · Expanded로 화면을 짜는 법 | 입문 | [01](../guide/01-run-structure.md), [10](../guide/10-screens-4-5.md) |
| [Adding interactivity to your Flutter app](https://docs.flutter.dev/ui/interactivity) | Flutter 공식 문서(Google) | Stateless와 Stateful의 차이, setState가 언제 필요한지 | 입문 | [01](../guide/01-run-structure.md) |
| [StatelessWidget class](https://api.flutter.dev/flutter/widgets/StatelessWidget-class.html) · [StatefulWidget class](https://api.flutter.dev/flutter/widgets/StatefulWidget-class.html) | Flutter API 레퍼런스(Google) | 두 클래스의 공식 설명과 성능 주의점 | 중급 | [01](../guide/01-run-structure.md) |
| [Navigation and routing](https://docs.flutter.dev/ui/navigation) | Flutter 공식 문서(Google) | Navigator와 라우트의 큰 그림 | 입문 | [01](../guide/01-run-structure.md), [10](../guide/10-screens-4-5.md) |
| [Navigate to a new screen and back](https://docs.flutter.dev/cookbook/navigation/navigation-basics) | Flutter Cookbook(Google) | push · pop 최소 예제 — 목록→상세 이동과 같은 구조 | 입문 | [10](../guide/10-screens-4-5.md) |
| [Widget catalog](https://docs.flutter.dev/ui/widgets) | Flutter 공식 문서(Google) | 화면 4 · 5에 쓸 위젯을 찾아보는 목록 | 입문 | [10](../guide/10-screens-4-5.md) |
| [Dart language tour](https://dart.dev/language) | Dart 공식 문서(Google) | 클래스 · null safety · 생성자 등 Dart 문법 기초 | 입문 | [01](../guide/01-run-structure.md) |
| [How to Create Stateless Widgets — Flutter Widgets 101 Ep. 1](https://www.youtube.com/watch?v=wE7khGHVkYY) | Google for Developers YouTube | StatelessWidget이 그려지는 과정을 그림으로 본다 | 입문 | [01](../guide/01-run-structure.md) |
| [How Stateful Widgets Are Used Best — Flutter Widgets 101 Ep. 2](https://www.youtube.com/watch?v=AqCMFXEmf3w) | Google for Developers YouTube | State 객체가 왜 따로 있는지 영상으로 이해 | 입문 | [01](../guide/01-run-structure.md) |

## 먼저 읽을 3개

1. [Building user interfaces with Flutter](https://docs.flutter.dev/ui) — 위젯이라는 말부터 정리
2. [Adding interactivity](https://docs.flutter.dev/ui/interactivity) — Stateless/Stateful 구분
3. [Navigate to a new screen and back](https://docs.flutter.dev/cookbook/navigation/navigation-basics) — 화면 이동 최소 예제를 따라 쳐 보기

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
