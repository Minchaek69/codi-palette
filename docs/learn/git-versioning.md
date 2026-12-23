# Git과 버전 — 커밋 · 태그 · Semantic Versioning · Pro Git

**이 주제가 템플릿 어디에 쓰이나.** 이 과제는 커밋 기록이 곧 과정 증거입니다. `AGENTS.md`는 커밋 메시지 마지막 줄을 `AI: 도구 / 받아들임 / 고침 / 버림` 형식으로 쓰라고 정하고([단계 7. AI 협업 기록](../guide/07-ai-collaboration.md)), 중간 · 최종 제출은 `v0.3` → … → `v2.0` 같은 **태그**로 표시합니다([단계 9. 테스트 · 빌드 · 태그](../guide/09-test-build-tag.md)). 앱 버전 숫자는 `pubspec.yaml`의 `version: 1.0.0+1`에 있습니다.

| 자료 | 출처(기관·저자·연도) | 왜 읽나(한 줄) | 난이도 | 가이드 단계 |
|---|---|---|---|---|
| [Pro Git 2판(한국어)](https://git-scm.com/book/ko/v2) | git-scm.com, Scott Chacon · Ben Straub(한국어 번역판) | Git 공식 무료 책 — 막히면 여기부터 | 입문 | [07](../guide/07-ai-collaboration.md), [09](../guide/09-test-build-tag.md) |
| [Pro Git 2.2 수정하고 저장소에 저장하기](https://git-scm.com/book/ko/v2/Git%EC%9D%98-%EA%B8%B0%EC%B4%88-%EC%88%98%EC%A0%95%ED%95%98%EA%B3%A0-%EC%A0%80%EC%9E%A5%EC%86%8C%EC%97%90-%EC%A0%80%EC%9E%A5%ED%95%98%EA%B8%B0) | git-scm.com(Pro Git 한국어판) | add · commit · status 흐름 | 입문 | [07](../guide/07-ai-collaboration.md) |
| [Pro Git 2.3 커밋 히스토리 조회하기](https://git-scm.com/book/ko/v2/Git%EC%9D%98-%EA%B8%B0%EC%B4%88-%EC%BB%A4%EB%B0%8B-%ED%9E%88%EC%8A%A4%ED%86%A0%EB%A6%AC-%EC%A1%B0%ED%9A%8C%ED%95%98%EA%B8%B0) | git-scm.com(Pro Git 한국어판) | git log로 내 AI 기록 줄을 모아 보는 법 | 입문 | [07](../guide/07-ai-collaboration.md) |
| [Pro Git 2.6 태그](https://git-scm.com/book/ko/v2/Git%EC%9D%98-%EA%B8%B0%EC%B4%88-%ED%83%9C%EA%B7%B8) | git-scm.com(Pro Git 한국어판) | Annotated 태그 만들기와 push — 제출 태그의 바탕 | 입문 | [09](../guide/09-test-build-tag.md) |
| [유의적 버전 2.0.0(한국어)](https://semver.org/lang/ko/) | semver.org, Tom Preston-Werner | MAJOR.MINOR.PATCH가 무엇을 뜻하는지 | 입문 | [09](../guide/09-test-build-tag.md) |
| [Conventional Commits 1.0.0(한국어)](https://www.conventionalcommits.org/ko/v1.0.0/) | conventionalcommits.org | `feat:` · `fix:` · `docs:` 접두어 규칙 — 이 저장소 커밋도 이 형식 | 입문 | [07](../guide/07-ai-collaboration.md) |
| [git-interpret-trailers](https://git-scm.com/docs/git-interpret-trailers) | Git 공식 레퍼런스 | 커밋 끝의 `키: 값` 줄(trailer)이라는 공식 개념 — AI 기록 줄과 같은 자리 | 중급 | [07](../guide/07-ai-collaboration.md) |
| [Creating a commit with multiple authors](https://docs.github.com/en/pull-requests/how-tos/commit-changes/creating-a-commit-with-multiple-authors) | GitHub Docs | `Co-authored-by:` trailer — 공동 작성을 기록하는 공식 관례 | 중급 | [07](../guide/07-ai-collaboration.md) |
| [릴리스 정보(한국어)](https://docs.github.com/ko/repositories/releasing-projects-on-github/about-releases) | GitHub Docs | 태그를 GitHub Release로 보여 주는 법 | 입문 | [09](../guide/09-test-build-tag.md) |
| [The pubspec file — version](https://dart.dev/tools/pub/pubspec) | Dart 공식 문서(Google) | `1.0.0+1`에서 `+1`(빌드 번호)의 의미 | 중급 | [09](../guide/09-test-build-tag.md), [10](../guide/10-screens-4-5.md) |

## 먼저 읽을 3개

1. [Pro Git 2.2 수정하고 저장소에 저장하기](https://git-scm.com/book/ko/v2/Git%EC%9D%98-%EA%B8%B0%EC%B4%88-%EC%88%98%EC%A0%95%ED%95%98%EA%B3%A0-%EC%A0%80%EC%9E%A5%EC%86%8C%EC%97%90-%EC%A0%80%EC%9E%A5%ED%95%98%EA%B8%B0)
2. [Pro Git 2.6 태그](https://git-scm.com/book/ko/v2/Git%EC%9D%98-%EA%B8%B0%EC%B4%88-%ED%83%9C%EA%B7%B8)
3. [유의적 버전 2.0.0(한국어)](https://semver.org/lang/ko/)

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
