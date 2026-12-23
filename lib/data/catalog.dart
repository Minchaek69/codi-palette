// 단품 도감 — 앱에 함께 넣어 둔 실제 옷 사진 스티커(assets/closet/).
// 옷장에 없는 옷을 보여 줄 때 쓴다: 영감의 '없는 옷도 섞기', 쇼핑의 '필요한 옷'. 늘 '아직 없어요'라고 함께 적는다.
// 사진: clothing-dataset (Alexey Grigorev 외, CC0 1.0) github.com/alexeygrigorev/clothing-dataset
import '../logic/wearer.dart';
import '../models/item.dart';
import '../models/my_style.dart';
import '../widgets/color_match.dart';
import 'catalog_items.dart';

/// 도감에서 [wanted]와 가장 닮은 옷 — 종류가 같은 것 중 이름의 옷 종류 · 두께 · 분위기 · 색 순으로 본다.
Item? catalogMatch(Item wanted) {
  final kind = wanted.name.split(' ').last;
  double gap(Item i) =>
      (i.name.endsWith(kind) ? 0 : 200) +
      (i.warmth - wanted.warmth).abs() * 120 +
      (i.look == wanted.look ? 0 : 60) +
      colorDistance(i.swatch, wanted.swatch);
  return catalogItems
      .where((i) => i.category == wanted.category)
      .fold<Item?>(null, (a, b) => a == null || gap(b) < gap(a) ? b : a);
}

/// 내가 입을 만한 도감 옷 — 내 스타일이나 옷장에 맞춰 여성복 · 남성복을 거른다
List<Item> catalogFor(MyStyle taste, Iterable<Item> closet) =>
    wornBy(catalogItems, wearFor(taste, closet));

/// 도감의 옷인지 (서버에 저장된 내 옷이나 후보가 아님)
bool isCatalog(Item i) => i.id.startsWith('catalog-');
