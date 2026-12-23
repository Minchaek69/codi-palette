# 비동기와 네트워킹 — Future · async/await · FutureBuilder · http · JSON

**이 주제가 템플릿 어디에 쓰이나.** 장소 목록은 서버에서 늦게 도착하므로 `Future`로 받습니다. `lib/data/place_repository.dart`가 `http`로 GET을 보내고, `lib/models/place.dart`의 `fromJson`이 JSON을 객체로 바꿉니다. 화면은 `FutureBuilder`로 로딩 · 오류 · 빈 목록 · 데이터의 4상태를 나눠 그리고, 상태별 위젯은 `lib/widgets/state_views.dart`에 있습니다. [단계 2. 모델과 Repository](../guide/02-model-repository.md)와 [단계 3. FutureBuilder 4상태](../guide/03-futurebuilder-states.md)의 바탕입니다.

| 자료 | 출처(기관·저자·연도) | 왜 읽나(한 줄) | 난이도 | 가이드 단계 |
|---|---|---|---|---|
| [Asynchronous programming: futures, async, await](https://dart.dev/libraries/async/async-await) | Dart 공식 문서(Google) | Future와 async/await의 기본 — 이 주제의 출발점 | 입문 | [02](../guide/02-model-repository.md) |
| [Futures and error handling](https://dart.dev/libraries/async/futures-error-handling) | Dart 공식 문서(Google) | 서버가 꺼졌을 때 오류를 어떻게 잡는지 | 중급 | [03](../guide/03-futurebuilder-states.md) |
| [Fetch data from the internet](https://docs.flutter.dev/cookbook/networking/fetch-data) | Flutter Cookbook(Google) | http GET → fromJson → FutureBuilder 흐름이 템플릿과 같다 | 입문 | [02](../guide/02-model-repository.md), [03](../guide/03-futurebuilder-states.md) |
| [JSON and serialization](https://docs.flutter.dev/data-and-backend/serialization/json) | Flutter 공식 문서(Google) | 손으로 쓰는 fromJson/toJson이 왜 괜찮은지, 언제 코드 생성을 쓰는지 | 중급 | [02](../guide/02-model-repository.md) |
| [FutureBuilder class](https://api.flutter.dev/flutter/widgets/FutureBuilder-class.html) | Flutter API 레퍼런스(Google) | build 안에서 Future를 만들면 안 되는 이유(공식 경고) | 중급 | [03](../guide/03-futurebuilder-states.md) |
| [AsyncSnapshot class](https://api.flutter.dev/flutter/widgets/AsyncSnapshot-class.html) | Flutter API 레퍼런스(Google) | connectionState · hasError · hasData로 4상태를 가르는 근거 | 중급 | [03](../guide/03-futurebuilder-states.md) |
| [http 패키지](https://pub.dev/packages/http) | pub.dev(Dart 팀) | 템플릿이 쓰는 http 패키지의 공식 사용법 | 입문 | [02](../guide/02-model-repository.md) |
| [FutureBuilder (Flutter Widget of the Week)](https://www.youtube.com/watch?v=ek8ZPdWj4Qo) | Google for Developers YouTube | 1분 남짓으로 FutureBuilder 동작을 본다 | 입문 | [03](../guide/03-futurebuilder-states.md) |
| [Dart Futures — Flutter in Focus](https://www.youtube.com/watch?v=OTS-ap9_aXc) | Flutter 공식 YouTube | Future가 완료되는 순간을 그림으로 설명 | 입문 | [02](../guide/02-model-repository.md) |
| [Async/Await — Flutter in Focus](https://www.youtube.com/watch?v=SmTCmDMi4BY) | Flutter 공식 YouTube | then 체인과 async/await 비교 | 입문 | [02](../guide/02-model-repository.md) |

## 먼저 읽을 3개

1. [Asynchronous programming: futures, async, await](https://dart.dev/libraries/async/async-await)
2. [Fetch data from the internet](https://docs.flutter.dev/cookbook/networking/fetch-data) — 따라 친 뒤 `place_repository.dart`와 비교
3. [FutureBuilder class](https://api.flutter.dev/flutter/widgets/FutureBuilder-class.html) — 공식 경고 문단만이라도

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
