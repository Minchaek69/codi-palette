// 화면 캡처에서 옷이 있는 네모 찾기 + 그 부분만 자르기. AI가 아니라 계산이고, 사진은 어디로도 보내지 않는다.
// 찾는 순서: 화면 바탕색과 다른 덩어리 → 글자 · 버튼은 버림 → 네모난 덩어리는 사진으로 보고
// 그 안의 바탕이 단순하면 옷만, 복잡하면(방 · 모델 사진) 사진 전체를 권한다. 고르는 것은 사람이다.
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'dart:ui' show Rect;

import 'package:http/http.dart' as http;

/// 사진 안의 한 부분 (0~1 비율)
typedef Piece = Rect;

const _timeout = Duration(seconds: 8);
const _maxBytes = 12 * 1024 * 1024;
const _workPixels = 300000; // 찾을 때는 이만큼으로 줄여서 본다 (폰에서도 금방 끝난다)
const _shotPixels = 90000; // 상품 사진 여러 장을 견줄 때는 더 작게
const _mostPieces = 9; // 3×3 목록 화면까지
const _smallest = 0.03; // 화면 넓이의 3%보다 작은 자리는 권하지 않는다
const _margin = 0.04; // 옷 둘레에 남기는 바탕 (긴 변 대비)

/// 옷이 있을 만한 네모. 잘 오려지는 단순한 바탕의 옷이 먼저, 그다음은 큰 것부터.
/// 글자뿐인 화면 · 못 읽는 사진이면 빈 목록
Future<List<Piece>> findPieces(String image) async {
  try {
    final small = await _decode(image, (w, h) {
      return math.sqrt(_workPixels / (w * h));
    });
    if (small == null) return const [];
    final (w, h) = (small.width, small.height);
    final data = await small.toByteData();
    small.dispose();
    if (data == null || math.min(w, h) < 40) return const [];
    return [
      for (final r in _Finder(data.buffer.asUint8List(), w, h).run())
        Rect.fromLTRB(r.left / w, r.top / h, r.right / w, r.bottom / h),
    ];
  } catch (_) {
    return const []; // 깨진 사진 · 막힌 주소 → 사람이 직접 네모를 잡는다
  }
}

/// 한 가지 색 바탕에 옷만 놓은 상품 사진인가 = 깔끔하게 오려진다. 모델 · 방 사진이거나 받지 못하면 false
Future<bool> isPlainShot(String image, {http.Client? client}) async {
  try {
    final small = await _decode(image, client: client, (w, h) {
      return math.sqrt(_shotPixels / (w * h));
    });
    if (small == null) return false;
    final (w, h) = (small.width, small.height);
    final data = await small.toByteData();
    small.dispose();
    if (data == null || math.min(w, h) < 40) return false;
    return _Finder(data.buffer.asUint8List(), w, h).isPlainShot();
  } catch (_) {
    return false; // 막힌 주소(웹의 CORS) · 깨진 사진 · 시간 초과
  }
}

/// 그 부분만 잘라 data:image/png;base64,… 로 (긴 변 [maxSide]까지, 비율 그대로). 못 읽는 사진이면 null.
/// 오리지 못해 자른 사진을 그대로 저장할 때는 [maxSide]를 500쯤으로 줄이면 서버 파일이 커지지 않는다
Future<String?> cropPhoto(
  String image,
  Piece piece, {
  int maxSide = 900,
}) async {
  try {
    final full = await _decode(image, (_, _) => 1);
    if (full == null) return null;
    final area = Rect.fromLTRB(
      (piece.left.clamp(0, 1) * full.width).roundToDouble(),
      (piece.top.clamp(0, 1) * full.height).roundToDouble(),
      (piece.right.clamp(0, 1) * full.width).roundToDouble(),
      (piece.bottom.clamp(0, 1) * full.height).roundToDouble(),
    );
    if (area.width < 1 || area.height < 1) {
      full.dispose();
      return null;
    }
    final scale = math.min(1.0, maxSide / area.longestSide);
    final w = math.max(1, (area.width * scale).round());
    final h = math.max(1, (area.height * scale).round());
    final recorder = ui.PictureRecorder();
    ui.Canvas(recorder).drawImageRect(
      full,
      area,
      Rect.fromLTWH(0, 0, w + 0.0, h + 0.0),
      ui.Paint()..filterQuality = ui.FilterQuality.medium,
    );
    final picture = recorder.endRecording();
    final cut = await picture.toImage(w, h);
    final png = await cut.toByteData(format: ui.ImageByteFormat.png);
    full.dispose();
    picture.dispose();
    cut.dispose();
    if (png == null) return null;
    return 'data:image/png;base64,${base64Encode(png.buffer.asUint8List())}';
  } catch (_) {
    return null;
  }
}

