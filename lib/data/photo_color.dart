// 사진에서 옷 색 읽기 — 줄인 사진의 픽셀을 색 칸으로 나눠 세고, 가장자리와 닮은 바탕색은 뺀다.
// AI가 아니라 단순 계산이라 틀릴 수 있다. 그래서 폼에서 늘 바꿀 수 있게 한다.
// 못 읽으면 null: 웹에서는 다른 사이트의 사진 바이트를 보안 규칙(CORS) 때문에 못 받는 일이 많다.
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:http/http.dart' as http;

const _timeout = Duration(seconds: 8);
const _maxBytes = 12 * 1024 * 1024;

/// 옷 한 벌 사진의 대표 색 '#RRGGBB'. 못 읽으면 null.
Future<String?> mainColorOf(String image) async {
  final photo = await _read(image);
  if (photo == null) return null;
  final background = _backgroundOf(photo);
  // 옷은 보통 가운데에 있다 → 가운데 픽셀일수록 무겁게 센다
  double center(double x, double y) =>
      math.exp(-8 * (math.pow(x - 0.5, 2) + math.pow(y - 0.5, 2)));

  final whole = _peak(photo, (x, y, _) => center(x, y));
  final cloth = _peak(
    photo,
    (x, y, c) => background.any((b) => _near(b, c)) ? 0 : center(x, y),
  );
  // 바탕을 빼고 남은 게 거의 없으면 옷이 사진을 꽉 채운 것이다
  final filled = cloth == null || cloth.total < whole!.total * 0.1;
  return (filled ? whole : cloth)?.color.hex;
}

/// 전신 코디 사진의 윗옷 · 아래옷 · 신발 자리 색. 못 읽으면 null.
/// 한 자리만 못 읽으면(바탕과 구분이 안 되면) 그 자리만 ''.
Future<({String top, String bottom, String shoes})?> lookColorsOf(
  String image,
) async {
  final photo = await _read(image);
  if (photo == null) return null;
  final background = _backgroundOf(photo);

  // 가운데 세로줄에서 높이만 나눠 본다 (0 = 맨 위, 1 = 맨 아래)
  String zone(double from, double to) {
    double inside(double x, double y) =>
        x > 0.33 && x < 0.67 && y > from && y < to ? 1 : 0;
    final all = _peak(photo, (x, y, _) => inside(x, y));
    final cloth = _peak(
      photo,
      (x, y, c) => background.any((b) => _near(b, c)) ? 0 : inside(x, y),
    );
    if (all == null || cloth == null) return '';
    return cloth.total < all.total * 0.08 ? '' : cloth.color.hex;
  }

  final look = (
    top: zone(0.22, 0.45),
    bottom: zone(0.54, 0.78),
    shoes: zone(0.88, 0.97),
  );
  return '${look.top}${look.bottom}${look.shoes}'.isEmpty ? null : look;
}

/// Color → '#RRGGBB'
String hexOf(ui.Color c) =>
    '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

// ── 아래는 픽셀 계산 ──

typedef _Photo = ({Uint8List rgba, int width, int height});
typedef _Rgb = ({int r, int g, int b});

extension on _Rgb {
  String get hex => hexOf(ui.Color.fromARGB(255, r, g, b));
}

bool _near(_Rgb a, _Rgb b) {
  final dr = a.r - b.r, dg = a.g - b.g, db = a.b - b.b;
  return dr * dr + dg * dg + db * db < 26 * 26;
}

/// 사진 → 폭 72px로 줄인 픽셀
Future<_Photo?> _read(String image) async {
  try {
    final bytes = image.startsWith('data:image/')
        ? base64Decode(image.substring(image.indexOf(',') + 1))
        : await _download(image);
    if (bytes == null) return null;
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 72);
    final frame = (await codec.getNextFrame()).image;
    final data = await frame.toByteData();
    final (width, height) = (frame.width, frame.height);
    frame.dispose();
    codec.dispose();
    if (data == null) return null;
    return (rgba: data.buffer.asUint8List(), width: width, height: height);
  } catch (_) {
    return null; // 깨진 사진 · 막힌 주소 · 시간 초과
  }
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

/// 사진 테두리의 20% 이상을 차지하는 색 = 바탕 (벽 · 바닥처럼 둘 이상일 수 있어 3개까지)
List<_Rgb> _backgroundOf(_Photo photo) {
  final found = <_Rgb>[];
  double? border;
  while (found.length < 3) {
    final next = _peak(photo, (x, y, c) {
      final edge = x < 0.05 || x > 0.95 || y < 0.05 || y > 0.95;
      return edge && !found.any((b) => _near(b, c)) ? 1 : 0;
    });
    if (next == null) break;
    border ??= next.total;
    if (next.mass < border * 0.2) break;
    found.add(next.color);
  }
  return found;
}

/// 무게가 가장 많이 모인 색. 투명한 픽셀은 세지 않는다.
/// 색을 16×16×16칸으로 나눠 이웃 칸까지 묶어 고른 뒤, 그 픽셀들의 평균을 낸다.
({_Rgb color, double mass, double total})? _peak(
  _Photo photo,
  double Function(double x, double y, _Rgb c) weight,
) {
  // 칸마다 [무게, r 합, g 합, b 합]
  final bins = <int, List<double>>{};
  var total = 0.0;
  for (var i = 0; i + 3 < photo.rgba.length; i += 4) {
    if (photo.rgba[i + 3] < 230) continue;
    final c = (r: photo.rgba[i], g: photo.rgba[i + 1], b: photo.rgba[i + 2]);
    final pixel = i ~/ 4;
    final w = weight(
      (pixel % photo.width + 0.5) / photo.width,
      (pixel ~/ photo.width + 0.5) / photo.height,
      c,
    );
    if (w <= 0) continue;
    total += w;
    final bin = bins.putIfAbsent(
      _bin(c.r >> 4, c.g >> 4, c.b >> 4),
      () => List.filled(4, 0),
    );
    bin[0] += w;
    bin[1] += w * c.r;
    bin[2] += w * c.g;
    bin[3] += w * c.b;
  }

  List<double>? best;
  for (final key in bins.keys) {
    final (r, g, b) = (key ~/ 1024, key ~/ 32 % 32, key % 32);
    final sum = List.filled(4, 0.0);
    for (var n = 0; n < 27; n++) {
      final bin = bins[_bin(r + n ~/ 9 - 1, g + n ~/ 3 % 3 - 1, b + n % 3 - 1)];
      if (bin == null) continue;
      for (var k = 0; k < 4; k++) {
        sum[k] += bin[k];
      }
    }
    if (best == null || sum[0] > best[0]) best = sum;
  }
  if (best == null) return null;
  int mean(int k) => (best![k] / best[0]).round().clamp(0, 255);
  return (
    color: (r: mean(1), g: mean(2), b: mean(3)),
    mass: best[0],
    total: total,
  );
}

/// 칸 번호 (이웃을 셀 때 -1 · 16이 다른 칸과 겹치지 않게 32씩 띄운다)
int _bin(int r, int g, int b) => r * 1024 + g * 32 + b;
