// 공유 — 코디 · 초대 · 옷장을 글 한 덩이로 바꾸고, 받은 글을 다시 읽는다.
// 서버도 계정도 없이 메신저로 주고받는다. 내가 찍은 사진과 메모는 넣지 않고 이름 · 종류 · 색만 담는다.
import 'dart:convert';

import '../models/item.dart';
import '../models/plan.dart';
import 'dress.dart';
import 'wearer.dart';

/// look 오늘 이렇게 입어요 · pick 골라 준 코디 · plan 초대 · closet 옷장
enum ShareKind { look, pick, plan, closet }

class Shared {
  const Shared(
    this.kind, {
    this.title = '',
    required this.day,
    this.time = '',
    this.type = '일상',
    this.city = '',
    this.dress = '',
    this.mood = '',
    this.items = const [],
  });

  final ShareKind kind;
  final String title;
  final DateTime day;
  final String time;
  final String type;
  final String city;
  final String dress;
  final String mood;
  final List<Item> items;
}

// 옮겨 다니는 동안 글자가 깨지지 않게 표시는 영문으로 둔다
const _mark = 'mycloset1:';
const _maxItems = 150, _maxText = 60000;

// 앱에 들어 있는 사진의 이름만 보낸다. 내가 찍은 사진(data:)이나 인터넷 주소는 보내지도 받지도 않는다
final _asset = RegExp(r'^asset:[A-Za-z0-9_-]{1,40}$');
final _hex = RegExp(r'^#[0-9A-Fa-f]{6}$');
final _time = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');

/// 사진이 빠지고 이름과 색으로만 가는 옷이 있는가
bool leavesPhotos(Shared s) =>
    s.items.any((i) => i.image.isNotEmpty && !_asset.hasMatch(i.image));

/// 메신저에 붙여 넣을 글 — 앱이 없어도 읽을 수 있는 말 + 앱이 읽는 한 줄
String encodeShare(Shared s) {
  final data = {
    'k': s.kind.name,
    't': s.title,
    'd': dayKey(s.day),
    if (s.kind == ShareKind.plan) ...{
      'h': s.time,
      'y': s.type,
      'c': s.city,
      'w': s.dress,
      'm': s.mood,
    },
    'i': [
      for (final i in s.items.take(_maxItems))
        [
          i.name,
          itemCategories.indexOf(i.category),
          i.hex,
          _asset.hasMatch(i.image) ? i.image : '',
          i.warmth,
          itemLooks.indexOf(i.look),
          wearers.indexOf(wearerOf(i)),
        ],
    ],
  };
  final names = s.items.map((i) => i.name).join(', ');
  final when = [dayLabel(s.day), if (s.time.isNotEmpty) s.time].join(' ');
  final words = switch (s.kind) {
    ShareKind.look => '${dayLabel(s.day)} 내 코디예요\n$names',
    ShareKind.pick => '${dayLabel(s.day)} 코디를 골라 봤어요\n$names',
    ShareKind.plan => [
      s.title,
      when,
      if (s.mood.isNotEmpty) '옷차림: ${s.mood}',
      if (s.dress.isNotEmpty) '드레스코드: ${s.dress}',
    ].join('\n'),
    ShareKind.closet => '내 옷장이에요. 어울리는 코디를 골라 주세요!',
  };
  return "$words\n\n'내 옷장' 앱 메뉴 > 같이 고르기에서 이 메시지를 열어 보세요.\n"
      '$_mark${base64Url.encode(utf8.encode(jsonEncode(data)))}';
}

/// 받은 글 → 공유. 앱이 만든 글이 아니거나 망가졌으면 null (앱이 멈추지 않게)
Shared? decodeShare(String text) {
  if (text.length > _maxText) return null;
  final code = RegExp('$_mark([A-Za-z0-9_=-]+)').firstMatch(text)?.group(1);
  if (code == null) return null;
  try {
    final json = jsonDecode(
      utf8.decode(base64Url.decode(base64Url.normalize(code))),
    );
    if (json is! Map) return null;
    final kind = ShareKind.values.where((k) => k.name == json['k']).firstOrNull;
    final day = parseDay(json['d']);
    if (kind == null || day == null) return null;
    final list = json['i'];
    final items = [
      if (list is List)
        for (final (n, raw) in list.take(_maxItems).indexed) ?_item(raw, n),
    ];
    final title = _short(json['t'], 40);
    if (kind == ShareKind.plan ? title.isEmpty : items.isEmpty) return null;
    final time = json['h'], type = json['y'], dress = json['w'];
    final mood = json['m'];
    return Shared(
      kind,
      title: title,
      day: day,
      time: time is String && _time.hasMatch(time) ? time : '',
      type: planTypes.containsKey(type) ? type as String : '일상',
      city: _short(json['c'], 20),
      dress: dressCodes.containsKey(dress) ? dress as String : '',
      mood: planMoods.containsKey(mood) ? mood as String : '',
      items: items,
    );
  } on FormatException {
    return null;
  }
}

String _short(Object? v, int max) {
  final s = v is String ? v.trim() : '';
  return s.length > max ? s.substring(0, max) : s;
}

Item? _item(Object? raw, int n) {
  if (raw is! List || raw.length < 7) return null;
  final [name, category, hex, image, warmth, look, wearer, ...] = raw;
  final title = _short(name, 40);
  if (title.isEmpty ||
      category is! int ||
      category < 0 ||
      category >= itemCategories.length) {
    return null;
  }
  return Item(
    id: 'shared-$n',
    name: title,
    category: itemCategories[category],
    hex: hex is String && _hex.hasMatch(hex) ? hex : '#CCCCCC',
    image: image is String && _asset.hasMatch(image) ? image : '',
    warmth: warmth is int ? warmth.clamp(1, 3) : 2,
    look: look is int && look >= 0 && look < itemLooks.length
        ? itemLooks[look]
        : '단정',
    wearer: wearer is int && wearer >= 0 && wearer < wearers.length
        ? wearers[wearer]
        : '',
  );
}

/// 골라 준 옷 → 내 옷장의 옷. 이름과 종류로 찾고, 사라진 옷은 뺀다
List<Item> mineOf(List<Item> picked, List<Item> closet) => [
  for (final p in picked)
    ?closet
        .where((i) => i.owned && i.name == p.name && i.category == p.category)
        .firstOrNull,
];
