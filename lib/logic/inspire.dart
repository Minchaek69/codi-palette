// 영감 블록 계산 — 블록에 넣을 옷 고르기 · 무작위 섞기 · 맞춘 코디에 대한 의견 · 사진 색과 가까운 옷 찾기.
// 화면 없이 테스트할 수 있게 math.Random을 밖에서 받는다.
import 'dart:math' as math;
import 'dart:ui' show Color;

import '../models/item.dart';
import '../models/plan.dart';
import '../models/weather.dart';
import '../widgets/color_match.dart';
import 'outfit.dart';
import 'style_profile.dart';

/// 위에서 아래로 쌓는 블록 네 개
enum BlockSlot {
  outer('겉옷', '아우터'),
  top('윗옷', '상의'),
  bottom('아래옷', '하의'),
  shoes('신발', '신발');

  const BlockSlot(this.label, this.category);
  final String label;
  final String category; // 이 블록이 비었을 때 추가할 종류
}

/// 블록마다 고를 수 있는 옷. 겉옷의 null은 '없음'이다.
typedef BlockOptions = Map<BlockSlot, List<Item?>>;

/// 블록마다 지금 놓인 옷
typedef Blocks = Map<BlockSlot, Item?>;

/// 원피스는 윗옷 자리에 놓이고 아래옷 자리까지 차지한다
bool isDress(Item? i) => i?.category == '원피스';

BlockOptions blockOptions(List<Item> items) {
  List<Item?> of(String c) => [
    for (final i in items)
      if (i.category == c) i,
  ];
  final outers = of('아우터');
  return {
    BlockSlot.outer: [...outers, if (outers.isNotEmpty) null],
    BlockSlot.top: [...of('상의'), ...of('원피스')],
    BlockSlot.bottom: of('하의'),
    BlockSlot.shoes: of('신발'),
  };
}

/// 고른 옷이 목록에 아직 있으면 그대로, 지워졌거나 고른 적이 없으면 첫 옷을 놓는다
Blocks placeBlocks(BlockOptions options, Blocks chosen) => {
  for (final MapEntry(key: slot, value: list) in options.entries)
    slot: list.isEmpty
        ? null
        : list.firstWhere(
            (i) => chosen.containsKey(slot) && i?.id == chosen[slot]?.id,
            orElse: () => list.first,
          ),
};

/// 실제로 입는 옷만 위에서 아래 순서로 (원피스면 아래옷은 뺀다)
List<Item> outfitOf(Blocks b) => [
  ?b[BlockSlot.outer],
  ?b[BlockSlot.top],
  if (!isDress(b[BlockSlot.top])) ?b[BlockSlot.bottom],
  ?b[BlockSlot.shoes],
];

String _comboKey(Blocks b) => outfitOf(b).map((i) => i.id).join('+');

/// 고정하지 않은 블록을 새로 뽑는다. [weightOf]가 없으면 모두 같은 확률.
/// 다른 조합이 하나라도 있으면 방금과 같은 조합은 내지 않는다.
Blocks shuffleBlocks({
  required BlockOptions options,
  required Blocks current,
  required Set<BlockSlot> locked,
  required math.Random random,
  double Function(Item? item)? weightOf,
}) {
  List<Item?> pool(BlockSlot slot) {
    final all = options[slot] ?? const [];
    if (slot != BlockSlot.top || !locked.contains(BlockSlot.bottom)) return all;
    // 아래옷을 고정했으면 그 자리를 덮는 원피스는 뽑지 않는다
    final tops = all.where((i) => !isDress(i)).toList();
    return tops.isEmpty ? all : tops;
  }

  final free = [
    for (final s in BlockSlot.values)
      if (!locked.contains(s) && pool(s).isNotEmpty) s,
  ];
  final next = {
    ...current,
    for (final s in free) s: _pick(pool(s), random, weightOf),
  };
  if (_comboKey(next) != _comboKey(current)) return next;

  // 우연히 같은 조합이 나왔다 → 보이는 블록 하나를 다른 옷으로 바꾼다
  for (final s in free..shuffle(random)) {
    if (s == BlockSlot.bottom && isDress(next[BlockSlot.top])) continue;
    final others = pool(s).where((i) => i?.id != current[s]?.id).toList();
    if (others.isEmpty) continue;
    next[s] = _pick(others, random, weightOf);
    break;
  }
  return next;
}

Item? _pick(
  List<Item?> pool,
  math.Random random,
  double Function(Item?)? weightOf,
) {
  if (weightOf == null) return pool[random.nextInt(pool.length)];
  final weights = [for (final i in pool) weightOf(i)];
  var r = random.nextDouble() * weights.fold(0.0, (a, b) => a + b);
  for (final (n, w) in weights.indexed) {
    r -= w;
    if (r < 0) return pool[n];
  }
  return pool.last;
}

/// '오늘 날씨에 맞게' 뽑을 때의 무게 — 두께가 맞고 평소 분위기에 가까울수록 자주 나온다
double todayWeight(Item? i, DayWeather w, {String? usualLook}) {
  final target = warmthTargetFor(w);
  if (i == null) return target.outer == 0 ? 3 : 0.05; // 겉옷 없음
  final warmth = const [1, 0.3, 0.08, 0.03][warmthGap(i, target).abs()];
  final look = usualLook == null
      ? 1
      : const [1, 0.6, 0.3, 0.15][lookGap(usualLook, i.look)];
  return (warmth * look).toDouble();
}

