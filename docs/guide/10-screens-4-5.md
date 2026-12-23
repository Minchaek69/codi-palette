# 단계 10. 화면 4 · 5 확장

> [← 단계 9](./09-test-build-tag.md) | [가이드 목차](./README.md) | 다음 단계 없음 →
>
> 이 단계 프롬프트: [../prompts/step10.md](../prompts/step10.md)
>
> 더 공부하기: [UX 휴리스틱](../learn/ux-heuristics.md) · [앱 출시](../learn/app-release.md)

**목표**: 화면 5개가 서로 이어지게 한다(3개 이상 실제로 동작해야 하는 조건은 이미 충족).

```mermaid
classDiagram
    class Place {
        +String id
        +String title
        +String category
        +String memo
        +int rating
        +fromJson(json) Place
        +toJson() Map
    }
    class PlaceRepository {
        <<abstract>>
        +fetchAll() Future
        +create(draft) Future
        +update(place) Future
    }
    class HttpPlaceRepository
    class MemoryPlaceRepository
    class FakePlaceRepository
    class PlaceViewModel {
        +placesFuture
        +favoriteCount int
        +load()
        +toggleFavorite(id)
        +save(place, isNew)
    }
    class StatsScreen {
        <<새 화면 4 예시>>
        +build(context)
    }
    PlaceRepository <|.. HttpPlaceRepository
    PlaceRepository <|.. MemoryPlaceRepository
    PlaceRepository <|.. FakePlaceRepository
    PlaceViewModel --> PlaceRepository : 사용
    PlaceViewModel --> Place : 들고 있음
    StatsScreen ..> PlaceViewModel : context.watch
```

새 화면 4·5는 새 Repository나 새 패키지 없이 이미 있는 `PlaceViewModel`을 `watch`해서 만들 수 있습니다. `StatsScreen`은 예시 이름입니다. 모델에 필드를 더하면 `Place`·`fromJson`·`toJson`과 세 Repository의 샘플 데이터를 함께 고치세요.

```dart
// lib/main.dart — 이름 붙은 라우트 자리
routes: {
  AppRoutes.home: (_) => const PlaceListScreen(),
  AppRoutes.screen4: (_) => const TodoScreen(number: 4, hint: '예: 결과 · 통계 · 지도 화면'),
  AppRoutes.screen5: (_) => const TodoScreen(number: 5, hint: '예: 설정 · 내 정보 · 온보딩 화면'),
},
```

**바꾸는 순서**
1. `lib/screens/todo_screen.dart`를 복사해 `stats_screen.dart` 같은 새 파일을 만든다
2. 데이터가 필요하면 `context.watch<PlaceViewModel>()`로 이미 있는 상태를 읽는다 (예: 카테고리별 개수, 별점 평균)
3. `main.dart`의 `routes`에서 `TodoScreen`을 새 화면으로 바꿔 끼운다
4. `lib/widgets/app_drawer.dart`의 메뉴 이름을 바꾼다
5. 새 화면에도 테스트를 하나 만든다(`find.text`로 제목이 보이는지 확인)

**스스로 확인**
- [ ] ☰ 메뉴에서 화면 5개로 모두 이동할 수 있다
- [ ] 제출 README 4장([제출용 README 틀](submission-checklist.md)) "화면 5개 흐름" 표를 내 화면에 맞게 고쳤다

**흔한 실수**: 지도나 차트 같은 새 패키지부터 넣는 경우입니다. 기본 위젯으로 먼저 화면이 돌게 하고, 커밋한 뒤에 확장하세요.

## 강의자료 다시 보기 (연관 주제)

- [기말 가이드 v2.3 p.1–2](../learn/lectures/W15-final-guide-v2.3.pdf#page=1) — 화면 5개(그중 3개 이상 동작) · 최소 기술 · 제출 일정
- [14주 기말 안내 p.4](../learn/lectures/W14-final-guide.pdf#page=4) — 공통 코어 7개
- [14주 기말 안내 p.6](../learn/lectures/W14-final-guide.pdf#page=6) — 메뉴 고르기: 고른 이유를 발표 근거로 쓰기
- [16주 마지막 강의 p.14](../learn/lectures/W16-launch-aso-deeplink.pdf#page=14)–[17](../learn/lectures/W16-launch-aso-deeplink.pdf#page=17) — 가상 스토어 페이지: 글자 수 제한과 등록정보 초안 실습, [p.22](../learn/lectures/W16-launch-aso-deeplink.pdf#page=22)부터 화면 하나를 링크로 바로 여는 딥링크

전체 목록: [주차별 강의자료](../learn/lectures/README.md)

이 단계 프롬프트 4종(기획 · 구현 · 검증 · 리뷰) → [docs/prompts/step10.md](../prompts/step10.md)

마지막 단계입니다. 제출 전에 [12/23 제출 체크리스트](submission-checklist.md)를 확인하세요.

---

[← 단계 9](./09-test-build-tag.md) | [가이드 목차](./README.md) | 다음 단계 없음 →

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
