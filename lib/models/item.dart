// 데이터 모양 — server/db.json의 "items" 한 항목.
// 옷 아이템 하나: 아이템명 · 종류 · 품번 · 색상코드(hex) · 메모.
// 내 앱으로 바꾼 곳: 템플릿의 Place(장소) → Item(옷 아이템)로, 코디 색 중심으로 필드를 바꿨다.
import 'dart:ui' show Color;

class Item {
  const Item({
    required this.id,
    required this.name,
    required this.category,
    this.code = '',
    this.hex = '#CCCCCC',
    this.note = '',
    this.image = '',
  });

  /// json-server 0.17은 숫자 id, 1.x는 문자 id를 만든다 → 둘 다 받도록 문자열로 보관
  final String id;
  final String name; // 아이템명 (예: 베이지 니트)
  final String category; // 종류 (상의 · 하의 · 아우터 · 신발 · 포인트)
  final String code; // 품번/브랜드 (예: KNT-204)
  final String hex; // 색상코드 (#RRGGBB)
  final String note; // 메모 (코디 메모)
  final String image; // 사진: https 주소 또는 data:image/… (없으면 '')

  /// "#RRGGBB" → Color. 형식이 틀리면 회색을 돌려준다(앱을 멈추지 않게).
  Color get swatch {
    final h = hex.replaceAll('#', '').trim();
    if (h.length != 6) return const Color(0xFFCCCCCC);
    final v = int.tryParse(h, radix: 16);
    if (v == null) return const Color(0xFFCCCCCC);
    return Color(0xFF000000 | v);
  }

  /// 서버 JSON(Map) → Item. 형식이 틀린 항목은 null을 돌려준다.
  static Item? fromJson(Object? json) {
    // 1) Map이 아니거나 꼭 필요한 칸(id · name · category)이 없으면 버린다
    if (json is! Map) return null;
    final id = json['id'];
    final name = json['name'];
    final category = json['category'];
    if (id == null || name is! String || category is! String) return null;

    // 2) 있어도 되고 없어도 되는 칸은 기본값을 쓴다
    final code = json['code'];
    final hex = json['hex'];
    final note = json['note'];
    final image = json['image'];
    return Item(
      id: '$id',
      name: name,
      category: category,
      code: code is String ? code : '',
      hex: hex is String ? hex : '#CCCCCC',
      note: note is String ? note : '',
      image: image is String ? image : '',
    );
  }

  /// 서버로 보낼 JSON (id는 json-server가 정하므로 넣지 않는다)
  Map<String, Object?> toJson() => {
    'name': name,
    'category': category,
    'code': code,
    'hex': hex,
    'note': note,
    'image': image,
  };

  /// 불변 객체 — 바꿀 때는 복사본을 만든다 (14주 copyWith)
  Item copyWith({
    String? name,
    String? category,
    String? code,
    String? hex,
    String? note,
    String? image,
  }) {
    return Item(
      id: id,
      name: name ?? this.name,
      category: category ?? this.category,
      code: code ?? this.code,
      hex: hex ?? this.hex,
      note: note ?? this.note,
      image: image ?? this.image,
    );
  }
}

/// 종류 목록 (폼의 드롭다운 · 목록 아이콘에서 같이 쓴다)
const itemCategories = ['상의', '하의', '아우터', '신발', '포인트'];
