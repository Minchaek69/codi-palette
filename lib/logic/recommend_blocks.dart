// 영감의 '다른 추천' — 무작위가 아니라 그날 날씨에 맞는 순서대로 코디를 늘어놓는다.
// 점수는 오늘 추천(outfit.dart)과 같은 것을 써서, 내 옷만 볼 때 첫 추천이 오늘 탭과 같다.
import '../models/item.dart';
import '../models/my_style.dart';
import '../models/weather.dart';
import 'inspire.dart';
import 'josa.dart';
import 'outfit.dart';

/// 추천 하나: 블록 네 칸에 놓을 옷과 그 이유
typedef BlockIdea = ({
  Blocks blocks,
  List<String> reasons,
  List<String> cautions,
  double score,
});

const _freshPerKind = 7; // 새 옷은 종류마다 가장 알맞은 것만 맞춰 본다
const _minePerKind = 6; // 새 옷과 맞춰 볼 내 옷
const _enough = 4; // 다 맞는 코디가 이만큼 있으면 조금 어긋난 것은 권하지 않는다
const _tooFar = 22; // 첫 추천보다 이만큼 낮은 것은 권하지 않는다 (outfit.dart와 같은 값)

/// 좋은 순서대로 최대 [count]개. 같은 조건이면 늘 같은 결과다.
/// - [locked]에 든 블록은 [current]의 옷을 그대로 둔다 (겉옷 '없음'도).
/// - 아직 없는 옷(owned == false)이 섞여 있으면 하나만 끼우고 나머지는 내 옷으로 맞춘다.
///   내 옷이 하나도 없는 자리는 새 옷으로 채운다.
List<BlockIdea> recommendBlocks({
  required BlockOptions options,
  required Blocks current,
  required Set<BlockSlot> locked,
  required DayWeather weather,
  required String look,
  Set<String> liked = const {},
  Set<String> recentlyWorn = const {},
  MyStyle taste = const MyStyle(),
  bool free = false,
  int count = 12,
}) {
  if (count < 1) return const [];
  final fixed = {for (final s in locked) s: ?current[s]};
  // 고정한 원피스는 아래옷 자리까지 맡는다
  final dress = isDress(fixed[BlockSlot.top]);
  final worn = [
    for (final MapEntry(key: s, value: i) in fixed.entries)
      if (!(dress && s == BlockSlot.bottom)) i,
  ];

  // 고정하지 않은 자리에 놓을 수 있는 옷
  bool usable(BlockSlot s, Item i) => !isDress(i)
      ? !(dress && s == BlockSlot.bottom)
      : look != '운동' && fixed[BlockSlot.bottom] == null;
  List<Item> pool(BlockSlot s, {required bool owned}) => [
    if (!locked.contains(s))
      for (final i in (options[s] ?? const <Item?>[]).nonNulls)
        if (i.owned == owned && usable(s, i)) i,
  ];
  final mine = {for (final s in BlockSlot.values) s: pool(s, owned: true)};
  final fresh = {for (final s in BlockSlot.values) s: pool(s, owned: false)};
  final needsOuter = targetFor(weather, look).outer > 0;

  OutfitRequest ask(Iterable<Item> closet, {Item? must}) => OutfitRequest(
    closet: closet.toList(),
    weather: weather,
    look: look,
    liked: liked,
    recentlyWorn: recentlyWorn,
    taste: taste,
    free: free,
    mustInclude: must,
    fixed: worn,
  );

  // 내 옷이 하나도 없는 자리
  final tops = mine[BlockSlot.top]!;
  bool bare(BlockSlot s) =>
      mine[s]!.isEmpty &&
      switch (s) {
        BlockSlot.outer => needsOuter,
        // 내 원피스뿐이면 아래옷은 없어도 된다
        BlockSlot.bottom => tops.isEmpty || !tops.every(isDress),
        _ => true,
      };
  final filler = [
    for (final s in BlockSlot.values)
      if (bare(s)) ...fresh[s]!,
  ];

  final closet = [...mine.values.expand((l) => l)];
  final wantsNew = filler.isEmpty && worn.every((i) => i.owned);
  var found = wantsNew
      ? _withOneNew(ask, closet, fresh, needsOuter, count)
      : null;
  if (found == null || found.outfits.isEmpty) {
    // 고르는 동안만 내 옷인 셈 친다
    final request = ask([
      ...closet,
      for (final i in filler) i.copyWith(owned: true),
    ]);
    final all = recommendOutfits(
      request,
      count: count * 2,
      explain: false,
      vary: true,
      layer: false, // 블록의 윗옷 자리는 하나다
    );
    found = (outfits: all, request: request);
  }

  final byId = {
    for (final i in options.values.expand((l) => l).nonNulls) i.id: i,
    for (final i in worn) i.id: i,
  };
  List<Item> real(Outfit o) => [for (final i in o.items) byId[i.id] ?? i];
  var outfits = found.outfits;
  // 되도록: 위아래를 갖춘 것 · 채울 자리에 새 옷이 든 것 · 내 옷이 한 벌은 보이는 것
  for (final good in <bool Function(Outfit)>[
    (o) => !o.missing.contains('상의') && !o.missing.contains('하의'),
    if (filler.isNotEmpty) (o) => real(o).any((i) => !i.owned),
    (o) => real(o).any((i) => i.owned),
  ]) {
    if (outfits.any(good)) outfits = outfits.where(good).toList();
  }
  if (outfits.isEmpty) return const [];

  // 날씨에 다 맞는 것이 넉넉하면 그것만, 모자라면 한 가지 어긋난 것까지
  final least = outfits.first.off;
  final right = outfits.where((o) => o.off <= least).length;
  final limit = right >= _enough ? least : least + 1;
  return [
    for (final o in outfits.where((o) => o.off <= limit).take(count))
      _ideaOf(
        explainOutfit(o, found.request),
        real(o),
        current: current,
        locked: locked,
        fixed: worn,
        request: found.request,
      ),
  ];
}

