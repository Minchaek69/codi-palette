// 코디 추천 — 날씨(두께) · 일정(분위기) · 색 조화 · 최근 입은 옷을 점수로 매겨 한 벌을 고른다.
// 서버나 AI 없이 순수 계산이라, 왜 골랐는지 이유를 그대로 화면에 보여 줄 수 있다.
import 'dart:math' as math;

import 'package:flutter/painting.dart' show Color, HSVColor;

import '../models/item.dart';
import '../models/weather.dart';
import 'josa.dart';

/// 추천에 필요한 조건 묶음
class OutfitRequest {
  const OutfitRequest({
    required this.closet,
    required this.weather,
    required this.look,
    this.liked = const {},
    this.recentlyWorn = const {},
    this.mustInclude,
  });

  final List<Item> closet; // 살까 고민 중인 옷(owned == false)은 섞여 있어도 쓰지 않는다
  final DayWeather weather;
  final String look; // Plan.look (planTypes의 값)
  final Set<String> liked; // 하트를 누른 옷 — 조금 더 먼저 고른다
  final Set<String> recentlyWorn; // 같은 날이나 앞뒤 날의 다른 일정에 입기로 한 옷 — 뒤로 미룬다
  final Item? mustInclude; // 꼭 넣을 옷 (쇼핑 후보를 맞춰 볼 때)
}

/// 추천 한 벌
class Outfit {
  const Outfit({
    required this.items,
    required this.score,
    this.reasons = const [],
    this.cautions = const [],
    this.missing = const [],
  });

  final List<Item> items; // 아우터 → 상의 → 하의(또는 원피스) → 신발 → 포인트 순
  final double score;
  final List<String> reasons; // 왜 골랐는지
  final List<String> cautions; // 아쉬운 점 · 챙길 것
  final List<String> missing; // 옷장에 하나도 없어 비운 종류
}

/// 기온에 맞는 두께. outer가 0이면 겉옷이 필요 없다.
class WarmthTarget {
  const WarmthTarget(this.top, this.bottom, this.outer);
  final int top;
  final int bottom;
  final int outer;
}

/// dressAdvice와 같은 온도에서 나눈다 — 문장과 추천이 어긋나지 않게
WarmthTarget warmthTargetFor(DayWeather w) => switch (w.feels) {
  >= 23 => const WarmthTarget(1, 1, 0),
  >= 18 => const WarmthTarget(1, 2, 0),
  >= 13 => const WarmthTarget(2, 2, 1),
  >= 7 => const WarmthTarget(2, 2, 2),
  >= 0 => const WarmthTarget(3, 2, 3),
  _ => const WarmthTarget(3, 3, 3),
};

/// 그날 할 일까지 본 두께. 운동하는 날은 몸이 더워지니 안에 입는 옷을 한 단계 얇게 본다
WarmthTarget targetFor(DayWeather w, String look) {
  final t = warmthTargetFor(w);
  if (look != '운동') return t;
  return WarmthTarget(
    math.max(1, t.top - 1),
    math.max(1, t.bottom - 1),
    t.outer,
  );
}

/// 그 종류의 옷에 알맞은 두께 — 오늘 · 쇼핑 · 영감이 모두 이 값을 쓴다
int warmthFor(String category, WarmthTarget t) => switch (category) {
  '상의' => t.top,
  '하의' => t.bottom,
  '원피스' => math.max(t.top, t.bottom),
  '아우터' => t.outer,
  '신발' => const [1, 2, 2, 3][t.outer],
  _ => t.top == 3 ? 3 : 1, // 머플러처럼 두꺼운 소품은 추운 날에만
};

/// 알맞은 두께에서 벗어난 만큼 (음수면 얇고 양수면 두껍다)
int warmthGap(Item i, WarmthTarget t) {
  final gap = i.warmth - warmthFor(i.category, t);
  return switch (i.category) {
    // 신발은 두 단계 어긋날 때만 따진다. 얇은 운동화는 추운 날에도 신는다
    '신발' => gap.abs() < 2 || (gap < 0 && i.look == '운동') ? 0 : gap,
    '포인트' => math.max(0, gap), // 가방 · 목걸이는 얇아도 괜찮다
    _ => gap,
  };
}

/// 그날 필요한 겉옷 · 옷차림을 한 문장으로
String dressAdvice(DayWeather w) => switch (w.feels) {
  >= 27 => '얇고 바람이 잘 통하는 옷이 좋아요.',
  >= 23 => '반팔이나 얇은 셔츠면 충분해요.',
  >= 18 => '긴팔 한 겹이 딱 좋은 기온이에요.',
  >= 13 => '얇은 겉옷을 하나 걸치세요.',
  >= 7 => '코트나 재킷이 필요해요.',
  >= 0 => '두꺼운 겉옷에 니트를 받쳐 입으세요.',
  _ => '많이 추워요. 패딩이나 두꺼운 코트로 단단히 입으세요.',
};

