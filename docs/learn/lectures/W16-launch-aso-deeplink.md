# 16주 마지막 강의: 앱 출시 · 홍보(ASO · 딥링크)와 모바일 앱의 세계

> [주차별 강의자료](README.md) | [학습 자료 지도](../README.md) | [앱 출시 자료](../app-release.md) | [제출 체크리스트](../../guide/submission-checklist.md)
>
> 슬라이드 PDF: [W16-launch-aso-deeplink.pdf](W16-launch-aso-deeplink.pdf) · 2026-12-17(목) · 150분

한 학기 동안 앱을 만들고 다듬었습니다. 마지막 강의에서는 앱을 만든 다음의 일을 봅니다. 사람들이 스토어에서 내 앱을 찾고, 설치하고, 링크 하나로 원하는 화면에 바로 들어오게 하는 방법입니다. 실제 스토어에 올리지는 않습니다. 대신 12/23 최종 제출의 발표 영상 "알리기" 구간에 넣을 출시 · 홍보 계획 1장을 만드는 것으로 끝납니다.

예시 앱은 이 템플릿의 장소 목록 앱을 "같이가자"라는 이름으로 부릅니다. 친구와 같이 가고 싶은 곳을 모으고, 별점과 메모를 남기는 앱입니다. 실습에서는 각자 자기 기말 앱으로 바꿔 씁니다.

- 숫자에는 모두 출처와 기준 기간을 붙였습니다. 정책 수치(글자 수 제한 등)는 공식 문서에서 2026-12-10에 확인했습니다. 스토어 정책은 자주 바뀌니 실제로 등록할 때는 링크를 다시 열어 보세요.
- 12주(출시 전략 초안)와 14주(가상 스토어 페이지)에서 다룬 내용은 짧게 이어받고, 그 위에 공식 문서 근거와 딥링크를 더했습니다.

## 오늘의 목표

1. 플랫폼 · 스토어 · 수익 모델 · AARRR로 모바일 앱 생태계를 설명하고, 그 안에서 내 Flutter 앱이 어디에 서는지 한 문장으로 말한다.
2. 내 기말 앱의 스토어 등록정보 초안(이름 · 부제/짧은 설명 · 키워드 · 스크린샷 캡션 3개)을 공식 글자 수 제한 안에서 쓴다.
3. 딥링크 · 유니버설 링크 · 앱 링크 · 지연 딥링크의 차이를 설명하고, 홍보 링크 하나가 웹 → 스토어 → 앱 화면까지 이어지는 흐름을 그림으로 그린다.

## 150분 구성

| 시간 | 블록 | 내용 | 남길 것 |
|---|---|---|---|
| 0:00–0:10 | 오프닝 | 한 학기 돌아보기(만들기 → 다듬기 → 알리기) | — |
| 0:10–0:35 | 1. 모바일 앱의 세계 | 플랫폼 · 스토어 · 수익 모델 · 앱/웹/PWA · AARRR | 내 앱의 AARRR 한 줄씩 |
| 0:35–1:10 | 2. ASO + 실습 ① | 검색 순위 요인 · 글자 수 · 그림 · 평점 · 현지화 · A/B 테스트 | 스토어 등록정보 초안 |
| 1:10–1:20 | 휴식 | | |
| 1:20–1:45 | 3. 홍보 + 실습 ② | 캠페인 · 채널 · 30초 영상 · 측정 · 하지 말 것 | 캠페인 표 |
| 1:45–2:15 | 4. 딥링크 | 개념 4가지 · 웹 → 앱 흐름 · Dynamic Links 종료 · Flutter 문서 | 링크 설계 3줄 |
| 2:15–2:30 | 5. 마무리 | 12/23 제출과 연결 · 학기 이후 공부 지도 | 출시 · 홍보 계획 1장 |

---

## 1. 모바일 앱의 세계

### 목표

내 앱이 들어갈 시장을 숫자와 구조로 본다. "누가, 어디서, 어떻게 돈을 내고 쓰는가"를 설명할 수 있으면 된다.

### 플랫폼: Android와 iOS

