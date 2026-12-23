// 코디 일기 한 장 — server/db.json의 "diary" 한 항목. 하루에 한 장만 둔다.
// 스티커 자리는 쪽 크기에 대한 비율로 적어, 폰에서 붙인 자리가 넓은 창에서도 그대로다.
import 'dart:math' as math;
import 'dart:ui' show Offset, Rect;

import 'item.dart';
import 'plan.dart';
import 'weather.dart';

/// 쪽의 세로 ÷ 가로
const diaryRatio = 1.5;

/// 자리 지도에서 내 사진을 가리키는 이름 (옷은 옷의 id)
const figureKey = 'figure';

/// 고를 수 있는 종이 (색은 lib/widgets/diary_page.dart의 diaryPapers)
const diaryPaperNames = ['mist', 'lilac', 'sage', 'butter', 'warm', 'night'];

double? _num(Object? v) => v is num && v.isFinite ? v.toDouble() : null;
String _str(Object? v) => v is String ? v : '';

/// 스티커 하나의 자리
class DiaryPlace {
  const DiaryPlace(this.x, this.y, this.scale, {this.rotation = 0, this.z = 0});

  final double x; // 가운데 (쪽 너비의 0..1)
  final double y; // 가운데 (쪽 높이의 0..1)
  final double scale; // 긴 변 ÷ 쪽 너비
  final double rotation; // 도(°)
  final int z; // 클수록 위에 붙는다

  static DiaryPlace? fromJson(Object? json) {
    if (json is! Map) return null;
    final x = _num(json['x']), y = _num(json['y']), s = _num(json['scale']);
    if (x == null || y == null || s == null || s <= 0) return null;
    return DiaryPlace(
      x.clamp(0, 1),
      y.clamp(0, 1),
      s.clamp(0.08, diaryRatio),
      rotation: _num(json['rotation']) ?? 0,
      z: _num(json['z'])?.round() ?? 0,
    );
  }

  static double _round(double v) => (v * 10000).round() / 10000;

  Map<String, Object?> toJson() => {
    'x': _round(x),
    'y': _round(y),
    'scale': _round(scale),
    'rotation': _round(rotation),
    'z': z,
  };

  DiaryPlace copyWith({
    double? x,
    double? y,
    double? scale,
    double? rotation,
    int? z,
  }) => DiaryPlace(
    x ?? this.x,
    y ?? this.y,
    scale ?? this.scale,
    rotation: rotation ?? this.rotation,
    z: z ?? this.z,
  );

  /// 스티커가 차지하는 (너비, 높이) — 쪽 너비를 1로 본 크기. [ratio]는 그림의 가로 ÷ 세로
  (double, double) sizeOf(double ratio) =>
      ratio > 1 ? (scale, scale / ratio) : (scale * ratio, scale);

  /// 기울인 모습이 차지하는 (너비, 높이) — 쪽 너비를 1로 본 크기
  (double, double) boundsOf(double ratio) {
    final (w, h) = sizeOf(ratio);
    return _turned(w, h, rotation);
  }

  /// 종이 밖으로 나가지 않게 — 기울인 모습이 종이보다 크면 줄이고, 가운데를 안쪽으로 민다
  DiaryPlace inside(double ratio) {
    var (w, h) = boundsOf(ratio);
    final fit = math.min(1.0, math.min(1 / w, diaryRatio / h));
    (w, h) = (w * fit, h * fit);
    double keep(double v, double half) =>
        half >= 0.5 ? 0.5 : v.clamp(half, 1 - half);
    return copyWith(
      x: keep(x, w / 2),
      y: keep(y, h / diaryRatio / 2),
      scale: scale * fit,
    );
  }

