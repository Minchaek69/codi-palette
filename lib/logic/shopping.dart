// 쇼핑 도우미 — 살까 고민 중인 옷을 내 옷장과 맞춰 보고, 다가오는 일정에 모자란 옷을 찾는다.
// 점수 계산은 오늘 추천(outfit.dart)과 같은 것을 써서, 두 화면의 판단이 어긋나지 않는다.
import 'dart:math' as math;

import '../models/item.dart';
import '../models/weather.dart';
import '../widgets/color_match.dart';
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

/// 후보 옷 한 벌에 대한 의견
class ShoppingAdvice {
  const ShoppingAdvice({
    required this.verdict,
    required this.similar,
    required this.outfits,
    required this.usefulDays,
    required this.reasons,
  });

  final Verdict verdict;
  final List<Item> similar; // 같은 종류이면서 색 · 두께 · 분위기가 비슷한 내 옷
  final List<Outfit> outfits; // 가진 옷과 온전히 완성되는 코디 (몸통이 서로 다름, 최대 [maxOutfits])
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
  });

  final String category;
  final String look;
  final int warmth;
  final String hex; // 가진 옷과 두루 맞는 추천 색
  final String reason;

  /// 쇼핑몰에서 찾을 말 (예: 네이비 두꺼운 코트)
  String get query => [
    _neutrals[hex] ?? '',
    if (category != '신발') const {1: '얇은', 3: '두꺼운'}[warmth] ?? '',
    _noun,
  ].where((w) => w.isNotEmpty).join(' ');

  /// 폼에 미리 채워 둘 후보
  Item get draft => Item(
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

/// 추천 색 후보 — 어디에나 맞는 차분한 색 (앞의 넷은 격식 있는 자리에도 맞다)
const _neutrals = {
  '#2B3A55': '네이비',
  '#2A2C2F': '블랙',
  '#4A4D50': '차콜',
  '#6F5542': '브라운',
  '#9AA0A6': '그레이',
  '#D9C7A8': '베이지',
  '#F2EEE4': '아이보리',
};

const maxOutfits = 6;
const _enoughOutfits = 3; // 이만큼 돌려 입을 수 있으면 살 만하다

// redmean 색 거리(최대 약 765). 75는 '유사도 90%'로 나란히 두면 같은 계열로 보이고,
// 30은 같은 색 이름을 붙일 만큼 가깝다. 어두운 색끼리는 거리가 줄어 차콜과 카키가 36,
// 블랙과 다크네이비가 39라서 그보다 좁게 잡는다.
const _similarColor = 75.0;
const _sameColor = 30.0;

// 추천 점수에서 분위기 · 두께 한 단계(9~13점)까지의 차이는 '못지않다'고 본다
const _closeScore = 12.0;

ShoppingAdvice adviseOn(
  Item candidate,
  List<Item> closet,
  List<UpcomingDay> days,
) => adviseAll([candidate], closet, days).single;

/// 후보 여러 벌을 한 번에 — 가진 옷만으로 만든 코디는 한 번만 계산해 같이 쓴다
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
    for (final m in nearestColors(
      item.swatch,
      closet.where((o) => _sameKind(o, item)).toList(),
      topN: closet.length,
      excludeId: item.id,
    ))
      if (m.distance < _similarColor) m.card,
  ];
  final twins = similar.where(
    (o) =>
        colorDistance(o.swatch, item.swatch) < _sameColor &&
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
      '옷장이 비어 있어 아직 맞춰 볼 옷이 없어요',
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
    usefulDays: usefulDays,
    reasons: reasons,
  );
}

/// 옷장에 모자란 옷을 급한 날부터 최대 4가지. [days]는 날짜 순으로 준다.
List<ClosetGap> findGaps(List<Item> closet, List<UpcomingDay> days) {
  final gaps = <ClosetGap>[];
  // 앞에서 권한 옷도 가진 셈 친다 → 같은 옷을 두 번 권하지 않고, 색도 서로 맞는다
  final owned = [...closet];
  void add(String category, String look, int warmth, String reason) {
    final gap = ClosetGap(
      category: category,
      look: look,
      warmth: warmth,
      hex: _bestColor(category, look, owned),
      reason: reason,
    );
    gaps.add(gap);
    owned.add(gap.draft);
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
        '${day.title} · ${w.isForecast ? '' : '평년 '}최고 ${w.high.round()}°. '
        '${_why(c, day, mine)}',
      );
    }
  }
  // 일정과 상관없이 하나도 없는 기본 옷 (원피스가 있으면 상의 · 하의는 급하지 않다)
  bool has(String c) => owned.any((i) => i.category == c);
  for (final c in const ['상의', '하의', '신발', '아우터']) {
    if (has(c) || (c != '신발' && c != '아우터' && has('원피스'))) continue;
    add(c, '단정', 2, '옷장에 $c${_iGa(c)} 하나도 없어요. 두루 입을 기본 옷이에요');
  }
  return gaps.take(4).toList();
}

String _why(String c, UpcomingDay day, List<Item> mine) {
  if (mine.isEmpty) return '옷장에 $c${_iGa(c)} 하나도 없어요';
  final rightLook = mine.where((i) => lookGap(day.look, i.look) < 2);
  if (rightLook.isEmpty) return "'${day.look}' 분위기에 맞는 $c${_iGa(c)} 없어요";
  final need = _needWarmth(c, day);
  return rightLook.every((i) => i.warmth < need)
      ? '분위기에 맞는 $c${_iGa(c)} 이 기온엔 얇아요'
      : '이 기온과 분위기에 맞는 $c${_iGa(c)} 없어요';
}

String _iGa(String category) => category == '신발' ? '이' : '가';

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
    final key = (d.look, t.top, t.bottom, t.outer, d.weather.isWet);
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
/// 포인트는 없어도 되는 자리라 뺀다 — 점수를 더해 후보와의 비교가 불공평해진다.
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
  ))
    if (o.missing.isEmpty && !_clashes(o.items)) o,
];

/// 몸에서 맞닿는 종류 (Outfit.items와 같은 순서)
const _touching = {
  '아우터상의', '아우터원피스', '아우터포인트', '상의하의', //
  '상의포인트', '원피스포인트', '하의신발', '원피스신발',
};

bool _clashes(List<Item> items) {
  for (final (n, a) in items.indexed) {
    for (final b in items.skip(n + 1)) {
      if (_touching.contains(a.category + b.category) &&
          colorHarmony(a.swatch, b.swatch) < 0) {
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

/// 함께 입을 옷들과 평균적으로 가장 잘 어울리는 색
String _bestColor(String category, String look, List<Item> owned) {
  final partners = owned.where(
    (i) =>
        _touching.contains(category + i.category) ||
        _touching.contains(i.category + category),
  );
  var best = _neutrals.keys.first;
  var bestScore = double.negativeInfinity;
  for (final hex in _neutrals.keys.take(look == '포멀' ? 4 : 7)) {
    final color = Item(id: '', name: '', category: '', hex: hex).swatch;
    final score = partners.fold(
      0.0,
      (s, i) => s + colorHarmony(color, i.swatch),
    );
    if (score > bestScore) (best, bestScore) = (hex, score);
  }
  return best;
}
