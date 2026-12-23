// 옷차림 규칙 — 한 벌이 함께 어울리는지 본다. 스타일리스트들이 공통으로 권하는 네 가지를 점수로 옮겼다.
//   ① 튀는 색은 하나, 나머지는 한 색 계열로 조용하게  ② 한 벌에 색은 셋까지 (검정 · 흰색 · 회색은 빼고 센다)
//   ③ 갖춘 정도가 비슷한 옷끼리 (구두에 트레이닝 바지는 피한다)  ④ 넓은 바지에는 짧거나 붙는 윗옷
import 'dart:math' as math;

import 'package:flutter/painting.dart' show HSVColor;

import '../models/item.dart';

/// 옷 한 벌에서 규칙에 쓰는 성질만 뽑은 것
class Styling {
  Styling(Item i)
    : vivid = _vividOf(i),
      family = _familyOf(i),
      dressy = _dressyOf(i),
      plain = _plainOf(i),
      wide = i.category == '하의' && _wide.hasMatch(i.name),
      loose = i.category == '상의' && _loose.hasMatch(i.name),
      neat = i.category == '상의' && _neat.hasMatch(i.name),
      mini = i.category != '신발' && i.name.contains('미니'),
      skirt = i.category == '원피스' || i.name.contains('치마'),
      boots = i.category == '신발' && _boots.hasMatch(i.name),
      hood = i.category == '상의' && i.name.contains('후드'),
      jogger = i.category == '하의' && RegExp('조거|트랙|스웨트').hasMatch(i.name),
      denim = _isDenim(i),
      biker = i.category == '아우터' && i.name.contains('라이더'),
      pinafore = i.category == '원피스' && _pinafore.hasMatch(i.name),
      cardigan = i.category == '상의' && i.name.contains('가디건'),
      striped = i.category == '신발' && i.name.contains('라인'),
      runner = i.category == '신발' && _runner.hasMatch(i.name);

  final bool vivid; // 멀리서도 먼저 보이는 색
  final int family; // 색 계열 하나를 비트 하나로. 검정 · 흰색 · 회색은 0
  final bool plain; // 검정이나 흰색에 가까워 바탕이 되는 옷
  final int dressy; // 0 운동복 · 1 편한 옷 · 2 단정한 옷 · 3 갖춘 옷
  final bool wide,
      loose,
      neat,
      mini,
      skirt,
      boots,
      runner,
      striped,
      cardigan,
      biker,
      pinafore,
      hood,
      jogger,
      denim;
}

final _pinafore = RegExp('멜빵|뷔스티에|점퍼스커트|오버올');
final _straps = RegExp('끈|슬립|캐미솔');
final _bulky = RegExp('가디건|집업|후드|맨투맨|벌룬|케이블|크롭|데님|래글런|루즈|민소매|트랙');

/// 안에 윗옷을 받쳐 입어야 하는 원피스 — 멜빵은 늘, 끈은 덥지 않은 날([high] 24도 아래)에
bool needsInner(Item i, double high) =>
    i.category == '원피스' &&
    (_pinafore.hasMatch(i.name) || _straps.hasMatch(i.name) && high < 24);

/// 원피스 안에 받쳐 입기 좋은 얇고 몸에 맞는 윗옷
bool isInner(Item i) => i.category == '상의' && !_bulky.hasMatch(i.name);

final _wide = RegExp('와이드|배기|플레어|부츠컷');
final _loose = RegExp('오버핏|루즈|벌룬|케이블 폴라|후드');
final _neat = RegExp('크롭|골지|슬림|브이넥|셔츠|민소매');
final _boots = RegExp('부츠|워커');
final _runner = RegExp('러닝화|러너|메쉬');

const _earth = 1, _blue = 2, _red = 4, _yellow = 8, _green = 16, _purple = 32;

double _chroma(Item i) {
  final c = i.swatch;
  return math.max(c.r, math.max(c.g, c.b)) - math.min(c.r, math.min(c.g, c.b));
}

