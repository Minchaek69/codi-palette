// 쇼핑 도우미 — 위시(사고 싶은 옷)를 내 옷장과 맞춰 보고, 다가오는 일정에 모자란 옷을 찾는다.
// 점수 계산은 오늘 추천(outfit.dart)과 같은 것을 써서, 두 화면의 판단이 어긋나지 않는다.
import 'dart:math' as math;

import '../data/catalog_items.dart';
import '../models/item.dart';
import '../models/weather.dart';
import '../widgets/sticker.dart' show stickerOfItem;
import 'color_kin.dart';
import 'josa.dart';
import 'outfit.dart';

/// 다가오는 하루의 조건 (쇼핑 화면이 일정마다 하나씩 만든다)
typedef UpcomingDay = ({String title, String look, DayWeather weather});

enum Verdict {
  buy('사도 좋아요'),
  think('조금 더 생각해요'),
  skip('비슷한 옷이 있어요');

  const Verdict(this.label);
  final String label;
}

/// 위시 한 벌에 대한 의견
class ShoppingAdvice {
  const ShoppingAdvice({
    required this.verdict,
    required this.similar,
    required this.outfits,
    required this.outfitCount,
    required this.usefulDays,
    required this.reasons,
  });

  final Verdict verdict;
  final List<Item> similar; // 같은 종류이면서 색 · 두께 · 분위기가 비슷한 내 옷
  final List<Outfit> outfits; // 가진 옷과 온전히 완성되는 코디 (몸통이 서로 다름, 최대 [maxOutfits])
  final int outfitCount; // 묶기 전의 코디 수
  final List<UpcomingDay> usefulDays; // 날씨 · 분위기가 맞고 가진 옷 못지않은 날
  final List<String> reasons;
}

/// 옷장에 모자란 옷
class ClosetGap {
  const ClosetGap({
    required this.category,
    required this.look,
    required this.warmth,
    required this.hex,
    required this.reason,
    this.photo,
    this.matched = true,
  });

  final String category;
  final String look;
  final int warmth;
  final String hex; // 추천 색 — 사진이 있으면 그 사진의 색
  final String reason;
  final Item? photo; // 추천을 보여 줄 도감 사진. 알맞은 것이 없으면 null → 추천 색으로 도안을 그린다
  final bool matched; // 색을 맞춰 볼 내 옷이 있었는지

  /// 쇼핑몰에서 찾을 말 (예: 네이비 두꺼운 코트)
  String get query => '$color $title'.trim();

  /// 추천 색 이름 (예: 네이비) — 사진이 있으면 그 사진의 색 이름이라 글과 그림이 어긋나지 않는다
  String get color => photo?.name.split(' ').first ?? _neutrals[hex] ?? '';

  /// 화면에 크게 적는 한마디 (예: 실버 패딩이 / 잘 맞아요). 맞춰 볼 옷이 없었으면 이름만 적는다
  String get headline {
    final noun = photo?.name.split(' ').last ?? _noun;
    final name = '$color $noun'.trim();
    if (!matched) return name;
    return '${josa(name, '이', '가')}\n잘 맞아요';
  }

  /// 색을 뺀 이름 (예: 두꺼운 코트)
  String get title => [
    if (category != '신발') const {1: '얇은', 3: '두꺼운'}[warmth] ?? '',
    _noun,
  ].where((w) => w.isNotEmpty).join(' ');

  /// 보여 주고 항아리에 담는 옷 — 사진이 있으면 그 사진의 옷, 없으면 추천 색의 도안
  Item get draft =>
      photo?.copyWith(id: '', owned: false) ??
      Item(
        id: '',
        name: query,
        category: category,
        hex: hex,
        warmth: warmth,
        look: look,
        owned: false,
      );

