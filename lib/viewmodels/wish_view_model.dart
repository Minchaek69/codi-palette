// ViewModel — 위시 항아리에 옷을 넣는 흐름. 화면(WishAddScreen)은 읽기만 하고, 바꾸기는 여기 메서드로.
//   고르기(start) → 캡처에서 옷 칸 잡기(frame) → 한 벌씩 확인(confirm) → 저장
//   링크는 사진을 바로 찾으면 확인으로 가고, 막힌 쇼핑몰이면 링크만 챙겨 두고 캡처를 부탁한다.
import 'dart:ui' show Color, Offset, Rect;

import 'package:flutter/foundation.dart';

import '../data/link_product.dart';
import '../models/item.dart';
import '../widgets/color_match.dart' show colorDistance;

enum WishStep { start, frame, confirm }

/// 넣을 옷 한 벌. 이름을 비워 두면 색과 종류로 지은 이름(autoName)을 쓴다
class WishDraft {
  const WishDraft({
    required this.id,
    required this.image,
    this.sticker,
    this.asSticker = true,
    this.name = '',
    this.category = '',
    this.hex = '',
    this.link = '',
    this.price = '',
    this.warmth = 2,
    this.look = '캐주얼',
    this.categoryByUser = false,
  });

  final int id; // 화면이 칸을 구분하는 번호 (서버 id가 아니다)
  final String image; // 오리기 전 사진
  final String? sticker; // 옷만 오린 것 (못 오렸으면 null)
  final bool asSticker; // 둘 중 스티커를 쓸지
  final String name;
  final String category; // 이름으로 짐작하지 못하면 '' — 저장하기 전에 고른다
  final String hex; // 못 읽었으면 ''
  final String link;
  final String price;
  final int warmth;
  final String look;
  final bool categoryByUser; // 직접 고른 종류는 이름을 고쳐도 바꾸지 않는다

  String get shown => asSticker ? sticker ?? image : image;
  String get autoName =>
      '${colorNameOf(hex)} ${category.isEmpty ? '옷' : category}'.trim();

  Item toItem() => Item(
    id: '',
    name: name.trim().isEmpty ? autoName : name.trim(),
    category: category,
    hex: hex.isEmpty ? '#CCCCCC' : hex,
    image: shown,
    warmth: warmth,
    look: look,
    owned: false,
    link: '${LinkProductRepository.linkIn(link) ?? ''}',
    price: price.trim(),
  );

  WishDraft copyWith({
    bool? asSticker,
    String? name,
    String? category,
    String? hex,
    String? link,
    String? price,
    int? warmth,
    String? look,
    bool? categoryByUser,
  }) => WishDraft(
    id: id,
    image: image,
    sticker: sticker,
    asSticker: asSticker ?? this.asSticker,
    name: name ?? this.name,
    category: category ?? this.category,
    hex: hex ?? this.hex,
    link: link ?? this.link,
    price: price ?? this.price,
    warmth: warmth ?? this.warmth,
    look: look ?? this.look,
    categoryByUser: categoryByUser ?? this.categoryByUser,
  );
}

/// 캡처 위의 네모 한 칸 (0~1 비율). on = 오릴 옷으로 골랐다
typedef WishFrame = ({Rect rect, bool on});

class WishViewModel extends ChangeNotifier {
  WishViewModel({
    required this.findLink,
    required this.findPieces,
    required this.crop,
    required this.cutOut,
    required this.readColor,
    required this.save,
    required this.shrink,
  });

  // 바깥일은 모두 함수로 받는다 → 테스트에서는 가짜로 바꾼다
  final Future<LinkProduct> Function(String text) findLink;
  final Future<List<Rect>> Function(String image) findPieces;
  final Future<String?> Function(String image, Rect piece) crop;
  final Future<String?> Function(String image) cutOut;
  final Future<String?> Function(String image) readColor;
  final Future<Item> Function(Item item) save;

  /// 오리지 못한 사진은 저장하기 전에 줄인다 (null이면 그대로)
  final Future<String?> Function(String image) shrink;

  WishStep _step = WishStep.start;
  WishStep get step => _step;

  String? _busy; // 지금 하는 일 (예: 옷만 오리는 중… 2/3)
  String? get busy => _busy;

  bool _saving = false;
  bool get saving => _saving;

  String? _problem; // 화면에 그대로 보여 줄 안내
  String? get problem => _problem;