  /// 이 스티커가 [box](쪽 너비를 1로 본 좌표)를 가리는지. 기울인 네모끼리 겹치는지 두 방향에서 본다.
  /// [trim]은 그림 둘레의 빈 곳만큼 줄여 보는 비율
  bool covers(Rect box, double ratio, {double trim = 1}) {
    final (fw, fh) = sizeOf(ratio);
    final (w, h) = (fw * trim, fh * trim);
    final at = Offset(x, y * diaryRatio);
    final (tw, th) = _turned(w, h, rotation);
    if (!Rect.fromCenter(center: at, width: tw, height: th).overlaps(box)) {
      return false;
    }
    // 스티커를 똑바로 세운 쪽에서 보면 글 상자가 반대로 기운다
    final d = box.center - at, a = -rotation * math.pi / 180;
    final (bw, bh) = _turned(box.width, box.height, rotation);
    return Rect.fromCenter(
      center: Offset(
        d.dx * math.cos(a) - d.dy * math.sin(a),
        d.dx * math.sin(a) + d.dy * math.cos(a),
      ),
      width: bw,
      height: bh,
    ).overlaps(Rect.fromCenter(center: Offset.zero, width: w, height: h));
  }

  /// 네모를 [deg]도 돌렸을 때 그것을 감싸는 네모의 (너비, 높이)
  static (double, double) _turned(double w, double h, double deg) {
    final a = deg * math.pi / 180;
    final (c, s) = (math.cos(a).abs(), math.sin(a).abs());
    return (w * c + h * s, w * s + h * c);
  }
}

/// 그날 입은 옷 — 옷장에서 지워도 지난 일기가 비지 않게 이름 · 색 · 작은 그림을 함께 적어 둔다
class DiaryCloth {
  const DiaryCloth({
    required this.id,
    required this.name,
    required this.category,
    this.hex = '#CCCCCC',
    this.image = '',
  });

  DiaryCloth.of(Item i)
    : this(
        id: i.id,
        name: i.name,
        category: i.category,
        hex: i.hex,
        image: i.image,
      );

  final String id;
  final String name;
  final String category;
  final String hex;
  final String image;

  Item get item =>
      Item(id: id, name: name, category: category, hex: hex, image: image);

  DiaryCloth withImage(String image) => DiaryCloth(
    id: id,
    name: name,
    category: category,
    hex: hex,
    image: image,
  );

  static DiaryCloth? fromJson(Object? json) {
    final i = Item.fromJson(json);
    return i == null ? null : DiaryCloth.of(i);
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'hex': hex,
    'image': image,
  };
}

/// 그날의 날씨 — 진짜 예보가 있던 날만 적는다
class DiaryWeather {
  const DiaryWeather({
    required this.code,
    required this.high,
    required this.low,
    this.city = '',
  });

  /// 평년 기온처럼 어림한 값이면 null
  static DiaryWeather? of(DayWeather w, String city) => w.isForecast
      ? DiaryWeather(code: w.code, high: w.high, low: w.low, city: city)
      : null;

  final int code;
  final double high;
  final double low;
  final String city;

  DayWeather on(DateTime date) =>
      DayWeather(date: date, code: code, high: high, low: low);

  static DiaryWeather? fromJson(Object? json) {
    if (json is! Map) return null;
    final code = _num(json['code']);
    final high = _num(json['high']), low = _num(json['low']);
    if (code == null || high == null || low == null) return null;
    return DiaryWeather(
      code: code.round(),
      high: high,
      low: low,
      city: _str(json['city']),
    );
  }

  Map<String, Object?> toJson() => {
    'code': code,
    'high': high,
    'low': low,
    'city': city,
  };
}

class DiaryEntry {
  const DiaryEntry({
    required this.id,
    required this.date,
    this.photo = '',
    this.photoRatio = 0.42,
    this.title = '',
    this.text = '',
    this.plan = '',
    this.weather,
    this.clothes = const [],
    this.paper = 'mist',
    this.layout = 0,
    this.places = const {},
    this.slot = false,
  });