/// 분위기가 얼마나 어긋나는지 (0 = 딱 맞음, 3 = 많이 어긋남)
int lookGap(String want, String have) {
  if (want == have) return 0;
  const order = {'캐주얼': 0, '단정': 1, '포멀': 2};
  if (want == '운동') return have == '캐주얼' ? 1 : 3;
  if (have == '운동') return want == '캐주얼' ? 1 : 3;
  return ((order[want] ?? 0) - (order[have] ?? 0)).abs();
}

/// 옷 색 두 개의 조화 (-1 부딪힘 ~ 1 잘 어울림)
double colorHarmony(Color a, Color b) {
  if (isNeutral(a) || isNeutral(b)) {
    // 무채색 · 베이지는 어디에나 맞는다. 밝기 차이가 있으면 더 또렷하다
    final diff = (a.computeLuminance() - b.computeLuminance()).abs();
    return 0.6 + math.min(diff, 0.4);
  }
  final d = (HSVColor.fromColor(a).hue - HSVColor.fromColor(b).hue).abs();
  final hue = d > 180 ? 360 - d : d;
  if (hue <= 40) return 0.8; // 톤온톤 · 유사색
  if (hue >= 150) return 0.3; // 보색 — 또렷한 포인트
  return -0.7;
}

/// 색감이 약해 바탕으로 쓰기 좋은 색. 물 빠진 데님의 파랑도 바탕색으로 본다.
bool isNeutral(Color c) {
  final chroma =
      math.max(c.r, math.max(c.g, c.b)) - math.min(c.r, math.min(c.g, c.b));
  if (chroma < 0.2) return true;
  final hue = HSVColor.fromColor(c).hue;
  return chroma < 0.4 && hue >= 200 && hue <= 235;
}

const _slots = ['아우터', '상의', '하의', '원피스', '신발', '포인트'];
const _body = {'상의', '하의', '원피스'};
const _perSlot = 8; // 종류마다 점수 높은 8벌만 조합해 계산량을 묶는다
const _worthShowing = 22; // 1등보다 이만큼 넘게 떨어지는 코디는 권하지 않는다

/// 조건에 맞는 코디를 최대 [count]벌. 첫 벌이 가장 점수가 높고, 그다음은 앞에서 고른 상의 · 하의와
/// 덜 겹치는 쪽을 먼저 고른다. 권할 만한 것이 적으면 [count]보다 적게 돌려준다.
/// 옷이 부족하면 있는 것으로 맞추고 Outfit.missing에 빠진 종류를 적는다.
List<Outfit> recommendOutfits(OutfitRequest r, {int count = 3}) {
  final must = r.mustInclude;
  if (must != null && !_slots.contains(must.category)) return const [];
  final target = targetFor(r.weather, r.look);
  final scores = <Item, double>{}; // 옷마다 한 번만 계산한다
  final bySlot = {
    for (final s in _slots)
      s: must?.category == s
          ? [must!]
          : _best([
              for (final i in r.closet)
                if (i.category == s && i.owned && i.id != must?.id) i,
            ], r),
  };
  for (final i in bySlot.values.expand((l) => l)) {
    scores[i] = _itemScore(i, r);
  }

  // 몸통: 상의+하의 또는 원피스
  final bodies = <List<Item>>[];
  final tops = bySlot['상의']!, bottoms = bySlot['하의']!;
  if (must?.category != '원피스') {
    for (final t in tops.isEmpty ? <Item?>[null] : tops) {
      for (final b in bottoms.isEmpty ? <Item?>[null] : bottoms) {
        if (t != null || b != null) bodies.add([?t, ?b]);
      }
    }
  }
  // 운동하는 날에는 원피스를 권하지 않는다
  if (must?.category == '원피스' ||
      (r.look != '운동' && must?.category != '상의' && must?.category != '하의')) {
    bodies.addAll([
      for (final d in bySlot['원피스']!) [d],
    ]);
  }
  // 원피스로 한 벌이 되면, 위아래 중 하나가 빈 코디는 권하지 않는다
  bool whole(List<Item> b) => b.length == 2 || b.first.category == '원피스';
  if (bodies.any(whole)) bodies.removeWhere((b) => !whole(b));

  final needOuter = target.outer > 0 || must?.category == '아우터';
  final outers = <Item?>[
    if (needOuter) ...bySlot['아우터']!,
    // 선선한 정도면 패딩을 억지로 입느니 안 입는 쪽이 낫다
    if (must?.category != '아우터' && target.outer <= 1) null,
  ];
  if (outers.isEmpty) outers.add(null);
  final shoes = bySlot['신발']!.isEmpty ? <Item?>[null] : bySlot['신발']!;
  final points = <Item?>[
    if (must?.category != '포인트') null,
    ...bySlot['포인트']!.take(3),
  ];

  // 몸통마다 가장 좋은 조합 하나씩 — '다른 추천'이 정말 달라 보이게
  final harmony = <(Item, Item), double>{};
  final rest = <(double, List<Item>)>[];
  for (final body in bodies) {
    (double, List<Item>)? best;
    for (final o in outers) {
      for (final s in shoes) {
        for (final p in points) {
          final items = [?o, ...body, ?s, ?p];
          final bare = o == null && needOuter ? 18 : 0;
          final score = _score(items, scores, harmony) - bare;
          if (best == null || score > best.$1) best = (score, items);
        }
      }
    }
    rest.add(best!);
  }

  // 이미 고른 상의 · 하의가 또 나오면 뒤로 미룬다
  final picked = <(double, List<Item>)>[];
  double rank((double, List<Item>) c) => picked.fold(
    c.$1,
    (s, p) => s - 8 * c.$2.where((i) => _isBody(i) && p.$2.contains(i)).length,
  );
  while (picked.length < count && rest.isNotEmpty) {
    final next = rest.reduce((a, b) => rank(b) > rank(a) ? b : a);
    rest.remove(next);
    if (picked.isNotEmpty && next.$1 < picked.first.$1 - _worthShowing) {
      continue;
    }
    picked.add(next);
  }
  return [
    for (final (score, items) in picked)
      _explain(items, score, r, needOuter: needOuter, bySlot: bySlot),
  ];
}

