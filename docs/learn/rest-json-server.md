# REST와 json-server — HTTP 메서드 · 상태 코드 · json-server 0.17.4

**이 주제가 템플릿 어디에 쓰이나.** 템플릿의 가짜 서버는 `server/` 폴더의 json-server **0.17.4**입니다(`server/package.json`에 버전 고정, 데이터는 `server/db.json`, 초기화용 원본은 `server/db.seed.json`). 앱은 `lib/config.dart`가 고른 주소(웹 · macOS는 `http://localhost:3000`, 안드로이드 에뮬레이터는 `http://10.0.2.2:3000`)의 `/places`로 GET(목록) · POST(추가) · PATCH(수정)를 보내며, 이 호출은 `lib/data/place_repository.dart`에 모여 있습니다. [단계 2](../guide/02-model-repository.md)에서 GET을, [단계 5](../guide/05-form-write.md)에서 POST · PATCH를 씁니다. 주의: json-server는 1.x 베타와 0.17.x의 사용법이 다르므로, 자료도 **v0.17.4 태그** 문서를 보세요.

| 자료 | 출처(기관·저자·연도) | 왜 읽나(한 줄) | 난이도 | 가이드 단계 |
|---|---|---|---|---|
| [json-server v0.17.4 README](https://github.com/typicode/json-server/tree/v0.17.4) | GitHub typicode/json-server(v0.17.4 태그) | 템플릿 버전의 라우트 · 쿼리(`_sort`, `_limit`) · `--delay` 옵션 원문 | 입문 | [02](../guide/02-model-repository.md), [05](../guide/05-form-write.md) |
| [HTTP 개요(한국어)](https://developer.mozilla.org/ko/docs/Web/HTTP/Guides/Overview) | MDN Web Docs(Mozilla) | 요청 · 응답 · 헤더가 무엇인지 처음부터 | 입문 | [02](../guide/02-model-repository.md) |
| [HTTP 요청 메서드(한국어)](https://developer.mozilla.org/ko/docs/Web/HTTP/Reference/Methods) | MDN Web Docs(Mozilla) | GET · POST · PUT · PATCH · DELETE의 의미 | 입문 | [02](../guide/02-model-repository.md), [05](../guide/05-form-write.md) |
| [PATCH](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Methods/PATCH) | MDN Web Docs(Mozilla) | 수정에 PUT 대신 PATCH를 쓰는 이유(부분 수정) | 중급 | [05](../guide/05-form-write.md) |
| [HTTP 상태 코드(한국어)](https://developer.mozilla.org/ko/docs/Web/HTTP/Reference/Status) | MDN Web Docs(Mozilla) | 200 · 201 · 404 · 500을 보고 오류 상태를 판단 | 입문 | [03](../guide/03-futurebuilder-states.md) |
| [교차 출처 리소스 공유(CORS)(한국어)](https://developer.mozilla.org/ko/docs/Web/HTTP/Guides/CORS) | MDN Web Docs(Mozilla) | 웹(Chrome)으로 실행할 때 서버 호출이 막히는 이유 | 중급 | [02](../guide/02-model-repository.md) |
| [JSON 소개(한국어)](https://www.json.org/json-ko.html) | json.org | JSON 문법 전체를 한 장으로 | 입문 | [02](../guide/02-model-repository.md) |
| [RFC 9110 HTTP Semantics](https://www.rfc-editor.org/rfc/rfc9110) | IETF, Fielding · Nottingham · Reschke, 2022 | HTTP 메서드 의미의 표준 원문 — 근거로 인용할 때 | 중급 | [05](../guide/05-form-write.md) |
| [Send data to the internet](https://docs.flutter.dev/cookbook/networking/send-data) · [Update data over the internet](https://docs.flutter.dev/cookbook/networking/update-data) | Flutter Cookbook(Google) | Flutter에서 POST · PUT/PATCH 보내는 예제 | 입문 | [05](../guide/05-form-write.md) |

## 먼저 읽을 3개

1. [json-server v0.17.4 README](https://github.com/typicode/json-server/tree/v0.17.4) — 템플릿과 같은 버전
2. [HTTP 요청 메서드(한국어)](https://developer.mozilla.org/ko/docs/Web/HTTP/Reference/Methods)
3. [Send data to the internet](https://docs.flutter.dev/cookbook/networking/send-data)

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