  String get _noun => switch ((category, look)) {
    ('상의', '운동') => '운동 티셔츠',
    ('상의', '포멀') => '셔츠',
    ('상의', '캐주얼') => warmth == 1 ? '티셔츠' : '맨투맨',
    ('상의', _) => warmth == 3 ? '니트' : '셔츠',
    ('하의', '운동') => '트레이닝 바지',
    ('하의', '캐주얼') => '면바지',
    ('하의', _) => '슬랙스',
    ('아우터', '운동') => warmth == 3 ? '패딩' : '바람막이',
    ('아우터', '캐주얼') => const {1: '가디건', 2: '점퍼'}[warmth] ?? '패딩',
    ('아우터', '포멀') => warmth == 3 ? '코트' : '재킷',
    ('아우터', _) => const {1: '가디건', 2: '재킷'}[warmth] ?? '코트',
    ('신발', '운동') => '운동화',
    ('신발', '캐주얼') => '스니커즈',
    ('신발', '포멀') => '구두',
    ('신발', _) => '로퍼',
    _ => category,
  };
}

/// 추천 색 — 어디에나 맞는 차분한 색 (앞의 넷은 격식 있는 자리에도 맞다)
const _neutrals = {
  '#2B3A55': '네이비',
  '#2A2C2F': '블랙',
  '#4A4D50': '차콜',
  '#6F5542': '브라운',
  '#9AA0A6': '그레이',
  '#D9C7A8': '베이지',
  '#F2EEE4': '아이보리',
};

/// 이름에 적힌 색과 사진의 밝기가 맞는지 — '블랙 스트라이프'처럼 멀리서 밝게 보이는 옷을 거른다
bool _looksNamed(Item i, String hex) {
  final light = i.swatch.computeLuminance();
  return switch (_neutrals[hex]) {
    '네이비' || '블랙' || '차콜' => light < 0.15,
    '베이지' || '아이보리' => light > 0.35,
    _ => true,
  };
}

/// 도감 사진의 이름에 적힌 색 가운데 위의 색으로 볼 만한 것
const _photoColors = {
  '네이비': '#2B3A55',
  '다크네이비': '#2B3A55',
  '블랙': '#2A2C2F',
  '차콜': '#4A4D50',
  '브라운': '#6F5542',
  '다크브라운': '#6F5542',
  '그레이': '#9AA0A6',
  '실버': '#9AA0A6',
  '베이지': '#D9C7A8',
  '오트밀': '#D9C7A8',
  '아이보리': '#F2EEE4',
  '크림': '#F2EEE4',
  '화이트': '#F2EEE4',
};

const maxOutfits = 6;
const _enoughOutfits = 3; // 이만큼 돌려 입을 수 있으면 살 만하다

// 색 차이(color_kin.dart의 OKLab, 색조를 세 배로 친다). RGB 거리는 어두운 색을 모두 비슷하다고 보아
// 버건디 니트 옆에 블랙 니트가 나온다 → 눈으로 보아 같은 계열인 것만 '비슷하다'고 말한다.
const _similarColor = closeGap;
const _sameColor = 0.045;

// 추천 점수에서 분위기 · 두께 한 단계(9~13점)까지의 차이는 '못지않다'고 본다
const _closeScore = 12.0;

ShoppingAdvice adviseOn(
  Item candidate,
  List<Item> closet,
  List<UpcomingDay> days,
) => adviseAll([candidate], closet, days).single;

/// 위시 여러 벌을 한 번에 — 가진 옷만으로 만든 코디는 한 번만 계산해 같이 쓴다
List<ShoppingAdvice> adviseAll(
  List<Item> candidates,
  List<Item> closet,
  List<UpcomingDay> days,
) {
  if (candidates.isEmpty) return const [];
  final cases = _casesOf(closet, days);
  return [for (final c in candidates) _advise(c, closet, cases)];
}

