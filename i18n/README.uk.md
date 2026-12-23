<div align="center">

# Стартовий шаблон Flutter для фінального проєкту GAI3008

[한국어](../README.md) · [English](README.en.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (BR)](README.pt-BR.md) · [Русский](README.ru.md) · [Italiano](README.it.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md) · [Polski](README.pl.md) · [Nederlands](README.nl.md) · **Українська** · [Bahasa Melayu](README.ms.md)

Скопіюйте репозиторій через **Use this template**, а потім поступово замініть приклад застосунку «Gachigaja» (같이가자, тобто «Ходімо разом») своїм застосунком і заповніть обов'язкові елементи фінального проєкту GAI3008. Три екрани — список · деталі · форма — читають і записують дані через json-server.

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://docs.flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Demo](https://img.shields.io/badge/demo-GitHub%20Pages-2ea44f?logo=github)](https://hongsw.github.io/gai3008-final-starter/)
[![Deploy demo site](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml/badge.svg)](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml)
[![Use this template](https://img.shields.io/badge/Use%20this%20template-238636?logo=github&logoColor=white)](https://github.com/hongsw/gai3008-final-starter/generate)

[Демо](https://hongsw.github.io/gai3008-final-starter/) · [Посібник з підсумкового проєкту](https://hongsw.github.io/gai3008-final-starter/guide/) · [Старт за 5 хвилин](#старт-за-5-хвилин) · [Посібник](../docs/guide/README.md) · [Промпти](../docs/prompts/README.md) · [Навчальні матеріали](../docs/learn/README.md) · [Слайди лекцій](../docs/learn/lectures/README.md) (документація корейською)

<img src="../docs/screenshots/hero.png" alt="Три екрани: список · деталі · форма додавання" width="860">

</div>

«Gachigaja» — приклад застосунку, у якому збираються місця, куди хочеться вибратися разом. У своєму репозиторії, створеному з шаблону, ви поступово перетворюєте його на свій застосунок із проміжного іспиту й один за одним додаєте обов'язкові елементи фінального проєкту. У цьому README описано будову репозиторію і де лежать документи, а покроковий порядок роботи — у [docs/guide/](../docs/guide/README.md) (корейською).

Зміст: [Можливості](#можливості) · [Галерея екранів](#галерея-екранів) · [Старт за 5 хвилин](#старт-за-5-хвилин) · [Карта документації](#карта-документації) · [Технології](#технології-та-базові-принципи) · [Посібник v2.3](#відповідність-посібнику-до-фінального-проєкту-v23) · [Особисті дані](#обережно-з-особистими-даними)

---

## Можливості

| Екран | Які основи показує |
|---|---|
| Список | `FutureBuilder`: чотири стани (завантаження · помилка · порожньо · дані), GET до json-server |
| Деталі | спільне обране через Provider, перехід `Hero`, картка підказки ШІ (заздалегідь підготовлена відповідь) |
| Форма додавання · редагування | валідація `Form`, POST · PATCH, порівняння прикладу темного патерну з чесною версією |
| Екрани 4 · 5 | порожні місця під екрани вашого застосунку (`todo_screen.dart`) |

[Демо-сайт](https://hongsw.github.io/gai3008-final-starter/) працює без сервера, на списку в пам'яті (`DEMO=true`), тому після оновлення сторінки дані повертаються до початкових. У меню ☰ можна самостійно ввімкнути чотири стани, приклад темного патерну та «Зменшення руху» (Reduce Motion).

## Галерея екранів

Екрани чотирьох станів FutureBuilder. Користувач завжди бачить, що застосунок робить зараз.

<table>
  <tr>
    <td align="center" width="25%"><img src="../docs/screenshots/08_state_loading.png" alt="Завантаження" width="180"><br><sub>Завантаження</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/06_state_error.png" alt="Помилка" width="180"><br><sub>Помилка · повторити</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/07_state_empty.png" alt="Порожній список" width="180"><br><sub>Порожній список</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/01_list_data.png" alt="Дані" width="180"><br><sub>Дані</sub></td>
  </tr>
</table>

<details>
<summary><b>Ще 6 екранів: запис, спільний стан, темний патерн</b></summary>
<br>

<table>
  <tr>
    <td align="center" width="33%"><img src="../docs/screenshots/03_form_validation.png" alt="Валідація форми" width="220"><br><sub>Валідація форми: з порожнім полем не зберігається</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05_list_after_post.png" alt="Список після POST" width="220"><br><sub>Після POST запис з'являється у списку</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05b_detail_after_patch.png" alt="Деталі після PATCH" width="220"><br><sub>Після PATCH зміни видно в деталях</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="../docs/screenshots/02_detail_favorite_ai.png" alt="Обране і картка ШІ в деталях" width="220"><br><sub>Деталі: обране і приклад картки ШІ</sub></td>
    <td align="center"><img src="../docs/screenshots/02b_list_shared_favorite.png" alt="Обране, спільне зі списком" width="220"><br><sub>Спільний стан через Provider: сердечка й лічильник у списку</sub></td>
    <td align="center"><img src="../docs/screenshots/04_form_darkpattern.png" alt="Порівняння темного патерну" width="220"><br><sub>Приклад темного патерну і чесна версія</sub></td>
  </tr>
</table>

</details>

---

## Старт за 5 хвилин

Що знадобиться: Flutter 3.44 або новіший, Node.js 18 або новіший.

1. Копія у свій репозиторій: угорі сторінки GitHub натисніть **Use this template** → Create a new repository, потім виконайте `git clone`.
2. Запуск сервера (термінал A): виконайте `cd server && npm i && npm run mock` — дані з'являться за адресою http://localhost:3000/places
3. Запуск застосунку (термінал B): виконайте `flutter pub get && flutter run -d chrome`. Застосунок також запускається на macOS, в емуляторі Android і на фізичному пристрої.
4. Три перевірки: робіть коміт лише тоді, коли `flutter analyze && flutter test && flutter build web` проходять без помилок.
5. Перший коміт: заповніть [docs/goal.md](../docs/goal.md) і останнім рядком повідомлення коміту напишіть `AI: 도구 / 받아들임 / 고침 / 버림` (інструмент / прийнято / змінено / відхилено).

| Де запускаєте | Адреса сервера | Як змінити |
|---|---|---|
| Chrome · macOS · симулятор iOS | `http://localhost:3000` | за замовчуванням |
| Емулятор Android | `http://10.0.2.2:3000` | за замовчуванням (автоматично) |
| Фізичний пристрій (та сама мережа Wi-Fi) | `http://<PC IP>:3000` | `--dart-define=API_BASE=http://192.168.0.10:3000` |
| Без сервера (демо-режим) | немає | `--dart-define=DEMO=true` |

Якщо щось не виходить, почніть із [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md). Далі — [крок 1 посібника](../docs/guide/01-run-structure.md).

---

## Що всередині

<details>
<summary><b>Показати структуру папок</b></summary>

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

(Пояснення в дереві — корейською.) `lib/` поділено на три шари: екран → ViewModel → Repository. У `server/` лежить json-server, а в `docs/` — посібник, промпти, навчальні матеріали й шаблони для заповнення.

---

## Карта документації

Усі документи нижче написано корейською; за потреби скористайтеся вбудованим перекладачем браузера.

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

| Документ | Що всередині | Коли відкривати |
|---|---|---|
| [docs/guide/README.md](../docs/guide/README.md) | розклад (10.12 → 23.12), таблиця 12 обов'язкових елементів, зміст кроків 1–10 | на самому початку і коли обираєте крок на сьогодні |
| [docs/guide/01-run-structure.md](../docs/guide/01-run-structure.md) … [10-screens-4-5.md](../docs/guide/10-screens-4-5.md) | для кожного кроку: мета · схема · ключовий код · що змінювати · самоперевірка · типові помилки | коли виконуєте цей крок |
| [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) | таблиця «симптом → причина → рішення» (адреса емулятора, порт, CORS тощо) | коли щось не виходить |
| [docs/guide/submission-checklist.md](../docs/guide/submission-checklist.md) | чек-лист здачі до 23.12 + шаблон README для здачі (7 пунктів змісту з розділу 4 посібника) | на завершальному етапі |
| [docs/prompts/README.md](../docs/prompts/README.md) | як писати промпти для ШІ, цикл «планування → реалізація → перевірка → рев'ю», таблиця «крок × 4 типи» | перед тим як братися за ШІ-інструменти |
| [docs/prompts/step01.md](../docs/prompts/step01.md) … [step10.md](../docs/prompts/step10.md) | готові промпти на один запит, щоб скопіювати й вставити (по 4 на крок) | коли проходите цей крок разом зі ШІ |
| [docs/learn/README.md](../docs/learn/README.md) | карта самостійного навчання: 12 тем, що почитати до кожного кроку, добірка статей | коли хочеться глибше зрозуміти, чому все зроблено саме так |
| [docs/learn/lectures/README.md](../docs/learn/lectures/README.md) | слайди лекцій за тижнями в PDF (таблиця: тиждень · тема · кількість сторінок · пов'язаний крок) | щоб освіжити матеріал занять; за посиланням «переглянути слайди лекцій» у кожному кроці |
| [docs/goal.md](../docs/goal.md) · [menu.md](../docs/menu.md) · [progress.md](../docs/progress.md) | план фінального проєкту · обрані розширення і те, від чого відмовилися · по рядку на кожен коміт | від першого коміту й під час кожного наступного |
| [AGENTS.md](../AGENTS.md) | коміт лише після трьох перевірок, рядок журналу ШІ, заборона команд, що переписують історію, правила коду | коли доручаєте роботу ШІ-інструменту для програмування |
| [docs/CHANGELOG.md](../docs/CHANGELOG.md) | як шаблон змінювався з 1-ї по 4-ту редакцію | щоб стежити за змінами вихідного шаблону |

Теми навчальних матеріалів: [Основи віджетів Flutter](../docs/learn/flutter-basics.md) · [Асинхронність і мережа](../docs/learn/async-networking.md) · [Керування станом](../docs/learn/state-management.md) · [Форми та валідація введення](../docs/learn/forms-validation.md) · [Рух і доступність](../docs/learn/motion-accessibility.md) · [Тестування](../docs/learn/testing.md) · [REST і json-server](../docs/learn/rest-json-server.md) · [Git і версії](../docs/learn/git-versioning.md) · [Програмування в парі зі ШІ](../docs/learn/ai-pair-programming.md) · [Темні патерни та етика](../docs/learn/dark-patterns-ethics.md) · [UX-евристики](../docs/learn/ux-heuristics.md) · [Публікація застосунку](../docs/learn/app-release.md)

---

## Технології та базові принципи

| Сфера | Що використовуємо | Де |
|---|---|---|
| Застосунок | Flutter 3.44 · Dart 3 · Material 3 | `lib/` |
| Стан | `provider` + `ChangeNotifier` | `lib/viewmodels/` |
| Мережа | `http` + `Future` · `async`/`await` | `lib/data/place_repository.dart` |
| Сервер | json-server 0.17.4 (GET · POST · PATCH) | `server/` |
| Тести | віджет-тести `flutter_test` + фейковий Repository | `test/` |
| Розгортання | GitHub Actions → GitHub Pages (збірка в демо-режимі) | `.github/workflows/pages.yml` |

У коді використано лише основи, які ми пройшли на заняттях. Зовнішніх пакетів лише два: `provider` і `http`.

1. Три шари: екран нічого не знає про сервер і лише звертається до ViewModel. Із сервером спілкується тільки Repository, тому в тестах і демо-режимі підмінюється лише він.
2. Стан в одному місці: екрани лише читають стан, а щоб змінити його, викликають методи ViewModel. Коли стан змінюється, викликається `notifyListeners()`.
3. Не ховати чотири стани: на екрані відображаються всі стани — завантаження · помилка · порожньо · дані.
4. Рух лише тоді, коли є причина: анімація одна — та, що зв'язує контекст між екранами, а якщо ввімкнено `MediaQuery.disableAnimations` («Зменшення руху»), застосунок це враховує.
5. Спершу перевірка, потім коміт: у коміт потрапляють лише зміни, що пройшли `flutter analyze && flutter test && flutter build web`, і невеликими порціями. Команди, що переписують історію (`--force`, `rebase`, `reset --hard`, `--amend`), не використовуються.

---

## Відповідність посібнику до фінального проєкту v2.3

У шаблоні вже є робочі приклади обов'язкових елементів із посібника до фінального проєкту v2.3 (працюють щонайменше 3 з 5 екранів, Future · async/await, розділення Stateless · Stateful, валідація Form, чотири стани FutureBuilder тощо). Усі 12 елементів і способи їх перевірки — у [таблиці обов'язкових елементів у змісті посібника](../docs/guide/README.md). У розділі «Чим фінальний проєкт відрізняється від проміжного» посібник v2.3 виділяє чотири акценти фінального проєкту. Де кожен із них знайти в шаблоні — у таблиці нижче.

| Акцент | У шаблоні | Посібник · навчання |
|---|---|---|
| **① Застосунок, який справді працює** | Три сторінки — список · деталі · форма — читають (GET) і записують (POST · PATCH → змінюється `server/db.json`) дані через json-server. Показуються чотири стани: завантаження · помилка · порожньо · дані. Якщо позначити обране в деталях, сердечко у списку теж змінюється (спільний стан через Provider) | [Крок 2](../docs/guide/02-model-repository.md) · [Крок 3](../docs/guide/03-futurebuilder-states.md) · [Крок 4](../docs/guide/04-provider.md) · [Крок 5](../docs/guide/05-form-write.md) · [Керування станом](../docs/learn/state-management.md) |
| **② Анімація** | Один `Hero` під час переходу список → деталі й коментар «чому це рухається»; якщо ввімкнути ☰ → «Зменшення руху» (Reduce Motion), перехід відбувається одразу, без анімації | [Крок 6](../docs/guide/06-animation-motion.md) · [Рух і доступність](../docs/learn/motion-accessibility.md) |
| **③ Співпраця зі ШІ** | Правила `AGENTS.md`, останній рядок кожного коміту `AI: 도구 / 받아들임 / 고침 / 버림` (інструмент / прийнято / змінено / відхилено), картка підказки ШІ в застосунку (заздалегідь підготовлена відповідь) | [Крок 7](../docs/guide/07-ai-collaboration.md) · [Промпти](../docs/prompts/README.md) · [Програмування в парі зі ШІ](../docs/learn/ai-pair-programming.md) |
| **④ Дизайн з одним темним патерном** | Якщо ввімкнути ☰ → приклад темного патерну, у формі поруч з'являються «приклад темного патерну» (заздалегідь позначений варіант) і чесна версія | [Крок 8](../docs/guide/08-dark-pattern.md) · [Темні патерни та етика](../docs/learn/dark-patterns-ethics.md) |

До фінальної здачі (23.12, тег `v2.0`) перепишіть цей README на звіт про свій застосунок за 7 пунктами змісту з [шаблону README для здачі](../docs/guide/submission-checklist.md).

---

## Обережно з особистими даними

- Не вказуйте справжнє ім'я · номер студентського квитка · контакти в README, комітах, `docs/`, `server/db.json` і на скриншотах. Відгуки користувачів підписуйте як «Користувач A».
- Не додавайте API-ключі · паролі в код і коміти. Секрет, який хоч раз потрапив у push, залишається в історії навіть після видалення, тому змініть ключ.
- Те саме стосується промптів для ШІ-інструментів: перш ніж вставити текст відгуку, видаліть із нього особисті дані.

## Участь · ліцензія · примітки

- Про помилки та ідеї щодо покращення пишіть в Issues цього репозиторію. Студенти курсу працюють у своїх репозиторіях (копіях шаблону) і не роблять push безпосередньо в цей вихідний репозиторій.
- Окремого файлу з відкритою ліцензією немає. Студенти GAI3008-01 можуть вільно копіювати й змінювати матеріали для фінального проєкту; якщо хочете використати документи для інших цілей, напишіть в Issues.
- PDF зі слайдами лекцій за тижнями — оприлюднені матеріали занять GAI3008-01. Зазначення джерел для зовнішніх зображень · цитат у слайдах збережено без змін.
- Авторські права на зовнішні документи · статті · відео з навчальних матеріалів належать їхнім авторам. Цей репозиторій лише наводить посилання та джерела.
- «Приклад, створений ШІ» у застосунку не звертається до ШІ в реальному часі, а показує заздалегідь підготовлений текст.

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
(ⓒ 2026 Baryon Labs · навчальні матеріали курсу GAI3008-01, Університет Йонсе)