  LinkProduct? _found; // 링크에서 찾은 것 — 캡처로 바꿔도 이름 · 가격 · 링크는 남는다
  LinkProduct? get found => _found;

  /// 링크는 받았지만 사진이 막혀 캡처가 필요한 상태
  bool get needsShot => _found != null && _found!.image.isEmpty;

  String _picture = ''; // 칸을 잡을 캡처
  String get picture => _picture;

  List<WishFrame> _frames = const [];
  List<WishFrame> get frames => List.unmodifiable(_frames);
  int _active = -1; // 손잡이가 보이는 칸
  int get active => _active;
  int get chosen => _frames.where((f) => f.on).length;

  List<WishDraft> _drafts = const [];
  List<WishDraft> get drafts => List.unmodifiable(_drafts);

  /// 모두 종류를 골라 저장할 수 있는지
  bool get ready => _drafts.every((d) => d.category.isNotEmpty);

  final List<Item> _saved = [];
  List<Item> get saved => List.unmodifiable(_saved);

  bool _touched = false; // 확인 단계에서 손으로 고친 것이 있는지
  bool get touched => _touched;

  int _turn = 0; // 몇 번째 일인지 — 늦게 끝난 옛 일은 버린다
  int _nextId = 0;

  /// 가장 작은 칸 (사진에 대한 비율)
  static const minSide = 0.1;
  static const _whole = Rect.fromLTWH(0, 0, 1, 1);
  static const _middle = Rect.fromLTWH(0.18, 0.24, 0.64, 0.46);

  // ── 링크 ──
  Future<void> openLink(String text) async {
    if (_busy != null || text.trim().isEmpty) return;
    final turn = ++_turn;
    _set(busy: '상품을 찾는 중…');
    try {
      final found = await findLink(text);
      if (turn != _turn) return;
      _found = found;
      if (found.image.isEmpty) return _set();
      _set(busy: '옷만 오리는 중…');
      final draft = await _draftOf(found.image, total: 1);
      if (turn != _turn) return;
      _confirm([draft]);
    } on LinkBlocked catch (e) {
      if (turn != _turn) return;
      _found = e.found;
      _set(problem: e.message);
    } on FormatException catch (e) {
      if (turn == _turn) _set(problem: e.message);
    } catch (_) {
      if (turn == _turn) {
        _set(problem: '링크를 열지 못했어요. 연결을 확인하거나 상품 화면을 캡처해서 올려 주세요.');
      }
    }
  }

  /// 챙겨 둔 링크를 버리고 처음부터
  void forgetLink() {
    _turn++;
    _found = null;
    _set();
  }

  /// 기다리지 않고 멈춘다 (느린 링크)
  void cancel() {
    if (_saving) return;
    _turn++;
    _set();
  }

  /// 사진첩 · 카메라가 알려 준 문제
  void say(String problem) => _set(problem: problem);

  // ── 캡처 → 칸 ──
  Future<void> openPicture(String image) async {
    final turn = ++_turn;
    _picture = image;
    _frames = const [];
    _active = -1;
    _drafts = const [];
    _step = WishStep.frame;
    _set(busy: '옷을 찾는 중…');
    var pieces = const <Rect>[];
    try {
      pieces = await findPieces(image);
    } catch (_) {
      // 못 찾으면 손으로 잡는다
    }
    if (turn != _turn) return;
    if (pieces.isEmpty) {
      _frames = const [(rect: _middle, on: true)];
      _active = 0;
      return _set(problem: '옷을 바로 찾지 못했어요. 칸을 옮겨 옷에 맞춰 주세요.');
    }
    _frames = [for (final (n, r) in pieces.indexed) (rect: r, on: n == 0)];
    _active = 0;
    _set();
  }

  /// 칸을 누르면: 안 고른 칸 → 고르기, 고른 칸 → 손잡이 보이기, 한 번 더 → 빼기
  void tapFrame(int n) {
    final f = _frames[n];
    if (!f.on || _active == n) {
      _replace(n, (rect: f.rect, on: !f.on));
      _active = f.on ? -1 : n;
    } else {
      _active = n;
    }
    notifyListeners();
  }

  void addFrame([Rect rect = _middle]) {
    _frames = [..._frames, (rect: _fit(rect), on: true)];
    _active = _frames.length - 1;
    _set();
  }

