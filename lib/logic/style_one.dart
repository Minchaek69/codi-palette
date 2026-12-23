// 옷 하나로 코디 — 고른 한 벌은 그대로 두고 나머지를 맞춘다. 점수는 오늘 추천(outfit.dart)과 같은 것을 쓰고,
// 초보자를 위해 '코디 기본 3가지'를 지키는 쪽을 조금 먼저 보여 준다. 같은 조건이면 늘 같은 결과다.
import '../models/item.dart';
import '../models/my_style.dart';
import '../models/weather.dart';
import 'color_kin.dart';
import 'josa.dart';
import 'outfit.dart';

/// 어디에 가는지 — 일정 종류(planTypes)의 말로 바꿔 옷 분위기를 정한다
enum Outing {
  daily('일상', '일상'),
  work('출근·발표', '발표·면접'),
  date('데이트·모임', '데이트'),
  gym('운동', '운동');

  const Outing(this.label, this.planType);
  final String label;
  final String planType; // planTypes의 키
}

/// 찍은 옷 — 아직 옷장에 저장하지 않은 동안의 id
const photoItemId = 'style-one-photo';

/// 코디 하나
class OneLook {
  const OneLook({
    required this.items,
    required this.why,
    required this.basics,
    this.cautions = const [],
    this.missing = const [],
  });

  final List<Item> items; // 없는 옷은 owned == false
  final List<String> why; // 왜 어울리는지, 많아야 두 줄
  final List<Basic> basics; // 코디 기본 3가지
  final List<String> cautions; // 날씨 때문에 챙길 것
  final List<String> missing; // 옷장에 없어 비운 종류

  OneLook withItems(List<Item> items) => OneLook(
    items: items,
    why: why,
    basics: basics,
    cautions: cautions,
    missing: missing,
  );
}

/// 코디 기본 하나와, 이 코디가 지키는지
typedef Basic = ({String rule, String now, bool kept});

const _tries = 14; // 기본을 지키는지 견줘 볼 후보 수
const _brokenCost = 10; // 기본 하나를 어길 때마다 뒤로 미루는 만큼
const _perKind = 8; // 새 옷은 종류마다 가장 알맞은 것만

/// [one]에 맞춘 코디를 최대 [count]벌.
/// [withNew]면 옷장에 없거나 오늘 맞지 않는 자리를 [catalog]의 옷으로 채운다.
/// 옷장으로 다 채워지면 한 자리만 새 옷으로 바꿔 본다
List<OneLook> styleOne({
  required Item one,
  required List<Item> closet,
  required List<Item> catalog,
  required DayWeather weather,
  required String look,
  bool withNew = false,
  Set<String> liked = const {},
  Set<String> recentlyWorn = const {},
  MyStyle taste = const MyStyle(),
  int count = 5,
}) {
  final mine = [
    for (final i in closet)
      if (i.owned && i.id != one.id) i,
  ];
  // 도감에서 옷장에 넣은 옷을 '없는 옷'이라고 다시 권하지 않는다
  final have = {
    for (final i in [one, ...mine])
      if (i.image.isNotEmpty) i.image,
  };
  final shop = [
    for (final i in catalog)
      if (!have.contains(i.image)) i,
  ];
  OutfitRequest ask(List<Item> from) => OutfitRequest(
    closet: from,
    weather: weather,
    look: look,
    liked: liked,
    recentlyWorn: recentlyWorn,
    fixed: [one],
    taste: taste,
  );

  final rounds = <OutfitRequest>[];
  if (!withNew) {
    rounds.add(ask(mine));
  } else {
    final request = ask(mine);
    // 고르는 동안만 내 옷인 셈 친다
    List<Item> fresh(String kind) => [
      for (final i in _bestNew(shop, kind, one, request))
        i.copyWith(owned: true),
    ];
    final kinds = _kindsFor(one, request);
    bool fits(String kind) =>
        mine.any((i) => i.category == kind && itemFit(i, request).off == 0);
    final gaps = kinds.where((k) => !fits(k)).toList();
    if (gaps.isNotEmpty) {
      rounds.add(
        ask([
          for (final i in mine)
            if (!gaps.contains(i.category)) i,
          for (final k in gaps) ...fresh(k),
        ]),
      );
    } else {
      for (final k in kinds) {
        rounds.add(
          ask([
            for (final i in mine)
              if (i.category != k) i,
            ...fresh(k),
          ]),
        );
      }
    }
  }

  final byId = {
    for (final i in catalog) i.id: i,
    for (final i in mine) i.id: i,
    one.id: one,
  };
  int brokenIn(List<Item> items) =>
      basicsOf(items).where((b) => !b.kept).length;
  final found = <({Outfit outfit, List<Item> items, double rank})>[];
  final seen = <String>{};
  for (final r in rounds) {
    for (final o in recommendOutfits(r, count: _tries, vary: true)) {
      var items = [for (final i in o.items) byId[i.id] ?? i];
      // 소품 하나 때문에 기본이 깨지면 소품은 뺀다
      final plain = [
        for (final i in items)
          if (i.category != '포인트' || i.id == one.id) i,
      ];
      if (brokenIn(plain) < brokenIn(items)) items = plain;
      if (withNew && items.every((i) => i.owned || i.id == one.id)) continue;
      if (!seen.add(items.map((i) => i.id).join('+'))) continue;
      found.add((
        outfit: o,
        items: items,
        rank: o.rank - brokenIn(items) * _brokenCost,
      ));
    }
  }

  // 앞에서 보여 준 옷이 또 나오면 뒤로 미룬다. 날씨에 어긋난 수가 늘 먼저다
  final shown = <String>{};
  final picked = <OneLook>[];
  double? first;
  while (picked.length < count && found.isNotEmpty) {
    double value(({Outfit outfit, List<Item> items, double rank}) f) =>
        f.rank -
        6 * f.items.where((i) => i.id != one.id && shown.contains(i.id)).length;
    var best = 0;
    for (var n = 1; n < found.length; n++) {
      if (value(found[n]) > value(found[best])) best = n;
    }
    final f = found.removeAt(best);
    first ??= f.rank;
    // 첫 코디보다 날씨에 더 어긋난 것은, 고를 것이 셋도 안 될 때만 한 가지까지
    if (f.rank < first - (picked.length < 3 ? 15000 : 1000)) break;
    shown.addAll(f.items.map((i) => i.id));
    picked.add(
      OneLook(
        items: f.items,
        why: plainWhy(f.items, one),
        basics: basicsOf(f.items),
        cautions: [
          ..._accessoryCautions(f.items, ask(const [])),
          ...f.outfit.cautions,
        ],
        missing: f.outfit.missing,
      ),
    );
  }
  return picked;
}

