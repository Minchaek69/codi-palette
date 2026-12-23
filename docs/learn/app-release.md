# 앱 출시 — 실기기 설치 · 스토어 가이드라인 · 스토어 페이지

**이 주제가 템플릿 어디에 쓰이나.** 실제 스토어에 올리지는 않지만, 최종 제출에는 실기기 설치 사진 + 30초 데모 영상, 그리고 **가상 스토어 페이지 1장**(이름, 부제, 짧은 설명, 스크린샷 3장)이 들어갑니다([제출 체크리스트](../guide/submission-checklist.md)). 앱 이름 · 버전은 `pubspec.yaml`(`version: 1.0.0+1`)과 `android/` · `ios/` 폴더 설정에 있고, 웹 데모 빌드는 [단계 9](../guide/09-test-build-tag.md), 화면 완성과 스토어 페이지는 [단계 10. 화면 4 · 5 확장](../guide/10-screens-4-5.md)에서 다룹니다. 스토어 정책을 읽으면 다크패턴([단계 8](../guide/08-dark-pattern.md))이 실제 심사에서 왜 문제가 되는지도 보입니다.

16주 마지막 강의 [앱 출시 · 홍보(ASO · 딥링크)와 모바일 앱의 세계](lectures/W16-launch-aso-deeplink.md)([PDF](lectures/W16-launch-aso-deeplink.pdf))에서 아래 자료를 묶어 설명했습니다. 글자 수 제한 · 실험 · 딥링크 같은 정책 수치는 2026-12-10에 공식 문서에서 확인한 값입니다.

