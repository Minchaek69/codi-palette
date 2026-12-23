# 단계 4. Provider로 상태 공유

> [← 단계 3](./03-futurebuilder-states.md) | [가이드 목차](./README.md) | [단계 5 →](./05-form-write.md)
>
> 이 단계 프롬프트: [../prompts/step04.md](../prompts/step04.md)
>
> 더 공부하기: [상태 관리](../learn/state-management.md)

**목표**: 두 화면 이상이 같은 상태를 보고, 한쪽에서 바꾸면 다른 쪽도 바뀐다.

```mermaid
flowchart TB
    D["상세 화면<br/>♡ 버튼 onPressed"] -->|"context.read → toggleFavorite(id)"| VM["PlaceViewModel<br/>_favorites 바꾸기"]
    VM -->|"notifyListeners()"| N(("알림"))
    N -->|"context.watch → 다시 그림"| L["목록 화면<br/>하트 · 즐겨찾기 수"]
    N -->|"context.watch → 다시 그림"| D2["상세 화면<br/>하트 채워짐"]
    subgraph LOCAL["그 화면 안에서만: StatefulWidget + setState"]
        F["폼 입력 중 글자 · _saving"]
    end
```

상세 화면에서 ♡를 누르면 ViewModel이 `notifyListeners()`를 한 번 부르고, 그 값을 `watch`하는 모든 화면(목록 · 상세)이 다시 그려집니다. 입력 중 글자나 저장 중 여부처럼 한 화면 안에서만 쓰는 값은 Provider에 넣지 말고 `setState`로 다룹니다.

```dart
// lib/main.dart — 앱 맨 위에 한 번 올린다
MultiProvider(
  providers: [
    ChangeNotifierProvider(create: (_) => PlaceViewModel(repository)),
    ChangeNotifierProvider(create: (_) => SettingsViewModel()),
  ],
  child: const FinalStarterApp(),
)
```

```dart
// lib/viewmodels/place_view_model.dart
void toggleFavorite(String id) {
  if (!_favorites.remove(id)) _favorites.add(id);
  notifyListeners(); // 이 한 줄로 목록·상세가 함께 다시 그려진다
}
```

```dart
// 화면에서: 그릴 때는 watch, 버튼에서 부를 때는 read
final vm = context.watch<PlaceViewModel>();          // 바뀌면 다시 그림
context.read<PlaceViewModel>().save(draft, isNew: _isNew); // 한 번 부르기만
```

**Stateless · Stateful 구분 기준**: 앱 전체가 같이 봐야 하는 값(즐겨찾기)은 Provider에, 그 화면 안에서만 바뀌는 값(입력 중인 글자, 저장 중 여부)은 StatefulWidget의 setState에 둡니다. 목록 화면은 스스로 가진 상태가 없어서 `StatelessWidget`입니다.

**내 앱으로 바꿀 곳**: 두 화면이 같이 봐야 하는 값을 내 앱에서 하나 정하세요. 예: 장바구니 개수, 완료한 할 일 수, 선택한 테마.

**스스로 확인**
- [ ] 상세에서 즐겨찾기를 누르고 뒤로 가면 목록의 하트와 위쪽 숫자가 바뀌어 있다
- [ ] `test/place_list_test.dart`의 첫 테스트가 이 흐름을 확인한다

**흔한 실수**: 버튼의 `onPressed` 안에서 `context.watch`를 쓰면 오류가 납니다. 이벤트 안에서는 `context.read`를 씁니다. `notifyListeners()`를 빼먹으면 값은 바뀌었는데 화면은 그대로입니다.

> 즐겨찾기는 메모리에만 있어 앱을 끄면 사라집니다. 모델에 `favorite` 필드를 넣고 `toggleFavorite`에서 `_repo.update(...)`(PATCH)를 부르면 서버에 남습니다(자유 확장 거리).

## 강의자료 다시 보기 (연관 주제)

- [14주 기말 안내 p.4](../learn/lectures/W14-final-guide.pdf#page=4) — 공통 코어 ② "Provider — ViewModel 1개를 화면 2개가 공유"
- [13주 강의자료 p.36](../learn/lectures/W13-device-debug-release.pdf#page=36) — 14주 예고: Provider · ChangeNotifier로 상태 분리
- [6주 강의자료 p.13](../learn/lectures/W06-design-guide-ai-code.pdf#page=13) — 복습: 데이터 코드와 화면 코드를 나누고(MVVM), 상태가 바뀌면 화면이 다시 그려진다

전체 목록: [주차별 강의자료](../learn/lectures/README.md)

이 단계 프롬프트 4종(기획 · 구현 · 검증 · 리뷰) → [docs/prompts/step04.md](../prompts/step04.md)

---

[← 단계 3](./03-futurebuilder-states.md) | [가이드 목차](./README.md) | [단계 5 →](./05-form-write.md)

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
