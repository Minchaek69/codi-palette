// 상품 링크 → 사진 · 이름 · 색 · 가격 · 가게. 페이지에 공개로 적힌 정보(JSON-LD · og 태그)만 읽는다.
// 다른 서버를 거치지 않으므로, 막아 둔 쇼핑몰(웹의 CORS · 로그인)은 캡처로 넣도록 안내한다.
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'photo_pieces.dart' show isPlainShot;
import 'pin_repository.dart';

/// 링크에서 찾은 상품. 모르는 칸은 ''. link는 상품 페이지(https)이고, 이미지 파일 주소를 넣었으면 ''
typedef LinkProduct = ({
  String link,
  String image,
  String title,
  String color,
  String price,
  String shop,
});

/// 사진을 가져오지 못한 링크. 그래도 [found]의 링크 · 가게(알면 이름 · 가격)는 캡처와 함께 저장할 수 있다
class LinkBlocked implements FormatException {
  const LinkBlocked(this.found, [this._why]);

  /// image만 ''인 상품
  final LinkProduct found;
  final String? _why;

  String get link => found.link;
  String get shop => found.shop;

  @override
  String get message =>
      _why ?? '$shop에서는 사진을 바로 가져올 수 없어요. 상품 화면을 캡처해서 올려 주세요. 링크는 함께 저장해 둘게요.';
  @override
  int? get offset => null;
  @override
  Object? get source => link;
  @override
  String toString() => message;
}

class LinkProductRepository {
  LinkProductRepository({http.Client? client})
    : this._(client ?? http.Client());
  LinkProductRepository._(this._client)
    : _pins = PinRepository(client: _client);

  final http.Client _client;
  final PinRepository _pins;
  static const _timeout = Duration(seconds: 8);
  static final _links = RegExp(r'https?://[^\s<>"]+', caseSensitive: false);
  // 'www.musinsa.com/products/1'처럼 https:// 없이 복사한 주소
  static final _bare = RegExp(
    r'(?<![\w@.])(?:[a-z0-9-]+\.)+[a-z]{2,}/[^\s<>"]+',
    caseSensitive: false,
  );

  /// [text]는 링크만 있어도, 쇼핑몰 앱의 공유 글('[무신사] 상품 https://…')이어도 된다.
  /// 링크가 없으면 FormatException, 사진을 못 가져오면 [LinkBlocked]
  Future<LinkProduct> find(String text) async {
    final uri = linkIn(text);
    if (uri == null) {
      throw const FormatException('https://로 시작하는 상품 링크를 붙여 넣어 주세요.');
    }
    final known = (
      link: '$uri',
      image: '',
      title: _titleIn(text),
      color: '',
      price: '',
      shop: _hostName(uri),
    );
    if (RegExp(r'^pin\.it$|(^|\.)pinterest\.[a-z.]+$').hasMatch(uri.host)) {
      return _pin(known);
    }
    LinkProduct found = known;
    try {
      // 이미지 주소는 요청 없이 그대로 쓴다 → 웹의 CORS에 막히지 않는다
      if (_imageFile.hasMatch(uri.path)) return _imageOnly(known, uri);
      final page = await readPage(_client, uri).timeout(_timeout);
      if (page != null && page.isImage) return _imageOnly(known, uri);
      if (page != null) {
        final (read, images) = _read(page, known);
        if (!_movedAway(uri, page.url) || read.price.isNotEmpty) {
          found = images.length < 2
              ? read
              : _withImage(read, await _bestShot(images));
        }
      }
    } catch (_) {
      // 막힌 페이지(CORS) · 시간 초과 · 끊김 → 아래 안내로 이어진다
    }
    if (found.image.isEmpty) throw LinkBlocked(found);
    return found;
  }

  static final _imageFile = RegExp(
    r'\.(jpe?g|png|webp|gif|avif|bmp)$',
    caseSensitive: false,
  );

  /// 글 안의 첫 링크 (http는 https로 바꾼다). 없으면 null
  static Uri? linkIn(String text) {
    final found = _links.firstMatch(text)?[0] ?? _bare.firstMatch(text)?[0];
    if (found == null) return null;
    // 글의 마침표 · 닫는 괄호가 주소에 붙어 온다
    var link = found.replaceFirst(RegExp(r'''[.,!?'”’…]+$'''), '');
    if (link.endsWith(')') && !link.contains('(')) {
      link = link.substring(0, link.length - 1);
    }
    link = link.replaceFirst(RegExp('^http://', caseSensitive: false), '');
    final uri = Uri.tryParse(
      link.toLowerCase().startsWith('https://') ? link : 'https://$link',
    );
    return uri == null || !uri.host.contains('.') ? null : uri;
  }

