// 드레스코드 — 색과 옷 이름으로 맞는 옷을 가린다. 일정에 적어 두면 그날 추천이 그 안에서 고른다.
import 'package:flutter/painting.dart' show HSVColor;

import '../models/item.dart';
import 'wearer.dart';

/// 고를 수 있는 드레스코드와 한 줄 설명
const dressCodes = {
  '블랙 & 화이트': '검정과 흰색만',
  '올 블랙': '위아래 모두 검정',
  '레드 포인트': '빨강 하나만 더하기',
  '데님': '청바지나 청재킷',
  '니트': '포근한 니트 하나',
};

HSVColor _hsv(Item i) => HSVColor.fromColor(i.swatch);
bool _black(Item i) => _hsv(i).value < 0.24;
bool _white(Item i) => _hsv(i).value > 0.84 && _hsv(i).saturation < 0.13;
bool _red(Item i) {
  final c = _hsv(i);
  // 푸른 기가 도는 체리핑크(349°)는 빨강이 아니다. 버건디처럼 어두운 빨강은 넣는다
  return (c.hue >= 351 || c.hue <= 12) && c.saturation > 0.5 && c.value > 0.22;
}

final _denim = RegExp('데님|청바지|청재킷|진청|연청');
final _knit = RegExp('니트|가디건|스웨터');

/// 하나만 맞으면 되는 드레스코드 (빨강 하나, 데님 하나, 니트 하나)
bool _needsOne(String code) => const {'레드 포인트', '데님', '니트'}.contains(code);

bool fitsDress(Item i, String code) => switch (code) {
  '블랙 & 화이트' => _black(i) || _white(i),
  '올 블랙' => _black(i),
  '레드 포인트' => _red(i),
  '데님' => _denim.hasMatch(i.name),
  '니트' => _knit.hasMatch(i.name),
  _ => true,
};

/// 한 벌이 드레스코드에 맞는가
bool outfitFitsDress(List<Item> items, String code) =>
    !dressCodes.containsKey(code) ||
    (_needsOne(code)
        ? items.any((i) => fitsDress(i, code))
        : items.every((i) => fitsDress(i, code)));

/// 추천에 쓸 옷 — 종류마다 맞는 옷만 남긴다. 맞는 옷이 없는 종류는 비우지 않고 그대로 둔다.
/// '하나만' 맞으면 되는 드레스코드는 맞는 옷이 있는 첫 종류만 좁힌다.
/// [wear]: 입을 사람이 못 입는 옷은 맞는 옷으로 세지 않는다 (남성인데 여성 빨간 자켓만 남기지 않게)
List<Item> dressCloset(List<Item> closet, String code, {String wear = ''}) {
  if (!dressCodes.containsKey(code)) return closet;
  final kinds = {
    for (final i in wornBy(closet, wear))
      if (i.owned && fitsDress(i, code)) i.category,
  };
  final order = code == '레드 포인트'
      ? const ['포인트', '상의', '신발', '아우터', '하의', '원피스']
      : const ['상의', '하의', '아우터', '원피스', '신발', '포인트'];
  final narrow = _needsOne(code)
      ? {?order.where(kinds.contains).firstOrNull}
      : kinds;
  // 상의나 하의로 맞추는 날에 원피스를 고르면 그 옷이 빠진다 → 맞지 않는 원피스는 뺀다
  final noDress =
      _needsOne(code) && (narrow.contains('상의') || narrow.contains('하의'));
  return [
    for (final i in closet)
      if (fitsDress(i, code) ||
          !narrow.contains(i.category) && !(noDress && i.category == '원피스'))
        i,
  ];
}
