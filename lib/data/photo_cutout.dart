// 사진에서 옷만 오려 스티커 만들기 — 가장자리에서 시작해 바탕색을 따라 안쪽으로 지워 간다.
// AI가 아니라 단순 계산이라 단순한 벽 · 바닥에서만 된다. 조금이라도 의심스러우면 null을 돌려주고
// 원본 사진을 그대로 쓴다: 잘못 오린 옷이 오리지 않은 옷보다 훨씬 보기 싫다.
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:http/http.dart' as http;

const _timeout = Duration(seconds: 8);
const _maxBytes = 12 * 1024 * 1024;
const _workSide = 600; // 계산할 때 사진의 긴 변
const _stickerSide = 420; // 결과의 긴 변
const _outline = 0.03; // 흰 테두리 두께 (옷의 긴 변 대비)

/// 스티커 표시는 mime 뒤에 붙인다. 'data:image/' 시작과 ',' 뒤 base64는 그대로라 다른 코드가 몰라도 된다.
const _mark = 'data:image/png;sticker=1;base64,';

/// 우리가 오린 스티커인가 (올린 PNG는 이 표시가 없다)
bool isSticker(String image) => image.startsWith(_mark);

/// 옷 사진의 바탕을 지워 흰 테두리 스티커로 만든다. 자신이 없으면 null (원본을 그대로 쓴다)
Future<String?> stickerOf(String image) async {
  if (isSticker(image)) return image;
  try {
    final photo = await _read(image);
    if (photo == null) return null;
    final cut = _Cut(photo);
    return cut.run() ? await _bake(photo, cut) : null;
  } catch (_) {
    return null; // 깨진 사진 · 막힌 주소 · 시간 초과
  }
}

// ── 사진 읽기 ──

typedef _Photo = ({Uint8List rgba, int width, int height});

/// 사진 → 긴 변 600px로 줄인 픽셀 (투명한 곳은 투명하게 남는다)
Future<_Photo?> _read(String image) async {
  final bytes = image.startsWith('data:image/')
      ? base64Decode(image.substring(image.indexOf(',') + 1))
      : await _download(image);
  if (bytes == null) return null;
  final codec = await ui.instantiateImageCodecWithSize(
    await ui.ImmutableBuffer.fromUint8List(bytes),
    getTargetSize: (w, h) {
      final scale = math.min(1, _workSide / math.max(w, h));
      return ui.TargetImageSize(
        width: math.max(1, (w * scale).round()),
        height: math.max(1, (h * scale).round()),
      );
    },
  );
  final frame = (await codec.getNextFrame()).image;
  final data = await frame.toByteData();
  final (width, height) = (frame.width, frame.height);
  frame.dispose();
  codec.dispose();
  if (data == null || math.min(width, height) < 80) return null;
  // 맨 바깥 3px은 액자선이나 번진 색일 때가 많아 잘라 낸다
  const skip = 3;
  final (w, h) = (width - skip * 2, height - skip * 2);
  final all = data.buffer.asUint8List(), rgba = Uint8List(w * h * 4);
  for (var r = 0; r < h; r++) {
    final from = ((r + skip) * width + skip) * 4;
    rgba.setRange(r * w * 4, (r + 1) * w * 4, all, from);
  }
  return (rgba: rgba, width: w, height: h);
}

Future<Uint8List?> _download(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null || uri.scheme != 'https') return null;
  final client = http.Client();
  Future<Uint8List?> get() async {
    final res = await client.send(http.Request('GET', uri));
    if (res.statusCode != 200) return null;
    final bytes = BytesBuilder(copy: false);
    await for (final chunk in res.stream) {
      bytes.add(chunk);
      if (bytes.length > _maxBytes) return null;
    }
    return bytes.takeBytes();
  }

  try {
    return await get().timeout(_timeout);
  } finally {
    client.close();
  }
}

// ── 오리기 ──

/// 색 하나: 밝기 y와 색기(파랑 - 밝기, 빨강 - 밝기). 그림자는 y만 줄어드는 것으로 본다.
typedef _Tone = ({double y, double u, double v});

class _Cut {
  _Cut(_Photo photo)
    : rgba = photo.rgba,
      w = photo.width,
      h = photo.height,
      n = photo.width * photo.height;

