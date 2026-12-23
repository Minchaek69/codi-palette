<div align="center">

# Templat Permulaan Flutter untuk Projek Akhir GAI3008

[한국어](../README.md) · [English](README.en.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (BR)](README.pt-BR.md) · [Русский](README.ru.md) · [Italiano](README.it.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md) · [Polski](README.pl.md) · [Nederlands](README.nl.md) · [Українська](README.uk.md) · **Bahasa Melayu**

Salin dengan **Use this template**, kemudian tukar aplikasi contoh "Gachigaja" (같이가자, maksudnya "Jom pergi bersama") sedikit demi sedikit kepada aplikasi anda sambil melengkapkan elemen wajib projek akhir GAI3008. Tiga skrin (senarai · butiran · borang) membaca dan menulis data melalui json-server.

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://docs.flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Demo](https://img.shields.io/badge/demo-GitHub%20Pages-2ea44f?logo=github)](https://hongsw.github.io/gai3008-final-starter/)
[![Deploy demo site](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml/badge.svg)](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml)
[![Use this template](https://img.shields.io/badge/Use%20this%20template-238636?logo=github&logoColor=white)](https://github.com/hongsw/gai3008-final-starter/generate)

[Demo](https://hongsw.github.io/gai3008-final-starter/) · [Panduan projek akhir](https://hongsw.github.io/gai3008-final-starter/guide/) · [Mula dalam 5 minit](#mula-dalam-5-minit) · [Panduan](../docs/guide/README.md) · [Prompt](../docs/prompts/README.md) · [Bahan pembelajaran](../docs/learn/README.md) · [Slaid kuliah](../docs/learn/lectures/README.md) (dokumentasi dalam bahasa Korea)

<img src="../docs/screenshots/hero.png" alt="Tiga skrin: senarai · butiran · borang tambah" width="860">

</div>

"Gachigaja" ialah aplikasi contoh untuk mengumpulkan tempat-tempat yang ingin anda lawati bersama. Dalam repositori yang anda cipta daripada templat, tukar aplikasi ini sedikit demi sedikit kepada aplikasi pertengahan semester anda dan lengkapkan elemen wajib projek akhir satu demi satu. README ini merumuskan susunan repositori dan lokasi dokumen; panduan langkah demi langkah terdapat dalam [docs/guide/](../docs/guide/README.md) (dalam bahasa Korea).

Kandungan: [Ciri-ciri](#ciri-ciri) · [Galeri skrin](#galeri-skrin) · [Mula dalam 5 minit](#mula-dalam-5-minit) · [Peta dokumentasi](#peta-dokumentasi) · [Teknologi](#teknologi-yang-digunakan-dan-prinsip-asas) · [Panduan akhir v2.3](#hubungan-dengan-panduan-projek-akhir-v23) · [Data peribadi](#lindungi-data-peribadi)

---

## Ciri-ciri

| Skrin | Asas yang ditunjukkan |
|---|---|
| Senarai | 4 keadaan `FutureBuilder` (memuatkan · ralat · kosong · data), GET ke json-server |
| Butiran | Kegemaran dikongsi melalui Provider, peralihan `Hero`, kad cadangan AI (jawapan yang disediakan lebih awal) |
| Borang tambah · sunting | Pengesahan `Form`, POST · PATCH, perbandingan contoh dark pattern dengan versi jujur |
| Skrin 4 · 5 | Ruang kosong untuk digantikan dengan skrin aplikasi anda (`todo_screen.dart`) |

[Laman demo](https://hongsw.github.io/gai3008-final-starter/) berjalan tanpa pelayan menggunakan senarai dalam memori (`DEMO=true`), jadi data kembali seperti asal apabila halaman dimuat semula. Daripada menu ☰, anda boleh menghidupkan sendiri 4 keadaan, contoh dark pattern dan Kurangkan Gerakan (Reduce Motion).

## Galeri skrin

Berikut ialah skrin 4 keadaan FutureBuilder. Pengguna sentiasa tahu apa yang sedang dilakukan oleh aplikasi.

<table>
  <tr>
    <td align="center" width="25%"><img src="../docs/screenshots/08_state_loading.png" alt="Memuatkan" width="180"><br><sub>Memuatkan</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/06_state_error.png" alt="Ralat" width="180"><br><sub>Ralat · cuba semula</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/07_state_empty.png" alt="Senarai kosong" width="180"><br><sub>Senarai kosong</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/01_list_data.png" alt="Data" width="180"><br><sub>Data</sub></td>
  </tr>
</table>

<details>
<summary><b>Lihat 6 lagi skrin: penulisan data, perkongsian keadaan, dark pattern</b></summary>
<br>

<table>
  <tr>
    <td align="center" width="33%"><img src="../docs/screenshots/03_form_validation.png" alt="Pengesahan borang" width="220"><br><sub>Pengesahan borang: tidak disimpan jika ada ruangan kosong</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05_list_after_post.png" alt="Senarai selepas POST" width="220"><br><sub>Selepas POST, item ditambah ke senarai</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05b_detail_after_patch.png" alt="Butiran selepas PATCH" width="220"><br><sub>Selepas PATCH, butiran dikemas kini</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="../docs/screenshots/02_detail_favorite_ai.png" alt="Kegemaran dan kad AI dalam butiran" width="220"><br><sub>Butiran: kegemaran dan kad contoh AI</sub></td>
    <td align="center"><img src="../docs/screenshots/02b_list_shared_favorite.png" alt="Kegemaran yang dikongsi dalam senarai" width="220"><br><sub>Perkongsian Provider: ikon hati dan bilangannya dalam senarai</sub></td>
    <td align="center"><img src="../docs/screenshots/04_form_darkpattern.png" alt="Perbandingan dark pattern" width="220"><br><sub>Contoh dark pattern dan versi jujur</sub></td>
  </tr>
</table>

</details>

---

## Mula dalam 5 minit

Keperluan: Flutter 3.44 atau lebih baharu, Node.js 18 atau lebih baharu.

1. Salin ke repositori anda: klik **Use this template** di bahagian atas GitHub → Create a new repository, kemudian `git clone`.
2. Hidupkan pelayan (terminal A): jalankan `cd server && npm i && npm run mock`, dan data boleh dilihat di http://localhost:3000/places
3. Jalankan aplikasi (terminal B): jalankan `flutter pub get && flutter run -d chrome`. Aplikasi juga boleh dijalankan pada macOS, emulator Android dan peranti fizikal.
4. Tiga semakan: buat commit hanya apabila `flutter analyze && flutter test && flutter build web` semuanya lulus.
5. Commit pertama: isi [docs/goal.md](../docs/goal.md) dan tulis `AI: 도구 / 받아들임 / 고침 / 버림` (alat / diterima / diubah / ditolak) pada baris terakhir mesej commit.

| Sasaran | Alamat pelayan | Cara menukar |
|---|---|---|
| Chrome · macOS · simulator iOS | `http://localhost:3000` | Lalai |
| Emulator Android | `http://10.0.2.2:3000` | Lalai (automatik) |
| Peranti fizikal (Wi-Fi yang sama) | `http://<PC IP>:3000` | `--dart-define=API_BASE=http://192.168.0.10:3000` |
| Tanpa pelayan (mod demo) | Tiada | `--dart-define=DEMO=true` |

Jika tersekat, mulakan dengan [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md). Selepas itu, teruskan ke [langkah 1 panduan](../docs/guide/01-run-structure.md).

---

## Apa kandungannya

<details>
<summary><b>Kembangkan struktur folder</b></summary>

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

(Keterangan dalam pepohon folder ditulis dalam bahasa Korea.) `lib/` dibahagikan kepada 3 lapisan: skrin → ViewModel → Repository. `server/` mengandungi json-server, manakala `docs/` mengandungi panduan, prompt, bahan pembelajaran dan borang untuk diisi.

---

## Peta dokumentasi

Semua dokumen di bawah ditulis dalam bahasa Korea; anda boleh menggunakan ciri terjemahan pelayar web untuk membacanya.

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

(Label dalam rajah juga ditulis dalam bahasa Korea.)

| Dokumen | Kandungan | Bila dibaca |
|---|---|---|
| [docs/guide/README.md](../docs/guide/README.md) | Jadual waktu (12/10 → 12/23), jadual 12 elemen wajib, senarai kandungan langkah 1–10 | Ketika mula-mula bermula, ketika memilih langkah untuk hari ini |
| [docs/guide/01-run-structure.md](../docs/guide/01-run-structure.md) … [10-screens-4-5.md](../docs/guide/10-screens-4-5.md) | Bagi setiap langkah: matlamat · gambar rajah · kod utama · bahagian yang perlu diubah · semakan kendiri · kesilapan biasa | Ketika membuat langkah tersebut |
| [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) | Jadual gejala → punca → penyelesaian (alamat emulator, port, CORS dan lain-lain) | Ketika tersekat |
| [docs/guide/submission-checklist.md](../docs/guide/submission-checklist.md) | Senarai semak penyerahan 12/23 + rangka README untuk penyerahan (7 bahagian kandungan daripada bab 4 panduan) | Ketika menyiapkan projek |
| [docs/prompts/README.md](../docs/prompts/README.md) | Cara menulis prompt AI, kitaran perancangan → pelaksanaan → pengesahan → semakan, jadual langkah × 4 jenis | Sebelum menggunakan alat AI |
| [docs/prompts/step01.md](../docs/prompts/step01.md) … [step10.md](../docs/prompts/step10.md) | Prompt one-shot untuk disalin dan ditampal (4 bagi setiap langkah) | Ketika membuat langkah tersebut bersama AI |
| [docs/learn/README.md](../docs/learn/README.md) | Peta pembelajaran kendiri: 12 topik, bahan bacaan mengikut langkah, himpunan kertas kajian | Apabila ingin tahu dengan lebih mendalam sebabnya |
| [docs/learn/lectures/README.md](../docs/learn/lectures/README.md) | Slaid kuliah PDF mengikut minggu (jadual minggu · topik · bilangan halaman · langkah berkaitan) | Ketika mengulang kaji isi kuliah, atau daripada bahagian "Lihat semula slaid kuliah" ("강의자료 다시 보기") dalam setiap langkah |
| [docs/goal.md](../docs/goal.md) · [menu.md](../docs/menu.md) · [progress.md](../docs/progress.md) | Rancangan projek akhir · lanjutan yang dipilih dan yang ditinggalkan · satu baris catatan bagi setiap commit | Dari commit pertama, pada setiap commit |
| [AGENTS.md](../AGENTS.md) | Commit selepas tiga semakan, baris catatan AI, larangan arahan yang menulis semula sejarah, peraturan kod | Ketika menyerahkan kerja kepada alat pengekodan AI |
| [docs/CHANGELOG.md](../docs/CHANGELOG.md) | Bagaimana templat berubah daripada versi pertama hingga keempat | Ketika mengikuti perubahan templat asal |

Topik bahan pembelajaran: [Asas widget Flutter](../docs/learn/flutter-basics.md) · [Tak segerak dan rangkaian](../docs/learn/async-networking.md) · [Pengurusan keadaan](../docs/learn/state-management.md) · [Borang dan pengesahan input](../docs/learn/forms-validation.md) · [Gerakan dan kebolehcapaian](../docs/learn/motion-accessibility.md) · [Ujian](../docs/learn/testing.md) · [REST dan json-server](../docs/learn/rest-json-server.md) · [Git dan versi](../docs/learn/git-versioning.md) · [Pengaturcaraan bersama AI](../docs/learn/ai-pair-programming.md) · [Dark pattern dan etika](../docs/learn/dark-patterns-ethics.md) · [Heuristik UX](../docs/learn/ux-heuristics.md) · [Penerbitan aplikasi](../docs/learn/app-release.md)

---

## Teknologi yang digunakan dan prinsip asas

| Bidang | Yang digunakan | Di mana |
|---|---|---|
| Aplikasi | Flutter 3.44 · Dart 3 · Material 3 | `lib/` |
| Keadaan | `provider` + `ChangeNotifier` | `lib/viewmodels/` |
| Rangkaian | `http` + `Future` · `async`/`await` | `lib/data/place_repository.dart` |
| Pelayan | json-server 0.17.4 (GET · POST · PATCH) | `server/` |
| Ujian | Ujian widget `flutter_test` + Repository palsu | `test/` |
| Pengedaran | GitHub Actions → GitHub Pages (binaan mod demo) | `.github/workflows/pages.yml` |

Kod hanya menggunakan asas yang dipelajari dalam kelas. Pakej luaran hanya dua: `provider` dan `http`.

1. Struktur 3 lapisan: skrin tidak mengetahui apa-apa tentang pelayan dan hanya membuat permintaan kepada ViewModel. Satu-satunya bahagian yang berkomunikasi dengan pelayan ialah Repository, jadi untuk ujian dan mod demo, hanya Repository yang perlu ditukar.
2. Keadaan di satu tempat: skrin hanya membaca keadaan; untuk mengubahnya, skrin memanggil kaedah ViewModel. Apabila keadaan berubah, `notifyListeners()` dipanggil.
3. Jangan sembunyikan 4 keadaan: memuatkan · ralat · kosong · data semuanya dipaparkan pada skrin.
4. Gerakan hanya apabila ada sebabnya: hanya ada satu animasi, iaitu untuk menyambungkan konteks antara skrin, dan jika `MediaQuery.disableAnimations` (Kurangkan Gerakan) dihidupkan, aplikasi mematuhinya.
5. Semak dahulu, kemudian commit: hanya perubahan yang lulus `flutter analyze && flutter test && flutter build web` di-commit, dalam bahagian kecil. Arahan yang menulis semula sejarah (`--force`, `rebase`, `reset --hard`, `--amend`) tidak digunakan.

---

## Hubungan dengan Panduan Projek Akhir v2.3

Templat ini sudah mengandungi elemen wajib Panduan Projek Akhir v2.3 (sekurang-kurangnya 3 daripada 5 skrin berfungsi, Future · async/await, pembezaan Stateless · Stateful, pengesahan Form, 4 keadaan FutureBuilder dan lain-lain) dalam bentuk contoh yang sudah berjalan. Kesemua 12 elemen dan cara menyemaknya terdapat dalam [jadual elemen wajib dalam kandungan panduan](../docs/guide/README.md). Panduan v2.3 menyenaraikan empat penekanan projek akhir sebagai "perbezaan daripada pertengahan semester". Berikut ialah tempat anda boleh menyemak setiap penekanan itu dalam templat.

| Penekanan | Dalam templat | Panduan · pembelajaran |
|---|---|---|
| **① Aplikasi yang benar-benar berjalan** | 3 halaman senarai · butiran · borang membaca (GET) dan menulis (POST · PATCH → `server/db.json` berubah) melalui json-server. Memaparkan 4 keadaan memuatkan · ralat · kosong · data. Menekan kegemaran pada butiran turut menukar ikon hati dalam senarai (perkongsian Provider) | [Langkah 2](../docs/guide/02-model-repository.md) · [Langkah 3](../docs/guide/03-futurebuilder-states.md) · [Langkah 4](../docs/guide/04-provider.md) · [Langkah 5](../docs/guide/05-form-write.md) · [Pengurusan keadaan](../docs/learn/state-management.md) |
| **② Animasi** | Satu `Hero` dari senarai → butiran berserta komen "mengapa ia bergerak"; jika ☰ → Kurangkan Gerakan (Reduce Motion) dihidupkan, peralihan berlaku serta-merta tanpa animasi | [Langkah 6](../docs/guide/06-animation-motion.md) · [Gerakan dan kebolehcapaian](../docs/learn/motion-accessibility.md) |
| **③ Kerjasama dengan AI** | Peraturan `AGENTS.md`, `AI: 도구 / 받아들임 / 고침 / 버림` (alat / diterima / diubah / ditolak) pada baris terakhir setiap commit, kad cadangan AI dalam aplikasi (jawapan yang disediakan lebih awal) | [Langkah 7](../docs/guide/07-ai-collaboration.md) · [Prompt](../docs/prompts/README.md) · [Pengaturcaraan bersama AI](../docs/learn/ai-pair-programming.md) |
| **④ Reka bentuk yang mengandungi satu dark pattern** | Jika ☰ → Contoh dark pattern dihidupkan, borang memaparkan "contoh dark pattern" (pilihan yang sudah ditanda) bersebelahan dengan versi jujur | [Langkah 8](../docs/guide/08-dark-pattern.md) · [Dark pattern dan etika](../docs/learn/dark-patterns-ethics.md) |

Untuk penyerahan akhir (12/23, tag `v2.0`), tulis semula README ini sebagai laporan aplikasi anda mengikut 7 bahagian kandungan dalam [rangka README untuk penyerahan](../docs/guide/submission-checklist.md).

---

## Lindungi data peribadi

- Jangan masukkan nama sebenar · nombor matrik · maklumat perhubungan dalam README, commit, `docs/`, `server/db.json` atau tangkapan skrin. Tulis ulasan pengguna dengan nama seperti "Pengguna A".
- Jangan masukkan kunci API · kata laluan dalam kod atau commit. Rahsia yang pernah di-push akan kekal dalam sejarah walaupun dipadam, jadi tukarlah kunci tersebut.
- Begitu juga apabila menghantar prompt kepada alat AI. Padamkan maklumat peribadi dalam teks asal ulasan sebelum menampalnya.

## Sumbangan · Lesen · Notis

- Sila laporkan ralat atau cadangan penambahbaikan dalam Issues repositori ini. Pelajar kursus bekerja dalam repositori masing-masing (salinan templat) dan tidak push terus ke repositori asal ini.
- Tiada fail lesen sumber terbuka yang berasingan. Pelajar GAI3008-01 bebas menyalin dan mengubah suainya untuk tugasan projek akhir; untuk menggunakan semula dokumen bagi tujuan lain, sila bertanya melalui Issues.
- Slaid kuliah PDF mengikut minggu ialah bahan yang digunakan dalam kelas GAI3008-01 dan kini dikongsi secara terbuka. Imej · petikan luaran dalam slaid dikekalkan bersama penyataan sumber asalnya.
- Hak cipta dokumen · kertas kajian · video luaran dalam bahan pembelajaran adalah milik pencipta asal masing-masing. Repositori ini hanya memperkenalkan pautan dan sumbernya.
- "Contoh janaan AI" dalam aplikasi tidak memanggil AI secara masa nyata, sebaliknya memaparkan teks yang disediakan lebih awal.

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
(ⓒ 2026 Baryon Labs · Bahan kursus GAI3008-01, Universiti Yonsei)
