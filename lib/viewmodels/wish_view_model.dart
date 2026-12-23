// ViewModel — 위시 항아리에 옷을 넣는 흐름. 화면(WishAddScreen)은 읽기만 하고, 바꾸기는 여기 메서드로.
//   고르기(start) → 캡처에서 옷 칸 잡기(frame) → 한 벌씩 확인(confirm) → 저장
//   링크는 사진을 바로 찾으면 확인으로 가고, 막힌 쇼핑몰이면 링크만 챙겨 두고 캡처를 부탁한다.
import 'dart:math' as math;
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
    this.warmthByUser = false,
    this.lookByUser = false,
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

  // 직접 고른 것은 이름을 고쳐도 바꾸지 않는다
  final bool categoryByUser;
  final bool warmthByUser;
  final bool lookByUser;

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
    bool? warmthByUser,
    bool? lookByUser,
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
    warmthByUser: warmthByUser ?? this.warmthByUser,
    lookByUser: lookByUser ?? this.lookByUser,
  );

  /// 다시 오린 사진에, 앞에서 [old]에 적어 둔 내용을 옮긴다
  WishDraft withWordsOf(WishDraft old) => copyWith(
    name: old.name,
    category: old.category,
    link: old.link,
    price: old.price,
    warmth: old.warmth,
    look: old.look,
    categoryByUser: old.categoryByUser,
    warmthByUser: old.warmthByUser,
    lookByUser: old.lookByUser,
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

  /// 아직 종류를 고르지 않은 옷 — 하나도 없어야 저장할 수 있다
  List<WishDraft> get missing => [
    for (final d in _drafts)
      if (d.category.isEmpty) d,
  ];
  bool get ready => missing.isEmpty;

  final List<Item> _saved = [];
  List<Item> get saved => List.unmodifiable(_saved);

  bool _touched = false; // 확인 단계에서 손으로 고친 것이 있는지
  bool get touched => _touched;

  Uri? _searching; // 지금 찾고 있는 링크 — 기다리다 캡처를 올려도 잃지 않는다
  int _late = -1; // 그렇게 밀려난 찾기의 번호. 답이 오면 이름 · 가격만 받는다
  WishDraft? _carry; // 칸을 다시 잡는 동안 들고 있는, 적어 둔 내용
  bool get carrying => _carry != null;

  int _turn = 0; // 몇 번째 일인지 — 늦게 끝난 옛 일은 버린다
  int _nextId = 0;

  /// 가장 작은 칸 (사진에 대한 비율). 캡처는 세로로 길어 높이는 더 작아도 된다
  static const minWidth = 0.1, minHeight = 0.05;
  static const _whole = Rect.fromLTWH(0, 0, 1, 1);
  static const _middle = Rect.fromLTWH(0.18, 0.24, 0.64, 0.46);

  // ── 링크 ──
  Future<void> openLink(String text) async {
    if (_busy != null || text.trim().isEmpty) return;
    final turn = ++_turn;
    _searching = LinkProductRepository.linkIn(text);
    _set(busy: '상품을 찾는 중…');
    try {
      final found = await findLink(text);
      if (turn != _turn) return _arrivedLate(turn, found);
      _searching = null;
      _found = found;
      if (found.image.isEmpty) return _set();
      _set(busy: '옷만 오리는 중…');
      final draft = await _draftOf(found.image, total: 1);
      if (turn != _turn) return;
      _confirm([draft]);
    } on LinkBlocked catch (e) {
      if (turn != _turn) return _arrivedLate(turn, e.found);
      _found = e.found;
      // 다음 할 일(캡처)은 화면의 제목이 말하므로 여기서는 까닭만 짧게
      _fail(
        e.message == LinkBlocked(e.found).message
            ? '${e.shop} 사진은 바로 가져올 수 없어요.'
            : e.message,
      );
    } on FormatException catch (e) {
      if (turn == _turn) _fail(e.message);
    } catch (_) {
      if (turn == _turn) {
        _fail('링크를 열지 못했어요. 연결을 확인하거나 상품 화면을 캡처해서 올려 주세요.');
      }
    }
  }

  void _fail(String problem) {
    _searching = null;
    _set(problem: problem);
  }

  /// 기다리다 캡처를 올린 뒤에 온 답 — 화면은 그대로 두고 링크 · 이름 · 가격만 챙긴다
  void _arrivedLate(int turn, LinkProduct found) {
    if (turn != _late) return;
    _late = -1;
    _found = _withoutImage(found);
    notifyListeners();
  }

  static LinkProduct _withoutImage(LinkProduct p) => (
    link: p.link,
    image: '',
    title: p.title,
    color: p.color,
    price: p.price,
    shop: p.shop,
  );

  /// 챙겨 둔 링크를 버리고 처음부터
  void forgetLink() {
    _turn++;
    _late = -1;
    _found = null;
    _set();
  }

  /// 기다리지 않고 멈춘다 (느린 링크)
  void cancel() {
    if (_saving) return;
    _turn++;
    _searching = null;
    _set();
  }

  /// 사진첩 · 카메라가 알려 준 문제. 하던 일(링크 찾기)은 그대로 이어진다
  void say(String problem) {
    _problem = problem;
    notifyListeners();
  }

  // ── 캡처 → 칸 ──
  Future<void> openPicture(String image) {
    _carry = null; // 다른 사진이면 앞에서 적은 내용은 그 옷의 것이 아니다
    return _frameOn(image);
  }

  Future<void> _frameOn(String image) async {
    if (_searching case final link?) {
      _late = _turn;
      _searching = null;
      _found = (
        link: '$link',
        image: '',
        title: '',
        color: '',
        price: '',
        shop: link.host,
      );
    }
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
    // 하나뿐이면 골라 두고, 여럿이면 갖고 싶은 옷을 직접 누르게 한다
    final only = pieces.length == 1;
    _frames = [for (final r in pieces) (rect: r, on: only)];
    _active = only ? 0 : -1;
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
      (r.left + by.dx).clamp(0.0, math.max(0.0, 1 - r.width)),
      (r.top + by.dy).clamp(0.0, math.max(0.0, 1 - r.height)),
    );
    _replace(n, (rect: to & r.size, on: true));
    notifyListeners();
  }

  /// 모서리를 끈다. [corner]는 (왼쪽인지, 위인지)
  void resizeFrame(int n, ({bool left, bool top}) corner, Offset by) {
    final r = _frames[n].rect;
    // 찾아 준 칸이 이미 그보다 작으면 지금 크기까지만 줄인다 (손대자마자 커지지 않게)
    final minW = math.min(minWidth, r.width);
    final minH = math.min(minHeight, r.height);
    double low(double v, double most) => v.clamp(0.0, math.max(0.0, most));
    double high(double v, double least) => v.clamp(least, math.max(least, 1.0));
    _replace(n, (
      rect: Rect.fromLTRB(
        corner.left ? low(r.left + by.dx, r.right - minW) : r.left,
        corner.top ? low(r.top + by.dy, r.bottom - minH) : r.top,
        corner.left ? r.right : high(r.right + by.dx, r.left + minW),
        corner.top ? r.bottom : high(r.bottom + by.dy, r.top + minH),
      ),
      on: true,
    ));
    notifyListeners();
  }

  void _replace(int n, WishFrame f) =>
      _frames = [for (final (i, old) in _frames.indexed) i == n ? f : old];

  static Rect _fit(Rect r) {
    final w = r.width.clamp(minWidth, 1.0), h = r.height.clamp(minHeight, 1.0);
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
        final more = r.inflate(0.03).intersect(_whole);
        // 이미 사진 전체라 더 넓힐 수 없으면 같은 일을 두 번 하지 않는다
        final wide = more == r ? null : await _part(more);
        final again = wide == null
            ? null
            : await _draftOf(wide, total: rects.length);
        if (turn != _turn) return;
        if (again?.sticker != null) draft = again!;
      }
      made.add(draft);
    }
    if (made.isEmpty) return _noPiece();
    if (_carry case final old? when made.length == 1) {
      _confirm([made.single.withWordsOf(old)]);
      _touched = true;
    } else {
      _confirm(made);
    }
    if (made.length < rects.length) {
      _set(problem: '${rects.length - made.length}칸은 자르지 못했어요.');
    }
  }

  /// 한 칸도 자르지 못했다. 링크의 사진이 막힌 것이면 링크 · 이름 · 가격은 들고 캡처를 부탁한다
  void _noPiece() {
    final f = _found;
    if (f == null || f.image != _picture) {
      return _set(problem: '이 사진은 자를 수 없어요. 화면을 캡처해서 올려 주세요.');
    }
    final old = _carry;
    _found = (
      link: old?.link ?? f.link,
      image: '',
      title: old?.name ?? f.title,
      color: f.color,
      price: old?.price ?? f.price,
      shop: f.shop,
    );
    _carry = null;
    _toStart();
    _set(problem: '이 사진은 가게가 막아 두어 자를 수 없어요.');
  }

  void _toStart() {
    _step = WishStep.start;
    _picture = '';
    _frames = const [];
    _active = -1;
    _drafts = const [];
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
    _carry = null;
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
    final title = total == 1 ? f?.title ?? '' : '';
    return WishDraft(
      id: _nextId++,
      image: image,
      sticker: sticker,
      name: tidyName(title),
      // 짐작은 줄이기 전의 이름으로 한다 — 옷 이름은 끝의 말이 종류다
      category: guessCategory(title) ?? '',
      hex: hex ?? (total == 1 ? f?.color : null) ?? '',
      link: f?.link ?? '',
      price: total == 1 ? f?.price ?? '' : '',
      warmth: guessWarmth(title),
      look: guessLook(title),
    );
  }

  /// 칸을 다시 잡는다 (사진에 옷이 여럿이거나 사람이 있을 때). 적어 둔 내용은 다시 오린 옷으로 옮긴다
  Future<void> reframe(WishDraft d) async {
    _carry = _touched ? d : null;
    if (_picture.isEmpty) return _frameOn(d.image); // 링크로 찾은 사진
    _turn++;
    _step = WishStep.frame;
    _drafts = const [];
    _set();
  }

  // ── 확인 ──
  void edit(WishDraft d) {
    final n = _drafts.indexWhere((old) => old.id == d.id);
    if (n < 0) return;
    final old = _drafts[n];
    // 이름을 적으면 종류 · 두께 · 분위기를 같이 짐작한다 (직접 고른 것은 그대로)
    final kind = d.name == old.name ? null : guessCategory(d.name);
    final next = kind == null
        ? d
        : d.copyWith(
            category: d.categoryByUser ? null : kind,
            warmth: d.warmthByUser ? null : guessWarmth(d.name),
            look: d.lookByUser ? null : guessLook(d.name),
          );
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
    _carry = null;
    if (_step == WishStep.confirm && _picture.isNotEmpty) {
      _step = WishStep.frame;
      _drafts = const [];
    } else {
      _toStart();
      if (!needsShot) _found = null; // 다음 사진에 앞 상품의 이름이 붙지 않게
    }
    _set();
    return true;
  }

  // ── 저장 ──
  /// 한 벌씩 저장한다. 실패한 것만 남고 나머지는 들어간다. 모두 들어가면 true
  Future<bool> saveAll() async {
    if (_saving || _busy != null || _drafts.isEmpty || !ready) return false;
    _saving = true;
    final all = _drafts;
    final failed = <int>{};
    for (final (n, d) in all.indexed) {
      _set(
        busy: all.length == 1
            ? '항아리에 넣는 중…'
            : '항아리에 넣는 중… ${n + 1}/${all.length}',
      );
      // 저장하는 사이에 고친 것이 있으면 고친 대로 보낸다
      final now = _drafts.firstWhere((o) => o.id == d.id, orElse: () => d);
      try {
        _saved.add(await save(await _light(now)));
      } catch (_) {
        failed.add(d.id);
      }
    }
    _drafts = [
      for (final d in _drafts)
        if (failed.contains(d.id)) d,
    ];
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
    r'폴로|크롭탑|shirt|blouse|\btee\b|knit|sweater|hood(?:ie|y)|\btop\b',
  ),
  '아우터': RegExp(
    r'코트(?!화)|자켓|재킷|점퍼|패딩|블레이저|집업|가디건|카디건|바람막이|플리스|후리스|야상|무스탕|블루종|'
    r'아노락|조끼|베스트|아우터|coat|jacket|jumper|parka|blazer|cardigan|\bouter\b',
  ),
  '하의': RegExp(
    r'바지|팬츠|슬랙스|데님|청바지|부츠컷|치마|스커트|쇼츠|레깅스|조거|카고|'
    r'(?:^|\s|핏|컷|롭|드|니|흑|청|랙)진(?=\s|$)|pants|jeans|skirt|shorts|trousers|slacks',
  ),
  '원피스': RegExp(r'원피스|드레스|오버올|점프수트|\bdress'),
  '신발': RegExp(
    r'신발|운동화|코트화|스니커즈|구두|로퍼|부츠(?!컷)|샌들|슬리퍼|뮬|펌프스|힐(?!링)|플랫|러닝화|워커|메리제인|'
    r'shoes|sneakers|boots|loafer',
  ),
  '포인트': RegExp(
    r'가방|백팩|토트|[가-힣]백(?=\s|$)|모자|볼캡|비니|버킷햇|머플러|목도리|스카프|벨트|'
    r'양말|장갑|안경|선글라스|시계|목걸이|귀걸이|반지|\bbag\b|\bcap\b|beanie|\bbelt|scarf',
  ),
};