bool _isBody(Item i) => _body.contains(i.category);

/// 점수 높은 순. 점수가 같으면 id 순이라, 옷장 순서가 달라도 같은 추천이 나온다
List<Item> _best(List<Item> items, OutfitRequest r) {
  final scored = [for (final i in items) (_itemScore(i, r), i)]
    ..sort((a, b) {
      final byScore = b.$1.compareTo(a.$1);
      return byScore != 0 ? byScore : a.$2.id.compareTo(b.$2.id);
    });
  return [for (final (_, i) in scored.take(_perSlot)) i];
}

/// 두께가 안 맞는 만큼의 감점. 추운데 얇은 옷은 더운 쪽보다 크게 깎는다
int _warmthPenalty(Item i, WarmthTarget t) {
  // 가방 · 목걸이는 날씨를 안 탄다. 머플러처럼 두꺼운 소품은 하트를 눌렀어도 추운 날로 미룬다
  if (i.category == '포인트') return i.warmth == 3 ? (3 - t.top) * 20 : 0;
  final gap = i.warmth - warmthFor(i.category, t);
  // 신발은 두께보다 분위기가 중요하다
  if (i.category == '신발') return gap * gap * 4;
  if (gap < 0) return -gap * (i.category == '원피스' ? 18 : 13);
  return gap * (gap + 1) * 5; // 한 단계는 10, 두 단계는 30
}

/// 옷 하나의 점수: 두께 · 분위기 · 비 · 하트 · 최근 착용
double _itemScore(Item i, OutfitRequest r) {
  final target = targetFor(r.weather, r.look);
  var s = -_warmthPenalty(i, target).toDouble();
  // 더운 날 두꺼운 윗옷은 벗을 수도 없어 더 깎는다
  if (_isUpper(i) && r.weather.feels >= 23 && i.warmth > target.top) s -= 6;
  // 운동하는 날은 운동복이 먼저다
  final gap = lookGap(r.look, i.look);
  s -= r.look == '운동' && gap == 1 ? 20 : const [0, 9, 26, 45][gap];
  // 단정해야 하는 날은 덜 갖춘 옷이 더 갖춘 옷보다 어색하다
  if (r.look == '단정' && i.look == '캐주얼') s -= 3;
  if (r.weather.isWet && _stainsEasily(i)) s -= 8;
  if (r.liked.contains(i.id)) s += 8;
  if (r.recentlyWorn.contains(i.id)) s -= _isUpper(i) ? 24 : 5;
  // 포인트는 없어도 되는 자리라, 잘 맞을 때만 더하는 쪽이 이긴다
  if (i.category == '포인트') s += target.top == 3 && i.warmth == 3 ? 4 : 1;
  // 한 벌로 끝나는 옷은 상의-하의 색을 맞춘 것과 같다
  if (i.category == '원피스') s += 6;
  return s;
}