ShoppingAdvice _advise(Item item, List<Item> closet, List<_Case> cases) {
  final similar = [
    for (final m in closestColors(
      item.swatch,
      closet.where((o) => _sameKind(o, item)),
      topN: closet.length,
      within: _similarColor,
      except: {item.id},
    ))
      m.item,
  ];
  final twins = similar.where(
    (o) =>
        colorGap(o.swatch, item.swatch) < _sameColor &&
        o.look == item.look &&
        o.warmth == item.warmth,
  );

  final outfits = <String, Outfit>{}; // 몸통 → 코디
  final useful = <UpcomingDay>{};
  final fills = <UpcomingDay>{}; // 가진 옷만으로는 한 벌이 안 되던 날
  final lacking = <String>{};
  var suitsAny = false, unclashes = false;
  for (final c in cases) {
    if (!_suits(item, c.day)) continue;
    suitsAny = true;
    final made = _goodOutfits(c.closet, c.day, must: item);
    for (final o in made) {
      outfits.putIfAbsent(_bodyKey(o), () => o);
    }
    final base = c.base;
    if (made.isEmpty) {
      // 원피스는 상의 · 하의와 함께 입지 않으니 빼고 센다
      final separates = const {'상의', '하의'}.contains(item.category);
      lacking.addAll(
        _lacking([
          item,
          for (final o in c.closet)
            if (!separates || o.category != '원피스') o,
        ], c.day),
      );
      if (base == null) useful.addAll(c.days);
    } else if (base == null) {
      // 입을 옷은 다 있는데 색만 부딪히던 날은 '채운다'고 하지 않는다
      if (c.dressed) {
        unclashes = true;
      } else {
        fills.addAll(c.days);
      }
      useful.addAll(c.days);
    } else if (made.first.score >= base.score - _closeScore) {
      useful.addAll(c.days);
    }
  }

  final count = outfits.length;
  final usefulDays = useful.toList()
    ..sort((a, b) => a.weather.date.compareTo(b.weather.date));
  final verdict = twins.isNotEmpty
      ? Verdict.skip
      : fills.isNotEmpty ||
            (similar.isEmpty && count >= _enoughOutfits && useful.isNotEmpty)
      ? Verdict.buy
      : Verdict.think;

  final unfit = useful.isNotEmpty || cases.isEmpty
      ? null
      : suitsAny
      ? '다가오는 날에는 가진 옷이 더 잘 맞아요'
      : '다가오는 날씨나 일정에는 맞지 않아요';

  // 앞에 올수록 결정에 큰 이유 — 카드에는 첫 줄만 보인다
  final reasons = [
    if (closet.isEmpty) ...[
      '아직 넣어 둔 옷이 없어 맞춰 보지 못했어요',
      ?unfit,
    ] else ...[
      if (twins.isNotEmpty)
        '색 · 두께 · 분위기가 거의 같은 옷이 있어요: ${_names(twins.map((i) => i.name))}'
      else ...[
        if (fills.isNotEmpty)
          '지금 옷장만으로는 한 벌이 안 되는 날을 채워요: ${_names(fills.map((d) => d.title))}',
        if (similar.isNotEmpty)
          '색이 비슷한 옷이 있어요: ${_names(similar.map((i) => i.name))}',
      ],
      ?unfit,
      if (count == 0 && lacking.isNotEmpty)
        '함께 입을 알맞은 옷이 모자라요: ${lacking.join(', ')}'
      else if (count == 0 && suitsAny)
        '가진 옷과 색이 맞는 코디를 찾지 못했어요',
      if (count > 0)
        count < _enoughOutfits
            ? '가진 옷과 맞는 코디는 $count벌이에요'
            : '가진 옷과 코디 $count벌${count >= maxOutfits ? ' 이상' : ''}이 나와요',
      if (unclashes) '색이 부딪히지 않는 코디가 생겨요',
    ],
    if (useful.isNotEmpty) '어울리는 날: ${_names(usefulDays.map((d) => d.title))}',
  ];
  return ShoppingAdvice(
    verdict: verdict,
    similar: similar,
    outfits: outfits.values.take(maxOutfits).toList(),
    outfitCount: count,
    usefulDays: usefulDays,
    reasons: reasons,
  );
}

