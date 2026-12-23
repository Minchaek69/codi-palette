// 링크 → 사진 · 이름 · 색. Pinterest 핀은 공개 위젯 API로, 쇼핑몰 같은 페이지는 og:image로 찾는다.
// 로그인 · API 키가 필요 없고, 공개된 것만 된다. 우리 데이터는 계속 json-server에만 저장한다.
import 'dart:convert';

import 'package:http/http.dart' as http;

/// 링크에서 찾은 사진. 이름(title)과 색(color, '#RRGGBB')은 모르면 ''
typedef LinkPhoto = ({String image, String title, String color});

/// 읽은 웹페이지. 주소가 이미지 파일이면 isImage가 true이고 html은 ''
typedef WebPage = ({Uri url, bool isImage, String html});

class PinRepository {
  PinRepository({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;
  static const _timeout = Duration(seconds: 8);
  static final _pinPath = RegExp(r'/pin/(?:[^/]*--)?(\d+)');
  static final _imagePath = RegExp(
    r'\.(jpe?g|png|webp|gif|avif|bmp)(?![a-z0-9])',
    caseSensitive: false,
  );
  static const _pageHint = FormatException(
    '이 페이지에서는 사진을 가져올 수 없어요. 사진을 길게(또는 오른쪽) 눌러 '
    '‘이미지 주소 복사’로 붙여 넣거나, 사진을 저장해서 올려 주세요.',
  );

  /// 안내 문구는 FormatException.message로 돌려준다 (화면이 그대로 보여 준다)
  Future<LinkPhoto> resolve(String link) async {
    var uri = Uri.tryParse(link.trim());
    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      throw const FormatException('https://로 시작하는 링크를 붙여 넣으세요.');
    }
    if (uri.host == 'pin.it') uri = await _expand(uri);
    if (_isPinterest(uri.host)) return _pin(uri);
    // 일반 이미지 주소는 요청 없이 그대로 쓴다 → 웹의 CORS에 막히지 않는다
    if (_imagePath.hasMatch(uri.path)) return _photo('$uri');
    return _page(uri);
  }

  static LinkPhoto _photo(
    String image, {
    String title = '',
    String color = '',
  }) => (image: image, title: title, color: color);

  // ── Pinterest ──
  Future<LinkPhoto> _pin(Uri uri) async {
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
    final found = res.statusCode == 200
        ? _pinPhoto(jsonDecode(utf8.decode(res.bodyBytes)))
        : null;
    if (found == null) {
      throw const FormatException('핀의 사진을 찾지 못했습니다. 공개된 핀인지 확인하세요.');
    }
    return found;
  }

  static bool _isPinterest(String host) =>
      RegExp(r'(^|\.)pinterest\.[a-z.]+$').hasMatch(host);

  static LinkPhoto? _pinPhoto(Object? json) {
    if (json case {
      'data': [{'images': final Map images} && final Map pin, ...],
    }) {
      final (title, color) = (pin['description'], pin['dominant_color']);
      for (final size in ['564x', '237x', '236x']) {
        if (images[size] case {
          'url': final String url,
        } when url.startsWith('https://')) {
          return _photo(
            url,
            title: title is String ? oneLine(title) : '',
            color:
                color is String && RegExp(r'^#[0-9a-fA-F]{6}$').hasMatch(color)
                ? color.toUpperCase()
                : '',
          );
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

  // ── 쇼핑몰 같은 웹페이지 ──
  Future<LinkPhoto> _page(Uri uri) async {
    try {
      final page = await _open(uri).timeout(_timeout);
      if (page != null) return page;
    } catch (_) {
      // 막힌 페이지(CORS) · 시간 초과 · 끊김 → 아래 안내로 이어진다
    }
    throw _pageHint;
  }

  Future<LinkPhoto?> _open(Uri uri) async {
    final page = await readPage(_client, uri);
    if (page == null) return null;
    if (page.isImage) return _photo('$uri');
    final meta = metaOf(page.html);
    final image = httpsImage(
      page.url,
      meta['og:image'] ?? meta['twitter:image'],
    );
    if (image == null) return null;
    final title = meta['og:title'] ?? '';
    // 옛 한글 인코딩(EUC-KR) 페이지는 글자가 깨지므로 이름을 비워 둔다
    return _photo(
      image,
      // '니트 | 쇼핑몰 이름'에서는 앞의 상품 이름만 쓴다
      title: title.contains('\uFFFD') ? '' : oneLine(title).split(' | ').first,
    );
  }
}

// ── 웹페이지 읽기 (link_product.dart도 같이 쓴다) ──

const _maxPage = 1024 * 1024; // 페이지는 앞쪽 1MB만 읽는다 (og 태그는 <head>에 있다)

/// 페이지를 읽는다. 없는 페이지 · 이미지도 글도 아닌 파일이면 null
Future<WebPage?> readPage(http.Client client, Uri uri) async {
  final res = await client.send(http.Request('GET', uri));
  if (res.statusCode != 200) return null;
  // 다른 주소로 옮겨졌으면 옮겨 간 페이지를 기준으로 상대 주소를 푼다
  final url = switch (res) {
    http.BaseResponseWithUrl(:final url) => url,
    _ => uri,
  };
  final type = res.headers['content-type'] ?? '';
  // 확장자가 없는 이미지 주소 (svg는 Flutter가 그리지 못한다)
  if (type.startsWith('image/') && !type.contains('svg')) {
    return (url: url, isImage: true, html: '');
  }
  if (!type.contains('html')) return null;

  final bytes = <int>[];
  await for (final chunk in res.stream) {
    bytes.addAll(chunk);
    if (bytes.length >= _maxPage) break;
  }
  final html = utf8.decode(bytes, allowMalformed: true);
  return (url: url, isImage: false, html: html);
}

/// 페이지에 적힌 사진 주소 → https 주소. 쓸 수 없으면 null
String? httpsImage(Uri page, String? src) {
  if (src == null || src.isEmpty) return null;
  try {
    final image = page.resolve(src);
    final secure = image.isScheme('http')
        ? image.replace(scheme: 'https')
        : image;
    return secure.isScheme('https') && secure.host.isNotEmpty
        ? '$secure'
        : null;
  } on FormatException {
    return null; // 주소가 아닌 글자
  }
}

final _metaTag = RegExp(
  r'''<meta\b(?:"[^"]*"|'[^']*'|[^>"'])*>''',
  caseSensitive: false,
);
final _attribute = RegExp(
  r'''([\w:-]+)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s>"']+))''',
);

/// `<meta property="og:image" content="…">` → {'og:image': '…'} (속성 순서 · 따옴표는 달라도 된다)
Map<String, String> metaOf(String html) => {
  for (final MapEntry(:key, :value) in metaListOf(html).entries)
    key: value.first,
};

/// og:image처럼 여러 번 적힌 태그까지 모두, 적힌 순서대로
Map<String, List<String>> metaListOf(String html) {
  final found = <String, List<String>>{};
  for (final tag in _metaTag.allMatches(html)) {
    final a = {
      for (final m in _attribute.allMatches(tag[0]!))
        m[1]!.toLowerCase(): m[2] ?? m[3] ?? m[4] ?? '',
    };
    final key = (a['property'] ?? a['name'])?.toLowerCase();
    final content = unescapeHtml(a['content'] ?? '').trim();
    if (key != null && content.isNotEmpty) {
      (found[key] ??= []).add(content);
    }
  }
  return found;
}

/// HTML에서 쓰는 &amp; · &#39; 같은 표시를 원래 글자로
String unescapeHtml(String s) => s.replaceAllMapped(
  RegExp(r'&(?:#(\d{1,7})|#[xX]([0-9a-fA-F]{1,6})|(\w+));'),
  (m) {
    const names = {
      'amp': '&',
      'quot': '"',
      'apos': "'",
      'lt': '<',
      'gt': '>',
      'nbsp': ' ',
    };
    if (m[3] != null) return names[m[3]] ?? m[0]!;
    final code = m[1] != null ? int.parse(m[1]!) : int.parse(m[2]!, radix: 16);
    return code <= 0x10FFFF ? String.fromCharCode(code) : m[0]!;
  },
);

String oneLine(String s) => s.replaceAll(RegExp(r'\s+'), ' ').trim();