| 자료 | 출처(기관·저자·연도) | 왜 읽나(한 줄) | 난이도 | 가이드 단계 |
|---|---|---|---|---|
| [Build and release an Android app](https://docs.flutter.dev/deployment/android) | Flutter 공식 문서(Google) | 앱 아이콘 · 이름 · 서명 · APK/App Bundle — 실기기 설치의 바탕 | 중급 | [10](../guide/10-screens-4-5.md) |
| [Build and release an iOS app](https://docs.flutter.dev/deployment/ios) | Flutter 공식 문서(Google) | Xcode 설정 · 번들 ID · TestFlight 흐름 | 중급 | [10](../guide/10-screens-4-5.md) |
| [Build and release a web app](https://docs.flutter.dev/deployment/web) | Flutter 공식 문서(Google) | 웹 빌드로 데모 링크 만들기 | 입문 | [09](../guide/09-test-build-tag.md) |
| [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) | Apple Developer | 심사 기준 — 오해를 부르는 UI · 개인정보 조항 | 중급 | [08](../guide/08-dark-pattern.md), [10](../guide/10-screens-4-5.md) |
| [Creating your product page](https://developer.apple.com/app-store/product-page/) | Apple Developer | 이름 · 부제 · 설명 · 스크린샷 작성법 — 가상 스토어 페이지 틀 | 입문 | [10](../guide/10-screens-4-5.md) |
| [App privacy details](https://developer.apple.com/app-store/app-privacy-details/) | Apple Developer | 어떤 데이터를 모으는지 스토어에 밝히는 '개인정보 라벨' | 중급 | [10](../guide/10-screens-4-5.md) |
| [Developer Program Policy](https://play.google.com/about/developer-content-policy/) | Google Play | Play 정책 전체 — 기만적 행위 · 사용자 데이터 항목 | 중급 | [08](../guide/08-dark-pattern.md), [10](../guide/10-screens-4-5.md) |
| [메타데이터(앱 이름 · 설명 규칙)](https://support.google.com/googleplay/android-developer/answer/9898842?hl=ko) | Play Console 고객센터(Google) | 스토어 문구에서 하면 안 되는 표현(한국어) | 입문 | [10](../guide/10-screens-4-5.md) |
| [미리보기 애셋을 추가하여 앱 홍보하기](https://support.google.com/googleplay/android-developer/answer/9866151?hl=ko) | Play Console 고객센터(Google) | 아이콘 · 스크린샷 · 그래픽 이미지 규격(한국어) | 입문 | [10](../guide/10-screens-4-5.md) |
| [App information](https://developer.apple.com/help/app-store-connect/reference/app-information/app-information) · [Platform version information](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information) | App Store Connect 도움말(Apple) | 이름 2~30자 · 부제 30자 · 키워드 100바이트 · 설명 4,000자 | 입문 | [10](../guide/10-screens-4-5.md) |
| [스토어 등록정보 가이드](https://support.google.com/googleplay/android-developer/answer/9859152?hl=ko) | Play Console 고객센터(Google) | 앱 이름 30자 · 간단한 설명 80자 · 자세한 설명 4,000자(한국어) | 입문 | [10](../guide/10-screens-4-5.md) |
| [App Store search](https://developer.apple.com/app-store/search/) · [Play 검색 · 발견](https://support.google.com/googleplay/android-developer/answer/4448378?hl=ko) | Apple Developer · Play Console 고객센터 | 스토어가 직접 밝힌 검색 순위 요인 — ASO의 출발점 | 입문 | [10](../guide/10-screens-4-5.md) |
| [Product page optimization](https://developer.apple.com/app-store/product-page-optimization/) · [스토어 등록정보 실험](https://support.google.com/googleplay/android-developer/answer/6227309?hl=ko) | Apple Developer · Play Console 고객센터 | 아이콘 · 스크린샷 A/B 테스트 | 중급 | [10](../guide/10-screens-4-5.md) |
| [Requesting App Store reviews](https://developer.apple.com/documentation/storekit/requesting-app-store-reviews) · [In-App Review API](https://developer.android.com/guide/playcore/in-app-review) | Apple · Android Developers | 앱 안 평점 요청 규칙(365일 3회 · 버튼으로 띄우지 않기) | 중급 | [08](../guide/08-dark-pattern.md), [10](../guide/10-screens-4-5.md) |
| [평점 · 리뷰 정책](https://support.google.com/googleplay/android-developer/answer/9898684?hl=ko) | Play Console 고객센터(Google) | 가짜 · 보상 리뷰, 평점 조작 금지(한국어) | 입문 | [08](../guide/08-dark-pattern.md) |
| [Deep linking](https://docs.flutter.dev/ui/navigation/deep-linking) | Flutter 공식 문서(Google) | Flutter에서 딥링크를 받는 방법 — Navigator · Router · go_router | 중급 | [10](../guide/10-screens-4-5.md) |
| [Set up app links for Android](https://docs.flutter.dev/cookbook/navigation/set-up-app-links) · [Set up universal links for iOS](https://docs.flutter.dev/cookbook/navigation/set-up-universal-links) | Flutter 쿡북(Google) | `assetlinks.json` · `apple-app-site-association` 설정과 테스트 명령 | 고급 | [10](../guide/10-screens-4-5.md) |
| [Android App Links](https://developer.android.com/training/app-links) · [Supporting associated domains](https://developer.apple.com/documentation/xcode/supporting-associated-domains) | Android Developers · Apple Developer | 웹 주소로 앱을 여는 플랫폼 기능, 도메인 인증 조건 | 고급 | [10](../guide/10-screens-4-5.md) |
| [Dynamic Links Deprecation FAQ](https://firebase.google.com/support/dynamic-links-faq) | Firebase(Google) | Firebase Dynamic Links 2025-08-25 종료 — 옛 글의 추천을 거를 근거 | 입문 | [07](../guide/07-ai-collaboration.md) |
| [Google Play의 데이터 보안 섹션 정보 제공](https://support.google.com/googleplay/android-developer/answer/10787469?hl=ko) | Play Console 고객센터(Google) | 데이터 수집 · 공유를 밝히는 법(한국어) | 중급 | [10](../guide/10-screens-4-5.md) |

## 먼저 읽을 3개

1. [Creating your product page](https://developer.apple.com/app-store/product-page/) — 가상 스토어 페이지를 쓰기 전에
2. [미리보기 애셋을 추가하여 앱 홍보하기](https://support.google.com/googleplay/android-developer/answer/9866151?hl=ko) — 스크린샷 3장 고를 때
3. [Build and release an Android app](https://docs.flutter.dev/deployment/android) — 실기기 설치가 막힐 때

더 나아가려면 [16주 마지막 강의 본문](lectures/W16-launch-aso-deeplink.md)의 ASO · 홍보 · 딥링크 절을 읽고, 실습 ① 스토어 등록정보 초안으로 가상 스토어 페이지를 다듬으세요.

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