// 볼캡 · 가방은 한 단계 두꺼워도 덥지 않고, 쌀쌀한 날의 비니는 운동할 때도 괜찮다
final _cosy = RegExp('머플러|목도리|비니|장갑|귀마개|워머');

/// 직접 고른 소품이 그날에 어긋날 때 — 더운 날의 머플러, 면접날의 볼캡
List<String> _accessoryCautions(List<Item> items, OutfitRequest r) => [
  for (final i in items)
    if (i.category == '포인트')
      if (r.weather.feels >= 18 && (_cosy.hasMatch(i.name) || gapOn(i, r) >= 2))
        '${josa(i.name, '은', '는')} 이 기온엔 더워요'
      else if (lookGap(r.look, i.look) >= 2)
        "${josa(i.name, '은', '는')} '${r.look}' 분위기와 조금 달라요",
];

/// [one] 말고 채워야 하는 자리
List<String> _kindsFor(Item one, OutfitRequest r) => [
  if (one.category != '아우터' && targetFor(r.weather, r.look).outer > 0) '아우터',
  if (one.category != '상의' && one.category != '원피스') '상의',
  if (one.category != '하의' && one.category != '원피스') '하의',
  if (one.category != '신발') '신발',
];

/// 도감에서 그날에 맞고 [one]과 색이 어울리는 옷부터. 무늬 옷에는 무늬 없는 옷을 먼저
List<Item> _bestNew(
  List<Item> catalog,
  String kind,
  Item one,
  OutfitRequest r,
) {
  double value(Item i) {
    final fit = itemFit(i, r);
    return fit.score -
        fit.off * 1000 +
        itemHarmony(one, i) * 8 -
        (isPatterned(i) ? (isPatterned(one) ? 14 : 4) : 0);
  }

  final all = [
    for (final i in catalog)
      if (i.category == kind) (item: i, value: value(i)),
  ];
  all.sort((a, b) {
    final by = b.value.compareTo(a.value);
    return by != 0 ? by : a.item.id.compareTo(b.item.id);
  });
  return [for (final a in all.take(_perKind)) a.item];
}

final _pattern = RegExp(
  '줄무늬|스트라이프|체크|체커|프린트|플라워|꽃|도트|레오파드|호피|하운드투스|배색|악어|줄 |무늬',
);

