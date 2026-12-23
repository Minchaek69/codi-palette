// 옷 하나로 코디 ViewModel — 사진 한 장(또는 내 옷 한 벌) → 스티커 → 종류 → 완성된 코디.
// 앱은 옷의 종류를 알아보지 못한다. 색만 사진에서 읽고, 종류 · 두께 · 느낌은 사용자가 고른다.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show PlatformException;

import '../data/catalog.dart';
import '../data/photo_picker.dart';
import '../logic/color_kin.dart';
import '../logic/style_one.dart';
import '../models/item.dart';
import '../models/my_style.dart';
import '../models/plan.dart';
import '../models/weather.dart';

/// 고르기 → 물어보기 → 결과
enum OneStep { pick, ask, result }

class StyleOneViewModel extends ChangeNotifier {
  StyleOneViewModel({
    required this.cutOut,
    required this.readColor,
    this.pick = pickPhoto,
    Item? start,
  }) {
    if (start != null) useMine(start);
  }

  final Future<String?> Function(String image) cutOut; // 옷만 오리기
  final Future<String?> Function(String image) readColor; // 대표 색 읽기
  final Future<String?> Function({required bool camera}) pick;

  OneStep _step = OneStep.pick;
  OneStep get step => _step;

  // ── 찍은 옷 ──
  String _photo = ''; // 고른 사진 그대로
  String? _sticker; // 오린 것 (못 오렸으면 null)
  bool _working = false; // 오리고 색을 읽는 중
  bool _picking = false; // 카메라 · 앨범이 열려 있다
  int _turn = 0; // 몇 번째 사진인지 — 늦게 끝난 옛 사진의 결과는 버린다
  String _problem = '';

  bool get working => _working;
  bool get cutFailed => !_working && _photo.isNotEmpty && _sticker == null;
  String get problem => _problem; // 사진을 가져오지 못한 까닭

  // ── 사용자가 답한 것 ──
  String? kind;
  String? hex;
  bool colorByPhoto = false; // 지금 색이 사진에서 읽은 색인지
  int warmth = 2;
  String look = '캐주얼';
  bool patterned = false;

  Item? _mine; // 내 옷에서 골랐거나, 찍은 옷을 옷장에 넣은 뒤
  bool get fromPhoto => _mine == null && _photo.isNotEmpty;
  bool get canStyle => !_working && kind != null && hex != null;

  /// 상세에서 이름이나 색을 고치고 돌아오면 고친 옷으로 맞춘다 (그리는 중에 불러 알리지 않는다)
  void follow(Item? now) {
    if (_mine != null && now != null && now.id == _mine!.id) _mine = now;
  }

  /// 코디의 기준이 되는 옷
  Item get one => _mine ?? draft;

  Item get draft {
    final category = kind ?? '상의';
    final color = Item(id: '', name: '', category: '', hex: hex ?? '').swatch;
    return Item(
      id: photoItemId,
      name: [
        if (hex != null) colorNameOf(color),
        if (patterned) '무늬',
        category,
      ].join(' '),
      category: category,
      hex: hex ?? '#CCCCCC',
      image: _sticker ?? _photo,
      warmth: warmth,
      look: look,
    );
  }

  /// 카메라나 앨범을 연다. 취소하면 아무 일도 없다
  Future<void> takePhoto({required bool camera}) async {
    // 웹은 오래된 브라우저가 '취소'를 알리지 않아 잠그지 않는다
    if (_picking && !kIsWeb) return;
    _picking = true;
    final turn = ++_turn;
    _problem = '';
    String? photo;
    try {
      photo = await pick(camera: camera);
    } on PlatformException catch (e) {
      _problem = e.message ?? '사진을 가져오지 못했어요.';
    } catch (_) {
      _problem = '사진을 가져오지 못했어요. 다시 시도해 주세요.';
    }
    _picking = false;
    if (turn != _turn) return;
    if (photo == null || photo.isEmpty) return notifyListeners();
    await _usePhoto(photo, turn);
  }

  Future<void> _usePhoto(String photo, int turn) async {
    _reset();
    _photo = photo;
    _step = OneStep.ask;
    _working = true;
    notifyListeners();
    String? sticker, color;
    try {
      sticker = await cutOut(photo);
    } catch (_) {
      // 못 오려도 사진 그대로 쓸 수 있다
    }
    if (turn != _turn) return;
    _sticker = sticker;
    notifyListeners(); // 색을 읽는 동안 스티커부터 보여 준다
    try {
      // 바탕이 없는 스티커에서 읽어야 옷 색이 정확하다
      if (sticker != null) color = await readColor(sticker);
      color ??= await readColor(photo);
    } catch (_) {
      // 못 읽으면 색을 물어본다
    }
    if (turn != _turn) return;
    if (hex == null && color != null) {
      hex = color;
      colorByPhoto = true;
    }
    _working = false;
    notifyListeners();
  }

  void useMine(Item item) {
    _turn++;
    _reset();
    _mine = item;
    _step = OneStep.result;
    notifyListeners();
  }

  void answer({
    String? kind,
    String? hex,
    int? warmth,
    String? look,
    bool? patterned,
  }) {
    this.kind = kind ?? this.kind;
    if (hex != null) {
      this.hex = hex;
      colorByPhoto = false;
    }
    this.warmth = warmth ?? this.warmth;
    this.look = look ?? this.look;
    this.patterned = patterned ?? this.patterned;
    notifyListeners();
  }

