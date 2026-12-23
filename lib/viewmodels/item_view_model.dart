// ViewModel — 화면 여러 개가 같이 보는 상태(SSOT). 화면은 읽기만, 바꾸기는 여기 메서드로.
//   목록 화면 : itemsFuture(4상태) · isInPalette
//   상세 화면 : isInPalette · togglePalette  → 목록 하트·팔레트 화면에도 바로 반영 (Provider 공유)
//   폼 화면   : save → 서버 쓰기 후 load()로 목록 갱신
//   팔레트 화면: paletteItems (즐겨찾기한 색만)
import 'package:flutter/foundation.dart';

import '../config.dart';
import '../data/item_repository.dart';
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
  ItemViewModel(this._repo, {DemoState? demoState, PinRepository? pins})
    : _pins = pins ?? PinRepository(),
      _demoState = demoState ?? DemoState.fromName(demoStateFromDefine) {
    load();
  }

  final ItemRepository _repo;
  final PinRepository _pins;

  /// 붙여 넣은 링크(Pinterest 핀 · 이미지 주소) → 사진 주소
  Future<String> resolveImage(String link) => _pins.resolveImage(link);

  // ── 목록 (FutureBuilder가 이 Future 하나를 지켜본다) ──
  // 주의: build() 안에서 Future를 새로 만들면 다시 그릴 때마다 요청이 또 나간다.
  //       그래서 Future는 여기서 만들어 두고, 화면은 받아서 보기만 한다.
  late Future<List<Item>> _itemsFuture;
  Future<List<Item>> get itemsFuture => _itemsFuture;

  // 마지막으로 성공한 목록 (팔레트·종류 화면이 참고한다)
  List<Item> _lastLoaded = const [];
  List<Item> get lastLoaded => List.unmodifiable(_lastLoaded);

  /// 서버에서 다시 읽기 (처음 · 다시 시도 · 저장 후)
  void load() {
    _itemsFuture = _fetchWithDemo();
    notifyListeners();
  }

  Future<List<Item>> _fetchWithDemo() async {
    switch (_demoState) {
      case DemoState.slow:
        await Future<void>.delayed(const Duration(seconds: 3));
      case DemoState.error:
        await Future<void>.delayed(const Duration(milliseconds: 300));
        throw Exception('데모: 일부러 낸 오류입니다 (☰ → 데모 상태 → 정상)');
      case DemoState.empty:
        _lastLoaded = const [];
        return const [];
      case DemoState.normal:
        break;
    }
    final list = await _repo.fetchAll();
    _lastLoaded = list;
    return list;
  }

  // ── 데모 상태 ──
  DemoState _demoState;
  DemoState get demoState => _demoState;
  void setDemoState(DemoState s) {
    _demoState = s;
    load();
  }

  // ── 팔레트(즐겨찾기) — 메모리에만 둔다 ──
  final Set<String> _palette = {};
  bool isInPalette(String id) => _palette.contains(id);
  int get paletteCount => _palette.length;

  /// 코디에 담긴 색만 (팔레트 화면 · 종류 화면이 쓴다)
  List<Item> get paletteItems =>
      _lastLoaded.where((c) => _palette.contains(c.id)).toList();

  void togglePalette(String id) {
    if (!_palette.remove(id)) _palette.add(id);
    notifyListeners(); // 이 한 줄로 목록·상세·팔레트 화면이 함께 다시 그려진다
  }

  // ── 쓰기 (POST 새로 만들기 / PATCH 고치기) ──
  /// async/await: 서버 응답을 기다린 뒤 목록을 다시 읽는다.
  Future<Item> save(Item card, {required bool isNew}) async {
    final saved = isNew ? await _repo.create(card) : await _repo.update(card);
    load();
    return saved;
  }
}