/// 쇼핑몰 상품 사진처럼 한 가지 색으로 깔린 바탕을 투명하게 지운다. 단색이 아니거나 옷과 구분이 안 되면 null.
/// photo_cutout.dart는 투명한 사진을 그 모양 그대로 스티커로 만든다 (모양 검사도 거기서 한다)
Future<String?> clearBackdrop(String image) async {
  try {
    final photo = await _decode(image, (w, h) => 600 / math.max(w, h));
    if (photo == null) return null;
    final (w, h) = (photo.width, photo.height);
    final data = await photo.toByteData();
    photo.dispose();
    if (data == null || math.min(w, h) < 80) return null;
    final rgba = data.buffer.asUint8List();
    if (!_Finder(rgba, w, h).clear()) return null;
    final done = Completer<ui.Image>();
    ui.decodeImageFromPixels(
      rgba,
      w,
      h,
      ui.PixelFormat.rgba8888,
      done.complete,
    );
    final cut = await done.future;
    final png = await cut.toByteData(format: ui.ImageByteFormat.png);
    cut.dispose();
    if (png == null) return null;
    return 'data:image/png;base64,${base64Encode(png.buffer.asUint8List())}';
  } catch (_) {
    return null;
  }
}

// ── 사진 읽기 ──

/// data: 또는 https 사진을 펼친다. [scaleOf]가 1보다 작으면 줄여서
Future<ui.Image?> _decode(
  String image,
  double Function(int w, int h) scaleOf, {
  http.Client? client,
}) async {
  final bytes = image.startsWith('data:image/')
      ? base64Decode(image.substring(image.indexOf(',') + 1))
      : await _download(image, client);
  if (bytes == null) return null;
  final codec = await ui.instantiateImageCodecWithSize(
    await ui.ImmutableBuffer.fromUint8List(bytes),
    getTargetSize: (w, h) {
      final scale = math.min(1.0, scaleOf(w, h));
      return ui.TargetImageSize(
        width: math.max(1, (w * scale).round()),
        height: math.max(1, (h * scale).round()),
      );
    },
  );
  final frame = await codec.getNextFrame();
  codec.dispose();
  return frame.image;
}

/// 상품 사진 주소. 웹에서는 가게가 허락하지 않으면(CORS) 받지 못한다 → null
Future<Uint8List?> _download(String url, http.Client? client) async {
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.isScheme('https')) return null;
  final res = await (client?.get(uri) ?? http.get(uri)).timeout(_timeout);
  final ok = res.statusCode == 200 && res.bodyBytes.length <= _maxBytes;
  return ok ? res.bodyBytes : null;
}

// ── 네모 찾기 ──

typedef _Color = ({double r, double g, double b});

/// 찾은 것: 딱 맞는 네모와, 여백을 줄 때 넘지 말아야 할 둘레 (사진 · 화면).
/// plain = 단순한 바탕 위의 옷이라 잘 오려진다 (false면 방 · 모델 사진 전체)
typedef _Found = ({Rect tight, Rect frame, bool plain});

/// 붙어 있는 픽셀 덩어리 하나. id는 [_Finder._blobs]가 돌려준 지도의 번호
class _Blob {
  _Blob(this.id, int x, int y) : l = x, t = y, r = x + 1, b = y + 1;

  final int id;
  int l, t, r, b; // 감싸는 네모 (r · b는 바로 다음 칸)
  int area = 0;
  int core = 0; // 다른 조각과 합치기 전의 네모 넓이

  int get w => r - l;
  int get h => b - t;
  int get box => w * h;
  Rect get rect => Rect.fromLTRB(l + 0.0, t + 0.0, r + 0.0, b + 0.0);
}

class _Finder {
  _Finder(this.rgba, this.w, this.h) : n = w * h;

  final Uint8List rgba;
  final int w, h, n;
  late final _queue = Int32List(n);
  late final int side = math.min(w, h); // 글자 · 버튼의 크기는 화면 폭에 견준다
  double _plainCards = 0; // 옷이 없는 카드 · 버튼이 차지한 넓이