bool _isUpper(Item i) => i.category == '상의' || i.category == '원피스';

/// 비 · 눈 오는 날 얼룩지기 쉬운 밝은 신발과 하의
bool _stainsEasily(Item i) =>
    const {'신발', '하의'}.contains(i.category) &&
    i.swatch.computeLuminance() > 0.6;

double _score(
  List<Item> items,
  Map<Item, double> scores,
  Map<(Item, Item), double> harmony,
) {
  var s = 100.0;
  for (final i in items) {
    s += scores[i]!;
  }
  for (final (a, b) in _pairs(items)) {
    s += (harmony[(a, b)] ??= colorHarmony(a.swatch, b.swatch)) * 8;
  }
  // 색감이 강한 옷이 셋 이상이면 어수선하다
  final colorful = items.where((i) => !isNeutral(i.swatch)).length;
  return s - math.max(0, colorful - 2) * 8;
}

Item? _of(List<Item> items, String category) =>
    items.where((i) => i.category == category).firstOrNull;

/// 색을 비교할 짝 — 몸에서 맞닿는 옷끼리
List<(Item, Item)> _pairs(List<Item> items) {
  final dress = _of(items, '원피스');
  final top = dress ?? _of(items, '상의');
  final bottom = dress ?? _of(items, '하의');
  final outer = _of(items, '아우터');
  final shoes = _of(items, '신발'), point = _of(items, '포인트');
  return [
    if (top != null && bottom != null && dress == null) (top, bottom),
    if (outer != null && top != null) (outer, top),
    if (shoes != null && bottom != null) (shoes, bottom),
    if (point != null && (outer ?? top) != null) (point, (outer ?? top)!),
  ];
}

/// 고른 옷을 다시 보고, 사실인 이유만 적는다
Outfit _explain(
  List<Item> items,
  double score,
  OutfitRequest r, {
  required bool needOuter,
  required Map<String, List<Item>> bySlot,
}) {
  final reasons = <String>[];
  final cautions = <String>[];
  final outer = _of(items, '아우터');
  final noOuter = bySlot['아우터']!.isEmpty;

  _explainWarmth(items, outer, r, reasons, cautions);
  _explainLook(items, r.look, reasons, cautions);
  _explainColor(items, reasons, cautions);

  if (items.any((i) => r.liked.contains(i.id))) {
    reasons.add('하트를 누른 옷을 넣었어요');
  }
  final upper = items.where(_isUpper).firstOrNull;
  if (upper != null && r.recentlyWorn.contains(upper.id)) {
    cautions.add('${josa(upper.name, '은', '는')} 가까운 다른 일정에도 입는 옷이에요');
  } else if (upper != null &&
      r.closet.any((i) => _isUpper(i) && r.recentlyWorn.contains(i.id))) {
    reasons.add('가까운 다른 일정과 겹치지 않는 ${upper.category}예요');
  }
  _explainSky(items, r.weather, cautions);

  final dress = _of(items, '원피스') != null;
  return Outfit(
    items: items,
    score: score,
    reasons: reasons,
    cautions: cautions,
    missing: [
      if (needOuter && noOuter) '아우터',
      if (!dress && _of(items, '상의') == null) '상의',
      if (!dress && _of(items, '하의') == null) '하의',
      if (_of(items, '신발') == null) '신발',
    ],
  );
}

