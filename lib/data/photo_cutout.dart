// 사진에서 옷만 오려 스티커 만들기 — 가장자리에서 시작해 바탕색을 따라 안쪽으로 지워 간다.
// AI가 아니라 단순 계산이라 단순한 벽 · 바닥에서만 된다. 조금이라도 의심스러우면 null을 돌려주고
// 원본 사진을 그대로 쓴다: 잘못 오린 옷이 오리지 않은 옷보다 훨씬 보기 싫다.
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:http/http.dart' as http;

const _timeout = Duration(seconds: 8);
const _maxBytes = 12 * 1024 * 1024;
const _workSide = 600; // 계산할 때 사진의 긴 변
const _stickerSide = 600; // 결과의 긴 변
const _margin = 0.03; // 옅은 그림자가 번질 여백 (옷의 긴 변 대비)

/// 스티커 표시는 mime 뒤에 붙인다. 'data:image/' 시작과 ',' 뒤 base64는 그대로라 다른 코드가 몰라도 된다.
const _mark = 'data:image/png;sticker=1;base64,';

/// 우리가 오린 스티커인가 (올린 PNG는 이 표시가 없다)
bool isSticker(String image) => image.startsWith(_mark);

/// 옷 사진의 바탕을 지워 옷만 남긴다. 자신이 없으면 null (원본을 그대로 쓴다)
/// [side]는 결과의 긴 변, [outline]을 주면 그 두께(긴 변 대비)의 흰 테두리를, 없으면 옅은 그림자를 두른다.
/// 쪽을 가득 채우는 전신 사진(일기)은 크고 얇게 오린다
Future<String?> stickerOf(String image, {int? side, double? outline}) async {
  if (isSticker(image)) return image;
  try {
    final photo = await _read(image);
    if (photo == null) return null;
    final cut = _Cut(photo);
    if (!await cut.run()) return null;
    await _rest();
    return await _bake(photo, cut, image, side ?? _stickerSide, outline);
  } catch (_) {
    return null; // 깨진 사진 · 막힌 주소 · 시간 초과
  }
}

/// 웹은 화면과 같은 줄에서 계산하므로 중간중간 화면이 그려질 틈을 준다
Future<void> _rest() => Future.delayed(Duration.zero);

// ── 사진 읽기 ──

