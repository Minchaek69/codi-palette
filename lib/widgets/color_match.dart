// 색 매칭 — 목표 색과 가장 가까운 아이템을 찾는다. 외부 패키지 없이 순수 Dart로 계산한다.
// 거리 공식은 "redmean"(사람 눈에 가깝게 가중치를 준 RGB 거리) 근사식을 쓴다.
import 'dart:math' as math;
import 'dart:ui' show Color;

import '../models/item.dart';

int _r(Color c) => (c.toARGB32() >> 16) & 0xFF;
int _g(Color c) => (c.toARGB32() >> 8) & 0xFF;
int _b(Color c) => c.toARGB32() & 0xFF;

/// 두 색의 거리(작을수록 비슷). redmean 근사식.
double colorDistance(Color a, Color b) {
  final r1 = _r(a), g1 = _g(a), b1 = _b(a);
  final r2 = _r(b), g2 = _g(b), b2 = _b(b);
  final rmean = (r1 + r2) / 2;
  final dr = (r1 - r2).toDouble();
  final dg = (g1 - g2).toDouble();
  final db = (b1 - b2).toDouble();
  return math.sqrt(
    (2 + rmean / 256) * dr * dr +
        4 * dg * dg +
        (2 + (255 - rmean) / 256) * db * db,
  );
}

/// 0(완전 일치)~100(매우 다름)으로 환산한 "다름 정도". 발표용 표시에 쓴다.
int matchPercent(double distance) {
  // redmean 최대 거리는 약 765. 100점 척도로 뒤집어 "유사도 %"를 만든다.
  final sim = (1 - (distance / 765)).clamp(0.0, 1.0);
  return (sim * 100).round();
}

/// 목표 색과 가까운 순으로 정렬한 결과 (self 제외 옵션)
class ColorMatch {
  const ColorMatch(this.card, this.distance);
  final Item card;
  final double distance;
  int get similarity => matchPercent(distance);
}

/// catalog에서 target과 가까운 색 N개를 거리 오름차순으로 돌려준다.
List<ColorMatch> nearestColors(
  Color target,
  List<Item> catalog, {
  int topN = 5,
  String? excludeId,
}) {
  final matches = <ColorMatch>[];
  for (final c in catalog) {
    if (excludeId != null && c.id == excludeId) continue;
    matches.add(ColorMatch(c, colorDistance(target, c.swatch)));
  }
  matches.sort((a, b) => a.distance.compareTo(b.distance));
  return matches.take(topN).toList();
}

// ─────────────────────────────────────────────────────────────
// 배색(搭配) — 색상환(HSL)에서 어울리는 색을 뽑고, 그 색과 가장 가까운 아이템을 찾는다.
// ─────────────────────────────────────────────────────────────

/// RGB(0~255) → HSL(h 0~360, s·l 0~1)
List<double> _rgbToHsl(Color c) {
  final r = _r(c) / 255, g = _g(c) / 255, b = _b(c) / 255;
  final mx = math.max(r, math.max(g, b));
  final mn = math.min(r, math.min(g, b));
  final l = (mx + mn) / 2;
  if (mx == mn) return [0, 0, l]; // 무채색
  final d = mx - mn;
  final s = l > 0.5 ? d / (2 - mx - mn) : d / (mx + mn);
  double h;
  if (mx == r) {
    h = (g - b) / d + (g < b ? 6 : 0);
  } else if (mx == g) {
    h = (b - r) / d + 2;
  } else {
    h = (r - g) / d + 4;
  }
  return [h * 60, s, l];
}

double _hue2rgb(double p, double q, double t) {
  if (t < 0) t += 1;
  if (t > 1) t -= 1;
  if (t < 1 / 6) return p + (q - p) * 6 * t;
  if (t < 1 / 2) return q;
  if (t < 2 / 3) return p + (q - p) * (2 / 3 - t) * 6;
  return p;
}

/// HSL → Color
Color _hslToColor(double h, double s, double l) {
  h = (h % 360) / 360;
  if (s == 0) {
    final v = (l * 255).round();
    return Color.fromARGB(255, v, v, v);
  }
  final q = l < 0.5 ? l * (1 + s) : l + s - l * s;
  final p = 2 * l - q;
  final r = _hue2rgb(p, q, h + 1 / 3);
  final g = _hue2rgb(p, q, h);
  final b = _hue2rgb(p, q, h - 1 / 3);
  return Color.fromARGB(
    255,
    (r * 255).round(),
    (g * 255).round(),
    (b * 255).round(),
  );
}

/// 배색 한 자리: 역할 이름 + 이론상 목표색 + 그 색과 가장 가까운 내 아이템
class Harmony {
  const Harmony(this.role, this.target, this.match);
  final String role; // 보색 · 유사색 등
  final Color target; // 색상환에서 계산한 이론 색
  final ColorMatch? match; // 카탈로그에서 가장 가까운 아이템
}

/// base 색을 기준으로 어울리는 색(보색·유사색 2개)을 색상환에서 뽑고,
/// 각 목표색과 가장 가까운 아이템을 catalog에서 찾아 돌려준다.
List<Harmony> coordinatedColors(
  Color base,
  List<Item> catalog, {
  String? excludeId,
}) {
  final hsl = _rgbToHsl(base);
  final h = hsl[0], s = hsl[1], l = hsl[2];
  // 무채색이면 명도만 바꿔 대비를 준다
  final targets = <String, Color>{
    '보색': _hslToColor(
      h + 180,
      s == 0 ? 0 : s,
      s == 0 ? (l > 0.5 ? 0.2 : 0.8) : l,
    ),
    '유사색 1': _hslToColor(h + 30, s, l),
    '유사색 2': _hslToColor(h - 30, s, l),
  };
  final used = <String>{?excludeId};
  final result = <Harmony>[];
  targets.forEach((role, target) {
    // 이미 다른 역할에 뽑힌 아이템는 제외해 겹치지 않게
    final near = catalog.where((c) => !used.contains(c.id)).toList();
    final best = nearestColors(target, near, topN: 1);
    final m = best.isEmpty ? null : best.first;
    if (m != null) used.add(m.card.id);
    result.add(Harmony(role, target, m));
  });
  return result;
}
