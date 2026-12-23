<div align="center">

# Modèle de départ Flutter pour le projet final GAI3008

[한국어](../README.md) · [English](README.en.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Español](README.es.md) · **Français** · [Deutsch](README.de.md) · [Português (BR)](README.pt-BR.md) · [Русский](README.ru.md) · [Italiano](README.it.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md) · [Polski](README.pl.md) · [Nederlands](README.nl.md) · [Українська](README.uk.md) · [Bahasa Melayu](README.ms.md)

Copiez-le avec **Use this template**, puis remplacez peu à peu l'app d'exemple « Gachigaja » (같이가자, qui signifie « Allons-y ensemble ») par votre propre app tout en remplissant les éléments obligatoires du projet final GAI3008. Les trois écrans (liste · détail · formulaire) lisent et écrivent leurs données dans json-server.

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://docs.flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Demo](https://img.shields.io/badge/demo-GitHub%20Pages-2ea44f?logo=github)](https://hongsw.github.io/gai3008-final-starter/)
[![Deploy demo site](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml/badge.svg)](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml)
[![Use this template](https://img.shields.io/badge/Use%20this%20template-238636?logo=github&logoColor=white)](https://github.com/hongsw/gai3008-final-starter/generate)

[Démo](https://hongsw.github.io/gai3008-final-starter/) · [Guide du projet final](https://hongsw.github.io/gai3008-final-starter/guide/) · [Démarrage en 5 minutes](#démarrage-en-5-minutes) · [Guide](../docs/guide/README.md) · [Prompts](../docs/prompts/README.md) · [Ressources d'apprentissage](../docs/learn/README.md) · [Supports de cours](../docs/learn/lectures/README.md) (documentation en coréen)

<img src="../docs/screenshots/hero.png" alt="Les trois écrans : liste · détail · formulaire d'ajout" width="860">

</div>

« Gachigaja » est une app d'exemple qui rassemble les endroits où l'on aimerait aller ensemble. Dans le dépôt que vous créez à partir du modèle, vous transformez cette app en votre app du partiel et remplissez un à un les éléments obligatoires du projet final. Ce README présente l'organisation du dépôt et l'emplacement des documents ; la marche à suivre étape par étape se trouve dans [docs/guide/](../docs/guide/README.md) (documentation en coréen).

Sommaire : [Fonctionnalités](#fonctionnalités) · [Galerie d'écrans](#galerie-décrans) · [Démarrage en 5 minutes](#démarrage-en-5-minutes) · [Carte de la documentation](#carte-de-la-documentation) · [Stack technique](#stack-technique-et-fondamentaux) · [Guide du projet final v2.3](#lien-avec-le-guide-du-projet-final-v23) · [Données personnelles](#protection-des-données-personnelles)

---

## Fonctionnalités

| Écran | Fondamentaux illustrés |
|---|---|
| Liste | `FutureBuilder` avec quatre états (chargement · erreur · vide · données), GET vers json-server |
| Détail | Favoris partagés avec Provider, transition `Hero`, carte de suggestion IA (réponse préparée à l'avance) |
| Formulaire d'ajout · de modification | Validation avec `Form`, POST · PATCH, comparaison entre un exemple de dark pattern et sa version honnête |
| Écrans 4 · 5 | Emplacements vides à remplacer par les écrans de votre app (`todo_screen.dart`) |

Le [site de démo](https://hongsw.github.io/gai3008-final-starter/) fonctionne sans serveur, avec une liste gardée en mémoire (`DEMO=true`) : un rechargement de la page rétablit les données initiales. Depuis le menu ☰, vous pouvez activer vous-même les quatre états, l'exemple de dark pattern et Réduire les animations (Reduce Motion).

## Galerie d'écrans

Voici les écrans des quatre états de FutureBuilder. L'utilisateur sait toujours ce que l'app est en train de faire.

<table>
  <tr>
    <td align="center" width="25%"><img src="../docs/screenshots/08_state_loading.png" alt="Chargement" width="180"><br><sub>Chargement</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/06_state_error.png" alt="Erreur" width="180"><br><sub>Erreur · Réessayer</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/07_state_empty.png" alt="Liste vide" width="180"><br><sub>Liste vide</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/01_list_data.png" alt="Données" width="180"><br><sub>Données</sub></td>
  </tr>
</table>

<details>
<summary><b>Voir 6 écrans de plus : écriture, état partagé et dark pattern</b></summary>
<br>

<table>
  <tr>
    <td align="center" width="33%"><img src="../docs/screenshots/03_form_validation.png" alt="Validation du formulaire" width="220"><br><sub>Validation : un champ vide empêche l'enregistrement</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05_list_after_post.png" alt="Liste après POST" width="220"><br><sub>Après le POST, ajout dans la liste</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05b_detail_after_patch.png" alt="Détail après PATCH" width="220"><br><sub>Après le PATCH, le détail est mis à jour</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="../docs/screenshots/02_detail_favorite_ai.png" alt="Favori et carte IA dans le détail" width="220"><br><sub>Détail : favori et carte d'exemple IA</sub></td>
    <td align="center"><img src="../docs/screenshots/02b_list_shared_favorite.png" alt="Favoris partagés dans la liste" width="220"><br><sub>Partage via Provider : cœurs et compteur dans la liste</sub></td>
    <td align="center"><img src="../docs/screenshots/04_form_darkpattern.png" alt="Comparaison dark pattern" width="220"><br><sub>Exemple de dark pattern et version honnête</sub></td>
  </tr>
</table>

</details>

---

## Démarrage en 5 minutes

Prérequis : Flutter 3.44 ou plus récent, Node.js 18 ou plus récent.

1. Copier dans votre dépôt : en haut de la page GitHub, cliquez sur **Use this template** → Create a new repository, puis faites un `git clone`.
2. Lancer le serveur (terminal A) : exécutez `cd server && npm i && npm run mock`, et les données s'affichent sur http://localhost:3000/places .
3. Lancer l'app (terminal B) : exécutez `flutter pub get && flutter run -d chrome`. L'app tourne aussi sur macOS, sur l'émulateur Android et sur un appareil physique.
4. Les trois vérifications : committez une fois que `flutter analyze && flutter test && flutter build web` passe entièrement.
5. Premier commit : remplissez [docs/goal.md](../docs/goal.md) et ajoutez `AI: 도구 / 받아들임 / 고침 / 버림` (outil / accepté / modifié / rejeté) sur la dernière ligne du message de commit.

| Cible | Adresse du serveur | Comment la changer |
|---|---|---|
| Chrome · macOS · simulateur iOS | `http://localhost:3000` | Valeur par défaut |
| Émulateur Android | `http://10.0.2.2:3000` | Valeur par défaut (automatique) |
| Appareil physique (même Wi-Fi) | `http://<PC IP>:3000` | `--dart-define=API_BASE=http://192.168.0.10:3000` |
| Sans serveur (mode démo) | Aucune | `--dart-define=DEMO=true` |

En cas de blocage, commencez par [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md). Passez ensuite à l'[étape 1 du guide](../docs/guide/01-run-structure.md).

---

## Contenu du dépôt

<details>
<summary><b>Afficher l'arborescence des dossiers</b></summary>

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

(Les commentaires de l'arborescence sont en coréen.) `lib/` est découpé en trois couches : écran → ViewModel → Repository. `server/` contient json-server, et `docs/` contient le guide, les prompts, les ressources d'apprentissage et les modèles à remplir.

---

## Carte de la documentation

Tous les documents ci-dessous sont rédigés en coréen ; la traduction automatique de votre navigateur peut vous aider à les lire.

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

(Les libellés du diagramme sont en coréen.)

| Document | Contenu | Quand le consulter |
|---|---|---|
| [docs/guide/README.md](../docs/guide/README.md) | Calendrier (10/12 → 23/12), tableau des 12 éléments obligatoires, sommaire des étapes 1 à 10 | Au démarrage, et pour choisir l'étape du jour |
| [docs/guide/01-run-structure.md](../docs/guide/01-run-structure.md) … [10-screens-4-5.md](../docs/guide/10-screens-4-5.md) | Pour chaque étape : objectif · schéma · code clé · ce qu'il faut modifier · auto-vérification · erreurs fréquentes | Pendant l'étape correspondante |
| [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) | Tableau symptôme → cause → solution (adresse de l'émulateur, port, CORS, etc.) | En cas de blocage |
| [docs/guide/submission-checklist.md](../docs/guide/submission-checklist.md) | Check-list de rendu du 23/12 + modèle de README pour le rendu (les 7 rubriques du chapitre 4 du guide) | Pour finaliser le projet |
| [docs/prompts/README.md](../docs/prompts/README.md) | Comment écrire des prompts pour l'IA, cycle conception → implémentation → vérification → revue, tableau étape × 4 types | Avant d'utiliser un outil d'IA |
| [docs/prompts/step01.md](../docs/prompts/step01.md) … [step10.md](../docs/prompts/step10.md) | Prompts en une seule passe à copier-coller (4 par étape) | Pendant l'étape, avec l'IA |
| [docs/learn/README.md](../docs/learn/README.md) | Carte d'auto-apprentissage : 12 thèmes, lectures par étape, sélection d'articles scientifiques | Pour mieux comprendre le pourquoi |
| [docs/learn/lectures/README.md](../docs/learn/lectures/README.md) | Supports de cours hebdomadaires en PDF (tableau semaine · thème · pages · étape associée) | Pour revoir le cours, ou depuis le lien « revoir les supports de cours » de chaque étape |
| [docs/goal.md](../docs/goal.md) · [menu.md](../docs/menu.md) · [progress.md](../docs/progress.md) | Plan du projet final · extensions retenues et écartées · une ligne par commit | Dès le premier commit, puis à chaque commit |
| [AGENTS.md](../AGENTS.md) | Commit après les trois vérifications, ligne de journal IA, interdiction des commandes qui réécrivent l'historique, règles de code | Avant de confier une tâche à un outil de codage IA |
| [docs/CHANGELOG.md](../docs/CHANGELOG.md) | Évolution du modèle de la 1re à la 4e révision | Pour suivre les changements du modèle d'origine |

Thèmes d'apprentissage : [Bases des widgets Flutter](../docs/learn/flutter-basics.md) · [Asynchronisme et réseau](../docs/learn/async-networking.md) · [Gestion d'état](../docs/learn/state-management.md) · [Formulaires et validation](../docs/learn/forms-validation.md) · [Animation et accessibilité](../docs/learn/motion-accessibility.md) · [Tests](../docs/learn/testing.md) · [REST et json-server](../docs/learn/rest-json-server.md) · [Git et versions](../docs/learn/git-versioning.md) · [Programmer en binôme avec l'IA](../docs/learn/ai-pair-programming.md) · [Dark patterns et éthique](../docs/learn/dark-patterns-ethics.md) · [Heuristiques UX](../docs/learn/ux-heuristics.md) · [Publier une app](../docs/learn/app-release.md)

---

## Stack technique et fondamentaux

| Domaine | Ce qui est utilisé | Où |
|---|---|---|
| App | Flutter 3.44 · Dart 3 · Material 3 | `lib/` |
| État | `provider` + `ChangeNotifier` | `lib/viewmodels/` |
| Réseau | `http` + `Future` · `async`/`await` | `lib/data/place_repository.dart` |
| Serveur | json-server 0.17.4 (GET · POST · PATCH) | `server/` |
| Tests | Tests de widgets `flutter_test` + faux Repository | `test/` |
| Déploiement | GitHub Actions → GitHub Pages (build en mode démo) | `.github/workflows/pages.yml` |

Le code n'utilise que les fondamentaux vus en cours. Les seuls paquets externes sont `provider` et `http`.

1. Structure en trois couches : l'écran ne connaît pas le serveur et se contente d'adresser ses demandes au ViewModel. Le Repository est le seul endroit qui communique avec le serveur ; pour les tests et le mode démo, il suffit donc de remplacer le Repository.
2. L'état à un seul endroit : l'écran ne fait que lire l'état et, pour le modifier, appelle une méthode du ViewModel. Quand l'état change, on appelle `notifyListeners()`.
3. Ne pas masquer les quatre états : chargement · erreur · vide · données s'affichent tous à l'écran.
4. Animer seulement quand c'est justifié : une seule animation, celle qui fait le lien entre les écrans, et si `MediaQuery.disableAnimations` (Réduire les animations) est activé, on le respecte.
5. Vérifier, puis committer : seuls les changements qui passent `flutter analyze && flutter test && flutter build web` sont committés, en petits commits. Les commandes qui réécrivent l'historique (`--force`, `rebase`, `reset --hard`, `--amend`) ne sont pas utilisées.

---

## Lien avec le guide du projet final v2.3

Ce modèle contient déjà, sous forme d'exemples fonctionnels, les éléments obligatoires du guide du projet final v2.3 (au moins 3 écrans sur 5 fonctionnels, Future · async/await, distinction Stateless · Stateful, validation avec Form, quatre états de FutureBuilder, etc.). La liste complète des 12 éléments et la façon de les vérifier se trouvent dans le [tableau des éléments obligatoires du sommaire du guide](../docs/guide/README.md). Le guide v2.3 retient quatre points d'accent du projet final, présentés comme « ce qui change par rapport au partiel ». Voici où retrouver chacun d'eux dans le modèle.

| Point d'accent | Dans le modèle | Guide · pour approfondir |
|---|---|---|
| **① Une app qui fonctionne vraiment** | Les trois pages liste · détail · formulaire lisent (GET) et écrivent (POST · PATCH → modifie `server/db.json`) dans json-server. Les quatre états chargement · erreur · vide · données sont affichés. Un favori ajouté dans le détail change aussi le cœur dans la liste (partage via Provider) | [Étape 2](../docs/guide/02-model-repository.md) · [Étape 3](../docs/guide/03-futurebuilder-states.md) · [Étape 4](../docs/guide/04-provider.md) · [Étape 5](../docs/guide/05-form-write.md) · [Gestion d'état](../docs/learn/state-management.md) |
| **② Animation** | Un seul `Hero` liste → détail avec un commentaire « pourquoi ça bouge » ; avec ☰ → Réduire les animations (Reduce Motion) activé, la transition se fait directement, sans animation | [Étape 6](../docs/guide/06-animation-motion.md) · [Animation et accessibilité](../docs/learn/motion-accessibility.md) |
| **③ Collaboration avec l'IA** | Règles de `AGENTS.md`, `AI: 도구 / 받아들임 / 고침 / 버림` (outil / accepté / modifié / rejeté) sur la dernière ligne de chaque commit, carte de suggestion IA dans l'app (réponse préparée à l'avance) | [Étape 7](../docs/guide/07-ai-collaboration.md) · [Prompts](../docs/prompts/README.md) · [Programmer en binôme avec l'IA](../docs/learn/ai-pair-programming.md) |
| **④ Une conception qui inclut un dark pattern** | Avec ☰ → exemple de dark pattern activé, le formulaire affiche côte à côte l'« exemple de dark pattern » (option pré-cochée) et sa version honnête | [Étape 8](../docs/guide/08-dark-pattern.md) · [Dark patterns et éthique](../docs/learn/dark-patterns-ethics.md) |

Pour le rendu final (23/12, tag `v2.0`), réécrivez ce README en rapport sur votre app, en suivant les 7 rubriques du [modèle de README pour le rendu](../docs/guide/submission-checklist.md).

---

## Protection des données personnelles

- Ne mettez ni nom réel, ni numéro d'étudiant, ni coordonnées dans le README, les commits, `docs/`, `server/db.json` ou les captures d'écran. Pour les avis d'utilisateurs, écrivez par exemple « Utilisateur A ».
- Ne mettez ni clé d'API ni mot de passe dans le code ou les commits. Un secret déjà poussé reste dans l'historique même après suppression : changez la clé.
- Il en va de même quand vous envoyez des prompts à un outil d'IA : supprimez les informations personnelles du texte original des avis avant de le coller.

## Contributions · Licence · Mentions

- Signalez les erreurs et les suggestions d'amélioration dans les Issues de ce dépôt. Les étudiants inscrits travaillent dans leur propre dépôt (la copie du modèle) et ne poussent pas directement sur ce dépôt d'origine.
- Il n'y a pas de fichier de licence open source distinct. Les étudiants de GAI3008-01 peuvent le copier et le modifier librement pour le projet final ; pour réutiliser les documents à d'autres fins, merci de passer par les Issues.
- Les supports de cours hebdomadaires en PDF sont les documents utilisés dans le cours GAI3008-01, rendus publics. Les images et citations externes qu'ils contiennent conservent la mention de leur source d'origine.
- Les droits d'auteur des documents, articles et vidéos externes cités dans les ressources d'apprentissage appartiennent à leurs auteurs respectifs. Ce dépôt se contente d'indiquer les liens et les sources.
- L'« exemple généré par IA » de l'app n'appelle pas d'IA en temps réel ; il affiche un texte préparé à l'avance.

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
(ⓒ 2026 Baryon Labs · Université Yonsei, support de cours GAI3008-01)
