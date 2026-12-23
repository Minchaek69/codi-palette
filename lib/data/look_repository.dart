// 영감 사진 Repository — json-server의 /looks
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/look_photo.dart';
import 'item_repository.dart';

abstract class LookRepository {
  Future<List<LookPhoto>> fetchAll();
  Future<LookPhoto> create(LookPhoto draft);
  Future<LookPhoto> update(LookPhoto look);
  Future<void> delete(String id);
}

class HttpLookRepository implements LookRepository {
  HttpLookRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _timeout = Duration(seconds: 5);
  static const _json = {'Content-Type': 'application/json; charset=utf-8'};

  Uri _uri(String path) => Uri.parse('$apiBase/$path');

  @override
  Future<List<LookPhoto>> fetchAll() async {
    final list = decodeResponse(
      await _client.get(_uri('looks')).timeout(_timeout),
    );
    if (list is! List) throw const FormatException('배열이 아닙니다');
    return [for (final l in list) ?LookPhoto.fromJson(l)];
  }

  @override
  Future<LookPhoto> create(LookPhoto draft) async => _one(
    await _client
        .post(_uri('looks'), headers: _json, body: jsonEncode(draft.toJson()))
        .timeout(_timeout),
  );

  /// PATCH — 사진은 그대로라 (몇 MB일 수 있어) 빼고 보낸다
  @override
  Future<LookPhoto> update(LookPhoto look) async => _one(
    await _client
        .patch(
          _uri('looks/${look.id}'),
          headers: _json,
          body: jsonEncode(look.toJson()..remove('image')),
        )
        .timeout(_timeout),
  );

  LookPhoto _one(http.Response res) =>
      LookPhoto.fromJson(decodeResponse(res)) ??
      (throw const FormatException('응답 형식이 다릅니다'));

  @override
  Future<void> delete(String id) async {
    decodeResponse(await _client.delete(_uri('looks/$id')).timeout(_timeout));
  }
}

/// 데모 · 테스트용 (메모리에만)
class MemoryLookRepository implements LookRepository {
  final List<LookPhoto> _looks = [];
  int _nextId = 1;

  @override
  Future<List<LookPhoto>> fetchAll() async => List.of(_looks);

  @override
  Future<LookPhoto> create(LookPhoto draft) async {
    final saved = draft.withId('${_nextId++}');
    _looks.add(saved);
    return saved;
  }

  @override
  Future<LookPhoto> update(LookPhoto look) async {
    final i = _looks.indexWhere((l) => l.id == look.id);
    if (i < 0) throw Exception('id ${look.id}인 사진이 없습니다');
    return _looks[i] = look;
  }

  @override
  Future<void> delete(String id) async => _looks.removeWhere((l) => l.id == id);
}