  final String id;
  final DateTime date;
  final String photo; // 오린 스티커 또는 사진 (data:image/…, 없으면 '')
  final double photoRatio; // 사진의 가로 ÷ 세로
  final String title; // 한 줄 제목 · 기분
  final String text;
  final String plan; // 그날 일정의 제목
  final DiaryWeather? weather;
  final List<DiaryCloth> clothes;
  final String paper; // diaryPaperNames 중 하나
  final int layout; // 몇 번째 자동 배치인지
  final Map<String, DiaryPlace> places; // 손으로 옮긴 자리 (비어 있으면 자동)
  final bool slot; // 아직 사진이 없지만 들어올 자리를 비워 둔다 (꾸미는 동안만, 저장하지 않는다)

  /// 사진이나 사진 자리가 있는지
  bool get hasFigure => photo.isNotEmpty || slot;

  /// 입은 옷의 id
  List<String> get outfit => [for (final c in clothes) c.id];

  bool get isBlank =>
      photo.isEmpty &&
      title.trim().isEmpty &&
      text.trim().isEmpty &&
      clothes.isEmpty;

  /// 형식이 틀린 항목은 null, 틀린 칸은 기본값 (앱이 멈추지 않게)
  static DiaryEntry? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final date = parseDay(json['date']);
    if (id == null || date == null) return null;
    final photo = json['photo'], clothes = json['clothes'];
    final places = json['places'], paper = json['paper'];
    final seen = <String>{};
    return DiaryEntry(
      id: '$id',
      date: date,
      photo: photo is String && photo.startsWith('data:image/') ? photo : '',
      photoRatio: (_num(json['photoRatio']) ?? 0.42).clamp(0.1, 6),
      title: _str(json['title']),
      text: _str(json['text']),
      plan: _str(json['plan']),
      weather: DiaryWeather.fromJson(json['weather']),
      clothes: [
        if (clothes is List)
          for (final c in clothes.map(DiaryCloth.fromJson).nonNulls)
            if (seen.add(c.id)) c,
      ],
      paper: diaryPaperNames.contains(paper) ? paper as String : 'mist',
      layout: (_num(json['layout'])?.round() ?? 0).clamp(0, 1000),
      places: {
        if (places is Map)
          for (final e in places.entries)
            '${e.key}': ?DiaryPlace.fromJson(e.value),
      },
    );
  }

  /// 서버로 보낼 JSON (id는 Repository가 정한다)
  Map<String, Object?> toJson() => {
    'date': dayKey(date),
    'photo': photo,
    'photoRatio': photoRatio,
    'title': title,
    'text': text,
    'plan': plan,
    'weather': weather?.toJson(),
    'clothes': [for (final c in clothes) c.toJson()],
    'paper': paper,
    'layout': layout,
    'places': {for (final e in places.entries) e.key: e.value.toJson()},
  };

  DiaryEntry copyWith({
    String? id,
    DateTime? date,
    String? photo,
    double? photoRatio,
    String? title,
    String? text,
    String? plan,
    DiaryWeather? Function()? weather, // null로도 바꿀 수 있게 함수로 받는다
    List<DiaryCloth>? clothes,
    String? paper,
    int? layout,
    Map<String, DiaryPlace>? places,
    bool? slot,
  }) => DiaryEntry(
    id: id ?? this.id,
    date: date ?? this.date,
    photo: photo ?? this.photo,
    photoRatio: photoRatio ?? this.photoRatio,
    title: title ?? this.title,
    text: text ?? this.text,
    plan: plan ?? this.plan,
    weather: weather == null ? this.weather : weather(),
    clothes: clothes ?? this.clothes,
    paper: paper ?? this.paper,
    layout: layout ?? this.layout,
    places: places ?? this.places,
    slot: slot ?? this.slot,
  );

  /// 스티커의 가로 ÷ 세로 (옷은 정사각형 칸에 넣는다)
  double ratioOf(String key) => key == figureKey ? photoRatio : 1;

  /// 지금 붙어 있는 스티커의 자리 — 손으로 옮긴 것이 자동 배치보다 먼저
  Map<String, DiaryPlace> get allPlaces {
    final auto = layoutOf(this);
    return {
      if (hasFigure) figureKey: places[figureKey] ?? auto.figure,
      for (final (n, c) in clothes.indexed)
        c.id: places[c.id] ?? auto.clothes[n],
    };
  }
}