void _explainWarmth(
  List<Item> items,
  Item? outer,
  OutfitRequest r,
  List<String> reasons,
  List<String> cautions,
) {
  final w = r.weather;
  final target = targetFor(r.weather, r.look);
  final temp =
      '${w.isForecast ? '' : '서울 평년 기온 '}'
      '${w.high.round()}° / ${w.low.round()}°';
  final gaps = {
    for (final i in items)
      if (_isBody(i) || i.category == '아우터') i: warmthGap(i, target),
  };
  final coldest = gaps.keys.reduce((a, b) => gaps[b]! < gaps[a]! ? b : a);
  final hottest = gaps.keys.reduce((a, b) => gaps[b]! > gaps[a]! ? b : a);
  final bare = outer == null && target.outer > 0;
  final shoes = _of(items, '신발');
  final shoesGap = shoes == null ? 0 : warmthGap(shoes, target);

  if (outer != null && target.outer == 0) {
    cautions.add('겉옷이 필요 없는 기온이라 ${josa(outer.name, '은', '는')} 더울 수 있어요');
  } else if (gaps[hottest]! > 0) {
    final name = josa(hottest.name, '은', '는');
    cautions.add(
      hottest == outer
          ? '$name 두꺼운 편이에요. 더우면 벗으세요'
          : '$name ${r.look == '운동' ? '움직이면' : '이 기온엔'} '
                '${gaps[hottest]! > 1 ? '더워요' : '조금 더울 수 있어요'}',
    );
  }
  if (bare) {
    cautions.add(
      target.outer == 1 ? '쌀쌀할 수 있으니 얇은 겉옷을 챙기세요' : '겉옷 없이는 추운 기온이에요',
    );
  }
  if (gaps[coldest]! < 0) {
    if (outer != null && gaps[outer]! >= 0) {
      reasons.add('$temp 날씨라 ${josa(outer.name, '으로', '로')} 보온했어요');
      cautions.add('${josa(coldest.name, '은', '는')} 얇으니 안에 한 겹 더 입으세요');
    } else {
      cautions.add('${josa(coldest.name, '이', '가')} 이 기온엔 얇아요. 겹쳐 입으세요');
    }
  } else if (gaps[hottest]! == 0 &&
      !bare &&
      shoesGap == 0 &&
      (outer == null || target.outer > 0)) {
    if (r.look != '운동') {
      reasons.add('$temp 날씨에 맞는 두께예요');
    } else if (outer?.warmth == 3) {
      cautions.add('${josa(outer!.name, '은', '는')} 움직이면 더울 수 있어요. 몸이 풀리면 벗으세요');
    } else {
      reasons.add('$temp, 움직이기 좋은 두께예요');
    }
  }
  if (shoesGap != 0) {
    cautions.add(
      '${josa(shoes!.name, '은', '는')} 이 기온엔 '
      '${shoesGap < 0 ? '발이 시릴 수 있어요' : '더워요'}',
    );
  }
}

void _explainLook(
  List<Item> items,
  String look,
  List<String> reasons,
  List<String> cautions,
) {
  final gaps = [for (final i in items) lookGap(look, i.look)];
  final off = gaps.indexWhere((g) => g >= 2);
  if (off >= 0) {
    cautions.add("${josa(items[off].name, '은', '는')} '$look' 분위기와 조금 달라요");
  } else if (gaps.every((g) => g == 0)) {
    reasons.add('$look 분위기로 맞췄어요');
  } else if (look == '운동' && !gaps.contains(0)) {
    cautions.add('운동복이 아니라 편한 옷이에요. 움직이기 좋은지 확인하세요');
  } else if (look == '단정' &&
      items.every((i) => i.look == '캐주얼' || i.category == '포인트')) {
    cautions.add('단정한 옷이 아니라 편한 옷이에요');
  } else {
    reasons.add('$look 분위기에 가깝게 맞췄어요');
  }
}

void _explainColor(
  List<Item> items,
  List<String> reasons,
  List<String> cautions,
) {
  final pairs = _pairs(items);
  if (pairs.isEmpty) return;
  final clash = pairs
      .where((p) => colorHarmony(p.$1.swatch, p.$2.swatch) < 0)
      .firstOrNull;
  if (clash != null) {
    final (a, b) = clash;
    cautions.add('${josa(a.name, '과', '와')} ${b.name}의 색이 부딪힐 수 있어요');
    return;
  }
  final accents = items.where((i) => !isNeutral(i.swatch)).toList();
  reasons.add(switch (accents.length) {
    0 => '차분한 색끼리라 무난하게 어울려요',
    1 => '${accents.first.name}의 색을 차분한 색이 받쳐 줘요',
    _ => '맞닿는 옷끼리 색이 부딪히지 않아요',
  });
}

void _explainSky(List<Item> items, DayWeather w, List<String> cautions) {
  if (w.isWet) {
    cautions.add(
      w.isSnow
          ? '눈 소식이 있어요. 미끄럽지 않은 신발이 좋아요'
          : w.code >= 51
          ? '비 소식이 있어요. 우산을 챙기세요'
          : '강수 확률이 ${w.rainChance}%예요. 우산을 챙기세요',
    );
    final light = items.where(_stainsEasily).firstOrNull;
    if (light != null) {
      cautions.add('${josa(light.name, '은', '는')} 밝은색이라 젖으면 얼룩질 수 있어요');
    }
  } else if (w.isForecast && w.high - w.low >= 12) {
    cautions.add('일교차가 커요. 벗고 입기 쉽게 겹쳐 입으세요');
  }
}