  List<Rect> run() {
    final (page, share) = _mainColor();
    final whole = Rect.fromLTWH(0, 0, w + 0.0, h + 0.0);
    // 한 가지 색이 넓게 깔려 있지 않으면 화면이 아니라 사진 한 장이다
    final found = [...share < 0.2 ? _inPicture(whole, 0) : _onPage(page)];
    // 로고 · 색상 견본처럼 작은 것은 옷이 아니다. 목록의 상품은 카드 크기로, 나머지는 긴 변으로 견준다
    found.removeWhere((f) {
      final card = _size(f.frame);
      final long = f.tight.longestSide;
      return (card < n * 0.15 ? card : long * long) < n * _smallest;
    });
    // 바탕이 단순해 잘 오려지는 것 먼저, 그다음은 큰 것부터
    found.sort(
      (a, b) => a.plain == b.plain
          ? _size(b.tight).compareTo(_size(a.tight))
          : a.plain
          ? -1
          : 1,
    );
    final out = <Rect>[];
    for (final f in found) {
      // 오릴 때 바탕이 조금 보여야 하므로 둘레를 남긴다
      final r = f.tight
          .inflate(f.tight.longestSide * _margin)
          .intersect(f.frame);
      final again = out.any((o) {
        final both = o.intersect(r);
        return both.width > 0 && both.height > 0 && _size(both) > _size(r) / 2;
      });
      if (!again) out.add(r);
      if (out.length == _mostPieces) break;
    }
    return out;
  }

  static double _size(Rect r) => r.width * r.height;

  /// 네 변이 한 가지 색이고, 그 안에 옷이 (한 켤레면 둘까지) 변에 닿지 않고 크게 있다
  bool isPlainShot() {
    final ring = _edge();
    final wall = _ringColors(ring)?.first;
    if (wall == null) return false;
    final even = ring.where((i) => _differs(i, wall) <= 10).length;
    if (even < ring.length * 0.96) return false;
    final found = _inPicture(Rect.fromLTWH(0, 0, w + 0.0, h + 0.0), 0);
    if (found.isEmpty || found.length > 2) return false;
    final (first, big) = (found.first, _size(found.first.tight) > n * 0.12);
    // 글자 로고는 납작하다
    return big && first.tight.height > h * 0.2 && found.every((f) => f.plain);
  }

  /// 사진의 맨 가장자리 한 줄
  List<int> _edge() => [
    for (var x = 0; x < w; x++) ...[x, n - w + x],
    for (var y = 1; y < h - 1; y++) ...[y * w, y * w + w - 1],
  ];

  // ── 1단계: 화면 ──

  /// 가장 넓게 깔린 색과 그 비율. [only]를 주면 그중 1인 곳만 센다
  (_Color, double) _mainColor([Uint8List? only]) {
    final count = Int32List(1 << 15);
    int bin(int p) =>
        rgba[p] >> 3 << 10 | rgba[p + 1] >> 3 << 5 | rgba[p + 2] >> 3;
    for (var p = 0; p < n * 4; p += 4) {
      if (only == null || only[p >> 2] == 1) count[bin(p)]++;
    }
    var top = 0;
    for (var k = 1; k < count.length; k++) {
      if (count[k] > count[top]) top = k;
    }
    var r = 0, g = 0, b = 0;
    for (var p = 0; p < n * 4; p += 4) {
      if (bin(p) != top || only != null && only[p >> 2] == 0) continue;
      r += rgba[p];
      g += rgba[p + 1];
      b += rgba[p + 2];
    }
    final c = math.max(1, count[top]);
    return ((r: r / c, g: g / c, b: b / c), c / n);
  }

  int _differs(int i, _Color c) {
    final p = i * 4;
    final r = (rgba[p] - c.r).abs(), g = (rgba[p + 1] - c.g).abs();
    return math.max(math.max(r, g), (rgba[p + 2] - c.b).abs()).round();
  }

  List<_Found> _onPage(_Color page) {
    final on = Uint8List(n);
    for (var i = 0; i < n; i++) {
      if (_differs(i, page) > 6) on[i] = 1;
    }
    _dropLines(on);
    final screen = Rect.fromLTWH(0, 0, w + 0.0, h + 0.0);
    bool swallows(_Found f) => _size(f.tight) > n * 0.85;
    var found = _collect(on, screen, 0);
    // 흰 카드가 놓인 베이지 화면처럼 바탕색이 둘 이상이면 화면 전체가 한 덩어리가 된다 → 그 색도 지운다
    for (var turn = 0; turn < 2 && found.any(swallows); turn++) {
      final (other, share) = _mainColor(on);
      if (share < 0.08) break;
      for (var i = 0; i < n; i++) {
        if (_differs(i, other) <= 6) on[i] = 0;
      }
      found = _collect(on, screen, 0);
    }
    return [...found.where((f) => !swallows(f))];
  }

