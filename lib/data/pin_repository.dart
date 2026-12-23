// 이미지 링크 → 실제 이미지 주소. Pinterest 핀 링크면 공개 위젯 API로 사진 주소를 찾는다.
// 로그인 · API 키가 필요 없고, 공개된 핀만 된다. 우리 데이터는 계속 json-server에만 저장한다.
import 'dart:convert';

import 'package:http/http.dart' as http;

class PinRepository {
  PinRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _timeout = Duration(seconds: 8);
  static final _pinPath = RegExp(r'/pin/(?:[^/]*--)?(\d+)');

  /// 안내 문구는 FormatException.message로 돌려준다 (화면이 그대로 보여 준다)
  Future<String> resolveImage(String link) async {
    var uri = Uri.tryParse(link.trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw const FormatException('https://로 시작하는 링크를 붙여 넣으세요.');
    }
    if (uri.host == 'pin.it') uri = await _expand(uri);
    if (!_isPinterest(uri.host)) return '$uri'; // 일반 이미지 주소는 그대로 쓴다

    final id = _pinPath.firstMatch(uri.path)?.group(1);
    if (id == null) {
      throw const FormatException('핀 하나의 링크(pinterest.com/pin/숫자)를 붙여 넣으세요.');
    }
    final res = await _client
        .get(
          Uri.https('widgets.pinterest.com', '/v3/pidgets/pins/info/', {
            'pin_ids': id,
          }),
        )
        .timeout(_timeout);
    final url = res.statusCode == 200 ? _imageUrl(jsonDecode(res.body)) : null;
    if (url == null) {
      throw const FormatException('핀의 사진을 찾지 못했습니다. 공개된 핀인지 확인하세요.');
    }
    return url;
  }

  static bool _isPinterest(String host) =>
      RegExp(r'(^|\.)pinterest\.[a-z.]+$').hasMatch(host);

  static String? _imageUrl(Object? json) {
    if (json case {'data': [{'images': final Map images}, ...]}) {
      for (final size in ['564x', '237x', '236x']) {
        if (images[size] case {
          'url': final String url,
        } when url.startsWith('https://')) {
          return url;
        }
      }
    }
    return null;
  }

  /// 짧은 주소(pin.it)를 따라가 핀 주소를 찾는다. 웹 브라우저는 보안 규칙(CORS) 때문에 막힌다.
  Future<Uri> _expand(Uri uri) async {
    try {
      for (var i = 0; i < 5; i++) {
        final request = http.Request('GET', uri)..followRedirects = false;
        final res = await _client.send(request).timeout(_timeout);
        final next = res.headers['location'];
        if (next == null) break;
        uri = uri.resolve(next);
        if (_isPinterest(uri.host) && _pinPath.hasMatch(uri.path)) return uri;
      }
    } on http.ClientException {
      // 아래 안내로 이어진다
    }
    throw const FormatException(
      '짧은 링크를 열지 못했습니다. 핀을 연 뒤 주소창의 pinterest.com/pin/… 주소를 붙여 넣으세요.',
    );
  }
}
