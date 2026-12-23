<div align="center">

# GAI3008 期末專題 Flutter 起始範本

[한국어](../README.md) · [English](README.en.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · **繁體中文** · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (BR)](README.pt-BR.md) · [Русский](README.ru.md) · [Italiano](README.it.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md) · [Polski](README.pl.md) · [Nederlands](README.nl.md) · [Українська](README.uk.md) · [Bahasa Melayu](README.ms.md)

用 **Use this template** 複製之後,把範例 App「Gachigaja」(같이가자,意思是「一起去吧」)逐步換成你自己的 App,同時完成 GAI3008 期末的必備要素。清單 · 詳細 · 表單三個畫面透過 json-server 讀寫資料。

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://docs.flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Demo](https://img.shields.io/badge/demo-GitHub%20Pages-2ea44f?logo=github)](https://hongsw.github.io/gai3008-final-starter/)
[![Deploy demo site](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml/badge.svg)](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml)
[![Use this template](https://img.shields.io/badge/Use%20this%20template-238636?logo=github&logoColor=white)](https://github.com/hongsw/gai3008-final-starter/generate)

[展示](https://hongsw.github.io/gai3008-final-starter/) · [期末專題指南](https://hongsw.github.io/gai3008-final-starter/guide/) · [5 分鐘上手](#5-分鐘上手) · [指南](../docs/guide/README.md) · [提示詞](../docs/prompts/README.md) · [學習資源](../docs/learn/README.md) · [課程講義](../docs/learn/lectures/README.md)(文件為韓文)

<img src="../docs/screenshots/hero.png" alt="清單 · 詳細 · 新增表單三個畫面" width="860">

</div>

「Gachigaja」是一個收集你想一起去的地點的範例 App。在用範本建立的自己的儲存庫裡,把這個 App 逐步換成你的期中 App,並一項項完成期末的必備要素。這份 README 整理了儲存庫結構和文件位置,分步驟的做法請見 [docs/guide/](../docs/guide/README.md)(文件為韓文)。

目錄:[功能](#功能) · [畫面一覽](#畫面一覽) · [5 分鐘上手](#5-分鐘上手) · [文件地圖](#文件地圖) · [技術堆疊](#技術堆疊與基礎原則) · [期末指南 v2.3](#與期末指南-v23-的關係) · [個人資料](#個人資料注意事項)

---

## 功能

| 畫面 | 展示的基礎觀念 |
|---|---|
| 清單 | `FutureBuilder` 四種狀態(載入中 · 錯誤 · 空 · 有資料)、json-server GET |
| 詳細 | 用 Provider 共享收藏、`Hero` 轉場、AI 建議卡片(預先準備的回答) |
| 新增 · 編輯表單 | `Form` 驗證、POST · PATCH、欺騙性設計(dark pattern)範例與誠實版本的對照 |
| 畫面 4 · 5 | 留給你換成自己 App 畫面的空位(`todo_screen.dart`) |

[展示網站](https://hongsw.github.io/gai3008-final-starter/)不需要伺服器,使用記憶體中的清單(`DEMO=true`)運作,所以重新整理後會回到初始資料。可以在 ☰ 選單裡親手切換四種狀態、欺騙性設計範例和減少動態效果(Reduce Motion)。

## 畫面一覽

以下是 FutureBuilder 的四種狀態畫面。使用者隨時都能知道 App 現在在做什麼。

<table>
  <tr>
    <td align="center" width="25%"><img src="../docs/screenshots/08_state_loading.png" alt="載入中" width="180"><br><sub>載入中</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/06_state_error.png" alt="錯誤" width="180"><br><sub>錯誤 · 重試</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/07_state_empty.png" alt="空清單" width="180"><br><sub>空清單</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/01_list_data.png" alt="有資料" width="180"><br><sub>有資料</sub></td>
  </tr>
</table>

<details>
<summary><b>再看 6 張:寫入、狀態共享、欺騙性設計畫面</b></summary>
<br>

<table>
  <tr>
    <td align="center" width="33%"><img src="../docs/screenshots/03_form_validation.png" alt="表單驗證" width="220"><br><sub>表單驗證:有空欄位時無法儲存</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05_list_after_post.png" alt="POST 後的清單" width="220"><br><sub>POST 後加入清單</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05b_detail_after_patch.png" alt="PATCH 後的詳細" width="220"><br><sub>PATCH 後詳細頁同步更新</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="../docs/screenshots/02_detail_favorite_ai.png" alt="詳細頁的收藏與 AI 卡片" width="220"><br><sub>詳細:收藏與 AI 範例卡片</sub></td>
    <td align="center"><img src="../docs/screenshots/02b_list_shared_favorite.png" alt="共享到清單的收藏" width="220"><br><sub>Provider 共享:清單中的愛心與數量</sub></td>
    <td align="center"><img src="../docs/screenshots/04_form_darkpattern.png" alt="欺騙性設計對照" width="220"><br><sub>欺騙性設計範例與誠實版本</sub></td>
  </tr>
</table>

</details>

---

## 5 分鐘上手

需要準備:Flutter 3.44 以上、Node.js 18 以上。

1. 複製到自己的儲存庫:在 GitHub 頁面上方點選 **Use this template** → Create a new repository,然後 `git clone`。
2. 啟動伺服器(終端機 A):執行 `cd server && npm i && npm run mock`,就能在 http://localhost:3000/places 看到資料。
3. 執行 App(終端機 B):執行 `flutter pub get && flutter run -d chrome`。也可以在 macOS、Android 模擬器和實機上執行。
4. 三項檢查:`flutter analyze && flutter test && flutter build web` 全部通過後再 commit。
5. 第一次 commit:填寫 [docs/goal.md](../docs/goal.md),並在 commit 訊息的最後一行寫上 `AI: 도구 / 받아들임 / 고침 / 버림`(工具 / 採用 / 修改 / 捨棄)。

| 執行目標 | 伺服器位址 | 修改方式 |
|---|---|---|
| Chrome · macOS · iOS 模擬器 | `http://localhost:3000` | 預設值 |
| Android 模擬器 | `http://10.0.2.2:3000` | 預設值(自動) |
| 實機(同一個 Wi-Fi) | `http://<PC IP>:3000` | `--dart-define=API_BASE=http://192.168.0.10:3000` |
| 不用伺服器(展示模式) | 無 | `--dart-define=DEMO=true` |

遇到問題時先看 [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md),接著是 [指南步驟 1](../docs/guide/01-run-structure.md)。

---

## 儲存庫裡有什麼

<details>
<summary><b>展開資料夾結構</b></summary>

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

(樹狀圖中的說明為韓文。)`lib/` 分為 畫面 → ViewModel → Repository 三層。`server/` 裡是 json-server,`docs/` 裡是指南、提示詞、學習資源和要填寫的範本。

---

## 文件地圖

以下文件都以韓文撰寫,可以利用瀏覽器的翻譯功能閱讀。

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

(圖中的標籤為韓文。)

| 文件 | 內容 | 什麼時候看 |
|---|---|---|
| [docs/guide/README.md](../docs/guide/README.md) | 時程(12/10 → 12/23)、12 項必備要素表、步驟 1~10 目錄 | 剛開始時,挑選今天要做的步驟時 |
| [docs/guide/01-run-structure.md](../docs/guide/01-run-structure.md) … [10-screens-4-5.md](../docs/guide/10-screens-4-5.md) | 每個步驟的目標 · 圖解 · 核心程式碼 · 要修改的地方 · 自我檢查 · 常見錯誤 | 進行該步驟時 |
| [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) | 症狀 → 原因 → 解法對照表(模擬器位址、連接埠、CORS 等) | 卡關時 |
| [docs/guide/submission-checklist.md](../docs/guide/submission-checklist.md) | 12/23 繳交檢查清單 + 繳交用 README 範本(指南第 4 章的 7 個標題) | 收尾時 |
| [docs/prompts/README.md](../docs/prompts/README.md) | AI 提示詞寫法、規劃 → 實作 → 驗證 → 審查的循環、步驟 × 4 類對照表 | 使用 AI 工具之前 |
| [docs/prompts/step01.md](../docs/prompts/step01.md) … [step10.md](../docs/prompts/step10.md) | 複製貼上即可用的一次性提示詞(每個步驟 4 個) | 和 AI 一起進行該步驟時 |
| [docs/learn/README.md](../docs/learn/README.md) | 自學地圖:12 個主題、各步驟的延伸閱讀、論文彙整 | 想多了解為什麼要這樣做時 |
| [docs/learn/lectures/README.md](../docs/learn/lectures/README.md) | 每週課程講義 PDF(週次 · 主題 · 頁數 · 相關步驟對照表) | 複習上課內容時,或從各步驟的「回顧課程講義」進入 |
| [docs/goal.md](../docs/goal.md) · [menu.md](../docs/menu.md) · [progress.md](../docs/progress.md) | 期末計畫 · 選擇與捨棄的擴充 · 每次 commit 一行紀錄 | 從第一次 commit 起,每次 commit |
| [AGENTS.md](../AGENTS.md) | 三項檢查後再 commit、AI 紀錄行、禁止改寫歷史的指令、程式碼規則 | 把工作交給 AI 程式設計工具時 |
| [docs/CHANGELOG.md](../docs/CHANGELOG.md) | 範本從第 1 版到第 4 版的變化 | 追蹤原始範本的變更時 |

學習資源主題:[Flutter 元件基礎](../docs/learn/flutter-basics.md) · [非同步與網路](../docs/learn/async-networking.md) · [狀態管理](../docs/learn/state-management.md) · [表單與輸入驗證](../docs/learn/forms-validation.md) · [動態效果與無障礙](../docs/learn/motion-accessibility.md) · [測試](../docs/learn/testing.md) · [REST 與 json-server](../docs/learn/rest-json-server.md) · [Git 與版本管理](../docs/learn/git-versioning.md) · [與 AI 結對程式設計](../docs/learn/ai-pair-programming.md) · [欺騙性設計與倫理](../docs/learn/dark-patterns-ethics.md) · [UX 啟發式原則](../docs/learn/ux-heuristics.md) · [App 上架](../docs/learn/app-release.md)

---

## 技術堆疊與基礎原則

| 領域 | 使用的技術 | 位置 |
|---|---|---|
| App | Flutter 3.44 · Dart 3 · Material 3 | `lib/` |
| 狀態 | `provider` + `ChangeNotifier` | `lib/viewmodels/` |
| 網路 | `http` + `Future` · `async`/`await` | `lib/data/place_repository.dart` |
| 伺服器 | json-server 0.17.4(GET · POST · PATCH) | `server/` |
| 測試 | `flutter_test` 元件測試 + 假 Repository | `test/` |
| 部署 | GitHub Actions → GitHub Pages(以展示模式建置) | `.github/workflows/pages.yml` |

程式碼只使用課堂上學過的基礎觀念。外部套件只有 `provider` 和 `http` 兩個。

1. 三層結構:畫面不知道伺服器的存在,只向 ViewModel 發出請求。和伺服器溝通的只有 Repository,所以測試和展示模式只要換上另一個 Repository 即可。
2. 狀態集中在一處:畫面只讀取狀態,要修改時呼叫 ViewModel 的方法。狀態改變後呼叫 `notifyListeners()`。
3. 不隱藏四種狀態:載入中 · 錯誤 · 空 · 有資料,每種狀態都會顯示在畫面上。
4. 動態效果要有理由:只保留一個串起畫面間脈絡的動畫;如果開啟了 `MediaQuery.disableAnimations`(減少動態效果),就照著遵守。
5. 先檢查再 commit:只 commit 通過 `flutter analyze && flutter test && flutter build web` 的變更,並切成小單位。不使用改寫歷史的指令(`--force`、`rebase`、`reset --hard`、`--amend`)。

---

## 與期末指南 v2.3 的關係

這份範本已經以可運作的範例形式,包含了期末指南 v2.3 的必備要素(5 個畫面中至少 3 個可運作、Future · async/await、區分 Stateless 與 Stateful、Form 驗證、FutureBuilder 四種狀態等)。全部 12 項要素和檢查方式請見 [指南目錄中的必備要素表](../docs/guide/README.md)。指南 v2.3 以「與期中考不同之處」列出了期末強調的 4 個要素。各要素在範本中的位置如下。

| 強調 | 在範本中 | 指南 · 學習 |
|---|---|---|
| **① 真正能運作的 App** | 清單 · 詳細 · 表單三個頁面從 json-server 讀取(GET)並寫入(POST · PATCH → `server/db.json` 隨之改變)。顯示載入中 · 錯誤 · 空 · 有資料四種狀態。在詳細頁按下收藏,清單上的愛心也會一起改變(Provider 共享) | [步驟 2](../docs/guide/02-model-repository.md) · [步驟 3](../docs/guide/03-futurebuilder-states.md) · [步驟 4](../docs/guide/04-provider.md) · [步驟 5](../docs/guide/05-form-write.md) · [狀態管理](../docs/learn/state-management.md) |
| **② 動畫** | 清單 → 詳細的一個 `Hero`,以及「為什麼要動」的註解;開啟 ☰ → 減少動態效果(Reduce Motion)後,畫面不帶動畫直接切換 | [步驟 6](../docs/guide/06-animation-motion.md) · [動態效果與無障礙](../docs/learn/motion-accessibility.md) |
| **③ AI 協作** | `AGENTS.md` 規則,每個 commit 最後一行的 `AI: 도구 / 받아들임 / 고침 / 버림`(工具 / 採用 / 修改 / 捨棄),App 內的 AI 建議卡片(預先準備的回答) | [步驟 7](../docs/guide/07-ai-collaboration.md) · [提示詞](../docs/prompts/README.md) · [與 AI 結對程式設計](../docs/learn/ai-pair-programming.md) |
| **④ 包含一處欺騙性設計的設計方案** | 開啟 ☰ → 欺騙性設計範例後,表單中會並排顯示「欺騙性設計範例」(預先勾選的選項)和誠實版本 | [步驟 8](../docs/guide/08-dark-pattern.md) · [欺騙性設計與倫理](../docs/learn/dark-patterns-ethics.md) |

最終繳交(12/23,標籤 `v2.0`)時,依照 [繳交用 README 範本](../docs/guide/submission-checklist.md) 的 7 個標題,把這份 README 改寫成你自己 App 的報告。

---

## 個人資料注意事項

- 不要把真實姓名 · 學號 · 聯絡方式放進 README、commit、`docs/`、`server/db.json` 或截圖。使用者評論請寫成「使用者 A」這類形式。
- 不要把 API 金鑰或密碼放進程式碼或 commit。推送過一次的機密即使刪除也會留在歷史紀錄中,請更換金鑰。
- 傳送提示詞給 AI 工具時也一樣。先刪除評論原文中的個人資料,再貼上。

## 貢獻 · 授權 · 聲明

- 發現錯誤或有改進建議,請在本儲存庫的 Issues 留言。修課學生在自己的儲存庫(範本副本)中作業,不要直接推送到這個原始儲存庫。
- 本儲存庫沒有另外的開源授權檔案。GAI3008-01 的修課學生可以為了期末作業自由複製、修改;若要將文件用於其他用途,請透過 Issues 詢問。
- 每週課程講義 PDF 是 GAI3008-01 課堂上使用過的資料,現予公開。講義中的外部圖片 · 引用保留了原始出處標示。
- 學習資源中外部文件 · 論文 · 影片的著作權屬於各自的原作者。本儲存庫只介紹連結與出處。
- App 中的「AI 生成範例」不會即時呼叫 AI,顯示的是預先準備好的文字。

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
(ⓒ 2026 Baryon Labs · 延世大學 GAI3008-01 教學資料)