// ── 자동 배치 ──

/// 종이 조각 하나 — 사람 뒤에 까는 납작한 색종이
class PaperPiece {
  const PaperPiece(this.box, {this.round = false, this.pale = false});

  final Rect box; // 쪽에 대한 비율
  final bool round; // 동그라미(아니면 네모)
  final bool pale; // 흰 종이(아니면 짝이 되는 색)
}

/// 한 쪽의 짜임 — 글 · 사람 · 옷이 서로 겹치지 않는 자리
class DiaryLayout {
  const DiaryLayout({
    required this.head,
    required this.figure,
    required this.clothes,
    required this.pieces,
    this.tags,
    this.words,
    this.below = false,
    this.inkTags = false,
    this.big = false,
  });

  final Rect head; // 날짜 · 이름표 · 제목과 글이 차례로 놓이는 칸
  final Rect? tags; // 이름표만 따로 두는 칸
  final Rect? words; // 제목과 글만 따로 두는 칸
  final bool below; // 제목과 글을 늘 그림 아래에 둔다
  final bool inkTags; // 사람 가까이 붙는 이름표 — 흰 테두리와 한 덩어리로 보이지 않게 먹색으로
  final bool big; // 글이 주인공인 날: 날짜와 제목을 아주 크게
  final DiaryPlace figure;
  final List<DiaryPlace> clothes;
  final List<PaperPiece> pieces;
}

/// 이 쪽이 고를 수 있는 배치의 수
int layoutCount(DiaryEntry e) => _layouts(e).length;

DiaryLayout layoutOf(DiaryEntry e) {
  final all = _layouts(e);
  return all[e.layout % all.length](e);
}

List<DiaryLayout Function(DiaryEntry)> _layouts(DiaryEntry e) => switch (e) {
  DiaryEntry(hasFigure: false, clothes: []) => const [_wordsTop, _wordsLow],
  DiaryEntry(hasFigure: false) => const [_clothesRight, _clothesWide],
  _ when e.photoRatio > 0.72 => const [_photoTop, _photoCenter],
  _ => [
    _figureRight,
    _figureLeft,
    _figureCenter,
    if (e.clothes.length > 1) _bigClothes, // 옷이 한 벌뿐이면 흰 종이가 빈 액자처럼 남는다
  ],
};

/// 손으로 옮긴 쪽에 [id]번 옷을 새로 붙일 자리 — 자동 배치의 자리들 가운데 가장 덜 가리는 곳
DiaryPlace freeSpot(DiaryEntry e, String id) {
  final n = e.clothes.indexWhere((c) => c.id == id);
  final others = {...e.places}..remove(id);
  final spots = [
    for (final build in _layouts(e)) ...build(e.copyWith(text: '')).clothes,
  ];
  final size = layoutOf(e).clothes[n].scale;
  Rect boxOf(DiaryPlace p, double ratio) {
    final (w, h) = p.boundsOf(ratio);
    final at = Offset(p.x, p.y * diaryRatio);
    return Rect.fromCenter(center: at, width: w, height: h);
  }

  double covered(DiaryPlace p) {
    final mine = boxOf(p, 1);
    var sum = 0.0;
    for (final MapEntry(:key, :value) in others.entries) {
      final both = mine.intersect(boxOf(value, e.ratioOf(key)));
      if (both.width > 0 && both.height > 0) sum += both.width * both.height;
    }
    return sum;
  }

  var best = spots.first, least = double.infinity;
  for (final s in spots) {
    final p = s.copyWith(scale: size).inside(1);
    final c = covered(p);
    if (c < least - 1e-6) (best, least) = (p, c);
  }
  final top = others.values.fold(10, (z, p) => math.max(z, p.z));
  return best.copyWith(z: top + 1);
}

// ── 크기와 더미 ──

