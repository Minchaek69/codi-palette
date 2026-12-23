// 일정 ViewModel — 오늘 · 일정 · 쇼핑 화면이 같은 일정을 본다.
import 'package:flutter/foundation.dart';

import '../data/plan_repository.dart';
import '../models/item.dart';
import '../models/plan.dart';

class PlanViewModel extends ChangeNotifier {
  PlanViewModel(this._repo, {DateTime Function()? now})
    : _now = now ?? DateTime.now {
    load();
  }

  final PlanRepository _repo;
  final DateTime Function() _now; // 테스트에서 오늘을 고정한다

  DateTime get today => dayOf(_now());

  late Future<List<Plan>> _plansFuture;

  /// FutureBuilder용 (로딩 · 오류 · 빈 · 데이터)
  Future<List<Plan>> get plansFuture => _plansFuture;

  List<Plan> _plans = const [];

  /// 마지막으로 읽은 일정 — 날짜 · 시각 순 (시각 없는 일정이 먼저)
  List<Plan> get plans => List.unmodifiable(_plans);

  int _loadNo = 0; // 몇 번째 읽기인지 — 늦게 온 옛 응답을 가려낸다

  void load() {
    // ignore: 화면이 지켜보기 전에 새 읽기로 바뀌어도 '처리 안 된 오류'가 되지 않게
    _plansFuture = _fetch(++_loadNo)..ignore();
    notifyListeners();
  }

  Future<List<Plan>> _fetch(int no) async {
    // 복사본을 정렬한다 (Repository의 목록 순서는 건드리지 않는다)
    final list = [...await _repo.fetchAll()]
      ..sort((a, b) {
        final d = a.date.compareTo(b.date);
        return d != 0 ? d : a.time.compareTo(b.time);
      });
    if (no == _loadNo) {
      _plans = list;
      notifyListeners();
    }
    return list;
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  /// 앱이 닫힌 뒤 도착한 응답은 알리지 않는다
  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  List<Plan> plansOn(DateTime day) =>
      _plans.where((p) => dayKey(p.date) == dayKey(day)).toList();

  /// 그날 앞뒤 [days]일 안에 입기로 정한 옷 — 추천에서 연달아 입지 않게 한다
  Set<String> wornAround(DateTime day, {int days = 2, String? exceptPlan}) => {
    for (final p in _plans)
      if (p.id != exceptPlan &&
          (dayOf(p.date).difference(dayOf(day)).inHours / 24).round().abs() <=
              days)
        ...p.outfit,
  };

  Future<Plan> save(Plan plan, {required bool isNew}) async {
    final saved = isNew ? await _repo.create(plan) : await _repo.update(plan);
    load();
    return saved;
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    load();
  }

  /// 이 옷차림을 입기로 정한다. 일정이 없는 날이면 '일상' 일정을 하나 만든다.
  Future<Plan> wear(List<Item> items, {Plan? plan, required DateTime day}) {
    final ids = [for (final i in items) i.id];
    return plan == null
        ? save(
            Plan(id: '', title: '일상', date: dayOf(day), outfit: ids),
            isNew: true,
          )
        : save(plan.copyWith(outfit: ids), isNew: false);
  }
}
