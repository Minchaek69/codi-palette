# 내 옷장 (My Closet)

사진이나 링크로 **내 옷장**을 만들어 두면, **날씨와 일정**에 맞춰 매일 입을 옷을 추천하고,
옷을 사기 전에는 **내 옷장과 맞춰 봐 주는** Flutter 앱입니다.
GAI3008 기말 프로젝트 · Flutter 3.44 · 패키지는 `provider`, `http` 두 개만 썼습니다.

![내 옷장 화면](docs/screenshots/hero.png)

---

## 1. 앱 소개

옷은 **촬영 · 사진 선택 · 링크(Pinterest, 쇼핑몰, 이미지 주소)** 로 넣습니다. 사진에서 색을 읽어 채우고, 두께와 분위기를
고르면 추천에 쓰입니다. 아래 탭 다섯 개로 씁니다.

- **오늘**: 오늘부터 7일의 날씨와 일정을 보고 코디를 추천하고, 왜 골랐는지 이유를 적습니다.
- **옷장**: 옷 목록. '색 띠'와 '옷 그림' 두 가지 모습으로 봅니다.
- **영감**: 겉옷 · 윗옷 · 아래옷 · 신발 블록을 손으로 넘기거나 무작위로 맞춥니다. 마음에 든 코디 사진의 색을 따라 입을 수도 있습니다.
- **일정**: 기온이 함께 보이는 달력. 날짜를 눌러 무슨 일이 몇 시에 있는지 적습니다.
- **쇼핑**: 살까 고민 중인 옷이 내 옷장의 무엇과 겹치는지, 몇 벌의 코디가 나오는지 봅니다.

## 2. 문제와 목적

옷은 많은데 아침마다 "오늘 뭐 입지"를 고민한다. 날씨를 보고, 오늘 무슨 일이 있는지 떠올리고, 옷장을 뒤져야 하기
때문이다. 옷을 살 때도 비슷한 옷이 이미 있는지 기억나지 않는다. 그래서 **옷장 · 날씨 · 일정을 한곳에 모아**
입을 옷을 바로 고르고, 사기 전에 내 옷과 맞춰 보는 것을 목표로 했다.

이뤘는지 판단하는 기준: ①옷과 일정을 추가 · 수정하면 서버에 남는다 ②기온과 일정 종류가 바뀌면 추천도 바뀌고 이유가
함께 나온다 ③추천이나 블록에서 고른 코디를 그날 입을 옷으로 저장할 수 있다 ④살 옷이 내 옷과 겹치면 알려 준다.

## 3. 사용 기술

| 영역 | 쓴 것 | 어느 파일 |
|---|---|---|
| 앱 | Flutter 3.44 · Dart 3 · Material 3 | `lib/` 전체 |
| 상태 공유 | `provider` + `ChangeNotifier` | `lib/viewmodels/` (옷 · 일정 · 날씨 · 영감 · 설정) |
| 네트워크 | `http` + `Future` · async/await | `lib/data/*_repository.dart` (GET · POST · PATCH · DELETE) |
| 서버 | json-server 0.17.4 | `server/` (`/items` `/plans` `/looks` `/profile`) |
| 추천 계산 | 순수 Dart | `lib/logic/` (`outfit` 추천 · `shopping` 쇼핑 · `inspire` 블록) |
| 색 계산 | 순수 Dart (redmean 거리 · HSL 색상환) | `lib/widgets/color_match.dart` |
| 날씨 (읽기만) | Open-Meteo 공개 예보, API 키 없음 | `lib/data/weather_repository.dart` |
| 사진 | iOS · Android 네이티브 코드와 웹 파일 선택을 직접 연결 | `lib/data/photo_picker*.dart` |
| 테스트 | `flutter_test` + 가짜 Repository | `test/` |

내 데이터를 저장하는 서버는 json-server 하나입니다. 날씨 서버에는 고른 도시의 좌표만 보내고 위치 권한은 쓰지 않습니다.
추천은 AI가 아니라 정해 둔 규칙으로 계산하므로, 화면의 이유는 실제 계산 결과입니다.

## 4. 설계와 구현

**3층 구조** — 화면은 서버를 모르고 ViewModel에만 요청한다. 서버와 통신하는 곳은 Repository뿐이라,
테스트와 데모 모드에서는 Repository만 가짜로 바꿔 끼운다.

```
[화면 screens/]  →  [ViewModel viewmodels/]             →  [Repository data/]            →  json-server
   읽기만             Item · Plan · Look · Settings           Item · Plan · Look · Profile
                      Weather                             →  Weather                      →  Open-Meteo (읽기만)
        ↘  [계산 logic/]  추천 · 쇼핑 · 블록 (서버도 화면도 모르는 순수 함수)
```

**데이터 흐름** (예: 오늘의 코디) — `/items` · `/plans` · 날씨를 각각 GET → `fromJson`으로 정리 → `recommendOutfits()`가
두께(기온) · 분위기(일정 종류) · 색 조화 · 최근에 입은 옷을 점수로 계산 → 카드로 표시 → '이걸로 입기' → `/plans` PATCH(일정이
없으면 POST) → `notifyListeners()` → 오늘 · 일정 탭이 함께 바뀜.

**화면 흐름**

