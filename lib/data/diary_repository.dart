// 코디 일기 Repository — json-server의 /diary. 사진을 재고 줄이는 일도 여기서 한다.
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:http/http.dart' as http;

import '../config.dart';
import '../models/diary.dart';
import '../models/plan.dart';
import 'item_repository.dart';
import 'photo_cutout.dart' show isSticker;

abstract class DiaryRepository {
  Future<List<DiaryEntry>> fetchAll();

  /// 한 장만 다시 읽는다. 없으면 null
  Future<DiaryEntry?> fetchOne(String id);
  Future<DiaryEntry> create(DiaryEntry draft);

  /// [withPhoto]가 false면 사진은 그대로 두고 나머지만 고친다
  Future<DiaryEntry> update(DiaryEntry entry, {bool withPhoto = true});
  Future<void> delete(String id);
}

class HttpDiaryRepository implements DiaryRepository {
  HttpDiaryRepository({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;
  static const _timeout = Duration(seconds: 20); // 사진이 함께 오가 넉넉히 기다린다
  static const _json = {'Content-Type': 'application/json; charset=utf-8'};

  Uri _uri(String path) => Uri.parse('$apiBase/$path');

  @override
  Future<List<DiaryEntry>> fetchAll() async {
    final res = await _client.get(_uri('diary')).timeout(_timeout);
    if (res.statusCode == 404) {
      throw const ServerException(
        404,
        '서버의 db.json에 diary 칸이 없어요. "diary": [] 한 줄을 넣고 서버를 다시 켜 주세요.',
      );
    }
    final list = decodeResponse(res);
    if (list is! List) throw const FormatException('배열이 아닙니다');
    return [for (final e in list) ?DiaryEntry.fromJson(e)];
  }

  @override
  Future<DiaryEntry?> fetchOne(String id) async {
    final res = await _client.get(_uri('diary/$id')).timeout(_timeout);
    return res.statusCode == 404 ? null : _one(res);
  }

  /// id를 날짜로 정한다 → 같은 날 두 장이 생길 수 없다
  @override
  Future<DiaryEntry> create(DiaryEntry draft) async => _one(
    await _client
        .post(
          _uri('diary'),
          headers: _json,
          body: jsonEncode({...draft.toJson(), 'id': dayKey(draft.date)}),
        )
        .timeout(_timeout),
  );

  @override
  Future<DiaryEntry> update(DiaryEntry entry, {bool withPhoto = true}) async {
    final body = entry.toJson();
    if (!withPhoto) body.remove('photo'); // 몇 MB일 수 있어 바뀌었을 때만 보낸다
    return _one(
      await _client
          .patch(
            _uri('diary/${entry.id}'),
            headers: _json,
            body: jsonEncode(body),
          )
          .timeout(_timeout),
    );
  }

  DiaryEntry _one(http.Response res) {
    // json-server는 10MB까지만 받는다
    if (res.statusCode == 413) {
      throw const ServerException(413, '사진이 너무 커서 저장하지 못했어요. 다른 사진으로 바꿔 주세요.');
    }
    return DiaryEntry.fromJson(decodeResponse(res)) ??
        (throw const FormatException('응답 형식이 다릅니다'));
  }

  @override
  Future<void> delete(String id) async {
    final res = await _client.delete(_uri('diary/$id')).timeout(_timeout);
    // 다른 기기에서 이미 지웠으면 바라던 대로 된 것이다
    if (res.statusCode != 404) decodeResponse(res);
  }
}

/// 데모 · 테스트용 (메모리에만)
class MemoryDiaryRepository implements DiaryRepository {
  MemoryDiaryRepository({List<DiaryEntry> seed = const []})
    : _entries = [...seed];

  final List<DiaryEntry> _entries;

  @override
  Future<List<DiaryEntry>> fetchAll() async => List.of(_entries);

  @override
  Future<DiaryEntry?> fetchOne(String id) async =>
      _entries.where((e) => e.id == id).firstOrNull;

  @override
  Future<DiaryEntry> create(DiaryEntry draft) async {
    final id = dayKey(draft.date);
    if (_entries.any((e) => e.id == id)) {
      throw Exception('이날의 일기가 이미 있습니다');
    }
    final saved = draft.copyWith(id: id);
    _entries.add(saved);
    return saved;
  }

  @override
  Future<DiaryEntry> update(DiaryEntry entry, {bool withPhoto = true}) async {
    final i = _entries.indexWhere((e) => e.id == entry.id);
    if (i < 0) throw const ServerException(404);
    return _entries[i] = withPhoto
        ? entry
        : entry.copyWith(photo: _entries[i].photo);
  }

  @override
  Future<void> delete(String id) async =>
      _entries.removeWhere((e) => e.id == id);
}

/// 사진(data:)의 가로 ÷ 세로. 못 읽으면 null
Future<double?> photoRatioOf(String image) async {
  try {
    final frame = await _decode(image, null);
    final ratio = frame.width / frame.height;
    frame.dispose();
    return ratio;
  } catch (_) {
    return null;
  }
}

/// 일기에 함께 적어 둘 작은 옷 그림. 주소로 된 사진은 짧으니 그대로 둔다
Future<String> smallPhoto(String image) async {
  if (!image.startsWith('data:image/') || image.length < 60000) return image;
  try {
    final frame = await _decode(image, 240);
    final png = await frame.toByteData(format: ui.ImageByteFormat.png);
    frame.dispose();
    if (png == null) return image;
    // 스티커 표시는 그대로 이어받는다 (흰 테두리를 두 번 두르지 않게)
    final mark = isSticker(image) ? ';sticker=1' : '';
    final small =
        'data:image/png$mark;base64,${base64Encode(png.buffer.asUint8List())}';
    return small.length < image.length ? small : image;
  } catch (_) {
    return image;
  }
}

Future<ui.Image> _decode(String image, int? side) async {
  final bytes = base64Decode(image.substring(image.indexOf(',') + 1));
  final codec = await ui.instantiateImageCodecWithSize(
    await ui.ImmutableBuffer.fromUint8List(bytes),
    getTargetSize: (w, h) {
      final scale = side == null ? 1.0 : math.min(1.0, side / math.max(w, h));
      return ui.TargetImageSize(
        width: math.max(1, (w * scale).round()),
        height: math.max(1, (h * scale).round()),
      );
    },
  );
  final frame = (await codec.getNextFrame()).image;
  codec.dispose();
  return frame;
}
