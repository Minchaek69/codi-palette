// 데이터 모양 — server/db.json의 "items" 한 항목.
// 옷 한 벌: 이름 · 종류 · 색 · 두께 · 분위기 · 사진. 추천(lib/logic/)이 두께와 분위기를 읽는다.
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
    this.warmth = 2,
    this.look = '단정',
    this.owned = true,
    this.link = '',
    this.price = '',
    this.favorite = false,
    this.wearOn = const [],
    this.laundry = '',
    this.wearer = '',
  });

  /// json-server 0.17은 숫자 id, 1.x는 문자 id를 만든다 → 둘 다 받도록 문자열로 보관
  final String id;
  final String name; // 이름 (예: 베이지 니트)
  final String category; // 종류 (itemCategories 중 하나)
  final String code; // 품번/브랜드 (예: KNT-204)
  final String hex; // 색상코드 (#RRGGBB)
  final String note; // 메모 (코디 메모)
  final String image; // 사진: https 주소 또는 data:image/… (없으면 '')
  final int warmth; // 두께 1 얇음 · 2 보통 · 3 두꺼움
  final String look; // 분위기 (itemLooks 중 하나)
  final bool owned; // true = 내 옷장, false = 살까 고민 중인 후보 (위시 항아리)
  final String link; // 상품 페이지 주소 (https만, 없으면 '')
  final String price; // 가격 글자 그대로 (예: 39,000원, 없으면 '')
  final bool favorite; // 최애 — 추천에서 조금 더 먼저 고른다
  final List<String> wearOn; // 이 옷을 입기로 한 날 (YYYY-MM-DD) — 그날 추천에 꼭 넣는다
  final String laundry; // 빨래에 넣은 날 (YYYY-MM-DD, 아니면 '') — 마를 때까지 추천에서 뺀다
  final String
  wearer; // wearers 중 하나. ''이면 이름과 사진으로 정한다 (lib/logic/wearer.dart)

  /// "#RRGGBB" → Color. 형식이 틀리면 회색을 돌려준다(앱을 멈추지 않게).
  Color get swatch {
    final h = hex.replaceAll('#', '').trim();
    final ok = RegExp(r'^[0-9A-Fa-f]{6}$').hasMatch(h);
    return Color(ok ? 0xFF000000 | int.parse(h, radix: 16) : 0xFFCCCCCC);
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
    final warmth = json['warmth'];
    final look = json['look'];
    final link = json['link'];
    final price = json['price'];
    final wearOn = json['wearOn'];
    final laundry = json['laundry'];
    final wearer = json['wearer'];
    return Item(
      id: '$id',
      name: name,
      category: category,
      code: code is String ? code : '',
      hex: hex is String ? hex : '#CCCCCC',
      note: note is String ? note : '',
      image: image is String ? image : '',
      warmth: warmth is num ? warmth.round().clamp(1, 3) : 2,
      look: itemLooks.contains(look) ? look as String : '단정',
      owned: json['owned'] != false,
      link: link is String && link.startsWith('https://') ? link : '',
      price: price is String ? price : '',
      favorite: json['favorite'] == true,
      wearOn: wearOn is List ? [...wearOn.whereType<String>()] : const [],
      laundry: laundry is String ? laundry : '',
      wearer: wearers.contains(wearer) ? wearer as String : '',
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
    'warmth': warmth,
    'look': look,
    'owned': owned,
    'link': link,
    'price': price,
    'favorite': favorite,
    'wearOn': wearOn,
    'laundry': laundry,
    'wearer': wearer,
  };

  /// 불변 객체 — 바꿀 때는 복사본을 만든다 (14주 copyWith)
  Item copyWith({
    String? id,
    String? name,
    String? category,
    String? code,
    String? hex,
    String? note,
    String? image,
    int? warmth,
    String? look,
    bool? owned,
    String? link,
    String? price,
    bool? favorite,
    List<String>? wearOn,
    String? laundry,
    String? wearer,
  }) {
    return Item(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      code: code ?? this.code,
      hex: hex ?? this.hex,
      note: note ?? this.note,
      image: image ?? this.image,
      warmth: warmth ?? this.warmth,
      look: look ?? this.look,
      owned: owned ?? this.owned,
      link: link ?? this.link,
      price: price ?? this.price,
      favorite: favorite ?? this.favorite,
      wearOn: wearOn ?? this.wearOn,
      laundry: laundry ?? this.laundry,
      wearer: wearer ?? this.wearer,
    );
  }
}

/// 종류 목록 (폼의 드롭다운 · 목록 아이콘에서 같이 쓴다)
const itemCategories = ['상의', '하의', '원피스', '아우터', '신발', '포인트'];

/// 두께 이름 — warmth 1 · 2 · 3
const warmthLabels = {1: '얇음', 2: '보통', 3: '두꺼움'};

/// 누구 옷인지
const wearers = ['여성', '남성', '공용'];

/// 분위기 — 일정 종류(planTypes)와 짝을 맞춘다
const itemLooks = ['캐주얼', '단정', '포멀', '운동'];
