<div align="center">

# แม่แบบเริ่มต้น Flutter สำหรับโปรเจกต์ปลายภาค GAI3008

[한국어](../README.md) · [English](README.en.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (BR)](README.pt-BR.md) · [Русский](README.ru.md) · [Italiano](README.it.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · **ไทย** · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md) · [Polski](README.pl.md) · [Nederlands](README.nl.md) · [Українська](README.uk.md) · [Bahasa Melayu](README.ms.md)

คัดลอกด้วย **Use this template** แล้วค่อย ๆ เปลี่ยนแอปตัวอย่าง "Gachigaja" (같이가자 แปลว่า "ไปด้วยกันเถอะ") ให้เป็นแอปของคุณ พร้อมเติมองค์ประกอบที่ต้องมีของงานปลายภาค GAI3008 ให้ครบ ทั้ง 3 หน้าจอ คือ รายการ · รายละเอียด · ฟอร์ม อ่านและเขียนข้อมูลผ่าน json-server

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://docs.flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Demo](https://img.shields.io/badge/demo-GitHub%20Pages-2ea44f?logo=github)](https://hongsw.github.io/gai3008-final-starter/)
[![Deploy demo site](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml/badge.svg)](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml)
[![Use this template](https://img.shields.io/badge/Use%20this%20template-238636?logo=github&logoColor=white)](https://github.com/hongsw/gai3008-final-starter/generate)

[เดโม](https://hongsw.github.io/gai3008-final-starter/) · [คู่มือโปรเจกต์ปลายภาค](https://hongsw.github.io/gai3008-final-starter/guide/) · [เริ่มต้นใน 5 นาที](#เริ่มต้นใน-5-นาที) · [คู่มือ](../docs/guide/README.md) · [พรอมต์](../docs/prompts/README.md) · [แหล่งเรียนรู้](../docs/learn/README.md) · [สไลด์บรรยาย](../docs/learn/lectures/README.md) (เอกสารเป็นภาษาเกาหลี)

<img src="../docs/screenshots/hero.png" alt="3 หน้าจอ: รายการ · รายละเอียด · ฟอร์มเพิ่ม" width="860">

</div>

"Gachigaja" เป็นแอปตัวอย่างสำหรับเก็บรวบรวมสถานที่ที่อยากไปด้วยกัน ในรีโพของคุณที่สร้างจากแม่แบบนี้ ให้ค่อย ๆ เปลี่ยนแอปนี้เป็นแอปกลางภาคของคุณ แล้วเติมองค์ประกอบที่ต้องมีของงานปลายภาคทีละข้อ README นี้รวบรวมโครงสร้างของรีโพและตำแหน่งของเอกสารไว้ ส่วนวิธีทำทีละขั้นอยู่ที่ [docs/guide/](../docs/guide/README.md) (เอกสารเป็นภาษาเกาหลี)

สารบัญ: [ฟีเจอร์](#ฟีเจอร์) · [แกลเลอรีหน้าจอ](#แกลเลอรีหน้าจอ) · [เริ่มต้นใน 5 นาที](#เริ่มต้นใน-5-นาที) · [แผนที่เอกสาร](#แผนที่เอกสาร) · [เทคโนโลยีที่ใช้](#เทคโนโลยีที่ใช้และหลักพื้นฐาน) · [คู่มือปลายภาค v2.3](#ความสัมพันธ์กับคู่มือโปรเจกต์ปลายภาค-v23) · [ข้อมูลส่วนบุคคล](#ข้อควรระวังเรื่องข้อมูลส่วนบุคคล)

---

## ฟีเจอร์

| หน้าจอ | พื้นฐานที่แสดงให้เห็น |
|---|---|
| รายการ | `FutureBuilder` 4 สถานะ (กำลังโหลด · ข้อผิดพลาด · ว่าง · มีข้อมูล), json-server GET |
| รายละเอียด | แชร์รายการโปรดด้วย Provider, ทรานซิชัน `Hero`, การ์ดคำแนะนำจาก AI (คำตอบที่เตรียมไว้ล่วงหน้า) |
| ฟอร์มเพิ่ม · แก้ไข | ตรวจสอบ `Form`, POST · PATCH, เปรียบเทียบตัวอย่างดาร์กแพทเทิร์นกับเวอร์ชันที่ซื่อตรง |
| หน้าจอ 4 · 5 | ช่องว่างไว้ใส่หน้าจอของแอปคุณแทน (`todo_screen.dart`) |

[เว็บเดโม](https://hongsw.github.io/gai3008-final-starter/) ทำงานโดยไม่มีเซิร์ฟเวอร์ ใช้รายการที่เก็บไว้ในหน่วยความจำ (`DEMO=true`) เมื่อรีเฟรช ข้อมูลจึงกลับเป็นค่าเริ่มต้น จากเมนู ☰ คุณลองเปิด 4 สถานะ ตัวอย่างดาร์กแพทเทิร์น และ "ลดการเคลื่อนไหว" (Reduce Motion) ได้ด้วยตัวเอง

## แกลเลอรีหน้าจอ

นี่คือหน้าจอ 4 สถานะของ FutureBuilder ผู้ใช้จะรู้ได้เสมอว่าแอปกำลังทำอะไรอยู่

<table>
  <tr>
    <td align="center" width="25%"><img src="../docs/screenshots/08_state_loading.png" alt="กำลังโหลด" width="180"><br><sub>กำลังโหลด</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/06_state_error.png" alt="ข้อผิดพลาด" width="180"><br><sub>ข้อผิดพลาด · ลองอีกครั้ง</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/07_state_empty.png" alt="รายการว่าง" width="180"><br><sub>รายการว่าง</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/01_list_data.png" alt="มีข้อมูล" width="180"><br><sub>มีข้อมูล</sub></td>
  </tr>
</table>

<details>
<summary><b>ดูอีก 6 หน้าจอ: การเขียนข้อมูล การแชร์สถานะ และดาร์กแพทเทิร์น</b></summary>
<br>

<table>
  <tr>
    <td align="center" width="33%"><img src="../docs/screenshots/03_form_validation.png" alt="ตรวจสอบฟอร์ม" width="220"><br><sub>ตรวจสอบฟอร์ม: ถ้ามีช่องว่างจะบันทึกไม่ได้</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05_list_after_post.png" alt="รายการหลัง POST" width="220"><br><sub>เพิ่มเข้ารายการหลัง POST</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05b_detail_after_patch.png" alt="รายละเอียดหลัง PATCH" width="220"><br><sub>หน้ารายละเอียดอัปเดตหลัง PATCH</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="../docs/screenshots/02_detail_favorite_ai.png" alt="รายการโปรดและการ์ด AI ในหน้ารายละเอียด" width="220"><br><sub>รายละเอียด: รายการโปรดและการ์ดตัวอย่าง AI</sub></td>
    <td align="center"><img src="../docs/screenshots/02b_list_shared_favorite.png" alt="รายการโปรดที่แชร์มายังหน้ารายการ" width="220"><br><sub>แชร์ด้วย Provider: หัวใจและจำนวนในหน้ารายการ</sub></td>
    <td align="center"><img src="../docs/screenshots/04_form_darkpattern.png" alt="เปรียบเทียบดาร์กแพทเทิร์น" width="220"><br><sub>ตัวอย่างดาร์กแพทเทิร์นกับเวอร์ชันที่ซื่อตรง</sub></td>
  </tr>
</table>

</details>

---

## เริ่มต้นใน 5 นาที

สิ่งที่ต้องมี: Flutter 3.44 ขึ้นไป, Node.js 18 ขึ้นไป

1. คัดลอกเป็นรีโพของคุณ: กด **Use this template** ที่ด้านบนของ GitHub → Create a new repository แล้วจึง `git clone`
2. เปิดเซิร์ฟเวอร์ (เทอร์มินัล A): รัน `cd server && npm i && npm run mock` แล้วจะเห็นข้อมูลที่ http://localhost:3000/places
3. รันแอป (เทอร์มินัล B): รัน `flutter pub get && flutter run -d chrome` จะรันบน macOS, อีมูเลเตอร์ Android หรืออุปกรณ์จริงก็ได้
4. การตรวจสอบ 3 อย่าง: เมื่อ `flutter analyze && flutter test && flutter build web` ผ่านครบทั้งหมดแล้วจึงคอมมิต
5. คอมมิตแรก: กรอก [docs/goal.md](../docs/goal.md) แล้วเขียน `AI: 도구 / 받아들임 / 고침 / 버림` (เครื่องมือ / รับไว้ / แก้ไข / ทิ้ง) ไว้ที่บรรทัดสุดท้ายของข้อความคอมมิต

| เป้าหมายที่รัน | ที่อยู่เซิร์ฟเวอร์ | วิธีเปลี่ยน |
|---|---|---|
| Chrome · macOS · iOS Simulator | `http://localhost:3000` | ค่าเริ่มต้น |
| อีมูเลเตอร์ Android | `http://10.0.2.2:3000` | ค่าเริ่มต้น (อัตโนมัติ) |
| อุปกรณ์จริง (Wi-Fi เดียวกัน) | `http://<PC IP>:3000` | `--dart-define=API_BASE=http://192.168.0.10:3000` |
| ไม่ใช้เซิร์ฟเวอร์ (โหมดเดโม) | ไม่มี | `--dart-define=DEMO=true` |

ถ้าติดปัญหา ให้ดู [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) ก่อน จากนั้นไปต่อที่ [คู่มือขั้นที่ 1](../docs/guide/01-run-structure.md)

---

## สิ่งที่อยู่ข้างใน

<details>
<summary><b>เปิดดูโครงสร้างโฟลเดอร์</b></summary>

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

(คำอธิบายในแผนผังโฟลเดอร์เป็นภาษาเกาหลี) `lib/` แบ่งเป็น 3 ชั้น คือ หน้าจอ → ViewModel → Repository ใน `server/` มี json-server ส่วน `docs/` มีคู่มือ พรอมต์ แหล่งเรียนรู้ และแบบฟอร์ม

---

## แผนที่เอกสาร

เอกสารด้านล่างทั้งหมดเขียนเป็นภาษาเกาหลี หากต้องการ ใช้ฟีเจอร์แปลภาษาของเบราว์เซอร์ช่วยอ่านได้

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

(ป้ายในแผนภาพเป็นภาษาเกาหลี)

| เอกสาร | มีอะไรบ้าง | ควรดูเมื่อไร |
|---|---|---|
| [docs/guide/README.md](../docs/guide/README.md) | กำหนดการ (12/10 → 12/23), ตารางองค์ประกอบที่ต้องมี 12 ข้อ, สารบัญขั้นที่ 1–10 | ตอนเริ่มต้น และตอนเลือกขั้นที่จะทำวันนี้ |
| [docs/guide/01-run-structure.md](../docs/guide/01-run-structure.md) … [10-screens-4-5.md](../docs/guide/10-screens-4-5.md) | เป้าหมาย · ภาพประกอบ · โค้ดหลัก · จุดที่ต้องแก้ · ตรวจสอบด้วยตนเอง · ข้อผิดพลาดที่พบบ่อย ของแต่ละขั้น | ตอนทำขั้นนั้น |
| [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) | ตาราง อาการ → สาเหตุ → วิธีแก้ (ที่อยู่ของอีมูเลเตอร์, พอร์ต, CORS ฯลฯ) | ตอนติดปัญหา |
| [docs/guide/submission-checklist.md](../docs/guide/submission-checklist.md) | เช็กลิสต์การส่งงาน 12/23 + แม่แบบ README สำหรับส่งงาน (สารบัญ 7 หัวข้อตามบทที่ 4 ของคู่มือ) | ตอนเก็บงานช่วงสุดท้าย |
| [docs/prompts/README.md](../docs/prompts/README.md) | วิธีเขียนพรอมต์ AI, วงจร วางแผน → ลงมือเขียน → ตรวจสอบ → รีวิว, ตาราง ขั้น × 4 ประเภท | ก่อนใช้เครื่องมือ AI |
| [docs/prompts/step01.md](../docs/prompts/step01.md) … [step10.md](../docs/prompts/step10.md) | พรอมต์แบบ one-shot สำหรับคัดลอกไปวาง (ขั้นละ 4 อัน) | ตอนทำขั้นนั้นร่วมกับ AI |
| [docs/learn/README.md](../docs/learn/README.md) | แผนที่การเรียนรู้ด้วยตนเอง: 12 หัวข้อ, สิ่งที่ควรอ่านในแต่ละขั้น, รวมบทความวิจัย | เมื่ออยากรู้ลึกขึ้นว่าทำไมต้องทำแบบนั้น |
| [docs/learn/lectures/README.md](../docs/learn/lectures/README.md) | สไลด์บรรยายรายสัปดาห์ (PDF) (ตาราง สัปดาห์ · หัวข้อ · จำนวนหน้า · ขั้นที่เกี่ยวข้อง) | ตอนทบทวนเนื้อหาในคลาส และจากส่วน "ทบทวนสไลด์บรรยาย" ของแต่ละขั้น |
| [docs/goal.md](../docs/goal.md) · [menu.md](../docs/menu.md) · [progress.md](../docs/progress.md) | แผนงานปลายภาค · ส่วนขยายที่เลือกและสิ่งที่ตัดออก · บันทึกหนึ่งบรรทัดทุกคอมมิต | ตั้งแต่คอมมิตแรกและทุกคอมมิตหลังจากนั้น |
| [AGENTS.md](../AGENTS.md) | คอมมิตหลังผ่านการตรวจสอบ 3 อย่าง, บรรทัดบันทึก AI, ห้ามใช้คำสั่งที่เขียนประวัติใหม่, กฎการเขียนโค้ด | ตอนมอบงานให้เครื่องมือเขียนโค้ด AI |
| [docs/CHANGELOG.md](../docs/CHANGELOG.md) | แม่แบบเปลี่ยนไปอย่างไรตั้งแต่รอบที่ 1 ถึงรอบที่ 4 | ตอนติดตามการเปลี่ยนแปลงของแม่แบบต้นฉบับ |

หัวข้อในแหล่งเรียนรู้: [พื้นฐานวิดเจ็ตของ Flutter](../docs/learn/flutter-basics.md) · [อะซิงโครนัสและเครือข่าย](../docs/learn/async-networking.md) · [การจัดการสถานะ](../docs/learn/state-management.md) · [ฟอร์มและการตรวจสอบอินพุต](../docs/learn/forms-validation.md) · [โมชันและการเข้าถึง](../docs/learn/motion-accessibility.md) · [การทดสอบ](../docs/learn/testing.md) · [REST และ json-server](../docs/learn/rest-json-server.md) · [Git และการจัดการเวอร์ชัน](../docs/learn/git-versioning.md) · [การเขียนโค้ดร่วมกับ AI](../docs/learn/ai-pair-programming.md) · [ดาร์กแพทเทิร์นและจริยธรรม](../docs/learn/dark-patterns-ethics.md) · [ฮิวริสติก UX](../docs/learn/ux-heuristics.md) · [การเผยแพร่แอป](../docs/learn/app-release.md)

---

## เทคโนโลยีที่ใช้และหลักพื้นฐาน

| ด้าน | สิ่งที่ใช้ | อยู่ที่ไหน |
|---|---|---|
| แอป | Flutter 3.44 · Dart 3 · Material 3 | `lib/` |
| สถานะ | `provider` + `ChangeNotifier` | `lib/viewmodels/` |
| เครือข่าย | `http` + `Future` · `async`/`await` | `lib/data/place_repository.dart` |
| เซิร์ฟเวอร์ | json-server 0.17.4 (GET · POST · PATCH) | `server/` |
| การทดสอบ | widget test ด้วย `flutter_test` + Repository ปลอม | `test/` |
| การดีพลอย | GitHub Actions → GitHub Pages (บิลด์โหมดเดโม) | `.github/workflows/pages.yml` |

โค้ดใช้เฉพาะพื้นฐานที่เรียนในคลาสเท่านั้น แพ็กเกจภายนอกมีแค่สองตัว คือ `provider` และ `http`

1. โครงสร้าง 3 ชั้น: หน้าจอไม่รู้จักเซิร์ฟเวอร์ ทำแค่ส่งคำขอไปที่ ViewModel จุดที่สื่อสารกับเซิร์ฟเวอร์มีเพียง Repository เดียว ในการทดสอบและโหมดเดโมจึงสลับแค่ Repository
2. สถานะอยู่ที่เดียว: หน้าจอแค่อ่านสถานะ เมื่อต้องการเปลี่ยนให้เรียกเมธอดของ ViewModel และเมื่อสถานะเปลี่ยนจะเรียก `notifyListeners()`
3. ไม่ซ่อน 4 สถานะ: สถานะกำลังโหลด · ข้อผิดพลาด · ว่าง · มีข้อมูล ปรากฏบนหน้าจอครบทุกสถานะ
4. เคลื่อนไหวเมื่อมีเหตุผลเท่านั้น: มีแอนิเมชันเพียง 1 อันที่เชื่อมบริบทระหว่างหน้าจอ และถ้า `MediaQuery.disableAnimations` (ลดการเคลื่อนไหว) เปิดอยู่ ก็จะทำตามนั้น
5. ตรวจสอบแล้วจึงคอมมิต: คอมมิตเฉพาะการเปลี่ยนแปลงที่ผ่าน `flutter analyze && flutter test && flutter build web` โดยแบ่งเป็นชิ้นเล็ก ๆ และไม่ใช้คำสั่งที่เขียนประวัติใหม่ (`--force`, `rebase`, `reset --hard`, `--amend`)

---

## ความสัมพันธ์กับคู่มือโปรเจกต์ปลายภาค v2.3

แม่แบบนี้มีองค์ประกอบที่ต้องมีตามคู่มือโปรเจกต์ปลายภาค v2.3 (ทำงานได้อย่างน้อย 3 จาก 5 หน้าจอ, Future · async/await, การแยก Stateless · Stateful, การตรวจสอบ Form, FutureBuilder 4 สถานะ ฯลฯ) อยู่แล้วในรูปตัวอย่างที่รันได้จริง องค์ประกอบทั้ง 12 ข้อและวิธีตรวจสอบอยู่ใน [ตารางองค์ประกอบที่ต้องมีในสารบัญคู่มือ](../docs/guide/README.md) คู่มือ v2.3 ระบุจุดเน้น 4 ข้อของงานปลายภาคไว้ในหัวข้อ "สิ่งที่ต่างจากกลางภาค" ตารางด้านล่างบอกว่าดูแต่ละข้อได้ที่ไหนในแม่แบบ

| จุดเน้น | ในแม่แบบ | คู่มือ · การเรียนรู้ |
|---|---|---|
| **① แอปที่ทำงานได้จริง** | 3 หน้า รายการ · รายละเอียด · ฟอร์ม อ่าน (GET) และเขียน (POST · PATCH → `server/db.json` เปลี่ยน) ผ่าน json-server แสดง 4 สถานะ กำลังโหลด · ข้อผิดพลาด · ว่าง · มีข้อมูล เมื่อกดรายการโปรดในหน้ารายละเอียด หัวใจในหน้ารายการก็เปลี่ยนตาม (แชร์ด้วย Provider) | [ขั้นที่ 2](../docs/guide/02-model-repository.md) · [ขั้นที่ 3](../docs/guide/03-futurebuilder-states.md) · [ขั้นที่ 4](../docs/guide/04-provider.md) · [ขั้นที่ 5](../docs/guide/05-form-write.md) · [การจัดการสถานะ](../docs/learn/state-management.md) |
| **② แอนิเมชัน** | `Hero` 1 อันจากรายการ → รายละเอียด พร้อมคอมเมนต์ "ทำไมถึงเคลื่อนไหว" เมื่อเปิด ☰ → ลดการเคลื่อนไหว (Reduce Motion) จะเปลี่ยนหน้าทันทีโดยไม่มีแอนิเมชัน | [ขั้นที่ 6](../docs/guide/06-animation-motion.md) · [โมชันและการเข้าถึง](../docs/learn/motion-accessibility.md) |
| **③ การทำงานร่วมกับ AI** | กฎใน `AGENTS.md`, บรรทัดสุดท้ายของทุกคอมมิต `AI: 도구 / 받아들임 / 고침 / 버림` (เครื่องมือ / รับไว้ / แก้ไข / ทิ้ง), การ์ดคำแนะนำจาก AI ในแอป (คำตอบที่เตรียมไว้ล่วงหน้า) | [ขั้นที่ 7](../docs/guide/07-ai-collaboration.md) · [พรอมต์](../docs/prompts/README.md) · [การเขียนโค้ดร่วมกับ AI](../docs/learn/ai-pair-programming.md) |
| **④ การออกแบบที่มีดาร์กแพทเทิร์น 1 จุด** | เมื่อเปิด ☰ → ตัวอย่างดาร์กแพทเทิร์น ฟอร์มจะแสดง "ตัวอย่างดาร์กแพทเทิร์น" (ตัวเลือกที่ติ๊กไว้ล่วงหน้า) กับเวอร์ชันที่ซื่อตรงไว้เคียงกัน | [ขั้นที่ 8](../docs/guide/08-dark-pattern.md) · [ดาร์กแพทเทิร์นและจริยธรรม](../docs/learn/dark-patterns-ethics.md) |

ตอนส่งงานจริง (12/23, แท็ก `v2.0`) ให้เขียน README นี้ใหม่เป็นรายงานแอปของคุณ ตามสารบัญ 7 หัวข้อใน [แม่แบบ README สำหรับส่งงาน](../docs/guide/submission-checklist.md)

---

## ข้อควรระวังเรื่องข้อมูลส่วนบุคคล

- อย่าใส่ชื่อจริง · รหัสนักศึกษา · ข้อมูลติดต่อ ลงใน README, คอมมิต, `docs/`, `server/db.json` หรือภาพหน้าจอ รีวิวจากผู้ใช้ให้เขียนแบบ "ผู้ใช้ A"
- อย่าใส่ API key · รหัสผ่าน ในโค้ดหรือคอมมิต ความลับที่พุชไปแล้วครั้งหนึ่งจะยังอยู่ในประวัติแม้จะลบทิ้ง จึงต้องเปลี่ยนคีย์ใหม่
- เมื่อส่งพรอมต์ให้เครื่องมือ AI ก็เช่นกัน ให้ลบข้อมูลส่วนบุคคลในรีวิวต้นฉบับออกก่อนวาง

## การมีส่วนร่วม · สัญญาอนุญาต · ประกาศ

- แจ้งข้อผิดพลาดหรือข้อเสนอแนะได้ที่ Issues ของรีโพนี้ ผู้ลงทะเบียนเรียนให้ทำงานในรีโพของตัวเอง (สำเนาจากแม่แบบ) และไม่พุชเข้ารีโพต้นฉบับนี้โดยตรง
- ไม่มีไฟล์สัญญาอนุญาตโอเพนซอร์สแยกต่างหาก ผู้ลงทะเบียนเรียน GAI3008-01 คัดลอกและแก้ไขเพื่อใช้ทำงานปลายภาคได้อย่างอิสระ หากต้องการนำเอกสารไปใช้เพื่อวัตถุประสงค์อื่น โปรดสอบถามผ่าน Issues
- สไลด์บรรยายรายสัปดาห์ (PDF) เป็นเอกสารที่ใช้ในคลาส GAI3008-01 ซึ่งนำมาเผยแพร่ รูปภาพ · ข้อความอ้างอิงจากภายนอกในสไลด์ยังคงระบุแหล่งที่มาเดิมไว้
- ลิขสิทธิ์ของเอกสาร · บทความวิจัย · วิดีโอภายนอกในแหล่งเรียนรู้เป็นของเจ้าของผลงานแต่ละราย รีโพนี้แนะนำเพียงลิงก์และแหล่งที่มา
- "ตัวอย่างที่ AI สร้าง" ในแอปไม่ได้เรียก AI แบบเรียลไทม์ แต่แสดงข้อความที่เตรียมไว้ล่วงหน้า

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
(ⓒ 2026 Baryon Labs · สื่อการสอนวิชา GAI3008-01 มหาวิทยาลัยยอนเซ)
