# 내 옷장 (My Closet)

사진이나 링크로 **내 옷장**을 만들어 두면, **날씨와 일정**에 맞춰 매일 입을 옷을 추천하고,
옷을 사기 전에는 **내 옷장과 맞춰 봐 주는** Flutter 앱입니다.
GAI3008 기말 프로젝트 · Flutter 3.44 · 패키지는 `provider`, `http` 두 개만 썼습니다.

![내 옷장 화면](docs/screenshots/hero.png)

**30초 데모 영상**: [docs/demo.mp4](docs/demo.mp4) (iOS 시뮬레이터에서 녹화)

---

## 1. 앱 소개

옷은 **촬영 · 사진 선택 · 링크(Pinterest, 쇼핑몰, 이미지 주소)** 로 넣습니다. 사진을 넣으면 **배경을 지우고 옷만 오려
스티커**로 만들고 색을 읽어 채웁니다. 두께와 분위기를 고르면 추천에 쓰입니다. 화면은 바탕을 비우고 오린 옷만 크게 보여 줍니다.

- **오늘**: 7일의 날씨(체감 온도 · 바람 · 비)와 일정을 보고 코디를 추천하고 이유를 적습니다. 마음에 들면 '오늘은 이걸로 고정'.
  비 예보가 있으면 **우산 챙기기**를 알리고, **'새 옷으로'** 를 누르면 없는 옷이 섞인 코디와 그 옷을 내 옷과 몇 가지로 **돌려 입는지** 보여 줍니다.
- **옷장**: 오린 옷 모아 보기와 색 띠 보기. **최애** 표시, 옷마다 '언제 입을까요?'로 입을 날을 정할 수 있습니다.
- **영감**: 겉옷 · 윗옷 · 아래옷 · 신발 블록. '다른 추천'은 무작위가 아니라 **그날 날씨에 맞는 순서대로** 보여 줍니다(더우면 겉옷 없이).
- **일정 · 일기**: 기온이 보이는 달력과, 나가기 전 전신 사진을 오려 붙이고 글을 쓰는 **코디 일기**.
  '여행' 일정에는 **가방 싸기**가 있어, 여행지의 날마다 날씨로 코디를 만들고 겉옷 · 바지 · 신발은 돌려 입어 적게 챙기게 합니다.
- **쇼핑**: 갖고 싶은 옷을 링크나 캡처로 넣는 **위시 항아리**. 하나를 누르면 내 옷장과 겹치는지, 몇 벌의 코디가 나오는지 봅니다.
- **☰ 메뉴**: 취향과 자주 가는 곳을 고르는 **내 스타일**, 옷 한 벌에서 시작하는 **옷 하나로 코디**, 라벨 기호와 옷감별 **세탁법**.

## 2. 문제와 목적

> **한 문장**: 옷은 많은데 날씨 · 일정 · 옷장이 따로 있어서, 아침마다 "오늘 뭐 입지"를 처음부터 다시 고민한다.

**근거 — 고객 여정 (내가 겪는 평일 아침)**

| 단계 | 하는 일 | 드는 생각 | 기분 | 앱이 돕는 곳 |
|---|---|---|---|---|
| 1. 일어남 | 날씨 앱을 켠다 | "9도면 뭘 입어야 하지?" | 보통 | 오늘: 기온을 옷으로 바꿔 말해 줌 |
| 2. 일정 떠올리기 | 달력을 본다 | "발표가 있네, 편하게는 못 입겠다" | 보통 | 일정 종류가 옷 분위기를 정함 |
| **3. 옷장 뒤지기** | 꺼냈다 넣었다 한다 | **"있는 줄 알았는데 안 보여"** | **최저점** | 옷장: 가진 옷이 한눈에, 추천 한 벌 |
| 4. 나감 | 거울을 한 번 본다 | "어제랑 비슷한가?" | 보통 | 일기: 입은 날이 남음 |
| 5. 살 때 | 쇼핑 앱에서 본다 | "비슷한 거 있던 것 같은데" | 낮음 | 쇼핑: 내 옷과 겹치는지 알려 줌 |

