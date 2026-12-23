# 단계 6. 화면 전환 애니메이션 + 동작 줄이기

> [← 단계 5](./05-form-write.md) | [가이드 목차](./README.md) | [단계 7 →](./07-ai-collaboration.md)
>
> 이 단계 프롬프트: [../prompts/step06.md](../prompts/step06.md)
>
> 더 공부하기: [모션과 접근성](../learn/motion-accessibility.md)

**목표**: 움직임 1개를 "왜 움직이나" 한 문장과 함께 넣고, 동작 줄이기(Reduce Motion)가 켜져 있으면 멈춘다.

```mermaid
stateDiagram-v2
    state "목록 화면" as List
    state "350ms 전환 · Fade + Hero" as Animated
    state "즉시 전환 · Duration.zero" as Instant
    state "상세 화면" as Detail
    state rm <<choice>>
    [*] --> List
    List --> rm: 항목 누름 · motionRoute
    rm --> Animated: reduceMotion 거짓
    rm --> Instant: disableAnimations 또는 forceReduceMotion
    Animated --> Detail
    Instant --> Detail
    Detail --> List: 뒤로 · 같은 규칙
```

목록에서 항목을 누르면 동작 줄이기가 켜져 있는지에 따라 길이 갈립니다. 기기 설정(`MediaQuery.disableAnimationsOf`)이나 앱 안 스위치 중 하나라도 켜져 있으면 전환 시간이 0이 되어, Hero 아이콘이 날아가지 않고 화면이 바로 바뀝니다. 둘 다 꺼져 있으면 350ms 동안 페이드와 Hero로 넘어갑니다.

```dart
// lib/widgets/motion.dart
bool reduceMotion(BuildContext context) {
  return MediaQuery.disableAnimationsOf(context) ||           // 기기 설정
      context.read<SettingsViewModel>().forceReduceMotion;    // 앱 안 테스트 스위치
}

Route<T> motionRoute<T>(BuildContext context, Widget page) {
  final duration = reduceMotion(context) ? Duration.zero : const Duration(milliseconds: 350);
  return PageRouteBuilder<T>(
    transitionDuration: duration,
    reverseTransitionDuration: duration,
    pageBuilder: (context, animation, secondaryAnimation) => page,
    transitionsBuilder: (context, animation, secondaryAnimation, child) =>
        FadeTransition(opacity: animation, child: child),
  );
}
```

```dart
// 목록과 상세에 같은 tag의 Hero — 목록 아이콘이 상세의 큰 아이콘으로 날아간다
Hero(tag: 'place-icon-${place.id}', child: CircleAvatar(...))
```

**왜 움직이나(한 문장)**: 목록에서 누른 그 항목이 이 화면이 됐다는 맥락을 잇는다. 이 문장을 코드 주석과 README에 남깁니다.

**내 앱으로 바꿀 곳**: Hero 대신 `AnimatedContainer`, `AnimatedOpacity`, `AnimatedSwitcher` 중 하나를 써도 됩니다. 어느 위젯을 쓰든 `reduceMotion(context)`가 참이면 `duration`을 `Duration.zero`로 두세요.

**스스로 확인**
- [ ] 목록에서 항목을 누르면 아이콘이 상세 화면의 큰 아이콘으로 이어서 움직인다
- [ ] ☰ 메뉴에서 움직임 줄이기를 켜고 다시 누르면 화면이 즉시 바뀐다
- [ ] (실기기) 설정 → 손쉬운 사용에서 동작 줄이기 / 애니메이션 제거를 켜고 확인

**흔한 실수**: 움직임을 여러 개 넣고 이유를 대지 못하는 경우입니다. 움직임은 1개면 충분합니다. 대신 이유 한 문장이 있어야 하고, 동작 줄이기가 켜지면 멈춰야 합니다. Hero `tag`가 겹치면 오류가 나므로 tag에 id를 붙이세요.

## 강의자료 다시 보기 (연관 주제)

- [11주 강의자료 p.32](../learn/lectures/W11-chatbot-animation.pdf#page=32) — 전환 시간을 150–300ms로 잡는 근거(0.1초 · 1초 한계)
- [12주 발표 예시 p.8](../learn/lectures/W12-implicit-animation.pdf#page=8) — 움직임을 끄는 스위치: `MediaQuery.disableAnimationsOf` → `Duration.zero`, WCAG 2.3.3
- [13주 강의자료 p.14](../learn/lectures/W13-device-debug-release.pdf#page=14) — 실기기에서 애니메이션 삭제 · 동작 줄이기 설정을 켜고 확인하기

전체 목록: [주차별 강의자료](../learn/lectures/README.md)

이 단계 프롬프트 4종(기획 · 구현 · 검증 · 리뷰) → [docs/prompts/step06.md](../prompts/step06.md)

---

[← 단계 5](./05-form-write.md) | [가이드 목차](./README.md) | [단계 7 →](./07-ai-collaboration.md)

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