bool _isDenim(Item i) => RegExp('데님|[연중진흑]청').hasMatch(i.name);

bool _vividOf(Item i) => !_isDenim(i) && _chroma(i) > 0.45;

int _familyOf(Item i) {
  final hsv = HSVColor.fromColor(i.swatch), chroma = _chroma(i);
  // 아주 어두운 남색 · 갈색은 검정처럼, 크림색은 흰색처럼 바탕이 된다
  if (hsv.value < 0.22 || chroma < 0.07) return 0;
  if (hsv.value > 0.85 && chroma < 0.13) return 0;
  if (_isDenim(i)) return _blue;
  final h = hsv.hue;
  if (h >= 12 && h < 65) return chroma > 0.62 ? _yellow : _earth;
  if (h < 12 || h >= 325) return _red;
  if (h < 175) return _green;
  return h < 255 ? _blue : _purple;
}

/// 검정 · 아주 짙은 색이거나 흰색. 중간 회색과 카키는 튀는 색 옆에서 탁해 보인다
bool _plainOf(Item i) {
  final v = HSVColor.fromColor(i.swatch).value;
  return _familyOf(i) == 0 && (v < 0.22 || v > 0.84);
}

int _dressyOf(Item i) {
  bool has(String words) => RegExp(words).hasMatch(i.name);
  switch (i.category) {
    case '신발':
      if (has('러닝화|러너|메쉬|퍼 슬리퍼')) return 0;
      if (has('힐|펌프스|메리제인')) return 3;
      return has('스니커즈|하이탑|캔버스|운동화|하이킹|양털|슬리퍼|샌들') ? 1 : 2;
    case '아우터':
      return has('패딩|바람막이|후드|플리스|항공|봄버|블루종|점퍼|데님|조끼|라이더|가죽') ? 1 : 2;
    case '상의':
      if (has('트랙|운동|스포츠|후드')) return 0;
      return has('셔츠|블라우스|새틴') && !has('티셔츠|플란넬|데님') ? 2 : 1;
    case '하의':
      if (has('조거|트랙|스웨트|트레이닝')) return 0;
      return has('슬랙스|플리츠|체크 치마|레더|블랙 미니') ? 2 : 1;
    case '원피스':
      return has('멜빵|데님') ? 1 : 2;
  }
  return -1; // 가방 · 모자는 따지지 않는다
}