  final Uint8List rgba;
  final int w, h, n;
  late final side = math.max(w, h);

  // 살짝 뭉갠 사진의 색 (잡티 · JPEG 얼룩을 줄인다)
  late final y = Float32List(n), u = Float32List(n), v = Float32List(n);
  // 바탕을 따라가며 갱신하는 바탕색
  late final ry = Float32List(n), ru = Float32List(n), rv = Float32List(n);
  late final _queue = Int32List(n);
  final _walls = <_Tone>[];

  /// 1 = 옷
  late Uint8List mask;

  /// 옷 가장자리 픽셀 → 그 색을 대신할 안쪽 픽셀 (바탕이 섞인 색을 버린다)
  late Int32List core;

  /// 왜 그만뒀는지 (디버깅용)
  String why = '';
  bool _no(String reason) {
    why = reason;
    return false;
  }

  bool run() {
    if (_cutByAlpha()) return _checkShape();
    final noise = _blur();
    if (noise > 7) return _no('noise $noise');
    if (!_findWalls()) return _no('busy corners');
    final tolerance = 9 + noise * 1.5;

    // 조금 더 너그럽게 지웠을 때 옷이 확 줄면 옷과 바탕의 경계가 흐린 것이다
    final loose = _flood(tolerance * 1.6), wall = _flood(tolerance);
    var garment = 0, lost = 0;
    for (var i = 0; i < n; i++) {
      if (wall[i] == 1) continue;
      garment++;
      if (loose[i] == 1) lost++;
    }
    if (garment < n * 0.05) return _no('too small');
    if (lost > garment * 0.05) return _no('unstable ${lost / garment}');

    mask = Uint8List(n);
    for (var i = 0; i < n; i++) {
      mask[i] = 1 - wall[i];
    }
    if (!_keepMain()) return false;
    _openHoles(wall, tolerance);
    if (!_peelShadow(wall)) return false;
    _smooth();
    return _checkShape() && _checkEdge(wall);
  }

  /// 이미 바탕이 투명한 사진이면 그 투명도를 그대로 쓴다
  bool _cutByAlpha() {
    var clear = 0;
    for (final i in _ring()) {
      if (rgba[i * 4 + 3] < 40) clear++;
    }
    final cut = clear > _ring().length * 0.5;
    if (cut) {
      mask = Uint8List(n);
      for (var i = 0; i < n; i++) {
        mask[i] = rgba[i * 4 + 3] >= 128 ? 1 : 0;
      }
    }
    // 남은 반투명은 흰 종이 위에 놓인 것으로 본다 (rgba는 투명도가 이미 곱해져 있다)
    for (var i = 0; i < n * 4; i += 4) {
      final rest = 255 - rgba[i + 3];
      if (rest == 0) continue;
      rgba[i] += rest;
      rgba[i + 1] += rest;
      rgba[i + 2] += rest;
      rgba[i + 3] = 255;
    }
    return cut && _keepMain();
  }

  /// 사진 맨 바깥 한 줄
  late final List<int> _ringPixels = [
    for (var x = 0; x < w; x++) ...[x, n - w + x],
    for (var r = 1; r < h - 1; r++) ...[r * w, r * w + w - 1],
  ];
  List<int> _ring() => _ringPixels;

  /// 3×3 평균 → y · u · v. 돌려주는 값은 가장자리의 거친 정도
  double _blur() {
    var rough = 0.0, count = 0;
    final band = side ~/ 25;
    for (var r = 0; r < h; r++) {
      final up = (r == 0 ? 0 : -w) * 4, down = (r == h - 1 ? 0 : w) * 4;
      for (var x = 0; x < w; x++) {
        final i = r * w + x, p = i * 4;
        final left = x == 0 ? 0 : -4, right = x == w - 1 ? 0 : 4;
        int sum(int c) {
          final q = p + c;
          return rgba[q + up + left] +
              rgba[q + up] +
              rgba[q + up + right] +
              rgba[q + left] +
              rgba[q] +
              rgba[q + right] +
              rgba[q + down + left] +
              rgba[q + down] +
              rgba[q + down + right];
        }

        final sr = sum(0) / 9, sg = sum(1) / 9, sb = sum(2) / 9;
        final light = sr * 0.3 + sg * 0.59 + sb * 0.11;
        y[i] = light;
        u[i] = sb - light;
        v[i] = sr - light;
        if (r < band || r >= h - band || x < band || x >= w - band) {
          final raw = rgba[p] * 0.3 + rgba[p + 1] * 0.59 + rgba[p + 2] * 0.11;
          rough += (raw - light).abs();
          count++;
        }
      }
    }
    return rough / count;
  }

