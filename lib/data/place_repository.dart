// Repository — 서버와 이야기하는 곳은 여기뿐이다. 화면은 이 파일을 모른다.
// 테스트에서는 FakePlaceRepository(test/fakes.dart)로 바꿔 끼운다. → 서버 없이 테스트
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/place.dart';

/// 화면·ViewModel이 기대하는 약속(인터페이스). 구현은 바꿔 끼울 수 있다.
abstract class PlaceRepository {
  Future<List<Place>> fetchAll();
  Future<Place> create(Place draft);
  Future<Place> update(Place place);
}

/// json-server(GET · POST · PATCH)를 쓰는 실제 구현
class HttpPlaceRepository implements PlaceRepository {
  final _client = http.Client();
  static const _timeout = Duration(seconds: 5);
  static const _json = {'Content-Type': 'application/json; charset=utf-8'};

  Uri _uri(String path) => Uri.parse('$apiBase/$path');

  /// GET /places — await로 응답을 기다린 뒤 JSON → Place 목록
  @override
  Future<List<Place>> fetchAll() async {
    final res = await _client.get(_uri('places')).timeout(_timeout);
    _check(res);
    // 한글이 깨지지 않도록 bytes를 UTF-8로 직접 디코딩
    final decoded = jsonDecode(utf8.decode(res.bodyBytes));
    if (decoded is! List) throw const FormatException('배열이 아닙니다');
    // 형식이 틀린 항목(null)은 빼고 목록을 만든다
    final places = <Place>[];
    for (final item in decoded) {
      final place = Place.fromJson(item);
      if (place != null) places.add(place);
    }
    return places;
  }

  /// POST /places — 새 항목 쓰기 (json-server가 id를 붙여 돌려준다)
  @override
  Future<Place> create(Place draft) async {
    final res = await _client
        .post(_uri('places'), headers: _json, body: jsonEncode(draft.toJson()))
        .timeout(_timeout);
    return _parseOne(res);
  }

  /// PATCH /places/{id} — 바뀐 필드만 고치기
  @override
  Future<Place> update(Place place) async {
    final res = await _client
        .patch(
          _uri('places/${place.id}'),
          headers: _json,
          body: jsonEncode(place.toJson()),
        )
        .timeout(_timeout);
    return _parseOne(res);
  }

  Place _parseOne(http.Response res) {
    _check(res);
    final place = Place.fromJson(jsonDecode(utf8.decode(res.bodyBytes)));
    if (place == null) throw const FormatException('응답 형식이 다릅니다');
    return place;
  }

  void _check(http.Response res) {
    if (res.statusCode < 200 || res.statusCode >= 300) {
      throw http.ClientException('HTTP ${res.statusCode}', res.request?.url);
    }
  }
}
