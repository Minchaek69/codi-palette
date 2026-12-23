// ViewModel — 화면 여러 개가 같이 보는 상태(SSOT). 화면은 읽기만, 바꾸기는 여기 메서드로.
//   목록 화면 : itemsFuture(4상태) · isInPalette
//   상세 화면 : isInPalette · togglePalette · setWearDay → 목록 · 오늘에도 바로 반영 (Provider 공유)
//   폼 화면   : save → 서버 쓰기 후 load()로 목록 갱신
//   최애      : paletteItems (하트를 누른 옷만)
import 'package:flutter/foundation.dart';

import '../config.dart';
import '../data/item_repository.dart';
import '../data/photo_color.dart';
import '../data/photo_sticker.dart';
import '../data/pin_repository.dart';
import '../models/item.dart';
import '../models/plan.dart' show dayKey;

/// 로딩·오류·빈 상태를 일부러 보기 위한 데모 스위치
enum DemoState {
  normal('정상'),
  slow('느리게(3초 로딩)'),
  error('오류 내기'),
  empty('빈 목록');

  const DemoState(this.label);
  final String label;

  static DemoState fromName(String name) => DemoState.values.firstWhere(
    (s) => s.name == name,
    orElse: () => DemoState.normal,
  );
}

class ItemViewModel extends ChangeNotifier {
  ItemViewModel(
    this._repo, {
    DemoState? demoState,
    PinRepository? pins,
    this.readColor = mainColorOf,
    this.cutOut = makeSticker,
  }) : _pins = pins ?? PinRepository(),
       _demoState = demoState ?? DemoState.fromName(demoStateFromDefine) {
    load();
  }

  final ItemRepository _repo;
  final PinRepository _pins;

  /// 사진 → 옷의 대표 색 '#RRGGBB' (못 읽으면 null). 테스트에서는 가짜로 바꾼다
  final Future<String?> Function(String image) readColor;

  /// 사진 → 옷만 오린 스티커 (깔끔하게 못 오리면 null). 테스트에서는 가짜로 바꾼다
  final Future<String?> Function(String image) cutOut;

  /// 붙여 넣은 링크(Pinterest 핀 · 상품 페이지 · 이미지 주소) → 사진 · 이름 · 색
  Future<LinkPhoto> resolveLink(String link) => _pins.resolve(link);

  // ── 목록 (FutureBuilder가 이 Future 하나를 지켜본다) ──
  // 주의: build() 안에서 Future를 새로 만들면 다시 그릴 때마다 요청이 또 나간다.
  //       그래서 Future는 여기서 만들어 두고, 화면은 받아서 보기만 한다.
  late Future<List<Item>> _itemsFuture;
  Future<List<Item>> get itemsFuture => _itemsFuture;

  // 마지막으로 성공한 내 옷장 (오늘 추천 · 쇼핑 · 통계 화면이 참고한다)
  List<Item> _lastLoaded = const [];
  List<Item> get lastLoaded => List.unmodifiable(_lastLoaded);

  // 살까 고민 중인 후보 (owned == false)
  List<Item> _wishes = const [];
  List<Item> get wishes => List.unmodifiable(_wishes);

  /// 지금 알고 있는 가장 새 값 (내 옷 · 위시). 없으면 null
  Item? itemOf(String id) =>
      _lastLoaded.followedBy(_wishes).where((i) => i.id == id).firstOrNull;

  /// 서버에서 다시 읽기 (처음 · 다시 시도 · 저장 후)
  void load() {
    _touched.clear();
    // ignore: 오류는 화면(FutureBuilder)이 보여 준다. 보기 전에 새 요청으로 바뀌어도 앱이 멈추지 않게
    _itemsFuture = _fetchWithDemo(++_loadId)..ignore();
    notifyListeners();
  }

  int _loadId = 0; // 몇 번째 요청인지 — 늦게 온 옛 응답이 새 목록을 덮지 않게 한다

  Future<List<Item>> _fetchWithDemo(int id) async {
    switch (_demoState) {
      case DemoState.slow:
        await Future<void>.delayed(const Duration(seconds: 3));
      case DemoState.error:
        await Future<void>.delayed(const Duration(milliseconds: 300));
        throw Exception('데모: 일부러 낸 오류입니다 (☰ → 데모 상태 → 정상)');
      case DemoState.empty:
        _lastLoaded = const [];
        _wishes = const [];
        return const [];
      case DemoState.normal:
        break;
    }
    final read = await _repo.fetchAll();
    if (id != _loadId) return _itemsFuture; // 그사이 새로 요청했으면 그 결과를 쓴다
    final all = [for (final c in read) _keepMine(c)];
    _wishes = all.where((c) => !c.owned).toList();
    _lastLoaded = all.where((c) => c.owned).toList();
    notifyListeners(); // 오늘 · 쇼핑 화면의 추천도 새 옷장으로 다시 계산된다
    return _lastLoaded;
  }

