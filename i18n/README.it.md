<div align="center">

# Template iniziale Flutter per il progetto finale di GAI3008

[한국어](../README.md) · [English](README.en.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (BR)](README.pt-BR.md) · [Русский](README.ru.md) · **Italiano** · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md) · [Polski](README.pl.md) · [Nederlands](README.nl.md) · [Українська](README.uk.md) · [Bahasa Melayu](README.ms.md)

Copia il repository con **Use this template**, poi trasforma passo dopo passo l'app di esempio "Gachigaja" (같이가자, che significa "Andiamo insieme") nella tua app, completando gli elementi obbligatori del progetto finale di GAI3008. Le tre schermate (elenco · dettaglio · modulo) leggono e scrivono dati su json-server.

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://docs.flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Demo](https://img.shields.io/badge/demo-GitHub%20Pages-2ea44f?logo=github)](https://hongsw.github.io/gai3008-final-starter/)
[![Deploy demo site](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml/badge.svg)](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml)
[![Use this template](https://img.shields.io/badge/Use%20this%20template-238636?logo=github&logoColor=white)](https://github.com/hongsw/gai3008-final-starter/generate)

[Demo](https://hongsw.github.io/gai3008-final-starter/) · [Guida al progetto finale](https://hongsw.github.io/gai3008-final-starter/guide/) · [Avvio in 5 minuti](#avvio-in-5-minuti) · [Guida](../docs/guide/README.md) · [Prompt](../docs/prompts/README.md) · [Risorse di studio](../docs/learn/README.md) · [Slide delle lezioni](../docs/learn/lectures/README.md) (documentazione in coreano)

<img src="../docs/screenshots/hero.png" alt="Tre schermate: elenco · dettaglio · modulo di aggiunta" width="860">

</div>

"Gachigaja" è un'app di esempio per raccogliere i luoghi che vorresti visitare in compagnia. Nel repository che crei dal template sostituisci gradualmente quest'app con quella che hai realizzato per l'esame di metà semestre, completando uno alla volta gli elementi obbligatori del progetto finale. Questo README riassume com'è organizzato il repository e dove si trovano i documenti; la procedura passo per passo è in [docs/guide/](../docs/guide/README.md) (in coreano).

Indice: [Funzionalità](#funzionalità) · [Galleria delle schermate](#galleria-delle-schermate) · [Avvio in 5 minuti](#avvio-in-5-minuti) · [Mappa della documentazione](#mappa-della-documentazione) · [Stack tecnologico](#stack-tecnologico-e-fondamenti) · [Guida al progetto finale v2.3](#rapporto-con-la-guida-al-progetto-finale-v23) · [Dati personali](#attenzione-ai-dati-personali)

---

## Funzionalità

| Schermata | Fondamenti mostrati |
|---|---|
| Elenco | `FutureBuilder` con 4 stati (caricamento · errore · vuoto · dati), GET su json-server |
| Dettaglio | Preferiti condivisi con Provider, transizione `Hero`, scheda di suggerimento AI (risposta preparata in anticipo) |
| Modulo di aggiunta · modifica | Validazione con `Form`, POST · PATCH, confronto tra esempio di dark pattern e versione onesta |
| Schermate 4 · 5 | Segnaposto da sostituire con le schermate della tua app (`todo_screen.dart`) |

Il [sito demo](https://hongsw.github.io/gai3008-final-starter/) funziona senza server, con un elenco tenuto in memoria (`DEMO=true`): ricaricando la pagina si torna ai dati iniziali. Dal menu ☰ puoi attivare tu stesso i 4 stati, l'esempio di dark pattern e Riduci movimento (Reduce Motion).

## Galleria delle schermate

Ecco le schermate dei 4 stati di FutureBuilder. L'utente sa sempre che cosa sta facendo l'app in quel momento.

<table>
  <tr>
    <td align="center" width="25%"><img src="../docs/screenshots/08_state_loading.png" alt="Caricamento" width="180"><br><sub>Caricamento</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/06_state_error.png" alt="Errore" width="180"><br><sub>Errore · riprova</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/07_state_empty.png" alt="Elenco vuoto" width="180"><br><sub>Elenco vuoto</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/01_list_data.png" alt="Dati" width="180"><br><sub>Dati</sub></td>
  </tr>
</table>

<details>
<summary><b>Altre 6 schermate: scrittura, stato condiviso, dark pattern</b></summary>
<br>

<table>
  <tr>
    <td align="center" width="33%"><img src="../docs/screenshots/03_form_validation.png" alt="Validazione del modulo" width="220"><br><sub>Validazione del modulo: con campi vuoti non si salva</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05_list_after_post.png" alt="Elenco dopo POST" width="220"><br><sub>Dopo il POST l'elemento compare nell'elenco</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05b_detail_after_patch.png" alt="Dettaglio dopo PATCH" width="220"><br><sub>Dopo il PATCH il dettaglio è aggiornato</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="../docs/screenshots/02_detail_favorite_ai.png" alt="Preferiti e scheda AI nel dettaglio" width="220"><br><sub>Dettaglio: preferiti e scheda AI di esempio</sub></td>
    <td align="center"><img src="../docs/screenshots/02b_list_shared_favorite.png" alt="Preferiti condivisi nell'elenco" width="220"><br><sub>Condivisione con Provider: cuori e conteggio nell'elenco</sub></td>
    <td align="center"><img src="../docs/screenshots/04_form_darkpattern.png" alt="Confronto dark pattern" width="220"><br><sub>Esempio di dark pattern e versione onesta</sub></td>
  </tr>
</table>

</details>

---

## Avvio in 5 minuti

Requisiti: Flutter 3.44 o superiore, Node.js 18 o superiore.

1. Copia nel tuo repository: in alto su GitHub fai clic su **Use this template** → Create a new repository, poi esegui `git clone`.
2. Avvia il server (terminale A): esegui `cd server && npm i && npm run mock` e i dati saranno visibili su http://localhost:3000/places
3. Avvia l'app (terminale B): esegui `flutter pub get && flutter run -d chrome`. Funziona anche su macOS, sull'emulatore Android e su un dispositivo fisico.
4. I tre controlli: fai il commit solo quando `flutter analyze && flutter test && flutter build web` passano tutti.
5. Primo commit: compila [docs/goal.md](../docs/goal.md) e scrivi `AI: 도구 / 받아들임 / 고침 / 버림` (strumento / accettato / modificato / scartato) nell'ultima riga del messaggio di commit.

| Dove esegui | Indirizzo del server | Come cambiarlo |
|---|---|---|
| Chrome · macOS · simulatore iOS | `http://localhost:3000` | Predefinito |
| Emulatore Android | `http://10.0.2.2:3000` | Predefinito (automatico) |
| Dispositivo fisico (stessa rete Wi-Fi) | `http://<PC IP>:3000` | `--dart-define=API_BASE=http://192.168.0.10:3000` |
| Senza server (modalità demo) | Nessuno | `--dart-define=DEMO=true` |

Se ti blocchi, parti da [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md). Poi prosegui con il [passo 1 della guida](../docs/guide/01-run-structure.md).

---

## Cosa contiene

<details>
<summary><b>Mostra la struttura delle cartelle</b></summary>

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

(Le descrizioni nell'albero sono in coreano.) `lib/` è divisa in tre livelli: schermata → ViewModel → Repository. In `server/` c'è json-server; in `docs/` trovi la guida, i prompt, le risorse di studio e i moduli da compilare.

---

## Mappa della documentazione

Tutti i documenti elencati qui sotto sono scritti in coreano; per leggerli puoi usare la traduzione automatica del browser.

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

(Anche le etichette del diagramma sono in coreano.)

| Documento | Contenuto | Quando consultarlo |
|---|---|---|
| [docs/guide/README.md](../docs/guide/README.md) | Calendario (12/10 → 12/23), tabella dei 12 elementi obbligatori, indice dei passi 1–10 | All'inizio, e quando scegli il passo da affrontare oggi |
| [docs/guide/01-run-structure.md](../docs/guide/01-run-structure.md) … [10-screens-4-5.md](../docs/guide/10-screens-4-5.md) | Per ogni passo: obiettivo · schema · codice chiave · cosa modificare · autoverifica · errori comuni | Mentre affronti quel passo |
| [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) | Tabella sintomo → causa → soluzione (indirizzo dell'emulatore, porta, CORS, ecc.) | Quando sei bloccato |
| [docs/guide/submission-checklist.md](../docs/guide/submission-checklist.md) | Checklist di consegna del 12/23 + modello di README per la consegna (7 voci di indice dal capitolo 4 della guida) | Nella fase finale |
| [docs/prompts/README.md](../docs/prompts/README.md) | Come scrivere prompt per l'AI, ciclo pianificazione → implementazione → verifica → revisione, tabella passi × 4 tipi | Prima di usare uno strumento AI |
| [docs/prompts/step01.md](../docs/prompts/step01.md) … [step10.md](../docs/prompts/step10.md) | Prompt one-shot da copiare e incollare (4 per passo) | Quando affronti quel passo con l'AI |
| [docs/learn/README.md](../docs/learn/README.md) | Mappa per lo studio autonomo: 12 argomenti, letture per ogni passo, raccolta di articoli scientifici | Quando vuoi capire meglio il perché delle scelte |
| [docs/learn/lectures/README.md](../docs/learn/lectures/README.md) | Slide delle lezioni per settimana in PDF (tabella settimana · argomento · pagine · passi correlati) | Per ripassare le lezioni, o dalla sezione "Rivedi le slide delle lezioni" ("강의자료 다시 보기") di ogni passo |
| [docs/goal.md](../docs/goal.md) · [menu.md](../docs/menu.md) · [progress.md](../docs/progress.md) | Piano del progetto finale · estensioni scelte ed escluse · una riga di registro per ogni commit | Dal primo commit, a ogni commit |
| [AGENTS.md](../AGENTS.md) | Commit dopo i tre controlli, riga di registro AI, divieto dei comandi che riscrivono la cronologia, regole sul codice | Quando affidi il lavoro a uno strumento di coding AI |
| [docs/CHANGELOG.md](../docs/CHANGELOG.md) | Come è cambiato il template dalla 1ª alla 4ª revisione | Per seguire le modifiche al template originale |

Argomenti delle risorse di studio: [Basi dei widget Flutter](../docs/learn/flutter-basics.md) · [Asincronia e networking](../docs/learn/async-networking.md) · [Gestione dello stato](../docs/learn/state-management.md) · [Moduli e validazione dell'input](../docs/learn/forms-validation.md) · [Movimento e accessibilità](../docs/learn/motion-accessibility.md) · [Test](../docs/learn/testing.md) · [REST e json-server](../docs/learn/rest-json-server.md) · [Git e versionamento](../docs/learn/git-versioning.md) · [Programmare in coppia con l'AI](../docs/learn/ai-pair-programming.md) · [Dark pattern ed etica](../docs/learn/dark-patterns-ethics.md) · [Euristiche UX](../docs/learn/ux-heuristics.md) · [Pubblicare un'app](../docs/learn/app-release.md)

---

## Stack tecnologico e fondamenti

| Ambito | Cosa usiamo | Dove |
|---|---|---|
| App | Flutter 3.44 · Dart 3 · Material 3 | `lib/` |
| Stato | `provider` + `ChangeNotifier` | `lib/viewmodels/` |
| Rete | `http` + `Future` · `async`/`await` | `lib/data/place_repository.dart` |
| Server | json-server 0.17.4 (GET · POST · PATCH) | `server/` |
| Test | Widget test con `flutter_test` + Repository finto | `test/` |
| Deploy | GitHub Actions → GitHub Pages (build in modalità demo) | `.github/workflows/pages.yml` |

Il codice usa solo i fondamenti visti a lezione. I pacchetti esterni sono appena due: `provider` e `http`.

1. Struttura a tre livelli: le schermate non sanno nulla del server e si limitano a fare richieste al ViewModel. L'unico punto che comunica con il server è il Repository, quindi nei test e in modalità demo basta sostituire il Repository.
2. Lo stato in un solo posto: le schermate leggono lo stato e basta; per modificarlo chiamano un metodo del ViewModel. Quando lo stato cambia si chiama `notifyListeners()`.
3. Non nascondere i 4 stati: caricamento · errore · vuoto · dati compaiono tutti sullo schermo.
4. Movimento solo quando ha un motivo: c'è una sola animazione, quella che collega il contesto tra una schermata e l'altra, e se `MediaQuery.disableAnimations` (Riduci movimento) è attivo, l'app lo rispetta.
5. Prima verifica, poi commit: si fanno commit piccoli e solo di modifiche che superano `flutter analyze && flutter test && flutter build web`. Non si usano comandi che riscrivono la cronologia (`--force`, `rebase`, `reset --hard`, `--amend`).

---

## Rapporto con la Guida al progetto finale v2.3

Questo template contiene già, sotto forma di esempi funzionanti, gli elementi obbligatori della Guida al progetto finale v2.3 (almeno 3 schermate su 5 funzionanti, Future · async/await, distinzione Stateless · Stateful, validazione con Form, i 4 stati di FutureBuilder, ecc.). L'elenco completo dei 12 elementi e il modo di verificarli si trovano nella [tabella degli elementi obbligatori nell'indice della guida](../docs/guide/README.md). La guida v2.3 indica quattro punti di enfasi del progetto finale come "differenze rispetto al midterm". Ecco dove puoi ritrovarli nel template.

| Enfasi | Nel template | Guida · studio |
|---|---|---|
| **① Un'app che funziona davvero** | Le 3 pagine elenco · dettaglio · modulo leggono (GET) e scrivono (POST · PATCH → modifica di `server/db.json`) su json-server. Vengono mostrati i 4 stati caricamento · errore · vuoto · dati. Toccando il preferito nel dettaglio cambia anche il cuore nell'elenco (condivisione con Provider) | [Passo 2](../docs/guide/02-model-repository.md) · [Passo 3](../docs/guide/03-futurebuilder-states.md) · [Passo 4](../docs/guide/04-provider.md) · [Passo 5](../docs/guide/05-form-write.md) · [Gestione dello stato](../docs/learn/state-management.md) |
| **② Animazione** | Un solo `Hero` da elenco a dettaglio, con il commento "perché si muove"; attivando ☰ → Riduci movimento (Reduce Motion) il passaggio avviene subito, senza animazione | [Passo 6](../docs/guide/06-animation-motion.md) · [Movimento e accessibilità](../docs/learn/motion-accessibility.md) |
| **③ Collaborazione con l'AI** | Regole in `AGENTS.md`, `AI: 도구 / 받아들임 / 고침 / 버림` (strumento / accettato / modificato / scartato) nell'ultima riga di ogni commit, scheda di suggerimento AI nell'app (risposta preparata in anticipo) | [Passo 7](../docs/guide/07-ai-collaboration.md) · [Prompt](../docs/prompts/README.md) · [Programmare in coppia con l'AI](../docs/learn/ai-pair-programming.md) |
| **④ Un design che include un dark pattern** | Attivando ☰ → Esempio di dark pattern, nel modulo compaiono affiancati l'"esempio di dark pattern" (opzione già selezionata) e la versione onesta | [Passo 8](../docs/guide/08-dark-pattern.md) · [Dark pattern ed etica](../docs/learn/dark-patterns-ethics.md) |

Per la consegna finale (12/23, tag `v2.0`) riscriverai questo README come relazione sulla tua app, seguendo le 7 voci di indice del [modello di README per la consegna](../docs/guide/submission-checklist.md).

---

## Attenzione ai dati personali

- Non inserire nome reale · matricola · contatti nel README, nei commit, in `docs/`, in `server/db.json` o negli screenshot. Indica le recensioni degli utenti come "Utente A".
- Non inserire chiavi API · password nel codice o nei commit. Un segreto già pushato resta nella cronologia anche se lo cancelli: cambia la chiave.
- Lo stesso vale quando invii prompt a uno strumento AI. Togli i dati personali dal testo originale delle recensioni prima di incollarlo.

## Contributi · Licenza · Note

- Segnala errori o proposte di miglioramento nelle Issues di questo repository. Gli studenti del corso lavorano nel proprio repository (la copia del template) e non fanno push direttamente su questo repository originale.
- Non c'è un file di licenza open source separato. Gli studenti di GAI3008-01 possono copiare e modificare liberamente il materiale per il progetto finale; per riutilizzare i documenti per altri scopi, chiedete tramite le Issues.
- Le slide in PDF delle lezioni settimanali sono il materiale usato nel corso GAI3008-01, reso pubblico. Per le immagini e le citazioni esterne contenute nelle slide è stata mantenuta l'indicazione della fonte originale.
- I diritti d'autore su documenti, articoli e video esterni citati nelle risorse di studio appartengono ai rispettivi autori. Questo repository si limita a segnalarne link e fonti.
- Gli "esempi generati dall'AI" nell'app non chiamano l'AI in tempo reale: mostrano testi preparati in anticipo.

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
(ⓒ 2026 Baryon Labs · Yonsei University, materiale didattico del corso GAI3008-01)