  /// 공유 글에서 링크와 '[무신사]' 같은 머리말을 뺀 나머지 첫 줄 = 상품 이름
  static String _titleIn(String text) {
    final rest = text.replaceAll(_links, '\n').replaceAll(_bare, '\n');
    for (final line in rest.split('\n')) {
      final title = oneLine(line.replaceAll(RegExp(r'^\s*\[[^\]]*\]'), ''));
      if (RegExp(r'[\p{L}]{2}', unicode: true).hasMatch(title)) return title;
    }
    return '';
  }

  // 자주 쓰는 가게는 주소 대신 이름으로 보여 준다
  static const _shops = {
    'musinsa.com': '무신사',
    'musinsa.onelink.me': '무신사',
    '29cm.co.kr': '29CM',
    'zigzag.kr': '지그재그',
    'a-bly.com': '에이블리',
    'wconcept.co.kr': 'W컨셉',
    'smartstore.naver.com': '네이버 스마트스토어',
    'ssfshop.com': 'SSF SHOP',
    'coupang.com': '쿠팡',
    'uniqlo.com': '유니클로',
    'zara.com': 'ZARA',
    'hm.com': 'H&M',
    'kream.co.kr': 'KREAM',
  };

  static String _hostName(Uri uri) {
    final host = uri.host.toLowerCase();
    for (final MapEntry(:key, :value) in _shops.entries) {
      if (host == key || host.endsWith('.$key')) return value;
    }
    return _bareHost(uri);
  }

  /// 상품 사진 여러 장 가운데 스티커로 잘 오려질 것: 옷만 놓고 찍은 첫 사진. 없으면(모델 사진뿐이거나
  /// 웹에서 사진을 받지 못하면) 맨 앞의 대표 사진
  Future<String> _bestShot(List<String> images) async {
    Future<bool> plain(String image) => isPlainShot(image, client: _client);
    try {
      return await () async {
        if (await plain(images.first)) return images.first;
        final rest = [
          for (final image in images.skip(1).take(_mostShots - 1))
            if (!image.toLowerCase().contains('logo')) image,
        ];
        final good = await Future.wait(rest.map(plain));
        final at = good.indexOf(true);
        return at < 0 ? images.first : rest[at];
      }().timeout(_timeout);
    } on TimeoutException {
      return images.first;
    }
  }

  static const _mostShots = 10; // 사진을 이만큼까지만 받아 본다

  static LinkProduct _withImage(LinkProduct p, String image) => (
    link: p.link,
    image: image,
    title: p.title,
    color: p.color,
    price: p.price,
    shop: p.shop,
  );

  static LinkProduct _imageOnly(LinkProduct known, Uri image) => (
    link: '',
    image: '$image',
    title: known.title,
    color: '',
    price: '',
    shop: known.shop,
  );

  /// 같은 가게의 다른 화면(첫 화면 · 목록 · 로그인)으로 보냈나 = 내려간 상품이거나 막혔다.
  /// 옮겨 간 곳에 가격이 있으면 상품 페이지로 본다
  static bool _movedAway(Uri asked, Uri got) {
    bool isFront(Uri u) => u.pathSegments.every((s) => s.isEmpty);
    if (isFront(asked)) return false;
    if (isFront(got)) return true; // 짧은 링크여도 첫 화면은 상품이 아니다
    if (_bareHost(asked) != _bareHost(got) || asked.path == got.path) {
      return false;
    }
    // 상품 번호가 새 주소에도 있으면 (/goods/7 → /detail?no=7) 같은 상품이다
    final last = asked.pathSegments.lastWhere((s) => s.isNotEmpty);
    return !got.path.contains(last) && !got.queryParameters.containsValue(last);
  }

  /// m.shop.kr · www.shop.kr은 같은 가게다
  static String _bareHost(Uri u) =>
      u.host.toLowerCase().replaceFirst(RegExp(r'^(www|m|mobile)\.'), '');

  Future<LinkProduct> _pin(LinkProduct known) async {
    final LinkProduct pin = (
      link: known.link,
      image: '',
      title: known.title,
      color: '',
      price: '',
      shop: 'Pinterest',
    );
    try {
      final photo = await _pins.resolve(known.link);
      return (
        link: pin.link,
        image: photo.image,
        title: photo.title.isEmpty ? pin.title : photo.title,
        color: photo.color,
        price: '',
        shop: pin.shop,
      );
    } on FormatException catch (e) {
      throw LinkBlocked(pin, e.message);
    } catch (_) {
      throw LinkBlocked(pin); // 끊김 · 시간 초과
    }
  }

