<div align="center">

# Szablon startowy Flutter do projektu końcowego GAI3008

[한국어](../README.md) · [English](README.en.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (BR)](README.pt-BR.md) · [Русский](README.ru.md) · [Italiano](README.it.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md) · **Polski** · [Nederlands](README.nl.md) · [Українська](README.uk.md) · [Bahasa Melayu](README.ms.md)

Skopiuj repozytorium przyciskiem **Use this template**, a potem krok po kroku zamieniaj przykładową aplikację „Gachigaja” (같이가자, czyli „Chodźmy razem”) na własną i uzupełniaj wymagane elementy projektu końcowego GAI3008. Trzy ekrany — lista · szczegóły · formularz — odczytują i zapisują dane przez json-server.

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://docs.flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Demo](https://img.shields.io/badge/demo-GitHub%20Pages-2ea44f?logo=github)](https://hongsw.github.io/gai3008-final-starter/)
[![Deploy demo site](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml/badge.svg)](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml)
[![Use this template](https://img.shields.io/badge/Use%20this%20template-238636?logo=github&logoColor=white)](https://github.com/hongsw/gai3008-final-starter/generate)

[Demo](https://hongsw.github.io/gai3008-final-starter/) · [Przewodnik po projekcie końcowym](https://hongsw.github.io/gai3008-final-starter/guide/) · [Start w 5 minut](#start-w-5-minut) · [Przewodnik](../docs/guide/README.md) · [Prompty](../docs/prompts/README.md) · [Materiały do nauki](../docs/learn/README.md) · [Slajdy z wykładów](../docs/learn/lectures/README.md) (dokumentacja po koreańsku)

<img src="../docs/screenshots/hero.png" alt="Trzy ekrany: lista · szczegóły · formularz dodawania" width="860">

</div>

„Gachigaja” to przykładowa aplikacja, w której zbiera się miejsca, do których chce się pojechać razem. We własnym repozytorium utworzonym z szablonu stopniowo przerabiasz ją na swoją aplikację z kolokwium śródsemestralnego i po kolei dodajesz wymagane elementy projektu końcowego. Ten README opisuje budowę repozytorium i to, gdzie leżą dokumenty, a instrukcja krok po kroku znajduje się w [docs/guide/](../docs/guide/README.md) (po koreańsku).

Spis treści: [Funkcje](#funkcje) · [Galeria ekranów](#galeria-ekranów) · [Start w 5 minut](#start-w-5-minut) · [Mapa dokumentacji](#mapa-dokumentacji) · [Stos technologiczny](#stos-technologiczny-i-podstawowe-zasady) · [Przewodnik v2.3](#związek-z-przewodnikiem-do-projektu-końcowego-v23) · [Dane osobowe](#uwaga-na-dane-osobowe)

---

## Funkcje

| Ekran | Jakie podstawy pokazuje |
|---|---|
| Lista | `FutureBuilder`: cztery stany (ładowanie · błąd · pusto · dane), GET do json-server |
| Szczegóły | ulubione współdzielone przez Provider, przejście `Hero`, karta sugestii AI (wcześniej przygotowana odpowiedź) |
| Formularz dodawania · edycji | walidacja `Form`, POST · PATCH, porównanie przykładu dark patternu z uczciwą wersją |
| Ekrany 4 · 5 | puste miejsca na ekrany Twojej aplikacji (`todo_screen.dart`) |

[Strona demo](https://hongsw.github.io/gai3008-final-starter/) działa bez serwera, na liście trzymanej w pamięci (`DEMO=true`), więc po odświeżeniu dane wracają do stanu początkowego. W menu ☰ możesz samodzielnie włączyć cztery stany, przykład dark patternu i „Ogranicz ruch” (Reduce Motion).

## Galeria ekranów

Ekrany czterech stanów FutureBuilder. Użytkownik zawsze wie, co aplikacja w danej chwili robi.

<table>
  <tr>
    <td align="center" width="25%"><img src="../docs/screenshots/08_state_loading.png" alt="Ładowanie" width="180"><br><sub>Ładowanie</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/06_state_error.png" alt="Błąd" width="180"><br><sub>Błąd · spróbuj ponownie</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/07_state_empty.png" alt="Pusta lista" width="180"><br><sub>Pusta lista</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/01_list_data.png" alt="Dane" width="180"><br><sub>Dane</sub></td>
  </tr>
</table>

<details>
<summary><b>Jeszcze 6 ekranów: zapis, współdzielony stan, dark pattern</b></summary>
<br>

<table>
  <tr>
    <td align="center" width="33%"><img src="../docs/screenshots/03_form_validation.png" alt="Walidacja formularza" width="220"><br><sub>Walidacja formularza: z pustym polem nie da się zapisać</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05_list_after_post.png" alt="Lista po POST" width="220"><br><sub>Po POST wpis pojawia się na liście</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05b_detail_after_patch.png" alt="Szczegóły po PATCH" width="220"><br><sub>Po PATCH zmiany widać w szczegółach</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="../docs/screenshots/02_detail_favorite_ai.png" alt="Ulubione i karta AI w szczegółach" width="220"><br><sub>Szczegóły: ulubione i przykładowa karta AI</sub></td>
    <td align="center"><img src="../docs/screenshots/02b_list_shared_favorite.png" alt="Ulubione współdzielone z listą" width="220"><br><sub>Współdzielenie przez Provider: serduszka i licznik na liście</sub></td>
    <td align="center"><img src="../docs/screenshots/04_form_darkpattern.png" alt="Porównanie dark patternu" width="220"><br><sub>Przykład dark patternu i uczciwa wersja</sub></td>
  </tr>
</table>

</details>

---

## Start w 5 minut

Wymagania: Flutter 3.44 lub nowszy, Node.js 18 lub nowszy.

1. Kopia we własnym repozytorium: na górze strony GitHub kliknij **Use this template** → Create a new repository, a potem wykonaj `git clone`.
2. Uruchomienie serwera (terminal A): wykonaj `cd server && npm i && npm run mock` — dane będą widoczne pod adresem http://localhost:3000/places
3. Uruchomienie aplikacji (terminal B): wykonaj `flutter pub get && flutter run -d chrome`. Aplikacja działa też na macOS, w emulatorze Androida i na fizycznym urządzeniu.
4. Trzy sprawdzenia: commituj dopiero wtedy, gdy `flutter analyze && flutter test && flutter build web` przechodzą bez błędów.
5. Pierwszy commit: uzupełnij [docs/goal.md](../docs/goal.md) i w ostatniej linii wiadomości commita wpisz `AI: 도구 / 받아들임 / 고침 / 버림` (narzędzie / przyjęte / poprawione / odrzucone).

| Gdzie uruchamiasz | Adres serwera | Jak zmienić |
|---|---|---|
| Chrome · macOS · symulator iOS | `http://localhost:3000` | domyślnie |
| Emulator Androida | `http://10.0.2.2:3000` | domyślnie (automatycznie) |
| Fizyczne urządzenie (ta sama sieć Wi-Fi) | `http://<PC IP>:3000` | `--dart-define=API_BASE=http://192.168.0.10:3000` |
| Bez serwera (tryb demo) | brak | `--dart-define=DEMO=true` |

Jeśli coś nie działa, zacznij od [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md). Potem przejdź do [kroku 1 przewodnika](../docs/guide/01-run-structure.md).

---

## Co jest w środku

<details>
<summary><b>Pokaż strukturę folderów</b></summary>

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

(Opisy w drzewie są po koreańsku.) `lib/` dzieli się na trzy warstwy: ekran → ViewModel → Repository. W `server/` jest json-server, a w `docs/` — przewodnik, prompty, materiały do nauki i szablony do uzupełnienia.

---

## Mapa dokumentacji

Wszystkie poniższe dokumenty są napisane po koreańsku; w razie potrzeby skorzystaj z wbudowanego tłumacza przeglądarki.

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

| Dokument | Co zawiera | Kiedy zajrzeć |
|---|---|---|
| [docs/guide/README.md](../docs/guide/README.md) | harmonogram (10.12 → 23.12), tabela 12 wymaganych elementów, spis kroków 1–10 | na samym początku i przy wyborze kroku na dziś |
| [docs/guide/01-run-structure.md](../docs/guide/01-run-structure.md) … [10-screens-4-5.md](../docs/guide/10-screens-4-5.md) | dla każdego kroku: cel · schemat · kluczowy kod · co zmienić · samodzielne sprawdzenie · typowe błędy | gdy wykonujesz dany krok |
| [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) | tabela „objaw → przyczyna → rozwiązanie” (adres emulatora, port, CORS itp.) | gdy utkniesz |
| [docs/guide/submission-checklist.md](../docs/guide/submission-checklist.md) | lista kontrolna oddania na 23.12 + szablon README do oddania (7 punktów spisu treści z rozdziału 4 przewodnika) | na etapie domykania projektu |
| [docs/prompts/README.md](../docs/prompts/README.md) | jak pisać prompty dla AI, cykl „planowanie → implementacja → weryfikacja → przegląd”, tabela „krok × 4 rodzaje” | zanim sięgniesz po narzędzia AI |
| [docs/prompts/step01.md](../docs/prompts/step01.md) … [step10.md](../docs/prompts/step10.md) | gotowe prompty jednostrzałowe do skopiowania i wklejenia (po 4 na krok) | gdy robisz dany krok razem z AI |
| [docs/learn/README.md](../docs/learn/README.md) | mapa samodzielnej nauki: 12 tematów, lektury do każdego kroku, zbiór artykułów naukowych | gdy chcesz lepiej zrozumieć, dlaczego coś robi się w ten sposób |
| [docs/learn/lectures/README.md](../docs/learn/lectures/README.md) | slajdy z wykładów w PDF według tygodni (tabela: tydzień · temat · liczba stron · powiązany krok) | gdy chcesz wrócić do treści zajęć; z odnośnika „wróć do slajdów z wykładów” w każdym kroku |
| [docs/goal.md](../docs/goal.md) · [menu.md](../docs/menu.md) · [progress.md](../docs/progress.md) | plan projektu końcowego · wybrane rozszerzenia i to, z czego zrezygnowano · jedna linia na każdy commit | od pierwszego commita i przy każdym kolejnym |
| [AGENTS.md](../AGENTS.md) | commit dopiero po trzech sprawdzeniach, linia dziennika AI, zakaz poleceń przepisujących historię, zasady pisania kodu | gdy powierzasz pracę narzędziu AI do kodowania |
| [docs/CHANGELOG.md](../docs/CHANGELOG.md) | jak szablon zmieniał się od 1. do 4. wersji | gdy śledzisz zmiany w oryginalnym szablonie |

Tematy materiałów do nauki: [Podstawy widżetów Flutter](../docs/learn/flutter-basics.md) · [Asynchroniczność i sieć](../docs/learn/async-networking.md) · [Zarządzanie stanem](../docs/learn/state-management.md) · [Formularze i walidacja danych](../docs/learn/forms-validation.md) · [Ruch i dostępność](../docs/learn/motion-accessibility.md) · [Testowanie](../docs/learn/testing.md) · [REST i json-server](../docs/learn/rest-json-server.md) · [Git i wersjonowanie](../docs/learn/git-versioning.md) · [Programowanie w parze z AI](../docs/learn/ai-pair-programming.md) · [Dark patterny i etyka](../docs/learn/dark-patterns-ethics.md) · [Heurystyki UX](../docs/learn/ux-heuristics.md) · [Publikacja aplikacji](../docs/learn/app-release.md)

---

## Stos technologiczny i podstawowe zasady

| Obszar | Czego używamy | Gdzie |
|---|---|---|
| Aplikacja | Flutter 3.44 · Dart 3 · Material 3 | `lib/` |
| Stan | `provider` + `ChangeNotifier` | `lib/viewmodels/` |
| Sieć | `http` + `Future` · `async`/`await` | `lib/data/place_repository.dart` |
| Serwer | json-server 0.17.4 (GET · POST · PATCH) | `server/` |
| Testy | testy widżetów `flutter_test` + atrapa Repository | `test/` |
| Wdrożenie | GitHub Actions → GitHub Pages (build w trybie demo) | `.github/workflows/pages.yml` |

W kodzie używamy wyłącznie podstaw poznanych na zajęciach. Zewnętrzne pakiety są tylko dwa: `provider` i `http`.

1. Trzy warstwy: ekran nic nie wie o serwerze i jedynie wysyła żądania do ViewModel. Z serwerem komunikuje się wyłącznie Repository, więc w testach i w trybie demo podmienia się tylko jego.
2. Stan w jednym miejscu: ekrany tylko odczytują stan, a żeby go zmienić, wywołują metody ViewModel. Po zmianie stanu wywoływane jest `notifyListeners()`.
3. Nie ukrywaj czterech stanów: na ekranie pojawiają się wszystkie stany — ładowanie · błąd · pusto · dane.
4. Ruch tylko wtedy, gdy ma powód: jest jedna animacja, łącząca kontekst między ekranami, a gdy włączone jest `MediaQuery.disableAnimations` („Ogranicz ruch”), aplikacja się do tego stosuje.
5. Najpierw sprawdzenie, potem commit: commitujemy tylko zmiany, które przeszły `flutter analyze && flutter test && flutter build web`, i to w małych porcjach. Nie używamy poleceń przepisujących historię (`--force`, `rebase`, `reset --hard`, `--amend`).

---

## Związek z przewodnikiem do projektu końcowego v2.3

Szablon zawiera już działające przykłady wymaganych elementów z przewodnika do projektu końcowego v2.3 (co najmniej 3 z 5 ekranów działają, Future · async/await, rozróżnienie Stateless · Stateful, walidacja Form, cztery stany FutureBuilder itd.). Wszystkie 12 elementów i sposób ich sprawdzenia znajdziesz w [tabeli wymaganych elementów w spisie treści przewodnika](../docs/guide/README.md). W części „Czym projekt końcowy różni się od śródsemestralnego” przewodnik v2.3 wskazuje cztery akcenty projektu końcowego. Gdzie każdy z nich znaleźć w szablonie, pokazuje tabela poniżej.

| Akcent | W szablonie | Przewodnik · nauka |
|---|---|---|
| **① Aplikacja, która naprawdę działa** | Trzy strony — lista · szczegóły · formularz — odczytują (GET) i zapisują (POST · PATCH → zmienia się `server/db.json`) dane przez json-server. Wyświetlane są cztery stany: ładowanie · błąd · pusto · dane. Gdy dodasz coś do ulubionych w szczegółach, serduszko na liście też się zmienia (współdzielenie przez Provider) | [Krok 2](../docs/guide/02-model-repository.md) · [Krok 3](../docs/guide/03-futurebuilder-states.md) · [Krok 4](../docs/guide/04-provider.md) · [Krok 5](../docs/guide/05-form-write.md) · [Zarządzanie stanem](../docs/learn/state-management.md) |
| **② Animacja** | Jeden `Hero` przy przejściu lista → szczegóły z komentarzem „dlaczego to się rusza”; po włączeniu ☰ → „Ogranicz ruch” (Reduce Motion) przejście następuje od razu, bez animacji | [Krok 6](../docs/guide/06-animation-motion.md) · [Ruch i dostępność](../docs/learn/motion-accessibility.md) |
| **③ Współpraca z AI** | Zasady w `AGENTS.md`, ostatnia linia każdego commita `AI: 도구 / 받아들임 / 고침 / 버림` (narzędzie / przyjęte / poprawione / odrzucone), karta sugestii AI w aplikacji (wcześniej przygotowana odpowiedź) | [Krok 7](../docs/guide/07-ai-collaboration.md) · [Prompty](../docs/prompts/README.md) · [Programowanie w parze z AI](../docs/learn/ai-pair-programming.md) |
| **④ Projekt z jednym dark patternem** | Po włączeniu ☰ → przykład dark patternu, w formularzu obok siebie widać „przykład dark patternu” (domyślnie zaznaczoną opcję) i uczciwą wersję | [Krok 8](../docs/guide/08-dark-pattern.md) · [Dark patterny i etyka](../docs/learn/dark-patterns-ethics.md) |

Przy ostatecznym oddaniu (23.12, tag `v2.0`) przepisz ten README na raport o swojej aplikacji według 7 punktów spisu treści z [szablonu README do oddania](../docs/guide/submission-checklist.md).

---

## Uwaga na dane osobowe

- Nie umieszczaj imienia i nazwiska · numeru indeksu · danych kontaktowych w README, commitach, `docs/`, `server/db.json` ani na zrzutach ekranu. Opinie użytkowników podpisuj np. „Użytkownik A”.
- Nie umieszczaj kluczy API · haseł w kodzie ani w commitach. Sekret, który raz trafił do pusha, zostaje w historii nawet po usunięciu, więc wymień klucz.
- To samo dotyczy promptów wysyłanych do narzędzi AI: zanim wkleisz treść opinii, usuń z niej dane osobowe.

## Współtworzenie · licencja · informacje

- Błędy i propozycje ulepszeń zgłaszaj w Issues tego repozytorium. Uczestnicy kursu pracują we własnych repozytoriach (kopiach szablonu) i nie pushują bezpośrednio do tego oryginalnego repozytorium.
- Nie ma osobnego pliku z licencją open source. Uczestnicy GAI3008-01 mogą swobodnie kopiować i modyfikować materiały na potrzeby projektu końcowego; jeśli chcesz wykorzystać dokumenty w innym celu, napisz w Issues.
- Slajdy z wykładów w PDF według tygodni to udostępnione materiały z zajęć GAI3008-01. Oznaczenia źródeł zewnętrznych obrazów · cytatów w slajdach pozostawiono bez zmian.
- Prawa autorskie do zewnętrznych dokumentów · artykułów · filmów w materiałach do nauki należą do ich autorów. To repozytorium jedynie podaje linki i źródła.
- „Przykład wygenerowany przez AI” w aplikacji nie wywołuje AI na żywo, tylko wyświetla wcześniej przygotowany tekst.

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
(ⓒ 2026 Baryon Labs · materiały dydaktyczne kursu GAI3008-01, Uniwersytet Yonsei)
