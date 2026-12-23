<div align="center">

# Template khởi đầu Flutter cho đồ án cuối kỳ GAI3008

[한국어](../README.md) · [English](README.en.md) · [日本語](README.ja.md) · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-TW.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · [Português (BR)](README.pt-BR.md) · [Русский](README.ru.md) · [Italiano](README.it.md) · **Tiếng Việt** · [Bahasa Indonesia](README.id.md) · [ไทย](README.th.md) · [Türkçe](README.tr.md) · [العربية](README.ar.md) · [हिन्दी](README.hi.md) · [Polski](README.pl.md) · [Nederlands](README.nl.md) · [Українська](README.uk.md) · [Bahasa Melayu](README.ms.md)

Sao chép bằng **Use this template**, rồi thay dần ứng dụng mẫu "Gachigaja" (같이가자, nghĩa là "Cùng đi nào") bằng ứng dụng của bạn để hoàn thành các yêu cầu bắt buộc của đồ án cuối kỳ GAI3008. Ba màn hình danh sách · chi tiết · biểu mẫu đọc và ghi dữ liệu qua json-server.

[![Flutter](https://img.shields.io/badge/Flutter-3.44-02569B?logo=flutter&logoColor=white)](https://docs.flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Demo](https://img.shields.io/badge/demo-GitHub%20Pages-2ea44f?logo=github)](https://hongsw.github.io/gai3008-final-starter/)
[![Deploy demo site](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml/badge.svg)](https://github.com/hongsw/gai3008-final-starter/actions/workflows/pages.yml)
[![Use this template](https://img.shields.io/badge/Use%20this%20template-238636?logo=github&logoColor=white)](https://github.com/hongsw/gai3008-final-starter/generate)

[Demo](https://hongsw.github.io/gai3008-final-starter/) · [Hướng dẫn dự án cuối kỳ](https://hongsw.github.io/gai3008-final-starter/guide/) · [Bắt đầu trong 5 phút](#bắt-đầu-trong-5-phút) · [Hướng dẫn](../docs/guide/README.md) · [Prompt](../docs/prompts/README.md) · [Tài liệu học tập](../docs/learn/README.md) · [Bài giảng](../docs/learn/lectures/README.md) (tài liệu bằng tiếng Hàn)

<img src="../docs/screenshots/hero.png" alt="Ba màn hình: danh sách · chi tiết · biểu mẫu thêm mới" width="860">

</div>

"Gachigaja" là ứng dụng mẫu để lưu lại những địa điểm bạn muốn cùng nhau ghé thăm. Trong repository tạo từ template, bạn thay dần ứng dụng này bằng ứng dụng giữa kỳ của mình và lần lượt hoàn thành từng yêu cầu bắt buộc của đồ án cuối kỳ. README này tóm tắt cấu trúc repository và vị trí các tài liệu; cách làm từng bước nằm trong [docs/guide/](../docs/guide/README.md) (bằng tiếng Hàn).

Mục lục: [Tính năng](#tính-năng) · [Thư viện màn hình](#thư-viện-màn-hình) · [Bắt đầu trong 5 phút](#bắt-đầu-trong-5-phút) · [Bản đồ tài liệu](#bản-đồ-tài-liệu) · [Công nghệ](#công-nghệ-và-nguyên-tắc-nền-tảng) · [Hướng dẫn cuối kỳ v2.3](#mối-liên-hệ-với-hướng-dẫn-đồ-án-cuối-kỳ-v23) · [Thông tin cá nhân](#lưu-ý-về-thông-tin-cá-nhân)

---

## Tính năng

| Màn hình | Kiến thức nền tảng được minh họa |
|---|---|
| Danh sách | 4 trạng thái của `FutureBuilder` (đang tải · lỗi · trống · có dữ liệu), GET từ json-server |
| Chi tiết | Chia sẻ mục yêu thích bằng Provider, chuyển cảnh `Hero`, thẻ gợi ý AI (câu trả lời soạn sẵn) |
| Biểu mẫu thêm · sửa | Kiểm tra hợp lệ với `Form`, POST · PATCH, so sánh ví dụ dark pattern với phiên bản trung thực |
| Màn hình 4 · 5 | Chỗ trống để thay bằng màn hình của ứng dụng bạn (`todo_screen.dart`) |

[Trang demo](https://hongsw.github.io/gai3008-final-starter/) chạy không cần server, dùng danh sách lưu trong bộ nhớ (`DEMO=true`), nên khi tải lại trang, dữ liệu sẽ trở về như ban đầu. Từ menu ☰, bạn có thể tự bật 4 trạng thái, ví dụ dark pattern và Giảm chuyển động (Reduce Motion).

## Thư viện màn hình

Đây là các màn hình 4 trạng thái của FutureBuilder. Người dùng lúc nào cũng biết ứng dụng đang làm gì.

<table>
  <tr>
    <td align="center" width="25%"><img src="../docs/screenshots/08_state_loading.png" alt="Đang tải" width="180"><br><sub>Đang tải</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/06_state_error.png" alt="Lỗi" width="180"><br><sub>Lỗi · thử lại</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/07_state_empty.png" alt="Danh sách trống" width="180"><br><sub>Danh sách trống</sub></td>
    <td align="center" width="25%"><img src="../docs/screenshots/01_list_data.png" alt="Có dữ liệu" width="180"><br><sub>Có dữ liệu</sub></td>
  </tr>
</table>

<details>
<summary><b>Xem thêm 6 màn hình: ghi dữ liệu, chia sẻ trạng thái, dark pattern</b></summary>
<br>

<table>
  <tr>
    <td align="center" width="33%"><img src="../docs/screenshots/03_form_validation.png" alt="Kiểm tra biểu mẫu" width="220"><br><sub>Kiểm tra biểu mẫu: để trống thì không lưu được</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05_list_after_post.png" alt="Danh sách sau POST" width="220"><br><sub>Sau POST, mục mới được thêm vào danh sách</sub></td>
    <td align="center" width="33%"><img src="../docs/screenshots/05b_detail_after_patch.png" alt="Chi tiết sau PATCH" width="220"><br><sub>Sau PATCH, màn hình chi tiết được cập nhật</sub></td>
  </tr>
  <tr>
    <td align="center"><img src="../docs/screenshots/02_detail_favorite_ai.png" alt="Yêu thích và thẻ AI ở màn hình chi tiết" width="220"><br><sub>Chi tiết: yêu thích và thẻ AI mẫu</sub></td>
    <td align="center"><img src="../docs/screenshots/02b_list_shared_favorite.png" alt="Yêu thích được chia sẻ trong danh sách" width="220"><br><sub>Chia sẻ qua Provider: trái tim và số lượng trong danh sách</sub></td>
    <td align="center"><img src="../docs/screenshots/04_form_darkpattern.png" alt="So sánh dark pattern" width="220"><br><sub>Ví dụ dark pattern và phiên bản trung thực</sub></td>
  </tr>
</table>

</details>

---

## Bắt đầu trong 5 phút

Cần chuẩn bị: Flutter 3.44 trở lên, Node.js 18 trở lên.

1. Sao chép về repository của bạn: nhấn **Use this template** ở phía trên trang GitHub → Create a new repository, rồi `git clone`.
2. Chạy server (terminal A): chạy `cd server && npm i && npm run mock`, dữ liệu sẽ hiện ở http://localhost:3000/places
3. Chạy ứng dụng (terminal B): chạy `flutter pub get && flutter run -d chrome`. Ứng dụng cũng chạy được trên macOS, trình giả lập Android và thiết bị thật.
4. Ba bước kiểm tra: chỉ commit khi `flutter analyze && flutter test && flutter build web` đều qua.
5. Commit đầu tiên: điền [docs/goal.md](../docs/goal.md) và ghi `AI: 도구 / 받아들임 / 고침 / 버림` (công cụ / chấp nhận / sửa lại / bỏ đi) ở dòng cuối của commit message.

| Nơi chạy | Địa chỉ server | Cách thay đổi |
|---|---|---|
| Chrome · macOS · trình giả lập iOS | `http://localhost:3000` | Mặc định |
| Trình giả lập Android | `http://10.0.2.2:3000` | Mặc định (tự động) |
| Thiết bị thật (cùng mạng Wi-Fi) | `http://<PC IP>:3000` | `--dart-define=API_BASE=http://192.168.0.10:3000` |
| Không có server (chế độ demo) | Không có | `--dart-define=DEMO=true` |

Nếu bị kẹt, hãy xem [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) trước. Tiếp theo là [bước 1 của hướng dẫn](../docs/guide/01-run-structure.md).

---

## Bên trong có gì

<details>
<summary><b>Mở cấu trúc thư mục</b></summary>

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

(Phần chú thích trong cây thư mục được viết bằng tiếng Hàn.) `lib/` được chia thành 3 tầng: màn hình → ViewModel → Repository. `server/` chứa json-server, còn `docs/` chứa hướng dẫn, prompt, tài liệu học tập và các biểu mẫu.

---

## Bản đồ tài liệu

Tất cả tài liệu bên dưới đều được viết bằng tiếng Hàn; bạn có thể dùng tính năng dịch của trình duyệt để đọc.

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

(Nhãn trong sơ đồ cũng được viết bằng tiếng Hàn.)

| Tài liệu | Nội dung | Khi nào xem |
|---|---|---|
| [docs/guide/README.md](../docs/guide/README.md) | Lịch trình (12/10 → 12/23), bảng 12 yêu cầu bắt buộc, mục lục bước 1–10 | Khi mới bắt đầu, khi chọn bước sẽ làm hôm nay |
| [docs/guide/01-run-structure.md](../docs/guide/01-run-structure.md) … [10-screens-4-5.md](../docs/guide/10-screens-4-5.md) | Mỗi bước: mục tiêu · hình minh họa · đoạn code chính · chỗ cần sửa · tự kiểm tra · lỗi thường gặp | Khi làm bước đó |
| [docs/guide/troubleshooting.md](../docs/guide/troubleshooting.md) | Bảng triệu chứng → nguyên nhân → cách khắc phục (địa chỉ trình giả lập, cổng, CORS, v.v.) | Khi bị kẹt |
| [docs/guide/submission-checklist.md](../docs/guide/submission-checklist.md) | Checklist nộp bài ngày 12/23 + khung README để nộp (7 mục theo chương 4 của hướng dẫn) | Khi hoàn thiện |
| [docs/prompts/README.md](../docs/prompts/README.md) | Cách viết prompt cho AI, vòng lặp lên kế hoạch → triển khai → kiểm chứng → review, bảng bước × 4 loại | Trước khi dùng công cụ AI |
| [docs/prompts/step01.md](../docs/prompts/step01.md) … [step10.md](../docs/prompts/step10.md) | Prompt one-shot để sao chép và dán (4 prompt cho mỗi bước) | Khi làm bước đó cùng AI |
| [docs/learn/README.md](../docs/learn/README.md) | Bản đồ tự học: 12 chủ đề, tài liệu đọc theo từng bước, tuyển tập bài báo khoa học | Khi muốn hiểu sâu hơn vì sao lại làm như vậy |
| [docs/learn/lectures/README.md](../docs/learn/lectures/README.md) | Bài giảng PDF theo tuần (bảng tuần · chủ đề · số trang · bước liên quan) | Khi xem lại nội dung buổi học, hoặc từ mục "Xem lại bài giảng" ("강의자료 다시 보기") ở mỗi bước |
| [docs/goal.md](../docs/goal.md) · [menu.md](../docs/menu.md) · [progress.md](../docs/progress.md) | Kế hoạch cuối kỳ · phần mở rộng đã chọn và phần bỏ ra · mỗi commit một dòng ghi chép | Từ commit đầu tiên và ở mọi commit |
| [AGENTS.md](../AGENTS.md) | Commit sau ba bước kiểm tra, dòng ghi chép AI, cấm các lệnh viết lại lịch sử, quy tắc code | Khi giao việc cho công cụ lập trình AI |
| [docs/CHANGELOG.md](../docs/CHANGELOG.md) | Template đã thay đổi thế nào qua các lần cập nhật 1–4 | Khi theo dõi thay đổi của template gốc |

Chủ đề tài liệu học tập: [Cơ bản về widget Flutter](../docs/learn/flutter-basics.md) · [Bất đồng bộ và mạng](../docs/learn/async-networking.md) · [Quản lý trạng thái](../docs/learn/state-management.md) · [Biểu mẫu và kiểm tra đầu vào](../docs/learn/forms-validation.md) · [Chuyển động và khả năng tiếp cận](../docs/learn/motion-accessibility.md) · [Kiểm thử](../docs/learn/testing.md) · [REST và json-server](../docs/learn/rest-json-server.md) · [Git và quản lý phiên bản](../docs/learn/git-versioning.md) · [Lập trình cùng AI](../docs/learn/ai-pair-programming.md) · [Dark pattern và đạo đức](../docs/learn/dark-patterns-ethics.md) · [Heuristic UX](../docs/learn/ux-heuristics.md) · [Phát hành ứng dụng](../docs/learn/app-release.md)

---

## Công nghệ và nguyên tắc nền tảng

| Lĩnh vực | Công nghệ sử dụng | Ở đâu |
|---|---|---|
| Ứng dụng | Flutter 3.44 · Dart 3 · Material 3 | `lib/` |
| Trạng thái | `provider` + `ChangeNotifier` | `lib/viewmodels/` |
| Mạng | `http` + `Future` · `async`/`await` | `lib/data/place_repository.dart` |
| Server | json-server 0.17.4 (GET · POST · PATCH) | `server/` |
| Kiểm thử | Widget test với `flutter_test` + Repository giả | `test/` |
| Triển khai | GitHub Actions → GitHub Pages (bản build chế độ demo) | `.github/workflows/pages.yml` |

Code chỉ dùng những kiến thức nền tảng đã học trên lớp. Package bên ngoài chỉ có hai: `provider` và `http`.

1. Cấu trúc 3 tầng: màn hình không biết gì về server, chỉ gửi yêu cầu đến ViewModel. Chỉ có Repository giao tiếp với server, nên khi kiểm thử hoặc ở chế độ demo chỉ cần thay Repository.
2. Trạng thái ở một nơi: màn hình chỉ đọc trạng thái; muốn thay đổi thì gọi phương thức của ViewModel. Khi trạng thái thay đổi thì gọi `notifyListeners()`.
3. Không giấu 4 trạng thái: đang tải · lỗi · trống · có dữ liệu đều hiển thị trên màn hình.
4. Chỉ chuyển động khi có lý do: chỉ có một hoạt ảnh dùng để nối mạch giữa các màn hình, và nếu `MediaQuery.disableAnimations` (Giảm chuyển động) đang bật thì ứng dụng tuân theo.
5. Kiểm tra rồi mới commit: chỉ commit những thay đổi đã qua `flutter analyze && flutter test && flutter build web`, và chia nhỏ từng commit. Không dùng các lệnh viết lại lịch sử (`--force`, `rebase`, `reset --hard`, `--amend`).

---

## Mối liên hệ với Hướng dẫn đồ án cuối kỳ v2.3

Template này đã có sẵn ví dụ chạy được cho các yêu cầu bắt buộc của Hướng dẫn đồ án cuối kỳ v2.3 (ít nhất 3 trong 5 màn hình hoạt động, Future · async/await, phân biệt Stateless · Stateful, kiểm tra hợp lệ với Form, 4 trạng thái của FutureBuilder, v.v.). Toàn bộ 12 yêu cầu và cách kiểm tra nằm trong [bảng yêu cầu bắt buộc ở mục lục hướng dẫn](../docs/guide/README.md). Hướng dẫn v2.3 nêu 4 điểm nhấn của đồ án cuối kỳ dưới mục "những điểm khác so với giữa kỳ". Dưới đây là nơi bạn có thể kiểm tra từng điểm trong template.

| Điểm nhấn | Trong template | Hướng dẫn · học thêm |
|---|---|---|
| **① Ứng dụng thực sự chạy được** | 3 trang danh sách · chi tiết · biểu mẫu đọc (GET) và ghi (POST · PATCH → `server/db.json` thay đổi) qua json-server. Hiển thị 4 trạng thái đang tải · lỗi · trống · có dữ liệu. Nhấn yêu thích ở màn hình chi tiết thì trái tim trong danh sách cũng đổi theo (chia sẻ qua Provider) | [Bước 2](../docs/guide/02-model-repository.md) · [Bước 3](../docs/guide/03-futurebuilder-states.md) · [Bước 4](../docs/guide/04-provider.md) · [Bước 5](../docs/guide/05-form-write.md) · [Quản lý trạng thái](../docs/learn/state-management.md) |
| **② Hoạt ảnh** | Một `Hero` từ danh sách → chi tiết kèm chú thích "vì sao chuyển động"; bật ☰ → Giảm chuyển động (Reduce Motion) thì chuyển màn hình ngay, không có hoạt ảnh | [Bước 6](../docs/guide/06-animation-motion.md) · [Chuyển động và khả năng tiếp cận](../docs/learn/motion-accessibility.md) |
| **③ Cộng tác với AI** | Quy tắc trong `AGENTS.md`, dòng cuối của mọi commit là `AI: 도구 / 받아들임 / 고침 / 버림` (công cụ / chấp nhận / sửa lại / bỏ đi), thẻ gợi ý AI trong ứng dụng (câu trả lời soạn sẵn) | [Bước 7](../docs/guide/07-ai-collaboration.md) · [Prompt](../docs/prompts/README.md) · [Lập trình cùng AI](../docs/learn/ai-pair-programming.md) |
| **④ Thiết kế có một dark pattern** | Bật ☰ → Ví dụ dark pattern thì biểu mẫu hiện song song "ví dụ dark pattern" (lựa chọn được đánh dấu sẵn) và phiên bản trung thực | [Bước 8](../docs/guide/08-dark-pattern.md) · [Dark pattern và đạo đức](../docs/learn/dark-patterns-ethics.md) |

Khi nộp bài cuối cùng (12/23, tag `v2.0`), bạn viết lại README này thành báo cáo về ứng dụng của mình theo 7 mục trong [khung README để nộp](../docs/guide/submission-checklist.md).

---

## Lưu ý về thông tin cá nhân

- Không đưa họ tên thật · mã số sinh viên · thông tin liên lạc vào README, commit, `docs/`, `server/db.json` hay ảnh chụp màn hình. Đánh giá của người dùng hãy ghi kiểu "Người dùng A".
- Không đưa API key · mật khẩu vào code hay commit. Bí mật đã push một lần thì dù xóa đi vẫn còn trong lịch sử, vì vậy hãy đổi key.
- Khi gửi prompt cho công cụ AI cũng vậy. Hãy xóa thông tin cá nhân trong nội dung đánh giá gốc rồi mới dán vào.

## Đóng góp · Giấy phép · Thông báo

- Nếu thấy lỗi hoặc có đề xuất cải tiến, vui lòng để lại trong Issues của repository này. Sinh viên của lớp làm việc trên repository của mình (bản sao từ template) và không push trực tiếp lên repository gốc này.
- Không có tệp giấy phép mã nguồn mở riêng. Sinh viên lớp GAI3008-01 được tự do sao chép và chỉnh sửa để làm đồ án cuối kỳ; nếu muốn dùng lại tài liệu cho mục đích khác, vui lòng hỏi qua Issues.
- Bài giảng PDF theo tuần là tài liệu đã dùng trong lớp GAI3008-01, nay được công khai. Hình ảnh · trích dẫn từ bên ngoài trong bài giảng vẫn giữ nguyên ghi chú nguồn gốc.
- Bản quyền của các tài liệu · bài báo · video bên ngoài trong phần tài liệu học tập thuộc về tác giả gốc. Repository này chỉ giới thiệu liên kết và nguồn.
- "Ví dụ do AI tạo" trong ứng dụng không gọi AI theo thời gian thực mà chỉ hiển thị nội dung đã soạn sẵn.

---

ⓒ 2026 Baryon Labs · 연세대학교 GAI3008-01 교육자료
(ⓒ 2026 Baryon Labs · Tài liệu giảng dạy học phần GAI3008-01, Đại học Yonsei)