/// 이름으로 알아본 무늬 옷
bool isPatterned(Item i) => _pattern.hasMatch(i.name);

const _sameColor = 0.12; // 이보다 가까우면 한 가지 색으로 센다

/// 눈에 들어오는 색의 수
int colorCount(List<Item> items) {
  final groups = <Item>[];
  for (final i in items) {
    if (!groups.any((g) => colorGap(g.swatch, i.swatch) < _sameColor)) {
      groups.add(i);
    }
  }
  return groups.length;
}

/// 코디 기본 3가지 — 색 · 무늬 · 튀는 소품
List<Basic> basicsOf(List<Item> items) {
  final colors = colorCount(items);
  final patterns = items.where(isPatterned).length;
  final loud = items
      .where(
        (i) =>
            const {'신발', '포인트'}.contains(i.category) &&
            (!isNeutral(i.swatch) || _accent.hasMatch(i.name)),
      )
      .length;
  String number(int n) => n == 0 ? '없음' : '$n가지';
  return [
    (rule: '색은 세 가지까지', now: number(colors), kept: colors <= 3),
    (rule: '무늬는 하나만', now: number(patterns), kept: patterns <= 1),
    (rule: '신발이나 가방 하나만 튀게', now: number(loud), kept: loud <= 1),
  ];
}

final _roomyTop = RegExp('오버핏|벌룬|루즈|박시');
final _roomyBottom = RegExp('와이드|배기');
final _accent = RegExp('그린|레드|옐로|오렌지|핑크|퍼플|코랄|버건디|악어');
// 찍은 옷은 '네이비 하의'라 바지인지 치마인지 모른다 → 이름으로 아는 긴바지만 바지라고 말한다
final _trousers = RegExp('바지|팬츠|슬랙스|데님|레깅스|조거|치노');
final _notTrousers = RegExp('치마|스커트|반바지|쇼츠');

/// 왜 어울리는지 쉬운 말로, 많아야 두 줄. 색과 모양을 다시 보고 사실인 것만 적는다
List<String> plainWhy(List<Item> items, Item one) {
  Item? of(String kind) => items.where((i) => i.category == kind).firstOrNull;
  final (outer, top, bottom) = (of('아우터'), of('상의'), of('하의'));
  final (dress, shoes) = (of('원피스'), of('신발'));
  final upper = dress ?? top;
  bool calm(Item i) => isNeutral(i.swatch);
  double light(Item i) => i.swatch.computeLuminance();
  String named(Item i) =>
      '${i.name.startsWith('인디고 ') ? '인디고' : colorNameOfItem(i)} ${kindOf(i)}';
  bool isTrousers(Item i) =>
      _trousers.hasMatch(i.name) && !_notTrousers.hasMatch(i.name);
  final loud = items.where((i) => !calm(i)).toList();
  final patterned = items.where(isPatterned).toList();
  // 바탕은 차분해도 이름에 또렷한 색이 있으면(그린 라인 스니커즈) 차분하다고 하지 않는다
  final accents = [
    for (final i in items)
      if (calm(i) && _accent.hasMatch(i.name)) i,
  ];
  // 색이 부딪히는 짝이 있으면 색 칭찬은 하지 않는다
  final clash = [
    if (top != null && bottom != null) (top, bottom),
    if (outer != null && upper != null) (outer, upper),
    if (shoes != null && (dress ?? bottom) != null) (shoes, (dress ?? bottom)!),
  ].any((p) => itemHarmony(p.$1, p.$2) < 0);

  return [
    if (bottom != null && calm(bottom))
      if ([outer, top].nonNulls.any((i) => _roomyTop.hasMatch(i.name)))
        '위가 넉넉하니 아래는 차분한 색으로',
    if (top != null && bottom != null)
      if (top.name.contains('크롭') &&
          isTrousers(bottom) &&
          _roomyBottom.hasMatch(bottom.name))
        '바지가 넉넉하니 윗옷은 짧게',
    if (!clash && top != null && bottom != null && calm(top) && calm(bottom))
      if (light(top) > 0.55 && light(bottom) < 0.16)
        '${named(top)}에 ${named(bottom)}, 실패 없는 조합이에요'
      else if (light(top) < 0.12 && light(bottom) > 0.4)
        '위는 어둡게, 아래는 밝게 나눠 깔끔해요',
    if (shoes != null && bottom != null && isTrousers(bottom))
      if (colorGap(shoes.swatch, bottom.swatch) < closeGap)
        '신발과 바지 색을 이어 다리가 길어 보여요',
    if (!clash && loud.length == 1 && accents.isEmpty)
      loud.single.id == one.id
          ? '이 옷이 돋보이게 나머지는 차분한 색으로'
          : '${josa(named(loud.single), '이', '가')} 포인트, 나머지는 차분한 색이에요',
    // 바탕이 차분하고 한 곳에만 색이 있는 신발 · 소품 (그린 라인 스니커즈)
    if (!clash && loud.isEmpty && accents.length == 1)
      if (const {'신발', '포인트'}.contains(accents.single.category))
        accents.single.id == one.id
            ? '이 옷이 은은한 포인트예요'
            : '${josa(accents.single.name, '이', '가')} 은은한 포인트예요',
    if (!clash && top != null && bottom != null)
      if (!calm(top) && !calm(bottom) && itemHarmony(top, bottom) >= 0.8)
        '위아래를 비슷한 색으로 이어 차분해요',
    if (shoes != null && (outer ?? upper) != null)
      if (colorGap(shoes.swatch, (outer ?? upper)!.swatch) < closeGap)
        '신발과 ${outer == null ? '윗옷' : '겉옷'} 색을 맞춰 한 벌 같아요',
    if (!clash && shoes != null && bottom != null)
      if (!calm(shoes) && !calm(bottom) && itemHarmony(shoes, bottom) >= 0.8)
        '신발과 아래옷을 비슷한 색으로 이어 자연스러워요',
    if (!clash && outer != null && upper != null)
      if (light(outer) < 0.12 && light(upper) > 0.4)
        '겉은 어둡게, 속은 밝게 입어 또렷해요'
      else if (light(outer) > 0.4 && light(upper) < 0.12)
        '속은 어둡게, 겉은 밝게 입어 또렷해요',
    if (!clash &&
        patterned.isEmpty &&
        accents.isEmpty &&
        colorCount(items) == 2)
      '색을 두 가지로 모아 깔끔해요',
    if (patterned.length == 1) '무늬는 하나뿐이라 어지럽지 않아요',
    if (loud.isEmpty && accents.isEmpty) '모두 차분한 색이라 편하게 어울려요',
  ].take(2).toList();
}

