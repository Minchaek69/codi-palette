# 단계 2. 모델과 Repository (GET)

> [← 단계 1](./01-run-structure.md) | [가이드 목차](./README.md) | [단계 3 →](./03-futurebuilder-states.md)
>
> 이 단계 프롬프트: [../prompts/step02.md](../prompts/step02.md)
>
> 더 공부하기: [비동기와 네트워킹](../learn/async-networking.md) · [REST와 json-server](../learn/rest-json-server.md)

**목표**: 서버 JSON을 내 데이터 클래스로 바꾸고, 목록을 읽어 온다.

```mermaid
sequenceDiagram
    autonumber
    participant L as 목록 화면
    participant VM as PlaceViewModel
    participant R as HttpPlaceRepository
    participant J as json-server
    L->>VM: placesFuture 받기 (FutureBuilder)
    VM->>R: fetchAll()
    R->>J: GET /places (5초 timeout)
    alt 서버 정상
        J-->>R: 200 + JSON 배열
        R->>R: utf8.decode 후 Place.fromJson (틀린 항목은 null로 빼기)
        R-->>VM: Place 목록
        VM-->>L: Future 완료 → 목록 그리기
    else 서버 꺼짐 또는 5초 초과
        R-->>VM: 예외
        VM-->>L: snapshot.hasError → 오류 화면
    end
```

목록을 한 번 읽을 때 오가는 순서입니다. 형식이 틀린 항목은 `fromJson`에서 `null`로 걸러지므로 앱 전체가 멈추지 않습니다. 서버가 꺼져 있거나 5초 안에 답이 없으면 예외가 그대로 올라와 화면에 오류 상태가 보입니다.

```dart
// lib/models/place.dart — 형식이 틀린 항목은 null (앱을 멈추지 않게)
static Place? fromJson(Object? json) {
  if (json is! Map) return null;
  final id = json['id'];
  final title = json['title'];
  final category = json['category'];
  if (id == null || title is! String || category is! String) return null;
  ...
}
```

```dart
// lib/data/place_repository.dart — GET /places
Future<List<Place>> fetchAll() async {
  final res = await _client.get(_uri('places')).timeout(_timeout);
  _check(res);
  final decoded = jsonDecode(utf8.decode(res.bodyBytes)); // 한글 깨짐 방지
  ...
}
```

- `async`/`await`: 응답을 기다리는 동안에도 화면은 멈추지 않습니다.
- `timeout(5초)`: 서버가 5초 안에 대답하지 않으면 오류 상태로 넘어갑니다.
- `utf8.decode(res.bodyBytes)`: 응답 바이트를 UTF-8로 직접 풀어 한글이 깨지지 않게 합니다.

**내 앱으로 바꿀 곳** (이 순서대로)
1. `server/db.json`과 `server/db.seed.json`의 `places` → 내 데이터 이름(예: `memos`, `todos`)
2. `lib/models/place.dart` → 클래스 이름·필드·`fromJson`/`toJson`·`copyWith`
3. `lib/data/place_repository.dart` → 주소 `'places'`와 클래스 이름
4. `lib/data/memory_place_repository.dart`의 `demoPlaces`, `test/fakes.dart`의 `samplePlaces`

**스스로 확인**
- [ ] `curl http://localhost:3000/<내 데이터>`을 실행하면 JSON 배열이 나온다
- [ ] 앱 목록에 내 데이터가 보인다
- [ ] `db.json`의 한 항목에서 필드 하나를 일부러 빼도 앱이 멈추지 않고, 그 항목만 목록에서 빠진다

**흔한 실수**: `fromJson`에서 `json['rating'] as int`처럼 강제로 변환하면, 값이 없거나 `4.5`일 때 앱 전체가 빨간 오류 화면으로 바뀝니다. `is`로 타입을 검사하고 기본값을 쓰세요.

## 강의자료 다시 보기 (연관 주제)

- [5주 강의자료 p.30–31](../learn/lectures/W05-multiplatform-ux-mvvm.pdf#page=30) — JSON을 받자마자 `Menu.fromJson`으로 객체로 바꾸고, 형식이 틀린 항목을 걸러 내는 TODO 1
- [7주 강의자료 p.24](../learn/lectures/W07-midterm-json-server.pdf#page=24) — json-server를 켜고 curl로 GET이 되는지 먼저 확인하기
- [7주 강의자료 p.48](../learn/lectures/W07-midterm-json-server.pdf#page=48) — 서버 연결을 `lib/api.dart` 한 파일에 모으고 화면은 함수만 부르는 구조

전체 목록: [주차별 강의자료](../learn/lectures/README.md)

이 단계 프롬프트 4종(기획 · 구현 · 검증 · 리뷰) → [docs/prompts/step02.md](../prompts/step02.md)

---

[← 단계 1](./01-run-structure.md) | [가이드 목차](./README.md) | [단계 3 →](./03-futurebuilder-states.md)

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
