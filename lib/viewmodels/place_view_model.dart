// ViewModel — 화면 여러 개가 같이 보는 상태(SSOT). 화면은 읽기만, 바꾸기는 여기 메서드로.
//   목록 화면: placesFuture(4상태) · isFavorite
//   상세 화면: isFavorite · toggleFavorite  → 목록 하트에도 바로 반영 (Provider 공유)
//   폼 화면  : save → 서버 쓰기 후 load()로 목록 갱신
import 'package:flutter/foundation.dart';

import '../config.dart';
import '../data/place_repository.dart';
import '../models/place.dart';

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

class PlaceViewModel extends ChangeNotifier {
  PlaceViewModel(this._repo, {DemoState? demoState})
    : _demoState = demoState ?? DemoState.fromName(demoStateFromDefine) {
    load();
  }

  final PlaceRepository _repo;

  // ── 목록 (FutureBuilder가 이 Future 하나를 지켜본다) ──
  // 주의: build() 안에서 Future를 새로 만들면 다시 그릴 때마다 요청이 또 나간다.
  //       그래서 Future는 여기서 만들어 두고, 화면은 받아서 보기만 한다.
  late Future<List<Place>> _placesFuture;
  Future<List<Place>> get placesFuture => _placesFuture;

  /// 서버에서 다시 읽기 (처음 · 다시 시도 · 저장 후)
  void load() {
    _placesFuture = _fetchWithDemo();
    notifyListeners();
  }

  Future<List<Place>> _fetchWithDemo() async {
    switch (_demoState) {
      case DemoState.slow:
        await Future<void>.delayed(const Duration(seconds: 3));
      case DemoState.error:
        await Future<void>.delayed(const Duration(milliseconds: 300));
        throw Exception('데모: 일부러 낸 오류입니다 (☰ → 데모 상태 → 정상)');
      case DemoState.empty:
        return const [];
      case DemoState.normal:
        break;
    }
    return _repo.fetchAll();
  }

  // ── 데모 상태 ──
  DemoState _demoState;
  DemoState get demoState => _demoState;
  void setDemoState(DemoState s) {
    _demoState = s;
    load();
  }

  // ── 즐겨찾기 (메모리에만 둔다. 서버에 저장하려면 PATCH로 확장 — TODO) ──
  final Set<String> _favorites = {};
  bool isFavorite(String id) => _favorites.contains(id);
  int get favoriteCount => _favorites.length;

  void toggleFavorite(String id) {
    if (!_favorites.remove(id)) _favorites.add(id);
    notifyListeners(); // 이 한 줄로 목록·상세가 함께 다시 그려진다
  }

  // ── 쓰기 (POST 새로 만들기 / PATCH 고치기) ──
  /// async/await: 서버 응답을 기다린 뒤 목록을 다시 읽는다.
  Future<Place> save(Place place, {required bool isNew}) async {
    final saved = isNew ? await _repo.create(place) : await _repo.update(place);
    load();
    return saved;
  }
}