  /// 네 귀퉁이의 색 = 바탕 (벽 · 바닥 · 그러데이션이면 여러 개). 귀퉁이가 어수선하면 false
  bool _findWalls() {
    final corner = side ~/ 16;
    final groups = <List<double>>[]; // [개수, y 합, u 합, v 합]
    var total = 0;
    for (final i in _ring()) {
      final x = i % w, r = i ~/ w;
      if (math.min(x, w - 1 - x) + math.min(r, h - 1 - r) > corner) continue;
      total++;
      List<double>? home;
      for (final g in groups) {
        final d = _gap(i, g[1] / g[0], g[2] / g[0], g[3] / g[0]);
        if (d < 18 * 18) home = g;
      }
      if (home == null) groups.add(home = List.filled(4, 0));
      home[0]++;
      home[1] += y[i];
      home[2] += u[i];
      home[3] += v[i];
    }
    var known = 0.0;
    for (final g in groups) {
      if (g[0] < total * 0.08) continue;
      known += g[0];
      _walls.add((y: g[1] / g[0], u: g[2] / g[0], v: g[3] / g[0]));
    }
    return _walls.length <= 5 && known > total * 0.85;
  }

  double _gap(int i, double y0, double u0, double v0) {
    final dy = y[i] - y0, du = u[i] - u0, dv = v[i] - v0;
    return dy * dy + 1.5 * (du * du + dv * dv);
  }

  /// 픽셀 i가 이 색에 빛 · 그림자만 더한 것인가
  bool _shaded(int i, _Tone c, double dark, double light, double tint) {
    // 아주 어두운 바탕은 비율이 의미가 없어 최소 40으로 본다
    final k = (y[i] + 8) / (c.y + 8);
    if (k < dark || k > light) return false;
    final du = u[i] - c.u * k, dv = v[i] - c.v * k;
    return du * du + dv * dv < tint * tint;
  }

  /// 가장자리에서 시작해 이웃과 색이 이어지는 곳을 바탕(1)으로 칠한다.
  /// 비교하는 색은 천천히 따라오므로 그러데이션 · 부드러운 그림자는 지나가고 옷의 경계에서는 멈춘다.
  /// [seeds]를 주면 가장자리 대신 거기서, [start]에 이어서 칠한다.
  Uint8List _flood(double tolerance, {Uint8List? start, List<int>? seeds}) {
    final wall = start ?? Uint8List(n);
    final limit = tolerance * tolerance;
    var head = 0, tail = 0;
    bool known(int i) => _walls.any((c) => _shaded(i, c, 0.75, 1.3, 13));
    void add(int i, double y0, double u0, double v0) {
      wall[i] = 1;
      ry[i] = y0 + (y[i] - y0) * 0.12;
      ru[i] = u0 + (u[i] - u0) * 0.12;
      rv[i] = v0 + (v[i] - v0) * 0.12;
      _queue[tail++] = i;
    }

    for (final i in seeds ?? _ring()) {
      if (wall[i] == 1) continue;
      for (final c in _walls) {
        if (seeds == null && _gap(i, c.y, c.u, c.v) > 18 * 18) continue;
        add(i, y[i], u[i], v[i]);
        break;
      }
    }
    void step(int from, int i) {
      if (wall[i] == 1) return;
      if (_gap(i, ry[from], ru[from], rv[from]) > limit || !known(i)) return;
      add(i, ry[from], ru[from], rv[from]);
    }

    while (head < tail) {
      final i = _queue[head++], x = i % w;
      if (x > 0) step(i, i - 1);
      if (x < w - 1) step(i, i + 1);
      if (i >= w) step(i, i - w);
      if (i < n - w) step(i, i + w);
    }
    return wall;
  }

