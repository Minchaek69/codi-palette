// 코디 추천 — 날씨(두께) · 일정(분위기) · 색 조화 · 최근 입은 옷을 점수로 매겨 한 벌을 고른다.
// 서버나 AI 없이 순수 계산이라, 왜 골랐는지 이유를 그대로 화면에 보여 줄 수 있다.
import 'dart:math' as math;

import 'package:flutter/painting.dart' show Color, HSVColor;

import '../models/item.dart';
import '../models/my_style.dart';
import '../models/weather.dart';
import 'dislike.dart';
import 'josa.dart';
import 'styling.dart';
import 'taste.dart';
import 'wearer.dart';

/// 추천에 필요한 조건 묶음
class OutfitRequest {
  const OutfitRequest({
    required this.closet,
    required this.weather,
    required this.look,
    this.liked = const {},
    this.recentlyWorn = const {},
    this.mustInclude,
    this.fixed = const [],
    this.taste = const MyStyle(),
    this.free = false,
  });

  final List<Item> closet; // 위시(owned == false)은 섞여 있어도 쓰지 않는다
  final DayWeather weather;
  final String look; // Plan.look (planTypes의 값)
  final Set<String> liked; // 하트를 누른 옷 — 조금 더 먼저 고른다
  final Set<String> recentlyWorn; // 같은 날이나 앞뒤 날의 다른 일정에 입기로 한 옷 — 뒤로 미룬다
  final Item? mustInclude; // 꼭 넣을 옷 (위시를 맞춰 볼 때)
  final List<Item> fixed; // 그대로 둘 옷 — 종류마다 하나 (영감에서 고정한 블록)

  final MyStyle taste; // 내 스타일 — 비어 있으면 점수에 아무것도 더하지 않는다
  final bool free; // 일정이 없는 날 — 좋아하는 옷이면 분위기가 한 단계 달라도 괜찮다

  /// 피할 코디. 위아래를 직접 정해 두었으면 그 뜻을 따른다
  List<DislikedLook> get _bad {
    if (taste.disliked.isEmpty) return const [];
    final k = _kept;
    return k.containsKey('원피스') || k.containsKey('상의') && k.containsKey('하의')
        ? const []
        : taste.disliked;
  }

  /// 종류 → 꼭 넣을 옷
  Map<String, Item> get _kept => {
    for (final i in fixed) i.category: i,
    ?mustInclude?.category: ?mustInclude,
  };
}

/// 추천 한 벌
class Outfit {
  const Outfit({
    required this.items,
    required this.score,
    this.reasons = const [],
    this.cautions = const [],
    this.missing = const [],
    this.off = 0,
  });

  final List<Item> items; // 아우터 → 상의 → 하의(또는 원피스) → 신발 → 포인트 순
  final double score;
  final int off; // 그날 날씨 · 자리에 어긋난 수. 0이면 모두 알맞다. 추천은 이것부터 본다
  final List<String> reasons; // 왜 골랐는지
  final List<String> cautions; // 아쉬운 점 · 챙길 것
  final List<String> missing; // 옷장에 하나도 없어 비운 종류

  /// 순위를 정하는 값 — 어긋난 수가 먼저고, 같으면 점수. 색이나 하트가 날씨를 이기지 못한다
  double get rank => _rank(off, score);
}

double _rank(int off, double score) => score - off * _offWeight;
const _offWeight = 10000; // 점수 차이를 모두 합쳐도 넘지 못하는 크기

/// 기온에 맞는 두께. outer가 0이면 겉옷이 필요 없다.
class WarmthTarget {
  const WarmthTarget(this.top, this.bottom, this.outer, {this.easy = false});
  final int top;
  final int bottom;
  final int outer;
  final bool easy; // 긴팔 한 겹이 딱 좋은 날 — 윗옷은 얇아도, 보통이어도 맞다
}

/// dressAdvice와 같은 온도에서 나눈다 — 문장과 추천이 어긋나지 않게
WarmthTarget warmthTargetFor(DayWeather w) => switch (w.feels) {
  >= 23 => const WarmthTarget(1, 1, 0),
  // 겉옷 없이 딱 좋은 기온도 바람이 불면 쌀쌀하다
  >= 18 => WarmthTarget(1, 2, w.isWindy ? 1 : 0, easy: true),
  >= 13 => const WarmthTarget(2, 2, 1),
  >= 7 => const WarmthTarget(2, 2, 2),
  >= 0 => const WarmthTarget(3, 2, 3),
  _ => const WarmthTarget(3, 3, 3),
};

/// 그날 할 일까지 본 두께. 운동하는 날은 몸이 더워지니 안에 입는 옷을 한 단계 얇게 본다.
/// 바지는 18도 아래면 긴바지(보통 두께)가 맞다
WarmthTarget targetFor(DayWeather w, String look) {
  final t = warmthTargetFor(w);
  if (look != '운동') return t;
  return WarmthTarget(
    math.max(1, t.top - 1),
    w.feels < 18 ? 2 : 1,
    t.outer == 2 ? 1 : t.outer, // 쌀쌀해도 얇은 겉옷 하나면 된다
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
    // 털신은 추운 날에만 신는다
    '신발' when gap > 0 && _fur.hasMatch(i.name) => gap,
    // 다른 신발은 두 단계 어긋날 때만 따진다. 얇은 운동화는 추운 날에도 신는다
    '신발' => gap.abs() < 2 || (gap < 0 && i.look == '운동') ? 0 : gap,
    '포인트' => math.max(0, gap), // 가방 · 목걸이는 얇아도 괜찮다
    '상의' || '원피스' when t.easy && i.warmth < 3 => 0,
    '아우터' when t.outer == 1 && i.warmth == 2 => 0, // 트렌치 · 재킷도 얇은 겉옷이다
    _ => gap,
  };
}

/// [warmthGap]에 그날 할 일까지 본 것. 움직이면 몸이 더워지니, 운동하는 날엔
/// 한 단계 얇은 운동복도 알맞다. 덥지 않으면 맨투맨 두께도 괜찮다
int gapOn(Item i, OutfitRequest r) {
  final t = targetFor(r.weather, r.look);
  final gap = warmthGap(i, t);
  if (r.look != '운동') return gap;
  if (i.category == '상의' && i.warmth == 2 && r.weather.feels < 23) return 0;
  return gap == -1 && i.look == '운동' && i.category != '아우터' ? 0 : gap;
}