  void showResult() {
    if (!canStyle) return;
    _step = OneStep.result;
    _at = 0;
    notifyListeners();
  }

  /// 앞 단계로. 옷장에 이미 넣었으면 처음부터 다시 고른다
  void back() {
    if (_step == OneStep.result && fromPhoto) {
      _step = OneStep.ask;
    } else {
      _turn++; // 오리던 사진은 버린다
      _reset();
    }
    notifyListeners();
  }

  void _reset() {
    _step = OneStep.pick;
    _photo = '';
    _sticker = _mine = kind = hex = null;
    colorByPhoto = _working = patterned = false;
    warmth = 2;
    look = '캐주얼';
    _at = 0;
    _pinnedKey = '';
    _jarred.clear();
  }

  // ── 결과 ──
  Outing _outing = Outing.daily;
  Outing get outing => _outing;
  bool _withNew = false;
  bool get withNew => _withNew;
  int _at = 0;
  int get at => _at;

  void setOuting(Outing o) => _set(() => _outing = o);
  void setWithNew(bool v) => _set(() => _withNew = v);
  void _set(void Function() change) {
    change();
    _at = 0;
    notifyListeners();
  }

  void next() {
    if (_looks.isEmpty) return;
    _at = (_at + 1) % _looks.length;
    notifyListeners();
  }

  String _key = '';
  List<OneLook> _looks = const [];

  /// 지금 조건의 코디들. 그릴 때마다 불러도 조건이 바뀔 때만 다시 계산한다.
  /// 일정은 조건에 넣지 않는다 — '오늘 입기'를 누른 순간 보던 코디가 바뀌지 않게
  List<OneLook> looksFor({
    required List<Item> closet,
    required DayWeather weather,
    required Set<String> liked,
    required Set<String> recentlyWorn,
    required MyStyle taste,
    required bool withNew,
  }) {
    final o = one;
    final key = [
      // 옷장에 넣으며 id만 바뀐 것은 같은 옷이다
      o.name, o.category, o.hex, o.warmth, o.look, o.image.length,
      for (final i in closet)
        if (i.id != o.id) '${i.id}${i.name}${i.hex}${i.warmth}${i.look}',
      _outing.name, withNew, taste.toJson(),
      weather.date, weather.feels, weather.code, weather.rainChance,
      weather.wind, weather.gusts,
    ].join('|');
    if (key != _key) {
      _key = key;
      _looks = styleOne(
        one: o,
        closet: closet,
        catalog: catalogFor(taste, closet),
        weather: weather,
        look: planTypes[_outing.planType]!,
        withNew: withNew,
        liked: liked,
        recentlyWorn: recentlyWorn,
        taste: taste,
      );
      if (_at >= _looks.length) _at = 0;
    }
    return _looks;
  }

  // ── 저장 — 한 번에 하나만. 두 번 눌러도 두 벌이 생기지 않는다 ──
  bool _saving = false;
  bool get saving => _saving;
  final _jarred = <String>{}; // 이번에 항아리에 넣은 도감 옷의 id
  String _pinnedKey = ''; // 오늘 입기로 한 코디

  bool isJarred(Item i, Iterable<Item> wishes) =>
      _jarred.contains(i.id) ||
      wishes.any((w) => w.image == i.image && w.name == i.name);
  bool isPinned(List<Item> items) => _pinnedKey == _keyOf(items);

  static String _keyOf(List<Item> items) => items.map((i) => i.id).join('+');

  /// 찍은 옷을 옷장에 넣는다. 그사이 다른 옷으로 바꿨으면 화면은 건드리지 않는다
  Future<bool?> keep(Future<Item> Function(Item draft) save) =>
      _guard(() async {
        final turn = _turn;
        final saved = await save(draft.copyWith(id: ''));
        if (turn != _turn) return;
        _mine = saved;
        // 보던 코디는 그대로 두고 찍은 옷만 저장된 옷으로 바꾼다
        _looks = [
          for (final l in _looks)
            l.withItems([
              for (final i in l.items) i.id == photoItemId ? saved : i,
            ]),
        ];
      });

  /// 없는 옷을 항아리에. 하나가 실패하면 남은 것만 다시 누르면 된다
  Future<bool?> putInJar(
    List<Item> items,
    Future<Item> Function(Item draft) save,
  ) => _guard(() async {
    for (final i in items) {
      await save(i.copyWith(id: '', owned: false));
      _jarred.add(i.id);
    }
  });

  Future<bool?> pin(List<Item> items, Future<void> Function() wear) =>
      _guard(() async {
        await wear();
        _pinnedKey = _keyOf(items);
      });

  /// 됐으면 true, 못 했으면 false. 이미 저장하는 중에 또 누른 것이면 null (아무 말도 하지 않는다)
  Future<bool?> _guard(Future<void> Function() work) async {
    if (_saving) return null;
    _saving = true;
    notifyListeners();
    try {
      await work();
      return true;
    } catch (_) {
      return false;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _turn++;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners(); // 화면을 닫은 뒤 온 결과는 버린다
  }
}
