# 코디 팔레트 (Codi Palette)

가진 옷을 색과 함께 모아 두고, 종류로 정리하고, **어울리는 색의 옷**과 **비슷한 색의 옷**을 찾아
코디(배색)를 짜는 Flutter 앱입니다.
GAI3008 기말 프로젝트 · Flutter 3.44 · 패키지는 `provider`, `http` 두 개만 썼습니다.

---

## 1. 앱 소개

코디 팔레트는 옷을 색 중심으로 관리하는 앱입니다. 아이템마다 이름·종류(상의/하의/아우터/신발/포인트)·
품번·색상코드(#RRGGBB)·메모를 저장하고, 서버에서 읽고 쓰며(추가·수정), 상세에서 **이 색과 가까운 아이템**과
**AI 코디 팁**을 봅니다. 마음에 드는 옷은 **내 코디**에 담아 배색을 한 띠로 보고, **색 매칭** 화면에서는 목표 색을
정해 ①가장 비슷한 색의 아이템 ②색상환으로 어울리는 코디를 찾습니다.

화면은 아이템 목록 → 아이템 상세 → 아이템 추가/수정 → 내 코디 → 색 매칭·코디 → 종류 통계, 6개입니다.

## 2. 문제와 목적

옷은 많은데 아침마다 "이거에 뭘 입지"를 고민한다. 색이 비슷한 옷은 어떤 게 있었는지, 이 색엔 뭐가
어울리는지 옷장을 뒤지며 찾게 된다. 그래서 **옷을 색과 함께 저장**해 두고, **비슷한 색을 숫자로 찾고**,
**어울리는 색의 옷을 색상환으로 제안**받는 것을 목표로 했다.

이뤘는지 판단하는 기준: ①옷을 추가·수정하면 서버에 남는다 ②목표 색을 주면 가까운 색의 아이템을 거리 순으로
돌려준다 ③보색·유사색으로 어울리는 코디를 한 묶음 제안한다. 세 가지가 모두 동작하면 목적을 이룬 것으로 봤다.

## 3. 사용 기술

| 영역 | 쓴 것 | 어느 파일 |
|---|---|---|
| 앱 | Flutter 3.44 · Dart 3 · Material 3 | `lib/` 전체 |
| 상태 공유 | `provider` + `ChangeNotifier` | `lib/viewmodels/item_view_model.dart` (코디·목록을 목록·상세·코디·종류 화면이 공유) |
| 네트워크 | `http` + `Future`·async/await | `lib/data/item_repository.dart` (GET·POST·PATCH) |
| 서버 | json-server 0.17.4 | `server/` (`/items`) |
| 색 계산 | 순수 Dart (redmean 거리 · HSL 색상환) | `lib/widgets/color_match.dart` |
| 테스트 | `flutter_test` + 가짜 Repository | `test/` |

외부 패키지는 `provider`, `http` 두 개뿐입니다. 색 거리·배색 계산은 추가 패키지 없이 순수 Dart로 짰습니다.

## 4. 설계와 구현

**3층 구조** — 화면은 서버를 모르고 ViewModel에만 요청한다. 서버와 통신하는 곳은 Repository 하나뿐이라,
테스트와 데모 모드에서는 Repository만 가짜로 바꿔 끼운다.

```
[화면 screens/]  →  [ViewModel viewmodels/ItemViewModel]  →  [Repository data/ItemRepository]  →  json-server
   읽기만              상태(SSOT)·notifyListeners()            서버와 이야기하는 유일한 층
```

**데이터 흐름** (예: 코디 담은 수) — 서버 GET → `Item.fromJson`으로 정리 → 목록이 `FutureBuilder`로 표시 →
상세에서 `togglePalette()` → `notifyListeners()` → 목록·내 코디·종류 통계 화면이 함께 다시 그려짐.

**화면 6개 흐름**

| 화면 | 종류 | 하는 일 | 핵심 요소 |
|---|---|---|---|
| 1 아이템 목록 | Stateless | GET으로 옷 목록 | FutureBuilder 4상태(로딩·오류·빈·데이터) |
| 2 아이템 상세 | Stateful | 색 견본·메모·가까운 아이템·AI 코디 팁 | Provider 코디 공유, Hero 색 견본 전환 |
| 3 아이템 추가/수정 | Stateful | 입력 검증 → POST/PATCH | Form 검증, 색상코드 실시간 미리보기, 다크패턴 비교 |
| 4 내 코디 | Stateless | 담은 옷을 색 띠로 | Provider 공유 상태 읽기 |
| 5 색 매칭·코디 | Stateful | 목표 색 → 비슷한 색 N개 / 어울리는 코디 | 순수 Dart 색 거리·색상환 |
| 6 종류 통계 | Stateless | 종류별 개수 막대 | 공유 목록 집계 |

## 5. 검증과 고찰

- **테스트**: `test/`에 목록 4상태·폼 검증·메모리 Repository·색 매칭 로직 테스트가 있습니다. `flutter test` 통과.
- **실기기**: (제출 때 실기기 설치 사진 + 30초 데모 영상 첨부 예정. 안 되면 에뮬레이터 영상으로 대체)
- **사용자 리뷰** (실명 대신 "사용자 A"로 기록)
  - 사용자 A: "옷을 색이랑 같이 보니까 비슷한 옷 찾기 편하다. 색상코드 미리보기 좋음." → 반영: 폼에 실시간 미리보기 유지.
  - 사용자 B: "비슷한 색이랑 어울리는 색이 처음엔 헷갈렸다." → 반영: 매칭 화면에 '비슷한 색 / 어울리는 색' 탭을 나눠 구분.
  - 사용자 C: "종류 통계 재밌다. 옷이 많아지면 목록이 길어질 듯." → 보류: 종류 필터는 다음 버전(알려진 한계).
- **다크패턴 비교**: 아이템 추가 폼에서(☰ → 다크패턴 예시 보기) "제휴 브랜드 정보 수신"이 미리 체크된 나쁜 예와,
  빈 채로 시작하고 무엇을·얼마나·끄는 법을 같은 크기로 보여 주는 정직한 버전을 나란히 둡니다. 체크 값은 저장·전송하지 않습니다.
- **알려진 한계**: 종류 필터·검색이 아직 없음 / 코디는 메모리에만 저장(앱 끄면 초기화) / 색 거리는 redmean 근사라 아주 미묘한 차이는 사람 눈과 다를 수 있음.

### 가상 스토어 페이지 (출시 연습)

- **이름**: 코디 팔레트
- **부제**: 내 옷을 색으로 모으고, 어울리는 코디를 찾다
- **짧은 설명**: 가진 옷을 색·종류와 함께 저장하고, 비슷한 색과 어울리는 코디를 바로 찾는 옷장 색 관리 앱.
- **스크린샷 3장**: ①아이템 목록(색 견본+종류) ②색 매칭·코디 ③내 코디 색 띠

## 6. 실행 방법

준비물: Flutter 3.44+, Node.js 18+.

```bash
# 1) 서버 켜기 (터미널 A) — http://localhost:3000/items
cd server && npm i && npm run mock

# 2) 앱 실행 (터미널 B)
flutter pub get
flutter run -d chrome        # 또는 -d macos / Android 에뮬레이터 / 실기기

# 3) 확인 3종
flutter analyze && flutter test && flutter build web
```

| 실행 대상 | 서버 주소 |
|---|---|
| Chrome · macOS · iOS 시뮬레이터 | `http://localhost:3000` (기본값) |
| Android 에뮬레이터 | `http://10.0.2.2:3000` (자동) |
| 실기기 (같은 Wi-Fi) | `flutter run --dart-define=API_BASE=http://<PC IP>:3000` |
| 서버 없이 데모 | `flutter run -d chrome --dart-define=DEMO=true` |

## 7. 참고 자료와 AI 사용 기록

- 공식 문서: Flutter https://docs.flutter.dev · provider https://pub.dev/packages/provider · http https://pub.dev/packages/http · json-server 0.17.4 https://github.com/typicode/json-server/tree/v0.17.4
- 색 거리(redmean): https://www.compuphase.com/cmetric.htm · 색상환 배색(보색·유사색): HSL 기준 직접 구현
- **AI 사용 기록** (자세한 건 커밋 끝 `AI:` 줄과 `docs/progress.md`)
  - 받아들임: 3층 구조 유지, FutureBuilder 4상태 패턴, redmean 거리 공식.
  - 고침: 어울리는 코디는 처음엔 보색만 제안했는데, 옷이 적을 때 겹치는 문제가 있어 유사색 2개까지 넣고 역할마다 이미 뽑힌 옷은 빼도록 고침.
  - 버림: 상세에 변경 이력까지 두자는 제안은 과제 범위를 넘어서 버림.

---

ⓒ 2026 · GAI3008-01 기말 프로젝트 (템플릿: Baryon Labs gai3008-final-starter)
