// 앱 설정 상태 — 기본 도시 · 화면 스타일(서버에 저장) · 다크패턴 예시 켜기 · 움직임 줄이기(테스트용) 강제
import 'package:flutter/foundation.dart';

import '../data/profile_repository.dart';
import '../models/weather.dart';

/// 화면 스타일 — 색이 주인공인 '색 띠'와 옷 모양이 주인공인 '옷 그림'
enum AppStyle {
  band('색 띠'),
  closet('옷 그림');

  const AppStyle(this.label);
  final String label;
}

class SettingsViewModel extends ChangeNotifier {
  SettingsViewModel(this._repo) {
    restoreIfNeeded();
  }

  final ProfileRepository _repo;
  final Set<String> _touched = {}; // 읽어 오기 전에 사용자가 바꾼 칸은 그 값을 지킨다
  Future<bool> _saving = Future.value(true); // 저장은 누른 순서대로

  AppStyle _style = AppStyle.band;
  AppStyle get style => _style;

  /// 화면은 바로 바뀌고, 서버 저장이 됐는지는 돌려준 값(true/false)으로 안다
  Future<bool> setStyle(AppStyle s) {
    _style = s;
    return _save('style', s.name);
  }

  /// 날씨를 볼 내 기본 도시
  City _homeCity = cities.first;
  City get homeCity => _homeCity;
  Future<bool> setHomeCity(City c) {
    _homeCity = c;
    return _save('homeCity', c.name);
  }

  /// 일정에 도시가 있으면 그 도시, 없으면 기본 도시
  City cityOf(String planCity) =>
      planCity.isEmpty ? _homeCity : City.byName(planCity);

  bool _restored = false;
  Future<void>? _restoring; // 겹쳐 묻지 않게

  /// 저장해 둔 설정을 읽는다. 서버가 꺼져 있었으면 '다시 시도' 때 다시 부른다.
  Future<void> restoreIfNeeded() async {
    if (_restored) return;
    await (_restoring ??= _restore());
    _restoring = null;
  }

  Future<void> _restore() async {
    try {
      final saved = await _repo.fetch();
      _restored = true;
      if (_disposed) return;
      if (!_touched.contains('style')) {
        _style = AppStyle.values.firstWhere(
          (s) => s.name == saved['style'],
          orElse: () => _style,
        );
      }
      final city = saved['homeCity'];
      if (city is String && !_touched.contains('homeCity')) {
        _homeCity = City.byName(city);
      }
      notifyListeners();
    } catch (_) {
      // 서버가 꺼져 있으면 기본값(서울 · 색 띠)으로 쓴다
    }
  }

  /// 저장에 실패해도 지금 화면은 바뀐 값으로 계속 쓴다
  Future<bool> _save(String key, String value) {
    _touched.add(key);
    notifyListeners();
    return _saving = _saving.then((_) async {
      try {
        await _repo.save({key: value});
        return true;
      } catch (_) {
        return false;
      }
    });
  }

  bool _disposed = false;
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// 기본은 꺼짐. 켜면 폼에 "다크패턴 예시"와 정직한 버전이 나란히 보인다.
  bool _showDarkPattern = false;
  bool get showDarkPattern => _showDarkPattern;
  void setShowDarkPattern(bool v) {
    _showDarkPattern = v;
    notifyListeners();
  }

  /// 기기 설정을 바꾸지 않고도 Reduce Motion 동작을 확인하기 위한 스위치
  bool _forceReduceMotion = false;
  bool get forceReduceMotion => _forceReduceMotion;
  void setForceReduceMotion(bool v) {
    _forceReduceMotion = v;
    notifyListeners();
  }
}