  // ── 데모 상태 ──
  DemoState _demoState;
  DemoState get demoState => _demoState;
  void setDemoState(DemoState s) {
    _demoState = s;
    load();
  }

  // ── 최애 · 입을 날 — 화면을 먼저 바꾸고 서버에 PATCH한다. 실패하면 되돌린다 ──
  bool isInPalette(String id) => itemOf(id)?.favorite ?? false;
  int get paletteCount => paletteItems.length;

  /// 최애만 (최애 화면 · 오늘 화면이 쓴다)
  List<Item> get paletteItems => _lastLoaded.where((c) => c.favorite).toList();

  /// 하트를 켜고 끈다. 저장하지 못했으면 false (화면은 이미 되돌아가 있다)
  Future<bool> togglePalette(String id) =>
      _change(id, (i) => i.copyWith(favorite: !i.favorite));

  /// 이 옷을 [day]에 입기로 하거나([on]) 그만둔다. 지난 날은 이때 조용히 지운다
  Future<bool> setWearDay(
    String id,
    DateTime day, {
    required bool on,
    required DateTime today,
  }) => _change(id, (i) {
    final key = dayKey(day);
    return i.copyWith(
      wearOn: [
        // 'yyyy-MM-dd'라 글자 순서가 곧 날짜 순서다
        for (final d in i.wearOn)
          if (d != key && d.compareTo(dayKey(today)) >= 0) d,
        if (on) key,
      ],
    );
  });

  /// 빨래에 넣거나([day]) 다 말라서 꺼낸다(null)
  Future<bool> setLaundry(String id, DateTime? day) =>
      _change(id, (i) => i.copyWith(laundry: day == null ? '' : dayKey(day)));

  final _writes = <String, Future<bool>>{}; // 옷마다 보내는 중인 PATCH
  final _stored = <String, Item>{}; // 서버에 마지막으로 저장된 값 (되돌릴 때 쓴다)
  final _touched = <String>{}; // 이번 읽기를 시작한 뒤에 바꾼 옷

  Future<bool> _change(String id, Item Function(Item) change) {
    final now = itemOf(id);
    if (now == null) return Future.value(false);
    _stored.putIfAbsent(id, () => now);
    _touched.add(id);
    _put(change(now)); // 이 한 줄로 목록 · 상세 · 최애 화면이 함께 다시 그려진다
    // 보내는 중에 또 누르면 새로 보내지 않는다. 앞의 것이 끝나면 마지막 상태를 이어서 보낸다
    return _writes[id] ??= _push(id);
  }

  Future<bool> _push(String id) async {
    await null; // _writes에 적힌 다음부터 시작한다
    try {
      while (true) {
        final want = itemOf(id);
        if (want == null || _same(want, _stored[id]!)) return true;
        await _repo.update(want);
        _stored[id] = want;
      }
    } catch (_) {
      final (now, old) = (itemOf(id), _stored[id]!);
      if (now != null) {
        _put(
          now.copyWith(
            favorite: old.favorite,
            wearOn: old.wearOn,
            laundry: old.laundry,
          ),
        );
      }
      return false;
    } finally {
      _writes.remove(id);
      _stored.remove(id);
    }
  }

  static bool _same(Item a, Item b) =>
      a.favorite == b.favorite &&
      a.laundry == b.laundry &&
      listEquals(a.wearOn, b.wearOn);

  /// 읽는 사이에 바꾼 하트 · 입을 날은, 늦게 온 옛 값으로 덮지 않는다
  Item _keepMine(Item read) {
    if (!_touched.contains(read.id) && !_writes.containsKey(read.id)) {
      return read;
    }
    final mine = itemOf(read.id);
    return read.copyWith(
      favorite: mine?.favorite,
      wearOn: mine?.wearOn,
      laundry: mine?.laundry,
    );
  }

  /// 목록을 다시 읽지 않고 한 벌만 바꿔 넣는다 (화면이 깜빡이지 않는다)
  void _put(Item item) {
    List<Item> swap(List<Item> list) => [
      for (final c in list) c.id == item.id && c.owned == item.owned ? item : c,
    ];
    _lastLoaded = swap(_lastLoaded);
    _wishes = swap(_wishes);
    notifyListeners();
  }

  // ── 쓰기 (POST 새로 만들기 / PATCH 고치기) ──
  /// async/await: 서버 응답을 기다린 뒤 목록을 다시 읽는다.
  Future<Item> save(Item card, {required bool isNew}) async {
    await _writes[card.id]; // 보내던 하트가 뒤늦게 닿아 이 저장을 덮지 않게
    final saved = isNew ? await _repo.create(card) : await _repo.update(card);
    if (!isNew) _put(saved);
    load();
    return saved;
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    load();
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners(); // 화면이 닫힌 뒤 온 응답은 알리지 않는다
  }
}
