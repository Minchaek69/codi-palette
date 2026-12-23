# 단계 3. FutureBuilder 4상태

> [← 단계 2](./02-model-repository.md) | [가이드 목차](./README.md) | [단계 4 →](./04-provider.md)
>
> 이 단계 프롬프트: [../prompts/step03.md](../prompts/step03.md)
>
> 더 공부하기: [비동기와 네트워킹](../learn/async-networking.md)

**목표**: 로딩·오류·빈·데이터 4상태가 화면에 각각 보인다.

```mermaid
stateDiagram-v2
    state "① 로딩 · LoadingView" as Loading
    state "② 오류 · ErrorView" as Failed
    state "③ 빈 목록 · EmptyView" as Empty
    state "④ 데이터 · ListView" as Data
    state done <<choice>>
    [*] --> Loading: vm.load()
    Loading --> done: Future 끝남
    done --> Failed: hasError
    done --> Empty: 0개
    done --> Data: 1개 이상
    Failed --> Loading: 다시 시도
    Empty --> Loading: 추가 후 load()
    Data --> Loading: 저장 후 load()
```

FutureBuilder가 지켜보는 Future 하나의 결과에 따라 4상태 중 하나가 화면에 보입니다. 어느 상태에서든 `load()`를 다시 부르면 새 Future가 만들어지고 로딩으로 돌아갑니다. 그래서 Future는 `build()` 안이 아니라 ViewModel에서 만듭니다.

```dart
// lib/screens/place_list_screen.dart
FutureBuilder<List<Place>>(
  future: vm.placesFuture,            // ViewModel이 만들어 둔 Future
  builder: (context, snapshot) {
    if (snapshot.connectionState != ConnectionState.done) {
      return const LoadingView();     // ① 로딩
    }
    if (snapshot.hasError) {
      return ErrorView(message: '${snapshot.error}', onRetry: vm.load); // ② 오류
    }
    final places = snapshot.data ?? const <Place>[];
    if (places.isEmpty) return const EmptyView();                         // ③ 빈
    return ListView.builder(...);                                         // ④ 데이터
  },
)
```

```dart
// lib/viewmodels/place_view_model.dart — Future는 build 밖에서 만든다
void load() {
  _placesFuture = _fetchWithDemo();
  notifyListeners();
}
```

**내 앱으로 바꿀 곳**: `lib/widgets/state_views.dart`의 문구를 내 앱 말투로 바꿉니다. 오류 화면에는 무엇이 잘못됐는지와 "다시 시도"를, 빈 화면에는 다음에 할 일을 적습니다.

**스스로 확인**
- [ ] ☰ → 데모 상태에서 느리게 / 오류 내기 / 빈 목록 / 정상을 차례로 골라 캡처 4장을 남긴다
- [ ] 또는 `flutter run -d chrome --dart-define=DEMO_STATE=error`로 실행해 같은 상태를 띄운다
- [ ] 오류 화면의 "다시 시도"를 누르면 로딩 화면이 보인 뒤 목록을 다시 불러온다

**흔한 실수**: `build()` 안에 `future: repo.fetchAll()`을 직접 쓰면 화면이 다시 그려질 때마다 요청이 또 나가서, 로딩이 끝나지 않는 것처럼 보입니다. Future는 ViewModel에서 한 번 만들어 두세요.

## 강의자료 다시 보기 (연관 주제)

- [5주 위젯 치트시트 p.19](../learn/lectures/W05-widget-cheatsheet.pdf#page=19) — FutureBuilder 로딩 · 오류 · 데이터 분기, future는 build 밖에서 한 번만 만들기
- [5주 강의자료 p.32–33](../learn/lectures/W05-multiplatform-ux-mvvm.pdf#page=32) — TODO 2: 로딩 → 오류 → 데이터 순서로 분기 추가
- [7주 강의자료 p.49](../learn/lectures/W07-midterm-json-server.pdf#page=49) — FutureBuilder 하나로 로딩 · 오류 · 빈 상태를 나눈 예시 코드

전체 목록: [주차별 강의자료](../learn/lectures/README.md)

이 단계 프롬프트 4종(기획 · 구현 · 검증 · 리뷰) → [docs/prompts/step03.md](../prompts/step03.md)

---

[← 단계 2](./02-model-repository.md) | [가이드 목차](./README.md) | [단계 4 →](./04-provider.md)

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