// ── 쇼핑몰 검색어 ──
// 내가 지은 옷 이름에는 개인적인 말이 있을 수 있어, 아는 옷 종류만 골라 쓴다
const _kindWords = [
  '블레이저 자켓', '라이더 자켓', '가죽 자켓', '데님 자켓', '봄버 자켓', '블루종 자켓', //
  '패딩 조끼', '와이드 팬츠', '코튼 팬츠', '조거 팬츠', '스웨트 팬츠', '데님 반바지', '데님 치마',
  '케이블 니트', '크롭 니트', '와이드 데님', '와이드 슬랙스', '니트 머플러', '레인부츠', //
  '롱코트', '트렌치코트', '피코트', '코트', '숏패딩', '롱패딩', '패딩', '바람막이', '블레이저', //
  '자켓', '재킷', '플리스', '점퍼', '무스탕', '조끼', '폴라니트', '니트', '가디건', '맨투맨',
  '후드티', '후드 집업', '반팔셔츠', '셔츠', '블라우스', '카라 티셔츠', '반팔티', '티셔츠', //
  '슬랙스', '청바지', '데님', '반바지', '롱치마', '치마', '스커트', '레깅스', '팬츠', '원피스',
  '스니커즈', '운동화', '러닝화', '로퍼', '더비', '구두', '플랫슈즈', '메리제인', '펌프스', //
  '앵클부츠', '첼시부츠', '부츠', '워커', '샌들', '슬리퍼', '뮬', '힐', '토트백', '숄더백',
  '크로스백', '백팩', '벨트백', '슬링백', '미니백', '비니', '볼캡', '머플러', '선글라스', //
  '시계', '벨트', '장갑', '목걸이', '가방', '모자',
];

/// 색 이름 + 옷 종류 (예: 네이비 슬랙스)
String searchWordsOf(Item i) {
  final name = i.name.trim();
  final kind = _kindWords
      .where(name.endsWith)
      .fold('', (a, b) => b.length > a.length ? b : a);
  final color = i.id.startsWith('catalog-')
      ? colorNameOfItem(i)
      : colorNameOf(i.swatch);
  return '$color ${kind.isNotEmpty
      ? kind
      : i.category == '포인트'
      ? '패션 소품'
      : i.category}';
}