  /// 상품 사이의 얇은 구분선 · 테두리를 지운다 (여러 상품을 한 덩어리로 묶어 버린다)
  void _dropLines(Uint8List on) {
    final from = Uint8List.fromList(on);
    void sweep(int lines, int length, int across, int along) {
      for (var a = 3; a < lines - 3; a++) {
        var run = 0;
        for (var x = 0; x <= length; x++) {
          final i = a * across + x * along;
          // 두께가 2칸을 넘지 않는 곳만 선이다
          final thin =
              x < length &&
              from[i] == 1 &&
              (from[i - across] == 0 || from[i + across] == 0) &&
              (from[i - across * 2] == 0 && from[i + across * 2] == 0);
          if (thin) {
            run++;
            continue;
          }
          for (var k = 1; run > side * 0.12 && k <= run; k++) {
            on[i - k * along] = 0;
          }
          run = 0;
        }
      }
    }

    sweep(h, w, w, 1);
    sweep(w, h, 1, w);
  }

  /// 바탕이 아닌 곳(on)의 덩어리 → 옷 네모. 네모난 덩어리는 사진으로 보고 안을 다시 본다
  List<_Found> _collect(Uint8List on, Rect frame, int depth) {
    final (:id, :blobs) = _blobs(on);
    final out = <_Found>[];
    for (final blob in _join(blobs, id, depth)) {
      if (blob.w < side * 0.07 || blob.h < side * 0.07) continue;
      if (math.max(blob.w, blob.h) < side * 0.13) continue; // 글자 · 아이콘
      if (blob.w > blob.h * 5) continue; // 글줄 · 띠
      if (depth == 0 && blob.core < blob.box * 0.3) continue; // 글자가 모인 줄
      final sheet = depth == 0 && _isSheet(blob, id);
      if (sheet || _isPicture(blob, id)) {
        final same = blob.box > _size(frame) * 0.95 && depth > 0;
        final inside = !same && depth < 3
            ? _inPicture(blob.rect, depth + 1, sheet: sheet)
            : const <_Found>[];
        if (inside.isEmpty) _plainCards += blob.box;
        out.addAll(inside);
      } else if (_isButton(blob, id) || depth == 0 && _isStrip(blob, id)) {
        _plainCards += blob.box;
      } else {
        out.add((tight: blob.rect, frame: frame.deflate(1), plain: true));
      }
    }
    return out;
  }

  /// 네 변이 거의 곧게 채워진 덩어리 = 사진 · 카드 (모서리는 둥글어도 된다)
  bool _isPicture(_Blob k, Int32List id) {
    bool along(int length, int Function(int at, int deep) pixel, int across) {
      final deep = math.max(2, across ~/ 50);
      var hit = 0;
      for (var at = 0; at < length; at++) {
        for (var d = 0; d < deep; d++) {
          if (id[pixel(at, d)] != k.id) continue;
          hit++;
          break;
        }
      }
      return hit > length * 0.85;
    }

    return along(k.w, (x, d) => (k.t + d) * w + k.l + x, k.h) &&
        along(k.w, (x, d) => (k.b - 1 - d) * w + k.l + x, k.h) &&
        along(k.h, (y, d) => (k.t + y) * w + k.l + d, k.w) &&
        along(k.h, (y, d) => (k.t + y) * w + k.r - 1 - d, k.w);
  }

  /// 한 가지 색으로 채운 둥근 버튼 · 동그란 단추
  bool _isButton(_Blob k, Int32List id) =>
      _isBar(k, id) || math.max(k.w, k.h) <= side * 0.22 && _isFlat(k, id);

  /// 옆으로 긴 한 가지 색 = 버튼 · 알림 줄 · 말풍선
  bool _isBar(_Blob k, Int32List id) =>
      k.w > k.h * 2.2 && k.area > k.box * 0.8 && _isFlat(k, id);