final _brackets = RegExp(r'\[[^\]]*\]|\([^)]*\)|【[^】]*】');

/// 괄호 안과 '벨트 세트' · '+ 벨트' 같은 덤은 옷의 종류가 아니다
String _bare(String name) {
  final low = name.toLowerCase().replaceAll(_brackets, ' ');
  final main = low
      .replaceAll(RegExp(r'\S*(벨트|양말|스카프|머플러)\s*(세트|포함|증정)'), ' ')
      .replaceFirst(RegExp(r'\s\+\s*(벨트|양말|스카프|머플러).*$'), ' ')
      .trim();
  return main.isEmpty ? low.trim() : main;
}

/// 이름에서 마지막으로 나온 종류와, 그 말이 끝나는 곳
(String?, int) _lastKind(String low) {
  String? found;
  var end = 0;
  for (final MapEntry(key: category, value: words) in _kinds.entries) {
    for (final m in words.allMatches(low)) {
      if (m.end > end) (found, end) = (category, m.end);
    }
  }
  return (found, end);
}

/// 옷 이름은 끝의 말이 종류다 (니트 가디건 → 아우터, 데님 셔츠 → 상의). 모르면 null
String? guessCategory(String name) =>
    _lastKind(_bare(name)).$1 ?? _lastKind(name.toLowerCase()).$1;

