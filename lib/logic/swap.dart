// 추천받은 코디에서 한 가지만 바꾸기 — 바꿀 수 있는 내 옷을 나머지와 잘 어울리는 순서로.
import '../models/item.dart';
import 'outfit.dart';
import 'styling.dart';
import 'wearer.dart';

/// [items] 중 [old] 자리에 대신 넣을 수 있는 [closet]의 옷들
List<Item> swapChoices(
  OutfitRequest r,
  List<Item> closet,
  List<Item> items,
  Item old,
) {
  final rest = [
    for (final i in items)
      if (i.id != old.id) i,
  ];
  // 원피스 안에 받쳐 입은 윗옷이면 얇은 옷만
  final under = old.category == '상의' && rest.any((i) => i.category == '원피스');
  final ranked = <(Item, double)>[];
  for (final i in wornBy(closet, wearFor(r.taste, closet))) {
    if (!i.owned || i.category != old.category || i.id == old.id) continue;
    if (under && !isInner(i)) continue;
    final o = recommendOutfits(
      OutfitRequest(
        closet: const [],
        weather: r.weather,
        look: r.look,
        liked: r.liked,
        free: r.free,
        taste: r.taste.copyWith(disliked: const []), // 직접 고를 때는 가리지 않는다
        fixed: [...rest, i],
      ),
      count: 1,
      explain: false,
    ).firstOrNull;
    ranked.add((i, o?.rank ?? double.negativeInfinity));
  }
  ranked.sort((a, b) {
    final by = b.$2.compareTo(a.$2);
    return by != 0 ? by : a.$1.id.compareTo(b.$1.id);
  });
  return [for (final (i, _) in ranked) i];
}

List<Item> swapped(List<Item> items, Item old, Item next) => [
  for (final i in items) i.id == old.id ? next : i,
];