  /// on[i] == 1인 덩어리마다 번호를 붙인다 (0 = 아님). size[번호] = 넓이
  ({Int32List id, List<int> size}) _parts(Uint8List on) {
    final id = Int32List(n), size = [0];
    for (var s = 0; s < n; s++) {
      if (on[s] == 0 || id[s] != 0) continue;
      final mark = size.length;
      var head = 0, tail = 0;
      void add(int i) {
        if (on[i] == 0 || id[i] != 0) return;
        id[i] = mark;
        _queue[tail++] = i;
      }

      add(s);
      while (head < tail) {
        final i = _queue[head++], x = i % w;
        final (l, r) = (x > 0, x < w - 1);
        if (l) add(i - 1);
        if (r) add(i + 1);
        if (i >= w) {
          add(i - w);
          if (l) add(i - w - 1);
          if (r) add(i - w + 1);
        }
        if (i < n - w) {
          add(i + w);
          if (l) add(i + w - 1);
          if (r) add(i + w + 1);
        }
      }
      size.add(tail);
    }
    return (id: id, size: size);
  }

  /// 가장 큰 덩어리와 그에 버금가는 것(신발 한 켤레)만 남기고 티끌은 지운다
  bool _keepMain() {
    final parts = _parts(mask);
    final biggest = parts.size.reduce(math.max);
    final keep = [for (final s in parts.size) s > 0 && s >= biggest * 0.15];
    var kept = 0, dust = 0;
    for (var k = 1; k < keep.length; k++) {
      keep[k] ? kept += parts.size[k] : dust += parts.size[k];
    }
    for (var i = 0; i < n; i++) {
      if (!keep[parts.id[i]]) mask[i] = 0;
    }
    if (keep.where((k) => k).length > 3) return _no('many parts');
    return dust <= kept * 0.06 || _no('dust ${dust / kept}');
  }

  /// 5×5 다수결 — 톱니 · 실오라기 · 바늘구멍을 없앤다
  void _smooth() {
    final sum = _box(mask, 2);
    for (var i = 0; i < n; i++) {
      mask[i] = sum[i] > 12 ? 1 : 0;
    }
  }

  /// (2r+1)² 칸의 합
  Uint16List _box(Uint8List from, int r) => _boxSum(from, w, h, r);

  /// 옷 안쪽 픽셀마다 가장 가까운 바탕 픽셀과 거기까지의 걸음 수
  ({Int32List from, Int32List depth}) _nearestWall(Uint8List wall) {
    final from = Int32List(n)..fillRange(0, n, -1);
    final depth = Int32List(n);
    _spread(from, depth, (i) => wall[i] == 1 && mask[i] == 0, (_) => true);
    return (from: from, depth: depth);
  }

  /// start인 픽셀에서 동시에 퍼져 나가며 출발점과 걸음 수를 적는다
  void _spread(
    Int32List from,
    Int32List depth,
    bool Function(int i) start,
    bool Function(int i) inside,
  ) {
    var head = 0, tail = 0;
    for (var i = 0; i < n; i++) {
      if (!start(i)) continue;
      from[i] = i;
      _queue[tail++] = i;
    }
    void step(int a, int b) {
      if (from[b] >= 0 || !inside(b)) return;
      from[b] = from[a];
      depth[b] = depth[a] + 1;
      _queue[tail++] = b;
    }

    while (head < tail) {
      final i = _queue[head++], x = i % w;
      if (x > 0) step(i, i - 1);
      if (x < w - 1) step(i, i + 1);
      if (i >= w) step(i, i - w);
      if (i < n - w) step(i, i + w);
    }
  }