final _bag = RegExp('백|가방|토트|숄더|배낭|머플러|목도리|스카프|숄');
final _hat = RegExp('모자|비니|캡|햇|베레');

/// 옷마다 다른 크기 — 코트를 1로 본다. 운동화가 코트만 해지지 않게
double clothSize(DiaryCloth c) => switch (c.category) {
  '아우터' || '원피스' => 1,
  '하의' => 0.95,
  '상의' => 0.85,
  '신발' => 0.55,
  _ when _bag.hasMatch(c.name) => 0.6,
  _ when _hat.hasMatch(c.name) => 0.45,
  _ => 0.45,
};

bool _isBig(DiaryCloth c) => clothSize(c) > 0.7;

/// 손으로 놓아 본 자리: (가로, 세로, 기울기) — 상자에 대한 비율
typedef _Spot = (double, double, double);

/// 큰 옷 1~4벌의 자리와, 상자의 짧은 변에 대한 코트의 크기
const _squareBig = <(double, List<_Spot>)>[
  (1.0, [(0.5, 0.5, -5)]),
  (0.8, [(0.33, 0.42, -6), (0.72, 0.58, 5)]),
  (0.66, [(0.28, 0.33, -6), (0.73, 0.36, 6), (0.45, 0.70, -3)]),
  (0.6, [(0.27, 0.29, -6), (0.73, 0.27, 6), (0.30, 0.74, 4), (0.74, 0.71, -5)]),
];

/// 신발 · 모자 · 가방은 큰 옷의 모서리에 겹친다
const _squareSmall = <_Spot>[
  (0.80, 0.86, -7),
  (0.12, 0.84, 8),
  (0.90, 0.16, 9),
];
const _tallBig = <(double, List<_Spot>)>[
  (0.98, [(0.5, 0.42, -5)]),
  (0.92, [(0.44, 0.27, -5), (0.57, 0.69, 4)]),
  (0.80, [(0.40, 0.20, -6), (0.62, 0.47, 5), (0.40, 0.75, -3)]),
  (
    0.70,
    [(0.35, 0.16, -6), (0.66, 0.38, 6), (0.34, 0.60, -4), (0.64, 0.82, 4)],
  ),
];
const _tallSmall = <_Spot>[(0.76, 0.93, -7), (0.22, 0.53, 8), (0.86, 0.21, 9)];
const _wideBig = <(double, List<_Spot>)>[
  (1.0, [(0.42, 0.5, -5)]),
  (0.98, [(0.30, 0.48, -6), (0.60, 0.53, 5)]),
  (0.94, [(0.19, 0.48, -6), (0.44, 0.54, 4), (0.69, 0.47, -3)]),
  (
    0.84,
    [(0.15, 0.48, -6), (0.38, 0.54, 5), (0.61, 0.46, -4), (0.83, 0.52, 5)],
  ),
];
const _wideSmall = <_Spot>[(0.88, 0.74, -7), (0.07, 0.86, 8), (0.92, 0.22, 9)];

/// 옷들을 [box] 안에 겹쳐 붙인다. [max]는 코트의 가장 큰 크기 (쪽 너비에 대한 비율)
List<DiaryPlace> _pile(Rect box, List<DiaryCloth> clothes, {double max = 0.5}) {
  final (w, h) = (box.width, box.height * diaryRatio);
  final (bigs, smalls) = switch (w / h) {
    < 0.72 => (_tallBig, _tallSmall),
    > 1.6 => (_wideBig, _wideSmall),
    _ => (_squareBig, _squareSmall),
  };
  final big = clothes.where(_isBig).length;
  final small = clothes.length - big;
  if (big == 0 || big > bigs.length || small > smalls.length) {
    return _rows(box, clothes, max);
  }
  final (unit, spots) = bigs[big - 1];
  final size = math.min(math.min(w, h) * unit, max);
  // 한 벌뿐이면 가운데 똑바로 두고, 곁에 작은 것이 붙으면 그만큼 비켜 준다
  final alone = big == 1 && small == 0;
  var (b, s) = (0, 0);
  return [
    for (final (n, c) in clothes.indexed)
      () {
        final (x, y, tilt) = alone
            ? (0.5, 0.5, -4.0)
            : _isBig(c)
            ? spots[b++]
            : smalls[s++];
        return DiaryPlace(
          box.left + x * box.width,
          box.top + y * box.height,
          size * clothSize(c),
          rotation: tilt,
          z: (_isBig(c) ? 11 : 31) + n, // 작은 것은 늘 큰 옷 위에
        ).inside(1);
      }(),
  ];
}

