// 일정 Repository — json-server의 /plans 를 읽고 쓴다. (옷은 item_repository.dart)
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/plan.dart';
import 'item_repository.dart';

abstract class PlanRepository {
  Future<List<Plan>> fetchAll();
  Future<Plan> create(Plan draft);
  Future<Plan> update(Plan plan);
  Future<void> delete(String id);
}

class HttpPlanRepository implements PlanRepository {
  HttpPlanRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _timeout = Duration(seconds: 5);
  static const _json = {'Content-Type': 'application/json; charset=utf-8'};

  Uri _uri(String path) => Uri.parse('$apiBase/$path');

  @override
  Future<List<Plan>> fetchAll() async {
    final list = decodeResponse(
      await _client.get(_uri('plans')).timeout(_timeout),
    );
    if (list is! List) throw const FormatException('배열이 아닙니다');
    return [for (final p in list) ?Plan.fromJson(p)];
  }

  @override
  Future<Plan> create(Plan draft) async => _one(
    await _client
        .post(_uri('plans'), headers: _json, body: jsonEncode(draft.toJson()))
        .timeout(_timeout),
  );

  @override
  Future<Plan> update(Plan plan) async => _one(
    await _client
        .patch(
          _uri('plans/${plan.id}'),
          headers: _json,
          body: jsonEncode(plan.toJson()),
        )
        .timeout(_timeout),
  );

  @override
  Future<void> delete(String id) async {
    decodeResponse(await _client.delete(_uri('plans/$id')).timeout(_timeout));
  }

  Plan _one(http.Response res) =>
      Plan.fromJson(decodeResponse(res)) ??
      (throw const FormatException('응답 형식이 다릅니다'));
}

/// 서버 없는 데모 사이트용. 일정 날짜는 오늘을 기준으로 만든다.
class MemoryPlanRepository implements PlanRepository {
  MemoryPlanRepository({List<Plan>? seed}) : _plans = [...(seed ?? _demo())];

  final List<Plan> _plans;
  int _nextId = 100;

  static List<Plan> _demo() {
    final t = dayOf(DateTime.now());
    DateTime day(int n) => DateTime(t.year, t.month, t.day + n);
    return [
      Plan(id: '1', title: '기말 발표', date: t, time: '14:00', type: '발표·면접'),
      Plan(id: '2', title: '저녁 약속', date: day(1), time: '18:30', type: '데이트'),
      Plan(id: '3', title: '부산 여행', date: day(3), type: '여행', city: '부산'),
    ];
  }

  @override
  Future<List<Plan>> fetchAll() async => List.of(_plans);

  @override
  Future<Plan> create(Plan draft) async {
    final saved = draft.copyWith(id: '${_nextId++}');
    _plans.add(saved);
    return saved;
  }

  @override
  Future<Plan> update(Plan plan) async {
    final i = _plans.indexWhere((p) => p.id == plan.id);
    if (i < 0) throw Exception('id ${plan.id}인 일정이 없습니다');
    return _plans[i] = plan;
  }

  @override
  Future<void> delete(String id) async => _plans.removeWhere((p) => p.id == id);
}
