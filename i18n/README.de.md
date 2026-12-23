<div align="center">

# Flutter-Starter-Template für das GAI3008-Abschlussprojekt

[한국어](../README.md) · [English](README.en.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Español](README.es.md) · [Français](README.fr.md) · **Deutsch** · [Português (BR)](README.pt-BR.md) · [Русский](README.ru.md) · [Italiano](README.it.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md) · [Polski](README.pl.md) · [Nederlands](README.nl.md) · [Українська](README.uk.md) · [Bahasa Melayu](README.ms.md)

Kopiere das Template mit **Use this template**, ersetze die Beispiel-App „Gachigaja“ (같이가자, Bedeutung: „Lass uns zusammen hingehen“) Schritt für Schritt durch deine eigene App und erfülle dabei die Pflichtelemente des GAI3008-Abschlussprojekts. Die drei Screens (Liste · Detail · Formular) lesen und schreiben ihre Daten über json-server.

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://docs.flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Demo](https://img.shields.io/badge/demo-GitHub%20Pages-2ea44f?logo=github)](https://hongsw.github.io/gai3008-final-starter/)
[![Deploy demo site](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml/badge.svg)](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml)
[![Use this template](https://img.shields.io/badge/Use%20this%20template-238636?logo=github&logoColor=white)](https://github.com/hongsw/gai3008-final-starter/generate)

[Demo](https://hongsw.github.io/gai3008-final-starter/) · [Leitfaden zum Abschlussprojekt](https://hongsw.github.io/gai3008-final-starter/guide/) · [Start in 5 Minuten](#start-in-5-minuten) · [Leitfaden](../docs/guide/README.md) · [Prompts](../docs/prompts/README.md) · [Lernmaterialien](../docs/learn/README.md) · [Vorlesungsfolien](../docs/learn/lectures/README.md) (Dokumentation auf Koreanisch)

<img src="../docs/screenshots/hero.png" alt="Die drei Screens: Liste · Detail · Formular zum Hinzufügen" width="860">

</div>

„Gachigaja“ ist eine Beispiel-App, in der man Orte sammelt, die man gern gemeinsam besuchen möchte. In deinem eigenen Repository, das du aus dem Template erzeugst, baust du diese App nach und nach zu deiner App aus der Zwischenprüfung um und erfüllst dabei die Pflichtelemente des Abschlussprojekts eins nach dem anderen. Dieses README zeigt, wie das Repository aufgebaut ist und wo welche Dokumente liegen; die Schritt-für-Schritt-Anleitung findest du unter [docs/guide/](../docs/guide/README.md) (Dokumentation auf Koreanisch).

Inhalt: [Funktionen](#funktionen) · [Bildschirmgalerie](#bildschirmgalerie) · [Start in 5 Minuten](#start-in-5-minuten) · [Dokumentationsübersicht](#dokumentationsübersicht) · [Tech-Stack](#tech-stack-und-grundprinzipien) · [Leitfaden v2.3](#bezug-zum-leitfaden-für-das-abschlussprojekt-v23) · [Datenschutz](#hinweis-zum-datenschutz)

---

## Funktionen

| Screen | Gezeigte Grundlagen |
|---|---|
| Liste | `FutureBuilder` mit vier Zuständen (Laden · Fehler · leer · Daten), GET an json-server |
| Detail | Favoriten über Provider geteilt, `Hero`-Übergang, KI-Vorschlagskarte (vorbereitete Antwort) |
| Formular zum Hinzufügen · Bearbeiten | Validierung mit `Form`, POST · PATCH, Vergleich zwischen Dark-Pattern-Beispiel und ehrlicher Version |
| Screens 4 · 5 | Leere Platzhalter, die du durch Screens deiner App ersetzt (`todo_screen.dart`) |

Die [Demo-Seite](https://hongsw.github.io/gai3008-final-starter/) läuft ohne Server mit einer Liste im Arbeitsspeicher (`DEMO=true`); nach einem Neuladen sind also wieder die Ausgangsdaten da. Über das ☰-Menü kannst du die vier Zustände, das Dark-Pattern-Beispiel und „Bewegung reduzieren“ (Reduce Motion) selbst einschalten.

## Bildschirmgalerie

Das sind die Screens für die vier Zustände von FutureBuilder. So weiß der Nutzer jederzeit, was die App gerade tut.

<table>
  <tr>
    <td align="center" width="25%"><img src="../docs/screenshots/08_state_loading.png" alt="Laden" width="180"><br><sub>Laden</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/06_state_error.png" alt="Fehler" width="180"><br><sub>Fehler · Erneut versuchen</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/07_state_empty.png" alt="Leere Liste" width="180"><br><sub>Leere Liste</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/01_list_data.png" alt="Daten" width="180"><br><sub>Daten</sub></td>
  </tr>
</table>

<details>
<summary><b>6 weitere Screens anzeigen: Schreiben, geteilter Zustand, Dark Pattern</b></summary>
<br>

<table>
  <tr>
    <td align="center" width="33%"><img src="../docs/screenshots/03_form_validation.png" alt="Formularvalidierung" width="220"><br><sub>Validierung: Mit leerem Feld wird nicht gespeichert</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05_list_after_post.png" alt="Liste nach POST" width="220"><br><sub>Nach dem POST in der Liste ergänzt</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05b_detail_after_patch.png" alt="Detail nach PATCH" width="220"><br><sub>Nach dem PATCH im Detail übernommen</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="../docs/screenshots/02_detail_favorite_ai.png" alt="Favorit und KI-Karte im Detail" width="220"><br><sub>Detail: Favorit und KI-Beispielkarte</sub></td>
    <td align="center"><img src="../docs/screenshots/02b_list_shared_favorite.png" alt="Geteilte Favoriten in der Liste" width="220"><br><sub>Über Provider geteilt: Herzen und Zähler in der Liste</sub></td>
    <td align="center"><img src="../docs/screenshots/04_form_darkpattern.png" alt="Dark-Pattern-Vergleich" width="220"><br><sub>Dark-Pattern-Beispiel und ehrliche Version</sub></td>
  </tr>
</table>

</details>

---

## Start in 5 Minuten

Voraussetzungen: Flutter 3.44 oder neuer, Node.js 18 oder neuer.

1. In dein Repository kopieren: Klicke oben auf GitHub auf **Use this template** → Create a new repository und führe danach `git clone` aus.
2. Server starten (Terminal A): Führe `cd server && npm i && npm run mock` aus; die Daten sind dann unter http://localhost:3000/places zu sehen.
3. App starten (Terminal B): Führe `flutter pub get && flutter run -d chrome` aus. Die App läuft auch unter macOS, im Android-Emulator und auf einem physischen Gerät.
4. Die drei Checks: Committe erst, wenn `flutter analyze && flutter test && flutter build web` vollständig durchläuft.
5. Erster Commit: Fülle [docs/goal.md](../docs/goal.md) aus und schreib `AI: 도구 / 받아들임 / 고침 / 버림` (Tool / übernommen / geändert / verworfen) in die letzte Zeile der Commit-Nachricht.

| Ziel | Serveradresse | So änderst du sie |
|---|---|---|
| Chrome · macOS · iOS-Simulator | `http://localhost:3000` | Standardwert |
| Android-Emulator | `http://10.0.2.2:3000` | Standardwert (automatisch) |
| Physisches Gerät (gleiches WLAN) | `http://<PC IP>:3000` | `--dart-define=API_BASE=http://192.168.0.10:3000` |
| Ohne Server (Demo-Modus) | Keine | `--dart-define=DEMO=true` |

Wenn du nicht weiterkommst, schau zuerst in [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md). Danach geht es mit [Schritt 1 des Leitfadens](../docs/guide/01-run-structure.md) weiter.

---

## Was enthalten ist

<details>
<summary><b>Ordnerstruktur aufklappen</b></summary>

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

(Die Kommentare im Verzeichnisbaum sind auf Koreanisch.) `lib/` ist in drei Schichten aufgeteilt: Screen → ViewModel → Repository. In `server/` liegt json-server, in `docs/` findest du Leitfaden, Prompts, Lernmaterialien und die Vorlagen zum Ausfüllen.

---

## Dokumentationsübersicht

Alle unten verlinkten Dokumente sind auf Koreanisch geschrieben; die automatische Übersetzung deines Browsers hilft beim Lesen.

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

(Die Beschriftungen im Diagramm sind auf Koreanisch.)

| Dokument | Inhalt | Wann lesen |
|---|---|---|
| [docs/guide/README.md](../docs/guide/README.md) | Zeitplan (10.12. → 23.12.), Tabelle der 12 Pflichtelemente, Übersicht der Schritte 1–10 | Ganz am Anfang und wenn du den Schritt für heute auswählst |
| [docs/guide/01-run-structure.md](../docs/guide/01-run-structure.md) … [10-screens-4-5.md](../docs/guide/10-screens-4-5.md) | Pro Schritt: Ziel · Abbildung · zentraler Code · was du änderst · Selbstcheck · häufige Fehler | Während des jeweiligen Schritts |
| [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) | Tabelle Symptom → Ursache → Lösung (Emulator-Adresse, Port, CORS usw.) | Wenn du feststeckst |
| [docs/guide/submission-checklist.md](../docs/guide/submission-checklist.md) | Abgabe-Checkliste für den 23.12. + README-Vorlage für die Abgabe (7 Abschnitte aus Kapitel 4 des Leitfadens) | Beim Abschluss |
| [docs/prompts/README.md](../docs/prompts/README.md) | Wie man KI-Prompts schreibt, Zyklus Planung → Umsetzung → Prüfung → Review, Tabelle Schritt × 4 Arten | Bevor du KI-Tools einsetzt |
| [docs/prompts/step01.md](../docs/prompts/step01.md) … [step10.md](../docs/prompts/step10.md) | One-Shot-Prompts zum Kopieren und Einfügen (4 pro Schritt) | Wenn du den Schritt mit KI bearbeitest |
| [docs/learn/README.md](../docs/learn/README.md) | Karte fürs Selbststudium: 12 Themen, Lektüre pro Schritt, Sammlung wissenschaftlicher Artikel | Wenn du genauer verstehen willst, warum etwas so gemacht wird |
| [docs/learn/lectures/README.md](../docs/learn/lectures/README.md) | Wöchentliche Vorlesungsfolien als PDF (Tabelle mit Woche · Thema · Seitenzahl · zugehörigem Schritt) | Zum Wiederholen der Vorlesung, oder über „Vorlesungsfolien wiederholen“ in jedem Schritt |
| [docs/goal.md](../docs/goal.md) · [menu.md](../docs/menu.md) · [progress.md](../docs/progress.md) | Plan fürs Abschlussprojekt · gewählte und weggelassene Erweiterungen · eine Zeile pro Commit | Ab dem ersten Commit bei jedem Commit |
| [AGENTS.md](../AGENTS.md) | Commit nach den drei Checks, KI-Protokollzeile, Verbot von Befehlen, die die Historie umschreiben, Code-Regeln | Wenn du Aufgaben an ein KI-Coding-Tool abgibst |
| [docs/CHANGELOG.md](../docs/CHANGELOG.md) | Wie sich das Template von Version 1 bis 4 verändert hat | Wenn du Änderungen am ursprünglichen Template nachverfolgen willst |

Lernthemen: [Flutter-Widget-Grundlagen](../docs/learn/flutter-basics.md) · [Asynchronität und Netzwerk](../docs/learn/async-networking.md) · [State-Management](../docs/learn/state-management.md) · [Formulare und Validierung](../docs/learn/forms-validation.md) · [Bewegung und Barrierefreiheit](../docs/learn/motion-accessibility.md) · [Tests](../docs/learn/testing.md) · [REST und json-server](../docs/learn/rest-json-server.md) · [Git und Versionierung](../docs/learn/git-versioning.md) · [Pair-Programming mit KI](../docs/learn/ai-pair-programming.md) · [Dark Patterns und Ethik](../docs/learn/dark-patterns-ethics.md) · [UX-Heuristiken](../docs/learn/ux-heuristics.md) · [App-Veröffentlichung](../docs/learn/app-release.md)

---

## Tech-Stack und Grundprinzipien

| Bereich | Was verwendet wird | Wo |
|---|---|---|
| App | Flutter 3.44 · Dart 3 · Material 3 | `lib/` |
| Zustand | `provider` + `ChangeNotifier` | `lib/viewmodels/` |
| Netzwerk | `http` + `Future` · `async`/`await` | `lib/data/place_repository.dart` |
| Server | json-server 0.17.4 (GET · POST · PATCH) | `server/` |
| Tests | Widget-Tests mit `flutter_test` + Fake-Repository | `test/` |
| Deployment | GitHub Actions → GitHub Pages (Build im Demo-Modus) | `.github/workflows/pages.yml` |

Der Code verwendet nur Grundlagen, die im Kurs behandelt wurden. Die einzigen externen Pakete sind `provider` und `http`.

1. Drei-Schichten-Struktur: Der Screen kennt den Server nicht und stellt nur Anfragen an das ViewModel. Nur das Repository spricht mit dem Server; für Tests und den Demo-Modus wird deshalb einfach das Repository ausgetauscht.
2. Zustand an einer Stelle: Der Screen liest den Zustand nur; um ihn zu ändern, ruft er eine Methode des ViewModels auf. Ändert sich der Zustand, wird `notifyListeners()` aufgerufen.
3. Die vier Zustände nicht verstecken: Laden · Fehler · leer · Daten werden alle auf dem Screen angezeigt.
4. Bewegung nur mit gutem Grund: Es gibt genau eine Animation, die den Kontext zwischen den Screens verbindet, und wenn `MediaQuery.disableAnimations` („Bewegung reduzieren“) aktiv ist, wird das respektiert.
5. Erst prüfen, dann committen: Nur Änderungen, die `flutter analyze && flutter test && flutter build web` bestehen, werden in kleinen Commits eingecheckt. Befehle, die die Historie umschreiben (`--force`, `rebase`, `reset --hard`, `--amend`), werden nicht verwendet.

---

## Bezug zum Leitfaden für das Abschlussprojekt v2.3

Dieses Template enthält die Pflichtelemente aus dem Leitfaden für das Abschlussprojekt v2.3 (mindestens 3 von 5 Screens funktionsfähig, Future · async/await, Unterscheidung Stateless · Stateful, Validierung mit Form, vier Zustände von FutureBuilder usw.) bereits als lauffähige Beispiele. Alle 12 Elemente und wie du sie prüfst, findest du in der [Tabelle der Pflichtelemente in der Leitfaden-Übersicht](../docs/guide/README.md). Der Leitfaden v2.3 nennt unter „Was sich gegenüber der Zwischenprüfung ändert“ vier Schwerpunkte des Abschlussprojekts. Wo du jeden davon im Template findest:

| Schwerpunkt | Im Template | Leitfaden · Weiterlernen |
|---|---|---|
| **① Eine App, die wirklich läuft** | Die drei Seiten Liste · Detail · Formular lesen (GET) und schreiben (POST · PATCH → ändert `server/db.json`) über json-server. Die vier Zustände Laden · Fehler · leer · Daten werden angezeigt. Wer im Detail einen Favoriten setzt, sieht das Herz auch in der Liste (über Provider geteilt) | [Schritt 2](../docs/guide/02-model-repository.md) · [Schritt 3](../docs/guide/03-futurebuilder-states.md) · [Schritt 4](../docs/guide/04-provider.md) · [Schritt 5](../docs/guide/05-form-write.md) · [State-Management](../docs/learn/state-management.md) |
| **② Animation** | Ein einziger `Hero` von Liste → Detail mit einem Kommentar „warum bewegt sich das“; ist ☰ → „Bewegung reduzieren“ (Reduce Motion) aktiv, wird ohne Animation direkt gewechselt | [Schritt 6](../docs/guide/06-animation-motion.md) · [Bewegung und Barrierefreiheit](../docs/learn/motion-accessibility.md) |
| **③ Zusammenarbeit mit KI** | Regeln in `AGENTS.md`, `AI: 도구 / 받아들임 / 고침 / 버림` (Tool / übernommen / geändert / verworfen) in der letzten Zeile jedes Commits, KI-Vorschlagskarte in der App (vorbereitete Antwort) | [Schritt 7](../docs/guide/07-ai-collaboration.md) · [Prompts](../docs/prompts/README.md) · [Pair-Programming mit KI](../docs/learn/ai-pair-programming.md) |
| **④ Ein Design mit einem Dark Pattern** | Ist ☰ → Dark-Pattern-Beispiel aktiv, zeigt das Formular das „Dark-Pattern-Beispiel“ (vorausgewählte Option) und die ehrliche Version nebeneinander | [Schritt 8](../docs/guide/08-dark-pattern.md) · [Dark Patterns und Ethik](../docs/learn/dark-patterns-ethics.md) |

Für die Endabgabe (23.12., Tag `v2.0`) schreibst du dieses README zu einem Bericht über deine App um und folgst dabei den 7 Abschnitten der [README-Vorlage für die Abgabe](../docs/guide/submission-checklist.md).

---

## Hinweis zum Datenschutz

- Echte Namen · Matrikelnummern · Kontaktdaten gehören weder ins README noch in Commits, `docs/`, `server/db.json` oder Screenshots. Nutzerbewertungen schreibst du etwa als „Nutzer A“.
- API-Schlüssel · Passwörter gehören nicht in den Code oder in Commits. Ein einmal gepushtes Geheimnis bleibt in der Historie, auch wenn du es löschst – tausche den Schlüssel also aus.
- Dasselbe gilt, wenn du Prompts an KI-Tools schickst: Entferne persönliche Daten aus dem Originaltext der Bewertungen, bevor du ihn einfügst.

## Mitwirken · Lizenz · Hinweise

- Fehler und Verbesserungsvorschläge bitte in den Issues dieses Repositorys melden. Kursteilnehmende arbeiten in ihrem eigenen Repository (der Kopie des Templates) und pushen nicht direkt in dieses ursprüngliche Repository.
- Es gibt keine separate Open-Source-Lizenzdatei. Teilnehmende von GAI3008-01 dürfen das Template für das Abschlussprojekt frei kopieren und anpassen; wenn du die Dokumente für andere Zwecke weiterverwenden möchtest, frag bitte über die Issues nach.
- Die wöchentlichen Vorlesungsfolien als PDF sind die im Kurs GAI3008-01 verwendeten Materialien, hier veröffentlicht. Externe Bilder und Zitate in den Folien behalten ihre ursprüngliche Quellenangabe.
- Das Urheberrecht an externen Dokumenten, Artikeln und Videos in den Lernmaterialien liegt bei den jeweiligen Urhebern. Dieses Repository stellt nur Links und Quellen vor.
- Das „KI-generierte Beispiel“ in der App ruft keine KI in Echtzeit auf, sondern zeigt einen vorbereiteten Text.

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
(ⓒ 2026 Baryon Labs · Yonsei University, Kursmaterial GAI3008-01)
