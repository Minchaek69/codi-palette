<div align="center">

# Template Awal Flutter untuk Proyek Akhir GAI3008

[한국어](../README.md) · [English](README.en.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (BR)](README.pt-BR.md) · [Русский](README.ru.md) · [Italiano](README.it.md) · [Tiếng Việt](README.vi.md) · **Bahasa Indonesia** · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md) · [Polski](README.pl.md) · [Nederlands](README.nl.md) · [Українська](README.uk.md) · [Bahasa Melayu](README.ms.md)

Salin dengan **Use this template**, lalu ubah aplikasi contoh "Gachigaja" (같이가자, artinya "Ayo pergi bersama") sedikit demi sedikit menjadi aplikasi Anda sambil memenuhi elemen wajib proyek akhir GAI3008. Tiga layar (daftar · detail · formulir) membaca dan menulis data ke json-server.

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://docs.flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Demo](https://img.shields.io/badge/demo-GitHub%20Pages-2ea44f?logo=github)](https://hongsw.github.io/gai3008-final-starter/)
[![Deploy demo site](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml/badge.svg)](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml)
[![Use this template](https://img.shields.io/badge/Use%20this%20template-238636?logo=github&logoColor=white)](https://github.com/hongsw/gai3008-final-starter/generate)

[Demo](https://hongsw.github.io/gai3008-final-starter/) · [Panduan proyek akhir](https://hongsw.github.io/gai3008-final-starter/guide/) · [Mulai dalam 5 menit](#mulai-dalam-5-menit) · [Panduan](../docs/guide/README.md) · [Prompt](../docs/prompts/README.md) · [Materi belajar](../docs/learn/README.md) · [Slide kuliah](../docs/learn/lectures/README.md) (dokumentasi dalam bahasa Korea)

<img src="../docs/screenshots/hero.png" alt="Tiga layar: daftar · detail · formulir tambah" width="860">

</div>

"Gachigaja" adalah aplikasi contoh untuk mengumpulkan tempat-tempat yang ingin Anda kunjungi bersama. Di repositori yang Anda buat dari template, ganti aplikasi ini sedikit demi sedikit dengan aplikasi UTS Anda dan penuhi elemen wajib proyek akhir satu per satu. README ini merangkum susunan repositori dan letak dokumen; cara mengerjakannya langkah demi langkah ada di [docs/guide/](../docs/guide/README.md) (dalam bahasa Korea).

Daftar isi: [Fitur](#fitur) · [Galeri layar](#galeri-layar) · [Mulai dalam 5 menit](#mulai-dalam-5-menit) · [Peta dokumentasi](#peta-dokumentasi) · [Stack teknologi](#stack-teknologi-dan-prinsip-dasar) · [Panduan akhir v2.3](#kaitan-dengan-panduan-proyek-akhir-v23) · [Data pribadi](#jaga-data-pribadi)

---

## Fitur

| Layar | Dasar yang diperlihatkan |
|---|---|
| Daftar | 4 status `FutureBuilder` (memuat · error · kosong · data), GET ke json-server |
| Detail | Favorit dibagikan lewat Provider, transisi `Hero`, kartu saran AI (jawaban yang sudah disiapkan) |
| Formulir tambah · ubah | Validasi `Form`, POST · PATCH, perbandingan contoh dark pattern dengan versi jujur |
| Layar 4 · 5 | Tempat kosong untuk diganti dengan layar aplikasi Anda (`todo_screen.dart`) |

[Situs demo](https://hongsw.github.io/gai3008-final-starter/) berjalan tanpa server dengan daftar yang disimpan di memori (`DEMO=true`), jadi data kembali seperti semula saat halaman dimuat ulang. Dari menu ☰ Anda bisa langsung menyalakan 4 status, contoh dark pattern, dan Kurangi Gerakan (Reduce Motion).

## Galeri layar

Berikut layar 4 status FutureBuilder. Pengguna selalu tahu apa yang sedang dikerjakan aplikasi.

<table>
  <tr>
    <td align="center" width="25%"><img src="../docs/screenshots/08_state_loading.png" alt="Memuat" width="180"><br><sub>Memuat</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/06_state_error.png" alt="Error" width="180"><br><sub>Error · coba lagi</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/07_state_empty.png" alt="Daftar kosong" width="180"><br><sub>Daftar kosong</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/01_list_data.png" alt="Data" width="180"><br><sub>Data</sub></td>
  </tr>
</table>

<details>
<summary><b>Lihat 6 layar lagi: menulis data, berbagi status, dark pattern</b></summary>
<br>

<table>
  <tr>
    <td align="center" width="33%"><img src="../docs/screenshots/03_form_validation.png" alt="Validasi formulir" width="220"><br><sub>Validasi formulir: tidak tersimpan jika ada isian kosong</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05_list_after_post.png" alt="Daftar setelah POST" width="220"><br><sub>Setelah POST, item bertambah di daftar</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05b_detail_after_patch.png" alt="Detail setelah PATCH" width="220"><br><sub>Setelah PATCH, detail ikut diperbarui</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="../docs/screenshots/02_detail_favorite_ai.png" alt="Favorit dan kartu AI di detail" width="220"><br><sub>Detail: favorit dan kartu contoh AI</sub></td>
    <td align="center"><img src="../docs/screenshots/02b_list_shared_favorite.png" alt="Favorit yang dibagikan di daftar" width="220"><br><sub>Berbagi lewat Provider: ikon hati dan jumlahnya di daftar</sub></td>
    <td align="center"><img src="../docs/screenshots/04_form_darkpattern.png" alt="Perbandingan dark pattern" width="220"><br><sub>Contoh dark pattern dan versi jujur</sub></td>
  </tr>
</table>

</details>

---

## Mulai dalam 5 menit

Yang perlu disiapkan: Flutter 3.44 ke atas, Node.js 18 ke atas.

1. Salin ke repositori Anda: klik **Use this template** di bagian atas GitHub → Create a new repository, lalu `git clone`.
2. Jalankan server (terminal A): jalankan `cd server && npm i && npm run mock`, lalu data bisa dilihat di http://localhost:3000/places
3. Jalankan aplikasi (terminal B): jalankan `flutter pub get && flutter run -d chrome`. Aplikasi juga bisa dijalankan di macOS, emulator Android, dan perangkat fisik.
4. Tiga pemeriksaan: commit setelah `flutter analyze && flutter test && flutter build web` semuanya lolos.
5. Commit pertama: isi [docs/goal.md](../docs/goal.md) dan tulis `AI: 도구 / 받아들임 / 고침 / 버림` (alat / diterima / diubah / dibuang) di baris terakhir pesan commit.

| Target | Alamat server | Cara mengubah |
|---|---|---|
| Chrome · macOS · simulator iOS | `http://localhost:3000` | Bawaan |
| Emulator Android | `http://10.0.2.2:3000` | Bawaan (otomatis) |
| Perangkat fisik (Wi-Fi yang sama) | `http://<PC IP>:3000` | `--dart-define=API_BASE=http://192.168.0.10:3000` |
| Tanpa server (mode demo) | Tidak ada | `--dart-define=DEMO=true` |

Kalau macet, mulailah dari [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md). Setelah itu, lanjut ke [langkah 1 panduan](../docs/guide/01-run-structure.md).

---

## Apa saja isinya

<details>
<summary><b>Buka struktur folder</b></summary>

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

(Keterangan di dalam pohon folder ditulis dalam bahasa Korea.) `lib/` dibagi menjadi 3 lapisan: layar → ViewModel → Repository. `server/` berisi json-server, sedangkan `docs/` berisi panduan, prompt, materi belajar, dan formulir isian.

---

## Peta dokumentasi

Semua dokumen di bawah ini ditulis dalam bahasa Korea; Anda bisa memakai fitur terjemahan browser untuk membacanya.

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

(Label di dalam diagram juga ditulis dalam bahasa Korea.)

| Dokumen | Isi | Kapan dibaca |
|---|---|---|
| [docs/guide/README.md](../docs/guide/README.md) | Jadwal (12/10 → 12/23), tabel 12 elemen wajib, daftar isi langkah 1–10 | Saat pertama kali mulai, saat memilih langkah yang dikerjakan hari ini |
| [docs/guide/01-run-structure.md](../docs/guide/01-run-structure.md) … [10-screens-4-5.md](../docs/guide/10-screens-4-5.md) | Untuk tiap langkah: tujuan · gambar · kode inti · bagian yang diubah · cek mandiri · kesalahan umum | Saat mengerjakan langkah itu |
| [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) | Tabel gejala → penyebab → solusi (alamat emulator, port, CORS, dll.) | Saat macet |
| [docs/guide/submission-checklist.md](../docs/guide/submission-checklist.md) | Daftar periksa pengumpulan 12/23 + kerangka README untuk pengumpulan (7 bagian daftar isi dari bab 4 panduan) | Saat merampungkan proyek |
| [docs/prompts/README.md](../docs/prompts/README.md) | Cara menulis prompt AI, siklus perencanaan → implementasi → verifikasi → review, tabel langkah × 4 jenis | Sebelum memakai alat AI |
| [docs/prompts/step01.md](../docs/prompts/step01.md) … [step10.md](../docs/prompts/step10.md) | Prompt one-shot untuk disalin dan ditempel (4 per langkah) | Saat mengerjakan langkah itu bersama AI |
| [docs/learn/README.md](../docs/learn/README.md) | Peta belajar mandiri: 12 topik, bacaan per langkah, kumpulan makalah | Saat ingin tahu lebih jauh alasannya |
| [docs/learn/lectures/README.md](../docs/learn/lectures/README.md) | Slide kuliah PDF per minggu (tabel minggu · topik · jumlah halaman · langkah terkait) | Saat mengulang materi kuliah, atau dari bagian "Lihat lagi slide kuliah" ("강의자료 다시 보기") di tiap langkah |
| [docs/goal.md](../docs/goal.md) · [menu.md](../docs/menu.md) · [progress.md](../docs/progress.md) | Rencana proyek akhir · perluasan yang dipilih dan yang dilewati · satu baris catatan per commit | Sejak commit pertama, di setiap commit |
| [AGENTS.md](../AGENTS.md) | Commit setelah tiga pemeriksaan, baris catatan AI, larangan perintah yang menulis ulang riwayat, aturan kode | Saat menyerahkan pekerjaan ke alat coding AI |
| [docs/CHANGELOG.md](../docs/CHANGELOG.md) | Bagaimana template berubah dari revisi ke-1 sampai ke-4 | Saat mengikuti perubahan template asli |

Topik materi belajar: [Dasar widget Flutter](../docs/learn/flutter-basics.md) · [Asinkron dan jaringan](../docs/learn/async-networking.md) · [Manajemen state](../docs/learn/state-management.md) · [Formulir dan validasi input](../docs/learn/forms-validation.md) · [Gerakan dan aksesibilitas](../docs/learn/motion-accessibility.md) · [Pengujian](../docs/learn/testing.md) · [REST dan json-server](../docs/learn/rest-json-server.md) · [Git dan pengelolaan versi](../docs/learn/git-versioning.md) · [Pemrograman berpasangan dengan AI](../docs/learn/ai-pair-programming.md) · [Dark pattern dan etika](../docs/learn/dark-patterns-ethics.md) · [Heuristik UX](../docs/learn/ux-heuristics.md) · [Merilis aplikasi](../docs/learn/app-release.md)

---

## Stack teknologi dan prinsip dasar

| Bidang | Yang dipakai | Di mana |
|---|---|---|
| Aplikasi | Flutter 3.44 · Dart 3 · Material 3 | `lib/` |
| State | `provider` + `ChangeNotifier` | `lib/viewmodels/` |
| Jaringan | `http` + `Future` · `async`/`await` | `lib/data/place_repository.dart` |
| Server | json-server 0.17.4 (GET · POST · PATCH) | `server/` |
| Pengujian | Widget test `flutter_test` + Repository palsu | `test/` |
| Deploy | GitHub Actions → GitHub Pages (build mode demo) | `.github/workflows/pages.yml` |

Kode hanya memakai dasar-dasar yang dipelajari di kelas. Paket eksternalnya hanya dua: `provider` dan `http`.

1. Struktur 3 lapisan: layar tidak tahu-menahu soal server dan hanya meminta ke ViewModel. Satu-satunya bagian yang berkomunikasi dengan server adalah Repository, sehingga untuk pengujian dan mode demo cukup Repository yang ditukar.
2. State di satu tempat: layar hanya membaca state; untuk mengubahnya, layar memanggil method ViewModel. Saat state berubah, panggil `notifyListeners()`.
3. Jangan sembunyikan 4 status: memuat · error · kosong · data semuanya tampil di layar.
4. Gerakan hanya kalau ada alasannya: animasi cukup satu, untuk menyambungkan konteks antarlayar, dan jika `MediaQuery.disableAnimations` (Kurangi Gerakan) aktif, aplikasi mengikutinya.
5. Periksa dulu, baru commit: hanya perubahan yang lolos `flutter analyze && flutter test && flutter build web` yang di-commit, dalam potongan kecil. Perintah yang menulis ulang riwayat (`--force`, `rebase`, `reset --hard`, `--amend`) tidak dipakai.

---

## Kaitan dengan Panduan Proyek Akhir v2.3

Template ini sudah memuat elemen wajib Panduan Proyek Akhir v2.3 (minimal 3 dari 5 layar berfungsi, Future · async/await, pembedaan Stateless · Stateful, validasi Form, 4 status FutureBuilder, dll.) dalam bentuk contoh yang sudah berjalan. Ke-12 elemen beserta cara memeriksanya ada di [tabel elemen wajib pada daftar isi panduan](../docs/guide/README.md). Panduan v2.3 menyebut empat penekanan proyek akhir sebagai "perbedaan dari UTS". Berikut tempat Anda bisa memeriksa tiap penekanan itu di template.

| Penekanan | Di template | Panduan · belajar |
|---|---|---|
| **① Aplikasi yang benar-benar berjalan** | 3 halaman daftar · detail · formulir membaca (GET) dan menulis (POST · PATCH → `server/db.json` berubah) ke json-server. Menampilkan 4 status memuat · error · kosong · data. Menekan favorit di detail juga mengubah ikon hati di daftar (berbagi lewat Provider) | [Langkah 2](../docs/guide/02-model-repository.md) · [Langkah 3](../docs/guide/03-futurebuilder-states.md) · [Langkah 4](../docs/guide/04-provider.md) · [Langkah 5](../docs/guide/05-form-write.md) · [Manajemen state](../docs/learn/state-management.md) |
| **② Animasi** | Satu `Hero` dari daftar → detail dengan komentar "kenapa bergerak"; jika ☰ → Kurangi Gerakan (Reduce Motion) dinyalakan, perpindahan terjadi langsung tanpa animasi | [Langkah 6](../docs/guide/06-animation-motion.md) · [Gerakan dan aksesibilitas](../docs/learn/motion-accessibility.md) |
| **③ Kolaborasi dengan AI** | Aturan `AGENTS.md`, `AI: 도구 / 받아들임 / 고침 / 버림` (alat / diterima / diubah / dibuang) di baris terakhir setiap commit, kartu saran AI di dalam aplikasi (jawaban yang sudah disiapkan) | [Langkah 7](../docs/guide/07-ai-collaboration.md) · [Prompt](../docs/prompts/README.md) · [Pemrograman berpasangan dengan AI](../docs/learn/ai-pair-programming.md) |
| **④ Desain yang memuat satu dark pattern** | Jika ☰ → Contoh dark pattern dinyalakan, formulir menampilkan "contoh dark pattern" (pilihan yang sudah dicentang) berdampingan dengan versi jujur | [Langkah 8](../docs/guide/08-dark-pattern.md) · [Dark pattern dan etika](../docs/learn/dark-patterns-ethics.md) |

Untuk pengumpulan akhir (12/23, tag `v2.0`), tulis ulang README ini menjadi laporan aplikasi Anda sesuai 7 bagian daftar isi di [kerangka README untuk pengumpulan](../docs/guide/submission-checklist.md).

---

## Jaga data pribadi

- Jangan cantumkan nama asli · NIM · kontak di README, commit, `docs/`, `server/db.json`, atau tangkapan layar. Tulis ulasan pengguna dengan sebutan seperti "Pengguna A".
- Jangan taruh API key · kata sandi di kode atau commit. Rahasia yang sudah pernah di-push tetap tersimpan di riwayat meskipun dihapus, jadi gantilah key-nya.
- Begitu juga saat mengirim prompt ke alat AI. Hapus informasi pribadi dari teks asli ulasan sebelum menempelkannya.

## Kontribusi · Lisensi · Pemberitahuan

- Silakan laporkan kesalahan atau usulan perbaikan di Issues repositori ini. Mahasiswa peserta kuliah bekerja di repositori masing-masing (salinan template) dan tidak melakukan push langsung ke repositori asli ini.
- Tidak ada berkas lisensi open source tersendiri. Mahasiswa GAI3008-01 boleh menyalin dan mengubahnya dengan bebas untuk tugas proyek akhir; untuk memakai ulang dokumen ini bagi keperluan lain, silakan bertanya lewat Issues.
- Slide kuliah PDF per minggu adalah materi yang dipakai di kelas GAI3008-01 yang kini dipublikasikan. Gambar · kutipan eksternal di dalam slide tetap mencantumkan sumber aslinya.
- Hak cipta dokumen · makalah · video eksternal di materi belajar tetap milik pembuatnya masing-masing. Repositori ini hanya memperkenalkan tautan dan sumbernya.
- "Contoh buatan AI" di dalam aplikasi tidak memanggil AI secara langsung, melainkan menampilkan teks yang sudah disiapkan sebelumnya.

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
(ⓒ 2026 Baryon Labs · Materi kuliah GAI3008-01, Universitas Yonsei)