| 화면 | 하는 일 | 핵심 요소 |
|---|---|---|
| 오늘 | 날씨 + 일정 → 코디 추천, 입을 옷 정하기 | 추천 이유, 예보 실패 시 평년 기온 안내 |
| 옷장 | 옷 목록, 종류 필터, 두 가지 스타일 | FutureBuilder 4상태(로딩 · 오류 · 빈 · 데이터) |
| 옷 상세 | 색 · 메모 · 가까운 색의 옷 · AI 코디 팁(예시) | Provider 공유, Hero 전환 |
| 옷 추가/수정 | 사진 · 링크, 색 읽기, 검증 → POST/PATCH | Form 검증, 다크패턴 비교 |
| 영감 | 블록 맞추기, 무작위, 사진 따라 입기 | 블록마다 고정, 동작 줄이기 |
| 일정 · 일정 폼 | 기온 달력, 시각 · 종류 · 도시 | Form 검증 → POST/PATCH/DELETE |
| 쇼핑 | 후보와 내 옷장 비교, 모자란 옷 찾기 | 겹치는 옷 · 나오는 코디 수 |
| ☰ 메뉴 | 내 코디 · 색 매칭 · 종류 통계 | Provider 공유 상태, 순수 Dart 색 계산 |

## 5. 검증과 고찰

- **테스트**: 추천 규칙 · 쇼핑 판단 · 폼 검증 · 4상태 · 달력 · Repository를 @TESTS@개 테스트로 확인합니다. `flutter test` 통과.
- **실행해 본 곳**: 웹(Chrome)과 iOS 시뮬레이터. 실기기 카메라 촬영과 Android 빌드는 아직 확인하지 못했습니다.
- **실기기**: (제출 때 실기기 설치 사진 + 30초 데모 영상 첨부 예정. 안 되면 에뮬레이터 영상으로 대체)
- **사용자 리뷰** (v2.0 '코디 팔레트' 때 받은 것. 실명 대신 "사용자 A"로 기록)
  - 사용자 A: "옷을 색이랑 같이 보니까 비슷한 옷 찾기 편하다. 색상코드 미리보기 좋음." → 반영: 폼에 실시간 미리보기 유지.
  - 사용자 B: "비슷한 색이랑 어울리는 색이 처음엔 헷갈렸다." → 반영: 매칭 화면에 '비슷한 색 / 어울리는 색' 탭을 나눠 구분.
  - 사용자 C: "종류 통계 재밌다. 옷이 많아지면 목록이 길어질 듯." → 반영: 옷장에 종류 필터 추가.
- **다크패턴 비교**: 옷 추가 폼에서(☰ → 다크패턴 예시 보기) 정보 수신이 미리 체크된 나쁜 예와, 빈 채로 시작하고
  무엇을 · 얼마나 · 끄는 법을 같은 크기로 보여 주는 정직한 버전을 나란히 둡니다. 체크 값은 저장 · 전송하지 않습니다.
- **알려진 한계**
  - 사진에서 읽은 색은 어림값이라, 옷과 배경의 색이 비슷하면 직접 골라야 합니다.
  - 웹에서는 브라우저 보안 규칙(CORS) 때문에 쇼핑몰 링크 대부분과 Pinterest 코디 사진의 색을 읽지 못합니다. 사진을 올리면 됩니다.
  - 인터넷에서 코디 사진을 자동으로 찾아 주지는 않습니다. 사진과 링크는 직접 넣습니다.
  - 기온 예보는 약 2주까지입니다. 그 뒤 날짜는 '예보 없음'으로 적고 서울 평년 기온으로 추천합니다.
  - 하트로 담은 '내 코디'는 메모리에만 있어 앱을 끄면 사라집니다.

### 가상 스토어 페이지 (출시 연습)

- **이름**: 내 옷장
- **부제**: 날씨와 일정에 맞는 오늘의 코디
- **짧은 설명**: 사진으로 옷장을 만들면 날씨와 일정에 맞춰 입을 옷을 추천하고, 사기 전에 내 옷과 맞춰 봐 줘요.
- **스크린샷 3장**: ①[오늘의 코디](docs/screenshots/09_today.png) ②[영감 블록](docs/screenshots/10_inspire.png) ③[기온 달력](docs/screenshots/11_plan.png)

## 6. 실행 방법

준비물: Flutter 3.44+, Node.js 18+.

```bash
# 1) 서버 켜기 (터미널 A) — http://localhost:3000
#    npm run reset: 예시 일정의 날짜를 오늘로 맞춘다 (저장한 내용은 처음 상태로 돌아간다)
cd server && npm i && npm run reset && npm run mock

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
- 날씨: Open-Meteo https://open-meteo.com (CC BY 4.0) · 날씨 코드: WMO 4677
- **AI 사용 기록** (자세한 건 커밋 끝 `AI:` 줄과 `docs/progress.md`)
  - 받아들임: 3층 구조 유지, FutureBuilder 4상태 패턴, redmean 거리 공식.
  - 고침: 어울리는 코디는 처음엔 보색만 제안했는데, 옷이 적을 때 겹치는 문제가 있어 유사색 2개까지 넣고 역할마다 이미 뽑힌 옷은 빼도록 고침.
  - 버림: 상세에 변경 이력까지 두자는 제안은 과제 범위를 넘어서 버림.
  - v2.1에서 받아들임: 날씨 · 일정 · 색을 점수로 합치는 추천 구조, 블록 맞추기. 고침: 추천 이유가 실제와 다른 문장들. 버림: 결과가 거의 없던 무료 이미지 검색 연동.

---

ⓒ 2026 · GAI3008-01 기말 프로젝트 (템플릿: Baryon Labs gai3008-final-starter)
