# 단계 1. 실행과 3층 구조

> ← 이전 단계 없음 | [가이드 목차](./README.md) | [단계 2 →](./02-model-repository.md)
>
> 이 단계 프롬프트: [../prompts/step01.md](../prompts/step01.md)
>
> 더 공부하기: [Flutter 기초](../learn/flutter-basics.md)

**목표**: 앱이 돌고, "이 값은 어디서 오나?"를 화살표로 답할 수 있다.

```mermaid
flowchart LR
    subgraph UI["화면 · lib/screens"]
        L["목록<br/>PlaceListScreen"]
        D["상세<br/>PlaceDetailScreen"]
        F["폼<br/>PlaceFormScreen"]
    end
    subgraph VMS["ViewModel · lib/viewmodels"]
        PVM["PlaceViewModel<br/>(ChangeNotifier)"]
    end
    subgraph DATA["Repository · lib/data"]
        HR["HttpPlaceRepository"]
        MR["MemoryPlaceRepository<br/>(데모 모드)"]
    end
    S[("json-server<br/>server/db.json")]
    UI -->|"읽기 · 버튼"| PVM
    PVM -->|"요청"| HR
    PVM -.->|"DEMO=true일 때"| MR
    HR -->|"HTTP"| S
    PVM -.->|"notifyListeners"| UI
```

실선을 따라가면 요청이 화면 → ViewModel → Repository → json-server 순서로 갑니다. 점선은 데모 모드일 때 쓰는 길과, "바뀌었다"는 알림이 화면으로 돌아오는 길입니다.

```dart
// lib/main.dart
void main() {
  final PlaceRepository repository = demoMode
      ? MemoryPlaceRepository()
      : HttpPlaceRepository();
  runApp(AppRoot(repository: repository));
}
```

- 화면은 서버를 모르고 ViewModel에게 부탁만 합니다.
- ViewModel은 상태를 들고 있다가 값이 바뀌면 `notifyListeners()`로 알립니다.
- 서버와 이야기하는 곳은 Repository 하나뿐입니다. 그래서 테스트에서는 가짜(`test/fakes.dart`)로, 데모 사이트에서는 메모리 목록으로 Repository만 바꿔 끼웁니다.

**내 앱으로 바꿀 곳**: `MaterialApp`의 `title`, `theme`의 색, 화면 4 · 5의 `routes`.

**스스로 확인**
- [ ] 서버를 켠 상태에서 `flutter run -d chrome`을 실행하면 목록이 보인다
- [ ] 서버를 끄고 새로고침하면 오류 화면이 나온다
- [ ] 화면에 보이는 값 하나를 골라 "화면 → ViewModel → Repository → db.json"으로 말할 수 있다

**흔한 실수**: 화면 파일에서 `http.get`을 직접 부르는 것입니다. 처음엔 편하지만, 그러면 서버 없이는 테스트가 돌지 않고 3층 구조로 설명할 수도 없습니다.

## 강의자료 다시 보기 (연관 주제)

- [1주 강의자료 p.18](../learn/lectures/W01-course-intro.pdf#page=18) — Flutter로 코드 하나를 iOS · Android · 웹에 함께 내는 이유
- [1주 강의자료 p.47](../learn/lectures/W01-course-intro.pdf#page=47) — 실습 환경 점검(설치 · 실행 확인 순서)
- [5주 위젯 치트시트 p.2](../learn/lectures/W05-widget-cheatsheet.pdf#page=2) — 화면을 위젯 트리로 읽는 법(앱 뼈대 → 레이아웃 → 내용)
- [5주 강의자료 p.21](../learn/lectures/W05-multiplatform-ux-mvvm.pdf#page=21) — 데이터를 다루는 코드와 화면을 그리는 코드를 나누는 이유(관심사 분리 · MVVM)
- [7주 강의자료 p.47](../learn/lectures/W07-midterm-json-server.pdf#page=47) — 예시 프로젝트의 폴더 구조와 터미널 두 개로 실행하는 순서

전체 목록: [주차별 강의자료](../learn/lectures/README.md)

이 단계 프롬프트 4종(기획 · 구현 · 검증 · 리뷰) → [docs/prompts/step01.md](../prompts/step01.md)

---

← 이전 단계 없음 | [가이드 목차](./README.md) | [단계 2 →](./02-model-repository.md)

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