  /// 가방 손잡이 · 팔과 몸통 사이처럼 막힌 바탕을 뚫는다.
  /// 흰 옷의 무늬와 헷갈리지 않게: 바탕과 색이 거의 같고, 넓고, 바깥과 얇게만 떨어져 있을 때만.
  void _openHoles(Uint8List wall, double tolerance) {
    final near = _nearestWall(wall);
    final seeds = <int>[];
    var garment = 0;
    for (var i = 0; i < n; i++) {
      if (mask[i] == 0) continue;
      garment++;
      final b = near.from[i];
      if (b < 0 || near.depth[i] < 3) continue;
      final c = (y: ry[b], u: ru[b], v: rv[b]);
      if (_shaded(i, c, 0.9, 1.06, 5 + tolerance * 0.2)) seeds.add(i);
    }
    final sure = Uint8List(n);
    for (final i in seeds) {
      sure[i] = 1;
    }
    // 확실한 곳에서 시작해 그늘진 곳까지 넓힌다
    final grown = _flood(tolerance, start: Uint8List.fromList(wall), seeds: seeds);
    final hole = Uint8List(n);
    for (var i = 0; i < n; i++) {
      hole[i] = grown[i] & mask[i] & (1 - wall[i]);
    }
    final parts = _parts(hole);
    final stats = _measure(parts, near.depth);
    final certain = List.filled(parts.size.length, 0);
    for (final i in seeds) {
      certain[parts.id[i]]++;
    }
    for (var i = 0; i < n; i++) {
      final k = parts.id[i];
      if (k == 0 || parts.size[k] < garment * 0.012) continue;
      if (certain[k] < parts.size[k] * 0.4) continue;
      final (:near, :far) = stats[k];
      if (near > side * 0.07 || far - near < side * 0.02) continue;
      mask[i] = 0;
      wall[i] = 1;
    }
  }

  /// 덩어리마다 바깥에서 가장 가까운 · 먼 걸음 수
  List<({int near, int far})> _measure(
    ({Int32List id, List<int> size}) parts,
    Int32List depth,
  ) {
    final out = List.filled(parts.size.length, (near: n, far: 0));
    for (var i = 0; i < n; i++) {
      final k = parts.id[i], d = depth[i];
      if (k == 0 || d >= out[k].near && d <= out[k].far) continue;
      out[k] = (near: math.min(out[k].near, d), far: math.max(out[k].far, d));
    }
    return out;
  }

  /// 옷에 붙어 남은 그림자(바탕색이 어두워진 띠)를 벗긴다.
  /// 두꺼운 그림자는 회색 소매와 구분할 수 없으므로 false. 옷 대부분이 그런 색이면 옷 색이다.
  bool _peelShadow(Uint8List wall) {
    final near = _nearestWall(wall);
    final dark = Uint8List(n);
    var garment = 0;
    for (var i = 0; i < n; i++) {
      if (mask[i] == 0) continue;
      garment++;
      final b = near.from[i];
      final c = (y: ry[b], u: ru[b], v: rv[b]);
      if (_shaded(i, c, 0.45, 0.95, 9)) dark[i] = 1;
    }
    final parts = _parts(dark);
    final stats = _measure(parts, near.depth);
    var thick = 0;
    for (var k = 1; k < stats.length; k++) {
      // 바깥과 떨어져 있으면 무늬, 얇으면 그림자
      if (stats[k].near > 3 || stats[k].far <= side * 0.015) continue;
      thick += parts.size[k];
    }
    if (thick > garment * 0.6) return true;
    if (thick > garment * 0.02) return _no('shadow ${thick / garment}');
    for (var i = 0; i < n; i++) {
      final k = parts.id[i];
      if (k == 0 || stats[k].near > 3 || near.depth[i] > side * 0.015) continue;
      mask[i] = 0;
    }
    return true;
  }

  /// 넓이 · 가장자리에 닿은 정도 · 모양이 옷답나
  bool _checkShape() {
    var area = 0, touch = 0;
    var (left, right, top, bottom) = (w, 0, h, 0);
    for (var i = 0; i < n; i++) {
      if (mask[i] == 0) continue;
      area++;
      final x = i % w, r = i ~/ w;
      if (x < left) left = x;
      if (x > right) right = x;
      if (r < top) top = r;
      if (r > bottom) bottom = r;
    }
    for (final i in _ring()) {
      touch += mask[i];
    }
    if (area < n * 0.06 || area > n * 0.8) return _no('area ${area / n}');
    if (touch > _ring().length * 0.1) return _no('cropped');
    // 네모를 꽉 채우면 옷이 아니라 액자 · 여백 있는 사진이다
    final box = (right - left + 1) * (bottom - top + 1);
    if (area > box * 0.96) return _no('frame');

    // 너덜너덜한가: 크게 뭉갠 모양과 다른 넓이를 둘레와 견준다
    final r = math.max(3, side ~/ 80), half = (2 * r + 1) * (2 * r + 1) / 2;
    final sum = _box(mask, r);
    var rough = 0, rim = 0;
    for (var i = 0; i < n; i++) {
      if ((sum[i] > half ? 1 : 0) != mask[i]) rough++;
      if (_onEdge(i)) rim++;
    }
    if (rough > rim * 0.9) return _no('ragged ${rough / rim}');

    // 가장자리 2~3px은 바탕이 섞여 있다 → 색을 가져올 안쪽 픽셀을 찾아 둔다
    final depth = Int32List(n), from = Int32List(n)..fillRange(0, n, -1);
    _spread(from, depth, (i) => mask[i] == 0, (_) => true);
    core = Int32List(n)..fillRange(0, n, -1);
    _spread(core, Int32List(n), (i) => depth[i] >= 4, (i) => mask[i] == 1);
    return true;
  }