/// 코디에 대한 한 줄 의견
typedef Remark = ({bool good, String text});

/// 지금 놓인 코디를 날씨 · 색 · 분위기로 살펴본다. [weather]가 null이면 날씨 말은 하지 않는다.
List<Remark> remarksOn(
  List<Item> items,
  DayWeather? weather, {
  String? usualLook,
}) {
  final remarks = <Remark>[];
  void good(String text) => remarks.add((good: true, text: text));
  void bad(String text) => remarks.add((good: false, text: text));
  String names(Iterable<Item> list) => list.map((i) => i.name).join(', ');
  bool has(String c) => items.any((i) => i.category == c);

  final dressed = has('원피스') || (has('상의') && has('하의'));
  if (weather != null && dressed) {
    // 위아래 모두 운동복이고 그냥 입기엔 얇으면, 운동하는 날처럼 움직일 때를 기준으로 본다
    final body = items.where(
      (i) => const {'상의', '하의', '원피스'}.contains(i.category),
    );
    var target = warmthTargetFor(weather);
    final sporty =
        body.every((i) => i.look == '운동') &&
        body.any((i) => warmthGap(i, target) < 0);
    if (sporty) target = targetFor(weather, '운동');
    final temp = weather.isForecast ? '오늘 기온' : '평년 기온';
    final thin = items.where((i) => warmthGap(i, target) < 0);
    final thick = items.where(
      (i) =>
          warmthGap(i, target) > 0 ||
          (sporty && i.category == '아우터' && i.warmth == 3),
    );
    final needsOuter = target.outer > 0 && !has('아우터');
    if (needsOuter) bad('$temp에는 겉옷이 필요해요');
    if (thin.isNotEmpty) bad('$temp에는 얇아요: ${names(thin)}');
    if (thick.isNotEmpty) {
      bad('${sporty ? '움직이면' : '$temp에는'} 더울 수 있어요: ${names(thick)}');
    }
    if (!needsOuter && thin.isEmpty && thick.isEmpty) {
      good('$temp에 ${sporty ? '움직이기 알맞은' : '맞는'} 두께예요');
    }
    if (weather.isForecast && weather.isWet) {
      bad(
        weather.isSnow ? '눈 소식이 있어요. 미끄럽지 않은 신발이 좋아요' : '비 소식이 있어요. 우산을 챙기세요',
      );
    }
  }

  // 옷은 위에서 아래 순서라, 이웃한 둘이 몸에서 맞닿는 색이다
  final pairs = [
    for (var i = 1; i < items.length; i++) (items[i - 1], items[i]),
  ];
  double harmony((Item, Item) p) => colorHarmony(p.$1.swatch, p.$2.swatch);
  final clash = pairs.where((p) => harmony(p) < 0).firstOrNull;
  if (clash != null) {
    bad('색이 부딪힐 수 있어요: ${clash.$1.name} + ${clash.$2.name}');
  } else if (pairs.any((p) => harmony(p) < 0.5)) {
    good('반대되는 색이 만나 대비가 또렷해요');
  } else if (pairs.isNotEmpty) {
    good('맞닿는 색끼리 잘 어울려요');
  }

  final mixed = [
    for (final (n, a) in items.indexed)
      for (final b in items.skip(n + 1))
        if (lookGap(a.look, b.look) >= 2) (a, b),
  ].firstOrNull;
  if (mixed != null) {
    bad('분위기가 서로 달라요: ${mixed.$1.name} + ${mixed.$2.name}');
  } else if (usualLook != null && items.isNotEmpty) {
    items.any((i) => i.look == usualLook) &&
            items.every((i) => lookGap(usualLook, i.look) < 2)
        ? good('평소 자주 고른 $usualLook 분위기와 이어져요')
        : bad('평소 자주 고른 $usualLook 분위기와는 조금 달라요');
  }
  return remarks;
}

/// 최근 코디 [last]번으로 본 평소 스타일 ([plans]는 날짜순)
StyleProfile recentStyle(
  List<Plan> plans,
  List<Item> closet,
  DateTime today, {
  int last = 7,
}) {
  final worn = [
    for (final p in plans)
      if (p.outfit.isNotEmpty && !p.date.isAfter(today)) p,
  ];
  return StyleProfile.from(
    worn.skip(math.max(0, worn.length - last)).toList(),
    closet,
    until: today,
  );
}

/// 평소 스타일을 한 문장으로. 기록이 없으면 없다고 말한다.
String usualStyleLine(StyleProfile p) => switch (p.look) {
  null => '아직 입은 기록이 없어 평소 스타일은 몰라요. 코디를 정하면 여기에 쌓여요.',
  final look when p.wornDays == 1 => '기록이 아직 한 번뿐이에요. 그날은 $look 분위기의 옷이 많았어요.',
  '운동' => '최근 ${p.wornDays}번 중 운동할 때 입는 옷을 가장 자주 골랐어요',
  final look => '최근 ${p.wornDays}번 중 $look한 옷을 가장 자주 골랐어요',
};

/// 사진에서 읽은 색(블록별)과 가장 가까운 옷. 색이 없거나 그 종류의 옷이 없으면 넣지 않는다.
Map<BlockSlot, ColorMatch> matchLook(
  Map<BlockSlot, Color> zones,
  List<Item> closet,
) => {
  for (final MapEntry(key: slot, value: color) in zones.entries)
    slot: ?nearestColors(color, [
      for (final i in closet)
        if (i.category == slot.category) i,
    ], topN: 1).firstOrNull,
};
