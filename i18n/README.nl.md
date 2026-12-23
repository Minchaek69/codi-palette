<div align="center">

# Flutter-starttemplate voor het eindproject van GAI3008

[한국어](../README.md) · [English](README.en.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (BR)](README.pt-BR.md) · [Русский](README.ru.md) · [Italiano](README.it.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md) · [Polski](README.pl.md) · **Nederlands** · [Українська](README.uk.md) · [Bahasa Melayu](README.ms.md)

Kopieer de repository met **Use this template**, vervang daarna stap voor stap de voorbeeldapp "Gachigaja" (같이가자, betekent "Laten we samen gaan") door je eigen app en vul zo de verplichte onderdelen van het GAI3008-eindproject in. De drie schermen (lijst · detail · formulier) lezen en schrijven data via json-server.

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://docs.flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Demo](https://img.shields.io/badge/demo-GitHub%20Pages-2ea44f?logo=github)](https://hongsw.github.io/gai3008-final-starter/)
[![Deploy demo site](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml/badge.svg)](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml)
[![Use this template](https://img.shields.io/badge/Use%20this%20template-238636?logo=github&logoColor=white)](https://github.com/hongsw/gai3008-final-starter/generate)

[Demo](https://hongsw.github.io/gai3008-final-starter/) · [Gids voor het eindproject](https://hongsw.github.io/gai3008-final-starter/guide/) · [Starten in 5 minuten](#starten-in-5-minuten) · [Gids](../docs/guide/README.md) · [Prompts](../docs/prompts/README.md) · [Leermateriaal](../docs/learn/README.md) · [Collegeslides](../docs/learn/lectures/README.md) (documentatie in het Koreaans)

<img src="../docs/screenshots/hero.png" alt="Drie schermen: lijst · detail · toevoegformulier" width="860">

</div>

"Gachigaja" is een voorbeeldapp waarin je plekken verzamelt waar je graag eens samen naartoe wilt. In je eigen repository, gemaakt vanuit de template, bouw je deze app stap voor stap om tot je midterm-app en vul je de verplichte onderdelen van het eindproject één voor één in. Deze README beschrijft hoe de repository in elkaar zit en waar de documenten staan; de stapsgewijze werkwijze vind je in [docs/guide/](../docs/guide/README.md) (in het Koreaans).

Inhoud: [Functies](#functies) · [Schermgalerij](#schermgalerij) · [Starten in 5 minuten](#starten-in-5-minuten) · [Documentatiekaart](#documentatiekaart) · [Techstack](#techstack-en-basisprincipes) · [Eindprojectgids v2.3](#relatie-met-de-eindprojectgids-v23) · [Privacy](#let-op-persoonsgegevens)

---

## Functies

| Scherm | Welke basisvaardigheden het laat zien |
|---|---|
| Lijst | `FutureBuilder` met vier toestanden (laden · fout · leeg · data), GET naar json-server |
| Detail | favorieten delen via Provider, `Hero`-overgang, AI-suggestiekaart (vooraf geschreven antwoord) |
| Formulier voor toevoegen · bewerken | `Form`-validatie, POST · PATCH, dark-pattern-voorbeeld naast de eerlijke versie |
| Schermen 4 · 5 | lege plekken voor de schermen van je eigen app (`todo_screen.dart`) |

De [demosite](https://hongsw.github.io/gai3008-final-starter/) draait zonder server op een lijst in het geheugen (`DEMO=true`); na verversen staat de data dus weer op de beginstand. Via het ☰-menu kun je zelf de vier toestanden, het dark-pattern-voorbeeld en "Beweging beperken" (Reduce Motion) aanzetten.

## Schermgalerij

De vier toestanden van FutureBuilder. De gebruiker ziet altijd wat de app op dat moment doet.

<table>
  <tr>
    <td align="center" width="25%"><img src="../docs/screenshots/08_state_loading.png" alt="Laden" width="180"><br><sub>Laden</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/06_state_error.png" alt="Fout" width="180"><br><sub>Fout · opnieuw proberen</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/07_state_empty.png" alt="Lege lijst" width="180"><br><sub>Lege lijst</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/01_list_data.png" alt="Data" width="180"><br><sub>Data</sub></td>
  </tr>
</table>

<details>
<summary><b>Nog 6 schermen: schrijven, gedeelde state, dark pattern</b></summary>
<br>

<table>
  <tr>
    <td align="center" width="33%"><img src="../docs/screenshots/03_form_validation.png" alt="Formuliervalidatie" width="220"><br><sub>Formuliervalidatie: met een leeg veld wordt niet opgeslagen</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05_list_after_post.png" alt="Lijst na POST" width="220"><br><sub>Na POST toegevoegd aan de lijst</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05b_detail_after_patch.png" alt="Detail na PATCH" width="220"><br><sub>Na PATCH bijgewerkt in het detailscherm</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="../docs/screenshots/02_detail_favorite_ai.png" alt="Favoriet en AI-kaart in detail" width="220"><br><sub>Detail: favoriet en voorbeeld-AI-kaart</sub></td>
    <td align="center"><img src="../docs/screenshots/02b_list_shared_favorite.png" alt="Favoriet gedeeld met de lijst" width="220"><br><sub>Gedeeld via Provider: hartjes en teller in de lijst</sub></td>
    <td align="center"><img src="../docs/screenshots/04_form_darkpattern.png" alt="Dark pattern vergelijken" width="220"><br><sub>Dark-pattern-voorbeeld en eerlijke versie</sub></td>
  </tr>
</table>

</details>

---

## Starten in 5 minuten

Nodig: Flutter 3.44 of nieuwer, Node.js 18 of nieuwer.

1. Kopie in je eigen repository: klik bovenaan op GitHub op **Use this template** → Create a new repository en doe daarna `git clone`.
2. Server starten (terminal A): voer `cd server && npm i && npm run mock` uit; de data is dan te zien op http://localhost:3000/places
3. App starten (terminal B): voer `flutter pub get && flutter run -d chrome` uit. De app draait ook op macOS, in de Android-emulator en op een fysiek apparaat.
4. De drie checks: commit pas als `flutter analyze && flutter test && flutter build web` allemaal slagen.
5. Eerste commit: vul [docs/goal.md](../docs/goal.md) in en zet als laatste regel van het commitbericht `AI: 도구 / 받아들임 / 고침 / 버림` (tool / geaccepteerd / aangepast / verworpen).

| Waar je draait | Serveradres | Zo pas je het aan |
|---|---|---|
| Chrome · macOS · iOS-simulator | `http://localhost:3000` | standaard |
| Android-emulator | `http://10.0.2.2:3000` | standaard (automatisch) |
| Fysiek apparaat (zelfde wifi) | `http://<PC IP>:3000` | `--dart-define=API_BASE=http://192.168.0.10:3000` |
| Zonder server (demomodus) | geen | `--dart-define=DEMO=true` |

Loop je vast, kijk dan eerst in [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md). Daarna volgt [stap 1 van de gids](../docs/guide/01-run-structure.md).

---

## Wat zit erin

<details>
<summary><b>Mapstructuur uitklappen</b></summary>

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

(De toelichtingen in de boom zijn in het Koreaans.) `lib/` is opgedeeld in drie lagen: scherm → ViewModel → Repository. In `server/` staat json-server, in `docs/` vind je de gids, prompts, leermateriaal en invulsjablonen.

---

## Documentatiekaart

Alle onderstaande documenten zijn in het Koreaans geschreven; gebruik zo nodig de ingebouwde vertaalfunctie van je browser.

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

| Document | Wat erin staat | Wanneer je het nodig hebt |
|---|---|---|
| [docs/guide/README.md](../docs/guide/README.md) | planning (10-12 → 23-12), tabel met de 12 verplichte onderdelen, inhoud van stap 1–10 | bij de start, en als je kiest welke stap je vandaag doet |
| [docs/guide/01-run-structure.md](../docs/guide/01-run-structure.md) … [10-screens-4-5.md](../docs/guide/10-screens-4-5.md) | per stap: doel · schema · kerncode · wat je aanpast · zelfcontrole · veelgemaakte fouten | als je die stap uitvoert |
| [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) | tabel symptoom → oorzaak → oplossing (emulatoradres, poort, CORS enz.) | als je vastloopt |
| [docs/guide/submission-checklist.md](../docs/guide/submission-checklist.md) | inleverchecklist voor 23-12 + README-sjabloon voor de inlevering (7 inhoudspunten uit hoofdstuk 4 van de gids) | bij het afronden |
| [docs/prompts/README.md](../docs/prompts/README.md) | hoe je AI-prompts schrijft, de cyclus plannen → implementeren → verifiëren → reviewen, tabel stap × 4 soorten | voordat je AI-tools inzet |
| [docs/prompts/step01.md](../docs/prompts/step01.md) … [step10.md](../docs/prompts/step10.md) | one-shot prompts om te kopiëren en plakken (4 per stap) | als je die stap samen met AI doet |
| [docs/learn/README.md](../docs/learn/README.md) | kaart voor zelfstudie: 12 onderwerpen, leesstof per stap, verzameling papers | als je beter wilt begrijpen waarom het zo gedaan wordt |
| [docs/learn/lectures/README.md](../docs/learn/lectures/README.md) | collegeslides per week als PDF (tabel: week · onderwerp · aantal pagina's · bijbehorende stap) | als je de lesstof wilt teruglezen, via "collegeslides teruglezen" in elke stap |
| [docs/goal.md](../docs/goal.md) · [menu.md](../docs/menu.md) · [progress.md](../docs/progress.md) | plan voor het eindproject · gekozen uitbreidingen en wat je hebt laten vallen · één regel per commit | vanaf de eerste commit, bij elke commit |
| [AGENTS.md](../AGENTS.md) | pas committen na de drie checks, AI-logregel, geen commando's die de geschiedenis herschrijven, coderegels | als je werk overlaat aan een AI-codeertool |
| [docs/CHANGELOG.md](../docs/CHANGELOG.md) | hoe de template van de 1e tot de 4e versie is veranderd | als je wijzigingen in de originele template wilt volgen |

Onderwerpen in het leermateriaal: [Basis van Flutter-widgets](../docs/learn/flutter-basics.md) · [Asynchroon en netwerk](../docs/learn/async-networking.md) · [State management](../docs/learn/state-management.md) · [Formulieren en invoervalidatie](../docs/learn/forms-validation.md) · [Beweging en toegankelijkheid](../docs/learn/motion-accessibility.md) · [Testen](../docs/learn/testing.md) · [REST en json-server](../docs/learn/rest-json-server.md) · [Git en versiebeheer](../docs/learn/git-versioning.md) · [Programmeren met AI](../docs/learn/ai-pair-programming.md) · [Dark patterns en ethiek](../docs/learn/dark-patterns-ethics.md) · [UX-heuristieken](../docs/learn/ux-heuristics.md) · [App publiceren](../docs/learn/app-release.md)

---

## Techstack en basisprincipes

| Gebied | Wat we gebruiken | Waar |
|---|---|---|
| App | Flutter 3.44 · Dart 3 · Material 3 | `lib/` |
| State | `provider` + `ChangeNotifier` | `lib/viewmodels/` |
| Netwerk | `http` + `Future` · `async`/`await` | `lib/data/place_repository.dart` |
| Server | json-server 0.17.4 (GET · POST · PATCH) | `server/` |
| Tests | widgettests met `flutter_test` + nep-Repository | `test/` |
| Deployment | GitHub Actions → GitHub Pages (build in demomodus) | `.github/workflows/pages.yml` |

De code gebruikt alleen de basisvaardigheden uit de colleges. Er zijn maar twee externe packages: `provider` en `http`.

1. Drie lagen: een scherm weet niets van de server en doet alleen verzoeken aan de ViewModel. Alleen de Repository praat met de server, dus in tests en in demomodus wissel je alleen de Repository om.
2. State op één plek: schermen lezen de state alleen; om hem te wijzigen roepen ze een methode van de ViewModel aan. Verandert de state, dan wordt `notifyListeners()` aangeroepen.
3. Verberg de vier toestanden niet: laden · fout · leeg · data komen allemaal op het scherm.
4. Beweging alleen met een reden: er is één animatie, die de context tussen schermen verbindt, en als `MediaQuery.disableAnimations` ("Beweging beperken") aanstaat, houdt de app zich daaraan.
5. Eerst checken, dan committen: alleen wijzigingen die `flutter analyze && flutter test && flutter build web` doorstaan, worden in kleine stukjes gecommit. Commando's die de geschiedenis herschrijven (`--force`, `rebase`, `reset --hard`, `--amend`) gebruiken we niet.

---

## Relatie met de eindprojectgids v2.3

Deze template bevat al werkende voorbeelden van de verplichte onderdelen uit de eindprojectgids v2.3 (minstens 3 van de 5 schermen werken, Future · async/await, onderscheid Stateless · Stateful, Form-validatie, de vier toestanden van FutureBuilder enz.). Alle 12 onderdelen en hoe je ze controleert staan in de [tabel met verplichte onderdelen in de inhoud van de gids](../docs/guide/README.md). Onder "Wat er anders is dan bij de midterm" noemt gids v2.3 vier speerpunten voor het eindproject. Waar je elk daarvan in de template terugvindt, zie je hieronder.

| Speerpunt | In de template | Gids · studie |
|---|---|---|
| **① Een app die echt werkt** | De drie pagina's lijst · detail · formulier lezen (GET) en schrijven (POST · PATCH → `server/db.json` verandert) via json-server. De vier toestanden laden · fout · leeg · data worden getoond. Markeer je in het detailscherm een favoriet, dan verandert het hartje in de lijst mee (gedeeld via Provider) | [Stap 2](../docs/guide/02-model-repository.md) · [Stap 3](../docs/guide/03-futurebuilder-states.md) · [Stap 4](../docs/guide/04-provider.md) · [Stap 5](../docs/guide/05-form-write.md) · [State management](../docs/learn/state-management.md) |
| **② Animatie** | Eén `Hero` van lijst → detail met een "waarom beweegt dit"-commentaar; zet je via ☰ "Beweging beperken" (Reduce Motion) aan, dan wisselt het scherm direct, zonder animatie | [Stap 6](../docs/guide/06-animation-motion.md) · [Beweging en toegankelijkheid](../docs/learn/motion-accessibility.md) |
| **③ Samenwerken met AI** | Regels in `AGENTS.md`, als laatste regel van elke commit `AI: 도구 / 받아들임 / 고침 / 버림` (tool / geaccepteerd / aangepast / verworpen), AI-suggestiekaart in de app (vooraf geschreven antwoord) | [Stap 7](../docs/guide/07-ai-collaboration.md) · [Prompts](../docs/prompts/README.md) · [Programmeren met AI](../docs/learn/ai-pair-programming.md) |
| **④ Een ontwerp met één dark pattern** | Zet je via ☰ het dark-pattern-voorbeeld aan, dan staan in het formulier het "dark-pattern-voorbeeld" (vooraf aangevinkte optie) en de eerlijke versie naast elkaar | [Stap 8](../docs/guide/08-dark-pattern.md) · [Dark patterns en ethiek](../docs/learn/dark-patterns-ethics.md) |

Bij de definitieve inlevering (23-12, tag `v2.0`) herschrijf je deze README tot een verslag over je eigen app, volgens de 7 inhoudspunten uit het [README-sjabloon voor de inlevering](../docs/guide/submission-checklist.md).

---

## Let op persoonsgegevens

- Zet geen echte naam · studentnummer · contactgegevens in de README, commits, `docs/`, `server/db.json` of screenshots. Noteer gebruikersreviews als "Gebruiker A".
- Zet geen API-sleutels · wachtwoorden in code of commits. Een geheim dat één keer is gepusht, blijft ook na verwijderen in de geschiedenis staan; vervang dus de sleutel.
- Hetzelfde geldt voor prompts naar AI-tools: haal persoonsgegevens uit de oorspronkelijke reviewtekst voordat je die plakt.

## Bijdragen · licentie · kennisgevingen

- Fouten of verbeterideeën kun je melden in de Issues van deze repository. Studenten werken in hun eigen repository (een kopie van de template) en pushen niet rechtstreeks naar deze originele repository.
- Er is geen apart open-sourcelicentiebestand. Studenten van GAI3008-01 mogen het materiaal vrij kopiëren en aanpassen voor het eindproject; wil je de documenten voor iets anders gebruiken, vraag het dan via Issues.
- De collegeslides per week (PDF) zijn openbaar gemaakte materialen uit de lessen van GAI3008-01. Bronvermeldingen bij externe afbeeldingen · citaten in de slides zijn ongewijzigd gelaten.
- Het auteursrecht op externe documenten · papers · video's in het leermateriaal ligt bij de oorspronkelijke makers. Deze repository geeft alleen links en bronnen.
- Het "AI-gegenereerde voorbeeld" in de app roept geen AI live aan, maar toont vooraf geschreven tekst.

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
(ⓒ 2026 Baryon Labs · lesmateriaal GAI3008-01, Yonsei-universiteit)
