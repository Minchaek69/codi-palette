# 단계 7. AI 협업 기록

> [← 단계 6](./06-animation-motion.md) | [가이드 목차](./README.md) | [단계 8 →](./08-dark-pattern.md)
>
> 이 단계 프롬프트: [../prompts/step07.md](../prompts/step07.md)
>
> 더 공부하기: [AI 협업 코딩](../learn/ai-pair-programming.md) · [Git과 버전 관리](../learn/git-versioning.md)

**목표**: AI와 함께 만든 커밋마다 마지막 줄에 받아들임·고침·버림을 남긴다.

```mermaid
sequenceDiagram
    actor S as 학생
    participant AI as AI 도구
    participant C as 코드 · 터미널
    participant G as git
    S->>AI: ① 기획 프롬프트 + 내 주제
    AI-->>S: 계획 초안
    S->>S: 받아들일 것 · 고칠 것 · 버릴 것 표시
    S->>AI: ② 구현 프롬프트 + 현재 파일
    AI-->>S: 코드 제안
    S->>C: 직접 붙이고 고침
    S->>C: ③ flutter analyze · test · build web
    C-->>S: 통과
    S->>AI: ④ 리뷰 프롬프트 + git diff
    AI-->>S: 지적 목록
    S->>G: commit · 마지막 줄 AI: 도구 / 받아들임 / 고침 / 버림
```

AI는 제안만 합니다. 코드에 붙이고 확인 3종을 돌리고 커밋하는 일은 직접 합니다. 그림의 화살표마다 무엇을 받아들이고 고치고 버렸는지를 커밋 마지막 줄에 적습니다.

```text
feat: 목록 화면을 스터디 기록으로 교체

AI: Claude / 모델 클래스 초안 받아들임 / 필드 이름 고침 / 샘플 데이터 버림
```

- `AGENTS.md`에는 AI 코딩 도구가 따를 규칙을 적습니다(확인 3종이 통과한 뒤 커밋, 기록을 지우는 명령 금지).
- 앱의 AI 기능은 실제 AI와 실시간으로 연동하지 않아도 됩니다. `lib/widgets/ai_suggestion_card.dart`는 로딩 표시 뒤에 미리 준비한 답을 보여 주고, 화면에 "AI 생성 예시"라고 표시합니다.

**내 앱으로 바꿀 곳**: `AiSuggestionCard`의 `_presets`를 내 앱 시나리오에 맞는 답으로 바꾸세요. AI가 만든 이미지나 문구를 썼다면 화면과 스토어 페이지에 그렇다고 표시하세요.

**스스로 확인**
- [ ] `git log --format=%B | grep '^AI:'`로 센 줄 수가 커밋 수와 같다
- [ ] AI를 쓰지 않은 커밋에는 `AI: 사용 안 함`

**흔한 실수**: 마지막 날 한꺼번에 몰아서 커밋하는 경우입니다. 기말 가이드는 "마지막에 한 번에 올린 커밋은 과정으로 보지 않는다"고 적고 있습니다. 빌드가 될 때마다 작게 커밋하세요. 기록을 바꾸는 `--force`, `rebase`, `reset --hard`, `--amend`는 쓰지 않습니다.

## 강의자료 다시 보기 (연관 주제)

- [7주 강의자료 p.35](../learn/lectures/W07-midterm-json-server.pdf#page=35) — prompt-log: 요청 · AI 결과 · 내 판단 · 이유를 네 칸에 한 줄로
- [7주 강의자료 p.42](../learn/lectures/W07-midterm-json-server.pdf#page=42) — AI 협업 기록을 설계 근거(Design Rationale)로 남기기: 질문 · 선택지 · 기준
- [7주 강의자료 p.31](../learn/lectures/W07-midterm-json-server.pdf#page=31) — AGENTS.md로 AI 도구에 가드레일 걸기

전체 목록: [주차별 강의자료](../learn/lectures/README.md)

이 단계 프롬프트 4종(기획 · 구현 · 검증 · 리뷰) → [docs/prompts/step07.md](../prompts/step07.md)

---

[← 단계 6](./06-animation-motion.md) | [가이드 목차](./README.md) | [단계 8 →](./08-dark-pattern.md)

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