| 지역 | Android | iOS | 기준 | 출처 |
|---|---|---|---|---|
| 전 세계 | 71.99% | 27.98% | 2026년 11월 | [StatCounter](https://gs.statcounter.com/os-market-share/mobile/worldwide) |
| 대한민국 | 55.44% | 44.55% | 2026년 11월 | [StatCounter](https://gs.statcounter.com/os-market-share/mobile/south-korea) |
| 대한민국 | 76.17% | 23.47% | 2025년 연간 | 같은 페이지(연간 보기) |

StatCounter는 웹 페이지 조회를 표본으로 세기 때문에 판매 대수나 설치 대수 점유율과는 다릅니다. 한국의 iOS 비중은 2025년 연간 23.47%에서 2026년 11월 44.55%로 크게 달라졌습니다. 한 달 값만 보고 결론을 내리지 말고, 연간 값과 함께 보세요. 어느 쪽이든 한국에서는 두 플랫폼을 모두 무시할 수 없고, 코드 하나로 둘 다 내는 Flutter를 이 수업에서 쓴 이유가 여기 있습니다.

### 스토어 생태계

| 숫자 | 기준 | 출처 |
|---|---|---|
| App Store 생태계에서 개발자가 올린 거래 · 매출 1.4조 달러 이상. 그중 90% 이상은 Apple에 수수료를 내지 않은 거래(실물 상품 · 서비스, 광고 등) | 2025년 | [Apple Newsroom, 2026-06-04](https://www.apple.com/newsroom/2026/06/app-store-ecosystem-reaches-1-point-4-trillion-usd-as-developers-thrive-globally/) |
| App Store 앱 2,172,472개, 앱 심사 제출 9,100,620건 중 2,093,244건 거절 | 2025 투명성 보고서 | [Apple App Store Transparency Report 2025](https://www.apple.com/legal/app-store/transparency/2025/) |
| App Store가 막은 가짜 평점 · 리뷰 약 1억 9,500만 건, 사기 거래 22억 달러 이상 | 2025년 | [Apple Newsroom, 2026-05-20](https://www.apple.com/newsroom/2026/05/the-app-store-stopped-over-2-point-2-billion-usd-in-fraudulent-transactions-in-2025/) |
| Google Play가 정책 위반으로 게시를 막은 앱 175만 개 이상, 정지한 악성 개발자 계정 8만 개 이상 | 2025년 | [Google 블로그, 2026-02-19](https://blog.google/products-and-platforms/platforms/google-play/how-we-kept-google-play-safe-in-2025/) |
| 앱 · 게임 소비자 지출(iOS + Google Play) 1,670억 달러. 앱이 게임보다 처음으로 더 많이 벌었음 | 2025년 | [Sensor Tower 보도자료, 2026-01-21](https://sensortower.com/press/press-release-boosted-by-gen-ai-services-consumers-spent-more-money-in-apps-than-games-for-first-time) |

한국 시장은 정부 실태조사로 볼 수 있습니다. 방송미디어통신위원회와 KISA의 「2025년 기준 앱 마켓 시장 실태조사」([보도자료 PDF, 2026-11-25](https://eiec.kdi.re.kr/policy/callDownload.do?num=290129&filenum=1), [KDI 경제정보센터 게시](https://eiec.kdi.re.kr/policy/materialView.do?num=290129)) 결과입니다.

- 국내 앱 마켓 거래액은 약 10조 5,925억 원으로, 2024년 9조 6,822억 원보다 약 9% 늘었습니다.
- 개발자 1,500개 사가 답한 매출 비중은 구글플레이 65.3%, 앱스토어 26.5%, 원스토어 5.1%, 갤럭시스토어 3.1%입니다. 마켓 사업자의 매출 자료가 아니라 개발자 설문에서 나온 비중입니다.
- 원스토어는 한국에서 만든 앱 마켓입니다. 공식 개발자 문서에 기본 수수료 20%, 구독 10% 같은 요율이 나와 있습니다([원스토어 수수료 정책](https://onestore-dev.gitbook.io/dev/docs/payment/service_fee/korea)).

```mermaid
mindmap
  root((모바일 앱의 세계))
    플랫폼
      Android
      iOS
    스토어
      Google Play
      App Store
      원스토어 · 갤럭시스토어
    수익 모델
      유료 다운로드
      인앱 결제
      구독
      광고
    만드는 방법
      네이티브 Kotlin · Swift
      크로스플랫폼 Flutter
      웹 · PWA
    앱의 생애
      획득
      활성
      유지
      수익
      추천
```

### 수익 모델 4가지와 수수료

| 모델 | 어떻게 버나 | 잘 맞는 앱 | 주의할 점 |
|---|---|---|---|
| 유료 다운로드 | 설치할 때 한 번 낸다 | 전문 도구, 게임 | 써 보기 전에 돈을 내야 해서 설치가 적다 |
| 인앱 결제 | 앱 안에서 아이템 · 기능을 산다 | 게임, 편집 앱 | 결제 유도가 지나치면 다크패턴이 된다 |
| 구독 | 매달 · 매년 낸다 | 콘텐츠, 생산성, AI 서비스 | 해지 경로를 숨기면 안 된다(기말 강조 ④) |
| 광고 | 보는 사람 수로 번다 | 무료 앱, 유틸리티 | 광고가 화면을 가리면 리뷰가 나빠진다 |

스토어 수수료는 공식 문서에서 확인합니다. Apple은 직전 연도 수익이 100만 달러 이하인 개발자에게 15%를 적용합니다([App Store Small Business Program](https://developer.apple.com/app-store/small-business-program/)). Google Play는 한국을 포함한 지역에서 연 매출 첫 100만 달러까지 15%, 자동 갱신 구독은 15%이고, 2026년부터 미국 · 유럽 · 일본 등 일부 지역에 새 요율을 차례로 적용하고 있습니다([Play Console 고객센터: 서비스 수수료](https://support.google.com/googleplay/android-developer/answer/112622)). 요율은 지역과 날짜에 따라 다르니 쓸 때마다 다시 확인하세요.

### 앱 · 웹 · PWA · 크로스플랫폼

| 방식 | 장점 | 약점 | 예 |
|---|---|---|---|
| 네이티브(Kotlin · Swift) | 플랫폼 기능을 가장 먼저, 가장 깊게 쓴다 | 플랫폼마다 따로 만든다 | 카메라 · 센서 중심 앱 |
| 크로스플랫폼(Flutter) | 코드 하나로 Android · iOS · 웹 · 데스크톱 | 아주 새로운 플랫폼 기능은 플러그인을 기다리기도 한다 | 이 수업의 기말 앱 |
| 웹 | 설치 없이 링크로 바로 연다 | 스토어 검색에 안 나온다, 기기 기능 제한 | 랜딩 페이지 |
| PWA(설치형 웹 앱) | 웹인데 홈 화면에 설치되고 오프라인도 된다 | 브라우저 · OS마다 지원 범위가 다르다 | 간단한 서비스 |

Flutter가 지원하는 플랫폼과 버전은 [Supported deployment platforms](https://docs.flutter.dev/reference/supported-platforms)에 있습니다. PWA는 [web.dev: What are Progressive Web Apps?](https://web.dev/articles/what-are-pwas)와 [MDN: 프로그레시브 웹 앱](https://developer.mozilla.org/ko/docs/Web/Progressive_web_apps)을 보세요. 이 템플릿도 `flutter build web`으로 웹 데모를 만들 수 있으니, 같은 코드가 앱과 웹 양쪽에 서는 셈입니다.

### 앱의 생애: AARRR

데이브 매클루어(Dave McClure)가 2007년 발표 「Startup Metrics for Pirates」에서 제안한 다섯 단계입니다([발표 슬라이드, SlideShare](https://www.slideshare.net/dmc500hats/startup-metrics-for-pirates-long-version)). 앞 글자를 따서 AARRR이라 부릅니다. 이 강의는 출시를 앞에 붙여 여섯 칸으로 봅니다.

```mermaid
flowchart TB
  L["출시<br/>스토어에 올라간다"] --> A1["획득 Acquisition<br/>스토어 · 링크로 찾아온다"]
  A1 --> A2["활성 Activation<br/>첫 사용에서 가치를 느낀다"]
  A2 --> R1["유지 Retention<br/>다음 날 · 다음 주에 다시 연다"]
  R1 --> R2["수익 Revenue<br/>결제 · 구독 · 광고"]
  R2 --> R3["추천 Referral<br/>친구에게 링크를 보낸다"]
  R3 -.->|"공유 링크 = 딥링크"| A1
```

단계마다 사람이 줄어듭니다. 그래서 각 단계에 무엇을 할지가 오늘 강의의 나머지와 이어집니다. 획득은 2절(ASO)과 3절(홍보), 추천에서 다시 획득으로 돌아오는 화살표는 4절(딥링크)입니다.

### 생각해 볼 질문

- 내 기말 앱의 AARRR을 한 줄씩 써 보세요. 예: "같이가자"의 활성은 "가고 싶은 곳 1개를 저장했다", 추천은 "친구에게 목록 링크를 보냈다".
- 내 앱은 앱이어야 하나요, 웹이어도 되나요? 이유 한 줄.

---

## 2. ASO: 스토어에서 찾게 하고, 고르게 하기

### 목표

ASO(App Store Optimization, 앱스토어 최적화)는 스토어 검색에서 내 앱이 보이게 하고(찾게 하기), 상세 페이지에서 설치를 누르게 하는(고르게 하기) 일이다. 공식 문서가 말하는 순위 요인과 글자 수 제한을 지키며 등록정보 초안을 쓴다.

```mermaid
flowchart LR
  subgraph 찾게하기["찾게 하기 (검색 순위)"]
    T["텍스트 관련성<br/>이름 · 부제 · 키워드 · 카테고리"]
    U["사용자 반응<br/>다운로드 · 평점 · 리뷰"]
  end
  subgraph 고르게하기["고르게 하기 (전환)"]
    I["아이콘"]
    S["스크린샷 · 영상"]
    D["설명 · 평점"]
  end
  T --> V["검색 결과에 보임"]
  U --> V
  V --> P["상세 페이지 방문"]
  I --> P
  P --> S --> D --> N["설치"]
  N -.->|"설치 · 평점이 쌓이면 순위에 반영"| U
```

### 스토어가 직접 밝힌 순위 요인

- App Store: "검색 결과는 텍스트 관련성(앱 이름, 부제, 키워드, 기본 카테고리)과 사용자 행동(다운로드, 평점과 리뷰 등)을 포함한 여러 요인으로 정해진다." 프로모션 텍스트는 검색 순위에 영향을 주지 않는다고도 적혀 있습니다([Apple: App Store search](https://developer.apple.com/app-store/search/)).
- Google Play: "평점, 리뷰, 다운로드 수 등 다양한 요인이 함께 작용하여 앱의 순위가 결정된다." 가중치는 공개하지 않습니다([Play Console 고객센터: 앱 검색 · 발견](https://support.google.com/googleplay/android-developer/answer/4448378?hl=ko)).

순위를 올려 준다는 외부 서비스의 "비법"보다 이 두 문장이 먼저입니다. 관련 있는 단어를 정확한 자리에 쓰고, 써 본 사람이 좋은 평가를 남기게 하는 것이 전부입니다.

### 글자 수 제한 (공식 문서, 2026-12-10 확인)

| 항목 | App Store | Google Play |
|---|---|---|
| 이름 | 2~30자 ([App information](https://developer.apple.com/help/app-store-connect/reference/app-information/app-information)) | 30자 ([등록정보 가이드](https://support.google.com/googleplay/android-developer/answer/9859152?hl=ko)) |
| 이름 아래 한 줄 | 부제 30자 (같은 문서) | 간단한 설명 80자 (같은 문서) |
| 키워드 | 키워드 필드 100바이트, 쉼표로 구분, 다른 앱 · 회사 이름 금지 ([Platform version information](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information)) | 따로 없음. 이름 · 설명의 단어가 검색에 쓰인다 |
| 긴 설명 | 4,000자 (같은 문서) | 자세한 설명 4,000자 |
| 수시로 바꾸는 문구 | 프로모션 텍스트 170자, 심사 없이 수정 가능, 순위에는 영향 없음 | — |
| 스크린샷 | 기기 크기별 1~10장 ([Screenshot specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications)) | 기기 유형별 최대 8장, 휴대전화 2~8장 ([미리보기 애셋](https://support.google.com/googleplay/android-developer/answer/9866151?hl=ko)) |
| 영상 | 앱 미리보기 최대 3개, 15~30초 ([App preview specifications](https://developer.apple.com/help/app-store-connect/reference/app-information/app-preview-specifications)) | YouTube 동영상 링크 |
| 아이콘 · 그래픽 | 앱 바이너리 안의 아이콘 | 아이콘 512x512 PNG, 그래픽 이미지 1024x500 |

Google Play의 한국어 문서는 "글자 수 제한은 전각 및 반각 모두에 적용된다"고 적어 한글도 한 글자로 셉니다. Apple 키워드 필드는 글자가 아니라 바이트로 세는데, 한글 한 글자가 몇 바이트로 계산되는지는 공식 문서에서 찾지 못했습니다. 한글은 UTF-8에서 보통 3바이트라 영어보다 금방 찹니다. 실제 입력란의 남은 글자 표시로 확인하세요.

### 아이콘 · 스크린샷 · 영상

- 아이콘: 작게 줄였을 때도 알아볼 모양 하나. 글자를 넣으면 작은 크기에서 안 읽힙니다.
- 스크린샷: 첫 장에 앱의 가치를 한 문장으로 보입니다. 실제 앱 화면만 쓰고, 개인정보는 가립니다(14주 가상 스토어 페이지 기준과 같음).
- 영상: 소리 없이 봐도 이해되게 자막을 넣습니다. 기말의 30초 실기기 데모 영상을 그대로 다듬어 쓰면 됩니다.
- 스토어 문구에 순위 · 가격 · "1위" 같은 표현을 넣으면 Google Play 메타데이터 정책에 걸립니다([메타데이터 정책](https://support.google.com/googleplay/android-developer/answer/9898842?hl=ko)).

### 평점과 리뷰

- 앱 안에서 평점을 묻는 창은 스토어가 제공하는 API로만 띄웁니다. Apple은 같은 사용자에게 365일 동안 최대 3번까지만 창을 보여 줍니다([Requesting App Store reviews](https://developer.apple.com/documentation/storekit/requesting-app-store-reviews)). Google Play도 할당량이 있고, 버튼을 눌러 리뷰 창을 띄우는 방식은 쓰지 말라고 합니다([In-App Review API](https://developer.android.com/guide/playcore/in-app-review)).
- 언제 물을까: 사용자가 일을 하나 끝낸 순간(예: "같이가자"에서 장소를 저장한 직후)이 좋고, 첫 실행이나 오류 직후는 나쁩니다.
- Flutter에서는 [in_app_review](https://pub.dev/packages/in_app_review) 패키지가 두 스토어의 API를 감쌉니다. 이 수업 템플릿에는 넣지 않습니다(수업 범위 패키지는 provider · http 두 개).
- 리뷰에는 답글을 달 수 있습니다. 리뷰 하나에 공개 답글 하나이고, 나중에 고칠 수 있습니다([App Store Connect](https://developer.apple.com/help/app-store-connect/monitor-ratings-and-reviews/respond-to-reviews), [Play Console](https://support.google.com/googleplay/android-developer/answer/138230?hl=ko)). 기말의 사용자 리뷰 기록(반영 · 보류 · 안 함)이 바로 이 연습입니다.

### 현지화

App Store Connect는 50개 언어 · 로캘로 등록정보를 따로 쓸 수 있고([App Store localizations](https://developer.apple.com/help/app-store-connect/reference/app-store-localizations)), Play Console도 등록정보 번역을 지원합니다([번역 · 현지화](https://support.google.com/googleplay/android-developer/answer/9844778?hl=ko)). 현지화는 번역만이 아닙니다. 그 나라 사람이 검색할 단어로 키워드를 다시 고르고, 스크린샷 문구도 바꿉니다.

### A/B 테스트와 맞춤 페이지

| 기능 | 스토어 | 무엇을 바꿔 보나 | 공식 문서 |
|---|---|---|---|
| 스토어 등록정보 실험 | Google Play | 아이콘 · 그래픽 이미지 · 스크린샷, 현지화 실험은 설명까지(최대 5개 언어). 변형 최대 2개 | [스토어 등록정보 실험](https://support.google.com/googleplay/android-developer/answer/6227309?hl=ko) |
| 제품 페이지 최적화 | App Store | 아이콘 · 스크린샷 · 미리보기. 처리군 최대 3개, 한 번에 1개 테스트, 최대 90일 | [Product page optimization](https://developer.apple.com/app-store/product-page-optimization/) |
| 맞춤 제품 페이지 | App Store | 광고 · 캠페인마다 다른 스크린샷 · 문구. 앱당 최대 70개, 페이지마다 딥링크 지정(iOS 18 이상) | [Custom product pages](https://developer.apple.com/app-store/custom-product-pages/), [개수 70개 안내](https://developer.apple.com/help/app-store-connect/create-custom-product-pages/configure-multiple-product-page-versions) |
| 맞춤 스토어 등록정보 | Google Play | 국가 · 검색 키워드 · 고유 URL별로 다른 등록정보. 최대 50개 | [맞춤 스토어 등록정보](https://support.google.com/googleplay/android-developer/answer/9867158?hl=ko) |

A/B 테스트는 한 번에 하나만 바꿔야 무엇 때문에 달라졌는지 압니다. 아이콘과 스크린샷을 한꺼번에 바꾸면 이긴 쪽이 왜 이겼는지 모릅니다.

### 실습 ① 스토어 등록정보 초안 (20분)

14주 가상 스토어 페이지가 있으면 그걸 고칩니다. 없으면 새로 씁니다. 표를 복사해 `docs/store-listing.md`(선택)에 남겨 두면 발표 자료에 바로 씁니다.

| 칸 | 제한 | 예시: 같이가자 | 내 앱 |
|---|---|---|---|
| 앱 이름 | 30자 | 같이가자 - 함께 갈 곳 모음 | |
| 부제 (App Store) | 30자 | 친구와 가 볼 곳을 한 목록에 | |
| 간단한 설명 (Google Play) | 80자 | 가고 싶은 곳을 모으고 별점과 메모를 남겨, 친구와 같이 갈 곳을 정해 보세요. | |
| 키워드 (App Store) | 100바이트, 쉼표 구분, 띄어쓰기 없이 | 장소,맛집,카페,여행,약속,메모,별점,친구 | |
| 스크린샷 캡션 1 | 짧게 | 가고 싶은 곳을 한눈에 (목록) | |
| 스크린샷 캡션 2 | 짧게 | 별점과 메모로 기억해 두기 (상세) | |
| 스크린샷 캡션 3 | 짧게 | 같이 갈 곳만 모아 보기 (즐겨찾기) | |

점검:

- [ ] 이름 · 부제 · 키워드에 같은 단어를 반복하지 않았다(App Store는 세 칸을 함께 본다)
- [ ] 다른 앱 · 회사 이름, "1위", 가격 문구가 없다
- [ ] 스크린샷은 실제 앱 화면이고 개인정보가 없다
- [ ] AI가 만든 문구 · 이미지를 썼다면 AI 생성물이라고 표시했다(기말 가이드 v2.3)

---

## 3. 홍보: 출시 캠페인과 측정

### 목표

출시 전후 3주의 홍보 계획을 표 한 장으로 쓰고, 무엇을 숫자로 확인할지 정한다. 실제 게시는 하지 않는다.

### 출시 캠페인 T-7 ~ D+14

12주 출시 전략에서 쓴 틀을 그대로 씁니다. 날짜는 내 앱 기준으로 바꿉니다.

```mermaid
timeline
    title 출시 캠페인 T-7 ~ D+14
    T-7 : 티저 이미지 1장
    T-3 : 15초 영상 · 사전 관심
    T-1 : 카운트다운 · 링크 점검
    D-day : 스토어 링크 · QR · 랜딩 페이지
    D+3 : 피드백 폼 5문항
    D+7 : 사용자 반응 공유 · 고친 점
    D+14 : 회고 · 지표 정리
```

### 채널과 자산

| 채널 | 무엇을 올리나 | 주의할 점 |
|---|---|---|
| SNS(인스타그램 등) | 짧은 영상, 스크린샷 | 학교 로고 · 남의 사진은 허락받고 |
| 커뮤니티(학과 단톡방 · 게시판) | 써 보고 의견 달라는 글 1개 | 같은 글 여러 번 올리지 않기, 운영 규칙 확인 |
| 랜딩 페이지 | 앱 소개 1쪽 + 스토어 배지 + 웹 데모 링크 | 이 템플릿의 웹 빌드를 그대로 데모로 쓸 수 있다 |
| 프레스킷 | 앱 아이콘, 스크린샷 3장, 한 줄 소개, 30초 영상, 연락 창구 | 개인 연락처 대신 저장소 Issue 링크 |
| 발표 · 데모데이 | QR 포스터 1장 | QR은 스토어가 아니라 랜딩 페이지로 보내면 둘 다 받는다 |

스토어 배지는 공식 파일과 사용 규칙을 따릅니다([Apple 마케팅 가이드라인](https://developer.apple.com/app-store/marketing/guidelines/), [Google Play 배지](https://play.google.com/intl/en_us/badges/)).

### 30초 데모 영상

기말 제출물의 30초 실기기 데모 영상이 그대로 홍보 영상이 됩니다.

| 시간 | 장면 | 자막 예시(같이가자) |
|---|---|---|
| 0–5초 | 문제 | "가자고 해 놓고 어디였는지 잊어버린다" |
| 5–15초 | 핵심 기능 1 | "가고 싶은 곳을 저장하고 별점 · 메모" |
| 15–25초 | 핵심 기능 2 | "같이 갈 곳만 모아 보기" |
| 25–30초 | 행동 요청 | 앱 이름 + "링크에서 바로 써 보기" |

### 측정: 숫자로 확인하기

```mermaid
flowchart LR
  P["홍보 글<br/>utm_source=insta<br/>utm_campaign=launch"] --> W["랜딩 페이지<br/>방문 수"]
  W --> S["스토어 페이지<br/>방문 → 설치 전환율"]
  S --> I["설치 수"]
  I --> D1["D1 · D7 리텐션<br/>다음 날 · 일주일 뒤 다시 열었나"]
  W -.->|"어느 채널이 데려왔나"| R["채널별 비교"]
```

| 지표 | 뜻 | 어디서 보나 |
|---|---|---|
| UTM 매개변수 | 링크 끝에 붙여 어느 채널에서 왔는지 구분하는 꼬리표(`utm_source`, `utm_medium`, `utm_campaign`) | [Google 애널리틱스 도움말: URL 작성 도구](https://support.google.com/analytics/answer/10917952?hl=ko), [Campaign URL Builder](https://ga-dev-tools.google/campaign-url-builder/) |
| 스토어 전환율 | 스토어 페이지를 본 사람 중 설치한 비율 | [Play Console 획득 보고서](https://support.google.com/googleplay/android-developer/answer/9859173?hl=ko), [App Store Connect 앱 분석](https://developer.apple.com/app-store-connect/analytics/) |
| 캠페인 링크 | 스토어 링크에 캠페인 이름을 붙여 출처별 설치를 본다 | [App Store Connect: 캠페인 관리](https://developer.apple.com/help/app-store-connect/view-app-analytics/manage-campaigns), [Google Play 링크 만들기](https://developer.android.com/distribute/marketing-tools/linking-to-google-play) |
| 리텐션 | 설치 후 다시 연 사람의 비율 | 분석 도구(넣으면 개인정보 고지와 동의가 필요) |

수업에서는 분석 도구를 넣지 않습니다. 설치 대신 "써 본 사람 수"와 피드백 폼 응답 수만 세도 충분합니다. 분석 SDK를 넣는 순간 개인정보처리방침과 스토어의 데이터 공개 항목이 바뀐다는 것만 기억하세요([앱 출시 자료](../app-release.md)의 개인정보 라벨 · 데이터 보안 섹션).

### 하지 말 것

| 하지 말 것 | 근거 |
|---|---|
| 가짜 리뷰, 돈이나 보상을 주고 받는 리뷰, 평점 조작 | Apple App Review Guidelines 3 · 5.6.3, [Google Play 평점 · 리뷰 정책](https://support.google.com/googleplay/android-developer/answer/9898684?hl=ko). Apple은 2025년에 가짜 평점 · 리뷰 약 1억 9,500만 건을 막았다(1절 표) |
| 키워드 도배, 다른 앱 이름 끼워 넣기 | [App Review Guidelines 2.3.7](https://developer.apple.com/app-store/review/guidelines/), [Google Play 메타데이터 정책](https://support.google.com/googleplay/android-developer/answer/9898842?hl=ko) |
| 앱이 직접 만든 평점 창, 별 5개만 스토어로 보내는 창 | App Review Guidelines 5.6.1(제공된 API만 사용) |
| 다크패턴 결제 유도: 숨은 자동 결제, 해지 어렵게 하기, 남은 시간 거짓 표시 | 기말 강조 ④ 다크패턴, [단계 8 가이드](../../guide/08-dark-pattern.md), [다크패턴과 윤리 자료](../dark-patterns-ethics.md) |
| 단톡방 · 게시판 도배, 남의 사진 · 로고 무단 사용 | 커뮤니티 운영 규칙, 저작권 |

홍보는 앱이 약속하는 내용을 화면이 지키는지 보는 일이기도 합니다. 스토어 문구와 실제 화면이 다르면 그것도 사용자를 속이는 것입니다.

### 실습 ② 캠페인 표 (10분)

| 시점 | 채널 | 자산 | 링크(UTM) | 목표 숫자 |
|---|---|---|---|---|
| T-7 | | | | |
| T-1 | | | | |
| D-day | | | | |
| D+7 | | | | |
| D+14 | 회고 | 지표 정리 | — | |

---

## 4. 딥링크: 링크 하나로 앱의 그 화면까지

### 목표

홍보 링크를 누른 사람이 앱의 첫 화면이 아니라 원하는 화면(예: 친구가 보낸 장소 상세)에 바로 도착하게 하는 방법을 설명한다. 코드는 설명용 발췌만 보고, 템플릿 코드는 바꾸지 않는다.

### 개념 4가지

| 이름 | 생김새 | 앱이 없으면 | 누가 앱을 증명하나 |
|---|---|---|---|
| 딥링크(커스텀 스킴) | `gachi://place/42` | 아무 일도 안 일어나거나 오류 | 없음. 다른 앱이 같은 스킴을 등록할 수 있다 |
| 유니버설 링크(iOS) | `https://example.com/place/42` | 웹 브라우저로 그 페이지가 열린다 | 웹사이트의 `apple-app-site-association` 파일 |
| 앱 링크(Android) | `https://example.com/place/42` | 웹 브라우저로 열린다 | 웹사이트의 `assetlinks.json` 파일 |
| 지연 딥링크 | 위 링크 + 설치 과정 | 스토어로 보내고, 설치 후 첫 실행 때 원래 화면으로 | 별도 서비스나 설치 리퍼러 정보 |

Apple 문서는 "커스텀 URL 스킴도 딥링크로 쓸 수 있지만 유니버설 링크를 강하게 권한다"고 적고, 이유로 다른 앱이 같은 스킴을 등록할 수 있다는 점을 듭니다([Defining a custom URL scheme](https://developer.apple.com/documentation/xcode/defining-a-custom-url-scheme-for-your-app)). Android 문서도 웹사이트로 가는 딥링크에는 앱 링크를 권합니다([Android App Links](https://developer.android.com/training/app-links)). 유니버설 링크와 앱 링크는 평범한 `https` 주소라서, 앱이 없는 사람에게도 웹 페이지가 열린다는 점이 가장 큰 장점입니다.

### 웹 → 앱 흐름

```mermaid
sequenceDiagram
  actor U as 친구
  participant M as 메신저
  participant OS as 휴대폰 OS
  participant W as 웹사이트 example.com
  participant A as 같이가자 앱
  Note over OS,W: 설치할 때 미리: OS가 웹사이트의 인증 파일을 확인<br/>(iOS: apple-app-site-association · Android: assetlinks.json)
  U->>M: https://example.com/place/42 누름
  M->>OS: 이 링크 열어 줘
  alt 앱이 설치되어 있고 도메인 인증 통과
    OS->>A: 앱 실행 + 경로 /place/42 전달
    A->>A: 라우터가 경로를 읽어 장소 42 상세 화면 표시
  else 앱이 없음
    OS->>W: 브라우저로 같은 주소 열기
    W-->>U: 장소 소개 웹 페이지 + 스토어 배지
  end
```

### 지연 딥링크

앱이 없는 사람이 링크를 눌렀다가 스토어에서 설치하면, 보통은 첫 화면부터 시작합니다. 지연 딥링크는 설치 뒤 첫 실행에서 원래 가려던 화면으로 데려다줍니다.

```mermaid
flowchart TD
  C["홍보 링크 클릭"] --> Q{"앱이 설치되어 있나"}
  Q -->|"예"| O["앱이 바로 그 화면을 연다<br/>(유니버설 링크 · 앱 링크)"]
  Q -->|"아니오"| S["스토어 페이지"]
  S --> I["설치"]
  I --> F["첫 실행"]
  F --> R{"설치 전 링크 정보를 받을 수 있나"}
  R -->|"예: 지연 딥링크"| O
  R -->|"아니오"| H["첫 화면부터 시작"]
```

Google Play는 설치를 이끈 링크 정보를 앱이 안전하게 받을 수 있는 [Install Referrer API](https://developer.android.com/google/play/installreferrer)를 제공합니다. 지연 딥링크를 플랫폼 하나로 묶어 주는 기능은 보통 외부 서비스가 맡습니다.

### Firebase Dynamic Links 종료와 대안

예전에는 Firebase Dynamic Links가 이 일을 많이 맡았습니다. Firebase 공식 FAQ에 따르면 2025년 8월 25일에 서비스가 종료됐고, 그 뒤로 Dynamic Links 주소는 HTTP 404를 돌려줍니다. 새 프로젝트에 쓰면 안 된다는 고지도 있습니다([Dynamic Links Deprecation FAQ](https://firebase.google.com/support/dynamic-links-faq), 2026-12-10 확인). 지원 중단을 처음 공지한 날짜는 FAQ에 적혀 있지 않습니다.

FAQ가 권하는 대안은 두 갈래입니다.

1. 설치된 앱으로 보내기만 하면 되면: 플랫폼 기본 기능인 앱 링크(Android)와 유니버설 링크(iOS).
2. 지연 딥링크 · 링크 분석까지 필요하면: 외부 딥링크 서비스. FAQ는 예로 여러 업체 이름을 들면서 Google이 검증한 업체는 아니라고 덧붙입니다.

옛 블로그 글이나 AI 답이 Dynamic Links를 추천하면 이 FAQ를 근거로 버리세요(AGENTS.md 6절: AI 답과 공식 문서가 다르면 공식 문서를 따른다).

### Flutter에서는

Flutter 공식 문서 [Deep linking](https://docs.flutter.dev/ui/navigation/deep-linking)의 요점입니다.

- Flutter는 iOS · Android · 웹에서 딥링크를 지원합니다.
- `routes`나 `onGenerateRoute`(이름 있는 라우트)로도 받을 수 있고, `Router`를 쓰는 방법도 있습니다. 다만 문서는 "이름 있는 라우트는 대부분의 앱에 더 이상 권하지 않는다"고 적습니다.
- 설정 예제([Android 앱 링크](https://docs.flutter.dev/cookbook/navigation/set-up-app-links), [iOS 유니버설 링크](https://docs.flutter.dev/cookbook/navigation/set-up-universal-links))는 Flutter 팀이 관리하는 [go_router](https://pub.dev/packages/go_router) 패키지를 씁니다.
- Flutter 3.27부터 기본 딥링크 처리기가 켜져 있습니다. 그보다 오래된 버전은 설정을 직접 켜야 하고, `app_links` 같은 외부 플러그인을 쓰면 기본 처리기를 꺼야 합니다.
- 무료 개인 개발 팀(Personal team)은 iOS의 Associated Domains 기능을 지원하지 않습니다. 그래서 이 수업에서는 iOS 유니버설 링크를 실기기로 확인하기 어렵습니다.

### 이 템플릿 기준 개념 예시 (설명용, 템플릿 코드는 바꾸지 않음)

템플릿은 `lib/main.dart`의 `MaterialApp`에서 `routes` 지도로 화면 4 · 5를 열고, 상세 화면은 `Navigator.push`로 장소 데이터를 직접 넘겨 엽니다. 그래서 지금은 `/place/42` 같은 주소로 상세 화면을 열 수 없습니다. 딥링크를 받으려면 "주소 → 화면" 변환이 하나 더 있어야 합니다. 개념만 보면 이렇습니다.

```dart
// 설명용 발췌: 주소 /place/42 를 읽어 상세 화면으로 보내는 생각의 흐름
onGenerateRoute: (settings) {
  final uri = Uri.parse(settings.name ?? '/');
  // ['place', '42'] 처럼 경로를 조각으로 나눈다
  if (uri.pathSegments.length == 2 && uri.pathSegments.first == 'place') {
    final id = uri.pathSegments[1];
    // 화면은 id만 받고, 데이터는 ViewModel(Repository)에서 찾는다
    return MaterialPageRoute(builder: (_) => PlaceByIdScreen(id: id));
  }
  return null; // 모르는 주소면 routes / 첫 화면으로
},
```

여기서 짚을 점은 세 가지입니다.

- 링크에는 `id`만 담습니다. 장소 전체 데이터를 링크에 넣지 않고, 앱이 Repository에서 다시 읽습니다. 그래서 없는 `id`가 오면 "찾을 수 없음" 같은 빈 · 오류 상태가 필요합니다(4상태가 여기서도 쓰입니다).
- 링크로 들어온 값은 믿지 않습니다. Apple 문서도 유니버설 링크가 앱을 공격하는 통로가 될 수 있으니 모든 매개변수를 검사하라고 경고합니다([Supporting universal links](https://developer.apple.com/documentation/xcode/supporting-universal-links-in-your-app)).
- 실제 앱이라면 공식 예제처럼 go_router로 경로를 정의하는 편이 낫습니다. 이 수업 템플릿은 패키지를 provider · http 두 개로 제한하므로 넣지 않습니다.

### 웹사이트에 두는 인증 파일 모양

두 파일 모두 `https://내도메인/.well-known/` 아래에 두고, HTTPS로, 리다이렉트 없이 열려야 합니다([Apple: Supporting associated domains](https://developer.apple.com/documentation/xcode/supporting-associated-domains), [Android: assetlinks.json 설정](https://developer.android.com/training/app-links/configure-assetlinks)).

iOS `apple-app-site-association` (확장자 `.json` 없이):

```json
{
  "applinks": {
    "details": [
      {
        "appIDs": ["TEAMID.com.example.gachi"],
        "components": [{ "/": "/place/*" }]
      }
    ]
  }
}
```

Android `assetlinks.json`:

```json
[
  {
    "relation": ["delegate_permission/common.handle_all_urls"],
    "target": {
      "namespace": "android_app",
      "package_name": "com.example.gachi",
      "sha256_cert_fingerprints": ["앱 서명 인증서의 SHA-256 지문"]
    }
  }
]
```

앱 쪽에는 Android `AndroidManifest.xml`의 `intent-filter`에 `android:autoVerify="true"`와 도메인을, iOS에는 Associated Domains에 `applinks:example.com`을 적습니다. Android 12부터는 도메인 인증을 통과한 앱만 그 웹 주소를 바로 엽니다. 인증이 안 되면 기본 브라우저로 열립니다([Android 12 동작 변경](https://developer.android.com/about/versions/12/behavior-changes-all)).

확인할 때는 공식 예제의 명령을 씁니다. Android는 `adb shell 'am start -a android.intent.action.VIEW -c android.intent.category.BROWSABLE -d "https://도메인/경로"' 패키지이름`, iOS 시뮬레이터는 `xcrun simctl openurl booted https://도메인/경로`입니다. 브라우저 주소창에 직접 치면 앱이 아니라 웹 페이지가 열리는 경우가 많으니, 메모 앱이나 메신저에 링크를 붙여 넣고 누르세요.

### 생각해 볼 질문 (링크 설계 3줄)

1. 내 앱에서 링크로 바로 열고 싶은 화면 하나와 그 주소: 예 `https://example.com/place/42` → 장소 상세
2. 앱이 없는 사람이 같은 링크를 누르면 무엇을 보여 줄까: 예 장소 소개 웹 페이지 + 스토어 배지
3. 잘못된 `id`가 오면 어떤 상태를 보여 줄까: 예 "찾을 수 없는 장소예요" + 목록으로 가기

---

## 5. 마무리: 12/23 최종 제출과 학기 이후

### 발표 영상에 넣을 출시 · 홍보 계획 1장

기말 가이드 v2.3의 발표 영상(6분)은 4:00–5:00이 "알리기" 구간입니다. 오늘 만든 것을 슬라이드 한 장으로 묶어 넣으세요.

| 칸 | 오늘 어디서 만들었나 |
|---|---|
| 한 줄 소개 + 스토어 등록정보 | 실습 ① |
| 스크린샷 3장 + 캡션 | 실습 ① (가상 스토어 페이지와 같은 화면) |
| 캠페인 표 요약(T-7 · D-day · D+14) | 실습 ② |
| 측정할 숫자 2개 | 3절 측정 |
| 링크 설계 1줄 | 4절 생각해 볼 질문 |
| 하지 않을 것 1줄 | 3절 하지 말 것 (내 다크패턴 비교와 연결) |

최종 제출은 12/23(수) 23:59입니다. 저장소 태그 `v2.0`, 6분 발표 영상, 부속 자료(30초 데모 · 설치 사진 · 스토어 페이지 이미지 · 사용자 리뷰 기록), 포트폴리오를 냅니다. 남은 항목은 [제출 체크리스트](../../guide/submission-checklist.md)에서 확인하세요.

### 학기 이후 공부 지도

```mermaid
flowchart LR
  N["지금<br/>기말 앱 v2.0"] --> B["실제 출시<br/>Flutter 배포 문서<br/>스토어 정책"]
  N --> C["더 단단한 코드<br/>앱 아키텍처 · 테스트"]
  N --> D["더 좋은 경험<br/>HIG · Material 3 · 접근성"]
  B --> E["링크와 성장<br/>딥링크 · 분석 · A/B 테스트"]
  C --> E
  D --> E
  E --> F["다음 앱"]
```

| 방향 | 먼저 읽을 공식 자료 |
|---|---|
| 실제 출시 | [Flutter: Build and release an Android app](https://docs.flutter.dev/deployment/android), [iOS](https://docs.flutter.dev/deployment/ios), [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/), [Google Play 정책](https://play.google.com/about/developer-content-policy/) |
| 더 단단한 코드 | [Guide to app architecture](https://docs.flutter.dev/app-architecture/guide), [Flutter testing](https://docs.flutter.dev/testing/overview), [Navigation and routing](https://docs.flutter.dev/ui/navigation) |
| 더 좋은 경험 | [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/), [Material Design 3](https://m3.material.io/), [Flutter 접근성](https://docs.flutter.dev/ui/accessibility) |
| 링크와 성장 | [Flutter Deep linking](https://docs.flutter.dev/ui/navigation/deep-linking), [Product page optimization](https://developer.apple.com/app-store/product-page-optimization/), [스토어 등록정보 실험](https://support.google.com/googleplay/android-developer/answer/6227309?hl=ko) |

한 학기 동안 만들기, 다듬기, 알리기를 한 바퀴 돌았습니다. 다음 앱에서는 이 바퀴를 조금 더 빨리, 조금 더 정직하게 돌리면 됩니다.

### 이번 주에 할 일

- [ ] 실습 ① 스토어 등록정보 초안, 실습 ② 캠페인 표를 발표 자료 1장으로
- [ ] 포트폴리오 최종본 · 성장 회고(기존 16주 안내의 마감 그대로)
- [ ] 12/23 23:59 최종 제출

---

## 출처와 확인 기록

숫자와 정책 수치는 아래 공식 · 1차 자료에서 2026-12-10에 직접 열어 확인했습니다.

| 내용 | 기준 | 출처 |
|---|---|---|
| 모바일 OS 점유율(전 세계 · 한국) | 2026년 11월, 2025년 연간 | [StatCounter 전 세계](https://gs.statcounter.com/os-market-share/mobile/worldwide), [StatCounter 한국](https://gs.statcounter.com/os-market-share/mobile/south-korea) |
| App Store 생태계 1.4조 달러 | 2025년 | [Apple Newsroom 2026-06-04](https://www.apple.com/newsroom/2026/06/app-store-ecosystem-reaches-1-point-4-trillion-usd-as-developers-thrive-globally/) |
| App Store 앱 수 · 심사 · 거절 | 2025 투명성 보고서 | [Apple Transparency Report 2025](https://www.apple.com/legal/app-store/transparency/2025/) |
| 사기 거래 · 가짜 리뷰 차단 | 2025년 | [Apple Newsroom 2026-05-20](https://www.apple.com/newsroom/2026/05/the-app-store-stopped-over-2-point-2-billion-usd-in-fraudulent-transactions-in-2025/) |
| Google Play 정책 위반 앱 차단 | 2025년 | [Google 블로그 2026-02-19](https://blog.google/products-and-platforms/platforms/google-play/how-we-kept-google-play-safe-in-2025/) |
| 앱 · 게임 소비자 지출 1,670억 달러 | 2025년 | [Sensor Tower 2026-01-21](https://sensortower.com/press/press-release-boosted-by-gen-ai-services-consumers-spent-more-money-in-apps-than-games-for-first-time) |
| 국내 앱 마켓 거래액 · 마켓별 매출 비중 | 2025년 기준 조사 | [방송미디어통신위원회 · KISA 보도자료 PDF 2026-11-25](https://eiec.kdi.re.kr/policy/callDownload.do?num=290129&filenum=1) |
| 수수료 | 현행 문서 | [Apple Small Business Program](https://developer.apple.com/app-store/small-business-program/), [Google Play 서비스 수수료](https://support.google.com/googleplay/android-developer/answer/112622), [원스토어](https://onestore-dev.gitbook.io/dev/docs/payment/service_fee/korea) |
| 글자 수 · 스크린샷 · 영상 · 실험 · 맞춤 페이지 · 리뷰 | 현행 문서 | 2절 표의 각 링크 |
| Firebase Dynamic Links 종료일 2025-08-25 | FAQ | [Firebase Dynamic Links FAQ](https://firebase.google.com/support/dynamic-links-faq) |
| Flutter 딥링크 · 3.27 기본값 · Personal team 제약 | Flutter 3.50 문서 | 4절 Flutter 링크 |
| AARRR | 2007년 발표 | [Startup Metrics for Pirates (SlideShare)](https://www.slideshare.net/dmc500hats/startup-metrics-for-pirates-long-version) |

확인하지 못해 쓰지 않은 것: Apple의 개발자 지급액 최근 수치, Google Play 전체 사용자 수, Firebase Dynamic Links 지원 중단 최초 공지일, Apple 키워드 필드에서 한글 한 글자의 바이트 수.

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