  /// 화면 아래 메뉴 · 떠 있는 말풍선 · 색상 견본 줄처럼 납작한 묶음. 신발보다 길고,
  /// 화면 끝에 붙었거나 똑같은 색(그림자 없는 화면의 색)이 많다
  bool _isStrip(_Blob k, Int32List id) =>
      k.w > k.h * 2.6 && (k.b > h - 3 || _mostSame(k, id, 3) > k.area * 0.35);

  /// 화면 끝에서 끝까지 이어진 한 가지 색 = 화면의 또 다른 바탕 (버튼에 가려 네모로 안 보일 때)
  bool _isSheet(_Blob k, Int32List id) =>
      k.l == 0 && k.r == w && (k.t == 0 || k.b == h) && _isFlat(k, id);

  /// 가장 흔한 색 하나가 대부분인가
  bool _isFlat(_Blob k, Int32List id) => _mostSame(k, id, 4) > k.area * 0.75;

  /// 가장 흔한 색의 픽셀 수. 색은 채널마다 [bits]만큼 뭉뚱그려 센다
  int _mostSame(_Blob k, Int32List id, int bits) {
    final count = <int, int>{};
    for (var y = k.t; y < k.b; y++) {
      for (var i = y * w + k.l; i < y * w + k.r; i++) {
        if (id[i] != k.id) continue;
        final p = i * 4;
        final key =
            rgba[p] >> bits << 16 |
            rgba[p + 1] >> bits << 8 |
            rgba[p + 2] >> bits;
        count[key] = (count[key] ?? 0) + 1;
      }
    }
    return count.values.reduce(math.max);
  }

  // ── 2단계: 사진 안 ──

  /// 바탕이 단순한 사진이면 그 안의 옷들, 아니면(방 · 모델 · 무늬) 사진 전체. 글자뿐인 카드면 없음
  List<_Found> _inPicture(Rect r, int depth, {bool sheet = false}) {
    final l = r.left.toInt() + (depth == 0 ? 0 : 2);
    final t = r.top.toInt() + (depth == 0 ? 0 : 2);
    final right = r.right.toInt() - (depth == 0 ? 0 : 2);
    final bottom = r.bottom.toInt() - (depth == 0 ? 0 : 2);
    final (pw, ph) = (right - l, bottom - t);
    if (pw < side * 0.07 || ph < side * 0.07) return const [];
    // 틈 없이 붙여 놓은 사진들은 나눠서 본다
    if (depth < 3) {
      final cut = _seam(l, t, right, bottom);
      if (cut != null) {
        return [
          for (final part in cut) ..._inPicture(part, depth + 1, sheet: sheet),
        ];
      }
    }
    // 배너처럼 납작하거나 작은 사진은 옷이 아니다
    final whole = [
      if (!sheet &&
          math.min(pw, ph) > side * 0.18 &&
          pw < ph * 3 &&
          ph < pw * 3)
        (tight: r, frame: r, plain: false),
    ];

    final ring = [
      for (var x = l; x < right; x++) ...[t * w + x, (bottom - 1) * w + x],
      for (var y = t + 1; y < bottom - 1; y++) ...[
        y * w + l,
        y * w + right - 1,
      ],
    ];
    final walls = _ringColors(ring);
    if (walls == null) return whole;

    // 가장자리에서 시작해 색이 이어지는 곳을 바탕으로 칠한다 (천천히 변하는 그림자는 지나간다)
    final on = Uint8List(n);
    for (var y = t; y < bottom; y++) {
      on.fillRange(y * w + l, y * w + right, 1);
    }
    final wall = _flood(on, ring, walls);
    if (wall < pw * ph * 0.12) return whole;

    final frame = Rect.fromLTRB(l + 0.0, t + 0.0, right + 0.0, bottom + 0.0);
    final cards = _plainCards;
    final found = _collect(on, frame, depth);
    if (found.isEmpty) {
      final known = wall + _plainCards - cards;
      return known < pw * ph * 0.6 ? whole : const [];
    }
    // 거의 꽉 차거나, 여러 조각인데 하나가 세 변에 닿으면 바탕의 일부만 지운 것이다
    final torn = found.any((f) {
      final c = f.tight;
      final touch = [
        c.left - l,
        c.top - t,
        right - c.right,
        bottom - c.bottom,
      ].where((d) => d < 3).length;
      return _size(c) > pw * ph * 0.85 || found.length > 1 && touch > 2;
    });
    // 카펫 무늬처럼 자잘한 조각이 섞여 나와도 그렇다
    final largest = found.map((f) => _size(f.tight)).reduce(math.max);
    final bits = found.where((f) => _size(f.tight) < largest * 0.08).length;
    return torn || bits > 1 || found.length > _mostPieces ? whole : found;
  }