/// 그날 필요한 겉옷 · 옷차림을 한 문장으로
String dressAdvice(DayWeather w) =>
    '${needsWindbreak(w) ? '${w.windWord}. ' : ''}${_dressFor(w)}';

String _dressFor(DayWeather w) => switch (w.feels) {
  >= 27 => '얇고 바람이 잘 통하는 옷이 좋아요.',
  >= 23 => '반팔이나 얇은 셔츠면 충분해요.',
  >= 18 => w.isWindy ? '바람을 막을 얇은 겉옷을 하나 걸치세요.' : '긴팔 한 겹이 딱 좋은 기온이에요.',
  >= 13 => '얇은 겉옷을 하나 걸치세요.',
  >= 7 => '코트나 재킷이 필요해요.',
  >= 0 => '두꺼운 겉옷에 니트를 받쳐 입으세요.',
  _ => '많이 추워요. 패딩이나 두꺼운 코트로 단단히 입으세요.',
};

/// 바람을 막을 겉옷이 좋은 날. 더운 날의 바람은 시원할 뿐이라 뺀다
bool needsWindbreak(DayWeather w) => w.isWindy && w.feels < 23;

// 옷감과 모양은 이름의 말로 알아본다. 이름에 없으면 좋다 나쁘다 하지 않는다
final _breezy = RegExp('가디건|카디건|플리스|후리스|뽀글이|니트|조끼|베스트');
final _windproof = RegExp(
  '바람막이|윈드|아노락|패딩|다운|푸퍼|파카|코트|트렌치|바바리|'
  '가죽|레더|라이더|무스탕|점퍼|블루종|봄버|항공|야상',
);
final _vest = RegExp('조끼|베스트');
final _rainwear = RegExp('바람막이|윈드|레인|패딩');
final _skirt = RegExp('치마|스커트|원피스');
final _light = RegExp('미니|플레어|플리츠|주름|테니스|티어드');
final _bareLeg = RegExp('미니|반바지|쇼츠|숏팬츠');
final _shorts = RegExp('반바지|쇼츠|숏팬츠');
final _notSporty = RegExp(r'블라우스|(?<!티)셔츠|니트|가디건|데님|슬랙스|가죽|라이더');
final _sportyOuter = RegExp('바람막이|윈드|아노락|후드|조끼|베스트');
final _longSleeve = RegExp('긴팔|블라우스|(?<!티|반팔)셔츠');
final _denim = RegExp('데님|청바지|청자켓|청재킷|청치마|[연중진흑]청');
final _openShoes = RegExp('샌들|슬리퍼|슬라이드|쪼리|뮬');
final _canvas = RegExp('캔버스|컨버스|에스파드리유');
final _suede = RegExp('스웨이드|세무|누벅|어그');
// '로퍼' · '지퍼' · '퍼플'은 털이 아니다
final _fur = RegExp(r'(^|\s|페이크|인조|에코)퍼(\s|$|부츠|슬리퍼)|털|무톤|시어링|어그');
final _heels = RegExp('힐|펌프스');
final _flats = RegExp('플랫(?!폼)|메리제인|발레|슬링백');
final _loafers = RegExp('로퍼');
final _dressShoes = RegExp('로퍼|구두|옥스퍼드|에스파드리유');
final _snug = RegExp('패딩|롱'); // 아주 추운 날의 겉옷
final _boots = RegExp('부츠|워커|장화');
final _toughShoes = RegExp('부츠|워커|장화|레인|가죽|레더');
final _airy = RegExp('반팔|민소매|나시|슬리브리스|린넨|반바지|쇼츠|샌들');
final _sleeveless = RegExp('민소매|나시|슬리브리스');
final _warmKnit = RegExp('니트|스웨터|기모');

/// 이름의 마지막 말이 옷 종류다 (블랙 롱코트 → 롱코트). 너무 길면 종류로 부른다.
/// '자켓'만으로는 어떤 옷인지 모르니 앞말도 붙인다 (네이비 봄버 자켓 → 봄버 자켓)
String kindOf(Item i) {
  final words = i.name.trim().split(RegExp(r'\s+'));
  final last = words.last;
  if (last.isEmpty || last.length > 6) return i.category;
  const vague = {'자켓', '재킷', '조끼', '팬츠'};
  if (words.length < 3 || !vague.contains(last)) return last;
  final full = '${words[words.length - 2]} $last';
  return full.length > 8 ? last : full;
}

/// 바람을 막아 주는 겉옷 (패딩 조끼는 팔이 비어 아니다)
bool blocksWind(Item i) =>
    i.category == '아우터' && !letsWindIn(i) && _windproof.hasMatch(i.name);

/// 바람이 스며드는 겉옷
bool letsWindIn(Item i) => i.category == '아우터' && _breezy.hasMatch(i.name);

/// 바람에 날리기 쉬운 치마
bool _flutters(Item i) =>
    const {'하의', '원피스'}.contains(i.category) &&
    _skirt.hasMatch(i.name) &&
    _light.hasMatch(i.name);

bool _isShoes(Item i, RegExp kind) =>
    i.category == '신발' && kind.hasMatch(i.name);

const _sandalFrom = 21; // 발이 드러나는 신발은 이 체감 온도부터
const _bitter = 2; // 이보다 추우면 플리스 · 얇은 치마 · 납작한 구두로는 모자란다

/// 매서운 날의 플리스 · 가디건 — 겉옷이 이것뿐이면 춥다
bool _thinShell(Item i, DayWeather w) =>
    (w.feels < _bitter || w.isSnow) && letsWindIn(i);

/// 추운 날 다리가 시린 짧거나 얇은 치마
bool _coldSkirt(Item i, DayWeather w) =>
    w.feels < 7 &&
    const {'하의', '원피스'}.contains(i.category) &&
    _skirt.hasMatch(i.name) &&
    _light.hasMatch(i.name);

/// 눈길에 미끄러운 신발
bool _slippery(Item i) =>
    [_flats, _heels, _loafers].any((kind) => _isShoes(i, kind));

/// 운동하기 불편한 신발
bool _notForGym(Item i) => [
  _openShoes,
  _boots,
  _heels,
  _flats,
  _dressShoes,
].any((kind) => _isShoes(i, kind));

