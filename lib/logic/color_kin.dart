// 색이 얼마나 닮았는지 · 색의 한국어 이름 — 사람 눈에 맞춘 OKLab으로 잰다.
// RGB 거리는 어두운 색을 모두 비슷하다고 보아 남색 옆에 갈색이 나온다. 여기서는 색조 차이를 세 배로 쳐서 가려낸다.
import 'dart:math' as math;
import 'dart:ui' show Color;

import '../models/item.dart';

typedef _Lab = ({double l, double a, double b});

_Lab _lab(Color c) {
  double linear(double v) =>
      v <= 0.04045 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  double root(double v) => math.pow(v, 1 / 3).toDouble();
  final (r, g, b) = (linear(c.r), linear(c.g), linear(c.b));
  final l = root(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
  final m = root(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
  final s = root(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
  return (
    l: 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s,
    a: 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s,
    b: 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s,
  );
}

/// 두 색의 차이 (0 = 같은 색). 밝기보다 색조가 다른 것을 더 크게 본다
double colorGap(Color a, Color b) {
  final (x, y) = (_lab(a), _lab(b));
  final hue = 3 * math.sqrt(math.pow(x.a - y.a, 2) + math.pow(x.b - y.b, 2));
  return math.sqrt(math.pow(x.l - y.l, 2) + hue * hue);
}

/// 색이 얼마나 또렷한지 (무채색 = 0)
double colorfulness(Color c) {
  final lab = _lab(c);
  return math.sqrt(lab.a * lab.a + lab.b * lab.b);
}

/// 닮은 정도를 말로. 닮지 않았으면 null
String? kinWord(double gap) => gap < 0.045
    ? '거의 같은 색'
    : gap < closeGap
    ? '비슷한 색'
    : null;

/// 이보다 가까워야 '비슷한 색'이라고 말한다
const closeGap = 0.1;

/// 화면에 적는 유사도 %
int kinPercent(double gap) => ((1 - gap / 0.35).clamp(0.0, 1.0) * 100).round();

/// [target]과 색이 가까운 옷부터. [within]보다 먼 옷은 뺀다
List<({Item item, double gap})> closestColors(
  Color target,
  Iterable<Item> items, {
  int topN = 3,
  double within = double.infinity,
  Set<String> except = const {},
}) {
  final found = [
    for (final i in items)
      if (!except.contains(i.id)) (item: i, gap: colorGap(target, i.swatch)),
  ]..sort((a, b) => a.gap.compareTo(b.gap));
  return found.where((m) => m.gap < within).take(topN).toList();
}

/// 가장 가까운 색의 이름 (예: 네이비)
String colorNameOf(Color c) => _names
    .reduce(
      (a, b) => colorGap(c, Color(b.$1)) < colorGap(c, Color(a.$1)) ? b : a,
    )
    .$2;

/// 옷의 색 이름 — 옷 이름에 적은 색이 있으면 그 말을 그대로 쓴다 (예: 카멜 코트 → 카멜)
String colorNameOfItem(Item i) {
  final first = i.name.split(' ').first;
  return i.name.contains(' ') && _colorWord.hasMatch(first)
      ? first
      : colorNameOf(i.swatch);
}

final _colorWord = RegExp(
  [
    for (final (_, name) in _names)
      if (!name.contains(' ')) name,
    ...['크림', '실버', '골드', '연청', '중청', '진청', '플럼', '브릭', '레몬', '라벤더'],
    ...['흰', '검정', '회색', '파란', '빨간', '초록', '노란', '남색', '갈색'],
  ].join('|'),
);

const _names = [
  (0xFFF7F7F5, '화이트'),
  (0xFFF2EEE3, '아이보리'),
  (0xFFE8DCC8, '크림 베이지'),
  (0xFFDDD5C7, '오트밀'),
  (0xFFC9B79A, '베이지'),
  (0xFFB08E68, '카멜'),
  (0xFFA9774B, '카멜'),
  (0xFF7E5A43, '브라운'),
  (0xFF6B5648, '브라운'),
  (0xFF433B35, '다크브라운'),
  (0xFFC9CBCF, '라이트그레이'),
  (0xFF97999E, '그레이'),
  (0xFF6A6D72, '그레이'),
  (0xFF45484D, '차콜'),
  (0xFF1C1D1F, '블랙'),
  (0xFF2B3A55, '네이비'),
  (0xFF272D3C, '네이비'),
  (0xFF6D87A8, '데님블루'),
  (0xFF41597C, '딥블루'),
  (0xFF2F62B5, '블루'),
  (0xFFB4C8DA, '스카이'),
  (0xFFBFDCCF, '민트'),
  (0xFF7FB3B8, '민트블루'),
  (0xFFA5AF9B, '세이지'),
  (0xFF5C8F68, '그린'),
  (0xFF2D4536, '다크그린'),
  (0xFF77755C, '카키'),
  (0xFF4A4532, '올리브'),
  (0xFFC4BAD6, '라일락'),
  (0xFF75608F, '퍼플'),
  (0xFFE3C3C4, '핑크'),
  (0xFFB98A85, '더스티핑크'),
  (0xFFE09281, '코랄'),
  (0xFFB0413E, '레드'),
  (0xFFE02A45, '레드'),
  (0xFF7A3B45, '버건디'),
  (0xFF45191E, '버건디'),
  (0xFFEFE3B0, '버터'),
  (0xFFD3AC4E, '머스터드'),
  (0xFFD9803F, '오렌지'),
];