/// 도감에서 고른 '이런 옷은 어때요' 하나
typedef Suggestion = ({Item item, ShoppingAdvice advice});

/// 도감에서 가진 옷과 새 코디가 가장 많이 나오는 옷을 [count]벌까지.
/// [known]은 같은 옷장 · 같은 날에 이미 낸 의견 — 위시만 바뀌었을 때 코디를 다시 짜지 않는다.
/// 사도 좋다고 볼 옷만, 가진 옷 · 위시와 비슷한 것은 빼고, 종류를 번갈아 고른다.
List<Suggestion> suggestFromCatalog(
  List<Item> catalog,
  List<Item> closet,
  List<UpcomingDay> days, {
  List<Item> wishes = const [],
  int count = 6,
  Map<String, ShoppingAdvice>? known,
}) {
  final cases = _casesOf(closet, days);
  final mine = [...closet, ...wishes];
  bool isNew(Item i, Iterable<Item> among) => !among.any(
    (o) =>
        _sameKind(o, i) &&
        (colorGap(o.swatch, i.swatch) < _similarColor ||
            // 화면에서 '버건디 니트' 옆에 다른 '버건디 니트'를 권하지 않는다
            (stickerOfItem(o) == stickerOfItem(i) &&
                o.name.split(' ').first == i.name.split(' ').first)),
  );
  final byCategory = <String, List<Suggestion>>{};
  for (final i in catalog) {
    // 값싼 조건으로 먼저 거르고, 남은 옷만 코디를 짜 본다
    if (!cases.any((c) => _suits(i, c.day)) || !isNew(i, mine)) continue;
    final advice = known?[i.id] ?? _advise(i, closet, cases);
    known?[i.id] = advice;
    if (advice.verdict != Verdict.buy) continue;
    byCategory.putIfAbsent(i.category, () => []).add((item: i, advice: advice));
  }
  int better(Suggestion a, Suggestion b) {
    // 포인트는 어떤 코디에나 얹히니 수가 많아도 맨 뒤에 둔다
    final extra = a.item.category == '포인트' ? 1 : 0;
    final other = b.item.category == '포인트' ? 1 : 0;
    if (extra != other) return extra - other;
    final byCount = b.advice.outfitCount.compareTo(a.advice.outfitCount);
    return byCount != 0 ? byCount : a.item.id.compareTo(b.item.id);
  }

  for (final l in byCategory.values) {
    l.sort(better);
  }
  final picked = <Suggestion>[];
  while (picked.length < count && byCategory.isNotEmpty) {
    // 한 바퀴에 종류마다 하나씩. 앞에서 고른 것과 비슷한 옷은 건너뛴다
    final round = <Suggestion>[];
    for (final l in byCategory.values) {
      l.removeWhere((s) => !isNew(s.item, picked.map((p) => p.item)));
      if (l.isNotEmpty) round.add(l.removeAt(0));
    }
    byCategory.removeWhere((_, l) => l.isEmpty);
    picked.addAll((round..sort(better)).take(count - picked.length));
  }
  return picked;
}

// 이름의 끝말은 같아도 기본 옷 대신 입기 어려운 옷
final _bare = RegExp('민소매|반바지|크롭');

/// [item]이 있으면 [gap]이 메워지는지 — 같은 모양의 옷이고 두께 · 분위기가 맞는다 (_suits와 같은 기준)
bool fillsGap(Item item, ClosetGap gap) {
  if (item.category != gap.category) return false;
  final want = Item(id: '', name: gap._noun, category: gap.category);
  final thick = item.warmth - gap.warmth;
  return lookGap(gap.look, item.look) <= 1 &&
      thick <= 1 &&
      thick >= (gap.category == '아우터' ? 0 : -1) && // 겉옷은 한 단계만 얇아도 춥다
      !_bare.hasMatch(item.name) &&
      (stickerOfItem(item) == stickerOfItem(want) ||
          item.name.split(' ').last == want.name.split(' ').last);
}

