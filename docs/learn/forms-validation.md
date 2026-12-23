# 폼과 검증 — Form · TextFormField · validator

**이 주제가 템플릿 어디에 쓰이나.** 장소 추가 · 수정 화면 `lib/screens/place_form_screen.dart`는 `Form` + `GlobalKey<FormState>` + `TextFormField(validator: ...)`로 입력을 검사한 뒤, 통과하면 ViewModel을 거쳐 POST(추가) 또는 PATCH(수정)를 보냅니다. 검증 동작은 `test/place_form_test.dart`가 확인합니다. [단계 5. 폼 검증과 쓰기](../guide/05-form-write.md)의 바탕입니다.

| 자료 | 출처(기관·저자·연도) | 왜 읽나(한 줄) | 난이도 | 가이드 단계 |
|---|---|---|---|---|
| [Build a form with validation](https://docs.flutter.dev/cookbook/forms/validation) | Flutter Cookbook(Google) | Form · GlobalKey · validator 최소 예제 — 템플릿과 같은 패턴 | 입문 | [05](../guide/05-form-write.md) |
| [Create and style a text field](https://docs.flutter.dev/cookbook/forms/text-input) | Flutter Cookbook(Google) | TextField와 TextFormField의 차이, InputDecoration | 입문 | [05](../guide/05-form-write.md) |
| [Retrieve the value of a text field](https://docs.flutter.dev/cookbook/forms/retrieve-input) | Flutter Cookbook(Google) | TextEditingController와 dispose | 입문 | [05](../guide/05-form-write.md) |
| [Focus and text fields](https://docs.flutter.dev/cookbook/forms/focus) | Flutter Cookbook(Google) | 다음 칸으로 포커스 옮기기 — 폼 사용성 개선 | 중급 | [05](../guide/05-form-write.md) |
| [Form class](https://api.flutter.dev/flutter/widgets/Form-class.html) · [FormState class](https://api.flutter.dev/flutter/widgets/FormState-class.html) | Flutter API 레퍼런스(Google) | validate() · save() · autovalidateMode의 정확한 의미 | 중급 | [05](../guide/05-form-write.md) |
| [TextFormField class](https://api.flutter.dev/flutter/material/TextFormField-class.html) | Flutter API 레퍼런스(Google) | validator · onSaved · initialValue 속성 | 중급 | [05](../guide/05-form-write.md) |
| [Text fields — guidelines](https://m3.material.io/components/text-fields/guidelines) | Material Design 3(Google) | 라벨 · 도움말 · 오류 문구를 어디에 어떻게 두는지 | 입문 | [05](../guide/05-form-write.md) |
| [10 Design Guidelines for Reporting Errors in Forms](https://www.nngroup.com/articles/errors-forms-design-guidelines/) | Nielsen Norman Group | 좋은 오류 메시지의 조건 — validator 문구 작성 기준 | 입문 | [05](../guide/05-form-write.md), [08](../guide/08-dark-pattern.md) |
| [Forms Tutorial](https://www.w3.org/WAI/tutorials/forms/) | W3C WAI | 라벨 · 안내 · 오류 알림을 접근성 관점에서 | 중급 | [05](../guide/05-form-write.md) |

## 먼저 읽을 3개

1. [Build a form with validation](https://docs.flutter.dev/cookbook/forms/validation)
2. [10 Design Guidelines for Reporting Errors in Forms](https://www.nngroup.com/articles/errors-forms-design-guidelines/) — 내 validator 문구를 고쳐 보기
3. [Form class](https://api.flutter.dev/flutter/widgets/Form-class.html)

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
