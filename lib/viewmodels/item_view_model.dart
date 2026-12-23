// ViewModel — 화면 여러 개가 같이 보는 상태(SSOT). 화면은 읽기만, 바꾸기는 여기 메서드로.
//   목록 화면 : itemsFuture(4상태) · isInPalette
//   상세 화면 : isInPalette · togglePalette  → 목록 하트 · 내 코디에도 바로 반영 (Provider 공유)
//   폼 화면   : save → 서버 쓰기 후 load()로 목록 갱신
//   내 코디   : paletteItems (하트로 담은 옷만)
import 'package:flutter/foundation.dart';

import '../config.dart';
import '../data/item_repository.dart';
import '../data/photo_color.dart';
import '../data/pin_repository.dart';
import '../models/item.dart';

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
  }) : _pins = pins ?? PinRepository(),
       _demoState = demoState ?? DemoState.fromName(demoStateFromDefine) {
    load();
  }

  final ItemRepository _repo;
  final PinRepository _pins;

  /// 사진 → 옷의 대표 색 '#RRGGBB' (못 읽으면 null). 테스트에서는 가짜로 바꾼다
  final Future<String?> Function(String image) readColor;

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

  /// 서버에서 다시 읽기 (처음 · 다시 시도 · 저장 후)
  void load() {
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
    final all = await _repo.fetchAll();
    if (id != _loadId) return _itemsFuture; // 그사이 새로 요청했으면 그 결과를 쓴다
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

  // ── 내 코디(하트로 담은 옷) — 메모리에만 둔다 ──
  final Set<String> _palette = {};
  bool isInPalette(String id) => _palette.contains(id);
  int get paletteCount => _palette.length;

  /// 코디에 담긴 옷만 (내 코디 · 오늘 화면이 쓴다)
  List<Item> get paletteItems =>
      _lastLoaded.where((c) => _palette.contains(c.id)).toList();

  void togglePalette(String id) {
    if (!_palette.remove(id)) _palette.add(id);
    notifyListeners(); // 이 한 줄로 목록 · 상세 · 내 코디 화면이 함께 다시 그려진다
  }

  // ── 쓰기 (POST 새로 만들기 / PATCH 고치기) ──
  /// async/await: 서버 응답을 기다린 뒤 목록을 다시 읽는다.
  Future<Item> save(Item card, {required bool isNew}) async {
    final saved = isNew ? await _repo.create(card) : await _repo.update(card);
    load();
    return saved;
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    _palette.remove(id);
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