/// 옷장에 모자란 옷을 급한 날부터 최대 4가지. [days]는 날짜 순으로 준다.
/// 보여 줄 사진은 [catalog]에서 고른다.
List<ClosetGap> findGaps(
  List<Item> closet,
  List<UpcomingDay> days, {
  List<Item> catalog = catalogItems,
}) {
  final gaps = <ClosetGap>[];
  // 앞에서 권한 옷도 가진 셈 친다 → 같은 옷을 두 번 권하지 않고, 색도 서로 맞는다
  final owned = [...closet];
  void add(String category, String look, int warmth, String reason) {
    final gap = _painted(
      ClosetGap(
        category: category,
        look: look,
        warmth: warmth,
        hex: '',
        reason: reason,
        matched: _partners(category, closet).isNotEmpty,
      ),
      _partners(category, owned),
      catalog,
    );
    gaps.add(gap);
    // 사진의 두께 · 분위기가 한 단계 달라도, 권한 자리는 채운 것으로 센다
    owned.add(gap.draft.copyWith(warmth: warmth, look: look));
  }

  for (final day in days) {
    final fit = owned.where((i) => _suits(i, day)).toList();
    for (final c in _lacking(fit, day)) {
      final mine = closet.where((i) => i.category == c).toList();
      final w = day.weather;
      add(
        c,
        day.look,
        _needWarmth(c, day),
        '${day.title} · ${w.isForecast ? '' : '평년 '}최고 ${w.high.round()}°\n'
        '${_why(c, day, mine)}',
      );
    }
  }
  // 일정과 상관없이 하나도 없는 기본 옷 (원피스가 있으면 상의 · 하의는 급하지 않다)
  bool has(String c) => owned.any((i) => i.category == c);
  for (final c in const ['상의', '하의', '신발', '아우터']) {
    if (has(c) || (c != '신발' && c != '아우터' && has('원피스'))) continue;
    add(c, '단정', 2, '넣어 둔 옷 중에는\n${josa(c, '이', '가')} 없어요. 두루 입는 기본 옷이에요');
  }
  return gaps.take(4).toList();
}

String _why(String c, UpcomingDay day, List<Item> mine) {
  if (mine.isEmpty) return '넣어 둔 옷 중에는\n${josa(c, '이', '가')} 없어요';
  final rightLook = mine.where((i) => lookGap(day.look, i.look) < 2);
  if (rightLook.isEmpty) {
    return "'${day.look}' 분위기에 맞는\n${josa(c, '이', '가')} 없어요";
  }
  final need = _needWarmth(c, day);
  return rightLook.every((i) => i.warmth < need)
      ? '분위기에 맞는 ${josa(c, '이', '가')}\n이 기온엔 얇아요'
      : '이 기온과 분위기에 맞는\n${josa(c, '이', '가')} 없어요';
}

/// 이름을 둘까지 적고 나머지는 수로 — '오늘, 기말 발표 외 2'
String _names(Iterable<String> names) {
  final all = names.toSet().toList();
  final more = all.length - 2;
  return '${all.take(2).join(', ')}${more > 0 ? ' 외 $more' : ''}';
}

/// 옷차림 조건이 같은 날을 묶은 것 — 일정이 많아도 조합 계산은 조건마다 한 번만 한다
typedef _Case = ({
  UpcomingDay day,
  List<UpcomingDay> days,
  List<Item> closet, // 그날 입을 만한 내 옷
  bool dressed, // 색을 따지지 않으면 한 벌이 되는지
  Outfit? base, // 가진 옷만으로 만든, 색이 부딪히지 않는 가장 좋은 코디
});

