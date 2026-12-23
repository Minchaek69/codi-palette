<div align="center" dir="rtl">

# قالب Flutter المبدئي لمشروع GAI3008 النهائي

[한국어](../README.md) · [English](README.en.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (BR)](README.pt-BR.md) · [Русский](README.ru.md) · [Italiano](README.it.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · **العربية** · [हिन्दी](README.hi.md) · [Polski](README.pl.md) · [Nederlands](README.nl.md) · [Українська](README.uk.md) · [Bahasa Melayu](README.ms.md)

انسخ المستودع عبر **Use this template**، ثم حوّل التطبيق المثال "Gachigaja" (같이가자، ومعناها "هيا نذهب معًا") تدريجيًا إلى تطبيقك، واستكمل العناصر المطلوبة في المشروع النهائي لمقرر GAI3008. تقرأ الشاشات الثلاث (القائمة · التفاصيل · النموذج) البيانات من json-server وتكتبها إليه.

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://docs.flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Demo](https://img.shields.io/badge/demo-GitHub%20Pages-2ea44f?logo=github)](https://hongsw.github.io/gai3008-final-starter/)
[![Deploy demo site](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml/badge.svg)](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml)
[![Use this template](https://img.shields.io/badge/Use%20this%20template-238636?logo=github&logoColor=white)](https://github.com/hongsw/gai3008-final-starter/generate)

[العرض التجريبي](https://hongsw.github.io/gai3008-final-starter/) · [دليل المشروع النهائي](https://hongsw.github.io/gai3008-final-starter/guide/) · [البدء في 5 دقائق](#البدء-في-5-دقائق) · [الدليل](../docs/guide/README.md) · [الموجّهات](../docs/prompts/README.md) · [مصادر التعلّم](../docs/learn/README.md) · [شرائح المحاضرات](../docs/learn/lectures/README.md) (الوثائق باللغة الكورية)

<img src="../docs/screenshots/hero.png" alt="الشاشات الثلاث: القائمة · التفاصيل · نموذج الإضافة" width="860">

</div>

<div dir="rtl">

"Gachigaja" تطبيق مثال لجمع الأماكن التي ترغب في زيارتها مع الآخرين. في مستودعك الذي أنشأته من القالب، تحوّل هذا التطبيق تدريجيًا إلى تطبيق الاختبار النصفي الخاص بك، وتستكمل العناصر المطلوبة في المشروع النهائي واحدًا تلو الآخر. يجمع ملف README هذا بنية المستودع ومواقع الوثائق، أما طريقة العمل خطوة بخطوة فموجودة في [docs/guide/](../docs/guide/README.md) (الوثائق باللغة الكورية).

المحتويات: [الميزات](#الميزات) · [معرض الشاشات](#معرض-الشاشات) · [البدء في 5 دقائق](#البدء-في-5-دقائق) · [خريطة الوثائق](#خريطة-الوثائق) · [التقنيات المستخدمة](#التقنيات-المستخدمة-والمبادئ-الأساسية) · [دليل المشروع النهائي v2.3](#العلاقة-بدليل-المشروع-النهائي-v23) · [البيانات الشخصية](#تنبيه-حول-البيانات-الشخصية)

---

## الميزات

| الشاشة | الأساسيات التي تعرضها |
|---|---|
| القائمة | الحالات الأربع في `FutureBuilder` (التحميل · الخطأ · الفراغ · البيانات)، و GET من json-server |
| التفاصيل | مشاركة المفضلة عبر Provider، وانتقال `Hero`، وبطاقة اقتراح الذكاء الاصطناعي (إجابة معدّة مسبقًا) |
| نموذج الإضافة · التعديل | التحقق في `Form`، و POST · PATCH، ومقارنة مثال النمط المظلم بالنسخة الصادقة |
| الشاشتان 4 · 5 | أماكن فارغة تضع فيها شاشات تطبيقك (`todo_screen.dart`) |

يعمل [موقع العرض التجريبي](https://hongsw.github.io/gai3008-final-starter/) دون خادم، بقائمة محفوظة في الذاكرة (`DEMO=true`)، لذا تعود البيانات إلى حالتها الأولى عند تحديث الصفحة. يمكنك من القائمة ☰ أن تجرّب بنفسك الحالات الأربع، ومثال النمط المظلم، وخيار تقليل الحركة (Reduce Motion).

## معرض الشاشات

هذه شاشات الحالات الأربع في FutureBuilder، وبها يعرف المستخدم دائمًا ما يفعله التطبيق الآن.

<table>
  <tr>
    <td align="center" width="25%"><img src="../docs/screenshots/08_state_loading.png" alt="التحميل" width="180"><br><sub>التحميل</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/06_state_error.png" alt="الخطأ" width="180"><br><sub>الخطأ · إعادة المحاولة</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/07_state_empty.png" alt="قائمة فارغة" width="180"><br><sub>قائمة فارغة</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/01_list_data.png" alt="البيانات" width="180"><br><sub>البيانات</sub></td>
  </tr>
</table>

<details>
<summary><b>عرض 6 شاشات أخرى: الكتابة، ومشاركة الحالة، والنمط المظلم</b></summary>
<br>

<table>
  <tr>
    <td align="center" width="33%"><img src="../docs/screenshots/03_form_validation.png" alt="التحقق من النموذج" width="220"><br><sub>التحقق من النموذج: لا يُحفظ مع وجود حقل فارغ</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05_list_after_post.png" alt="القائمة بعد POST" width="220"><br><sub>الإضافة إلى القائمة بعد POST</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05b_detail_after_patch.png" alt="التفاصيل بعد PATCH" width="220"><br><sub>ظهور التعديل في التفاصيل بعد PATCH</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="../docs/screenshots/02_detail_favorite_ai.png" alt="المفضلة وبطاقة الذكاء الاصطناعي في التفاصيل" width="220"><br><sub>التفاصيل: المفضلة وبطاقة مثال الذكاء الاصطناعي</sub></td>
    <td align="center"><img src="../docs/screenshots/02b_list_shared_favorite.png" alt="المفضلة المشتركة في القائمة" width="220"><br><sub>المشاركة عبر Provider: القلب والعدد في القائمة</sub></td>
    <td align="center"><img src="../docs/screenshots/04_form_darkpattern.png" alt="مقارنة النمط المظلم" width="220"><br><sub>مثال النمط المظلم والنسخة الصادقة</sub></td>
  </tr>
</table>

</details>

---

## البدء في 5 دقائق

المتطلبات: Flutter 3.44 أو أحدث، و Node.js 18 أو أحدث.

1. انسخه إلى مستودعك: اضغط **Use this template** أعلى صفحة GitHub، ثم اختر Create a new repository، وبعدها نفّذ `git clone`.
2. شغّل الخادم (الطرفية A): نفّذ `cd server && npm i && npm run mock`، وستظهر البيانات على http://localhost:3000/places .
3. شغّل التطبيق (الطرفية B): نفّذ `flutter pub get && flutter run -d chrome`. يعمل أيضًا على macOS ومحاكي Android والجهاز الفعلي.
4. الفحوص الثلاثة: لا تُنشئ الإيداع (commit) إلا بعد نجاح `flutter analyze && flutter test && flutter build web` كلها.
5. الإيداع الأول: املأ [docs/goal.md](../docs/goal.md)، واكتب في السطر الأخير من رسالة الإيداع `AI: 도구 / 받아들임 / 고침 / 버림` (الأداة / ما قُبل / ما عُدّل / ما رُفض).

| بيئة التشغيل | عنوان الخادم | طريقة التغيير |
|---|---|---|
| Chrome · macOS · محاكي iOS | `http://localhost:3000` | القيمة الافتراضية |
| محاكي Android | `http://10.0.2.2:3000` | القيمة الافتراضية (تلقائيًا) |
| جهاز فعلي (على شبكة Wi-Fi نفسها) | `http://<PC IP>:3000` | `--dart-define=API_BASE=http://192.168.0.10:3000` |
| دون خادم (وضع العرض التجريبي) | لا يوجد | `--dart-define=DEMO=true` |

إذا واجهتك مشكلة فابدأ بـ [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md). بعد ذلك انتقل إلى [الخطوة 1 من الدليل](../docs/guide/01-run-structure.md).

---

## ماذا يحتوي المستودع

<details>
<summary><b>عرض بنية المجلدات</b></summary>

<div dir="ltr">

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

</div>

</details>

(الشروح داخل الشجرة باللغة الكورية.) ينقسم `lib/` إلى ثلاث طبقات: الشاشة ← طبقة ViewModel ← طبقة Repository. يحتوي `server/` على json-server، ويحتوي `docs/` على الدليل والموجّهات ومصادر التعلّم والنماذج.

---

## خريطة الوثائق

جميع الوثائق أدناه مكتوبة باللغة الكورية؛ يمكنك الاستعانة بميزة الترجمة في متصفحك.

<div dir="ltr">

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

</div>

(التسميات داخل المخطط باللغة الكورية.)

| الوثيقة | ماذا تحتوي | متى تقرؤها |
|---|---|---|
| [docs/guide/README.md](../docs/guide/README.md) | الجدول الزمني (12/10 ← 12/23)، وجدول العناصر المطلوبة الاثني عشر، وفهرس الخطوات 1–10 | عند البداية، وعند اختيار خطوة اليوم |
| [docs/guide/01-run-structure.md](../docs/guide/01-run-structure.md) … [10-screens-4-5.md](../docs/guide/10-screens-4-5.md) | لكل خطوة: الهدف · الرسم التوضيحي · الشيفرة الأساسية · مواضع التعديل · الفحص الذاتي · الأخطاء الشائعة | أثناء تنفيذ تلك الخطوة |
| [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) | جدول العَرَض ← السبب ← الحل (عنوان المحاكي، المنفذ، CORS وغيرها) | عندما تتعثّر |
| [docs/guide/submission-checklist.md](../docs/guide/submission-checklist.md) | قائمة تحقق التسليم في 12/23 + قالب README للتسليم (7 عناوين وفق الفصل 4 من الدليل) | عند اللمسات الأخيرة |
| [docs/prompts/README.md](../docs/prompts/README.md) | طريقة كتابة موجّهات الذكاء الاصطناعي، ودورة التخطيط ← التنفيذ ← التحقق ← المراجعة، وجدول الخطوات × 4 أنواع | قبل استخدام أداة ذكاء اصطناعي |
| [docs/prompts/step01.md](../docs/prompts/step01.md) … [step10.md](../docs/prompts/step10.md) | موجّهات جاهزة للنسخ واللصق دفعة واحدة (4 لكل خطوة) | عند تنفيذ الخطوة مع الذكاء الاصطناعي |
| [docs/learn/README.md](../docs/learn/README.md) | خريطة التعلّم الذاتي: 12 موضوعًا، وقراءات لكل خطوة، ومجموعة أوراق بحثية | عندما تريد أن تفهم أكثر لماذا نفعل الأمور بهذه الطريقة |
| [docs/learn/lectures/README.md](../docs/learn/lectures/README.md) | شرائح المحاضرات الأسبوعية PDF (جدول الأسبوع · الموضوع · عدد الصفحات · الخطوة المرتبطة) | عند مراجعة محتوى المحاضرات، ومن قسم "مراجعة شرائح المحاضرات" في كل خطوة |
| [docs/goal.md](../docs/goal.md) · [menu.md](../docs/menu.md) · [progress.md](../docs/progress.md) | خطة المشروع النهائي · الإضافات المختارة وما استُبعد · سطر واحد لكل إيداع | من الإيداع الأول ومع كل إيداع |
| [AGENTS.md](../AGENTS.md) | الإيداع بعد الفحوص الثلاثة، وسطر سجل الذكاء الاصطناعي، ومنع أوامر إعادة كتابة السجل، وقواعد الشيفرة | عند إسناد العمل إلى أداة برمجة بالذكاء الاصطناعي |
| [docs/CHANGELOG.md](../docs/CHANGELOG.md) | كيف تغيّر القالب من الإصدار الأول إلى الرابع | عند متابعة تغييرات القالب الأصلي |

موضوعات مصادر التعلّم: [أساسيات عناصر واجهة Flutter](../docs/learn/flutter-basics.md) · [البرمجة غير المتزامنة والشبكات](../docs/learn/async-networking.md) · [إدارة الحالة](../docs/learn/state-management.md) · [النماذج والتحقق من المدخلات](../docs/learn/forms-validation.md) · [الحركة وإمكانية الوصول](../docs/learn/motion-accessibility.md) · [الاختبار](../docs/learn/testing.md) · [REST و json-server](../docs/learn/rest-json-server.md) · [Git وإدارة الإصدارات](../docs/learn/git-versioning.md) · [البرمجة بالتعاون مع الذكاء الاصطناعي](../docs/learn/ai-pair-programming.md) · [الأنماط المظلمة والأخلاقيات](../docs/learn/dark-patterns-ethics.md) · [مبادئ تجربة المستخدم الاستدلالية](../docs/learn/ux-heuristics.md) · [نشر التطبيق](../docs/learn/app-release.md)

---

## التقنيات المستخدمة والمبادئ الأساسية

| المجال | ما نستخدمه | أين |
|---|---|---|
| التطبيق | Flutter 3.44 · Dart 3 · Material 3 | `lib/` |
| الحالة | `provider` + `ChangeNotifier` | `lib/viewmodels/` |
| الشبكة | `http` + `Future` · `async`/`await` | `lib/data/place_repository.dart` |
| الخادم | json-server 0.17.4 (GET · POST · PATCH) | `server/` |
| الاختبار | اختبارات عناصر الواجهة عبر `flutter_test` + Repository وهمي | `test/` |
| النشر | من GitHub Actions إلى GitHub Pages (بناء بوضع العرض التجريبي) | `.github/workflows/pages.yml` |

لا تستخدم الشيفرة إلا الأساسيات التي دُرّست في المقرر. الحزم الخارجية اثنتان فقط: `provider` و `http`.

1. البنية ثلاثية الطبقات: الشاشة لا تعرف الخادم، بل ترسل طلباتها إلى ViewModel فقط. والمكان الوحيد الذي يتواصل مع الخادم هو Repository، لذا يكفي في الاختبارات ووضع العرض التجريبي استبدال Repository وحده.
2. الحالة في مكان واحد: الشاشة تقرأ الحالة فقط، وعند الحاجة إلى تغييرها تستدعي تابعًا في ViewModel. وعندما تتغير الحالة يُستدعى `notifyListeners()`.
3. عدم إخفاء الحالات الأربع: تظهر حالات التحميل · الخطأ · الفراغ · البيانات جميعها على الشاشة.
4. الحركة فقط عندما يكون لها سبب: هناك رسم متحرك واحد فقط يربط السياق بين الشاشات، وإذا كان `MediaQuery.disableAnimations` (تقليل الحركة) مفعّلًا فإن التطبيق يلتزم به.
5. افحص ثم أودِع: لا تُودَع إلا التغييرات التي تجتاز `flutter analyze && flutter test && flutter build web`، مقسّمة إلى أجزاء صغيرة. ولا تُستخدم أوامر إعادة كتابة السجل (`--force`، `rebase`، `reset --hard`، `--amend`).

---

## العلاقة بدليل المشروع النهائي v2.3

يتضمن هذا القالب العناصر المطلوبة في دليل المشروع النهائي v2.3 (عمل 3 شاشات على الأقل من 5، و Future · async/await، والتمييز بين Stateless · Stateful، والتحقق في Form، والحالات الأربع في FutureBuilder وغيرها) في صورة أمثلة تعمل فعلًا. العناصر الاثنا عشر كاملة وطريقة التحقق منها موجودة في [جدول العناصر المطلوبة في فهرس الدليل](../docs/guide/README.md). ذكر الدليل v2.3 تحت عنوان "ما الذي يختلف عن الاختبار النصفي" أربعة محاور يركّز عليها المشروع النهائي. وفيما يلي أين يمكنك رؤية كل منها في القالب.

| المحور | في القالب | الدليل · التعلّم |
|---|---|---|
| **① تطبيق يعمل فعلًا** | الصفحات الثلاث (القائمة · التفاصيل · النموذج) تقرأ من json-server (GET) وتكتب إليه (POST · PATCH ← يتغير `server/db.json`). تُعرض الحالات الأربع: التحميل · الخطأ · الفراغ · البيانات. وعند الضغط على المفضلة في التفاصيل يتغير القلب في القائمة أيضًا (مشاركة عبر Provider) | [الخطوة 2](../docs/guide/02-model-repository.md) · [الخطوة 3](../docs/guide/03-futurebuilder-states.md) · [الخطوة 4](../docs/guide/04-provider.md) · [الخطوة 5](../docs/guide/05-form-write.md) · [إدارة الحالة](../docs/learn/state-management.md) |
| **② الرسوم المتحركة** | `Hero` واحد من القائمة ← التفاصيل مع تعليق "لماذا يتحرك"، وعند تفعيل ☰ ← تقليل الحركة (Reduce Motion) يتم الانتقال مباشرة دون رسوم متحركة | [الخطوة 6](../docs/guide/06-animation-motion.md) · [الحركة وإمكانية الوصول](../docs/learn/motion-accessibility.md) |
| **③ التعاون مع الذكاء الاصطناعي** | قواعد `AGENTS.md`، والسطر الأخير في كل إيداع `AI: 도구 / 받아들임 / 고침 / 버림` (الأداة / ما قُبل / ما عُدّل / ما رُفض)، وبطاقة اقتراح الذكاء الاصطناعي داخل التطبيق (إجابة معدّة مسبقًا) | [الخطوة 7](../docs/guide/07-ai-collaboration.md) · [الموجّهات](../docs/prompts/README.md) · [البرمجة بالتعاون مع الذكاء الاصطناعي](../docs/learn/ai-pair-programming.md) |
| **④ تصميم يتضمن نمطًا مظلمًا واحدًا** | عند تفعيل ☰ ← مثال النمط المظلم، يعرض النموذج "مثال النمط المظلم" (خيار محدد مسبقًا) والنسخة الصادقة جنبًا إلى جنب | [الخطوة 8](../docs/guide/08-dark-pattern.md) · [الأنماط المظلمة والأخلاقيات](../docs/learn/dark-patterns-ethics.md) |

عند التسليم النهائي (12/23، الوسم `v2.0`) تعيد كتابة ملف README هذا ليصبح تقريرًا عن تطبيقك وفق العناوين السبعة في [قالب README للتسليم](../docs/guide/submission-checklist.md).

---

## تنبيه حول البيانات الشخصية

- لا تضع الاسم الحقيقي · الرقم الجامعي · معلومات الاتصال في README أو الإيداعات أو `docs/` أو `server/db.json` أو لقطات الشاشة. اكتب مراجعات المستخدمين بصيغة مثل "المستخدم A".
- لا تضع مفاتيح API · كلمات المرور في الشيفرة أو الإيداعات. السرّ الذي دُفع (push) مرة يبقى في السجل حتى لو حذفته، لذا غيّر المفتاح.
- ينطبق الأمر نفسه عند إرسال الموجّهات إلى أدوات الذكاء الاصطناعي: احذف المعلومات الشخصية من النص الأصلي للمراجعات قبل لصقه.

## المساهمة · الترخيص · الإشعارات

- اترك الأخطاء أو اقتراحات التحسين في Issues الخاصة بهذا المستودع. يعمل الطلاب المسجّلون في مستودعاتهم الخاصة (نسخ من القالب)، ولا يدفعون (push) مباشرة إلى هذا المستودع الأصلي.
- لا يوجد ملف ترخيص مفتوح المصدر مستقل. يمكن لطلاب GAI3008-01 نسخ المحتوى وتعديله بحرية لأجل المشروع النهائي، ولإعادة استخدام الوثائق لأغراض أخرى يُرجى السؤال عبر Issues.
- ملفات PDF لشرائح المحاضرات الأسبوعية هي مواد استُخدمت في مقرر GAI3008-01 ونُشرت للعموم. أُبقي على إسناد المصادر الأصلية للصور · الاقتباسات الخارجية داخل الشرائح كما هو.
- حقوق النشر للوثائق · الأوراق البحثية · مقاطع الفيديو الخارجية في مصادر التعلّم محفوظة لأصحابها الأصليين. يكتفي هذا المستودع بتقديم الروابط والمصادر.
- "المثال المُولَّد بالذكاء الاصطناعي" داخل التطبيق لا يستدعي الذكاء الاصطناعي في الوقت الفعلي، بل يعرض نصًا معدًّا مسبقًا.

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
(ⓒ 2026 Baryon Labs · مواد تعليمية لمقرر GAI3008-01 في جامعة يونسي)

</div>
