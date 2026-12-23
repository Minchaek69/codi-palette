# 테스트와 빌드 — widget test · Cookbook · 빌드 모드

**이 주제가 템플릿 어디에 쓰이나.** `test/` 폴더에 위젯 테스트가 있습니다. `test/place_list_test.dart`는 목록 4상태, `test/place_form_test.dart`는 폼 검증, `test/memory_repository_test.dart`는 메모리 저장소를 확인하고, `test/fakes.dart`는 서버 없이 테스트하려고 만든 가짜 Repository입니다(서버 없는 데모용 `lib/data/memory_place_repository.dart`도 같은 생각). 커밋 전 확인 3종(`flutter analyze` · `flutter test` · 실행)과 웹 · 안드로이드 빌드는 [단계 9. 테스트 · 빌드 · 태그](../guide/09-test-build-tag.md)에서 다룹니다.

| 자료 | 출처(기관·저자·연도) | 왜 읽나(한 줄) | 난이도 | 가이드 단계 |
|---|---|---|---|---|
| [Testing Flutter apps](https://docs.flutter.dev/testing/overview) | Flutter 공식 문서(Google) | 단위 · 위젯 · 통합 테스트의 차이와 비율 | 입문 | [09](../guide/09-test-build-tag.md) |
| [An introduction to widget testing](https://docs.flutter.dev/cookbook/testing/widget/introduction) | Flutter Cookbook(Google) | testWidgets · pumpWidget · expect 기본형 | 입문 | [09](../guide/09-test-build-tag.md) |
| [Find widgets](https://docs.flutter.dev/cookbook/testing/widget/finders) | Flutter Cookbook(Google) | find.text · find.byKey · find.byType 쓰임새 | 입문 | [09](../guide/09-test-build-tag.md) |
| [Tap, drag, and enter text](https://docs.flutter.dev/cookbook/testing/widget/tap-drag) | Flutter Cookbook(Google) | 폼 입력 → 저장 버튼 탭을 테스트로 흉내 내기 | 중급 | [05](../guide/05-form-write.md), [09](../guide/09-test-build-tag.md) |
| [Mock dependencies using Mockito](https://docs.flutter.dev/cookbook/testing/unit/mocking) | Flutter Cookbook(Google) | 서버 없이 테스트하는 이유 — 템플릿은 패키지 대신 손으로 만든 fake 사용 | 중급 | [09](../guide/09-test-build-tag.md) |
| [WidgetTester class](https://api.flutter.dev/flutter/flutter_test/WidgetTester-class.html) | Flutter API 레퍼런스(Google) | pump와 pumpAndSettle의 차이(애니메이션 · Future 기다리기) | 중급 | [09](../guide/09-test-build-tag.md) |
| [Customizing static analysis](https://dart.dev/tools/analysis) | Dart 공식 문서(Google) | flutter analyze가 무엇을 잡는지, analysis_options.yaml | 입문 | [09](../guide/09-test-build-tag.md) |
| [Flutter's build modes](https://docs.flutter.dev/testing/build-modes) | Flutter 공식 문서(Google) | debug · profile · release가 무엇이 다른지 | 입문 | [09](../guide/09-test-build-tag.md) |
| [Build and release a web app](https://docs.flutter.dev/deployment/web) | Flutter 공식 문서(Google) | flutter build web과 GitHub Pages 배포의 바탕 | 중급 | [09](../guide/09-test-build-tag.md) |
| [Build and release an Android app](https://docs.flutter.dev/deployment/android) | Flutter 공식 문서(Google) | APK · App Bundle 빌드와 서명 | 중급 | [09](../guide/09-test-build-tag.md), [10](../guide/10-screens-4-5.md) |

## 먼저 읽을 3개

1. [An introduction to widget testing](https://docs.flutter.dev/cookbook/testing/widget/introduction)
2. [Find widgets](https://docs.flutter.dev/cookbook/testing/widget/finders) — 읽고 `test/place_list_test.dart`를 열어 보기
3. [Flutter's build modes](https://docs.flutter.dev/testing/build-modes)

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
