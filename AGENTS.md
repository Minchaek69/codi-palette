# AGENTS.md — AI 코딩 도구에게 주는 작업 규칙

이 저장소에서 일하는 AI 도구(Claude Code, Codex, Cursor, Copilot 등)는 아래 규칙을 따른다.
사람(저장소 주인)이 직접 지시하면 그 지시가 우선한다.

## 1. 만들고 확인하는 순서
1. 작은 단위로 고친다 (화면 1개, 기능 1개).
2. 아래 3개가 모두 통과하면 **그때 커밋한다.** 하나라도 실패하면 커밋하지 않고 고친다.
   ```bash
   flutter analyze      # 0 issue
   flutter test         # 모두 통과
   flutter build web    # 성공 (또는 내가 쓰는 플랫폼 빌드)
   ```
3. 커밋할 때마다 `docs/progress.md`에 한 줄을 추가한다.

## 2. 커밋 메시지
- 첫 줄: 무엇을 했는지 한 줄 (예: `feat: 상세 화면 즐겨찾기 Provider 연결`)
- **마지막 줄은 반드시 AI 기록 형식:**
  ```
  AI: 도구 / 받아들임 / 고침 / 버림
  ```
  예: `AI: Claude Code / 목록 FutureBuilder 구조 받아들임 / 오류 문구 고침 / 애니메이션 3개 제안은 버림`
- AI를 쓰지 않았으면 `AI: 사용 안 함`.

## 3. 하지 않는 것 (기록을 지우거나 고치는 명령 금지)
- `git push --force` / `git push -f`
- `git rebase`
- `git reset --hard`
- `git commit --amend`
- 실수했으면 **새 커밋으로 되돌린다** (`git revert` 또는 고친 커밋 추가).

## 4. 코드 규칙
- 서버는 **json-server만** 쓴다. Firebase 등 다른 백엔드를 넣지 않는다.
- 상태는 `Provider` + `ChangeNotifier`(lib/viewmodels/). 화면은 상태를 읽기만, 바꾸기는 ViewModel 메서드로.
- 서버 호출은 Repository(lib/data/)에만 둔다. 화면에서 `http`를 직접 부르지 않는다.
- 서버 주소는 `lib/config.dart` 한 곳에서만 정한다.
- 로딩 · 오류 · 빈 · 데이터 4상태를 화면에 보이게 유지한다.
- 움직임을 넣으면 `MediaQuery.disableAnimations`(Reduce Motion)를 존중하고, "왜 움직이나"를 주석 한 줄로 남긴다.
- 핵심 위치에 짧은 한국어 주석을 단다.
- 새 기능에는 가능하면 테스트를 추가한다(test/fakes.dart의 가짜 Repository 사용).

## 5. 보안 · 개인정보
- API 키 · 비밀번호 · 실명 · 학번 · 연락처를 코드, `server/db.json`, 커밋 메시지에 넣지 않는다.
- 비밀값은 `.env`에 두고 커밋하지 않는다(`.gitignore`에 있음).
- 다크패턴 예시는 1개만, "다크패턴 예시" 표시 + 정직한 버전 비교, 실제 결제 · 수집 없음.
- AI가 만든 이미지 · 문구 · 답변은 앱 화면에 AI 생성물임을 표시한다.

## 6. AI 답과 공식 문서가 다르면
공식 문서(docs.flutter.dev, pub.dev)를 따른다.
