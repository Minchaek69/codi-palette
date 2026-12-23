// 별로라고 한 코디 — 다시 권하지 않을 조합인지, 얼마나 비슷한지 잰다.
import '../models/item.dart';
import '../models/my_style.dart';
import 'color_kin.dart';

const _clothes = {'아우터', '상의', '하의', '원피스'};
const _nearColor = 0.06; // 이보다 가까우면 같은 색 옷으로 본다

/// 추천에서 아예 빼는 값
const blocked = 1 << 16;

/// 옷 하나가 싫다고 한 코디마다 얼마나 겹치나: 2 = 그 옷, 1 = 같은 종류의 거의 같은 색, 0 = 다르다
List<int> dislikeHits(Item i, List<DislikedLook> looks) => [
  for (final l in looks)
    switch (l.pieces.where((p) => p.category == i.category).firstOrNull) {
      null => 0,
      final p when p.id == i.id => 2,
      final p
          when colorGap(
                Item(id: '', name: '', category: '', hex: p.hex).swatch,
                i.swatch,
              ) <
              _nearColor =>
        1,
      _ => 0,
    },
];

/// 한 벌의 감점. [hits]는 입은 옷마다의 [dislikeHits]와 옷인지(신발 · 포인트가 아닌지).
///   위아래가 똑같거나 세 가지 넘게 겹치면 [blocked] — 다시 나오지 않는다.
///   두 가지가 겹치거나 색 구성이 같으면 뒤로 미룬다
int dislikeCost(
  List<DislikedLook> looks,
  List<({String category, List<int> hits})?> worn,
) {
  var cost = 0;
  for (var n = 0; n < looks.length; n++) {
    var same = 0, near = 0, body = 0;
    for (final w in worn) {
      if (w == null) continue;
      final hit = w.hits[n];
      if (hit == 0) continue;
      if (hit == 2) {
        same++;
        if (w.category == '원피스') body += 2;
        if (w.category == '상의' || w.category == '하의') body++;
      }
      if (_clothes.contains(w.category)) near++;
    }
    if (body >= 2 || same >= 3) return blocked;
    if (same == 2) cost += 14;
    if (near >= looks[n].clothes && near > 1) cost += 14;
  }
  return cost > 42 ? 42 : cost;
}

/// 싫다고 한 코디로 적어 둔다 (포인트는 빼고)
DislikedLook dislikedLookOf(Iterable<Item> items) => DislikedLook([
  for (final i in items)
    if (_clothes.contains(i.category) || i.category == '신발')
      (category: i.category, id: i.id, hex: i.hex),
]);