  /// '사진 전체'를 켜고 끈다 (칸을 끌기 어려울 때). 켜면 다른 칸은 고르지 않은 것이 된다
  void useWhole() {
    final turnOn = !isWhole;
    final rest = [
      for (final f in _frames)
        if (f.rect != _whole) f.rect,
    ];
    if (rest.isEmpty) rest.add(_middle);
    _frames = [
      for (final (n, r) in rest.indexed) (rect: r, on: !turnOn && n == 0),
      if (turnOn) (rect: _whole, on: true),
    ];
    _active = _frames.indexWhere((f) => f.on);
    _set();
  }

  bool get isWhole => _frames.any((f) => f.on && f.rect == _whole);

  /// 빈 곳에서 끌어 새 칸을 그리는 동안
  void drawFrame(Rect rect) {
    _replace(_active, (rect: _fit(rect), on: true));
    notifyListeners();
  }

  void moveFrame(int n, Offset by) {
    final r = _frames[n].rect;
    final to = Offset(
      (r.left + by.dx).clamp(0.0, 1 - r.width),
      (r.top + by.dy).clamp(0.0, 1 - r.height),
    );
    _replace(n, (rect: to & r.size, on: true));
    notifyListeners();
  }

  /// 모서리를 끈다. [corner]는 (왼쪽인지, 위인지)
  void resizeFrame(int n, ({bool left, bool top}) corner, Offset by) {
    final r = _frames[n].rect;
    double low(double v, double far) => v.clamp(0.0, far - minSide);
    double high(double v, double near) => v.clamp(near + minSide, 1.0);
    _replace(n, (
      rect: Rect.fromLTRB(
        corner.left ? low(r.left + by.dx, r.right) : r.left,
        corner.top ? low(r.top + by.dy, r.bottom) : r.top,
        corner.left ? r.right : high(r.right + by.dx, r.left),
        corner.top ? r.bottom : high(r.bottom + by.dy, r.top),
      ),
      on: true,
    ));
    notifyListeners();
  }

  void _replace(int n, WishFrame f) =>
      _frames = [for (final (i, old) in _frames.indexed) i == n ? f : old];

  static Rect _fit(Rect r) {
    final w = r.width.clamp(minSide, 1.0), h = r.height.clamp(minSide, 1.0);
    return Rect.fromLTWH(
      r.left.clamp(0.0, 1 - w),
      r.top.clamp(0.0, 1 - h),
      w,
      h,
    );
  }

  // ── 오리기 ──
  Future<void> cut() async {
    final rects = [
      for (final f in _frames)
        if (f.on) f.rect,
    ];
    if (_busy != null || rects.isEmpty) return;
    final turn = ++_turn;
    final made = <WishDraft>[];
    for (final (n, r) in rects.indexed) {
      _set(
        busy: rects.length == 1
            ? '옷만 오리는 중…'
            : '옷만 오리는 중… ${n + 1}/${rects.length}',
      );
      final part = await _part(r);
      if (turn != _turn) return;
      if (part == null) continue;
      var draft = await _draftOf(part, total: rects.length);
      if (turn != _turn) return;
      // 옷이 칸에 꽉 차면 바탕이 안 보여 못 오린다 → 조금 넓게 잘라 한 번 더 해 본다
      if (draft.sticker == null) {
        final wide = await _part(r.inflate(0.03).intersect(_whole));
        final again = wide == null
            ? null
            : await _draftOf(wide, total: rects.length);
        if (turn != _turn) return;
        if (again?.sticker != null) draft = again!;
      }
      made.add(draft);
    }
    if (made.isEmpty) {
      return _set(problem: '이 사진은 자를 수 없어요. 화면을 캡처해서 올려 주세요.');
    }
    _confirm(made);
    if (made.length < rects.length) {
      _set(problem: '${rects.length - made.length}칸은 자르지 못했어요.');
    }
  }

  /// 캡처의 한 부분. 자를 수 없으면 null
  Future<String?> _part(Rect r) async {
    try {
      return await crop(_picture, r);
    } catch (_) {
      return null;
    }
  }

  void _confirm(List<WishDraft> drafts) {
    _drafts = drafts;
    _touched = false;
    _step = WishStep.confirm;
    _set();
  }