  // ── 페이지에서 읽기 ──

  /// 읽은 상품과, 페이지에 적힌 상품 사진 전부 (앞의 것이 대표 사진)
  static (LinkProduct, List<String>) _read(WebPage page, LinkProduct known) {
    final all = metaListOf(page.html);
    final meta = metaOf(page.html);
    final product = _productIn(page.html);
    final offer = product == null ? null : _offerIn(product['offers']);

    // 옛 한글 인코딩(EUC-KR) 페이지는 글자가 깨지므로 쓰지 않는다
    String clean(Object? s) => s is String && !s.contains('\uFFFD')
        ? oneLine(unescapeHtml(unescapeHtml(s)))
        : '';
    String first(Iterable<String> all) =>
        all.firstWhere((s) => s.isNotEmpty, orElse: () => '');

    final site = clean(meta['og:site_name']);
    final amounts = [
      (offer?.price, offer?.currency),
      for (final p in ['product:sale_price', 'product:price', 'og:price']) ...[
        (meta['$p:amount'], meta['$p:currency']),
        (meta[p], meta['$p:currency']),
      ],
    ];
    final images = {
      for (final src in [
        ..._imagesIn(product?['image']),
        ...?all['og:image'] ?? all['twitter:image'],
      ])
        // 'https://img.shop.kr'처럼 가게 주소만 적힌 것은 사진이 아니다
        if (httpsImage(page.url, src) case final String image
            when Uri.parse(image).path.length > 1)
          image,
    }.toList();
    final found = (
      link: page.url.isScheme('https') ? '${page.url}' : known.link,
      image: images.firstOrNull ?? '',
      title: first([
        clean(product?['name']),
        _withoutShop(clean(meta['og:title']), site),
        known.title,
      ]),
      color: '',
      price: first([
        for (final (amount, currency) in amounts)
          priceText(amount, currency, korean: _isKorean(page, meta)),
      ]),
      shop: site.isEmpty ? _hostName(page.url) : site,
    );
    return (found, images);
  }

  static bool _isKorean(WebPage page, Map<String, String> meta) =>
      page.url.host.endsWith('.kr') ||
      (meta['og:locale'] ?? '').toLowerCase().startsWith('ko') ||
      RegExp(
        r'''<html\b[^>]*\blang\s*=\s*["']?ko''',
        caseSensitive: false,
      ).hasMatch(page.html);

  /// '[가게] 울 니트 | 가게' → '울 니트'
  static String _withoutShop(String title, String site) {
    var name = title.split(RegExp(r'\s\|\s')).first.trim();
    if (site.isEmpty) return name;
    final shop = RegExp.escape(site);
    name = name
        .replaceFirst(
          RegExp('\\s*[-–—:|]\\s*$shop\$', caseSensitive: false),
          '',
        )
        .replaceFirst(
          RegExp('^(\\[$shop\\]|$shop\\s*[-–—:|])\\s*', caseSensitive: false),
          '',
        );
    return name.isEmpty ? title : name;
  }

