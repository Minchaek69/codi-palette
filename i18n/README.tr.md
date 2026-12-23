<div align="center">

# GAI3008 Final Projesi için Flutter Başlangıç Şablonu

[한국어](../README.md) · [English](README.en.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (BR)](README.pt-BR.md) · [Русский](README.ru.md) · [Italiano](README.it.md) · [Tiếng Việt](README.vi.md) · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md) · **Türkçe** · [العربية](README.ar.md) · [हिन्दी](README.hi.md) · [Polski](README.pl.md) · [Nederlands](README.nl.md) · [Українська](README.uk.md) · [Bahasa Melayu](README.ms.md)

**Use this template** ile kopyalayın, ardından örnek uygulama "Gachigaja"yı (같이가자, anlamı: "Hadi birlikte gidelim") adım adım kendi uygulamanıza dönüştürerek GAI3008 finali için gereken öğeleri tamamlayın. Liste · detay · form olmak üzere üç ekran, verileri json-server üzerinden okur ve yazar.

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://docs.flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Demo](https://img.shields.io/badge/demo-GitHub%20Pages-2ea44f?logo=github)](https://hongsw.github.io/gai3008-final-starter/)
[![Deploy demo site](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml/badge.svg)](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml)
[![Use this template](https://img.shields.io/badge/Use%20this%20template-238636?logo=github&logoColor=white)](https://github.com/hongsw/gai3008-final-starter/generate)

[Demo](https://hongsw.github.io/gai3008-final-starter/) · [Final projesi kılavuzu](https://hongsw.github.io/gai3008-final-starter/guide/) · [5 dakikada başlangıç](#5-dakikada-başlangıç) · [Kılavuz](../docs/guide/README.md) · [Promptlar](../docs/prompts/README.md) · [Öğrenme kaynakları](../docs/learn/README.md) · [Ders slaytları](../docs/learn/lectures/README.md) (dokümanlar Korece)

<img src="../docs/screenshots/hero.png" alt="Liste · detay · ekleme formu: üç ekran" width="860">

</div>

"Gachigaja", birlikte gitmek istediğiniz yerleri bir arada tuttuğunuz örnek bir uygulamadır. Şablondan oluşturduğunuz kendi deponuzda bu uygulamayı adım adım ara sınav uygulamanıza dönüştürür, final için gereken öğeleri tek tek eklersiniz. Bu README depo yapısını ve dokümanların yerini özetler; adım adım nasıl ilerleyeceğiniz ise [docs/guide/](../docs/guide/README.md) (dokümanlar Korece) içinde anlatılır.

İçindekiler: [Özellikler](#özellikler) · [Ekran galerisi](#ekran-galerisi) · [5 dakikada başlangıç](#5-dakikada-başlangıç) · [Doküman haritası](#doküman-haritası) · [Teknoloji yığını](#teknoloji-yığını-ve-temel-ilkeler) · [Final kılavuzu v2.3](#final-proje-kılavuzu-v23-ile-ilişkisi) · [Kişisel veriler](#kişisel-verilere-dikkat)

---

## Özellikler

| Ekran | Gösterdiği temel konular |
|---|---|
| Liste | `FutureBuilder` ile dört durum (yükleniyor · hata · boş · veri), json-server GET |
| Detay | Provider ile paylaşılan favoriler, `Hero` geçişi, AI öneri kartı (önceden hazırlanmış yanıt) |
| Ekleme · düzenleme formu | `Form` doğrulaması, POST · PATCH, dark pattern örneği ile dürüst sürümün karşılaştırması |
| Ekran 4 · 5 | Kendi uygulamanızın ekranlarıyla değiştireceğiniz boş yerler (`todo_screen.dart`) |

[Demo sitesi](https://hongsw.github.io/gai3008-final-starter/) sunucu olmadan, bellekte tutulan bir listeyle (`DEMO=true`) çalışır; bu yüzden sayfayı yenilediğinizde veriler başlangıç hâline döner. ☰ menüsünden dört durumu, dark pattern örneğini ve Hareketi Azalt (Reduce Motion) ayarını kendiniz açıp deneyebilirsiniz.

## Ekran galerisi

FutureBuilder'ın dört durum ekranları. Kullanıcı, uygulamanın o anda ne yaptığını her zaman görebilir.

<table>
  <tr>
    <td align="center" width="25%"><img src="../docs/screenshots/08_state_loading.png" alt="Yükleniyor" width="180"><br><sub>Yükleniyor</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/06_state_error.png" alt="Hata" width="180"><br><sub>Hata · tekrar dene</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/07_state_empty.png" alt="Boş liste" width="180"><br><sub>Boş liste</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/01_list_data.png" alt="Veri" width="180"><br><sub>Veri</sub></td>
  </tr>
</table>

<details>
<summary><b>Yazma, durum paylaşımı ve dark pattern ile ilgili 6 ekran daha</b></summary>
<br>

<table>
  <tr>
    <td align="center" width="33%"><img src="../docs/screenshots/03_form_validation.png" alt="Form doğrulaması" width="220"><br><sub>Form doğrulaması: boş alan varsa kaydedilmez</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05_list_after_post.png" alt="POST sonrası liste" width="220"><br><sub>POST sonrası listeye eklenir</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05b_detail_after_patch.png" alt="PATCH sonrası detay" width="220"><br><sub>PATCH sonrası detaya yansır</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="../docs/screenshots/02_detail_favorite_ai.png" alt="Detayda favori ve AI kartı" width="220"><br><sub>Detay: favori ve AI örnek kartı</sub></td>
    <td align="center"><img src="../docs/screenshots/02b_list_shared_favorite.png" alt="Listeye paylaşılan favori" width="220"><br><sub>Provider paylaşımı: listedeki kalp ve sayı</sub></td>
    <td align="center"><img src="../docs/screenshots/04_form_darkpattern.png" alt="Dark pattern karşılaştırması" width="220"><br><sub>Dark pattern örneği ve dürüst sürüm</sub></td>
  </tr>
</table>

</details>

---

## 5 dakikada başlangıç

Gerekenler: Flutter 3.44 veya üstü, Node.js 18 veya üstü.

1. Kendi deponuza kopyalayın: GitHub sayfasının üstündeki **Use this template** → Create a new repository'ye tıklayın, ardından `git clone` yapın.
2. Sunucuyu başlatın (Terminal A): `cd server && npm i && npm run mock` komutunu çalıştırdığınızda veriler http://localhost:3000/places adresinde görünür.
3. Uygulamayı çalıştırın (Terminal B): `flutter pub get && flutter run -d chrome` komutunu çalıştırın. macOS'ta, Android emülatöründe ve fiziksel cihazda da çalışır.
4. Üç kontrol: `flutter analyze && flutter test && flutter build web` komutlarının hepsi geçtiğinde commit edin.
5. İlk commit: [docs/goal.md](../docs/goal.md) dosyasını doldurun ve commit mesajının son satırına `AI: 도구 / 받아들임 / 고침 / 버림` (araç / kabul edilen / değiştirilen / reddedilen) yazın.

| Çalıştırma hedefi | Sunucu adresi | Nasıl değiştirilir |
|---|---|---|
| Chrome · macOS · iOS Simülatörü | `http://localhost:3000` | Varsayılan |
| Android emülatörü | `http://10.0.2.2:3000` | Varsayılan (otomatik) |
| Fiziksel cihaz (aynı Wi-Fi) | `http://<PC IP>:3000` | `--dart-define=API_BASE=http://192.168.0.10:3000` |
| Sunucusuz (demo modu) | Yok | `--dart-define=DEMO=true` |

Takılırsanız önce [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) dosyasına bakın. Sonraki durak [kılavuzun 1. adımı](../docs/guide/01-run-structure.md).

---

## Neler var

<details>
<summary><b>Klasör yapısını aç</b></summary>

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

(Ağaçtaki açıklamalar Korecedir.) `lib/` ekran → ViewModel → Repository olmak üzere üç katmana ayrılır. `server/` içinde json-server, `docs/` içinde ise kılavuz, promptlar, öğrenme kaynakları ve doldurulacak şablonlar bulunur.

---

## Doküman haritası

Aşağıdaki dokümanların tamamı Korece yazılmıştır; tarayıcınızın çeviri özelliğini kullanabilirsiniz.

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

(Diyagramdaki etiketler Korecedir.)

| Doküman | İçinde ne var | Ne zaman bakılır |
|---|---|---|
| [docs/guide/README.md](../docs/guide/README.md) | Takvim (12/10 → 12/23), 12 zorunlu öğe tablosu, 1–10. adımların içindekiler listesi | İlk başlarken, o gün hangi adımı yapacağınızı seçerken |
| [docs/guide/01-run-structure.md](../docs/guide/01-run-structure.md) … [10-screens-4-5.md](../docs/guide/10-screens-4-5.md) | Her adımın hedefi · şeması · temel kodu · değiştirilecek yerler · öz kontrol · sık yapılan hatalar | O adımı yaparken |
| [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) | Belirti → neden → çözüm tablosu (emülatör adresi, port, CORS vb.) | Takıldığınızda |
| [docs/guide/submission-checklist.md](../docs/guide/submission-checklist.md) | 12/23 teslim kontrol listesi + teslim için README şablonu (kılavuzun 4. bölümündeki 7 başlık) | Son toparlamada |
| [docs/prompts/README.md](../docs/prompts/README.md) | AI promptu yazma yöntemi, planlama → uygulama → doğrulama → gözden geçirme döngüsü, adım × 4 tür tablosu | AI aracını kullanmadan önce |
| [docs/prompts/step01.md](../docs/prompts/step01.md) … [step10.md](../docs/prompts/step10.md) | Kopyalayıp yapıştırılacak tek seferlik promptlar (her adım için 4 tane) | O adımı AI ile yaparken |
| [docs/learn/README.md](../docs/learn/README.md) | Kendi kendine öğrenme haritası: 12 konu, adım adım okumalar, makale derlemesi | Bir şeyin neden öyle yapıldığını daha iyi anlamak istediğinizde |
| [docs/learn/lectures/README.md](../docs/learn/lectures/README.md) | Haftalık ders slaytları PDF (hafta · konu · sayfa sayısı · ilgili adım tablosu) | Ders içeriğini tekrar ederken, her adımdaki "ders slaytlarını yeniden gözden geçir" bölümünden |
| [docs/goal.md](../docs/goal.md) · [menu.md](../docs/menu.md) · [progress.md](../docs/progress.md) | Final planı · seçilen eklentiler ve çıkarılanlar · her commit için tek satırlık kayıt | İlk commit'ten itibaren her commit'te |
| [AGENTS.md](../AGENTS.md) | Üç kontrolden sonra commit, AI kayıt satırı, geçmişi yeniden yazan komutların yasaklanması, kod kuralları | Bir işi AI kodlama aracına bırakırken |
| [docs/CHANGELOG.md](../docs/CHANGELOG.md) | Şablonun 1. sürümden 4. sürüme nasıl değiştiği | Orijinal şablondaki değişiklikleri takip ederken |

Öğrenme kaynağı konuları: [Flutter widget temelleri](../docs/learn/flutter-basics.md) · [Asenkron programlama ve ağ](../docs/learn/async-networking.md) · [Durum yönetimi](../docs/learn/state-management.md) · [Formlar ve girdi doğrulama](../docs/learn/forms-validation.md) · [Hareket ve erişilebilirlik](../docs/learn/motion-accessibility.md) · [Test](../docs/learn/testing.md) · [REST ve json-server](../docs/learn/rest-json-server.md) · [Git ve sürümleme](../docs/learn/git-versioning.md) · [AI ile birlikte kodlama](../docs/learn/ai-pair-programming.md) · [Dark pattern'ler ve etik](../docs/learn/dark-patterns-ethics.md) · [UX sezgiselleri](../docs/learn/ux-heuristics.md) · [Uygulama yayınlama](../docs/learn/app-release.md)

---

## Teknoloji yığını ve temel ilkeler

| Alan | Kullanılan | Nerede |
|---|---|---|
| Uygulama | Flutter 3.44 · Dart 3 · Material 3 | `lib/` |
| Durum | `provider` + `ChangeNotifier` | `lib/viewmodels/` |
| Ağ | `http` + `Future` · `async`/`await` | `lib/data/place_repository.dart` |
| Sunucu | json-server 0.17.4 (GET · POST · PATCH) | `server/` |
| Test | `flutter_test` widget testleri + sahte Repository | `test/` |
| Dağıtım | GitHub Actions → GitHub Pages (demo modu derlemesi) | `.github/workflows/pages.yml` |

Kodda yalnızca derste öğrenilen temel konular kullanılır. Harici paket olarak sadece `provider` ve `http` vardır.

1. Üç katmanlı yapı: Ekranlar sunucuyu bilmez, yalnızca ViewModel'e istek gönderir. Sunucuyla konuşan tek yer Repository olduğu için testlerde ve demo modunda sadece Repository değiştirilir.
2. Durum tek bir yerde: Ekranlar durumu yalnızca okur; değiştirmek gerektiğinde ViewModel metodunu çağırır. Durum değişince `notifyListeners()` çağrılır.
3. Dört durumu gizlememek: Yükleniyor · hata · boş · veri durumlarının hepsi ekranda gösterilir.
4. Hareket yalnızca bir nedeni varsa: Ekranlar arasındaki bağlamı kuran tek bir animasyon vardır; `MediaQuery.disableAnimations` (Hareketi Azalt) açıksa buna uyulur.
5. Kontrol et, sonra commit et: Yalnızca `flutter analyze && flutter test && flutter build web` komutlarından geçen değişiklikler küçük parçalar hâlinde commit edilir. Geçmişi yeniden yazan komutlar (`--force`, `rebase`, `reset --hard`, `--amend`) kullanılmaz.

---

## Final Proje Kılavuzu v2.3 ile ilişkisi

Bu şablon, Final Proje Kılavuzu v2.3'teki zorunlu öğeleri (5 ekrandan en az 3'ünün çalışması, Future · async/await, Stateless · Stateful ayrımı, Form doğrulaması, FutureBuilder dört durumu vb.) halihazırda çalışan örnekler olarak içerir. 12 öğenin tamamı ve nasıl kontrol edileceği [kılavuz içindekiler sayfasındaki zorunlu öğeler tablosunda](../docs/guide/README.md) yer alır. Kılavuz v2.3, "ara sınavdan farklı olanlar" başlığı altında finalin dört vurgusunu sıralar. Her birini şablonun neresinde görebileceğiniz aşağıdadır.

| Vurgu | Şablonda | Kılavuz · öğrenme |
|---|---|---|
| **① Gerçekten çalışan bir uygulama** | Liste · detay · form olmak üzere üç sayfa json-server'dan okur (GET) ve yazar (POST · PATCH → `server/db.json` değişir). Yükleniyor · hata · boş · veri dört durumu gösterilir. Detayda favoriye basınca listedeki kalp de değişir (Provider paylaşımı) | [Adım 2](../docs/guide/02-model-repository.md) · [Adım 3](../docs/guide/03-futurebuilder-states.md) · [Adım 4](../docs/guide/04-provider.md) · [Adım 5](../docs/guide/05-form-write.md) · [Durum yönetimi](../docs/learn/state-management.md) |
| **② Animasyon** | Liste → detay arasında tek bir `Hero` ve "neden hareket ediyor" yorumu; ☰ → Hareketi Azalt (Reduce Motion) açıkken animasyonsuz doğrudan geçiş | [Adım 6](../docs/guide/06-animation-motion.md) · [Hareket ve erişilebilirlik](../docs/learn/motion-accessibility.md) |
| **③ AI ile iş birliği** | `AGENTS.md` kuralları, her commit'in son satırında `AI: 도구 / 받아들임 / 고침 / 버림` (araç / kabul edilen / değiştirilen / reddedilen), uygulama içi AI öneri kartı (önceden hazırlanmış yanıt) | [Adım 7](../docs/guide/07-ai-collaboration.md) · [Promptlar](../docs/prompts/README.md) · [AI ile birlikte kodlama](../docs/learn/ai-pair-programming.md) |
| **④ Bir dark pattern içeren tasarım** | ☰ → dark pattern örneği açıldığında formda "dark pattern örneği" (önceden işaretlenmiş seçenek) ile dürüst sürüm yan yana görünür | [Adım 8](../docs/guide/08-dark-pattern.md) · [Dark pattern'ler ve etik](../docs/learn/dark-patterns-ethics.md) |

Son teslimde (12/23, etiket `v2.0`) bu README'yi [teslim için README şablonundaki](../docs/guide/submission-checklist.md) 7 başlığa göre kendi uygulamanızın raporu olarak yeniden yazarsınız.

---

## Kişisel verilere dikkat

- Gerçek adınızı · öğrenci numaranızı · iletişim bilgilerinizi README'ye, commit'lere, `docs/`, `server/db.json` dosyalarına veya ekran görüntülerine koymayın. Kullanıcı yorumlarını "Kullanıcı A" gibi yazın.
- API anahtarlarını · parolaları koda veya commit'lere koymayın. Bir kez push edilmiş bir sır silinse bile geçmişte kalır; bu durumda anahtarı değiştirin.
- AI aracına prompt gönderirken de aynısı geçerli. Yorumların orijinal metnindeki kişisel bilgileri silip öyle yapıştırın.

## Katkı · Lisans · Bildirimler

- Hata veya iyileştirme önerilerinizi bu deponun Issues bölümüne bırakın. Dersi alan öğrenciler kendi depolarında (şablonun kopyası) çalışır ve bu orijinal depoya doğrudan push etmez.
- Ayrı bir açık kaynak lisans dosyası yoktur. GAI3008-01 öğrencileri final ödevi için serbestçe kopyalayıp değiştirerek kullanabilir; dokümanları başka amaçlarla yeniden kullanmak isterseniz Issues üzerinden sorun.
- Haftalık ders slaytları PDF'leri, GAI3008-01 dersinde kullanılan materyallerin yayımlanmış hâlidir. Slaytlardaki harici görseller · alıntılar orijinal kaynak belirtimleriyle korunmuştur.
- Öğrenme kaynaklarındaki harici doküman · makale · videoların telif hakları her birinin asıl sahiplerine aittir. Bu depo yalnızca bağlantıları ve kaynakları tanıtır.
- Uygulamadaki "AI tarafından üretilmiş örnek" AI'yi gerçek zamanlı olarak çağırmaz; önceden hazırlanmış metni gösterir.

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
(ⓒ 2026 Baryon Labs · Yonsei Üniversitesi GAI3008-01 ders materyali)