  /// 사진 한 장 → 스티커 · 색 · 이름으로 짐작한 종류까지 채운 초안
  Future<WishDraft> _draftOf(String image, {required int total}) async {
    String? sticker, hex;
    try {
      sticker = await cutOut(image);
    } catch (_) {
      // 못 오려도 사진 그대로 넣을 수 있다
    }
    try {
      // 바탕이 없는 스티커에서 읽어야 옷 색이 정확하다
      hex = sticker == null ? null : await readColor(sticker);
      hex ??= await readColor(image);
    } catch (_) {
      // 못 읽으면 직접 고른다
    }
    final f = _found;
    // 여러 벌이면 어느 옷의 이름 · 가격인지 모르므로 링크만 같이 넣는다
    final name = total == 1 ? _shorten(f?.title ?? '') : '';
    return WishDraft(
      id: _nextId++,
      image: image,
      sticker: sticker,
      name: name,
      category: guessCategory(name) ?? '',
      hex: hex ?? (total == 1 ? f?.color : null) ?? '',
      link: f?.link ?? '',
      price: total == 1 ? f?.price ?? '' : '',
      warmth: guessWarmth(name),
      look: guessLook(name),
    );
  }

  /// 이름 칸의 한도(30자)에 맞춘다
  static String _shorten(String s) =>
      String.fromCharCodes(s.trim().runes.take(30)).trim();

  /// 링크 사진에 옷이 여럿이거나 사람이 있을 때 — 그 사진 위에서 칸을 직접 잡는다
  Future<void> reframe(WishDraft d) => openPicture(d.image);

  // ── 확인 ──
  void edit(WishDraft d) {
    final n = _drafts.indexWhere((old) => old.id == d.id);
    if (n < 0) return;
    final old = _drafts[n];
    var next = d;
    if (d.name != old.name) {
      // 이름을 적으면 종류 · 두께 · 분위기를 같이 짐작한다 (직접 고른 종류는 그대로)
      final guess = guessCategory(d.name);
      if (guess != null && !d.categoryByUser) {
        next = next.copyWith(
          category: guess,
          warmth: guessWarmth(d.name),
          look: guessLook(d.name),
        );
      }
    }
    _touched = true;
    _drafts = [for (final (i, o) in _drafts.indexed) i == n ? next : o];
    notifyListeners();
  }

  void remove(int id) {
    _drafts = [
      for (final d in _drafts)
        if (d.id != id) d,
    ];
    if (_drafts.isEmpty) back();
    notifyListeners();
  }

  /// 한 단계 뒤로. 처음이면 false → 화면이 닫힌다
  bool back() {
    if (_step == WishStep.start) return false;
    _turn++;
    _step = _step == WishStep.confirm && _picture.isNotEmpty
        ? WishStep.frame
        : WishStep.start;
    if (_step == WishStep.start) {
      _picture = '';
      if (!needsShot) _found = null; // 다음 사진에 앞 상품의 이름이 붙지 않게
    }
    _drafts = const [];
    _set();
    return true;
  }

  // ── 저장 ──
  /// 한 벌씩 저장한다. 실패한 것만 남고 나머지는 들어간다. 모두 들어가면 true
  Future<bool> saveAll() async {
    if (_saving || _busy != null || _drafts.isEmpty || !ready) return false;
    _saving = true;
    final all = _drafts;
    final failed = <WishDraft>[];
    for (final (n, d) in all.indexed) {
      _set(
        busy: all.length == 1
            ? '항아리에 넣는 중…'
            : '항아리에 넣는 중… ${n + 1}/${all.length}',
      );
      try {
        _saved.add(await save(await _light(d)));
      } catch (_) {
        failed.add(d);
      }
    }
    _drafts = failed;
    _saving = false;
    _set(
      problem: failed.isEmpty
          ? null
          : failed.length == all.length
          ? '넣지 못했어요. 연결을 확인하고 다시 시도해 주세요.'
          : '${all.length - failed.length}벌은 넣었고, 아래 ${failed.length}벌은 넣지 못했어요. 다시 시도해 주세요.',
    );
    return failed.isEmpty;
  }

  Future<Item> _light(WishDraft d) async {
    final item = d.toItem();
    final plain =
        item.image.startsWith('data:image/') && item.image != d.sticker;
    return plain ? item.copyWith(image: await shrink(item.image)) : item;
  }

  void _set({String? busy, String? problem}) {
    _busy = busy;
    _problem = problem;
    notifyListeners();
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners(); // 화면이 닫힌 뒤 끝난 일은 알리지 않는다
  }
}

// ── 이름으로 짐작하기 ──

