# 바꾼 점

> [가이드 목차](guide/README.md) | [저장소 README](../README.md)

**5차 정리 (예시 앱 이름)**

- 예시 앱 이름을 **같이가자**(영문 Gachigaja, Let's go together)로 바꿈: 앱바 · MaterialApp 제목, 웹 title · manifest, Android · iOS · macOS 표시 이름(패키지명 · 번들 ID는 그대로)
- 데모 사이트 앱바 제목을 "같이가자 · 데모"로 줄임(좁은 화면에서 잘리지 않게)
- README · 가이드 · 프롬프트 · 학습 자료 · 번역판 20개의 앱 이름, `docs/screenshots/` 12장 다시 찍음

**4차 정리 (문서 구조 분리)**

- 저장소 README를 저장소 소개형으로 새로 씀
- 단계 1~10 본문을 [docs/guide/](guide/README.md)로 분리 (막힐 때 · 제출 체크리스트도 함께)
- 프롬프트 40개를 [docs/prompts/](prompts/README.md)로 분리
- 학생 스스로 공부용 학습 자료(공식 문서 · 논문 · 영상 링크와 출처)를 [docs/learn/](learn/README.md)에 새로 추가
- 이 바꾼 점 기록을 `docs/CHANGELOG.md`로 옮김

**3차 정리 (README·docs만, 코드 변경 없음)**

- 앞부분에 "일정 한눈에"(gantt)와 "AI 프롬프트 쓰는 법"(기획 → 구현 → 검증 → 리뷰 순환) 추가
- 단계 1~10마다 Mermaid 그림 1개 이상(flowchart · sequenceDiagram · stateDiagram · mindmap · gitGraph · classDiagram)
- 단계 1~10마다 붙여 넣기용 1샷 프롬프트 4종(총 40개), 접기(`<details>`) 안에 복사 버튼이 생기는 코드 블록으로

**2차 정리**

수업 범위의 기본기만 남기도록 정리했습니다.

- **데모 모드 추가**: `--dart-define=DEMO=true`이면 `lib/data/memory_place_repository.dart`(메모리 목록)를 씁니다. GitHub Pages 데모 사이트 전용이며, 기본 실행은 그대로 json-server입니다.
- **데모 사이트 배포**: `.github/workflows/pages.yml` (Flutter 3.44.0 고정). 원본 저장소에서만 돌고, 템플릿으로 복사한 저장소에서는 건너뜁니다.
- **걷어낸 것**
  - `Place.fromJson`의 Dart 3 패턴 매칭(`switch` 구조 분해) → `is` 검사와 기본값으로
  - `whereType<Place>()` → `for` 반복문으로 null 항목 빼기
  - `HttpPlaceRepository`의 쓰지 않던 `http.Client`·`baseUrl` 인자 → 주소는 `lib/config.dart` 한 곳
  - 서랍 메뉴의 cascade(`nav..pop()..pushNamed()`) → 두 줄로
  - 다크패턴 비교의 `LayoutBuilder` 가로/세로 전환 → 세로 `Column` 하나
  - `pubspec.yaml`의 영문 기본 주석
- **추가한 테스트**: `test/memory_repository_test.dart` (데모 Repository GET·POST·PATCH, 데모 앱 목록)

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