typedef _Photo = ({Uint8List rgba, int width, int height, int skip});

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
  final all = data.buffer.asUint8List();
  var clear = 0;
  for (var x = 0; x < width; x++) {
    if (all[x * 4 + 3] < 40) clear++;
    if (all[(width * (height - 1) + x) * 4 + 3] < 40) clear++;
  }
  final skip = clear > width * 0.2 ? 0 : 3; // 바탕이 투명한 PNG는 그대로
  final (w, h) = (width - skip * 2, height - skip * 2);
  final rgba = Uint8List(w * h * 4);
  for (var r = 0; r < h; r++) {
    final from = ((r + skip) * width + skip) * 4;
    rgba.setRange(r * w * 4, (r + 1) * w * 4, all, from);
  }
  return (rgba: rgba, width: w, height: h, skip: skip);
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

  /// 옷을 딱 맞게 감싸는 네모
  late ui.Rect box;

  /// 옷 가장자리 픽셀 → 그 색을 대신할 안쪽 픽셀 (바탕이 섞인 색을 버린다)
  late Int32List core;

  /// 오리기에 성공하면 true — mask · box · core가 채워진다. 하나라도 의심스러우면 false
  Future<bool> run() async {
    if (_cutByAlpha()) return _checkShape(exact: true);
    final noise = _blur();
    if (noise > 9) return false; // 카펫 · 잔디처럼 거친 바탕
    if (!_findWalls()) return false;
    final tolerance = 9 + noise * 1.5;

    final strict = _flood(tolerance * 0.5), loose = _flood(tolerance * 1.6);
    final wall = _flood(tolerance);
    await _rest();
    mask = Uint8List(n);
    for (var i = 0; i < n; i++) {
      mask[i] = 1 - wall[i];
    }
    if (!_learn(loose, wall)) return false;
    final clear = _overlap < 0.05; // 옷과 바탕의 색이 확실히 다르다
    if (clear) {
      if (!_peel(loose, wall)) return false;
    } else {
      // 조금 더 너그럽게 지웠을 때 옷이 확 줄면 옷과 바탕의 경계가 흐린 것이다
      var garment = 0, lost = 0;
      for (var i = 0; i < n; i++) {
        garment += mask[i];
        lost += mask[i] & loose[i];
      }
      if (lost > garment * 0.05) return false;
    }
    if (!_trim() || !_keepMain()) return false;
    await _rest();
    if (_lostPart(strict, wall, noise, clear)) return false;
    if (!_openHoles(wall, tolerance)) return false;
    if (!clear && !_peelShadow(wall)) return false;
    await _rest();
    _smooth();
    if (!_trim() || !_keepMain()) return false;
    return _checkShape() && _checkEdge(wall) && !_leftover(wall);
  }

  // ── 색으로 옷 · 바탕 가르기 ──

  // 색을 y 24칸 × u 40칸 × v 40칸으로 나누고, 칸마다 그 색이 나오는 비율을 센다
  static const _side = 40, _layer = _side * _side, _cells = _layer * 24;
  static final _around = [
    for (final a in [-_layer, 0, _layer])
      for (final b in [-_side, 0, _side])
        for (final c in [-1, 0, 1]) a + b + c,
  ];

  /// 픽셀마다 색 칸 번호
  late final _bins = Int32List(n);

  /// 옷 · 옷 한가운데 · 바탕의 색
  var _own = Float32List(_cells), _core = Float32List(_cells);
  var _back = Float32List(_cells);

  /// 옷과 떨어져 있어 버린 물건 · 무늬의 색
  final _stray = <int>{};

  /// 옷 색 가운데 바탕에도 흔한 색의 비율
  var _overlap = 1.0;

  int _bin(int i) {
    int cell(double c) => (c / 9 + _side / 2).floor().clamp(1, _side - 2);
    return ((y[i] / 12).floor() + 1) * _layer + cell(u[i]) * _side + cell(v[i]);
  }

  /// 고른 픽셀들의 색 분포 (이웃 칸까지 번지게 해서 잡티에 둔하게)
  Float32List _palette(bool Function(int i) on) {
    final raw = Float32List(_cells), out = Float32List(_cells);
    var count = 0;
    for (var i = 0; i < n; i++) {
      if (!on(i)) continue;
      raw[_bins[i]]++;
      count++;
    }
    if (count == 0) return out;
    for (var b = 0; b < raw.length; b++) {
      if (raw[b] == 0) continue;
      final share = raw[b] / count;
      for (final step in _around) {
        out[b + step] += share;
      }
    }
    return out;
  }

  /// 확실한 옷(안쪽 깊은 곳)과 확실한 바탕의 색을 익힌다. 확실한 옷이 거의 없으면 false
  bool _learn(Uint8List loose, Uint8List wall) {
    for (var i = 0; i < n; i++) {
      _bins[i] = _bin(i);
    }
    final edge = Uint8List(n);
    for (var i = 0; i < n; i++) {
      edge[i] = mask[i] == 1 && loose[i] == 0 ? 0 : 1;
    }
    final deep = _distance(edge, w, h);
    final near = _nearestWall(wall);
    final sure = Uint8List(n); // 1 = 옷, 2 = 바탕의 그늘일지도 모르는 옷
    var plain = 0, shade = 0;
    for (var i = 0; i < n; i++) {
      if (deep[i] < side * 0.02) continue;
      final dim =
          near.from[i] >= 0 && _shaded(i, _ref(near.from[i]), 0.3, 0.95, 14);
      sure[i] = dim ? 2 : 1;
      dim ? shade++ : plain++;
    }
    if (plain + shade < n * 0.03) return false;
    final all = shade > plain;
    _own = _palette((i) => sure[i] == 1 || all && sure[i] == 2);
    final heart = deep.reduce(math.max) * 0.5;
    _core = _palette((i) => deep[i] > heart);
    _back = _palette((i) => wall[i] == 1);
    var mixed = 0, total = 0;
    for (var i = 0; i < n; i++) {
      if (sure[i] == 0 || !all && sure[i] == 2) continue;
      total++;
      if (_back[_bins[i]] > _own[_bins[i]] * 0.2) mixed++;
    }
    _overlap = mixed / total;
    return true;
  }

  /// 남기기로 한 가는 끈 (너덜너덜한지 볼 때 뺀다)
  late final _thread = Uint8List(n);

  _Tone _ref(int i) => (y: ry[i], u: ru[i], v: rv[i]);

  /// 옷 색이 아니면서 바탕색이거나 바탕의 그늘인 픽셀
  bool _alien(int i, _Tone c, int loose) {
    final own = _own[_bins[i]], back = _back[_bins[i]];
    if (loose == 1 && back > own) return true;
    return own < 0.004 && _shaded(i, c, 0.12, 0.9, 14);
  }

  /// 가장자리 픽셀에 진한 바탕색이 배었나 (빨간 이불 위의 흰 옷). [inner]는 그 안쪽의 옷
  bool _stained(int i, _Tone c, int inner) {
    if (inner < 0 || _own[_bins[i]] > 0.004) return false;
    final du = c.u - u[inner], dv = c.v - v[inner];
    final far = du * du + dv * dv;
    if (far < 30 * 30) return false;
    return (u[i] - u[inner]) * du + (v[i] - v[inner]) * dv > far * 0.12;
  }

  /// 바깥에서부터 바탕의 색 · 그림자를 벗긴다. 두껍게 벗겨지면 회색 소매일 수 있어 false
  bool _peel(Uint8List loose, Uint8List wall) {
    final inner = _inside(10); // _queue를 쓰므로 먼저 구한다
    final from = Int32List(n), depth = Int32List(n);
    var head = 0, tail = 0, garment = 0, thick = 0;
    for (var i = 0; i < n; i++) {
      from[i] = i;
      garment += mask[i];
      if (wall[i] == 1) _queue[tail++] = i;
    }
    void step(int a, int b) {
      if (wall[b] == 1) return;
      final c = from[a];
      if (!_alien(b, _ref(c), loose[b]) &&
          (depth[a] > side * 0.015 || !_stained(b, _ref(c), inner[b]))) {
        return;
      }
      wall[b] = 1;
      mask[b] = 0;
      from[b] = c;
      ry[b] = ry[c];
      ru[b] = ru[c];
      rv[b] = rv[c];
      depth[b] = loose[b] == 1 ? 0 : depth[a] + 1;
      if (depth[b] > side * 0.035) thick++;
      _queue[tail++] = b;
    }

    while (head < tail) {
      final i = _queue[head++], x = i % w;
      if (x > 0) step(i, i - 1);
      if (x < w - 1) step(i, i + 1);
      if (i >= w) step(i, i - w);
      if (i < n - w) step(i, i + w);
    }
    if (thick > garment * 0.01) return false;

    // 옷 안으로 가늘게 파고든 곳(바탕색 줄무늬 · 지퍼)은 도로 메운다
    final r = side * 0.012;
    final gap = _distance(mask, w, h), wide = Uint8List(n);
    for (var i = 0; i < n; i++) {
      wide[i] = gap[i] > r ? 1 : 0;
    }
    final back = _distance(wide, w, h);
    for (var i = 0; i < n; i++) {
      if (from[i] == i || back[i] < r * 2 + 2) continue;
      mask[i] = 1;
      wall[i] = 0;
    }
    return true;
  }

  /// 선처럼 가는 곳(바닥 줄눈 · 옷걸이 고리 · 실밥)을 잘라 낸다. 옷 색이거나 고리로 이어진 끈은 남긴다
  bool _trim() {
    final r = side * 0.01;
    final outside = Uint8List(n), body = Uint8List(n);
    for (var i = 0; i < n; i++) {
      outside[i] = 1 - mask[i];
    }
    final inner = _distance(outside, w, h);
    for (var i = 0; i < n; i++) {
      body[i] = inner[i] > r ? 1 : 0;
    }
    final gap = _distance(body, w, h);
    final thin = Uint8List(n);
    var garment = 0;
    for (var i = 0; i < n; i++) {
      garment += mask[i];
      if (mask[i] == 1 && gap[i] > r + 1.5) thin[i] = 1;
    }
    final parts = _parts(thin), count = parts.size.length;
    final reach = List.filled(count, 0.0), wide = List.filled(count, 0.0);
    final own = List.filled(count, 0), dull = List.filled(count, 0);
    final joint = Uint8List(n);
    for (var i = 0; i < n; i++) {
      final k = parts.id[i];
      if (k == 0) continue;
      reach[k] = math.max(reach[k], gap[i]);
      wide[k] = math.max(wide[k], inner[i]);
      if (_own[_bins[i]] > 0.004) own[k]++;
      if (_back[_bins[i]] > 0.002) dull[k]++;
      if (gap[i] < r + 3) joint[i] = 1;
    }
    final ends = _parts(joint), tips = List.filled(count, 0);
    final seen = <int>{};
    for (var i = 0; i < n; i++) {
      final e = ends.id[i];
      if (e != 0 && seen.add(e)) tips[parts.id[i]]++;
    }
    for (final i in _ring) {
      wide[parts.id[i]] = 0; // 사진 끝까지 뻗은 것은 옷걸이 봉 · 바닥 선이다
    }
    var cut = 0;
    _thread.fillRange(0, n, 0);
    for (var i = 0; i < n; i++) {
      final k = parts.id[i];
      if (k == 0 || reach[k] < r * 2.5) continue;
      // 실처럼 가늘면 옷 색이어도 타일 줄눈일 뿐이다
      final kin = own[k] > parts.size[k] * 0.5;
      final loop = tips[k] > 1 && dull[k] < parts.size[k] * 0.5;
      if (wide[k] > side * 0.005 && (kin || loop)) {
        _thread[i] = 1;
        continue;
      }
      mask[i] = 0;
      cut++;
    }
    return cut < garment * 0.05;
  }

  /// 옷 가장자리에 바탕과 같은 계열의 덩어리(그림자 · 바닥 무늬)가 붙어 남았나
  bool _leftover(Uint8List wall) {
    final near = _nearestWall(wall), odd = Uint8List(n);
    final twin = Uint8List(n); // 옷 안쪽에도 있는 색이지만 바탕에 훨씬 많다
    var garment = 0;
    for (var i = 0; i < n; i++) {
      if (mask[i] == 0) continue;
      garment++;
      if (_core[_bins[i]] > 0.002) {
        if (_back[_bins[i]] > 0.02) twin[i] = 1;
        continue;
      }
      final c = _ref(near.from[i]);
      if (_back[_bins[i]] > 0.002 ||
          _stray.contains(_bins[i]) ||
          _shaded(i, c, 0.25, c.y < 90 ? 1.8 : 1.1, 20)) {
        odd[i] = 1;
      }
    }
    int attached(Uint8List on) {
      final parts = _parts(on), stats = _measure(parts, near.depth);
      var sum = 0;
      for (var k = 1; k < stats.length; k++) {
        if (stats[k].near > 4 || stats[k].far < side * 0.014) continue;
        sum += parts.size[k];
      }
      return sum;
    }

    if (attached(odd) > garment * 0.008) return true;
    return attached(twin) > garment * 0.06;
  }

  /// 이미 바탕이 투명한 사진이면 그 투명도를 그대로 쓴다 (같이 구워진 반투명한 검은 그림자는 뺀다)
  bool _cutByAlpha() {
    var clear = 0;
    for (final i in _ring) {
      if (rgba[i * 4 + 3] < 40) clear++;
    }
    final cut = clear > _ring.length * 0.15;
    if (cut) {
      mask = Uint8List(n);
      final shade = Uint8List(n);
      var solid = 0, dim = 0;
      for (var i = 0; i < n; i++) {
        final p = i * 4, a = rgba[p + 3];
        if (a < 128) continue;
        mask[i] = 1;
        final light = math.max(rgba[p], math.max(rgba[p + 1], rgba[p + 2]));
        shade[i] = a < 235 && light < a * 0.12 ? 1 : 0;
        shade[i] == 1 ? dim++ : solid++;
      }
      for (var i = 0; i < n && dim < solid * 0.6; i++) {
        if (shade[i] == 1) mask[i] = 0;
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
  late final _ring = [
    for (var x = 0; x < w; x++) ...[x, n - w + x],
    for (var r = 1; r < h - 1; r++) ...[r * w, r * w + w - 1],
  ];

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
    for (final i in _ring) {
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
    return _walls.length <= 5 && known > total * 0.7;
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

    for (final i in seeds ?? _ring) {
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

  /// 가장 큰 덩어리와 그에 버금가는 것(신발 한 켤레)만 남긴다. 다른 물건 · 무늬가 많으면 false
  bool _keepMain() {
    final parts = _parts(mask);
    final biggest = parts.size.reduce(math.max);
    final edge = {for (final i in _ring) parts.id[i]};
    // 바탕색 얼룩은 못 지운 바탕일 뿐이고, 다른 색 덩어리가 무늬 · 물건이다
    final odd = List.filled(parts.size.length, 0);
    for (var i = 0; i < n; i++) {
      if (parts.id[i] != 0 && _back[_bins[i]] < 0.002) odd[parts.id[i]]++;
    }
    var kept = 0, dust = 0, blobs = 0, spots = 0;
    for (var k = 1; k < parts.size.length; k++) {
      final size = parts.size[k];
      if (size >= biggest * 0.45) {
        if (size < biggest && edge.contains(k)) return false;
        kept++;
      } else {
        if (odd[k] > biggest * 0.1) return false;
        dust += odd[k];
        if (odd[k] > n * 0.0003) blobs++;
        if (size > n * 0.0003) spots++;
      }
    }
    for (var i = 0; i < n; i++) {
      final k = parts.id[i];
      if (parts.size[k] >= biggest * 0.45) continue;
      if (odd[k] > n * 0.0001) _stray.add(_bins[i]);
      mask[i] = 0;
    }
    if (kept > 2 || blobs > 5 || spots > 7) return false;
    if (kept == 2) {
      // 위아래로 나란히 끊겼으면 신발 두 짝이 아니라 흰 띠가 지워진 옷이다
      final boxes = [
        for (final (k, b) in _boxes(parts.id, parts.size.length).indexed)
          if (k > 0 && k < parts.size.length && parts.size[k] >= biggest * 0.45)
            b,
      ]..sort((a, b) => a.top.compareTo(b.top));
      final [up, down] = boxes;
      final both =
          math.min(up.right, down.right) - math.max(up.left, down.left);
      if (both > math.min(up.width, down.width) * 0.85 &&
          (down.top - up.bottom).abs() < side * 0.08) {
        return false;
      }
    }
    return dust <= biggest * 0.03;
  }

  /// 지운 바탕에 옷의 윤곽이 남아 있나 = 흰 소매처럼 바탕과 닮은 부분까지 지웠다.
  /// [clear]면 옷과 이어진 닫힌 윤곽만, 아니면 옷에서 길게 뻗은 선도 센다.
  bool _lostPart(Uint8List strict, Uint8List wall, double noise, bool clear) {
    final from = Int32List(n)..fillRange(0, n, -1), away = Int32List(n);
    _spread(from, away, (i) => mask[i] == 1, (_) => true);
    var garment = 0;
    for (final m in mask) {
      garment += m;
    }
    final line = Uint8List(n), limit = math.pow(6 + noise * 1.5, 2);
    for (var i = w * 2; i < n - w * 2; i++) {
      final x = i % w;
      if (wall[i] == 0 || x < 2 || x > w - 3) continue;
      double across(int a, int b) => _gap(a, y[b], u[b], v[b]);
      if (across(i - 2, i + 2) + across(i - w * 2, i + w * 2) > limit) {
        line[i] = 1;
      }
    }
    // 결이 많은 바탕은 선이 저절로 닫히기도 해서 조금 더 봐준다
    var far = 0, drawn = 0;
    for (var i = 0; i < n; i++) {
      if (away[i] < side * 0.08) continue;
      far++;
      drawn += line[i];
    }
    final grain = far == 0 ? 0.0 : drawn / far;
    final most = grain < 0.005
        ? 0.007
        : 0.012 + math.max(0, grain - 0.03) * 0.04;
    if (_enclosed(line, away) > garment * most) return true;
    final fine = _fineLines(away);
    if (fine != null && _enclosed(fine, away) > garment * 0.012) return true;
    if (clear) return false;

    for (var i = 0; i < n; i++) {
      if (wall[i] == 1 && strict[i] == 0) line[i] = 1;
    }
    final parts = _parts(line), stats = _measure(parts, away);
    final open = {
      for (final i in _ring)
        parts.id[(i % w).clamp(2, w - 3) + (i ~/ w).clamp(2, h - 3) * w],
    };
    // 옷과 떨어진 선은 옷을 빙 둘러쌀 때만 센다 (흰 티의 무늬만 남은 경우)
    final frame = _boxes(mask, 1)[1], around = _boxes(parts.id, stats.length);
    final middle = frame.center;
    for (var k = 1; k < stats.length; k++) {
      if (open.contains(k)) continue;
      if (stats[k].near > 4 && !around[k].contains(middle)) continue;
      if (stats[k].far > side * 0.055) return true;
    }
    return false;
  }

  /// 옷과 선에 막혀 사진 끝에서 닿을 수 없는, 옷에 붙은 바탕의 넓이 (한 덩어리의 최대)
  int _enclosed(Uint8List line, Int32List away) {
    final thick = _boxSum(line, w, h, 1), free = Uint8List(n);
    for (var i = 0; i < n; i++) {
      free[i] = mask[i] == 0 && thick[i] == 0 ? 1 : 0;
    }
    final parts = _parts(free), stats = _measure(parts, away);
    final open = {for (final i in _ring) parts.id[i]};
    var most = 0;
    for (var k = 1; k < stats.length; k++) {
      if (open.contains(k) || stats[k].near > side * 0.03) continue;
      most = math.max(most, parts.size[k]);
    }
    return most;
  }

  /// 매끈한 바탕에서만 보이는 아주 옅은 윤곽 (흰 바탕의 흰 밑단). 바탕이 매끈하지 않으면 null
  Uint8List? _fineLines(Int32List away) {
    final plane = Uint8List(n);
    Uint16List blurred(int c) {
      for (var i = 0; i < n; i++) {
        plane[i] = rgba[i * 4 + c];
      }
      return _boxSum(plane, w, h, 2);
    }

    final (sr, sg, sb) = (blurred(0), blurred(1), blurred(2));
    final out = Uint8List(n);
    var far = 0, drawn = 0;
    for (var r = 4; r < h - 4; r++) {
      for (var x = 4; x < w - 4; x++) {
        final i = r * w + x;
        if (mask[i] == 1) continue;
        double across(int a, int b) {
          final dr = (sr[a] - sr[b]) / 25;
          final dg = (sg[a] - sg[b]) / 25;
          final db = (sb[a] - sb[b]) / 25;
          final dy = dr * 0.3 + dg * 0.59 + db * 0.11;
          return dy * dy +
              1.5 * ((db - dy) * (db - dy) + (dr - dy) * (dr - dy));
        }

        final on =
            math.max(across(i - 4, i + 4), across(i - w * 4, i + w * 4)) >
            2.6 * 2.6;
        if (away[i] > side * 0.08) {
          far++;
          if (on) drawn++;
        }
        if (on && away[i] > 2) out[i] = 1;
      }
    }
    return drawn < far * 0.1 ? out : null;
  }

  /// 번호마다 차지하는 네모
  List<ui.Rect> _boxes(List<int> id, int count) {
    final (l, t) = (List.filled(count + 1, w), List.filled(count + 1, h));
    final (r, b) = (List.filled(count + 1, 0), List.filled(count + 1, 0));
    for (var i = 0; i < n; i++) {
      final k = id[i], x = i % w, row = i ~/ w;
      if (k == 0) continue;
      if (x < l[k]) l[k] = x;
      if (x >= r[k]) r[k] = x + 1;
      if (row < t[k]) t[k] = row;
      if (row >= b[k]) b[k] = row + 1;
    }
    return [
      for (var k = 0; k <= count; k++)
        ui.Rect.fromLTRB(l[k] + 0.0, t[k] + 0.0, r[k] + 0.0, b[k] + 0.0),
    ];
  }

  /// 5×5 다수결 — 톱니 · 실오라기 · 바늘구멍을 없앤다
  void _smooth() {
    for (var turn = 0; turn < 2; turn++) {
      final sum = _boxSum(mask, w, h, 2);
      for (var i = 0; i < n; i++) {
        mask[i] = sum[i] > 12 ? 1 : 0;
      }
    }
  }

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
  /// 뚫는 것: 바탕과 색이 거의 같고, 넓고, 둘레의 절반 이상이 바깥과 얇게만 떨어져 있을 때.
  /// 가장자리 근처의 흰 무늬인지 막힌 바탕인지 알 수 없으면 false
  bool _openHoles(Uint8List wall, double tolerance) {
    final near = _nearestWall(wall);
    final seeds = <int>[];
    final outside = Uint8List(n);
    var garment = 0;
    for (var i = 0; i < n; i++) {
      outside[i] = 1 - mask[i];
      if (mask[i] == 0) continue;
      garment++;
      final b = near.from[i];
      if (b < 0 || near.depth[i] < 3) continue;
      if (_own[_bins[i]] > _back[_bins[i]]) continue;
      final c = _ref(b);
      if (_shaded(i, c, 0.9, 1.06, 5 + tolerance * 0.2)) {
        seeds.add(i);
      } else if (_own[_bins[i]] < 0.001 && _shaded(i, c, 0.6, 1.25, 12)) {
        seeds.add(i);
      }
    }
    // 확실한 곳에서 시작해 그늘진 곳까지 넓힌다
    final grown = _flood(
      tolerance,
      start: Uint8List.fromList(wall),
      seeds: seeds,
    );
    final hole = Uint8List(n);
    for (var i = 0; i < n; i++) {
      hole[i] = grown[i] & mask[i] & (1 - wall[i]);
    }
    final parts = _parts(hole), count = parts.size.length;
    final away = _distance(outside, w, h);
    final certain = List.filled(count, 0);
    final low = List.filled(count, 1e9), high = List.filled(count, 0.0);
    for (final i in seeds) {
      certain[parts.id[i]]++;
    }
    for (var i = 0; i < n; i++) {
      final k = parts.id[i];
      low[k] = math.min(low[k], away[i]);
      high[k] = math.max(high[k], away[i]);
    }
    // 둘레 가운데 바깥과 가까운 쪽의 비율
    final rim = List.filled(count, 0), thin = List.filled(count, 0);
    for (var i = w; i < n - w; i++) {
      final k = parts.id[i];
      if (k == 0) continue;
      if (hole[i - 1] + hole[i + 1] + hole[i - w] + hole[i + w] == 4) continue;
      rim[k]++;
      if (away[i] < low[k] * 1.4 + 3) thin[k]++;
    }
    var unsure = 0;
    final open = List.filled(count, false);
    for (var k = 1; k < count; k++) {
      if (certain[k] < parts.size[k] * 0.4) continue;
      // 아주 깊으면 무늬, 바깥에 거의 붙었으면 옷의 밝은 가장자리다
      if (low[k] > side * 0.11 || low[k] < side * 0.01) continue;
      open[k] =
          parts.size[k] > garment * 0.012 &&
          low[k] < side * 0.06 &&
          high[k] - low[k] > side * 0.02 &&
          thin[k] > rim[k] * 0.45;
      if (!open[k] && high[k] - low[k] > side * 0.01) unsure += parts.size[k];
    }
    if (unsure > garment * 0.012) return false;
    for (var i = 0; i < n; i++) {
      if (!open[parts.id[i]]) continue;
      mask[i] = 0;
      wall[i] = 1;
    }
    return true;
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
      final c = _ref(near.from[i]);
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
    if (thick > garment * 0.02) return false;
    for (var i = 0; i < n; i++) {
      final k = parts.id[i];
      if (k == 0 || stats[k].near > 3 || near.depth[i] > side * 0.015) continue;
      mask[i] = 0;
    }
    return true;
  }

  /// 넓이 · 가장자리에 닿은 정도 · 모양이 옷답나
  bool _checkShape({bool exact = false}) {
    var area = 0, touch = 0;
    for (final m in mask) {
      area += m;
    }
    for (final i in _ring) {
      touch += mask[i];
    }
    if (area < n * 0.06) return false;
    if (!exact && area > n * 0.8) return false;
    if (!exact && touch > _ring.length * 0.1) return false;
    // 네모를 꽉 채우면 옷이 아니라 액자 · 여백 있는 사진이다
    box = _boxes(mask, 1)[1];
    final full = area / (box.width * box.height);
    if (full > (exact ? 0.99 : 0.96)) return false;
    if (!exact && _isOval(area)) return false;

    // 너덜너덜한가: 크게 뭉갠 모양과 다른 넓이를 둘레와 견준다
    final r = math.max(3, side ~/ 80), half = (2 * r + 1) * (2 * r + 1) / 2;
    final sum = _boxSum(mask, w, h, r);
    var rough = 0, rim = 0;
    for (var i = 0; i < n; i++) {
      if (_thread[i] == 1) continue;
      if ((sum[i] > half ? 1 : 0) != mask[i]) rough++;
      if (_onEdge(i)) rim++;
    }
    if (rough > rim * 0.9) return false;

    // 가장자리 2~3px은 바탕이 섞여 있다 → 색을 가져올 안쪽 픽셀을 찾아 둔다
    core = _inside(4);
    return true;
  }

  /// 타원에 딱 맞는 모양 = 옷이 아니라 화면을 꽉 채운 옷의 무늬
  bool _isOval(int area) {
    var mx = 0.0, my = 0.0;
    for (var i = 0; i < n; i++) {
      if (mask[i] == 0) continue;
      mx += i % w;
      my += i ~/ w;
    }
    mx /= area;
    my /= area;
    var xx = 0.0, xy = 0.0, yy = 0.0;
    for (var i = 0; i < n; i++) {
      if (mask[i] == 0) continue;
      final dx = i % w - mx, dy = i ~/ w - my;
      xx += dx * dx;
      xy += dx * dy;
      yy += dy * dy;
    }
    xx /= area;
    xy /= area;
    yy /= area;
    final det = xx * yy - xy * xy;
    var out = 0;
    for (var i = 0; i < n; i++) {
      if (mask[i] == 0) continue;
      final dx = i % w - mx, dy = i ~/ w - my;
      if ((yy * dx * dx - 2 * xy * dx * dy + xx * dy * dy) / det > 4) out++;
    }
    return out < area * 0.012;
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
    final weak = Uint8List(n), soft = Uint8List(n);
    final inner = _inside(10);
    var rim = 0, faint = 0, ramp = 0;
    for (var i = 0; i < n; i++) {
      if (!_onEdge(i)) continue;
      rim++;
      final b = near.from[i], c = core[i] < 0 ? i : core[i];
      if (_gap(c, ry[b], ru[b], rv[b]) < 17 * 17) {
        weak[i] = 1;
        faint++;
      }
      // 안으로 들어갈수록 서서히 달라지면 번쩍이는 곳에서 옷이 뜯긴 것이다
      if (inner[i] < 0) continue;
      final here = _gap(c, ry[b], ru[b], rv[b]);
      if (here < 45 * 45 && here * 3 < _gap(inner[i], ry[b], ru[b], rv[b])) {
        soft[i] = 1;
        ramp++;
      }
    }
    int longest(Uint8List on) => _parts(on).size.reduce(math.max);
    if (faint > rim * 0.1 || ramp > rim * 0.15) return false;
    return longest(weak) <= rim * 0.05 && longest(soft) <= rim * 0.05;
  }

  /// 옷 픽셀마다 바탕에서 [steps]걸음 넘게 들어간 가장 가까운 안쪽 픽셀 (없으면 -1)
  Int32List _inside(int steps) {
    final depth = Int32List(n), from = Int32List(n)..fillRange(0, n, -1);
    _spread(from, depth, (i) => mask[i] == 0, (_) => true);
    final out = Int32List(n)..fillRange(0, n, -1);
    _spread(out, Int32List(n), (i) => depth[i] >= steps, (i) => mask[i] == 1);
    return out;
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

/// 옷 둘레에 흰 테두리나 옅은 그림자를 두르고 딱 맞게 잘라 PNG로 만든다
Future<String?> _bake(
  _Photo photo,
  _Cut cut,
  String image,
  int side,
  double? outline,
) async {
  final (w, mask) = (cut.w, cut.mask);
  final left = cut.box.left.toInt(), top = cut.box.top.toInt();
  final cw = cut.box.width.toInt(), ch = cut.box.height.toInt();
  final long = math.max(cw, ch);
  final line = math.max(3.0, long * (outline ?? _margin));
  final pad = (line * 2).ceil() + 3; // 테두리를 넉넉히 넓혔다 줄일 자리
  final (bw, bh) = (cw + pad * 2, ch + pad * 2);

  final shape = Uint8List(bw * bh);
  for (var r = 0; r < ch; r++) {
    final to = (r + pad) * bw + pad;
    shape.setRange(to, to + cw, mask, (r + top) * w + left);
  }
  // 그림자: 옷 모양을 흐리게 번지게 해 조금 아래에 깐다
  final spread = math.max(2, (line * 0.45).round());
  final drop = (line * 0.3).round() * bw;
  final haze = outline == null ? _boxSum(shape, bw, bh, spread) : null;
  final whole = (spread * 2 + 1) * (spread * 2 + 1);
  // 두 배로 넓혔다가 도로 줄인다 → 좁은 틈이 메워지고 모서리가 둥글어진다
  final wide = _distance(shape, bw, bh);
  final outside = Uint8List(bw * bh);
  for (var i = 0; i < outside.length; i++) {
    outside[i] = wide[i] > line * 2 ? 1 : 0;
  }
  final rim = _distance(outside, bw, bh);

  final soft = _boxSum(shape, bw, bh, 2);
  final out = Uint8List(bw * bh * 4);
  final inside = Uint8List(bw * bh * 4); // 가장자리를 뺀 옷 — 큰 사진을 덧그릴 곳
  for (var i = 0; i < shape.length; i++) {
    // 옷은 반 픽셀쯤 안쪽까지만, 가장자리는 테두리나 그림자로 부드럽게 넘어간다
    final cloth = shape[i] == 0 ? 0.0 : ((soft[i] - 11) / 8).clamp(0.0, 1.0);
    final under = haze == null
        ? (rim[i] - line + 0.5).clamp(0.0, 1.0)
        : i < drop
        ? 0.0
        : 0.26 * haze[i - drop] / whole;
    final alpha = cloth + under * (1 - cloth);
    if (alpha == 0) continue;
    final p = i * 4;
    var from = 0, inner = 0;
    if (cloth > 0) {
      from = (i ~/ bw - pad + top) * w + i % bw - pad + left;
      inner = cut.core[from] < 0 ? from : cut.core[from];
    }
    for (var c = 0; c < 3; c++) {
      final color = cloth == 0 ? 0 : photo.rgba[inner * 4 + c];
      final edge = haze == null ? 255 * under * (1 - cloth) : 0;
      out[p + c] = (color * cloth + edge).round();
    }
    out[p + 3] = (alpha * 255).round();
    if (cloth == 1 && cut.core[from] == from) inside.fillRange(p, p + 4, 255);
  }

  Future<ui.Image> picture(Uint8List rgba) {
    final decoded = Completer<ui.Image>();
    const format = ui.PixelFormat.rgba8888;
    ui.decodeImageFromPixels(rgba, bw, bh, format, decoded.complete);
    return decoded.future;
  }

  final full = await picture(out);
  final trim = pad - line - 2; // 테두리 밖 여백은 2px만
  final area = ui.Rect.fromLTRB(trim, trim, bw - trim, bh - trim);
  // 크게 달라고 하면 원본을 다시 펼쳐, 줄여서 계산한 그림 위에 또렷한 옷을 덧그린다
  final sharp = side > _workSide && image.startsWith('data:image/')
      ? await _decodeAt(image, side)
      : null;
  final zoom = sharp == null
      ? 1.0
      : sharp.width / (photo.width + photo.skip * 2);
  final scale = math.min(zoom, side / area.longestSide);
  final size = area.size * scale;
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  final to = ui.Offset.zero & size;
  final fine = ui.Paint()..filterQuality = ui.FilterQuality.medium;
  canvas.drawImageRect(full, area, to, fine);
  if (sharp != null) {
    final core = await picture(inside);
    final at = ui.Offset(
      (left - pad + photo.skip).toDouble(),
      (top - pad + photo.skip).toDouble(),
    );
    final from = area.shift(at);
    canvas
      ..saveLayer(to, ui.Paint())
      ..drawImageRect(core, area, to, fine)
      ..drawImageRect(
        sharp,
        ui.Rect.fromLTRB(
          from.left * zoom,
          from.top * zoom,
          from.right * zoom,
          from.bottom * zoom,
        ),
        to,
        ui.Paint()
          ..filterQuality = ui.FilterQuality.medium
          ..blendMode = ui.BlendMode.srcIn,
      )
      ..restore();
  }
  final drawn = recorder.endRecording();
  final small = await drawn.toImage(size.width.floor(), size.height.floor());
  final png = await small.toByteData(format: ui.ImageByteFormat.png);
  full.dispose();
  small.dispose();
  sharp?.dispose();
  drawn.dispose();
  return png == null ? null : '$_mark${base64Encode(png.buffer.asUint8List())}';
}

/// 사진의 긴 변을 [side]까지로 펼친다 (작은 사진은 그대로)
Future<ui.Image> _decodeAt(String image, int side) async {
  final codec = await ui.instantiateImageCodecWithSize(
    await ui.ImmutableBuffer.fromUint8List(
      base64Decode(image.substring(image.indexOf(',') + 1)),
    ),
    getTargetSize: (w, h) {
      final scale = math.min(1.0, side / math.max(w, h));
      return ui.TargetImageSize(
        width: (w * scale).round(),
        height: (h * scale).round(),
      );
    },
  );
  final frame = (await codec.getNextFrame()).image;
  codec.dispose();
  return frame;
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