/// 이 온도에 발이 시린 신발
bool _coldFeet(Item i, DayWeather w) =>
    w.feels < _sandalFrom && _isShoes(i, _openShoes) ||
    w.feels < _bitter && _isShoes(i, _flats);

/// 추운 날의 반바지 — 운동하는 날이라도 밖은 춥다
bool _coldLegs(Item i, DayWeather w) =>
    w.feels < 13 && i.category == '하의' && _shorts.hasMatch(i.name);

/// 격식 있는 날의 반바지 — 더워도 긴바지가 먼저다
bool _shortsAtFormal(Item i, String look) =>
    look == '포멀' && i.category == '하의' && _shorts.hasMatch(i.name);

/// 젖으면 곤란한 신발
bool _soaks(Item i) =>
    [_suede, _canvas, _openShoes, _fur].any((kind) => _isShoes(i, kind));

/// 비 · 눈에 잘 견디는 신발
bool _shrugsRain(Item i) => _isShoes(i, _toughShoes) && !_soaks(i);

/// 옷 하나가 그날에 얼마나 맞는지 — [off]는 어긋난 수(0이면 알맞다), [score]는 그 안에서의 순서
({int off, double score}) itemFit(Item i, OutfitRequest r) =>
    (off: _offOf(i, r), score: _itemScore(i, r));

/// 분위기가 얼마나 어긋나는지 (0 = 딱 맞음, 3 = 많이 어긋남)
int lookGap(String want, String have) {
  if (want == have) return 0;
  const order = {'캐주얼': 0, '단정': 1, '포멀': 2};
  if (want == '운동') return have == '캐주얼' ? 1 : 3;
  if (have == '운동') return want == '캐주얼' ? 1 : 3;
  return ((order[want] ?? 0) - (order[have] ?? 0)).abs();
}

/// 옷 색 두 개의 조화 (-1 부딪힘 ~ 1 잘 어울림)
double colorHarmony(Color a, Color b) => _harmony(_Tone(a), _Tone(b));

/// 옷 두 벌의 색 조화 — 옷마다 색을 한 번만 풀어 둔다 (쇼핑은 같은 옷을 수천 번 견준다)
double itemHarmony(Item a, Item b) => _harmony(_toneOf(a), _toneOf(b));

double _harmony(_Tone a, _Tone b) {
  if (a.neutral || b.neutral) {
    // 무채색 · 베이지는 어디에나 맞는다. 밝기 차이가 있으면 더 또렷하다
    return 0.6 + math.min((a.light - b.light).abs(), 0.4);
  }
  final d = (a.hue - b.hue).abs();
  final hue = d > 180 ? 360 - d : d;
  if (hue <= 40) return 0.8; // 톤온톤 · 유사색
  if (hue >= 150) return 0.3; // 보색 — 또렷한 포인트
  return -0.7;
}

/// 색에서 조화 계산에 쓰는 값만 뽑은 것
class _Tone {
  _Tone(Color c)
    : neutral = isNeutral(c),
      light = c.computeLuminance(),
      hue = HSVColor.fromColor(c).hue;

  final bool neutral;
  final double light;
  final double hue;
}

final _tones = <String, _Tone>{}; // 색상코드 → 성질

