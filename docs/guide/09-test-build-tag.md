# 단계 9. 테스트 · 빌드 · 태그

> [← 단계 8](./08-dark-pattern.md) | [가이드 목차](./README.md) | [단계 10 →](./10-screens-4-5.md)
>
> 이 단계 프롬프트: [../prompts/step09.md](../prompts/step09.md)
>
> 더 공부하기: [테스트와 빌드](../learn/testing.md) · [Git과 버전 관리](../learn/git-versioning.md)

**목표**: 서버 없이 도는 테스트가 통과하고, 빌드가 성공한 커밋에 태그를 남긴다.

```mermaid
gitGraph
    commit id: "템플릿 복사"
    commit id: "단계 1~3" tag: "v0.3"
    commit id: "단계 4 Provider"
    commit id: "단계 5 폼"
    commit id: "단계 6 · 8"
    commit id: "단계 10 화면 4 · 5"
    commit id: "테스트 실패" type: REVERSE
    commit id: "fakes.dart 고침" type: HIGHLIGHT tag: "v2.0"
```

커밋은 단계마다 작게 쌓고, 태그는 확인 3종이 통과한 커밋에만 붙입니다. 그림에서는 테스트가 깨진 커밋(뒤집힌 점) 다음에 그 테스트를 고친 커밋이 마지막으로 빌드가 성공한 지점이므로, 거기에 `v2.0`을 답니다.

```dart
// test/fakes.dart — 가짜 Repository를 넣으면 서버 없이 테스트가 돈다
await tester.pumpWidget(AppRoot(repository: FakePlaceRepository(seed: samplePlaces)));
await tester.pumpAndSettle();
expect(find.text('중앙도서관 3층'), findsOneWidget);
```

| 테스트 파일 | 확인하는 것 |
|---|---|
| `test/place_list_test.dart` | 데이터·빈·오류·데모 빈 4상태, 상세 즐겨찾기 → 목록 반영 |
| `test/place_form_test.dart` | 빈 칸 검증 안내, 저장(POST) 후 목록 갱신 |
| `test/memory_repository_test.dart` | 데모 모드 Repository의 GET·POST·PATCH, 서버 없이 목록 |

```bash
flutter analyze && flutter test && flutter build web
git tag v0.3 && git push --tags      # 12/10 수업 끝
git tag v2.0 && git push --tags      # 12/23 최종 — 마지막으로 빌드가 성공한 커밋
```

**스스로 확인**
- [ ] `flutter analyze`: No issues found
- [ ] `flutter test`: All tests passed
- [ ] GitHub 저장소의 Tags에 `v0.3`, `v2.0`이 보인다

**흔한 실수**: 모델을 바꾸고 `test/fakes.dart`를 고치지 않아 테스트가 실패합니다. `--tags` 푸시를 빼먹으면 GitHub에 태그가 보이지 않습니다.

## 강의자료 다시 보기 (연관 주제)

- [14주 기말 안내 p.5](../learn/lectures/W14-final-guide.pdf#page=5) — 메뉴 "테스트 2개 (ViewModel + 위젯, 가짜 Repository)"
- [13주 강의자료 p.21](../learn/lectures/W13-device-debug-release.pdf#page=21) — 릴리스 빌드 → 폰에 설치 → 설치 증거 남기기
- [7주 강의자료 p.37](../learn/lectures/W07-midterm-json-server.pdf#page=37) — Git 태그로 기준점 고정하기

전체 목록: [주차별 강의자료](../learn/lectures/README.md)

이 단계 프롬프트 4종(기획 · 구현 · 검증 · 리뷰) → [docs/prompts/step09.md](../prompts/step09.md)

---

[← 단계 8](./08-dark-pattern.md) | [가이드 목차](./README.md) | [단계 10 →](./10-screens-4-5.md)

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
