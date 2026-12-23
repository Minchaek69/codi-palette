// Repository — 서버와 이야기하는 곳은 여기뿐이다. 화면은 이 파일을 모른다.
// 테스트에서는 FakeItemRepository(test/fakes.dart)로 바꿔 끼운다. → 서버 없이 테스트
import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/item.dart';

/// 화면·ViewModel이 기대하는 약속(인터페이스). 구현은 바꿔 끼울 수 있다.
abstract class ItemRepository {
  Future<List<Item>> fetchAll();
  Future<Item> create(Item draft);
  Future<Item> update(Item card);
  Future<void> delete(String id);
}

/// 서버가 거절한 까닭. 오류 화면에 이 문장이 그대로 보인다.
class ServerException implements Exception {
  const ServerException(this.statusCode, [this.message = '']);

  final int statusCode;
  final String message;

  @override
  String toString() =>
      message.isEmpty ? '서버가 요청을 받지 못했어요 (HTTP $statusCode)' : message;
}

/// 응답 확인 → JSON. 일정 · 영감 사진 Repository도 같이 쓴다.
Object? decodeResponse(http.Response res) {
  if (res.statusCode < 200 || res.statusCode >= 300) {
    final name = res.request?.url.pathSegments.lastOrNull;
    if (res.statusCode != 404) throw ServerException(res.statusCode);
    // 옛 db.json에는 plans · looks · profile · diary 칸이 없어 그 주소부터 404가 난다
    throw ServerException(
      404,
      const {'items', 'plans', 'looks', 'profile', 'diary'}.contains(name)
          ? '서버의 db.json에 $name 칸이 없어요. server 폴더에서 npm run reset을 실행하세요. '
                '(저장한 내용은 처음 데이터로 돌아가요)'
          : '이미 지워진 항목이에요. 목록을 새로 고쳐 주세요.',
    );
  }
  // 한글이 깨지지 않도록 bytes를 UTF-8로 직접 디코딩
  return jsonDecode(utf8.decode(res.bodyBytes));
}

/// json-server(GET · POST · PATCH)를 쓰는 실제 구현
class HttpItemRepository implements ItemRepository {
  HttpItemRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _timeout = Duration(seconds: 5);
  static const _json = {'Content-Type': 'application/json; charset=utf-8'};

  Uri _uri(String path) => Uri.parse('$apiBase/$path');

  /// GET /items — await로 응답을 기다린 뒤 JSON → 아이템 목록
  @override
  Future<List<Item>> fetchAll() async {
    final res = await _client.get(_uri('items')).timeout(_timeout);
    final decoded = decodeResponse(res);
    if (decoded is! List) throw const FormatException('배열이 아닙니다');
    // 형식이 틀린 항목(null)은 빼고 목록을 만든다
    final cards = <Item>[];
    for (final item in decoded) {
      final card = Item.fromJson(item);
      if (card != null) cards.add(card);
    }
    return cards;
  }

  static int _lastId = 0;

  /// 한 번 쓴 id는 다시 쓰지 않는다. json-server에 맡기면 지운 옷의 id를 새 옷이 물려받아,
  /// 일정에 정해 둔 코디가 다른 옷으로 바뀐다. (지금 시각 ms — 겹치면 1씩 늘린다)
  static int _newId() =>
      _lastId = math.max(DateTime.now().millisecondsSinceEpoch, _lastId + 1);

  /// POST /items — 새 항목 쓰기
  @override
  Future<Item> create(Item draft) async {
    final res = await _client
        .post(
          _uri('items'),
          headers: _json,
          body: jsonEncode({...draft.toJson(), 'id': _newId()}),
        )
        .timeout(_timeout);
    return _parseOne(res);
  }

  /// PATCH /items/{id} — 바뀐 필드만 고치기
  @override
  Future<Item> update(Item card) async {
    final res = await _client
        .patch(
          _uri('items/${card.id}'),
          headers: _json,
          body: jsonEncode(card.toJson()),
        )
        .timeout(_timeout);
    return _parseOne(res);
  }

  /// DELETE /items/{id} — 옷장에서 빼기
  @override
  Future<void> delete(String id) async {
    decodeResponse(await _client.delete(_uri('items/$id')).timeout(_timeout));
  }

  Item _parseOne(http.Response res) {
    final card = Item.fromJson(decodeResponse(res));
    if (card == null) throw const FormatException('응답 형식이 다릅니다');
    return card;
  }
}
