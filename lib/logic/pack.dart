// 가방 싸기 — 여행 날짜마다 그곳 날씨에 맞는 코디를 만들되, 가져갈 옷은 적게.
//   겉옷 · 신발은 한 번만 챙기고 바지는 돌려 입는다. 윗옷만 날마다 바꾼다.
import '../models/item.dart';
import '../models/weather.dart';
import 'outfit.dart';

/// 가방 하나
class Pack {
  const Pack({required this.days, required this.items});

  final List<({DayWeather weather, List<Item> items})> days; // 날마다 입을 옷
  final List<Item> items; // 가방에 넣을 옷 — 여러 날 입어도 한 번만

  /// 돌려 입어서 덜 챙기는 옷 수
  int get saved =>
      days.fold(0, (sum, d) => sum + d.items.length) - items.length;

  /// 이 옷을 며칠 입는지
  int daysOf(Item item) =>
      days.where((d) => d.items.any((i) => i.id == item.id)).length;
}

/// 가방에 아직 없으면 넣어야 하는 종류
const _needed = {'아우터', '하의', '신발'};

/// [first]는 첫날 입기로 이미 정해 둔 옷 (없으면 고른다)
Pack packFor(
  List<DayWeather> weather,
  OutfitRequest Function(DayWeather w, List<Item> closet) ask,
  List<Item> closet, {
  List<Item> first = const [],
}) {
  final bag = <String, Item>{};
  final worn = <String>{}; // 이미 입은 윗옷
  bool isTop(Item i) => i.category == '상의' || i.category == '원피스';

  Outfit? best(DayWeather w, List<Item> from) =>
      recommendOutfits(ask(w, from), count: 1).firstOrNull;

  final days = <({DayWeather weather, List<Item> items})>[];
  for (final w in weather) {
    var items = first;
    if (days.isNotEmpty || first.isEmpty) {
      // 입은 윗옷은 빼되, 윗옷이 그것뿐이면 다시 입는다
      final fresh = [
        for (final i in closet)
          if (!worn.contains(i.id)) i,
      ];
      final from = fresh.any(isTop) ? fresh : closet;
      final any = best(w, from);
      final packed = {for (final i in bag.values) i.category};
      // 윗옷만 새로 넣어 보고, 그날에 안 맞으면 겉옷 → 신발 → 바지 순으로 하나씩 더 허락한다
      var use = any;
      for (final more in const [
        <String>{},
        {'아우터'},
        {'신발'},
        {'하의'},
        {'아우터', '신발'},
        {'아우터', '하의'},
        {'신발', '하의'},
      ]) {
        if (bag.isEmpty || any == null) break;
        final light = best(w, [
          for (final i in from)
            if (bag.containsKey(i.id) ||
                i.category == '상의' ||
                more.contains(i.category) ||
                !packed.contains(i.category) && _needed.contains(i.category))
              i,
        ]);
        if (light == null || light.off > any.off || light.missing.isNotEmpty) {
          continue;
        }
        use = light;
        break;
      }
      items = use?.items ?? const [];
    }
    for (final i in items) {
      bag[i.id] = i;
      if (isTop(i)) worn.add(i.id);
    }
    days.add((weather: w, items: items));
  }
  const order = ['아우터', '상의', '원피스', '하의', '신발', '포인트'];
  return Pack(
    days: days,
    items: [
      for (final c in order)
        for (final i in bag.values)
          if (i.category == c) i,
    ],
  );
}

/// 옷 말고 챙길 것. 우산은 비 예보가 있을 때만
List<String> essentialsFor(List<DayWeather> weather) => [
  if (weather.any((w) => w.needsUmbrella)) '우산',
  if (weather.length > 1) ...['속옷 · 양말 ${weather.length}벌', '잠옷', '세면도구'],
  '충전기',
];

/// '당일' · '2박 3일'
String tripText(int nights) => nights == 0 ? '당일' : '$nights박 ${nights + 1}일';
