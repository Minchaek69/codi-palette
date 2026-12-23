<div align="center">

# GAI3008 期末プロジェクト Flutter スターターテンプレート

[한국어](../README.md) · [English](README.en.md) · **日本語** · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (BR)](README.pt-BR.md) · [Русский](README.ru.md) · [Italiano](README.it.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md) · [Polski](README.pl.md) · [Nederlands](README.nl.md) · [Українська](README.uk.md) · [Bahasa Melayu](README.ms.md)

**Use this template** でコピーしたあと、サンプルアプリ「Gachigaja」(같이가자、意味は「一緒に行こう」)を自分のアプリに置き換えながら、GAI3008 期末の必須要素を満たしていきます。一覧 · 詳細 · フォームの 3 画面が json-server とデータを読み書きします。

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://docs.flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Demo](https://img.shields.io/badge/demo-GitHub%20Pages-2ea44f?logo=github)](https://hongsw.github.io/gai3008-final-starter/)
[![Deploy demo site](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml/badge.svg)](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml)
[![Use this template](https://img.shields.io/badge/Use%20this%20template-238636?logo=github&logoColor=white)](https://github.com/hongsw/gai3008-final-starter/generate)

[デモ](https://hongsw.github.io/gai3008-final-starter/) · [期末プロジェクトガイド](https://hongsw.github.io/gai3008-final-starter/guide/) · [5分で始める](#5分で始める) · [ガイド](../docs/guide/README.md) · [プロンプト](../docs/prompts/README.md) · [学習資料](../docs/learn/README.md) · [講義資料](../docs/learn/lectures/README.md)(ドキュメントは韓国語)

<img src="../docs/screenshots/hero.png" alt="一覧 · 詳細 · 追加フォームの 3 画面" width="860">

</div>

「Gachigaja」は、一緒に行ってみたい場所を集めておくサンプルアプリです。テンプレートから作った自分のリポジトリで、このアプリを自分の中間試験アプリに置き換えながら、期末の必須要素を一つずつ満たしていきます。この README にはリポジトリの構成とドキュメントの場所をまとめました。ステップごとの進め方は [docs/guide/](../docs/guide/README.md)(ドキュメントは韓国語)にあります。

目次: [機能](#機能) · [画面ギャラリー](#画面ギャラリー) · [5分で始める](#5分で始める) · [ドキュメントマップ](#ドキュメントマップ) · [技術スタック](#技術スタックと基本原則) · [期末ガイド v2.3](#期末ガイド-v23-との関係) · [個人情報](#個人情報の取り扱い注意)

---

## 機能

| 画面 | 示している基本 |
|---|---|
| 一覧 | `FutureBuilder` の 4 状態(読み込み中 · エラー · 空 · データ)、json-server GET |
| 詳細 | Provider によるお気に入りの共有、`Hero` 遷移、AI 提案カード(あらかじめ用意した回答) |
| 追加 · 編集フォーム | `Form` のバリデーション、POST · PATCH、ダークパターン例と誠実なバージョンの比較 |
| 画面 4 · 5 | 自分のアプリの画面に差し替えるための空き枠(`todo_screen.dart`) |

[デモサイト](https://hongsw.github.io/gai3008-final-starter/)はサーバーなしでメモリ上のリスト(`DEMO=true`)で動くため、再読み込みすると初期データに戻ります。☰ メニューから 4 状態、ダークパターン例、視差効果を減らす(Reduce Motion)を実際に切り替えられます。

## 画面ギャラリー

FutureBuilder の 4 状態の画面です。アプリがいま何をしているのか、ユーザーは常に把握できます。

<table>
  <tr>
    <td align="center" width="25%"><img src="../docs/screenshots/08_state_loading.png" alt="読み込み中" width="180"><br><sub>読み込み中</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/06_state_error.png" alt="エラー" width="180"><br><sub>エラー · 再試行</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/07_state_empty.png" alt="空のリスト" width="180"><br><sub>空のリスト</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/01_list_data.png" alt="データ" width="180"><br><sub>データ</sub></td>
  </tr>
</table>

<details>
<summary><b>書き込み、状態共有、ダークパターンの画面をあと 6 枚見る</b></summary>
<br>

<table>
  <tr>
    <td align="center" width="33%"><img src="../docs/screenshots/03_form_validation.png" alt="フォームのバリデーション" width="220"><br><sub>フォームのバリデーション: 空欄があると保存できない</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05_list_after_post.png" alt="POST 後の一覧" width="220"><br><sub>POST 後に一覧へ追加</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05b_detail_after_patch.png" alt="PATCH 後の詳細" width="220"><br><sub>PATCH 後に詳細へ反映</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="../docs/screenshots/02_detail_favorite_ai.png" alt="詳細のお気に入りと AI カード" width="220"><br><sub>詳細: お気に入りと AI 例カード</sub></td>
    <td align="center"><img src="../docs/screenshots/02b_list_shared_favorite.png" alt="一覧に共有されたお気に入り" width="220"><br><sub>Provider で共有: 一覧のハートと件数</sub></td>
    <td align="center"><img src="../docs/screenshots/04_form_darkpattern.png" alt="ダークパターンの比較" width="220"><br><sub>ダークパターン例と誠実なバージョン</sub></td>
  </tr>
</table>

</details>

---

## 5分で始める

必要なもの: Flutter 3.44 以上、Node.js 18 以上。

1. 自分のリポジトリにコピー: GitHub 上部の **Use this template** → Create a new repository を押してから `git clone` します。
2. サーバーを起動(ターミナル A): `cd server && npm i && npm run mock` を実行すると、http://localhost:3000/places でデータが見られます。
3. アプリを実行(ターミナル B): `flutter pub get && flutter run -d chrome` を実行します。macOS、Android エミュレーター、実機でも動かせます。
4. 3 つのチェック: `flutter analyze && flutter test && flutter build web` がすべて通ったらコミットします。
5. 最初のコミット: [docs/goal.md](../docs/goal.md) を埋め、コミットメッセージの最後の行に `AI: 도구 / 받아들임 / 고침 / 버림`(ツール / 採用 / 修正 / 不採用)を書きます。

| 実行先 | サーバーアドレス | 変更方法 |
|---|---|---|
| Chrome · macOS · iOS シミュレーター | `http://localhost:3000` | デフォルト |
| Android エミュレーター | `http://10.0.2.2:3000` | デフォルト(自動) |
| 実機(同じ Wi-Fi) | `http://<PC IP>:3000` | `--dart-define=API_BASE=http://192.168.0.10:3000` |
| サーバーなし(デモモード) | なし | `--dart-define=DEMO=true` |

詰まったら、まず [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) を見てください。その次は [ガイドのステップ 1](../docs/guide/01-run-structure.md) です。

---

## 含まれているもの

<details>
<summary><b>フォルダー構成を開く</b></summary>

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

(ツリー内の説明は韓国語です。)`lib/` は 画面 → ViewModel → Repository の 3 層に分かれています。`server/` には json-server が、`docs/` にはガイド、プロンプト、学習資料、記入用テンプレートが入っています。

---

## ドキュメントマップ

以下のドキュメントはすべて韓国語で書かれています。ブラウザーの翻訳機能を使うと読みやすくなります。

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

(図中のラベルは韓国語です。)

| ドキュメント | 内容 | 読むタイミング |
|---|---|---|
| [docs/guide/README.md](../docs/guide/README.md) | 日程(12/10 → 12/23)、必須要素 12 個の表、ステップ 1〜10 の目次 | 最初に始めるとき、今日やるステップを選ぶとき |
| [docs/guide/01-run-structure.md](../docs/guide/01-run-structure.md) … [10-screens-4-5.md](../docs/guide/10-screens-4-5.md) | ステップごとの目標 · 図 · 要となるコード · 変更する箇所 · セルフチェック · よくあるミス | そのステップに取り組むとき |
| [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) | 症状 → 原因 → 解決の表(エミュレーターのアドレス、ポート、CORS など) | 詰まったとき |
| [docs/guide/submission-checklist.md](../docs/guide/submission-checklist.md) | 12/23 提出チェックリスト + 提出用 README のひな形(ガイド 4 章の目次 7 項目) | 仕上げのとき |
| [docs/prompts/README.md](../docs/prompts/README.md) | AI プロンプトの書き方、企画 → 実装 → 検証 → レビューのサイクル、ステップ × 4 種の表 | AI ツールを使う前に |
| [docs/prompts/step01.md](../docs/prompts/step01.md) … [step10.md](../docs/prompts/step10.md) | コピーして貼り付けるワンショットプロンプト(ステップごとに 4 つ) | そのステップを AI と進めるとき |
| [docs/learn/README.md](../docs/learn/README.md) | 自習マップ: トピック 12 個、ステップごとの読み物、論文集 | なぜそうするのかをもっと知りたいとき |
| [docs/learn/lectures/README.md](../docs/learn/lectures/README.md) | 週ごとの講義資料 PDF(週 · テーマ · ページ数 · 関連ステップの表) | 授業内容を見直すとき、各ステップの「講義資料を見直す」から |
| [docs/goal.md](../docs/goal.md) · [menu.md](../docs/menu.md) · [progress.md](../docs/progress.md) | 期末の計画 · 選んだ拡張と外したもの · コミットごとの 1 行記録 | 最初のコミットから毎回のコミットで |
| [AGENTS.md](../AGENTS.md) | 3 つのチェック後にコミット、AI 記録行、履歴を書き換えるコマンドの禁止、コードのルール | AI コーディングツールに任せるとき |
| [docs/CHANGELOG.md](../docs/CHANGELOG.md) | テンプレートが第 1 版から第 4 版までどう変わったか | 元のテンプレートの変更を追うとき |

学習資料のトピック: [Flutter ウィジェットの基礎](../docs/learn/flutter-basics.md) · [非同期とネットワーク](../docs/learn/async-networking.md) · [状態管理](../docs/learn/state-management.md) · [フォームと入力バリデーション](../docs/learn/forms-validation.md) · [モーションとアクセシビリティ](../docs/learn/motion-accessibility.md) · [テスト](../docs/learn/testing.md) · [REST と json-server](../docs/learn/rest-json-server.md) · [Git とバージョン管理](../docs/learn/git-versioning.md) · [AI とのペアプログラミング](../docs/learn/ai-pair-programming.md) · [ダークパターンと倫理](../docs/learn/dark-patterns-ethics.md) · [UX ヒューリスティクス](../docs/learn/ux-heuristics.md) · [アプリのリリース](../docs/learn/app-release.md)

---

## 技術スタックと基本原則

| 領域 | 使うもの | 場所 |
|---|---|---|
| アプリ | Flutter 3.44 · Dart 3 · Material 3 | `lib/` |
| 状態 | `provider` + `ChangeNotifier` | `lib/viewmodels/` |
| ネットワーク | `http` + `Future` · `async`/`await` | `lib/data/place_repository.dart` |
| サーバー | json-server 0.17.4(GET · POST · PATCH) | `server/` |
| テスト | `flutter_test` ウィジェットテスト + フェイク Repository | `test/` |
| デプロイ | GitHub Actions → GitHub Pages(デモモードでビルド) | `.github/workflows/pages.yml` |

コードには授業で学んだ基本だけを使います。外部パッケージは `provider` と `http` の 2 つだけです。

1. 3 層構造: 画面はサーバーを知らず、ViewModel にリクエストするだけです。サーバーと通信するのは Repository だけなので、テストやデモモードでは Repository を差し替えるだけで済みます。
2. 状態は一か所で: 画面は状態を読むだけで、変えるときは ViewModel のメソッドを呼びます。状態が変わったら `notifyListeners()` を呼び出します。
3. 4 状態を隠さない: 読み込み中 · エラー · 空 · データのどの状態も画面に表示されます。
4. 動きは理由があるときだけ: アニメーションは画面間の文脈をつなぐ 1 つだけにし、`MediaQuery.disableAnimations`(視差効果を減らす)がオンならそれに従います。
5. 確認してからコミット: `flutter analyze && flutter test && flutter build web` を通った変更だけを、小さく分けてコミットします。履歴を書き換えるコマンド(`--force`、`rebase`、`reset --hard`、`--amend`)は使いません。

---

## 期末ガイド v2.3 との関係

このテンプレートには、期末ガイド v2.3 の必須要素(5 画面のうち 3 画面以上が動作、Future · async/await、Stateless と Stateful の使い分け、Form のバリデーション、FutureBuilder の 4 状態など)が、すでに動く例として入っています。12 個の要素すべてと確認方法は [ガイド目次の必須要素の表](../docs/guide/README.md) にあります。ガイド v2.3 は「中間試験との違い」として期末で重視する 4 つの要素を挙げています。それぞれをテンプレートのどこで確認できるかは次のとおりです。

| 重視点 | テンプレートでは | ガイド · 学習 |
|---|---|---|
| **① 実際に動くアプリ** | 一覧 · 詳細 · フォームの 3 ページが json-server から読み(GET)、書き込む(POST · PATCH → `server/db.json` が変わる)。読み込み中 · エラー · 空 · データの 4 状態を表示。詳細でお気に入りを押すと一覧のハートも一緒に変わる(Provider で共有) | [ステップ 2](../docs/guide/02-model-repository.md) · [ステップ 3](../docs/guide/03-futurebuilder-states.md) · [ステップ 4](../docs/guide/04-provider.md) · [ステップ 5](../docs/guide/05-form-write.md) · [状態管理](../docs/learn/state-management.md) |
| **② アニメーション** | 一覧 → 詳細の `Hero` 1 つと「なぜ動くのか」のコメント。☰ → 視差効果を減らす(Reduce Motion)をオンにすると、アニメーションなしですぐに切り替わる | [ステップ 6](../docs/guide/06-animation-motion.md) · [モーションとアクセシビリティ](../docs/learn/motion-accessibility.md) |
| **③ AI との協働** | `AGENTS.md` のルール、すべてのコミットの最後の行に `AI: 도구 / 받아들임 / 고침 / 버림`(ツール / 採用 / 修正 / 不採用)、アプリ内の AI 提案カード(あらかじめ用意した回答) | [ステップ 7](../docs/guide/07-ai-collaboration.md) · [プロンプト](../docs/prompts/README.md) · [AI とのペアプログラミング](../docs/learn/ai-pair-programming.md) |
| **④ ダークパターンを 1 つ含む設計** | ☰ → ダークパターン例をオンにすると、フォームに「ダークパターン例」(あらかじめチェックされた選択肢)と誠実なバージョンが並んで表示される | [ステップ 8](../docs/guide/08-dark-pattern.md) · [ダークパターンと倫理](../docs/learn/dark-patterns-ethics.md) |

最終提出(12/23、タグ `v2.0`)のときは、この README を [提出用 README のひな形](../docs/guide/submission-checklist.md) の目次 7 項目に沿って、自分のアプリのレポートに書き直します。

---

## 個人情報の取り扱い注意

- 実名 · 学籍番号 · 連絡先を README、コミット、`docs/`、`server/db.json`、スクリーンショットに入れないでください。ユーザーレビューは「ユーザー A」のように書きます。
- API キーやパスワードをコードやコミットに入れないでください。一度プッシュした秘密情報は削除しても履歴に残るので、キーを作り直してください。
- AI ツールにプロンプトを送るときも同じです。レビュー原文に含まれる個人情報は消してから貼り付けます。

## 貢献 · ライセンス · 注意事項

- 不具合や改善の提案は、このリポジトリの Issues にお寄せください。受講生は自分のリポジトリ(テンプレートのコピー)で作業し、この元のリポジトリに直接プッシュしません。
- 別途のオープンソースライセンスファイルはありません。GAI3008-01 の受講生は期末課題のために自由にコピーして改変できます。それ以外の目的でドキュメントを再利用したい場合は Issues でお問い合わせください。
- 週ごとの講義資料 PDF は、GAI3008-01 の授業で使った資料を公開したものです。講義資料内の外部画像 · 引用は、元の出典表記をそのまま残しています。
- 学習資料で紹介している外部ドキュメント · 論文 · 動画の著作権は、それぞれの原著作者にあります。このリポジトリはリンクと出典を紹介するだけです。
- アプリ内の「AI 生成例」は AI をリアルタイムで呼び出さず、あらかじめ用意した文言を表示します。

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
(ⓒ 2026 Baryon Labs · 延世大学校 GAI3008-01 教育資料)
