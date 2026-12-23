# 상태 관리 — provider · ChangeNotifier · 공식 state management 가이드

**이 주제가 템플릿 어디에 쓰이나.** 목록 · 상세 · 폼이 같은 장소 데이터를 보려면 상태를 한곳에 두어야 합니다. `lib/viewmodels/place_view_model.dart`(장소 목록)와 `lib/viewmodels/settings_view_model.dart`(동작 줄이기 테스트 스위치 등)가 `ChangeNotifier`이고, `lib/main.dart`에서 `ChangeNotifierProvider`로 앱 위에 올립니다. 화면은 `context.watch` / `context.read`로 꺼내 씁니다. [단계 4. Provider로 상태 공유](../guide/04-provider.md)의 바탕입니다.

| 자료 | 출처(기관·저자·연도) | 왜 읽나(한 줄) | 난이도 | 가이드 단계 |
|---|---|---|---|---|
| [State management (intro)](https://docs.flutter.dev/data-and-backend/state-mgmt/intro) | Flutter 공식 문서(Google) | 공식 상태 관리 가이드의 첫 장 | 입문 | [04](../guide/04-provider.md) |
| [Start thinking declaratively](https://docs.flutter.dev/data-and-backend/state-mgmt/declarative) | Flutter 공식 문서(Google) | UI = f(state) — 왜 위젯을 직접 고치지 않는지 | 입문 | [04](../guide/04-provider.md) |
| [Differentiate between ephemeral state and app state](https://docs.flutter.dev/data-and-backend/state-mgmt/ephemeral-vs-app) | Flutter 공식 문서(Google) | setState로 충분한 상태와 provider가 필요한 상태 구분 | 입문 | [04](../guide/04-provider.md) |
| [Simple app state management](https://docs.flutter.dev/data-and-backend/state-mgmt/simple) | Flutter 공식 문서(Google) | ChangeNotifier + provider 예제 — 템플릿 구조와 거의 같다 | 입문 | [04](../guide/04-provider.md) |
| [List of state management approaches](https://docs.flutter.dev/data-and-backend/state-mgmt/options) | Flutter 공식 문서(Google) | 다른 방식(Riverpod, Bloc 등)이 있다는 것만 알아 두기 | 중급 | [04](../guide/04-provider.md) |
| [provider 패키지](https://pub.dev/packages/provider) | pub.dev(Remi Rousselet 외) | watch · read · select의 차이 공식 설명 | 중급 | [04](../guide/04-provider.md) |
| [ChangeNotifier class](https://api.flutter.dev/flutter/package-listen_listen/ChangeNotifier-class.html) | Flutter API 레퍼런스(Google) | notifyListeners와 dispose의 정확한 동작 | 중급 | [04](../guide/04-provider.md) |
| [Guide to app architecture](https://docs.flutter.dev/app-architecture/guide) | Flutter 공식 문서(Google) | View · ViewModel · Repository 3층 구조의 공식 설명 | 중급 | [01](../guide/01-run-structure.md), [04](../guide/04-provider.md) |
| [Pragmatic State Management in Flutter (Google I/O'19)](https://www.youtube.com/watch?v=d_m5csmrf7I) | Flutter 공식 YouTube, 2019 | provider를 공식 권장으로 소개한 발표 | 입문 | [04](../guide/04-provider.md) |

## 먼저 읽을 3개

1. [Differentiate between ephemeral state and app state](https://docs.flutter.dev/data-and-backend/state-mgmt/ephemeral-vs-app)
2. [Simple app state management](https://docs.flutter.dev/data-and-backend/state-mgmt/simple) — 읽고 `place_view_model.dart`와 비교
3. [Guide to app architecture](https://docs.flutter.dev/app-architecture/guide) — 3층 구조를 설명할 때 근거로 인용

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