typedef _Found = ({List<Outfit> outfits, OutfitRequest request});

/// 내 옷에 새 옷을 딱 하나 끼운 코디. 오늘 날씨와 분위기에 맞는 새 옷만 맞춰 본다.
_Found _withOneNew(
  OutfitRequest Function(Iterable<Item>, {Item? must}) ask,
  List<Item> closet,
  Map<BlockSlot, List<Item>> fresh,
  bool needsOuter,
  int count,
) {
  final request = ask(closet);
  final few = _fittest(closet, request, _minePerKind);
  final wanted = [
    for (final MapEntry(key: s, value: list) in fresh.entries)
      if (s != BlockSlot.outer || needsOuter) ...list,
  ];
  // 딱 맞는 새 옷이 하나도 없을 때만 한 가지 어긋난 옷까지 본다
  final off = {for (final i in wanted) i: itemFit(i, request).off};
  final limit = off.values.contains(0) ? 0 : 1;
  final tries = _fittest(
    wanted.where((i) => off[i]! <= limit),
    request,
    _freshPerKind,
  );

  final pool = <(Item, Outfit)>[
    for (final i in tries)
      for (final o in recommendOutfits(
        ask(few, must: i),
        count: 3,
        explain: false,
        vary: true,
        layer: false,
      ))
        (i, o),
  ];
  // 점수 높은 순으로 고르되, 앞에서 나온 옷과 종류는 뒤로 미룬다
  final used = <String, int>{};
  int repeats(Item fresh, Outfit o) =>
      o.items.fold(0, (n, i) => n + (used[i.id] ?? 0)) * 8 +
      (used[fresh.id] ?? 0) * 12 +
      (used[fresh.category] ?? 0) * 10;
  final picked = <Outfit>[];
  while (picked.length < count && pool.isNotEmpty) {
    var top = 0;
    var best = double.negativeInfinity;
    for (final (n, (i, o)) in pool.indexed) {
      final rank = o.rank - repeats(i, o);
      if (rank > best) (top, best) = (n, rank);
    }
    final (i, o) = pool.removeAt(top);
    if (picked.isNotEmpty && o.score < picked.first.score - _tooFar) continue;
    picked.add(o);
    for (final key in [i.category, for (final p in o.items) p.id]) {
      used[key] = (used[key] ?? 0) + 1;
    }
  }
  return (outfits: picked, request: request);
}

/// 종류마다 그날에 가장 잘 맞는 [count]벌. 똑같이 맞으면 id 순이라 늘 같은 결과다
List<Item> _fittest(Iterable<Item> items, OutfitRequest r, int count) {
  final byKind = <String, List<(Item, ({int off, double score}))>>{};
  for (final i in items) {
    byKind.putIfAbsent(i.category, () => []).add((i, itemFit(i, r)));
  }
  return [
    for (final l in byKind.values)
      for (final (i, _)
          in (l..sort((a, b) {
                final byOff = a.$2.off - b.$2.off;
                if (byOff != 0) return byOff;
                final byScore = b.$2.score.compareTo(a.$2.score);
                return byScore != 0 ? byScore : a.$1.id.compareTo(b.$1.id);
              }))
              .take(count))
        i,
  ];
}