/// 쇼핑몰의 상품 이름을 옷장에 어울리는 이름으로 — 행사 말 · 품번 · 성별을 빼고 [max]자에 맞춘다
String tidyName(String title, {int max = 30}) {
  final all = title.trim();
  var name = all
      .replaceAll(_brackets, ' ')
      .replaceFirst(RegExp(r'\s*/\s*(?=\S*\d)[A-Za-z0-9_-]{4,}\s*$'), ' ')
      .replaceAll(
        RegExp(
          r'(^|\s)(woman|women|man|men|unisex|남녀 ?공용|남여공용|공용)(?=\s|$)',
          caseSensitive: false,
        ),
        ' ',
      );
  // ' - 사이즈 & 후기' · ' | 무신사' 같은 꼬리말. 옷 이름이 뒤에 있으면 그대로 둔다
  final tail = RegExp(r'\s[-|–]\s[^-|–]*$').firstMatch(name);
  if (tail != null &&
      guessCategory(tail[0]!) == null &&
      name.substring(0, tail.start).trim().isNotEmpty) {
    name = name.substring(0, tail.start);
  }
  name = name.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (name.isEmpty) {
    name = all.replaceAll(RegExp(r'[\[\]()【】]'), ' ').trim();
  }
  // 길면 낱말째로 뺀다 — 종류를 말하는 낱말이 남도록 앞(브랜드)부터
  final kind = guessCategory(name);
  final words = name.split(' ');
  while (words.length > 1 && words.join(' ').runes.length > max) {
    guessCategory(words.skip(1).join(' ')) == kind
        ? words.removeAt(0)
        : words.removeLast();
  }
  return String.fromCharCodes(words.join(' ').runes.take(max)).trim();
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
  '라이트그레이': '#CFD1D4',
  '아이보리': '#F2EEE3',
  '베이지': '#DDD0BA',
  '그레이': '#8B8E93',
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
  // 색기가 거의 없으면 밝기로만 고른다 — 가까운 색을 찾으면 회색이 카키 · 라일락이 된다
  final rgb = [to.r * 255, to.g * 255, to.b * 255];
  final (light, dark) = (rgb.reduce(math.max), rgb.reduce(math.min));
  // 아주 밝은 색은 조금만 노래도 아이보리로 보인다
  if (light - dark <= (dark > 225 ? 8 : 14)) {
    return switch ((light + dark) / 2) {
      >= 236 => '화이트',
      >= 186 => '라이트그레이',
      >= 104 => '그레이',
      >= 56 => '차콜',
      _ => '블랙',
    };
  }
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
