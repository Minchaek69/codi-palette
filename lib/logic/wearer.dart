// 여성복 · 남성복 · 공용 — 한 벌 안에서 섞이지 않게 추천 전에 옷을 거른다.
// 고른 것이 없으면 사람을 짐작하지 않고, 옷장에 이미 있는 옷이 어느 쪽인지만 본다.
import '../models/item.dart';
import '../models/my_style.dart';

/// 이름만으로 여성복인 것 (가방은 이름이 겹쳐 따로 적는다)
final _women = RegExp(
  '치마|원피스|플랫|힐|펌프스|메리제인|뮬|블라우스|크롭|퍼프|러플|프릴|롱부츠|부츠컷|플레어|벌룬|퍼 슬리퍼|홀스빗|호보백|미니백|숄더백',
);
final _men = RegExp('넥타이|하프집업|긴팔 카라티|보트슈즈|윙팁');

// 이름에 드러나지 않는 도감 옷은 사진을 보고 정했다
const _womenPhotos = {
  'bz007', 'bz017', 'bz026', 'bz056', 'ow159', 'ow169', // 겉옷
  'ls347', 'ls429', 'ls477', 'ls562', 'sr165', 'sr200', 'tp031', 'ts045', // 상의
  'pt102', 'so012', 'so040', 'so064', 'so103', 'so132', // 하의
  'bt033', 'bt079', 'bt138', 'lf063', 'sd015', 'sd072', 'sn130', 'sn149', // 신발
  'bg076', 'bg096', 'bg115', 'bg119', 'bg129', // 가방
};
const _menPhotos = {
  'bz049', 'ow210', 'po041', 'po070', 'sr340', 'so242', 'lf047', //
};

/// 이 옷은 누구 옷인가 — 직접 고른 값이 먼저, 없으면 이름과 사진으로 정한다
String wearerOf(Item i) {
  if (wearers.contains(i.wearer)) return i.wearer;
  final photo = i.image.startsWith('asset:') ? i.image.substring(6) : '';
  if (i.category == '원피스' ||
      _womenPhotos.contains(photo) ||
      _women.hasMatch(i.name)) {
    return '여성';
  }
  if (_menPhotos.contains(photo) || _men.hasMatch(i.name)) return '남성';
  return '공용';
}

/// 추천이 따를 쪽: 내 스타일에서 고른 것 → 없으면 [closet]에 더 많은 쪽 → 모르면 ''
String wearFor(MyStyle taste, Iterable<Item> closet) {
  if (taste.wear == allWear) return '';
  if (taste.wear.isNotEmpty) return taste.wear;
  var women = 0, men = 0;
  for (final i in closet) {
    if (!i.owned) continue;
    switch (wearerOf(i)) {
      case '여성':
        women++;
      case '남성':
        men++;
    }
  }
  return women == men
      ? ''
      : women > men
      ? '여성'
      : '남성';
}

/// [wear]가 입을 옷과 공용만. ''이면 그대로
List<Item> wornBy(Iterable<Item> items, String wear) => [
  for (final i in items)
    if (wear.isEmpty || wearerOf(i) == wear || wearerOf(i) == '공용') i,
];
