// 사면 좋은 한 벌 — 그날의 날씨 · 일정에 맞춰, 아직 없는 옷으로 코디를 만든다.
//   첫 벌은 모두 새 옷, 그다음부터는 가진 옷을 다시 쓰고 한 가지만 새로 산다.
import '../models/item.dart';
import '../models/weather.dart';
import 'outfit.dart';
import 'shopping.dart';
import 'wearer.dart';

const _kinds = ['아우터', '상의', '하의', '신발'];

/// [r]과 같은 날에 입을, 도감 옷이 하나 이상 든 코디를 최대 [count]벌.
/// 도감에서 이미 옷장에 넣은 옷은 다시 권하지 않는다
List<Outfit> outfitsToBuy(
  OutfitRequest r,
  List<Item> catalog, {
  int count = 5,
}) {
  final mine = [
    for (final i in r.closet)
      if (i.owned) i,
  ];
  final have = {
    for (final i in mine)
      if (i.image.isNotEmpty) i.image,
  };
  final shop = [
    for (final i in wornBy(catalog, wearFor(r.taste, mine)))
      if (!have.contains(i.image)) i.copyWith(owned: true), // 고르는 동안만 내 옷인 셈 친다
  ];
  // 새로 살 옷이라 최애 · 이날 입기로 한 옷 · 다른 날 입은 옷은 따지지 않는다
  List<Outfit> pick(List<Item> from, int n) => recommendOutfits(
    OutfitRequest(
      closet: from,
      weather: r.weather,
      look: r.look,
      taste: r.taste,
      free: r.free,
      liked: r.liked,
    ),
    count: n,
    vary: true,
  );

  // 앞에서 권한 신발이 또 나오지 않게, 비슷하게 좋은 코디 중 신발이 다른 것을 고른다
  final shoes = <String>{};
  String? shoesOf(Outfit o) =>
      o.items.where((i) => i.category == '신발').firstOrNull?.image;
  List<Outfit> fresh(List<Item> from) {
    final all = pick(from, 4);
    if (all.isEmpty) return const [];
    final best = all.first.off;
    final one = all.firstWhere(
      (o) => o.off <= best && !shoes.contains(shoesOf(o)),
      orElse: () => all.first,
    );
    shoes.add(shoesOf(one) ?? '');
    return [one];
  }

  final found = <Outfit>[
    ...fresh(shop),
    // 한 가지만 새 옷 — 나머지는 가진 옷을 다시 쓴다
    ...[
      for (final k in _kinds)
        ...fresh([
          for (final i in mine)
            if (i.category != k) i,
          for (final i in shop)
            if (i.category == k) i,
        ]),
    ]..sort((a, b) => b.rank.compareTo(a.rank)),
  ];
  final real = {for (final i in catalog) i.id: i};
  final seen = <String>{};
  return [
    for (final o in found)
      if (o.items.any((i) => real.containsKey(i.id)) &&
          seen.add(o.items.map((i) => i.id).join('+')))
        Outfit(
          items: [for (final i in o.items) real[i.id] ?? i],
          score: o.score,
          off: o.off,
          reasons: o.reasons,
          cautions: o.cautions,
          missing: o.missing,
        ),
  ].take(count).toList();
}

/// [item]을 가진 옷과 돌려 입을 수 있는 코디 수 — 그날 하루가 기준이다
int waysOn(Item item, List<Item> closet, DayWeather weather, String look) =>
    adviseOn(item, closet, [
      (title: '', look: look, weather: weather),
    ]).outfitCount;

/// 일 년 동안 [item]을 가진 옷과 돌려 입을 수 있는 코디 수 (달마다 서울 평년 기온)
int waysInYear(Item item, List<Item> closet) => adviseOn(item, closet, [
  for (var m = 1; m <= 12; m++)
    (
      title: '',
      look: item.look,
      weather: DayWeather.typical(DateTime(2026, m, 15)),
    ),
]).outfitCount;

/// '6가지 이상' — 세는 데 한도가 있어, 넘으면 넘었다고 말한다
String waysText(int n) => n >= maxOutfits ? '$maxOutfits가지 이상' : '$n가지';