  /// 틈 없이 이어 붙인 사진들 사이의 곧은 경계: 배너와 사진(가로), 2열 · 3열 목록(세로). 있으면 그 양쪽
  List<Rect>? _seam(int l, int t, int r, int b) {
    if (r - l < w * 0.95) return null;
    // from에서 along으로 가는 줄을 사이에 두고 색이 뚜렷이 다른 곳의 비율
    double split(int from, int along, int length, int across) {
      var step = 0;
      for (var k = 0; k < length; k++) {
        final p = (from + k * along - across * 2) * 4, q = p + across * 16;
        final d =
            (rgba[p] - rgba[q]).abs() +
            (rgba[p + 1] - rgba[q + 1]).abs() +
            (rgba[p + 2] - rgba[q + 2]).abs();
        if (d > 24) step++;
      }
      return step / length;
    }

    double row(int y) => split(y * w + l, 1, r - l, w);
    double column(int x) => split(t * w + x, w, b - t, 1);
    Rect part(int l, int t, int r, int b) =>
        Rect.fromLTRB(l + 0.0, t + 0.0, r + 0.0, b + 0.0);

    // 줄무늬 옷처럼 옆줄도 다 다르면 경계가 아니라 무늬다
    for (var y = t + 20; y < b - 20; y++) {
      if (row(y) < 0.88 || row(y - 7) > 0.35 || row(y + 7) > 0.35) continue;
      // 한쪽이 납작한 배너일 때만 떼어 낸다 (방 사진의 바닥선일 수도 있다)
      final big = [
        for (final p in [part(l, t, r, y - 1), part(l, y + 1, r, b)])
          if (p.width < p.height * 2.2) p,
      ];
      if (big.length == 1) return big;
    }
    for (final at in [1 / 2, 1 / 3, 2 / 3]) {
      final middle = (w * at).round();
      for (var x = middle - 2; x <= middle + 2; x++) {
        if (column(x) < 0.8 || column(x - 7) > 0.5 || column(x + 7) > 0.5) {
          continue;
        }
        return [part(l, t, x - 1, b), part(x + 1, t, r, b)];
      }
    }
    return null;
  }

  /// 가장자리의 색들 (벽 · 바닥이면 여러 개). 절반도 정리되지 않으면 null
  List<_Color>? _ringColors(List<int> ring) {
    final groups = <List<double>>[]; // [개수, r 합, g 합, b 합]
    for (final i in ring) {
      List<double>? home;
      for (final g in groups) {
        final c = (r: g[1] / g[0], g: g[2] / g[0], b: g[3] / g[0]);
        if (_differs(i, c) < 16) {
          home = g;
          break;
        }
      }
      if (home == null) {
        if (groups.length > 40) return null; // 어수선한 사진
        groups.add(home = List.filled(4, 0));
      }
      home[0]++;
      home[1] += rgba[i * 4];
      home[2] += rgba[i * 4 + 1];
      home[3] += rgba[i * 4 + 2];
    }
    groups.sort((a, b) => b[0].compareTo(a[0]));
    final main = groups.takeWhile((g) => g[0] > ring.length * 0.12).toList();
    final known = main.fold(0.0, (sum, g) => sum + g[0]);
    if (known < ring.length * 0.55) return null;
    return [
      for (final g in main) (r: g[1] / g[0], g: g[2] / g[0], b: g[3] / g[0]),
    ];
  }

