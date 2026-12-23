// 날씨 ViewModel — 도시별 예보를 한 번만 받아 두고 여러 화면이 같이 쓴다.
import 'package:flutter/foundation.dart';

import '../data/weather_repository.dart';
import '../models/plan.dart';
import '../models/weather.dart';

enum WeatherStatus { loading, error, ready }

class WeatherViewModel extends ChangeNotifier {
  WeatherViewModel(this._repo, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final WeatherRepository _repo;
  final DateTime Function() _now;
  static const _freshFor = Duration(hours: 1);
  static const _retryAfter = Duration(minutes: 1); // 실패했을 때

  final Map<String, List<DayWeather>> _days = {};
  final Map<String, DateTime> _askedAt = {};
  final Set<String> _failed = {};
  final Map<String, Future<void>> _loading = {}; // 같은 도시를 겹쳐 묻지 않게

  /// 아직 안 물어본 도시면 요청도 시작한다 (끝나지 않는 로딩이 되지 않게)
  WeatherStatus statusOf(City city) {
    _ensure(city);
    if (_days.containsKey(city.name)) return WeatherStatus.ready;
    return _failed.contains(city.name)
        ? WeatherStatus.error
        : WeatherStatus.loading;
  }

  /// 그 도시 · 그날의 날씨. 예보가 없으면 평년 기온(isForecast == false)을 준다.
  /// build()에서 불러도 된다: 처음이거나, 한 시간이 지났거나, 날짜가 바뀌었을 때만 요청한다.
  /// 실패한 도시는 1분 뒤부터 다시 묻는다.
  DayWeather day(City city, DateTime date) {
    _ensure(city);
    for (final d in _days[city.name] ?? const <DayWeather>[]) {
      if (dayKey(d.date) == dayKey(date)) return d;
    }
    return DayWeather.typical(date);
  }

  void _ensure(City city) {
    final asked = _askedAt[city.name];
    final now = _now();
    final wait = _failed.contains(city.name) ? _retryAfter : _freshFor;
    if (asked == null ||
        now.difference(asked).abs() > wait ||
        dayKey(now) != dayKey(asked)) {
      _load(city);
    }
  }

  /// 다시 시도 · 새로고침
  Future<void> refresh(City city) {
    _failed.remove(city.name);
    final done = _load(city);
    notifyListeners();
    return done;
  }

  Future<void> _load(City city) =>
      _loading[city.name] ??= _fetch(city).whenComplete(() {
        _loading.remove(city.name);
      });

  Future<void> _fetch(City city) async {
    _askedAt[city.name] = _now();
    try {
      // Future.sync: 바로 실패해도 build() 도중이 아니라 그다음에 알린다
      _days[city.name] = await Future.sync(() => _repo.fetch(city));
      _failed.remove(city.name);
    } catch (_) {
      _failed.add(city.name); // 옛 예보가 있으면 그대로 두고 쓴다
    }
    if (!_disposed) notifyListeners();
  }

  bool _disposed = false;
  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