/// 코디를 블록 네 칸으로 옮긴다. 옷이 없는 자리는 null
BlockIdea _ideaOf(
  Outfit o,
  List<Item> items, {
  required Blocks current,
  required Set<BlockSlot> locked,
  required List<Item> fixed,
  required OutfitRequest request,
}) {
  Item? of(BlockSlot s) => items
      .where(
        (i) => i.category == s.category || s == BlockSlot.top && isDress(i),
      )
      .firstOrNull;
  // 원피스에 가려진 아래옷은 보이지 않으니 그대로 둔다
  final hidden = isDress(of(BlockSlot.top));
  final fresh = items.where((i) => !i.owned).toList();
  return (
    blocks: {
      for (final s in BlockSlot.values)
        s: locked.contains(s) || (hidden && s == BlockSlot.bottom)
            ? current[s]
            : of(s),
    },
    reasons: [
      ...o.reasons,
      if (fresh.length == 1 && items.length > 1)
        '새 옷은 ${fresh.first.name} 하나예요. 나머지는 내 옷이에요',
    ],
    cautions: [
      ...o.cautions,
      // 고정한 옷은 날씨에 안 맞아도 그대로 두되, 안 맞는다고 말한다
      for (final i in fixed)
        if (gapOn(i, request) != 0 &&
            !o.cautions.any((c) => c.contains(i.name)))
          '고정한 ${josa(i.name, '은', '는')} 이 기온엔 '
              '${gapOn(i, request) > 0 ? '더울' : '추울'} 수 있어요',
    ],
    score: o.rank,
  );
}

/// 눈에 보이는 옷으로 만든 이름표 — 같은 조합인지 견줄 때 쓴다
String ideaKey(Blocks b) => outfitOf(b).map((i) => i.id).join('+');

/// '다른 추천'을 누를 때마다 순위를 따라 하나씩 내려간다. 본 것은 [seen]에 적어 두고,
/// 다 봤으면 처음부터 다시 보여 준다. 다른 조합이 있으면 방금과 같은 것은 주지 않는다.
/// 날씨 · 고정 · 옷이 바뀌어 [ideas]를 새로 만들면 [seen]도 비워야 한다.
Blocks? nextIdea(List<BlockIdea> ideas, Blocks current, Set<String> seen) {
  if (ideas.isEmpty) return null;
  final now = ideaKey(current);
  BlockIdea? first(bool Function(String key) ok) =>
      ideas.where((i) => ok(ideaKey(i.blocks))).firstOrNull;
  var next = first((k) => k != now && !seen.contains(k));
  if (next == null) {
    seen.clear();
    next = first((k) => k != now) ?? ideas.first;
  } else {
    seen.add(now); // 처음 놓여 있던 코디도 본 것이다
  }
  seen.add(ideaKey(next.blocks));
  return next.blocks;
}

/// 추천을 한 줄로 — 예) '낮 체감 1° · 바람 8m/s — 롱패딩에 니트' · '낮 29° — 겉옷 없이 가볍게'
String headline(BlockIdea idea, DayWeather w) {
  final sky = [
    w.dayTemp,
    if (w.isWindy) w.windText.replaceFirst('최대', '바람').replaceFirst('순간', '돌풍'),
    if (w.isForecast && w.isWet)
      w.code >= 51 ? w.label : '비 올 확률 ${w.rainChance}%',
  ].join(' · ');
  final b = idea.blocks;
  final outer = b[BlockSlot.outer], top = b[BlockSlot.top];
  final bottom = isDress(top) ? null : b[BlockSlot.bottom];
  final body = [?top, ?bottom].map(kindOf).join('에 ');
  final need = warmthTargetFor(w).outer;
  final wear = switch (outer) {
    final o? when need == 0 && o.warmth == 3 =>
      '${josa(kindOf(o), '은', '는')} 두고 나가세요',
    final o? when need == 0 => '${josa(kindOf(o), '은', '는')} 벗어도 돼요',
    final o? => top == null ? kindOf(o) : '${kindOf(o)}에 ${kindOf(top)}',
    null when need == 3 => '$body, 겉옷이 꼭 필요해요',
    null when need > 0 => '$body, 겉옷이 있으면 좋아요',
    null when w.feels >= 23 && (top?.warmth ?? 1) == 1 => '겉옷 없이 가볍게',
    null => '겉옷 없이 $body',
  };
  return '$sky — $wear';
}