List<_Case> _casesOf(List<Item> closet, List<UpcomingDay> days) {
  final groups = <Object, List<UpcomingDay>>{};
  for (final d in days) {
    final t = warmthTargetFor(d.weather);
    // 추천(outfit.dart)이 보는 온도 구간은 두께 셋으로 갈린다. 비 · 눈 · 바람은 따로 본다
    final w = d.weather;
    final key = (
      (d.look, t.top, t.bottom, t.outer),
      (w.isWet, w.isSnow, w.isWindy),
    );
    groups.putIfAbsent(key, () => []).add(d);
  }
  return [
    for (final g in groups.values)
      () {
        final fit = _fitting(closet, g.first);
        final base = _goodOutfits(fit, g.first).firstOrNull;
        return (
          day: g.first,
          days: g,
          closet: fit,
          dressed: _lacking(fit, g.first).isEmpty,
          base: base,
        );
      }(),
  ];
}

/// 그날 입을 만한 옷을 종류마다 잘 맞는 순으로 [maxOutfits]벌까지.
/// 포인트는 없어도 되는 자리라 뺀다 — 점수를 더해 위시와의 비교가 불공평해진다.
List<Item> _fitting(List<Item> closet, UpcomingDay day) {
  int off(Item i) =>
      (i.warmth - _needWarmth(i.category, day)).abs() +
      lookGap(day.look, i.look);
  return [
    for (final c in const ['아우터', '상의', '하의', '원피스', '신발'])
      ...(closet.where((i) => i.category == c && _suits(i, day)).toList()
            ..sort((a, b) => off(a).compareTo(off(b))))
          .take(maxOutfits),
  ];
}

/// 빠진 종류도, 부딪히는 색도 없는 코디만 (두께 · 분위기는 [closet]에서 이미 걸렀다)
List<Outfit> _goodOutfits(List<Item> closet, UpcomingDay day, {Item? must}) => [
  for (final o in recommendOutfits(
    OutfitRequest(
      closet: closet,
      weather: day.weather,
      look: day.look,
      mustInclude: must,
    ),
    count: 50, // 몸통 조합 수(6×6+6)보다 넉넉히
    explain: false,
  ))
    if (o.missing.isEmpty && !_clashes(o.items)) o,
];

/// 몸에서 맞닿는 종류인지 ([a]가 [b]보다 앞, Outfit.items와 같은 순서)
bool _touches(String a, String b) => switch (a) {
  '아우터' => b == '상의' || b == '원피스' || b == '포인트',
  '상의' => b == '하의' || b == '포인트',
  '원피스' => b == '신발' || b == '포인트',
  '하의' => b == '신발',
  _ => false,
};

bool _clashes(List<Item> items) {
  for (var n = 0; n < items.length; n++) {
    for (var m = n + 1; m < items.length; m++) {
      final (a, b) = (items[n], items[m]);
      if (_touches(a.category, b.category) && itemHarmony(a, b) < 0) {
        return true;
      }
    }
  }
  return false;
}

String _bodyKey(Outfit o) => [
  for (final i in o.items)
    if (const {'상의', '하의', '원피스'}.contains(i.category)) i.id,
].join('+');

/// 그날 날씨와 분위기에 입을 만한 옷인가
bool _suits(Item i, UpcomingDay day) {
  if (lookGap(day.look, i.look) >= 2) return false;
  final t = targetFor(day.weather, day.look);
  if (const {'신발', '포인트'}.contains(i.category)) {
    return warmthGap(i, t).abs() < 2;
  }
  if (i.category == '원피스' && day.look == '운동') return false;
  final outer = i.category == '아우터';
  if (outer && t.outer == 0) return false;
  // 오늘 추천이 맞다고 본 두께는 쇼핑에서도 맞는 옷이다
  final asked = OutfitRequest(
    closet: const [],
    weather: day.weather,
    look: day.look,
  );
  if (gapOn(i, asked) == 0) return true;
  final gap = i.warmth - _needWarmth(i.category, day);
  return gap < 2 && gap > (outer ? -1 : -2); // 겉옷은 한 단계만 얇아도 춥다
}