/// 옷이 아주 많거나 작은 것뿐인 날 — 줄을 엇갈려 늘어놓는다
List<DiaryPlace> _rows(Rect box, List<DiaryCloth> clothes, double max) {
  final n = clothes.length;
  if (n == 0) return const [];
  final h = box.height * diaryRatio;
  final cols = math.sqrt(n * box.width / h).round().clamp(1, n);
  final rows = (n / cols).ceil();
  final (cw, ch) = (box.width / cols, h / rows);
  final little = !clothes.any(_isBig); // 작은 것뿐이면 그것이 주인공이다
  final side = math.min(math.min(cw, ch) * 1.24, max) / (little ? 0.7 : 1);
  return [
    for (final (i, c) in clothes.indexed)
      () {
        final (r, k) = (i ~/ cols, i % cols);
        // 마지막 줄이 덜 찼으면 가운데로 모은다
        final inRow = r == rows - 1 ? n - r * cols : cols;
        final x = (k + 0.5 + (cols - inRow) / 2) * cw;
        final drop = cols > 1 ? (k.isOdd ? 0.08 : -0.05) * ch : 0.0;
        return DiaryPlace(
          box.left + x,
          box.top + ((r + 0.5) * ch + drop) / diaryRatio,
          side * clothSize(c),
          rotation: i.isEven ? -6 : 5,
          z: 11 + i,
        ).inside(1);
      }(),
  ];
}

// ── 짜임새 ──

/// 사진을 (너비, 높이) 안에 꽉 차게 — 쪽 너비를 1로 본 크기
DiaryPlace _fit(
  DiaryEntry e,
  double x,
  double y, {
  required double width,
  required double height,
}) {
  // 오리지 못한 사진은 조금 작게, 살짝 기울여 붙인다
  final framed =
      e.photo.isNotEmpty && !e.photo.startsWith('data:image/png;sticker=1');
  final h = math.min(height, width * (framed ? 0.9 : 1) / e.photoRatio);
  return DiaryPlace(
    x,
    y,
    math.max(h, h * e.photoRatio),
    rotation: framed ? 2.5 : 0,
    z: 10,
  ).inside(e.photoRatio);
}

/// 날짜와 이름표가 끝나는 높이 (넉넉히)
double _headEnd(DiaryEntry e) =>
    0.32 + (e.weather == null ? 0 : 0.062) + (e.plan.isEmpty ? 0 : 0.062);

/// 글이 사람 옆의 좁은 칸([top]~[bottom])에 다 들어갈지 어림한다.
/// 안 들어갈 만큼 길면 처음부터 그림 아래로 내리고, 빈 자리는 옷을 크게 붙인다
bool _long(DiaryEntry e, double top, double bottom) {
  int lines(String s, double each) => s.split('\n').fold(0, (n, l) {
    // 한글은 한 칸, 띄어쓰기 · 문장부호 · 영문은 반 칸 못 되게
    final wide = l.runes.fold(0.0, (w, r) => w + (r > 0x1100 ? 1 : 0.4));
    return n + math.max(1, (wide / each).ceil());
  });
  final title = e.title.isEmpty ? 1 : lines(e.title, 9);
  final text = e.text.isEmpty ? 1 : lines(e.text, 11.5);
  return title * 0.048 + 0.034 + text * 0.0385 > bottom - top;
}

