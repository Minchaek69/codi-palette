<div align="center">

# Стартовый шаблон Flutter для финального проекта GAI3008

[한국어](../README.md) · [English](README.en.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (BR)](README.pt-BR.md) · **Русский** · [Italiano](README.it.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md) · [Polski](README.pl.md) · [Nederlands](README.nl.md) · [Українська](README.uk.md) · [Bahasa Melayu](README.ms.md)

Скопируйте репозиторий через **Use this template**, затем постепенно замените пример приложения «Gachigaja» (같이가자, то есть «Пойдём вместе») своим приложением и закройте обязательные элементы финального проекта GAI3008. Три экрана — список · детали · форма — читают и записывают данные через json-server.

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://docs.flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Demo](https://img.shields.io/badge/demo-GitHub%20Pages-2ea44f?logo=github)](https://hongsw.github.io/gai3008-final-starter/)
[![Deploy demo site](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml/badge.svg)](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml)
[![Use this template](https://img.shields.io/badge/Use%20this%20template-238636?logo=github&logoColor=white)](https://github.com/hongsw/gai3008-final-starter/generate)

[Демо](https://hongsw.github.io/gai3008-final-starter/) · [Руководство по итоговому проекту](https://hongsw.github.io/gai3008-final-starter/guide/) · [Старт за 5 минут](#старт-за-5-минут) · [Руководство](../docs/guide/README.md) · [Промпты](../docs/prompts/README.md) · [Учебные материалы](../docs/learn/README.md) · [Слайды лекций](../docs/learn/lectures/README.md) (документация на корейском)

<img src="../docs/screenshots/hero.png" alt="Три экрана: список · детали · форма добавления" width="860">

</div>

«Gachigaja» — пример приложения, в котором собраны места, куда хочется съездить вместе. В своём репозитории, созданном из шаблона, вы постепенно превращаете его в своё приложение с промежуточного экзамена и одно за другим добавляете обязательные элементы финального проекта. В этом README описано устройство репозитория и где лежат документы, а пошаговый порядок работы — в [docs/guide/](../docs/guide/README.md) (на корейском).

Содержание: [Возможности](#возможности) · [Галерея экранов](#галерея-экранов) · [Старт за 5 минут](#старт-за-5-минут) · [Карта документации](#карта-документации) · [Технологии](#технологии-и-базовые-принципы) · [Руководство v2.3](#связь-с-руководством-к-финальному-проекту-v23) · [Личные данные](#осторожно-с-личными-данными)

---

## Возможности

| Экран | Какие основы показывает |
|---|---|
| Список | `FutureBuilder`: четыре состояния (загрузка · ошибка · пусто · данные), GET к json-server |
| Детали | общее избранное через Provider, переход `Hero`, карточка подсказки ИИ (заранее подготовленный ответ) |
| Форма добавления · редактирования | валидация `Form`, POST · PATCH, сравнение примера тёмного паттерна с честной версией |
| Экраны 4 · 5 | пустые места под экраны вашего приложения (`todo_screen.dart`) |

[Демо-сайт](https://hongsw.github.io/gai3008-final-starter/) работает без сервера, на списке в памяти (`DEMO=true`), поэтому после обновления страницы данные возвращаются к исходным. В меню ☰ можно самому включить четыре состояния, пример тёмного паттерна и «Уменьшение движения» (Reduce Motion).

## Галерея экранов

Экраны четырёх состояний FutureBuilder. Пользователь всегда видит, что приложение делает в данный момент.

<table>
  <tr>
    <td align="center" width="25%"><img src="../docs/screenshots/08_state_loading.png" alt="Загрузка" width="180"><br><sub>Загрузка</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/06_state_error.png" alt="Ошибка" width="180"><br><sub>Ошибка · повторить</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/07_state_empty.png" alt="Пустой список" width="180"><br><sub>Пустой список</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/01_list_data.png" alt="Данные" width="180"><br><sub>Данные</sub></td>
  </tr>
</table>

<details>
<summary><b>Ещё 6 экранов: запись, общее состояние, тёмный паттерн</b></summary>
<br>

<table>
  <tr>
    <td align="center" width="33%"><img src="../docs/screenshots/03_form_validation.png" alt="Валидация формы" width="220"><br><sub>Валидация формы: с пустым полем не сохраняется</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05_list_after_post.png" alt="Список после POST" width="220"><br><sub>После POST запись появляется в списке</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05b_detail_after_patch.png" alt="Детали после PATCH" width="220"><br><sub>После PATCH изменения видны в деталях</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="../docs/screenshots/02_detail_favorite_ai.png" alt="Избранное и карточка ИИ в деталях" width="220"><br><sub>Детали: избранное и пример карточки ИИ</sub></td>
    <td align="center"><img src="../docs/screenshots/02b_list_shared_favorite.png" alt="Избранное, общее со списком" width="220"><br><sub>Общее состояние через Provider: сердечки и счётчик в списке</sub></td>
    <td align="center"><img src="../docs/screenshots/04_form_darkpattern.png" alt="Сравнение тёмного паттерна" width="220"><br><sub>Пример тёмного паттерна и честная версия</sub></td>
  </tr>
</table>

</details>

---

## Старт за 5 минут

Что понадобится: Flutter 3.44 или новее, Node.js 18 или новее.

1. Копия в свой репозиторий: вверху страницы GitHub нажмите **Use this template** → Create a new repository, затем выполните `git clone`.
2. Запуск сервера (терминал A): выполните `cd server && npm i && npm run mock` — данные появятся по адресу http://localhost:3000/places
3. Запуск приложения (терминал B): выполните `flutter pub get && flutter run -d chrome`. Приложение также запускается на macOS, в эмуляторе Android и на физическом устройстве.
4. Три проверки: делайте коммит, только когда `flutter analyze && flutter test && flutter build web` проходят без ошибок.
5. Первый коммит: заполните [docs/goal.md](../docs/goal.md) и последней строкой сообщения коммита напишите `AI: 도구 / 받아들임 / 고침 / 버림` (инструмент / принято / изменено / отклонено).

| Где запускаете | Адрес сервера | Как изменить |
|---|---|---|
| Chrome · macOS · симулятор iOS | `http://localhost:3000` | по умолчанию |
| Эмулятор Android | `http://10.0.2.2:3000` | по умолчанию (автоматически) |
| Физическое устройство (та же сеть Wi-Fi) | `http://<PC IP>:3000` | `--dart-define=API_BASE=http://192.168.0.10:3000` |
| Без сервера (демо-режим) | нет | `--dart-define=DEMO=true` |

Если что-то не получается, начните с [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md). Дальше — [шаг 1 руководства](../docs/guide/01-run-structure.md).

---

## Что внутри

<details>
<summary><b>Показать структуру папок</b></summary>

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

(Пояснения в дереве — на корейском.) `lib/` разделён на три слоя: экран → ViewModel → Repository. В `server/` лежит json-server, а в `docs/` — руководство, промпты, учебные материалы и шаблоны для заполнения.

---

## Карта документации

Все документы ниже написаны на корейском; при необходимости воспользуйтесь встроенным переводчиком браузера.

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

| Документ | Что внутри | Когда открывать |
|---|---|---|
| [docs/guide/README.md](../docs/guide/README.md) | расписание (10.12 → 23.12), таблица 12 обязательных элементов, оглавление шагов 1–10 | в самом начале и когда выбираете шаг на сегодня |
| [docs/guide/01-run-structure.md](../docs/guide/01-run-structure.md) … [10-screens-4-5.md](../docs/guide/10-screens-4-5.md) | для каждого шага: цель · схема · ключевой код · что менять · самопроверка · типичные ошибки | когда выполняете этот шаг |
| [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) | таблица «симптом → причина → решение» (адрес эмулятора, порт, CORS и т. д.) | когда что-то не получается |
| [docs/guide/submission-checklist.md](../docs/guide/submission-checklist.md) | чек-лист сдачи к 23.12 + шаблон README для сдачи (7 пунктов оглавления из главы 4 руководства) | на завершающем этапе |
| [docs/prompts/README.md](../docs/prompts/README.md) | как писать промпты для ИИ, цикл «планирование → реализация → проверка → ревью», таблица «шаг × 4 типа» | перед тем как браться за ИИ-инструменты |
| [docs/prompts/step01.md](../docs/prompts/step01.md) … [step10.md](../docs/prompts/step10.md) | готовые промпты на один запрос, чтобы скопировать и вставить (по 4 на шаг) | когда проходите этот шаг вместе с ИИ |
| [docs/learn/README.md](../docs/learn/README.md) | карта самостоятельного изучения: 12 тем, что почитать к каждому шагу, подборка статей | когда хочется глубже понять, почему всё сделано именно так |
| [docs/learn/lectures/README.md](../docs/learn/lectures/README.md) | слайды лекций по неделям в PDF (таблица: неделя · тема · число страниц · связанный шаг) | чтобы освежить материал занятий; по ссылке «пересмотреть слайды лекций» в каждом шаге |
| [docs/goal.md](../docs/goal.md) · [menu.md](../docs/menu.md) · [progress.md](../docs/progress.md) | план финального проекта · выбранные расширения и то, от чего отказались · по строке на каждый коммит | с первого коммита и при каждом следующем |
| [AGENTS.md](../AGENTS.md) | коммит только после трёх проверок, строка журнала ИИ, запрет команд, переписывающих историю, правила кода | когда поручаете работу ИИ-инструменту для программирования |
| [docs/CHANGELOG.md](../docs/CHANGELOG.md) | как шаблон менялся с 1-й по 4-ю редакцию | чтобы следить за изменениями исходного шаблона |

Темы учебных материалов: [Основы виджетов Flutter](../docs/learn/flutter-basics.md) · [Асинхронность и сеть](../docs/learn/async-networking.md) · [Управление состоянием](../docs/learn/state-management.md) · [Формы и валидация ввода](../docs/learn/forms-validation.md) · [Движение и доступность](../docs/learn/motion-accessibility.md) · [Тестирование](../docs/learn/testing.md) · [REST и json-server](../docs/learn/rest-json-server.md) · [Git и версии](../docs/learn/git-versioning.md) · [Программирование в паре с ИИ](../docs/learn/ai-pair-programming.md) · [Тёмные паттерны и этика](../docs/learn/dark-patterns-ethics.md) · [UX-эвристики](../docs/learn/ux-heuristics.md) · [Публикация приложения](../docs/learn/app-release.md)

---

## Технологии и базовые принципы

| Область | Что используем | Где |
|---|---|---|
| Приложение | Flutter 3.44 · Dart 3 · Material 3 | `lib/` |
| Состояние | `provider` + `ChangeNotifier` | `lib/viewmodels/` |
| Сеть | `http` + `Future` · `async`/`await` | `lib/data/place_repository.dart` |
| Сервер | json-server 0.17.4 (GET · POST · PATCH) | `server/` |
| Тесты | виджет-тесты `flutter_test` + фейковый Repository | `test/` |
| Развёртывание | GitHub Actions → GitHub Pages (сборка в демо-режиме) | `.github/workflows/pages.yml` |

В коде используются только основы, пройденные на занятиях. Внешних пакетов всего два: `provider` и `http`.

1. Три слоя: экран ничего не знает о сервере и только обращается к ViewModel. С сервером общается один лишь Repository, поэтому в тестах и демо-режиме подменяется только он.
2. Состояние в одном месте: экраны только читают состояние, а чтобы изменить его, вызывают методы ViewModel. При изменении состояния вызывается `notifyListeners()`.
3. Не прятать четыре состояния: на экране отображаются все состояния — загрузка · ошибка · пусто · данные.
4. Движение только по делу: анимация одна — та, что связывает контекст между экранами, а если включено `MediaQuery.disableAnimations` («Уменьшение движения»), приложение это учитывает.
5. Сначала проверка, потом коммит: в коммит попадают только изменения, прошедшие `flutter analyze && flutter test && flutter build web`, и небольшими порциями. Команды, переписывающие историю (`--force`, `rebase`, `reset --hard`, `--amend`), не используются.

---

## Связь с руководством к финальному проекту v2.3

В шаблоне уже есть работающие примеры обязательных элементов из руководства к финальному проекту v2.3 (работают не менее 3 из 5 экранов, Future · async/await, разделение Stateless · Stateful, валидация Form, четыре состояния FutureBuilder и др.). Все 12 элементов и способы их проверки — в [таблице обязательных элементов в оглавлении руководства](../docs/guide/README.md). В разделе «Чем финальный проект отличается от промежуточного» руководство v2.3 выделяет четыре акцента финального проекта. Где каждый из них найти в шаблоне — в таблице ниже.

| Акцент | В шаблоне | Руководство · изучение |
|---|---|---|
| **① Приложение, которое действительно работает** | Три страницы — список · детали · форма — читают (GET) и записывают (POST · PATCH → меняется `server/db.json`) данные через json-server. Показываются четыре состояния: загрузка · ошибка · пусто · данные. Если отметить избранное в деталях, сердечко в списке тоже меняется (общее состояние через Provider) | [Шаг 2](../docs/guide/02-model-repository.md) · [Шаг 3](../docs/guide/03-futurebuilder-states.md) · [Шаг 4](../docs/guide/04-provider.md) · [Шаг 5](../docs/guide/05-form-write.md) · [Управление состоянием](../docs/learn/state-management.md) |
| **② Анимация** | Один `Hero` при переходе список → детали и комментарий «почему это движется»; если включить ☰ → «Уменьшение движения» (Reduce Motion), переход происходит сразу, без анимации | [Шаг 6](../docs/guide/06-animation-motion.md) · [Движение и доступность](../docs/learn/motion-accessibility.md) |
| **③ Совместная работа с ИИ** | Правила `AGENTS.md`, последняя строка каждого коммита `AI: 도구 / 받아들임 / 고침 / 버림` (инструмент / принято / изменено / отклонено), карточка подсказки ИИ в приложении (заранее подготовленный ответ) | [Шаг 7](../docs/guide/07-ai-collaboration.md) · [Промпты](../docs/prompts/README.md) · [Программирование в паре с ИИ](../docs/learn/ai-pair-programming.md) |
| **④ Дизайн с одним тёмным паттерном** | Если включить ☰ → пример тёмного паттерна, в форме рядом появляются «пример тёмного паттерна» (заранее отмеченный вариант) и честная версия | [Шаг 8](../docs/guide/08-dark-pattern.md) · [Тёмные паттерны и этика](../docs/learn/dark-patterns-ethics.md) |

К финальной сдаче (23.12, тег `v2.0`) перепишите этот README в отчёт о своём приложении по 7 пунктам оглавления из [шаблона README для сдачи](../docs/guide/submission-checklist.md).

---

## Осторожно с личными данными

- Не указывайте настоящее имя · номер студенческого билета · контакты в README, коммитах, `docs/`, `server/db.json` и на скриншотах. Отзывы пользователей подписывайте как «Пользователь A».
- Не добавляйте API-ключи · пароли в код и коммиты. Секрет, который хоть раз попал в push, остаётся в истории даже после удаления, поэтому смените ключ.
- То же касается промптов для ИИ-инструментов: прежде чем вставить текст отзыва, удалите из него личные данные.

## Участие · лицензия · примечания

- Об ошибках и идеях по улучшению пишите в Issues этого репозитория. Студенты курса работают в своих репозиториях (копиях шаблона) и не делают push напрямую в этот исходный репозиторий.
- Отдельного файла с открытой лицензией нет. Студенты GAI3008-01 могут свободно копировать и изменять материалы для финального проекта; если хотите использовать документы для других целей, напишите в Issues.
- PDF со слайдами лекций по неделям — опубликованные материалы занятий GAI3008-01. Указания источников для внешних изображений · цитат в слайдах сохранены без изменений.
- Авторские права на внешние документы · статьи · видео из учебных материалов принадлежат их авторам. Этот репозиторий только приводит ссылки и источники.
- «Пример, созданный ИИ» в приложении не обращается к ИИ в реальном времени, а показывает заранее подготовленный текст.

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
(ⓒ 2026 Baryon Labs · учебные материалы курса GAI3008-01, Университет Йонсе)