  /// on에서 바탕을 0으로 지우고, 지운 넓이를 돌려준다
  int _flood(Uint8List on, List<int> ring, List<_Color> walls) {
    final ref = Float32List(n * 3); // 따라가며 조금씩 바뀌는 바탕색
    var head = 0, tail = 0;
    void add(int i, double r, double g, double b) {
      final p = i * 4, q = i * 3;
      on[i] = 0;
      ref[q] = r + (rgba[p] - r) * 0.12;
      ref[q + 1] = g + (rgba[p + 1] - g) * 0.12;
      ref[q + 2] = b + (rgba[p + 2] - b) * 0.12;
      _queue[tail++] = i;
    }

    for (final i in ring) {
      if (on[i] == 0) continue;
      for (final c in walls) {
        if (_differs(i, c) > 16) continue;
        final p = i * 4;
        add(i, rgba[p] + 0.0, rgba[p + 1] + 0.0, rgba[p + 2] + 0.0);
        break;
      }
    }
    void step(int from, int i) {
      if (on[i] == 0) return;
      final q = from * 3;
      final c = (r: ref[q], g: ref[q + 1], b: ref[q + 2]);
      if (_differs(i, c) > 9) return;
      if (!walls.any((wall) => _differs(i, wall) < 48)) return;
      add(i, c.r, c.g, c.b);
    }

    while (head < tail) {
      final i = _queue[head++], x = i % w;
      if (x > 0) step(i, i - 1);
      if (x < w - 1) step(i, i + 1);
      if (i >= w) step(i, i - w);
      if (i < n - w) step(i, i + w);
    }
    return tail;
  }

  // ── 단색 바탕 지우기 ──

  /// 바탕 픽셀을 투명하게 바꾼다. 자신이 없으면 false
  bool clear() {
    final ring = _edge();
    final wall = _ringColors(ring)?.first;
    if (wall == null) return false;
    final even = ring.where((i) => _differs(i, wall) <= 6).length;
    if (even < ring.length * 0.75) return false;

    // 더 까다롭게 · 더 너그럽게 지운 결과가 많이 다르면 옷이 바탕과 닮은 것이다 (흰 바탕의 흰 옷)
    final tight = _spread(ring, wall, 5), loose = _spread(ring, wall, 14);
    final on = _spread(ring, wall, 8);
    int left(Uint8List m) => m.fold(0, (sum, v) => sum + v);
    final garment = left(on);
    if (garment < n * 0.04 || left(loose) < left(tight) * 0.84) return false;

    // 바닥에 번진 그림자: 색기 없이 어두워지기만 하고, 한 칸마다 조금씩만 변한다
    final bare = _spread(ring, wall, 8, shadow: true);
    final peeled = left(bare) > garment * 0.75 ? bare : on;

    // 가방 손잡이 안처럼 갇힌 바탕: 바탕색과 똑같고 넓을 때만 (흰 무늬는 남긴다)
    final same = Uint8List(n);
    for (var i = 0; i < n; i++) {
      if (peeled[i] == 1 && _differs(i, wall) <= 3) same[i] = 1;
    }
    final (:id, :blobs) = _blobs(same);
    for (var i = 0; i < n; i++) {
      final hole = id[i] > 0 && blobs[id[i] - 1].area > n * 0.006;
      if (peeled[i] == 0 || hole) rgba.fillRange(i * 4, i * 4 + 4, 0);
    }
    return true;
  }

  /// 가장자리에서 [wall]과 닮은 곳을 따라 0으로 지운 지도 (1 = 남은 곳)
  Uint8List _spread(
    List<int> ring,
    _Color wall,
    int tolerance, {
    bool shadow = false,
  }) {
    final on = Uint8List(n)..fillRange(0, n, 1);
    var head = 0, tail = 0;
    void add(int i) {
      on[i] = 0;
      _queue[tail++] = i;
    }

    bool shaded(int from, int i) {
      final p = i * 4, q = from * 4;
      final r = wall.r - rgba[p], g = wall.g - rgba[p + 1];
      final b = wall.b - rgba[p + 2];
      final light = math.min(r, math.min(g, b));
      final dark = math.max(r, math.max(g, b));
      return light > 0 &&
          dark < 90 &&
          dark - light < 8 &&
          (rgba[p] - rgba[q]).abs() <= 5 &&
          (rgba[p + 1] - rgba[q + 1]).abs() <= 5;
    }

    for (final i in ring) {
      if (on[i] == 1 && _differs(i, wall) <= tolerance) add(i);
    }
    void step(int from, int i) {
      if (on[i] == 0) return;
      if (_differs(i, wall) <= tolerance || shadow && shaded(from, i)) add(i);
    }

    while (head < tail) {
      final i = _queue[head++], x = i % w;
      if (x > 0) step(i, i - 1);
      if (x < w - 1) step(i, i + 1);
      if (i >= w) step(i, i - w);
      if (i < n - w) step(i, i + w);
    }
    return on;
  }

  // ── 덩어리 ──

