<div align="center">

# GAI3008 फ़ाइनल प्रोजेक्ट के लिए Flutter स्टार्टर टेम्पलेट

[한국어](../README.md) · [English](README.en.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (BR)](README.pt-BR.md) · [Русский](README.ru.md) · [Italiano](README.it.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · **हिन्दी** · [Polski](README.pl.md) · [Nederlands](README.nl.md) · [Українська](README.uk.md) · [Bahasa Melayu](README.ms.md)

**Use this template** से कॉपी करें, फिर उदाहरण ऐप "Gachigaja" (같이가자, अर्थ: "चलो साथ चलें") को धीरे-धीरे अपने ऐप में बदलते हुए GAI3008 फ़ाइनल के ज़रूरी एलिमेंट पूरे करें। सूची · विवरण · फ़ॉर्म, ये तीनों स्क्रीन json-server से डेटा पढ़ती और लिखती हैं।

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://docs.flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Demo](https://img.shields.io/badge/demo-GitHub%20Pages-2ea44f?logo=github)](https://hongsw.github.io/gai3008-final-starter/)
[![Deploy demo site](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml/badge.svg)](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml)
[![Use this template](https://img.shields.io/badge/Use%20this%20template-238636?logo=github&logoColor=white)](https://github.com/hongsw/gai3008-final-starter/generate)

[डेमो](https://hongsw.github.io/gai3008-final-starter/) · [अंतिम प्रोजेक्ट गाइड](https://hongsw.github.io/gai3008-final-starter/guide/) · [5 मिनट में शुरुआत](#5-मिनट-में-शुरुआत) · [गाइड](../docs/guide/README.md) · [प्रॉम्प्ट](../docs/prompts/README.md) · [सीखने की सामग्री](../docs/learn/README.md) · [लेक्चर स्लाइड](../docs/learn/lectures/README.md) (डॉक्यूमेंट कोरियाई में हैं)

<img src="../docs/screenshots/hero.png" alt="सूची · विवरण · जोड़ने का फ़ॉर्म: तीन स्क्रीन" width="860">

</div>

"Gachigaja" एक उदाहरण ऐप है, जिसमें आप वे जगहें सहेजते हैं जहाँ आप साथ मिलकर जाना चाहते हैं। टेम्पलेट से बनी अपनी रिपॉज़िटरी में आप इस ऐप को धीरे-धीरे अपने मिडटर्म ऐप में बदलते हैं और फ़ाइनल के ज़रूरी एलिमेंट एक-एक करके जोड़ते हैं। इस README में रिपॉज़िटरी की संरचना और डॉक्यूमेंट कहाँ हैं, यह बताया गया है; कदम-दर-कदम काम करने का तरीका [docs/guide/](../docs/guide/README.md) (डॉक्यूमेंट कोरियाई में हैं) में है।

विषय-सूची: [फ़ीचर्स](#फ़ीचर्स) · [स्क्रीन गैलरी](#स्क्रीन-गैलरी) · [5 मिनट में शुरुआत](#5-मिनट-में-शुरुआत) · [डॉक्यूमेंटेशन मैप](#डॉक्यूमेंटेशन-मैप) · [टेक स्टैक](#टेक-स्टैक-और-बुनियादी-सिद्धांत) · [फ़ाइनल गाइड v2.3](#फ़ाइनल-प्रोजेक्ट-गाइड-v23-से-संबंध) · [निजी जानकारी](#निजी-जानकारी-का-ध्यान-रखें)

---

## फ़ीचर्स

| स्क्रीन | कौन-सी बुनियादी बातें दिखाती है |
|---|---|
| सूची | `FutureBuilder` की चार स्थितियाँ (लोडिंग · एरर · खाली · डेटा), json-server GET |
| विवरण | Provider से साझा किए गए फ़ेवरेट, `Hero` ट्रांज़िशन, AI सुझाव कार्ड (पहले से तैयार जवाब) |
| जोड़ने · बदलने का फ़ॉर्म | `Form` वैलिडेशन, POST · PATCH, डार्क पैटर्न उदाहरण और ईमानदार वर्ज़न की तुलना |
| स्क्रीन 4 · 5 | अपने ऐप की स्क्रीन से बदलने के लिए खाली जगह (`todo_screen.dart`) |

[डेमो साइट](https://hongsw.github.io/gai3008-final-starter/) बिना सर्वर के, मेमोरी में रखी सूची (`DEMO=true`) से चलती है, इसलिए पेज रिफ़्रेश करने पर डेटा शुरुआती हालत में लौट आता है। ☰ मेनू से आप चारों स्थितियाँ, डार्क पैटर्न उदाहरण और मोशन कम करें (Reduce Motion) खुद चालू करके देख सकते हैं।

## स्क्रीन गैलरी

ये FutureBuilder की चार स्थितियों वाली स्क्रीन हैं। इनसे यूज़र को हमेशा पता रहता है कि ऐप इस समय क्या कर रहा है।

<table>
  <tr>
    <td align="center" width="25%"><img src="../docs/screenshots/08_state_loading.png" alt="लोडिंग" width="180"><br><sub>लोडिंग</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/06_state_error.png" alt="एरर" width="180"><br><sub>एरर · फिर से कोशिश करें</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/07_state_empty.png" alt="खाली सूची" width="180"><br><sub>खाली सूची</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/01_list_data.png" alt="डेटा" width="180"><br><sub>डेटा</sub></td>
  </tr>
</table>

<details>
<summary><b>लिखने, स्टेट शेयर करने और डार्क पैटर्न की 6 और स्क्रीन देखें</b></summary>
<br>

<table>
  <tr>
    <td align="center" width="33%"><img src="../docs/screenshots/03_form_validation.png" alt="फ़ॉर्म वैलिडेशन" width="220"><br><sub>फ़ॉर्म वैलिडेशन: कोई फ़ील्ड खाली हो तो सेव नहीं होता</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05_list_after_post.png" alt="POST के बाद सूची" width="220"><br><sub>POST के बाद सूची में जुड़ा</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05b_detail_after_patch.png" alt="PATCH के बाद विवरण" width="220"><br><sub>PATCH के बाद विवरण में बदलाव दिखा</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="../docs/screenshots/02_detail_favorite_ai.png" alt="विवरण में फ़ेवरेट और AI कार्ड" width="220"><br><sub>विवरण: फ़ेवरेट और AI उदाहरण कार्ड</sub></td>
    <td align="center"><img src="../docs/screenshots/02b_list_shared_favorite.png" alt="सूची में साझा फ़ेवरेट" width="220"><br><sub>Provider से शेयरिंग: सूची में दिल और गिनती</sub></td>
    <td align="center"><img src="../docs/screenshots/04_form_darkpattern.png" alt="डार्क पैटर्न तुलना" width="220"><br><sub>डार्क पैटर्न उदाहरण और ईमानदार वर्ज़न</sub></td>
  </tr>
</table>

</details>

---

## 5 मिनट में शुरुआत

ज़रूरी चीज़ें: Flutter 3.44 या नया, Node.js 18 या नया।

1. अपनी रिपॉज़िटरी में कॉपी करें: GitHub पेज के ऊपर **Use this template** → Create a new repository दबाएँ, फिर `git clone` करें।
2. सर्वर चालू करें (टर्मिनल A): `cd server && npm i && npm run mock` चलाएँ, फिर http://localhost:3000/places पर डेटा दिखेगा।
3. ऐप चलाएँ (टर्मिनल B): `flutter pub get && flutter run -d chrome` चलाएँ। यह macOS, Android एमुलेटर और फ़िज़िकल डिवाइस पर भी चलता है।
4. तीन जाँचें: `flutter analyze && flutter test && flutter build web` सब पास हो जाएँ, तभी कमिट करें।
5. पहला कमिट: [docs/goal.md](../docs/goal.md) भरें और कमिट मैसेज की आखिरी लाइन में `AI: 도구 / 받아들임 / 고침 / 버림` (टूल / स्वीकार किया / बदला / छोड़ा) लिखें।

| कहाँ चला रहे हैं | सर्वर पता | कैसे बदलें |
|---|---|---|
| Chrome · macOS · iOS सिम्युलेटर | `http://localhost:3000` | डिफ़ॉल्ट |
| Android एमुलेटर | `http://10.0.2.2:3000` | डिफ़ॉल्ट (अपने-आप) |
| फ़िज़िकल डिवाइस (एक ही Wi-Fi पर) | `http://<PC IP>:3000` | `--dart-define=API_BASE=http://192.168.0.10:3000` |
| बिना सर्वर (डेमो मोड) | कोई नहीं | `--dart-define=DEMO=true` |

अटक जाएँ तो पहले [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) देखें। उसके बाद [गाइड का स्टेप 1](../docs/guide/01-run-structure.md) है।

---

## इसमें क्या-क्या है

<details>
<summary><b>फ़ोल्डर संरचना खोलें</b></summary>

```text
gai3008-final-starter/
├── README.md                 ← 지금 이 문서 (저장소 소개 · 문서 지도)
├── AGENTS.md                 ← AI 코딩 도구에게 주는 작업 규칙
├── lib/
│   ├── main.dart             ← 앱 시작, Repository 고르기(json-server / 데모)
│   ├── config.dart           ← 서버 주소는 여기 한 곳에서만
│   ├── models/               ← Place (fromJson · toJson)
│   ├── data/                 ← Repository: 서버와 이야기하는 유일한 층
│   ├── viewmodels/           ← ChangeNotifier: 화면들이 공유하는 상태
│   ├── screens/              ← 목록 · 상세 · 폼 · 화면 4·5 자리
│   └── widgets/              ← 4상태 화면, 움직임, 다크패턴 비교, AI 제안 카드, 메뉴
├── test/                     ← 위젯 테스트 + 가짜 Repository(fakes.dart)
├── server/                   ← json-server 0.17.4 (db.json, db.seed.json, npm run mock)
├── docs/
│   ├── guide/                ← 단계 1~10 진행 가이드, 막힐 때, 제출 체크리스트
│   ├── prompts/              ← 단계별 기획 · 구현 · 검증 · 리뷰 프롬프트 40개
│   ├── learn/                ← 주제별 학습 자료 (공식 문서 · 논문 · 영상)
│   │   └── lectures/         ← 주차별 강의자료 PDF (1~7주 · 11~14주 + 기말 가이드 v2.3)
│   ├── goal.md · menu.md · progress.md   ← 내가 채우는 양식 3종
│   ├── CHANGELOG.md          ← 템플릿이 바뀐 기록
│   └── screenshots/          ← 템플릿 실행 화면 11장 + hero.png
└── .github/workflows/pages.yml  ← 데모 사이트 배포 (원본 저장소에서만 동작)
```

</details>

(ट्री के अंदर की टिप्पणियाँ कोरियाई में हैं।) `lib/` तीन लेयर में बँटा है: स्क्रीन → ViewModel → Repository। `server/` में json-server है, और `docs/` में गाइड, प्रॉम्प्ट, सीखने की सामग्री और भरने वाले फ़ॉर्म हैं।

---

## डॉक्यूमेंटेशन मैप

नीचे दिए सभी डॉक्यूमेंट कोरियाई में लिखे हैं; चाहें तो ब्राउज़र के अनुवाद फ़ीचर की मदद लें।

```mermaid
flowchart LR
    R["README.md<br/>저장소 소개"] --> G["docs/guide<br/>단계 1~10 진행"]
    R --> P["docs/prompts<br/>프롬프트 40개"]
    R --> L["docs/learn<br/>학습 자료"]
    R --> F["docs 양식<br/>goal · menu · progress"]
    L --> K["docs/learn/lectures<br/>주차별 강의자료 PDF"]
    G -->|"강의자료 다시 보기"| K
    G <-->|"단계마다 링크"| P
    G -->|"더 공부하기"| L
    G -->|"채워서 커밋"| F
    P -->|"AI 기록 커밋 줄"| A["AGENTS.md<br/>AI 작업 규칙"]
    G --> C["제출 체크리스트<br/>12/23 v2.0"]
```

(डायग्राम के लेबल कोरियाई में हैं।)

| डॉक्यूमेंट | इसमें क्या है | कब देखें |
|---|---|---|
| [docs/guide/README.md](../docs/guide/README.md) | शेड्यूल (12/10 → 12/23), 12 ज़रूरी एलिमेंट की टेबल, स्टेप 1–10 की विषय-सूची | शुरुआत करते समय, और आज कौन-सा स्टेप करना है यह चुनते समय |
| [docs/guide/01-run-structure.md](../docs/guide/01-run-structure.md) … [10-screens-4-5.md](../docs/guide/10-screens-4-5.md) | हर स्टेप का लक्ष्य · डायग्राम · मुख्य कोड · क्या बदलना है · खुद जाँचें · आम गलतियाँ | वह स्टेप करते समय |
| [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) | लक्षण → कारण → समाधान की टेबल (एमुलेटर का पता, पोर्ट, CORS वगैरह) | जब अटक जाएँ |
| [docs/guide/submission-checklist.md](../docs/guide/submission-checklist.md) | 12/23 सबमिशन चेकलिस्ट + सबमिशन के लिए README टेम्पलेट (गाइड के अध्याय 4 के 7 सेक्शन) | काम समेटते समय |
| [docs/prompts/README.md](../docs/prompts/README.md) | AI प्रॉम्प्ट लिखने का तरीका, प्लानिंग → इम्प्लीमेंटेशन → वेरिफ़िकेशन → रिव्यू का चक्र, स्टेप × 4 प्रकार की टेबल | AI टूल इस्तेमाल करने से पहले |
| [docs/prompts/step01.md](../docs/prompts/step01.md) … [step10.md](../docs/prompts/step10.md) | कॉपी-पेस्ट करने लायक वन-शॉट प्रॉम्प्ट (हर स्टेप के लिए 4) | वह स्टेप AI के साथ करते समय |
| [docs/learn/README.md](../docs/learn/README.md) | खुद सीखने का नक्शा: 12 विषय, हर स्टेप के लिए पढ़ने की सामग्री, रिसर्च पेपरों का संग्रह | जब जानना हो कि कोई चीज़ उस तरह क्यों की जाती है |
| [docs/learn/lectures/README.md](../docs/learn/lectures/README.md) | हफ़्तेवार लेक्चर स्लाइड PDF (हफ़्ता · विषय · पेज संख्या · संबंधित स्टेप की टेबल) | क्लास की सामग्री दोहराते समय, और हर स्टेप के "लेक्चर स्लाइड दोबारा देखें" हिस्से से |
| [docs/goal.md](../docs/goal.md) · [menu.md](../docs/menu.md) · [progress.md](../docs/progress.md) | फ़ाइनल की योजना · चुने गए एक्सटेंशन और छोड़ी गई चीज़ें · हर कमिट के लिए एक लाइन का रिकॉर्ड | पहले कमिट से हर कमिट पर |
| [AGENTS.md](../AGENTS.md) | तीन जाँचों के बाद कमिट, AI लॉग लाइन, हिस्ट्री बदलने वाले कमांड पर रोक, कोड के नियम | जब काम AI कोडिंग टूल को सौंपें |
| [docs/CHANGELOG.md](../docs/CHANGELOG.md) | टेम्पलेट पहले से चौथे संस्करण तक कैसे बदला | मूल टेम्पलेट के बदलावों पर नज़र रखते समय |

सीखने की सामग्री के विषय: [Flutter विजेट की बुनियाद](../docs/learn/flutter-basics.md) · [एसिंक्रोनस प्रोग्रामिंग और नेटवर्किंग](../docs/learn/async-networking.md) · [स्टेट मैनेजमेंट](../docs/learn/state-management.md) · [फ़ॉर्म और इनपुट वैलिडेशन](../docs/learn/forms-validation.md) · [मोशन और एक्सेसिबिलिटी](../docs/learn/motion-accessibility.md) · [टेस्टिंग](../docs/learn/testing.md) · [REST और json-server](../docs/learn/rest-json-server.md) · [Git और वर्ज़निंग](../docs/learn/git-versioning.md) · [AI के साथ मिलकर कोडिंग](../docs/learn/ai-pair-programming.md) · [डार्क पैटर्न और नैतिकता](../docs/learn/dark-patterns-ethics.md) · [UX ह्यूरिस्टिक्स](../docs/learn/ux-heuristics.md) · [ऐप रिलीज़](../docs/learn/app-release.md)

---

## टेक स्टैक और बुनियादी सिद्धांत

| क्षेत्र | क्या इस्तेमाल होता है | कहाँ |
|---|---|---|
| ऐप | Flutter 3.44 · Dart 3 · Material 3 | `lib/` |
| स्टेट | `provider` + `ChangeNotifier` | `lib/viewmodels/` |
| नेटवर्क | `http` + `Future` · `async`/`await` | `lib/data/place_repository.dart` |
| सर्वर | json-server 0.17.4 (GET · POST · PATCH) | `server/` |
| टेस्ट | `flutter_test` विजेट टेस्ट + नकली Repository | `test/` |
| डिप्लॉय | GitHub Actions → GitHub Pages (डेमो मोड बिल्ड) | `.github/workflows/pages.yml` |

कोड में सिर्फ़ वही बुनियादी बातें इस्तेमाल हुई हैं जो क्लास में सिखाई गईं। बाहरी पैकेज केवल दो हैं: `provider` और `http`।

1. तीन लेयर वाली संरचना: स्क्रीन सर्वर के बारे में नहीं जानती, वह सिर्फ़ ViewModel से अनुरोध करती है। सर्वर से बात करने वाली इकलौती जगह Repository है, इसलिए टेस्ट और डेमो मोड में केवल Repository बदल दी जाती है।
2. स्टेट एक ही जगह: स्क्रीन स्टेट को सिर्फ़ पढ़ती है; बदलना हो तो ViewModel का मेथड बुलाती है। स्टेट बदलने पर `notifyListeners()` बुलाया जाता है।
3. चारों स्थितियाँ न छिपाएँ: लोडिंग · एरर · खाली · डेटा, चारों स्थितियाँ स्क्रीन पर दिखती हैं।
4. मोशन तभी, जब उसकी वजह हो: स्क्रीन के बीच संदर्भ जोड़ने वाला सिर्फ़ एक एनिमेशन है, और अगर `MediaQuery.disableAnimations` (मोशन कम करें) चालू हो तो ऐप उसका पालन करता है।
5. जाँचें, फिर कमिट करें: सिर्फ़ वही बदलाव, जो `flutter analyze && flutter test && flutter build web` पास कर लें, छोटे-छोटे हिस्सों में कमिट होते हैं। हिस्ट्री बदलने वाले कमांड (`--force`, `rebase`, `reset --hard`, `--amend`) इस्तेमाल नहीं किए जाते।

---

## फ़ाइनल प्रोजेक्ट गाइड v2.3 से संबंध

इस टेम्पलेट में फ़ाइनल प्रोजेक्ट गाइड v2.3 के ज़रूरी एलिमेंट (5 में से कम से कम 3 स्क्रीन का काम करना, Future · async/await, Stateless · Stateful का फ़र्क, Form वैलिडेशन, FutureBuilder की चार स्थितियाँ वगैरह) पहले से चलते हुए उदाहरणों के रूप में मौजूद हैं। सभी 12 एलिमेंट और उन्हें जाँचने का तरीका [गाइड की विषय-सूची में ज़रूरी एलिमेंट की टेबल](../docs/guide/README.md) में है। गाइड v2.3 ने "मिडटर्म से क्या अलग है" के तहत फ़ाइनल के चार मुख्य ज़ोर गिनाए हैं। हर एक को टेम्पलेट में कहाँ देखा जा सकता है, यह नीचे है।

| ज़ोर | टेम्पलेट में | गाइड · पढ़ाई |
|---|---|---|
| **① सच में चलने वाला ऐप** | सूची · विवरण · फ़ॉर्म, ये तीन पेज json-server से पढ़ते हैं (GET) और लिखते हैं (POST · PATCH → `server/db.json` बदलता है)। लोडिंग · एरर · खाली · डेटा, चारों स्थितियाँ दिखती हैं। विवरण में फ़ेवरेट दबाने पर सूची का दिल भी साथ में बदलता है (Provider से शेयरिंग) | [स्टेप 2](../docs/guide/02-model-repository.md) · [स्टेप 3](../docs/guide/03-futurebuilder-states.md) · [स्टेप 4](../docs/guide/04-provider.md) · [स्टेप 5](../docs/guide/05-form-write.md) · [स्टेट मैनेजमेंट](../docs/learn/state-management.md) |
| **② एनिमेशन** | सूची → विवरण में एक `Hero` और "यह क्यों हिलता है" वाली टिप्पणी; ☰ → मोशन कम करें (Reduce Motion) चालू करने पर बिना एनिमेशन सीधा ट्रांज़िशन | [स्टेप 6](../docs/guide/06-animation-motion.md) · [मोशन और एक्सेसिबिलिटी](../docs/learn/motion-accessibility.md) |
| **③ AI के साथ सहयोग** | `AGENTS.md` के नियम, हर कमिट की आखिरी लाइन `AI: 도구 / 받아들임 / 고침 / 버림` (टूल / स्वीकार किया / बदला / छोड़ा), ऐप के अंदर AI सुझाव कार्ड (पहले से तैयार जवाब) | [स्टेप 7](../docs/guide/07-ai-collaboration.md) · [प्रॉम्प्ट](../docs/prompts/README.md) · [AI के साथ मिलकर कोडिंग](../docs/learn/ai-pair-programming.md) |
| **④ एक डार्क पैटर्न वाला डिज़ाइन** | ☰ → डार्क पैटर्न उदाहरण चालू करने पर फ़ॉर्म में "डार्क पैटर्न उदाहरण" (पहले से चेक किया गया विकल्प) और ईमानदार वर्ज़न साथ-साथ दिखते हैं | [स्टेप 8](../docs/guide/08-dark-pattern.md) · [डार्क पैटर्न और नैतिकता](../docs/learn/dark-patterns-ethics.md) |

अंतिम सबमिशन (12/23, टैग `v2.0`) के समय इस README को [सबमिशन के लिए README टेम्पलेट](../docs/guide/submission-checklist.md) के 7 सेक्शन के हिसाब से अपने ऐप की रिपोर्ट के रूप में दोबारा लिखें।

---

## निजी जानकारी का ध्यान रखें

- असली नाम · स्टूडेंट ID · संपर्क जानकारी README, कमिट, `docs/`, `server/db.json` या स्क्रीनशॉट में न डालें। यूज़र रिव्यू को "यूज़र A" जैसे लिखें।
- API की · पासवर्ड कोड या कमिट में न डालें। एक बार पुश हो चुका सीक्रेट मिटाने के बाद भी हिस्ट्री में रहता है, इसलिए की बदल दें।
- AI टूल को प्रॉम्प्ट भेजते समय भी यही नियम है। रिव्यू के मूल टेक्स्ट में मौजूद निजी जानकारी हटाकर ही पेस्ट करें।

## योगदान · लाइसेंस · सूचनाएँ

- गलतियाँ या सुधार के सुझाव इस रिपॉज़िटरी के Issues में दर्ज करें। कोर्स के छात्र अपनी रिपॉज़िटरी (टेम्पलेट की कॉपी) में काम करते हैं और इस मूल रिपॉज़िटरी में सीधे पुश नहीं करते।
- अलग से कोई ओपन-सोर्स लाइसेंस फ़ाइल नहीं है। GAI3008-01 के छात्र फ़ाइनल असाइनमेंट के लिए इसे आज़ादी से कॉपी करके बदल सकते हैं; डॉक्यूमेंट को किसी और काम के लिए दोबारा इस्तेमाल करना हो तो Issues में पूछें।
- हफ़्तेवार लेक्चर स्लाइड PDF, GAI3008-01 क्लास में इस्तेमाल हुई सामग्री का सार्वजनिक संस्करण हैं। स्लाइड के अंदर बाहरी इमेज · उद्धरणों के मूल स्रोत का उल्लेख जस का तस रखा गया है।
- सीखने की सामग्री में दिए बाहरी डॉक्यूमेंट · रिसर्च पेपर · वीडियो का कॉपीराइट उनके मूल रचनाकारों के पास है। यह रिपॉज़िटरी सिर्फ़ लिंक और स्रोत बताती है।
- ऐप के अंदर का "AI से बना उदाहरण" AI को रियल-टाइम में कॉल नहीं करता, बल्कि पहले से तैयार टेक्स्ट दिखाता है।

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
(ⓒ 2026 Baryon Labs · योनसेई यूनिवर्सिटी GAI3008-01 कोर्स सामग्री)