/// 그날 살 만한 두께
int _needWarmth(String category, UpcomingDay day) {
  if (category == '신발') return 2; // 보통 두께면 어느 날에나 신는다
  final need = warmthFor(category, targetFor(day.weather, day.look));
  // 격식 있는 날은 추워도 셔츠를 코트 안에 입는다
  return category == '상의' && day.look == '포멀' ? math.min(need, 2) : need;
}

/// 그날 한 벌에 꼭 필요한데 [fit]에 없는 종류. 원피스는 상의+하의를 대신한다.
List<String> _lacking(List<Item> fit, UpcomingDay day) {
  bool has(String c) => fit.any((i) => i.category == c);
  final dress = has('원피스');
  return [
    if (!dress && !has('상의')) '상의',
    if (!dress && !has('하의')) '하의',
    if (warmthTargetFor(day.weather).outer > 0 && !has('아우터')) '아우터',
    if (!has('신발')) '신발',
  ];
}

/// 견줄 만한 같은 종류 — 두께 · 분위기가 한 단계 안. 포인트는 가방 · 머플러가 섞여 있어 이름의 끝말도 본다
bool _sameKind(Item a, Item b) =>
    a.category == b.category &&
    lookGap(a.look, b.look) <= 1 &&
    (a.category == '신발' || (a.warmth - b.warmth).abs() <= 1) &&
    (a.category != '포인트' ||
        a.name.trim().split(' ').last == b.name.trim().split(' ').last);

/// 몸에서 맞닿아 색을 맞춰 볼 옷들
List<Item> _partners(String category, List<Item> closet) => [
  for (final i in closet)
    if (_touches(category, i.category) || _touches(i.category, category)) i,
];

final _patterned = RegExp('줄무늬|스트라이프|체크|프린트'); // 두루 입을 옷은 무늬 없는 것으로

// 색 조화(-1~1)가 가장 좋은 색보다 이만큼 못해도, 실제 사진이 있는 색을 먼저 권한다
const _photoMargin = 0.2;

/// [gap]에 추천 색을 정한다 — 함께 입을 옷들과 평균적으로 가장 잘 어울리는 차분한 색.
/// 그만큼 잘 맞는 사진이 도감에 있으면 그 사진의 옷을 권한다.
ClosetGap _painted(ClosetGap gap, List<Item> partners, List<Item> catalog) {
  // 격식 있는 자리에는 앞의 넷만
  final colors = _neutrals.keys.take(gap.look == '포멀' ? 4 : 7).toList();
  double fit(Item i) => partners.isEmpty
      ? 0
      : partners.fold(0.0, (s, p) => s + itemHarmony(i, p)) / partners.length;

  var hex = colors.first;
  var best = double.negativeInfinity;
  for (final c in colors) {
    final score = fit(Item(id: '', name: '', category: '', hex: c));
    if (score > best) (hex, best) = (c, score);
  }

  Item? photo;
  var top = double.negativeInfinity;
  for (final i in catalog) {
    if (!fillsGap(i, gap) || _patterned.hasMatch(i.name)) continue;
    final named = _photoColors[i.name.split(' ').first];
    if (!colors.contains(named) || !_looksNamed(i, named!)) continue;
    final score = fit(i);
    if (score < best - _photoMargin) continue;
    // 색이 비슷하게 맞으면 두께와 분위기가 꼭 맞는 옷을 고른다
    final off = lookGap(gap.look, i.look) + (i.warmth - gap.warmth).abs();
    if (score - off * _photoMargin > top) {
      (photo, top) = (i, score - off * _photoMargin);
    }
  }
  return ClosetGap(
    category: gap.category,
    look: gap.look,
    warmth: gap.warmth,
    hex: photo?.hex ?? hex,
    reason: gap.reason,
    photo: photo,
    matched: gap.matched,
  );
}