/// 사람 옆의 좁은 기둥: 위에는 날짜와 글, 아래에는 옷 더미
({Rect head, Rect pile, bool below}) _column(
  DiaryEntry e,
  double left,
  double right,
) {
  final n = e.clothes.length;
  final top = switch (n) {
    0 => 0.98,
    < 3 => 0.735,
    < 5 => 0.7,
    _ => 0.655,
  };
  // 꾸미는 화면은 아래 단추가 쪽 끝을 조금 가린다 → 사진을 붙이기 전에는 더미를 올려 둔다
  final up = e.slot ? 0.05 : 0.0;
  final below = _long(e, _headEnd(e), top - up - 0.012);
  return (
    head: Rect.fromLTRB(left + 0.025, 0.02, right - 0.015, top - up - 0.012),
    pile: Rect.fromLTRB(
      left,
      below ? _headEnd(e) + 0.015 : top - up,
      right,
      0.985 - up,
    ),
    below: below,
  );
}

/// ① 사람은 오른쪽, 글은 왼쪽
DiaryLayout _figureRight(DiaryEntry e) {
  final (:head, :pile, :below) = _column(e, 0.03, 0.475);
  return DiaryLayout(
    head: head,
    below: below,
    figure: _fit(e, 0.725, 0.51, width: 0.53, height: 1.36),
    clothes: _pile(pile, e.clothes),
    pieces: const [PaperPiece(Rect.fromLTRB(0.5, 0.1, 1.06, 0.84))],
  );
}

/// ② 사람은 왼쪽, 글은 오른쪽
DiaryLayout _figureLeft(DiaryEntry e) {
  final (:head, :pile, :below) = _column(e, 0.515, 0.96);
  return DiaryLayout(
    head: head,
    below: below,
    figure: _fit(e, 0.275, 0.51, width: 0.53, height: 1.36),
    clothes: _pile(pile, e.clothes),
    pieces: const [
      PaperPiece(Rect.fromLTRB(-0.16, 0.2, 0.62, 0.72), round: true),
    ],
  );
}

/// ③ 사람을 한가운데 크게, 옷은 둘레에, 글은 아래에
DiaryLayout _figureCenter(DiaryEntry e) {
  // 큰 옷은 어깨 · 허리 곁에, 작은 것은 발치에
  const bigs = <_Spot>[
    (0.86, 0.33, 7),
    (0.14, 0.60, -7),
    (0.86, 0.63, -5),
    (0.14, 0.84, 6),
  ];
  const smalls = <_Spot>[(0.86, 0.90, -6), (0.13, 0.91, 7), (0.90, 0.13, 8)];
  var (b, s) = (0, 0);
  return DiaryLayout(
    head: const Rect.fromLTRB(0.055, 0.02, 0.5, 0.3),
    below: true,
    inkTags: true,
    figure: _fit(e, 0.54, 0.52, width: 0.6, height: 1.38),
    clothes: [
      for (final (n, c) in e.clothes.indexed)
        () {
          final (x, y, tilt) = _isBig(c)
              ? bigs[b++ % bigs.length]
              : smalls[s++ % smalls.length];
          return DiaryPlace(
            x,
            y,
            (_isBig(c) ? 0.31 : 0.4) * clothSize(c),
            rotation: tilt,
            z: _isBig(c) && b < 3 ? n : 11 + n, // 앞의 두 벌은 사람 뒤로 살짝 숨는다
          ).inside(1);
        }(),
    ],
    pieces: const [
      PaperPiece(Rect.fromLTRB(0.21, 0.27, 0.87, 0.71), round: true),
    ],
  );
}

/// ④ 입은 옷을 크게 늘어놓고, 글은 아래에
DiaryLayout _bigClothes(DiaryEntry e) {
  final top = _headEnd(e) + 0.01;
  return DiaryLayout(
    head: const Rect.fromLTRB(0.54, 0.02, 0.945, 0.4),
    below: true,
    figure: _fit(e, 0.27, 0.51, width: 0.5, height: 1.36),
    clothes: _pile(Rect.fromLTRB(0.5, top + 0.01, 0.985, 0.965), e.clothes),
    pieces: [PaperPiece(Rect.fromLTRB(0.46, top, 1.06, 0.98), pale: true)],
  );
}