final _kinds = {
  '상의': RegExp(
    r'티셔츠|반팔|긴팔|셔츠|남방|블라우스|니트 ?(?:조끼|베스트)?|스웨터|맨투맨|후드티?|후디|민소매|나시|'
    r'폴로|크롭탑|shirt|\btee\b|knit|sweater|hoodie|\btop\b',
  ),
  '아우터': RegExp(
    r'코트|자켓|재킷|점퍼|패딩|블레이저|집업|가디건|카디건|바람막이|플리스|후리스|야상|무스탕|블루종|'
    r'아노락|조끼|베스트|coat|jacket|parka|blazer|cardigan',
  ),
  '하의': RegExp(
    r'바지|팬츠|슬랙스|데님|청바지|치마|스커트|쇼츠|레깅스|조거|카고|pants|jeans|skirt|shorts|trousers',
  ),
  '원피스': RegExp(r'원피스|드레스|오버올|점프수트|\bdress'),
  '신발': RegExp(
    r'신발|운동화|스니커즈|구두|로퍼|부츠|샌들|슬리퍼|뮬|힐|플랫|러닝화|워커|메리제인|shoes|sneakers|'
    r'boots|loafer',
  ),
  '포인트': RegExp(
    r'가방|백팩|토트|숄더백|크로스백|에코백|미니백|모자|볼캡|비니|버킷햇|머플러|목도리|스카프|벨트|'
    r'양말|장갑|안경|선글라스|시계|목걸이|귀걸이|반지|\bbag\b|\bcap\b|beanie|\bbelt|scarf',
  ),
};

/// 옷 이름은 끝의 말이 종류다 (니트 가디건 → 아우터, 데님 셔츠 → 상의). 모르면 null
String? guessCategory(String name) {
  final low = name.toLowerCase();
  String? found;
  var end = 0;
  for (final MapEntry(key: category, value: words) in _kinds.entries) {
    for (final m in words.allMatches(low)) {
      if (m.end > end) (found, end) = (category, m.end);
    }
  }
  return found;
}

/// 두께 1 얇음 · 2 보통 · 3 두꺼움
int guessWarmth(String name) {
  if (RegExp('경량|얇은|반팔|민소매|나시|린넨|시스루|반바지|쇼츠|샌들|슬리퍼|여름').hasMatch(name)) {
    return 1;
  }
  return RegExp('패딩|코트|기모|플리스|후리스|무스탕|캐시미어|두꺼운|털|겨울|^울 | 울 ').hasMatch(name)
      ? 3
      : 2;
}

/// 분위기 — itemLooks 중 하나
String guessLook(String name) {
  if (RegExp('정장|수트|구두|턱시도|드레스').hasMatch(name)) return '포멀';
  if (RegExp('트레이닝|조거|러닝|레깅스|스포츠|바람막이|운동').hasMatch(name)) return '운동';
  return RegExp(
            '셔츠|블라우스|슬랙스|블레이저|코트|로퍼|가디건|카디건|니트|자켓|재킷|원피스|힐',
          ).hasMatch(name) &&
          !RegExp('티셔츠|데님|후드').hasMatch(name)
      ? '단정'
      : '캐주얼';
}

/// 이름에 쓸 색 말 — 옷에 흔한 색 가운데 가장 가까운 것. 색을 모르면 ''
const wishColors = {
  '화이트': '#F7F7F5',
  '아이보리': '#F2EEE3',
  '베이지': '#DDD0BA',
  '그레이': '#A9ACB1',
  '차콜': '#45484D',
  '블랙': '#1C1D1F',
  '네이비': '#2B3A55',
  '인디고': '#3F4E68',
  '블루': '#5E7FA8',
  '스카이': '#B4C8DA',
  '민트': '#A9CFC2',
  '그린': '#5F7F5F',
  '카키': '#77755C',
  '라일락': '#C4BAD6',
  '핑크': '#E3BFC2',
  '옐로': '#EBD58A',
  '버건디': '#7A3B45',
  '레드': '#B0413E',
  '브라운': '#6B5648',
  '카멜': '#B08E68',
};

String colorNameOf(String hex) {
  if (hex.isEmpty) return '';
  final to = swatchOf(hex);
  return wishColors.entries
      .reduce(
        (a, b) =>
            colorDistance(swatchOf(b.value), to) <
                colorDistance(swatchOf(a.value), to)
            ? b
            : a,
      )
      .key;
}

Color swatchOf(String hex) =>
    Item(id: '', name: '', category: '', hex: hex).swatch;