최저점인 3단계를 줄이려고 **옷장 · 날씨 · 일정을 한곳에 모아** 입을 옷을 바로 고르게 하고,
5단계에서는 사기 전에 내 옷과 맞춰 보게 했다. 사용자 리뷰는 [5장](#5-검증과-고찰)에 있다.

이뤘는지 판단하는 기준: ①옷과 일정을 추가 · 수정하면 서버에 남는다 ②기온과 일정 종류가 바뀌면 추천도 바뀌고 이유가
함께 나온다 ③추천이나 블록에서 고른 코디를 그날 입을 옷으로 고정할 수 있다 ④살 옷이 내 옷과 겹치면 알려 준다
⑤입은 날의 사진과 글이 일기로 남는다.

## 3. 사용 기술

| 영역 | 쓴 것 | 어느 파일 |
|---|---|---|
| 앱 | Flutter 3.44 · Dart 3 · Material 3 | `lib/` 전체 |
| 상태 공유 | `provider` + `ChangeNotifier` | `lib/viewmodels/` (옷 · 일정 · 날씨 · 영감 · 위시 · 일기 · 설정) |
| 네트워크 | `http` + `Future` · async/await | `lib/data/*_repository.dart` (GET · POST · PATCH · DELETE) |
| 서버 | json-server 0.17.4 | `server/` (`/items` `/plans` `/looks` `/profile` `/diary`) |
| 추천 계산 | 순수 Dart | `lib/logic/` (`outfit` 추천 · `recommend_blocks` 영감 순서 · `shopping` 쇼핑 · `buy_look` 새 옷과 돌려 입기 · `pack` 가방 싸기) |
| 색 계산 | 순수 Dart (redmean 거리 · HSL 색상환) | `lib/widgets/color_match.dart` |
| 날씨 (읽기만) | Open-Meteo 공개 예보, API 키 없음 | `lib/data/weather_repository.dart` |
| 사진 | iOS · Android 네이티브 코드와 웹 파일 선택을 직접 연결 | `lib/data/photo_picker*.dart` |
| 배경 지우기 | iPhone은 Vision(기기 안에서 처리), 그 밖에는 직접 만든 순수 Dart 계산 | `ios/Runner/AppDelegate.swift` · `lib/data/photo_cutout.dart` |
| 테스트 | `flutter_test` + 가짜 Repository | `test/` |

**수업의 최소 기술 4가지를 쓴 곳**

| 기술 | 예 |
|---|---|
| `Future` · async/await | `lib/data/item_repository.dart` — 서버 읽기 · 쓰기와 5초 제한 |
| `StatelessWidget` / `StatefulWidget` | 옷 스티커 `ItemPicture`는 받은 값만 그려 Stateless, 옷 추가 폼 `ItemFormScreen`은 입력 중인 값이 바뀌어 Stateful (이유를 클래스 위에 한 줄로 적음) |
| `Form` · 입력 검증 | `lib/screens/item_form_screen.dart` · `plan_form_screen.dart` |
| `FutureBuilder` | `lib/screens/item_list_screen.dart` — 로딩 · 오류 · 빈 · 데이터 |

내 데이터를 저장하는 서버는 json-server 하나입니다. 날씨 서버에는 고른 도시의 좌표만 보내고 위치 권한은 쓰지 않습니다.
사진은 외부로 보내지 않고 기기와 내 json-server에만 저장합니다.
추천은 AI가 아니라 정해 둔 규칙으로 계산하므로, 화면의 이유는 실제 계산 결과입니다.

## 4. 설계와 구현

**3층 구조** — 화면은 서버를 모르고 ViewModel에만 요청한다. 서버와 통신하는 곳은 Repository뿐이라,
테스트와 데모 모드에서는 Repository만 가짜로 바꿔 끼운다.

```mermaid
flowchart LR
  subgraph 화면["화면 · lib/screens"]
    S1[오늘 · 옷장 · 영감 · 일정/일기 · 쇼핑]
  end
  subgraph 상태["ViewModel · lib/viewmodels (Provider)"]
    V1[Item · Plan · Look · Diary · Wish · Settings]
    V2[Weather]
  end
  subgraph 데이터["Repository · lib/data"]
    R1[Item · Plan · Look · Diary · Profile]
    R2[Weather]
  end
  L[계산 · lib/logic<br/>추천 · 쇼핑 · 블록<br/>순수 함수]
  DB[(json-server<br/>db.json)]
  OM[(Open-Meteo<br/>읽기만)]
  S1 -- 요청 --> V1 -- 요청 --> R1 -- GET · POST · PATCH · DELETE --> DB
  S1 --> V2 --> R2 --> OM
  V1 -. notifyListeners .-> S1
  S1 -- 옷 · 날씨 · 일정 --> L -- 추천과 이유 --> S1
```

**데이터 흐름 뷰** (예: 오늘의 코디를 고정할 때)

```mermaid
flowchart LR
  A["① 가져오기<br/>/items · /plans · 날씨 GET"] --> B["② 정리<br/>fromJson, 틀린 항목은 버림"]
  B --> C["③ 가공<br/>recommendOutfits()<br/>두께 · 바람 · 비 · 분위기 · 색"]
  C --> D["④ 보여 주기<br/>스티커 콜라주 + 이유"]
  D --> E["⑤ 쓰기<br/>이걸로 고정 → /plans PATCH<br/>일정이 없으면 POST"]
  E --> F["⑥ 공유<br/>notifyListeners()<br/>오늘 · 일정 탭이 함께 바뀜"]
```

**화면 흐름**

| 화면 | 하는 일 | 핵심 요소 |
|---|---|---|
| 오늘 | 날씨 + 일정 → 코디 추천, 옷 하나만 바꾸기, 별로예요, 고정 · 풀기, 내 옷으로 / 새 옷으로 | 추천 이유, 우산 알림, 예보 실패 시 평년 기온 안내 |
| 옷장 | 오린 옷 / 색 띠 두 가지 모습, 종류 필터, 최애 | FutureBuilder 4상태(로딩 · 오류 · 빈 · 데이터) |
| 옷 상세 | 색 · 메모 · 입을 날 정하기 · AI 코디 팁(예시) | Provider 공유, Hero 전환 |
| 옷 추가/수정 | 사진 · 링크, 배경 지우기, 색 읽기, 검증 → POST/PATCH | Form 검증, 다크패턴 비교 |
| 영감 | 날씨 추천 순서대로 블록 넘기기, 사진 따라 입기 | 블록마다 고정, 동작 줄이기 |
| 일정 · 일정 폼 | 기온 달력, 시각 · 종류 · 도시 | Form 검증 → POST/PATCH/DELETE |
| 같이 고르기 | 초대장(드레스코드 · 옷차림)이나 내 옷장을 메시지로 보내고, 받은 초대에 맞는 코디를 내 옷장에서 고르기 | 서버 없이 글자로 주고받기, 옷 하나만 바꾸기 |
| 가방 싸기 | 여행지 날씨로 챙길 옷과 날마다의 코디, 챙긴 것 표시 | 표시할 때마다 PATCH, 돌려 입기 계산 |
| 코디 일기 | 전신 사진 오려 붙이기, 글, 종이 색 · 배치 바꾸기 | 끌기 · 확대 · 돌리기, 되돌리기 |
| 쇼핑 | 위시 항아리, 내 옷장과 비교, 모자란 옷 찾기 | 링크 · 캡처 → 옷 한 벌씩 오리기 |
| ☰ 메뉴 | 같이 고르기 · 내 스타일(여성 / 남성 / 공용) · 옷 하나로 코디 · 세탁법 · 최애 · 색 매칭 · 종류 통계 | Provider 공유 상태, 순수 Dart 색 계산 |

**움직임 하나와 이유** — 옷장의 작은 옷이 상세의 큰 옷으로 이어지는 Hero 전환.
**왜 움직이나: 방금 누른 옷이 어디로 갔는지 눈으로 따라가게 하려고.** 기기의 '동작 줄이기(Reduce Motion)'가 켜져 있으면
날아가지 않고 바로 바뀐다(`lib/widgets/motion.dart`, ☰ 메뉴의 스위치로도 확인). 다른 움직임에도 같은 규칙과 이유 주석을 두었다.

## 5. 검증과 고찰

- **테스트**: 추천 규칙 · 쇼핑 판단 · 폼 검증 · 4상태 · 달력 · Repository를 662개 테스트로 확인합니다. `flutter test` 통과.
- **실행해 본 곳**: 웹(Chrome)과 iOS 시뮬레이터. 실기기 카메라 촬영과 Android 빌드는 아직 확인하지 못했습니다.
- **데모 영상**: [docs/demo.mp4](docs/demo.mp4) — iOS 시뮬레이터에서 녹화했습니다. 실기기 설치 사진은 아직 없습니다.
- **사용자 리뷰** (이전 버전 '코디 팔레트'(태그 `v2.0-codi-palette`) 때 받은 것. 실명 대신 "사용자 A"로 기록)
  - 사용자 A: "옷을 색이랑 같이 보니까 비슷한 옷 찾기 편하다. 색상코드 미리보기 좋음." → 반영: 폼에 실시간 미리보기 유지.
  - 사용자 B: "비슷한 색이랑 어울리는 색이 처음엔 헷갈렸다." → 반영: 매칭 화면에 '비슷한 색 / 어울리는 색' 탭을 나눠 구분.
  - 사용자 C: "종류 통계 재밌다. 옷이 많아지면 목록이 길어질 듯." → 반영: 옷장에 종류 필터 추가.
- **AI 점검** (12/23, 사람의 리뷰가 아닙니다. AI 셋이 역할을 나눠 확인하고 적은 것입니다)

  | 맡은 일 | 확인한 방법 | 한 줄 평 | 반영 |
  |---|---|---|---|
  | 첫 사용 | iOS 시뮬레이터에서 직접 눌러 봄 | "옷 바꾸기는 쉬운데 안내가 안 보여요" (7.5/10) | 안내를 단추 위로 올리고, 틀린 조사를 고침 |
  | 옷차림 | 기온 · 자리별 추천 78벌을 출력해 확인 | "겨울 코디는 탄탄, 남성 레드 코디는 아쉬움" (7/10) | 남성 추천에서 겉옷이 빠지던 것을 고침 |
  | 안정성 | 코드 · 상태 화면 · 테스트 2개 파일 확인 | "오류 안내는 친절, 서버 꺼지면 옷장은 못 봄" (8/10) | 아래 '알려진 한계'에 적음 |
- **다크패턴 1개와 정직한 버전** — 유형: **미리 체크된 선택** (☰ → 다크패턴 예시 보기 → 옷 추가 폼 맨 아래)

  | | 다크패턴 예시 | 정직한 버전 |
  |---|---|---|
  | 처음 상태 | 이미 체크됨 | 비어 있음 |
  | 글자 | 작고 흐린 회색 | 제목과 같은 크기 · 진하기 |
  | 알려 주는 것 | '혜택 및 제휴 브랜드 정보' | 주 1회, 언제든 끌 수 있음 |
  | 결과 | 읽지 않고 저장하면 동의한 셈이 된다 | 원하는 사람만 고른다 |

  왜 속는가: 사람은 처음 값을 잘 바꾸지 않는다. '고르지 않은 것'을 '동의한 것'으로 바꾸는 설계다. 학습용이라 체크 값은 어디에도 저장 · 전송하지 않는다.
- **알려진 한계**
  - 옷장은 서버에서 읽습니다. 서버가 꺼진 채 앱을 켜면 내 옷 대신 오류 화면과 '다시 시도'가 나옵니다.
  - 예시 옷장에는 남성용 빨간 옷과 여름 정장 윗옷이 없어, 그런 날의 추천은 드레스코드나 날씨에 덜 맞을 수 있습니다.
  - 사진에서 읽은 색은 어림값이라, 옷과 배경의 색이 비슷하면 직접 골라야 합니다.
  - 웹에서는 브라우저 보안 규칙(CORS) 때문에 쇼핑몰 링크 대부분과 Pinterest 코디 사진의 색을 읽지 못합니다. 사진을 올리면 됩니다.
  - 인터넷에서 코디 사진을 자동으로 찾아 주지는 않습니다. 사진과 링크는 직접 넣습니다.
  - 기온 예보는 약 2주까지입니다. 그 뒤 날짜는 '예보 없음'으로 적고 서울 평년 기온으로 추천합니다.
  - 배경이 복잡하거나 옷과 배경의 색이 비슷하면 오리지 못합니다. 그때는 원래 사진을 그대로 씁니다. iPhone(iOS 17 이상)이 가장 깨끗하게 오립니다.
  - 쇼핑몰이 외부 접속을 막으면 링크만으로는 사진을 못 가져옵니다. 그때는 캡처를 올리라고 안내합니다.

### 화면 상태와 서버 읽기 · 쓰기

| 로딩 | 오류 | 빈 | 데이터 |
|---|---|---|---|
| ![로딩](docs/screenshots/08_state_loading.png) | ![오류](docs/screenshots/06_state_error.png) | ![빈](docs/screenshots/07_state_empty.png) | ![데이터](docs/screenshots/01_list_data.png) |

| 폼 검증 | POST 뒤 (위시에 담기) | PATCH 뒤 (최애 표시) | 다크패턴과 정직한 버전 |
|---|---|---|---|
| ![폼 검증](docs/screenshots/03_form_validation.png) | ![POST 뒤](docs/screenshots/05_after_post.png) | ![PATCH 뒤](docs/screenshots/05b_after_patch.png) | ![다크패턴](docs/screenshots/04_form_darkpattern.png) |

### 가상 스토어 페이지 (출시 연습)

- **이름**: 내 옷장
- **부제**: 날씨와 일정에 맞는 오늘의 코디
- **짧은 설명**: 사진으로 옷장을 만들면 날씨와 일정에 맞춰 입을 옷을 추천하고, 갖고 싶은 옷은 항아리에 모아 내 옷과 맞춰 봐 줘요.
- **스크린샷**

| 오늘 | 옷장 | 영감 |
|---|---|---|
| ![오늘](docs/screenshots/09_today.png) | ![옷장](docs/screenshots/12_closet.png) | ![영감](docs/screenshots/10_inspire.png) |

| 일정 | 코디 일기 | 위시 항아리 |
|---|---|---|
| ![일정](docs/screenshots/11_plan.png) | ![코디 일기](docs/screenshots/13_diary.png) | ![위시 항아리](docs/screenshots/14_wish_jar.png) |

| 새 옷 하나로 돌려 입기 | 여행 가방 싸기 | 옷 하나로 코디 |
|---|---|---|
| ![돌려 입기](docs/screenshots/16_reuse.png) | ![가방 싸기](docs/screenshots/17_pack.png) | ![옷 하나로 코디](docs/screenshots/18_style_one.png) |

| 받은 초대에 맞는 코디 |
|---|
| <img src="docs/screenshots/21_invite.png" alt="초대장" width="33%"> |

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
- **예시 사진** (`assets/closet/`, 모두 배경을 지우고 크기를 줄였고, 옷은 빛과 주름을 보정했습니다)
  - 신발 · 가방 · 모자 · 머플러 등 소품: Amazon Berkeley Objects, © Amazon.com, [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) https://amazon-berkeley-objects.s3.amazonaws.com/index.html
  - 옷: clothing-dataset (CC0) https://github.com/alexeygrigorev/clothing-dataset · 고화질 원본 https://www.kaggle.com/datasets/agrigorev/clothing-dataset-full
  - 예시일 뿐 파는 상품이 아니며, 예시 위시의 가격도 지어낸 값입니다.
- **AI 사용 기록** (자세한 건 커밋 끝 `AI:` 줄과 `docs/progress.md`)
  - 받아들임: 3층 구조 유지, FutureBuilder 4상태 패턴, redmean 거리 공식.
  - 고침: 어울리는 코디는 처음엔 보색만 제안했는데, 옷이 적을 때 겹치는 문제가 있어 유사색 2개까지 넣고 역할마다 이미 뽑힌 옷은 빼도록 고침.
  - 버림: 상세에 변경 이력까지 두자는 제안은 과제 범위를 넘어서 버림.
  - v2.1에서 받아들임: 날씨 · 일정 · 색을 점수로 합치는 추천 구조, 블록 맞추기. 고침: 추천 이유가 실제와 다른 문장들. 무작위 섞기를 날씨 추천 순서로 바꿈. 버림: 결과가 거의 없던 무료 이미지 검색 연동.
  - 마지막 단계에서 받아들임: 한 가지만 새 옷으로 바꿔 보는 조합, 필요한 종류만 더 넣는 가방 계산. 고침: 저장 버튼을 빨리 두 번 누르면 두 번 담기던 버그. 버림: 값을 모르는 옷에 가격을 지어 붙이는 안, 서버가 필요한 푸시 알림.

---

ⓒ 2026 · GAI3008-01 기말 프로젝트 (템플릿: Baryon Labs gai3008-final-starter)