  /// on == 1인 덩어리마다 번호를 붙인다. 대각선도 이어진 것으로 본다
  ({Int32List id, List<_Blob> blobs}) _blobs(Uint8List on) {
    final id = Int32List(n), blobs = <_Blob>[];
    for (var s = 0; s < n; s++) {
      if (on[s] == 0 || id[s] != 0) continue;
      final blob = _Blob(blobs.length + 1, s % w, s ~/ w);
      blobs.add(blob);
      var head = 0, tail = 0;
      id[s] = blob.id;
      _queue[tail++] = s;
      while (head < tail) {
        final i = _queue[head++], x = i % w, y = i ~/ w;
        if (x < blob.l) blob.l = x;
        if (x >= blob.r) blob.r = x + 1;
        if (y >= blob.b) blob.b = y + 1;
        for (var dy = -1; dy <= 1; dy++) {
          if (y + dy < 0 || y + dy >= h) continue;
          for (var dx = -1; dx <= 1; dx++) {
            if (x + dx < 0 || x + dx >= w) continue;
            final j = i + dy * w + dx;
            if (on[j] == 0 || id[j] != 0) continue;
            id[j] = blob.id;
            _queue[tail++] = j;
          }
        }
      }
      blob.area = tail;
    }
    return (id: id, blobs: blobs);
  }

  /// 네모가 겹치거나 바로 옆인 조각은 한 벌로 (흰 옷의 몸통과 소매). 글자끼리는 잇지 않는다
  List<_Blob> _join(List<_Blob> blobs, Int32List id, int depth) {
    final big = [
      for (final k in blobs)
        // 속이 빈 덩어리는 옷이 아니라 카드의 테두리 · 그림자 자국이다
        if (math.max(k.w, k.h) > side * 0.04 && k.area > k.box * 0.12) k,
    ]..sort((a, b) => b.box.compareTo(a.box));
    for (final k in big) {
      k.core = k.box;
    }
    final pictures = {
      for (final k in big)
        // 나란한 사진은 따로 보고, 화면의 버튼은 옆의 옷에 붙이지 않는다
        if (_isPicture(k, id) || depth == 0 && _isBar(k, id)) k.id,
    };
    for (var i = 0; i < big.length; i++) {
      final a = big[i];
      if (math.min(a.w, a.h) < side * 0.07) continue;
      if (pictures.contains(a.id)) continue;
      for (var j = i + 1; j < big.length; j++) {
        final b = big[j];
        // 사진 위에 얹은 작은 아이콘은 옷의 네모를 넓히지 않는다
        if (b.area < a.area * 0.04 || pictures.contains(b.id)) continue;
        final both = a.rect.inflate(1).intersect(b.rect);
        final near =
            both.width > 0 &&
            both.height > 0 &&
            (both.width > b.w * 0.5 || both.height > b.h * 0.5);
        if (!near && !_isPair(a, b, id, depth > 0 ? 0.2 : 0.12)) continue;
        a.l = math.min(a.l, b.l);
        a.t = math.min(a.t, b.t);
        a.r = math.max(a.r, b.r);
        a.b = math.max(a.b, b.b);
        a.area += b.area;
        big.removeAt(j);
        j = i; // 넓어졌으니 다시 견준다
      }
    }
    return big;
  }

  /// 신발 · 장갑 한 켤레: 바로 옆에 나란하고, 크기와 색이 거의 같다
  bool _isPair(_Blob a, _Blob b, Int32List id, double gap) {
    final small = math.min(a.area, b.area), large = math.max(a.area, b.area);
    if (small < large * 0.75 || math.min(b.w, b.h) < side * 0.07) return false;
    if ((a.h - b.h).abs() > a.h * 0.2 || (a.t - b.t).abs() > a.h * 0.2) {
      return false;
    }
    final apart = math.max(a.l, b.l) - math.min(a.r, b.r);
    if (apart > math.min(a.w, b.w) * gap || a.h < a.w) return false;
    final (ca, cb) = (_average(a, id), _average(b, id));
    return (ca.r - cb.r).abs() + (ca.g - cb.g).abs() + (ca.b - cb.b).abs() < 36;
  }

  _Color _average(_Blob k, Int32List id) {
    var r = 0, g = 0, b = 0, count = 0;
    for (var y = k.t; y < k.b; y++) {
      for (var i = y * w + k.l; i < y * w + k.r; i++) {
        if (id[i] != k.id) continue;
        r += rgba[i * 4];
        g += rgba[i * 4 + 1];
        b += rgba[i * 4 + 2];
        count++;
      }
    }
    return (r: r / count, g: g / count, b: b / count);
  }
}