  bool _onEdge(int i) {
    if (mask[i] == 0) return false;
    final x = i % w;
    return x > 0 && mask[i - 1] == 0 ||
        x < w - 1 && mask[i + 1] == 0 ||
        i >= w && mask[i - w] == 0 ||
        i < n - w && mask[i + w] == 0;
  }

  /// 경계 안팎의 색이 뚜렷이 다른가. 흐린 곳이 많거나 길게 이어지면 옷이 뜯긴 것이다
  bool _checkEdge(Uint8List wall) {
    final near = _nearestWall(wall);
    final weak = Uint8List(n);
    var rim = 0, faint = 0;
    for (var i = 0; i < n; i++) {
      if (!_onEdge(i)) continue;
      rim++;
      final b = near.from[i], c = core[i] < 0 ? i : core[i];
      if (_gap(c, ry[b], ru[b], rv[b]) < 17 * 17) {
        weak[i] = 1;
        faint++;
      }
    }
    if (faint > rim * 0.1) return _no('faint ${faint / rim}');
    final longest = _parts(weak).size.reduce(math.max);
    return longest <= rim * 0.05 || _no('faint run ${longest / rim}');
  }
}

/// (2r+1)² 칸의 합 (가장자리 밖은 가장 가까운 픽셀로 친다)
Uint16List _boxSum(Uint8List from, int w, int h, int r) {
  final rows = Uint16List(w * h), out = Uint16List(w * h);
  for (var k = 0; k < h; k++) {
    final row = k * w;
    var sum = 0;
    for (var x = -r; x <= r; x++) {
      sum += from[row + x.clamp(0, w - 1)];
    }
    for (var x = 0; x < w; x++) {
      rows[row + x] = sum;
      sum +=
          from[row + math.min(x + r + 1, w - 1)] -
          from[row + math.max(x - r, 0)];
    }
  }
  for (var x = 0; x < w; x++) {
    var sum = 0;
    for (var k = -r; k <= r; k++) {
      sum += rows[k.clamp(0, h - 1) * w + x];
    }
    for (var k = 0; k < h; k++) {
      out[k * w + x] = sum;
      sum +=
          rows[math.min(k + r + 1, h - 1) * w + x] -
          rows[math.max(k - r, 0) * w + x];
    }
  }
  return out;
}

// ── 스티커 굽기 ──