/// 한 벌의 감점 (0이면 규칙에 모두 맞는다). 몸통이 원피스면 [bottom]이 없다
int stylingCost(
  Styling top,
  Styling? bottom,
  Styling? outer,
  Styling? shoes, {
  bool gym = false,
}) {
  if (gym) return 0; // 운동하는 날은 편한 것이 먼저다
  var families = 0, vivid = 0, low = 3, high = 0, cost = 0;
  for (final p in [top, bottom, outer, shoes]) {
    if (p == null) continue;
    families |= p.family;
    if (p.vivid) vivid++;
    if (p.dressy < 0) continue;
    low = math.min(low, p.dressy);
    high = math.max(high, p.dressy);
  }
  final colors = _count(families);
  // ① 튀는 색이 있으면 그 색 + 바탕 한 계열까지  ② 없으면 세 계열까지
  cost += math.max(0, colors - (vivid > 0 ? 2 : 3)) * 16;
  if (vivid == 0 && colors == 3) cost += 4;
  if (vivid > 1 && colors > 1) cost += 12;
  // 튀는 윗옷은 검정 · 회색 · 남색 겉옷이 받쳐 줄 때 가장 또렷하다. 베이지는 함께 들떠 보인다
  if (top.vivid) {
    if (outer != null && !outer.vivid && outer.family == _earth) cost += 9;
  }
  // 튀는 옷 하나에 나머지 위아래는 검정이나 흰색으로 — 한 덩어리로 보여야 그 색이 산다
  if (vivid > 0) {
    for (final p in [top, bottom]) {
      if (p == null || p.vivid || p.plain) continue;
      // 카키 · 베이지 · 초록은 튀는 색과 다투고, 회색 · 데님은 조금 흐릴 뿐이다
      cost += p.family & (_earth | _green | _yellow) != 0 ? 12 : 4;
    }
  }
  // 가디건은 그 자체가 걸치는 옷이라, 겉옷 안에 또 입으면 앞섶이 겹쳐 둔해 보인다
  if (vivid > 0 && top.cardigan && outer != null) cost += 7;
  // 튀는 옷이 있으면 신발은 검정 · 흰색 · 짙은 갈색으로 눌러 준다
  if (vivid > 0 && shoes != null && !shoes.vivid && shoes.family != 0) {
    cost += 7;
  }
  // ③ 갖춘 정도
  cost += const [0, 0, 7, 20][math.max(0, high - low)];
  // ④ 폭의 균형
  if (bottom != null && bottom.wide) {
    if (top.loose) cost += 6;
    if (top.neat) cost -= 3;
  }
  // 색이 있는 윗옷과 아래옷이 서로 다른 계열이면(세이지 + 카키) 데님이 아닌 한 탁하게 섞인다
  if (vivid == 0 && bottom != null && !bottom.denim && !top.denim) {
    if (top.family != 0 && bottom.family != 0 && top.family != bottom.family) {
      cost += 10;
    }
  }
  // 조거 팬츠에 라이더 자켓, 후드티에 치마나 라이더 자켓은 분위기가 따로 논다
  if ((bottom?.jogger ?? false) && (outer?.biker ?? false)) cost += 10;
  if (top.hood && (bottom?.skirt ?? false)) cost += 8;
  if (top.hood && top.family != 0 && (outer?.biker ?? false)) cost += 6;
  // 러닝화는 운동복에. 색 줄이 있는 운동화는 치마와 어긋난다
  if (shoes != null) {
    if (shoes.runner && !(bottom?.jogger ?? false)) cost += 8;
    if (vivid == 0 && shoes.striped && (bottom?.skirt ?? top.skirt)) cost += 6;
  }
  // 귀여운 멜빵 치마에 거친 라이더 자켓은 분위기가 다툰다
  if (top.pinafore && (outer?.biker ?? false)) cost += 14;
  // 신발에 다른 색 줄이 있으면 튀는 색이 둘로 보인다
  if (vivid > 0 && (shoes?.striped ?? false)) cost += 14;
  // 짧은 치마는 부츠로 무게를 잡고, 치마에 러닝화는 피한다
  if (shoes != null) {
    if ((top.mini || (bottom?.mini ?? false)) && shoes.boots) cost -= 3;
    if ((top.skirt || (bottom?.skirt ?? false)) && shoes.runner) cost += 10;
  }
  // 튀는 색을 잘 받쳐 준 조합은 조금 앞세운다
  return math.max(vivid > 0 ? -6 : 0, cost);
}

int _count(int bits) {
  var n = 0;
  for (var b = bits; b != 0; b &= b - 1) {
    n++;
  }
  return n;
}

/// 옷 목록의 감점 — 테스트와 설명에서 쓴다
int stylingCostOf(List<Item> items, {bool gym = false}) {
  Styling? of(String c) {
    final i = items.where((i) => i.category == c).firstOrNull;
    return i == null ? null : Styling(i);
  }

  final top = of('원피스') ?? of('상의') ?? of('하의');
  if (top == null) return 0;
  return stylingCost(top, of('하의'), of('아우터'), of('신발'), gym: gym);
}

/// 튀는 색이 하나이고 나머지가 조용하면 그 옷
Item? accentOf(List<Item> items) {
  final loud = items.where((i) => Styling(i).vivid).toList();
  return loud.length == 1 && stylingCostOf(items) < 16 ? loud.single : null;
}