  /// 숫자와 통화 → 화면에 그대로 쓸 가격. 통화가 없으면 한국 페이지는 원으로 본다. 0이거나 숫자가 아니면 ''
  static String priceText(
    Object? amount,
    Object? currency, {
    bool korean = false,
  }) {
    final value = amount is num ? amount.toDouble() : _numberIn('$amount');
    if (value == null || value <= 0 || value > 1e9) return '';
    var unit = currency is String ? currency.trim().toUpperCase() : '';
    if (unit.isEmpty && (korean || '$amount'.contains(RegExp('[원₩]')))) {
      unit = 'KRW';
    }
    final whole =
        unit == 'KRW' || unit == 'JPY' || value == value.roundToDouble();
    final [head, ...rest] = value.toStringAsFixed(whole ? 0 : 2).split('.');
    final text = [
      head.replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ','),
      ...rest,
    ].join('.');
    return switch (unit) {
      'KRW' || '원' => '$text원',
      'USD' => '\$$text',
      'JPY' => '¥$text',
      'EUR' => '€$text',
      'GBP' => '£$text',
      _ => '$text $unit'.trim(),
    };
  }

  /// 글의 첫 숫자 ('9,000원 ~ 9,900원' → 9000). 얼마인지 헷갈리면 null — 틀린 가격보다 빈칸이 낫다
  static double? _numberIn(String text) {
    // '30% 39,000원'의 할인율은 건너뛰고, '1 299,00'처럼 빈칸으로 자릿수를 나눈 것도 읽는다
    final m = RegExp(
      r'(\d{1,3}(?:[ \u00A0\u202F]\d{3})+(?!\d)(?:[.,]\d{1,2}(?!\d))?|\d[\d.,]*)(?!\d|\s*%)\s*([만천]?)',
    ).firstMatch(text);
    if (m == null || m[2]!.isNotEmpty) return null; // '3만 9천원'
    final s = m[1]!
        .replaceAll(RegExp(r'[ \u00A0\u202F]'), '')
        .replaceFirst(RegExp(r'[.,]+$'), '');
    for (final (mark, point) in [(',', '.'), ('.', ',')]) {
      final (k, d) = (RegExp.escape(mark), RegExp.escape(point));
      // 1,299,000 · 1,299.00 · 1.299,00
      if (RegExp('^\\d{1,3}($k\\d{3})+($d\\d{1,2})?\$').hasMatch(s)) {
        // 점 하나 뒤의 세 자리(1.299)는 천 단위인지 소수인지 알 수 없다
        if (mark == '.' && RegExp(r'^\d+\.\d{3}$').hasMatch(s)) return null;
        return double.parse(s.replaceAll(mark, '').replaceAll(point, '.'));
      }
    }
    // 39000 · 39.95 · 59000.0000 · 39,95
    return RegExp(r'^\d+(\.\d+|,\d{1,2})?$').hasMatch(s)
        ? double.parse(s.replaceAll(',', '.'))
        : null;
  }

  // ── JSON-LD: <script type="application/ld+json">{"@type":"Product",…}</script> ──

  static final _ldScript = RegExp(
    r'''<script\b[^>]*application/ld\+json[^>]*>([\s\S]*?)</script''',
    caseSensitive: false,
  );

  static Map? _productIn(String html) {
    for (final m in _ldScript.allMatches(html)) {
      final found = _findProduct(_decode(m[1]!), 0);
      if (found != null) return found;
    }
    return null;
  }

  /// 줄바꿈이 섞이거나 끝에 쉼표가 남은 JSON도 한 번 고쳐서 읽어 본다. 그래도 안 되면 null
  static Object? _decode(String raw) {
    final fixed = raw
        .replaceAll(
          RegExp(r'<!--|-->|/\*.*?\*/|//<!\[CDATA\[|//\]\]>|<!\[CDATA\[|\]\]>'),
          '',
        )
        .replaceAll(RegExp(r'[\u0000-\u001F]'), ' ')
        .replaceAllMapped(RegExp(r',(\s*[}\]])'), (m) => m[1]!);
    for (final text in [raw, fixed]) {
      try {
        return jsonDecode(text);
      } on FormatException {
        continue;
      }
    }
    return null;
  }

  /// 목록 · @graph 안까지 찾는다. 추천 상품 목록(ItemList)은 이 페이지의 상품이 아니라서 보지 않는다
  static Map? _findProduct(Object? json, int depth) {
    if (depth > 4) return null;
    if (json is List) {
      for (final one in json) {
        final found = _findProduct(one, depth + 1);
        if (found != null) return found;
      }
    }
    if (json is! Map) return null;
    final type = json['@type'];
    final types = type is List ? type : [type];
    if (types.any((t) => '$t'.split('/').last == 'Product')) return json;
    if (types.any((t) => '$t'.split('/').last == 'ProductGroup')) {
      // 색 · 사이즈별 상품 묶음: 묶음에 없는 사진 · 가격은 첫 상품에서 가져온다
      final one = _findProduct(json['hasVariant'], depth + 1);
      return {...?one, ...json};
    }
    return _findProduct(json['@graph'], depth + 1) ??
        _findProduct(json['mainEntity'], depth + 1);
  }

  /// 'a.jpg' · ['a.jpg', 'b.jpg'] · {url: 'a.jpg'} 안의 사진 주소 전부 (빈 칸은 건너뛴다)
  static List<String> _imagesIn(Object? image) => switch (image) {
    String() => [
      if (unescapeHtml(image).trim() case final src when src.isNotEmpty) src,
    ],
    List() => [for (final one in image) ..._imagesIn(one)],
    Map() => switch (_imagesIn(image['url'])) {
      [] => _imagesIn(image['contentUrl']),
      final found => found,
    },
    _ => const [],
  };

  static ({Object? price, Object? currency})? _offerIn(Object? offers) {
    if (offers is List) {
      for (final one in offers) {
        final found = _offerIn(one);
        if (found != null) return found;
      }
    }
    if (offers is! Map) return null;
    final price = offers['price'] ?? offers['lowPrice'];
    if (price is num || price is String && price.isNotEmpty) {
      return (price: price, currency: offers['priceCurrency']);
    }
    return _offerIn(offers['priceSpecification']) ?? _offerIn(offers['offers']);
  }
}