/// 옷 둘레에 흰 테두리를 두르고 딱 맞게 잘라 PNG로 만든다
Future<String?> _bake(_Photo photo, _Cut cut) async {
  final (w, h, mask) = (cut.w, cut.h, cut.mask);
  var (left, right, top, bottom) = (w, 0, h, 0);
  for (var i = 0; i < mask.length; i++) {
    if (mask[i] == 0) continue;
    left = math.min(left, i % w);
    right = math.max(right, i % w);
    top = math.min(top, i ~/ w);
    bottom = math.max(bottom, i ~/ w);
  }
  final long = math.max(right - left, bottom - top) + 1;
  final line = math.max(3.0, long * _outline);
  final pad = (line * 2).ceil() + 3; // 테두리를 넉넉히 넓혔다 줄일 자리
  final (bw, bh) = (right - left + 1 + pad * 2, bottom - top + 1 + pad * 2);

  final shape = Uint8List(bw * bh);
  for (var r = top; r <= bottom; r++) {
    final to = (r - top + pad) * bw + pad;
    shape.setRange(to, to + right - left + 1, mask, r * w + left);
  }
  // 두 배로 넓혔다가 도로 줄인다 → 좁은 틈이 메워지고 모서리가 둥글어진다
  final wide = _distance(shape, bw, bh);
  final outside = Uint8List(bw * bh);
  for (var i = 0; i < outside.length; i++) {
    outside[i] = wide[i] > line * 2 ? 1 : 0;
  }
  final rim = _distance(outside, bw, bh);

  final soft = _boxSum(shape, bw, bh, 1);
  final out = Uint8List(bw * bh * 4);
  for (var i = 0; i < shape.length; i++) {
    final alpha = (rim[i] - line + 0.5).clamp(0.0, 1.0);
    if (alpha == 0) continue;
    // 옷은 반 픽셀쯤 안쪽까지만, 가장자리는 흰 테두리로 부드럽게 넘어간다
    final cloth = shape[i] == 0 ? 0.0 : ((soft[i] - 4) / 4).clamp(0.0, 1.0);
    final p = i * 4;
    var from = 0, inner = 0;
    if (cloth > 0) {
      from = (i ~/ bw - pad + top) * w + i % bw - pad + left;
      inner = cut.core[from] < 0 ? from : cut.core[from];
    }
    for (var c = 0; c < 3; c++) {
      final color = cloth == 0 ? 255 : photo.rgba[inner * 4 + c];
      out[p + c] = ((255 + (color - 255) * cloth) * alpha).round();
    }
    out[p + 3] = (alpha * 255).round();
  }

  final buffer = await ui.ImmutableBuffer.fromUint8List(out);
  final codec = await ui.ImageDescriptor.raw(
    buffer,
    width: bw,
    height: bh,
    pixelFormat: ui.PixelFormat.rgba8888,
  ).instantiateCodec();
  final full = (await codec.getNextFrame()).image;
  final trim = pad - line - 2; // 테두리 밖 여백은 2px만
  final area = ui.Rect.fromLTRB(trim, trim, bw - trim, bh - trim);
  final scale = math.min(1.0, _stickerSide / area.longestSide);
  final size = area.size * scale;
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawImageRect(
    full,
    area,
    ui.Offset.zero & size,
    ui.Paint()..filterQuality = ui.FilterQuality.medium,
  );
  final picture = recorder.endRecording();
  final small = await picture.toImage(size.width.floor(), size.height.floor());
  final png = await small.toByteData(format: ui.ImageByteFormat.png);
  for (final image in [full, small]) {
    image.dispose();
  }
  picture.dispose();
  codec.dispose();
  return png == null ? null : '$_mark${base64Encode(png.buffer.asUint8List())}';
}

/// 픽셀마다 가장 가까운 on(1)까지의 직선 거리 (가로 → 세로 두 번에 나눠 정확히 구한다)
Float32List _distance(Uint8List on, int w, int h) {
  const far = 1e9;
  final out = Float32List(w * h);
  for (var r = 0; r < h; r++) {
    var d = far;
    for (var x = 0; x < w; x++) {
      d = on[r * w + x] == 1 ? 0 : d + 1;
      out[r * w + x] = d;
    }
    d = far;
    for (var x = w - 1; x >= 0; x--) {
      d = on[r * w + x] == 1 ? 0 : d + 1;
      if (d < out[r * w + x]) out[r * w + x] = d;
    }
  }
  // 세로: 줄마다 포물선 (r - k)² + 거리²의 가장 낮은 곳을 잇는다
  final f = Float64List(h), z = Float64List(h + 1), at = Int32List(h);
  for (var x = 0; x < w; x++) {
    var top = -1;
    for (var r = 0; r < h; r++) {
      final d = out[r * w + x];
      if (d >= far) continue;
      f[r] = d * d + r * r;
      var s = double.negativeInfinity;
      while (top >= 0) {
        s = (f[r] - f[at[top]]) / (2 * (r - at[top]));
        if (s > z[top]) break;
        top--;
        s = double.negativeInfinity;
      }
      at[++top] = r;
      z[top] = s;
    }
    if (top < 0) continue;
    z[top + 1] = double.infinity;
    for (var r = 0, k = 0; r < h; r++) {
      while (z[k + 1] < r) {
        k++;
      }
      out[r * w + x] = math.sqrt(f[at[k]] - 2.0 * r * at[k] + r * r);
    }
  }
  return out;
}
