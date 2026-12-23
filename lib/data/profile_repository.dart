// 내 설정(기본 도시 · 화면 스타일) — json-server의 /profile (객체 하나)
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import 'item_repository.dart';

abstract class ProfileRepository {
  Future<Map<String, Object?>> fetch();
  Future<void> save(Map<String, Object?> changes);
}

class HttpProfileRepository implements ProfileRepository {
  HttpProfileRepository({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;
  static const _timeout = Duration(seconds: 5);

  Uri get _uri => Uri.parse('$apiBase/profile');

  @override
  Future<Map<String, Object?>> fetch() async {
    final res = await _client.get(_uri).timeout(_timeout);
    if (res.statusCode == 404) return const {}; // 옛 db.json엔 profile이 없다 → 기본값
    final json = decodeResponse(res);
    return json is Map<String, Object?> ? json : const {};
  }

  @override
  Future<void> save(Map<String, Object?> changes) async {
    final res = await _client
        .patch(
          _uri,
          headers: {'Content-Type': 'application/json; charset=utf-8'},
          body: jsonEncode(changes),
        )
        .timeout(_timeout);
    decodeResponse(res);
  }
}

/// 데모 · 테스트용 (메모리에만)
class MemoryProfileRepository implements ProfileRepository {
  final Map<String, Object?> data = {};

  @override
  Future<Map<String, Object?>> fetch() async => Map.of(data);

  @override
  Future<void> save(Map<String, Object?> changes) async => data.addAll(changes);
}