/// 넓은 사진 ① 사진은 위, 옷과 글은 아래
DiaryLayout _photoTop(DiaryEntry e) => DiaryLayout(
  head: const Rect.fromLTRB(0.055, 0.02, 0.5, 0.3),
  tags: const Rect.fromLTRB(0.52, 0.045, 0.945, 0.3),
  words: Rect.fromLTRB(0.055, 0.795, e.clothes.isEmpty ? 0.945 : 0.5, 0.98),
  figure: _fit(e, 0.52, 0.54, width: 0.88, height: 0.7),
  clothes: _pile(const Rect.fromLTRB(0.53, 0.765, 0.97, 0.985), e.clothes),
  pieces: const [PaperPiece(Rect.fromLTRB(-0.05, 0.37, 0.7, 0.735))],
);

/// 넓은 사진 ② 사진을 한가운데, 옷은 아래에 한 줄로
DiaryLayout _photoCenter(DiaryEntry e) => DiaryLayout(
  head: const Rect.fromLTRB(0.055, 0.02, 0.5, 0.3),
  tags: const Rect.fromLTRB(0.52, 0.045, 0.945, 0.3),
  below: true,
  figure: _fit(e, 0.5, 0.53, width: 0.88, height: 0.72),
  clothes: _pile(const Rect.fromLTRB(0.06, 0.785, 0.94, 0.985), e.clothes),
  pieces: const [PaperPiece(Rect.fromLTRB(0.2, 0.28, 1.0, 0.8), round: true)],
);

/// 사진 없는 날 ① 옷을 크게, 글은 왼쪽
DiaryLayout _clothesRight(DiaryEntry e) => DiaryLayout(
  head: const Rect.fromLTRB(0.055, 0.02, 0.46, 0.96),
  figure: const DiaryPlace(0.7, 0.5, 1.2),
  clothes: _pile(const Rect.fromLTRB(0.49, 0.06, 0.985, 0.97), e.clothes),
  pieces: const [PaperPiece(Rect.fromLTRB(0.52, 0.1, 1.06, 0.86))],
);

/// 사진 없는 날 ② 옷을 넓게 펼치고, 글은 아래에
DiaryLayout _clothesWide(DiaryEntry e) => DiaryLayout(
  head: const Rect.fromLTRB(0.055, 0.02, 0.5, 0.3),
  tags: const Rect.fromLTRB(0.52, 0.045, 0.945, 0.3),
  below: true,
  figure: const DiaryPlace(0.5, 0.5, 1.2),
  clothes: _pile(const Rect.fromLTRB(0.05, 0.33, 0.95, 0.97), e.clothes),
  pieces: const [
    PaperPiece(Rect.fromLTRB(0.12, 0.36, 0.88, 0.87), round: true),
  ],
);

/// 글만 있는 날 ① 큰 날짜 아래로 글을 넓게. 색종이는 귀퉁이에 하나만
DiaryLayout _wordsTop(DiaryEntry e) => const DiaryLayout(
  head: Rect.fromLTRB(0.055, 0.03, 0.945, 0.98),
  figure: DiaryPlace(0.7, 0.5, 1.2),
  clothes: [],
  pieces: [PaperPiece(Rect.fromLTRB(0.78, 0.05, 1.06, 0.24))],
  big: true,
);

/// 글만 있는 날 ② 포스터처럼 위를 비우고 아래에서 시작한다
DiaryLayout _wordsLow(DiaryEntry e) => const DiaryLayout(
  head: Rect.fromLTRB(0.055, 0.25, 0.945, 0.98),
  figure: DiaryPlace(0.7, 0.5, 1.2),
  clothes: [],
  pieces: [PaperPiece(Rect.fromLTRB(0.56, 0.06, 0.96, 0.33), round: true)],
  big: true,
);