_Tone _toneOf(Item i) {
  if (_tones.length > 500) _tones.clear();
  return _tones[i.hex] ??= _Tone(i.swatch);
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
const _worseClash = 5; // 1등보다 이만큼 넘게 어수선한 옷차림도 권하지 않는다
const _tooClash = 16; // 이보다 어수선하면 1등일 때만 권한다

int _clashLimit(int first) =>
    math.max(first, math.min(first + _worseClash, _tooClash));
const _worthShowing = 22; // 1등보다 이만큼 넘게 떨어지는 코디는 권하지 않는다

/// 조건에 맞는 코디를 최대 [count]벌. 첫 벌이 가장 점수가 높고, 그다음은 앞에서 고른 상의 · 하의와
/// 덜 겹치는 쪽을 먼저 고른다. 권할 만한 것이 적으면 [count]보다 적게 돌려준다.
/// 옷이 부족하면 있는 것으로 맞추고 Outfit.missing에 빠진 종류를 적는다.
/// 조합만 셀 때는 [explain]을 꺼서 이유 문장을 만들지 않는다 (쇼핑).
/// [vary]면 겉옷 · 신발도 돌려 가며 바꾼다 (영감). 첫 벌은 어느 쪽이든 같다.
List<Outfit> recommendOutfits(
  OutfitRequest r, {
  int count = 3,
  bool explain = true,
  bool vary = false,
  bool layer = true, // 멜빵 · 끈 원피스에 받쳐 입을 윗옷까지 고른다
}) {
  final kept = r._kept;
  if (!kept.keys.every(_slots.contains)) return const [];
  final target = targetFor(r.weather, r.look);
  final bySlot = <String, List<_Piece>>{for (final s in _slots) s: []};
  // 여성복과 남성복이 한 벌에 섞이지 않게 먼저 거른다. 꼭 넣을 옷이 있으면 그 옷도 함께 본다
  final wear = wearFor(r.taste, [...r.closet, ...kept.values]);
  for (final i in wornBy(r.closet, wear)) {
    if (i.owned && !kept.containsKey(i.category)) {
      bySlot[i.category]?.add(_Piece(i, r));
    }
  }
  bySlot.updateAll((_, l) => _best(_withoutPoor(l, r)));
  kept.forEach((c, i) => bySlot[c] = [_Piece(i, r)]);

  // 몸통: 상의+하의 또는 원피스
  final bodies = <List<_Piece>>[];
  final tops = bySlot['상의']!, bottoms = bySlot['하의']!;
  final dress = kept.containsKey('원피스');
  if (!dress) {
    for (final t in tops.isEmpty ? <_Piece?>[null] : tops) {
      for (final b in bottoms.isEmpty ? <_Piece?>[null] : bottoms) {
        if (t != null || b != null) bodies.add([?t, ?b]);
      }
    }
  }
  // 운동하는 날에는 원피스를 권하지 않는다
  if (dress ||
      (r.look != '운동' && !kept.containsKey('상의') && !kept.containsKey('하의'))) {
    bodies.addAll([
      for (final d in bySlot['원피스']!) [d],
    ]);
  }
  // 받쳐 입을 옷이 없는 멜빵 원피스는 권하지 않는다 (직접 고른 옷이면 그대로 둔다)
  final inners = !layer
      ? const <_Piece>[]
      : kept['상의'] != null
      ? tops
      : [
          for (final i in wornBy(r.closet, wear))
            if (i.owned && isInner(i)) _Piece(i, r),
        ];
  bool bare(List<_Piece> b) => needsInner(b.first.item, r.weather.high);
  if (!dress && inners.isEmpty) bodies.removeWhere(bare);
  // 원피스로 한 벌이 되면, 위아래 중 하나가 빈 코디는 권하지 않는다
  bool whole(List<_Piece> b) => b.length == 2 || b.first.item.category == '원피스';
  if (bodies.any(whole)) bodies.removeWhere((b) => !whole(b));

  final mustOuter = kept.containsKey('아우터');
  final needOuter = target.outer > 0 || mustOuter;
  var outers = <_Piece?>[if (needOuter) ...bySlot['아우터']!];
  if (!needOuter) {
    outers = [null];
  } else if (!mustOuter && target.outer == 1) {
    // 얇은 겉옷이면 되는 날: 알맞은 것이 있으면 꼭 입고, 패딩뿐이면 안 입는 쪽이 낫다.
    // 운동하는 날은 몸이 더워지니 쌀쌀해도 패딩까지는 입지 않는다
    final fine = outers.where(
      (o) => o!.item.warmth <= 2 && lookGap(r.look, o.item.look) <= 2,
    );
    outers = fine.isEmpty ? [...outers, null] : fine.toList();
  }
  if (outers.isEmpty) outers.add(null);
  final shoes = bySlot['신발']!.isEmpty ? <_Piece?>[null] : bySlot['신발']!;
  final points = <_Piece?>[
    if (!kept.containsKey('포인트')) null,
    ...bySlot['포인트']!.take(3),
  ];

  final bad = r._bad;
  _Set make(List<_Piece> body, [_Used? used]) => _bestWith(
    body,
    outers,
    shoes,
    points,
    used: used,
    needOuter: needOuter,
    bad: bad,
  );
  final picked = vary
      ? _varied(bodies, make, count)
      : _oneEach(bodies, make, count);
  for (final p in picked) {
    if (inners.isEmpty || p.body.first.item.category != '원피스') continue;
    if (bare(p.body) || kept['상의'] != null) p.inner = _innerFor(p, inners);
  }
  return [
    for (final p in picked)
      explain
          ? _explain(p.items, p.score, p.off, r)
          : Outfit(
              items: p.items,
              score: p.score,
              off: p.off,
              missing: _missing(p.items, noOuter: _noOuter(r)),
            ),
  ];
}

/// 원피스 안에 받쳐 입을 윗옷 — 그날 기온과 겉옷 · 원피스의 색에 가장 잘 맞는 것
_Piece _innerFor(_Set p, List<_Piece> inners) {
  double fit(_Piece i) =>
      i.rank +
      _harmony(i.tone, p.body.first.tone) * 8 -
      stylingCost(i.styling, null, p.outer?.styling, p.shoes?.styling);
  return inners.reduce((a, b) => fit(b) > fit(a) ? b : a);
}

/// 더 알맞은 옷이 있으면 아예 빼는 옷 — 추운 날의 반바지 · 매서운 날의 플리스 ·
/// 눈길에 미끄러운 신발 · 운동하기 불편한 신발. 그것뿐이면 그대로 둔다
List<_Piece> _withoutPoor(List<_Piece> all, OutfitRequest r) {
  final w = r.weather;
  bool poor(_Piece p) =>
      _coldLegs(p.item, w) ||
      _thinShell(p.item, w) ||
      w.isSnow && _slippery(p.item) ||
      r.look == '운동' && _notForGym(p.item);
  final bad = all.where(poor).map((p) => p.off);
  if (bad.isEmpty) return all;
  final least = bad.reduce(math.min);
  final fine = all.where((p) => !poor(p)).toList();
  return fine.any((p) => p.off < least) ? fine : all;
}

/// 몸통마다 가장 좋은 조합 하나씩 — '다른 추천'이 정말 달라 보이게
List<_Set> _oneEach(
  List<List<_Piece>> bodies,
  _Set Function(List<_Piece>) make,
  int count,
) {
  final rest = <_Set>[];
  final from = <List<_Piece>>[];
  for (final b in bodies) {
    final s = make(b);
    if (!s.score.isFinite) continue; // 별로라고 한 코디뿐이다
    rest.add(s);
    from.add(b);
  }
  // 이미 고른 상의 · 하의가 또 나오면 뒤로 미룬다
  final rank = [for (final s in rest) s.rank];
  final picked = <_Set>[];
  while (picked.length < count && rest.isNotEmpty) {
    var top = 0;
    for (var n = 1; n < rank.length; n++) {
      if (rank[n] > rank[top]) top = n;
    }
    final next = rest.removeAt(top), body = from.removeAt(top);
    rank.removeAt(top);
    if (picked.isNotEmpty &&
        (next.score < picked.first.score - _worthShowing ||
            next.clash > _clashLimit(picked.first.clash))) {
      continue;
    }
    picked.add(next);
    for (var n = 0; n < rank.length; n++) {
      for (final p in from[n]) {
        if (body.contains(p)) rank[n] -= 8;
      }
    }
  }
  return picked;
}

/// 겉옷 · 상의 · 하의 · 신발을 모두 돌려 가며 고른다. 같은 조합은 두 번 나오지 않는다
List<_Set> _varied(
  List<List<_Piece>> bodies,
  _Set Function(List<_Piece>, _Used) make,
  int count,
) {
  final used = _Used();
  final rest = [...bodies];
  final picked = <_Set>[];
  _Piece? last; // 바로 앞의 윗옷 — 연달아 나오지 않게 더 미룬다
  while (picked.length < count && rest.isNotEmpty) {
    _Set? next;
    var best = double.negativeInfinity;
    List<_Piece>? from;
    for (final body in rest) {
      final s = make(body, used);
      final rank =
          s.rank -
          s.repeats -
          body.fold(0, (n, p) => n + used.of(p)) -
          (body.first == last ? 20 : 0);
      if (rank > best) (next, best, from) = (s, rank, body);
    }
    if (next == null) break; // 더 권할 것이 없다
    last = from!.first;
    used.taken.add(next.key);
    if (picked.isEmpty) {
      used.floor = next.score - _worthShowing;
      used.clash = _clashLimit(next.clash);
    }
    picked.add(next);
    for (final p in [next.outer, ...from].nonNulls) {
      used.times[p] = used.of(p) + 8;
    }
    // 신발은 후보가 적어 같은 것이 되풀이되기 쉽다 → 더 많이 미룬다
    if (next.shoes case final s?) used.times[s] = used.of(s) + 24;
  }
  return picked;
}

/// [vary]로 고를 때 앞에서 쓴 옷의 감점과 이미 나온 조합
class _Used {
  final times = <_Piece, int>{};
  final taken = <Object>{};
  double floor = double.negativeInfinity; // 이보다 낮은 점수는 권하지 않는다
  int clash = 1 << 20; // 이보다 어울리지 않는 옷차림도 권하지 않는다
  int of(_Piece? p) => p == null ? 0 : times[p] ?? 0;
}

/// 조합 하나
class _Set {
  _Set(this.body, this.outer, this.shoes, this.point, this.score, this.off);

  final List<_Piece> body;
  final _Piece? outer, shoes, point;
  final double score;
  final int off;
  _Piece? inner; // 원피스 안에 받쳐 입는 윗옷
  int clash = 0; // 옷차림 규칙의 감점 (styling.dart)
  int repeats = 0; // 앞에서 이미 쓴 겉옷 · 신발의 감점

  double get rank => score.isFinite ? _rank(off, score) : score;
  Object get key => (body.first, body.last, outer, shoes);
  List<Item> get items => [
    ?outer?.item,
    ?inner?.item,
    for (final b in body) b.item,
    ?shoes?.item,
    ?point?.item,
  ];
}

/// 조합할 옷 한 벌 — 점수와 색 성질은 한 번만 계산한다
class _Piece {
  _Piece(this.item, OutfitRequest r)
    : score = _itemScore(item, r),
      off = _offOf(item, r),
      denim = _isDenim(item),
      gym = r.look == '운동',
      hits = r._bad.isEmpty ? const [] : dislikeHits(item, r._bad),
      styling = _stylingOf(item),
      tone = _toneOf(item);

  final Item item;
  final double score;
  final int off;
  final bool denim, gym;
  final List<int> hits; // 별로라고 한 코디마다 겹치는 정도
  final Styling styling;
  final _Tone tone;

  double get rank => _rank(off, score);
}

final _stylings = <(String, String), Styling>{}; // 이름 · 색상코드 → 성질

Styling _stylingOf(Item i) {
  if (_stylings.length > 500) _stylings.clear();
  return _stylings[(i.name, i.hex)] ??= Styling(i);
}

bool _isDenim(Item i) => i.category != '신발' && _denim.hasMatch(i.name);

/// 이 몸통에 겉옷 · 신발을 바꿔 가며 얹어 가장 좋은 한 벌을 찾고, 어울리면 포인트를 더한다.
/// 옷마다의 점수 + 맞닿는 색의 조화 − 데님끼리 겹친 만큼 − (색감이 강한 옷이 셋 이상이면 어수선하다) − 필요한 겉옷이 없는 만큼
_Set _bestWith(
  List<_Piece> body,
  List<_Piece?> outers,
  List<_Piece?> shoes,
  List<_Piece?> points, {
  required bool needOuter,
  required List<DislikedLook> bad,
  _Used? used,
}) {
  double pair(_Piece? a, _Piece? b) =>
      a == null || b == null ? 0 : _harmony(a.tone, b.tone) * 8;
  int color(_Piece? p) => p == null || p.tone.neutral ? 0 : 1;
  int messy(int strong) => strong > 2 ? (strong - 2) * 8 : 0;
  // 맞닿는 데님은 답답해 보인다. 데님 자켓에 청바지는 사이에 다른 윗옷이 있으면 괜찮다
  int denim(_Piece? a, _Piece? b, int cost) =>
      (a?.denim ?? false) && (b?.denim ?? false) ? cost : 0;

  // 원피스는 위아래를 모두 맡는다
  final dress = body.first.item.category == '원피스';
  final top = dress || body.first.item.category == '상의' ? body.first : null;
  final bottom = dress || body.last.item.category == '하의' ? body.last : null;
  var bodyScore =
      100.0 + (dress ? 0.0 : pair(top, bottom) - denim(top, bottom, 12));
  var bodyOff = 0;
  for (final p in body) {
    bodyScore += p.score;
    bodyOff += p.off;
  }
  final bodyColors = body.fold(0, (n, p) => n + color(p));
  final withShoes = [for (final s in shoes) pair(s, bottom)];

  var best = double.negativeInfinity;
  var chosen = _Set(body, null, null, null, best, 0);
  for (final o in outers) {
    final bare = o == null && needOuter;
    final base =
        bodyScore +
        (o?.score ?? 0) +
        pair(o, top) -
        denim(o, top, 12) -
        (dress ? 0 : denim(o, bottom, 4)) -
        (bare ? 18 : 0);
    final colors = bodyColors + color(o);
    for (final (n, s) in shoes.indexed) {
      final clash = stylingCost(
        body.first.styling,
        dress || body.length < 2 ? null : body.last.styling,
        o?.styling,
        s?.styling,
        gym: body.first.gym,
      );
      if (used != null && clash > used.clash) continue;
      final hate = bad.isEmpty
          ? 0
          : dislikeCost(bad, [
              for (final p in [...body, o, s])
                p == null ? null : (category: p.item.category, hits: p.hits),
            ]);
      if (hate == blocked) continue;
      final score =
          base +
          (s?.score ?? 0) +
          withShoes[n] -
          messy(colors + color(s)) -
          clash -
          hate;
      final off = bodyOff + (o?.off ?? (bare ? 1 : 0)) + (s?.off ?? 0);
      final repeats = used == null ? 0 : used.of(o) + used.of(s);
      final rank = _rank(off, score) - repeats;
      if (rank <= best || (used != null && score < used.floor)) continue;
      final next = _Set(body, o, s, null, score, off)
        ..repeats = repeats
        ..clash = clash;
      if (used != null && used.taken.contains(next.key)) continue;
      best = rank;
      chosen = next;
    }
  }
  if (!best.isFinite || points.length == 1 && points.first == null) {
    return chosen;
  }

  // 포인트는 마지막에 얹는다 — 가방 하나 때문에 겉옷이나 신발이 바뀌지 않게.
  // 없어도 되는 자리라 순위에는 넣지 않는다. 꼭 넣을 포인트일 때만 점수에 더한다
  final o = chosen.outer, s = chosen.shoes;
  final strong = bodyColors + color(o) + color(s);
  double added(_Piece? p) =>
      (p?.rank ?? 0) +
      pair(p, o ?? top) +
      messy(strong) -
      messy(strong + color(p));
  final p = points.reduce((a, b) => added(b) > added(a) ? b : a);
  final must = !points.contains(null);
  final off = must ? p!.off : 0;
  return _Set(
      body,
      o,
      s,
      p,
      chosen.score + (must ? added(p) + off * _offWeight : 0),
      chosen.off + off,
    )
    ..repeats = chosen.repeats
    ..clash = chosen.clash;
}

bool _isBody(Item i) => _body.contains(i.category);

/// 잘 맞는 순. 점수가 같으면 id 순이라, 옷장 순서가 달라도 같은 추천이 나온다
List<_Piece> _best(List<_Piece> pieces) {
  pieces.sort((a, b) {
    final byScore = b.rank.compareTo(a.rank);
    return byScore != 0 ? byScore : a.item.id.compareTo(b.item.id);
  });
  return pieces.take(_perSlot).toList();
}

/// 두께가 안 맞는 만큼의 감점. 추운데 얇은 옷은 더운 쪽보다 크게 깎는다
int _warmthPenalty(Item i, WarmthTarget t) {
  // 가방 · 목걸이는 날씨를 안 탄다. 머플러처럼 두꺼운 소품은 하트를 눌렀어도 추운 날로 미룬다
  if (i.category == '포인트') return i.warmth == 3 ? (3 - t.top) * 20 : 0;
  final gap = i.warmth - warmthFor(i.category, t);
  // 신발은 두께보다 분위기가 중요하다
  if (i.category == '신발') return gap * gap * 4;
  // 트렌치 · 재킷도 되지만 얇은 쪽을 조금 먼저
  if (i.category == '아우터' && t.outer == 1 && gap == 1) return 3;
  // 긴팔 한 겹이 좋은 날은 _weatherTaste가 온도를 보고 정한다
  if (_isUpper(i) && t.easy && i.warmth < 3) return 0;
  if (gap < 0) return -gap * (i.category == '원피스' ? 18 : 13);
  return gap * (gap + 1) * 5; // 한 단계는 10, 두 단계는 30
}

/// 이 옷이 그날에 어긋난 수. 하나라도 어긋난 코디는 다 맞는 코디보다 앞에 오지 못한다.
/// 두께 한 단계마다 1 · 많이 다른 분위기 · 바람이 드는 겉옷 · 젖거나 시리거나 미끄러운 신발 ·
/// 추운 날의 반바지와 얇은 치마 · 가까운 날 입은 윗옷
int _offOf(Item i, OutfitRequest r) {
  final w = r.weather;
  final gap = gapOn(i, r);
  final look = lookGap(r.look, i.look);
  final gym = r.look == '운동';
  final outer = i.category == '아우터';
  final dressy = r.look == '단정' || r.look == '포멀';
  return [
    // 영하에도 바지는 보통 두께에 내복을 받쳐 입는다
    if (i.category == '하의' && gap == -1 && w.feels < 0)
      0
    else
      gap.abs() + (gap < 0 && outer ? 1 : 0), // 겉옷은 한 단계만 얇아도 춥다
    // 분위기는 많이 달라도 하나로만 센다 — 날씨를 이기지 못하게.
    // 편한 날에 갖춘 옷은 조금 과할 뿐이라 세지 않는다
    if (look >= (gym ? 1 : 2) && r.look != '캐주얼') 1,
    // 갖춰 입는 날의 바람막이 · 후드, 팔이 빈 조끼
    if (outer && dressy && i.warmth < 3 && _sportyOuter.hasMatch(i.name)) 1,
    if (outer && _vest.hasMatch(i.name)) 1,
    if (needsWindbreak(w) && letsWindIn(i) || _thinShell(i, w)) 1,
    if (w.isWet && _soaks(i)) 1,
    if (_coldFeet(i, w)) 1,
    if (w.isSnow && _slippery(i)) 1,
    if (gym && _notForGym(i)) 2,
    if (_coldLegs(i, w)) 2, // 조금 두꺼운 긴바지가 낫다
    if (_coldSkirt(i, w) && (w.feels < _bitter || w.isWindy))
      i.name.contains('미니') ? 2 : 1,
    if (_shortsAtFormal(i, r.look)) 1,
    if (_isUpper(i) && r.recentlyWorn.contains(i.id)) 1,
  ].fold(0, (a, b) => a + b);
}

/// 날씨에 더 좋거나 아쉬운 모양 · 옷감의 점수. 두께가 같은 옷끼리의 순서를 정한다
double _weatherTaste(Item i, DayWeather w) {
  final name = i.name;
  final hot = w.feels >= 23, freezing = w.feels < 0;
  final body = _isBody(i), upper = _isUpper(i);
  return [
    if (needsWindbreak(w) && blocksWind(i)) 6,
    if (w.isWindy && _flutters(i)) -8,
    if (w.isWet && _shrugsRain(i)) 6,
    if (w.isWet && i.category == '아우터' && _rainwear.hasMatch(name)) 4,
    if (i.category == '아우터' && _vest.hasMatch(name)) -4, // 팔이 비어 있다
    if (w.isWet && _stainsEasily(i)) -8,
    if (freezing && i.category == '아우터' && _snug.hasMatch(name)) 4,
    if (freezing && upper && i.warmth == 3 && _warmKnit.hasMatch(name)) 3,
    if (freezing && _isShoes(i, _boots)) 6,
    if (freezing && _isShoes(i, _canvas)) -8,
    if (!hot && _isShoes(i, _openShoes)) -4,
    if (w.feels < 13 && i.category == '하의' && _bareLeg.hasMatch(name)) -12,
    if (hot && upper && name.contains('긴팔')) -6,
    if (hot && (body || i.category == '신발') && _airy.hasMatch(name)) 3,
    if (!hot && upper && _sleeveless.hasMatch(name)) -8,
    if (!hot && upper && name.contains('반팔')) -4,
    // 긴팔 한 겹이 딱 좋은 날: 20도 아래면 긴팔 쪽, 위면 얇은 쪽을 먼저
    if (!hot && w.feels >= 18 && upper)
      if (w.feels >= 20)
        i.warmth == 2 ? -3 : 0
      else
        i.warmth == 1 && !_longSleeve.hasMatch(name) ? -8 : 0,
  ].fold(0, (a, b) => a + b);
}

/// 옷 하나의 점수: 두께 · 분위기 · 날씨 · 하트 · 최근 착용
double _itemScore(Item i, OutfitRequest r) {
  final target = targetFor(r.weather, r.look);
  var s = -_warmthPenalty(i, target).toDouble();
  // 더운 날 두꺼운 윗옷은 벗을 수도 없어 더 깎는다
  if (_isUpper(i) && r.weather.feels >= 23 && i.warmth > target.top) s -= 6;
  // 운동하는 날은 운동복이 먼저다
  final gap = lookGap(r.look, i.look);
  s -= r.look == '운동' && gap == 1 ? 20 : const [0, 9, 26, 45][gap];
  if (_shortsAtFormal(i, r.look)) s -= 10;
  if (r.look == '운동' && _notSporty.hasMatch(i.name)) s -= 6;
  // 단정해야 하는 날은 덜 갖춘 옷이 더 갖춘 옷보다 어색하다
  if (r.look == '단정' && i.look == '캐주얼') s -= 3;
  s += _weatherTaste(i, r.weather);
  if (r.liked.contains(i.id)) s += 8;
  if (r.recentlyWorn.contains(i.id)) s -= _isUpper(i) ? 24 : 5;
  // 포인트는 없어도 되는 자리라, 잘 맞을 때만 더하는 쪽이 이긴다
  if (i.category == '포인트') s += target.top == 3 && i.warmth == 3 ? 4 : 1;
  // 한 벌로 끝나는 옷은 상의-하의 색을 맞춘 것과 같다
  if (i.category == '원피스') s += 6;
  if (!r.taste.isEmpty) {
    final taste = tasteScore(i, r.taste);
    // 머플러 · 비니가 필요한 추운 날에는 좋아하는 가방이나 볼캡이 그 자리를 빼앗지 않는다
    final cold = i.category == '포인트' && target.top == 3 && i.warmth < 3;
    s += cold ? math.min(0, taste) : taste;
    // 원피스는 상의 · 하의 두 자리를 맡으니, 일정이 없는 날엔 두 벌만큼 좋아한 것으로 본다
    if (r.free && i.category == '원피스') s += math.max(0, taste);
    // 일정이 없으면 편한 옷과 단정한 옷 사이의 감점은 좋아하는 스타일이 지운다
    if (r.free && gap == 1 && r.look != '운동' && likesStyle(i, r.taste)) s += 9;
  }
  return s;
}

bool _isUpper(Item i) => i.category == '상의' || i.category == '원피스';

/// 비 · 눈 오는 날 얼룩지기 쉬운 밝은 신발과 하의
bool _stainsEasily(Item i) =>
    const {'신발', '하의'}.contains(i.category) && _toneOf(i).light > 0.6;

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

/// 이유 없이 고른 코디([recommendOutfits]의 explain: false)에 이유를 붙인다
Outfit explainOutfit(Outfit o, OutfitRequest r) =>
    _explain(o.items, o.score, o.off, r);

/// 고른 옷을 다시 보고, 사실인 이유만 적는다
Outfit _explain(List<Item> items, double score, int off, OutfitRequest r) {
  final reasons = <String>[];
  final cautions = <String>[];
  final outer = _of(items, '아우터');

  _explainWind(items, outer, r, reasons, cautions);
  _explainWarmth(items, outer, r, reasons, cautions);
  _explainLook(items, r.look, reasons, cautions);
  if (tasteReason(items, r.taste) case final mine?) reasons.add(mine);
  _explainColor(items, reasons, cautions);

  if (items.any((i) => r.liked.contains(i.id))) {
    reasons.add('최애 옷을 넣었어요');
  }
  final upper = items.where(_isUpper).firstOrNull;
  if (upper != null && r.recentlyWorn.contains(upper.id)) {
    cautions.add('${josa(upper.name, '은', '는')} 가까운 다른 일정에도 입는 옷이에요');
  } else if (upper != null &&
      r.closet.any((i) => _isUpper(i) && r.recentlyWorn.contains(i.id))) {
    reasons.add('가까운 다른 일정과 겹치지 않는 ${upper.category}예요');
  }
  // 겉옷 · 바지 · 신발은 며칠 이어 입어도 된다 — 윗옷이 다르면 다른 코디다
  final again = items
      .where((i) => !_isUpper(i) && r.recentlyWorn.contains(i.id))
      .firstOrNull;
  if (again != null && (upper == null || !r.recentlyWorn.contains(upper.id))) {
    reasons.add('${josa(again.name, '을', '를')} 한 번 더 — 윗옷을 바꿔 다르게 입어요');
  }
  _explainSky(items, r.weather, reasons, cautions);

  return Outfit(
    items: items,
    score: score,
    off: off,
    reasons: reasons,
    cautions: cautions,
    missing: _missing(items, noOuter: _noOuter(r)),
  );
}

/// 겉옷이 필요한 날인데 옷장에 하나도 없는지
bool _noOuter(OutfitRequest r) =>
    targetFor(r.weather, r.look).outer > 0 &&
    !r._kept.containsKey('아우터') &&
    !r.closet.any((i) => i.owned && i.category == '아우터');

/// 옷장에 하나도 없어 비운 종류
List<String> _missing(List<Item> items, {required bool noOuter}) {
  final dress = _of(items, '원피스') != null;
  return [
    if (noOuter) '아우터',
    if (!dress && _of(items, '상의') == null) '상의',
    if (!dress && _of(items, '하의') == null) '하의',
    if (_of(items, '신발') == null) '신발',
  ];
}

/// 바람 이야기는 바람 예보가 있는 날에만 한다
void _explainWind(
  List<Item> items,
  Item? outer,
  OutfitRequest r,
  List<String> reasons,
  List<String> cautions,
) {
  final w = r.weather;
  if (outer != null && !w.isWindy && _thinShell(outer, w)) {
    cautions.add('${kindOf(outer)}만으로는 추울 수 있어요. 안에 든든히 입으세요');
  }
  if (!w.isWindy) return;
  final wind = '${w.windWord}(${w.windText})';
  if (needsWindbreak(w) && outer != null) {
    final kind = kindOf(outer);
    if (blocksWind(outer)) {
      reasons.add('$wind — 바람을 막는 ${josa(kind, '을', '를')} 골랐어요');
    } else if (letsWindIn(outer)) {
      cautions.add('$wind — ${josa(kind, '은', '는')} 바람이 스며들 수 있어요');
    }
  }
  final skirt = items.where(_flutters).firstOrNull;
  if (skirt != null) {
    cautions.add('$wind — ${josa(skirt.name, '은', '는')} 바람에 날릴 수 있어요');
  }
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
      if (_isBody(i) || i.category == '아우터') i: gapOn(i, r),
  };
  final chilly = items.where((i) => _coldLegs(i, w)).firstOrNull;
  final skirt = items.where((i) => _coldSkirt(i, w)).firstOrNull;
  // 다리가 춥다고 따로 말하는 옷은 얇다고 또 말하지 않는다
  final rest = gaps.keys.where((i) => i != chilly && i != skirt);
  final coldest = (rest.isEmpty ? gaps.keys : rest).reduce(
    (a, b) => gaps[b]! < gaps[a]! ? b : a,
  );
  final hottest = gaps.keys.reduce((a, b) => gaps[b]! > gaps[a]! ? b : a);
  final bare = outer == null && target.outer > 0;
  final shoes = _of(items, '신발');
  final shoesGap = shoes == null ? 0 : gapOn(shoes, r);
  final coldFeet = shoes != null && _coldFeet(shoes, w);
  final thinShell = outer != null && _thinShell(outer, w);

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
      target.outer > 1
          ? '겉옷 없이는 추운 기온이에요'
          : w.isWindy
          ? '${w.windWord}(${w.windText}) — 바람을 막을 얇은 겉옷을 챙기세요'
          : '쌀쌀할 수 있으니 얇은 겉옷을 챙기세요',
    );
  }
  if (chilly != null) {
    cautions.add('${josa(chilly.name, '은', '는')} 이 기온엔 다리가 추울 수 있어요');
  }
  if (skirt != null) {
    cautions.add('${josa(skirt.name, '은', '는')} 다리가 추울 수 있어요. 기모 스타킹을 신으면 좋아요');
  }
  if (gaps[coldest]! < 0 && coldest != chilly && coldest != skirt) {
    if (outer != null && gaps[outer]! >= 0) {
      if (!thinShell) {
        reasons.add('$temp 날씨라 ${josa(outer.name, '으로', '로')} 보온했어요');
      }
      final more = _skirt.hasMatch(coldest.name)
          ? '기모 스타킹을 신으면 좋아요'
          : '안에 한 겹 더 입으세요';
      cautions.add('${josa(coldest.name, '은', '는')} 얇으니 $more');
    } else {
      cautions.add('${josa(coldest.name, '이', '가')} 이 기온엔 얇아요. 겹쳐 입으세요');
    }
  } else if (gaps[hottest]! == 0 &&
      !bare &&
      chilly == null &&
      skirt == null &&
      !thinShell &&
      !coldFeet &&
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
  final top = items.where(_isUpper).firstOrNull;
  if (w.feels < 7 && gaps[outer] == 0 && outer!.warmth == 3 && !thinShell) {
    // 두꺼운 겉옷과 윗옷을 갖췄을 때만
    if (top != null && gaps[top] == 0 && top.warmth == 3 && w.isForecast) {
      reasons.add('${w.dayTemp} — 두꺼운 ${kindOf(outer)}에 ${kindOf(top)}');
    }
  } else if (outer == null &&
      w.feels >= 23 &&
      r.closet.any((i) => i.owned && i.category == '아우터')) {
    reasons.add('더운 날이라 겉옷은 뺐어요');
  }
  if (shoesGap != 0 || coldFeet) {
    cautions.add(
      '${josa(shoes!.name, '은', '는')} 이 기온엔 '
      '${shoesGap < 0 || coldFeet ? '발이 시릴 수 있어요' : '더워요'}',
    );
  }
  if (r.look == '운동' && shoes != null && _notForGym(shoes)) {
    cautions.add('${josa(shoes.name, '은', '는')} 운동하기에 불편할 수 있어요');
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
  // 데님끼리 맞닿으면 색이 비슷할 뿐이라 잘 어울린다고 하지 않는다
  if (pairs.any((p) => _isDenim(p.$1) && _isDenim(p.$2))) return;
  final accents = items.where((i) => !isNeutral(i.swatch)).toList();
  reasons.add(switch (accents.length) {
    0 => '차분한 색끼리라 무난하게 어울려요',
    1 => '${accents.first.name}의 색을 차분한 색이 받쳐 줘요',
    _ => '맞닿는 옷끼리 색이 부딪히지 않아요',
  });
}

void _explainSky(
  List<Item> items,
  DayWeather w,
  List<String> reasons,
  List<String> cautions,
) {
  if (w.isWet) {
    final tough = items.where(_shrugsRain).firstOrNull;
    if (tough != null) {
      reasons.add('젖어도 걱정이 적은 ${josa(kindOf(tough), '을', '를')} 골랐어요');
    }
    final soaked = items.where(_soaks).firstOrNull;
    if (soaked != null) {
      cautions.add('${josa(soaked.name, '은', '는')} 젖기 쉬워요. 다른 신발이 있으면 바꿔 신으세요');
    }
    final slick = items.where(_slippery).firstOrNull;
    cautions.add(
      w.isSnow
          ? slick == null
                ? '눈 소식이 있어요. 미끄럽지 않은 신발이 좋아요'
                : '눈 소식이 있어요. ${josa(slick.name, '은', '는')} 미끄러울 수 있어요'
          : w.code >= 51
          ? '${w.isDrizzle ? '이슬비' : '비'} 소식이 있어요. 우산을 챙기세요'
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
