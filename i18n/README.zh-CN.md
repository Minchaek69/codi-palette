<div align="center">

# GAI3008 期末项目 Flutter 起步模板

[한국어](../README.md) · [English](README.en.md) · [日本語](README.ja.md) · **简体中文** · [繁體中文](README.zh-TW.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (BR)](README.pt-BR.md) · [Русский](README.ru.md) · [Italiano](README.it.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md) · [Polski](README.pl.md) · [Nederlands](README.nl.md) · [Українська](README.uk.md) · [Bahasa Melayu](README.ms.md)

用 **Use this template** 复制之后,把示例应用“Gachigaja”(같이가자,意为“一起去吧”)逐步改成你自己的应用,同时完成 GAI3008 期末的必备要素。列表 · 详情 · 表单三个页面通过 json-server 读写数据。

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://docs.flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Demo](https://img.shields.io/badge/demo-GitHub%20Pages-2ea44f?logo=github)](https://hongsw.github.io/gai3008-final-starter/)
[![Deploy demo site](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml/badge.svg)](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml)
[![Use this template](https://img.shields.io/badge/Use%20this%20template-238636?logo=github&logoColor=white)](https://github.com/hongsw/gai3008-final-starter/generate)

[演示](https://hongsw.github.io/gai3008-final-starter/) · [期末项目指南](https://hongsw.github.io/gai3008-final-starter/guide/) · [5 分钟上手](#5-分钟上手) · [指南](../docs/guide/README.md) · [提示词](../docs/prompts/README.md) · [学习资料](../docs/learn/README.md) · [课件](../docs/learn/lectures/README.md)(文档为韩语)

<img src="../docs/screenshots/hero.png" alt="列表 · 详情 · 添加表单三个页面" width="860">

</div>

“Gachigaja”是一个收集你想一起去的地点的示例应用。在用模板创建的自己的仓库里,把这个应用逐步改成你的期中应用,并逐一完成期末的必备要素。本 README 汇总了仓库结构和文档位置,分步骤的做法见 [docs/guide/](../docs/guide/README.md)(文档为韩语)。

目录:[功能](#功能) · [界面一览](#界面一览) · [5 分钟上手](#5-分钟上手) · [文档地图](#文档地图) · [技术栈](#技术栈与基础原则) · [期末指南 v2.3](#与期末指南-v23-的关系) · [个人信息](#个人信息注意事项)

---

## 功能

| 页面 | 展示的基础知识 |
|---|---|
| 列表 | `FutureBuilder` 四种状态(加载中 · 出错 · 空 · 有数据)、json-server GET |
| 详情 | 用 Provider 共享收藏、`Hero` 过渡、AI 建议卡片(预先准备的回答) |
| 添加 · 编辑表单 | `Form` 校验、POST · PATCH、欺骗性设计(dark pattern)示例与诚实版本的对比 |
| 页面 4 · 5 | 留给你换成自己应用页面的空位(`todo_screen.dart`) |

[演示站点](https://hongsw.github.io/gai3008-final-starter/)不需要服务器,使用内存中的列表(`DEMO=true`)运行,所以刷新后会回到初始数据。可以在 ☰ 菜单里亲手切换四种状态、欺骗性设计示例和减弱动态效果(Reduce Motion)。

## 界面一览

下面是 FutureBuilder 的四种状态页面。用户随时都能知道应用此刻在做什么。

<table>
  <tr>
    <td align="center" width="25%"><img src="../docs/screenshots/08_state_loading.png" alt="加载中" width="180"><br><sub>加载中</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/06_state_error.png" alt="出错" width="180"><br><sub>出错 · 重试</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/07_state_empty.png" alt="空列表" width="180"><br><sub>空列表</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/01_list_data.png" alt="有数据" width="180"><br><sub>有数据</sub></td>
  </tr>
</table>

<details>
<summary><b>再看 6 张:写入、状态共享、欺骗性设计页面</b></summary>
<br>

<table>
  <tr>
    <td align="center" width="33%"><img src="../docs/screenshots/03_form_validation.png" alt="表单校验" width="220"><br><sub>表单校验:有空项时无法保存</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05_list_after_post.png" alt="POST 后的列表" width="220"><br><sub>POST 后加入列表</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05b_detail_after_patch.png" alt="PATCH 后的详情" width="220"><br><sub>PATCH 后详情同步更新</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="../docs/screenshots/02_detail_favorite_ai.png" alt="详情中的收藏与 AI 卡片" width="220"><br><sub>详情:收藏与 AI 示例卡片</sub></td>
    <td align="center"><img src="../docs/screenshots/02b_list_shared_favorite.png" alt="共享到列表的收藏" width="220"><br><sub>Provider 共享:列表中的爱心与数量</sub></td>
    <td align="center"><img src="../docs/screenshots/04_form_darkpattern.png" alt="欺骗性设计对比" width="220"><br><sub>欺骗性设计示例与诚实版本</sub></td>
  </tr>
</table>

</details>

---

## 5 分钟上手

准备:Flutter 3.44 及以上,Node.js 18 及以上。

1. 复制到自己的仓库:在 GitHub 页面上方点击 **Use this template** → Create a new repository,然后 `git clone`。
2. 启动服务器(终端 A):运行 `cd server && npm i && npm run mock`,即可在 http://localhost:3000/places 看到数据。
3. 运行应用(终端 B):运行 `flutter pub get && flutter run -d chrome`。也可以在 macOS、Android 模拟器和真机上运行。
4. 三项检查:`flutter analyze && flutter test && flutter build web` 全部通过后再提交。
5. 第一次提交:填写 [docs/goal.md](../docs/goal.md),并在提交信息的最后一行写上 `AI: 도구 / 받아들임 / 고침 / 버림`(工具 / 采纳 / 修改 / 舍弃)。

| 运行目标 | 服务器地址 | 修改方法 |
|---|---|---|
| Chrome · macOS · iOS 模拟器 | `http://localhost:3000` | 默认值 |
| Android 模拟器 | `http://10.0.2.2:3000` | 默认值(自动) |
| 真机(同一 Wi-Fi) | `http://<PC IP>:3000` | `--dart-define=API_BASE=http://192.168.0.10:3000` |
| 不用服务器(演示模式) | 无 | `--dart-define=DEMO=true` |

遇到问题先看 [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md),然后继续 [指南第 1 步](../docs/guide/01-run-structure.md)。

---

## 仓库里有什么

<details>
<summary><b>展开目录结构</b></summary>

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

(目录树中的说明为韩语。)`lib/` 分为 页面 → ViewModel → Repository 三层。`server/` 里是 json-server,`docs/` 里是指南、提示词、学习资料和需要填写的模板。

---

## 文档地图

以下文档均以韩语撰写,可以借助浏览器的翻译功能阅读。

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

(图中的标签为韩语。)

| 文档 | 内容 | 何时查看 |
|---|---|---|
| [docs/guide/README.md](../docs/guide/README.md) | 日程(12/10 → 12/23)、12 项必备要素表、第 1~10 步目录 | 刚开始时,挑选今天要做的步骤时 |
| [docs/guide/01-run-structure.md](../docs/guide/01-run-structure.md) … [10-screens-4-5.md](../docs/guide/10-screens-4-5.md) | 每一步的目标 · 图示 · 核心代码 · 要修改的地方 · 自我检查 · 常见错误 | 做到那一步时 |
| [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) | 症状 → 原因 → 解决方法表(模拟器地址、端口、CORS 等) | 卡住时 |
| [docs/guide/submission-checklist.md](../docs/guide/submission-checklist.md) | 12/23 提交检查清单 + 提交用 README 模板(指南第 4 章的 7 个标题) | 收尾时 |
| [docs/prompts/README.md](../docs/prompts/README.md) | AI 提示词写法、规划 → 实现 → 验证 → 评审的循环、步骤 × 4 类表 | 使用 AI 工具之前 |
| [docs/prompts/step01.md](../docs/prompts/step01.md) … [step10.md](../docs/prompts/step10.md) | 复制粘贴即可用的一次性提示词(每步 4 个) | 和 AI 一起做那一步时 |
| [docs/learn/README.md](../docs/learn/README.md) | 自学地图:12 个主题、各步骤的阅读材料、论文合集 | 想进一步了解为什么这样做时 |
| [docs/learn/lectures/README.md](../docs/learn/lectures/README.md) | 每周课件 PDF(周次 · 主题 · 页数 · 相关步骤表) | 复习课堂内容时,或从各步骤的“回顾课件”进入 |
| [docs/goal.md](../docs/goal.md) · [menu.md](../docs/menu.md) · [progress.md](../docs/progress.md) | 期末计划 · 选择与放弃的扩展 · 每次提交一行记录 | 从第一次提交起,每次提交 |
| [AGENTS.md](../AGENTS.md) | 三项检查后再提交、AI 记录行、禁止改写历史的命令、代码规范 | 把工作交给 AI 编程工具时 |
| [docs/CHANGELOG.md](../docs/CHANGELOG.md) | 模板从第 1 版到第 4 版的变化 | 跟进原始模板的变更时 |

学习资料主题:[Flutter 组件基础](../docs/learn/flutter-basics.md) · [异步与网络](../docs/learn/async-networking.md) · [状态管理](../docs/learn/state-management.md) · [表单与输入校验](../docs/learn/forms-validation.md) · [动效与无障碍](../docs/learn/motion-accessibility.md) · [测试](../docs/learn/testing.md) · [REST 与 json-server](../docs/learn/rest-json-server.md) · [Git 与版本管理](../docs/learn/git-versioning.md) · [与 AI 结对编程](../docs/learn/ai-pair-programming.md) · [欺骗性设计与伦理](../docs/learn/dark-patterns-ethics.md) · [UX 启发式原则](../docs/learn/ux-heuristics.md) · [应用发布](../docs/learn/app-release.md)

---

## 技术栈与基础原则

| 领域 | 使用的技术 | 位置 |
|---|---|---|
| 应用 | Flutter 3.44 · Dart 3 · Material 3 | `lib/` |
| 状态 | `provider` + `ChangeNotifier` | `lib/viewmodels/` |
| 网络 | `http` + `Future` · `async`/`await` | `lib/data/place_repository.dart` |
| 服务器 | json-server 0.17.4(GET · POST · PATCH) | `server/` |
| 测试 | `flutter_test` 组件测试 + 假 Repository | `test/` |
| 部署 | GitHub Actions → GitHub Pages(以演示模式构建) | `.github/workflows/pages.yml` |

代码只使用课上学过的基础知识。外部依赖只有 `provider` 和 `http` 两个。

1. 三层结构:页面不了解服务器,只向 ViewModel 发出请求。与服务器通信的只有 Repository,因此测试和演示模式只需换上另一个 Repository。
2. 状态集中在一处:页面只读取状态,要修改时调用 ViewModel 的方法。状态改变后调用 `notifyListeners()`。
3. 不隐藏四种状态:加载中 · 出错 · 空 · 有数据,每种状态都会显示在页面上。
4. 动效要有理由:只保留一个连接页面间上下文的动画;如果开启了 `MediaQuery.disableAnimations`(减弱动态效果),就照它执行。
5. 先检查再提交:只提交通过 `flutter analyze && flutter test && flutter build web` 的改动,并拆成小提交。不使用改写历史的命令(`--force`、`rebase`、`reset --hard`、`--amend`)。

---

## 与期末指南 v2.3 的关系

本模板已经以可运行的示例形式包含了期末指南 v2.3 的必备要素(5 个页面中至少 3 个可用、Future · async/await、区分 Stateless 与 Stateful、Form 校验、FutureBuilder 四种状态等)。全部 12 项要素及检查方法见 [指南目录中的必备要素表](../docs/guide/README.md)。指南 v2.3 以“与期中的不同之处”列出了期末重点关注的 4 个要素。每个要素在模板中的位置如下。

| 重点 | 在模板中 | 指南 · 学习 |
|---|---|---|
| **① 真正能运行的应用** | 列表 · 详情 · 表单三个页面从 json-server 读取(GET)并写入(POST · PATCH → `server/db.json` 随之变化)。显示加载中 · 出错 · 空 · 有数据四种状态。在详情页点收藏,列表中的爱心也会一起变化(Provider 共享) | [第 2 步](../docs/guide/02-model-repository.md) · [第 3 步](../docs/guide/03-futurebuilder-states.md) · [第 4 步](../docs/guide/04-provider.md) · [第 5 步](../docs/guide/05-form-write.md) · [状态管理](../docs/learn/state-management.md) |
| **② 动画** | 列表 → 详情的一个 `Hero`,以及“为什么要动”的注释;打开 ☰ → 减弱动态效果(Reduce Motion)后,页面不带动画直接切换 | [第 6 步](../docs/guide/06-animation-motion.md) · [动效与无障碍](../docs/learn/motion-accessibility.md) |
| **③ AI 协作** | `AGENTS.md` 规则,每次提交最后一行的 `AI: 도구 / 받아들임 / 고침 / 버림`(工具 / 采纳 / 修改 / 舍弃),应用内的 AI 建议卡片(预先准备的回答) | [第 7 步](../docs/guide/07-ai-collaboration.md) · [提示词](../docs/prompts/README.md) · [与 AI 结对编程](../docs/learn/ai-pair-programming.md) |
| **④ 包含一处欺骗性设计的设计方案** | 打开 ☰ → 欺骗性设计示例后,表单中会并排显示“欺骗性设计示例”(预先勾选的选项)和诚实版本 | [第 8 步](../docs/guide/08-dark-pattern.md) · [欺骗性设计与伦理](../docs/learn/dark-patterns-ethics.md) |

最终提交(12/23,标签 `v2.0`)时,按照 [提交用 README 模板](../docs/guide/submission-checklist.md) 的 7 个标题,把这份 README 改写成你自己应用的报告。

---

## 个人信息注意事项

- 不要把真实姓名 · 学号 · 联系方式写进 README、提交、`docs/`、`server/db.json` 或截图。用户评价请写成“用户 A”这样的形式。
- 不要把 API 密钥或密码放进代码或提交。推送过一次的机密信息即使删除也会留在历史中,请更换密钥。
- 向 AI 工具发送提示词时也一样。先删掉评价原文中的个人信息,再粘贴进去。

## 贡献 · 许可 · 声明

- 发现错误或有改进建议,请在本仓库的 Issues 中留言。选课学生在自己的仓库(模板副本)中工作,不要直接推送到这个原始仓库。
- 本仓库没有单独的开源许可证文件。GAI3008-01 的选课学生可以为期末作业自由复制和修改;如需将文档用于其他用途,请通过 Issues 咨询。
- 每周课件 PDF 是 GAI3008-01 课堂上使用过的资料,现予公开。课件中的外部图片 · 引用保留了原始出处标注。
- 学习资料中外部文档 · 论文 · 视频的版权归各自原作者所有。本仓库只介绍链接和出处。
- 应用中的“AI 生成示例”不会实时调用 AI,显示的是预先准备好的文字。

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
(ⓒ 2026 Baryon Labs · 延世大学 GAI3008-01 教学资料)
