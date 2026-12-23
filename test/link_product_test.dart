// 상품 링크 읽기 테스트 — 가짜 http로 페이지를 돌려주고 사진 · 이름 · 가격 · 가게를 확인한다.
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:codi_palette/data/link_opener.dart';
import 'package:codi_palette/data/link_product.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _link = 'https://shop.example.com/goods/7';

/// 어떤 주소든 [head]가 든 페이지를 돌려주는 가게
LinkProductRepository _shop(
  String head, {
  int status = 200,
  String type = 'text/html; charset=utf-8',
  String html = '<html>',
  List<Uri>? asked,
}) => LinkProductRepository(
  client: MockClient((request) async {
    asked?.add(request.url);
    return http.Response.bytes(
      utf8.encode('$html<head>$head</head></html>'),
      status,
      headers: {'content-type': type},
    );
  }),
);

String _ld(String json) => '<script type="application/ld+json">$json</script>';

Matcher _blocked({String? link, String? shop, String? title}) => throwsA(
  isA<LinkBlocked>()
      .having((e) => e.link, 'link', link ?? _link)
      .having((e) => e.shop, 'shop', shop ?? 'shop.example.com')
      .having((e) => e.found.title, 'title', title ?? '')
      .having((e) => e.found.image, 'image', '')
      .having((e) => e.message, 'message', contains('캡처')),
);

void main() {
  test('JSON-LD 상품: 사진 · 이름 · 가격 · 가게', () async {
    final found = await _shop(
      '<meta property="og:site_name" content="톤온톤">'
      '<meta property="og:image" content="https://cdn.example.com/banner.jpg">'
      '<meta property="og:title" content="톤온톤 겨울 세일">'
      '${_ld('{"@type":"Product","name":"울 니트 &amp; 머플러","image":["/img/a.jpg","/img/b.jpg"],'
      '"offers":{"@type":"Offer","price":39000,"priceCurrency":"KRW"}}')}',
    ).find(_link);
    expect(found, (
      link: _link,
      image: 'https://shop.example.com/img/a.jpg',
      title: '울 니트 & 머플러',
      color: '',
      price: '39,000원',
      shop: '톤온톤',
    ));
  });

  test('JSON-LD의 여러 모양과 깨진 JSON을 견딘다', () async {
    const product =
        '"@type":["Product","Thing"],"name":"코트","image":{"url":"https://c.kr/a.jpg"}';
    for (final (json, price) in [
      ('{"@graph":[{"@type":"WebPage"},{$product}]}', ''),
      ('[{"@type":"BreadcrumbList"},{$product}]', ''),
      (
        '{$product,"offers":[{"@type":"Offer"},{"price":"129.50","priceCurrency":"USD"}]}',
        r'$129.50',
      ),
      (
        '{$product,"offers":{"@type":"AggregateOffer","lowPrice":"59000.00","priceCurrency":"KRW"}}',
        '59,000원',
      ),
      (
        '{$product,"offers":{"priceSpecification":[{"price":3990,"priceCurrency":"JPY"}]}}',
        '¥3,990',
      ),
      // 줄바꿈이 섞이고 쉼표가 남은 JSON
      ('{$product,"description":"따뜻한\n코트",}', ''),
      (
        '{"@type":"ProductGroup","name":"코트","hasVariant":[{"@type":"Product",'
            '"image":"https://c.kr/a.jpg","offers":{"price":1,"priceCurrency":"EUR"}}]}',
        '€1',
      ),
    ]) {
      // 앞에 못 읽는 JSON이 있어도 다음 것을 읽는다
      final found = await _shop('${_ld('{oops')}${_ld(json)}').find(_link);
      expect(found.title, '코트', reason: json);
      expect(found.image, 'https://c.kr/a.jpg', reason: json);
      expect(found.price, price, reason: json);
    }
  });

  test('사진이 여러 장이면 옷만 놓고 찍은 첫 사진을 고른다', () async {
    final worn = await _photo(worn: true), flat = await _photo(worn: false);
    Future<String> pick(List<String> images, {String og = ''}) async {
      final repo = LinkProductRepository(
        client: MockClient((request) async {
          final name = request.url.path;
          if (name.contains('flat') || name.contains('logo')) {
            return http.Response.bytes(flat, 200);
          }
          if (name.contains('worn')) return http.Response.bytes(worn, 200);
          if (name.contains('.jpg')) return http.Response('', 403);
          return http.Response(
            '<head>$og${_ld('{"@type":"Product","name":"coat","image":${jsonEncode(images)}}')}</head>',
            200,
            headers: {'content-type': 'text/html'},
          );
        }),
      );
      return (await repo.find(_link)).image.split('/').last;
    }

    expect(await pick(['/worn1.jpg', '/worn2.jpg', '/flat1.jpg']), 'flat1.jpg');
    expect(await pick(['/flat1.jpg', '/flat2.jpg']), 'flat1.jpg');
    // 모델 사진뿐이거나, 사진을 받지 못하면(웹의 CORS) 대표 사진 그대로
    expect(await pick(['/worn1.jpg', '/worn2.jpg']), 'worn1.jpg');
    expect(await pick(['/a.jpg', '/b.jpg']), 'a.jpg');
    // og:image가 여러 개여도 살펴보고, 가게 로고는 고르지 않는다
    const og =
        '<meta property="og:image" content="/logo.jpg">'
        '<meta property="og:image" content="/flat9.jpg">';
    expect(await pick(['/worn1.jpg'], og: og), 'flat9.jpg');
    // 빈 칸이 앞에 있어도 다음 사진을 읽는다
    expect(await pick(['', '/worn1.jpg']), 'worn1.jpg');
  });

  test('가격: 범위는 첫 값, 유럽식 자릿수, 헷갈리면 비운다', () {
    for (final (amount, currency, price) in [
      ('9,000원 ~ 9,900원', 'KRW', '9,000원'),
      ('9,000 ~ 9,900', 'KRW', '9,000원'),
      ('9000-9900', 'KRW', '9,000원'),
      ('30% 39,000원', null, '39,000원'),
      ('1.299,00', 'EUR', '€1,299'),
      ('1.299,50 €', 'EUR', '€1,299.50'),
      ('1 299,00', 'EUR', '€1,299'),
      ('1,299.50', 'USD', r'$1,299.50'),
      ('1.299.000', 'KRW', '1,299,000원'),
      ('1,299,000', 'KRW', '1,299,000원'),
      ('59000.0000', 'KRW', '59,000원'),
      ('39.95', 'USD', r'$39.95'),
      (129.5, 'USD', r'$129.50'),
      (39000, 'KRW', '39,000원'),
      // 1299인지 1.299인지, 얼마인지 알 수 없다
      ('1.299', 'EUR', ''),
      ('1,29,00', 'EUR', ''),
      ('3만 9천원', 'KRW', ''),
      ('문의', 'KRW', ''),
      (null, 'KRW', ''),
    ]) {
      expect(
        LinkProductRepository.priceText(amount, currency),
        price,
        reason: '$amount',
      );
    }
  });

  test('추천 상품 목록은 이 페이지의 상품으로 읽지 않는다', () async {
    final found = await _shop(
      '<meta property="og:image" content="https://c.kr/mine.jpg">'
      '${_ld('{"@type":"ItemList","itemListElement":[{"@type":"Product","image":"https://c.kr/other.jpg"}]}')}',
    ).find(_link);
    expect(found.image, 'https://c.kr/mine.jpg');
  });

  test('og 태그만 있는 페이지: 가격과 이름 다듬기', () async {
    const image = '<meta property="og:image" content="https://c.kr/a.jpg">';
    for (final (tags, price) in [
      (
        '<meta property="product:price:amount" content="39000">'
            '<meta property="product:price:currency" content="KRW">',
        '39,000원',
      ),
      // 할인가가 있으면 할인가
      (
        '<meta property="product:price:amount" content="50000">'
            '<meta property="product:sale_price:amount" content="29,900">'
            '<meta property="product:sale_price:currency" content="KRW">',
        '29,900원',
      ),
      ('<meta property="og:price:amount" content="₩ 12,000">', '12,000원'),
      (
        '<meta property="og:price:amount" content="39,95">'
            '<meta property="og:price:currency" content="EUR">',
        '€39.95',
      ),
      ('<meta property="product:price:amount" content="0">', ''),
      ('<meta property="product:price:amount" content="문의">', ''),
    ]) {
      expect((await _shop('$image$tags').find(_link)).price, price);
    }
    // 통화가 없으면 한국어 페이지만 원으로 본다
    const bare = '$image<meta property="og:price:amount" content="8900">';
    expect((await _shop(bare).find(_link)).price, '8,900');
    final korean = _shop(bare, html: '<html lang="ko">');
    expect((await korean.find(_link)).price, '8,900원');

    for (final (title, name) in [
      ('울 니트 | 톤온톤', '울 니트'),
      ('울 니트 - 톤온톤', '울 니트'),
      ('[톤온톤] 울 니트', '울 니트'),
      ('톤온톤', '톤온톤'),
    ]) {
      final found = await _shop(
        '$image<meta property="og:site_name" content="톤온톤">'
        '<meta property="og:title" content="$title">',
      ).find(_link);
      expect(found.title, name);
    }
  });

  test('공유 글에서 링크를 찾는다', () {
    for (final (text, link) in [
      ('[무신사] 울 니트\nhttps://www.musinsa.com/products/1', null),
      ('이거 봐! (https://www.musinsa.com/products/1).', null),
      ('http://www.musinsa.com/products/1', null),
      ('www.musinsa.com/products/1', null),
      (
        'https://a.kr/p/니트?utm_source=app&x=1 어때',
        Uri.parse('https://a.kr/p/니트?utm_source=app&x=1').toString(),
      ),
    ]) {
      expect(
        '${LinkProductRepository.linkIn(text)}',
        link ?? 'https://www.musinsa.com/products/1',
        reason: text,
      );
    }
    for (final text in ['', '울 니트', '3.5만원/세일', 'me@a.kr', 'https://']) {
      expect(LinkProductRepository.linkIn(text), isNull, reason: text);
    }
  });

  test('막힌 페이지: 캡처를 권하고, 링크 · 가게 · 공유 글의 이름은 남긴다', () async {
    await expectLater(_shop('', status: 403).find(_link), _blocked());
    await expectLater(_shop('<title>x</title>').find(_link), _blocked());
    final cors = LinkProductRepository(
      client: MockClient((_) async => throw http.ClientException('CORS')),
    );
    await expectLater(
      cors.find('[무신사] 울 니트 블랙 https://www.musinsa.com/products/1'),
      _blocked(
        link: 'https://www.musinsa.com/products/1',
        shop: '무신사',
        title: '울 니트 블랙',
      ),
    );
    await expectLater(
      cors.find('그냥 글'),
      throwsA(allOf(isFormatException, isNot(isA<LinkBlocked>()))),
    );
    // 사진은 없어도 가격을 읽었으면 남긴다
    await expectLater(
      _shop(
        _ld(
          '{"@type":"Product","name":"코트","offers":{"price":5,"priceCurrency":"KRW"}}',
        ),
      ).find(_link),
      throwsA(
        isA<LinkBlocked>()
            .having((e) => e.found.price, 'price', '5원')
            .having((e) => e.found.title, 'title', '코트'),
      ),
    );
  });

  test('내려간 상품이 목록 화면으로 넘어가면 그 사진을 쓰지 않는다', () async {
    Future<LinkProduct> open(String to, String head, [String link = _link]) =>
        LinkProductRepository(
          client: _Moved(Uri.parse(to), '<html><head>$head</head></html>'),
        ).find(link);
    const image = '<meta property="og:image" content="https://c.kr/logo.jpg">';
    await expectLater(open('https://shop.example.com/', image), _blocked());
    await expectLater(open('https://shop.example.com/list', image), _blocked());
    // m. · 맨 주소 → www. 로 옮기며 첫 화면 · 목록으로 보내도 같은 가게다
    const mobile = 'https://m.shop.co.kr/product/123';
    for (final link in [mobile, 'https://shop.co.kr/product/123']) {
      for (final to in [
        'https://www.shop.co.kr/',
        'https://www.shop.co.kr/x',
      ]) {
        await expectLater(
          open(to, image, link),
          _blocked(link: link, shop: 'shop.co.kr'),
          reason: '$link → $to',
        );
      }
    }
    await expectLater(
      open('https://www.shop.co.kr/login?next=/product/123', image, mobile),
      _blocked(link: mobile, shop: 'shop.co.kr'),
    );
    // 짧은 링크가 첫 화면으로 가도 상품이 아니다
    const short = 'https://link.example.net/ab12';
    await expectLater(
      open('https://www.shop.co.kr/', image, short),
      _blocked(link: short, shop: 'link.example.net'),
    );
    // 같은 상품의 PC 화면은 받는다
    for (final to in [
      'https://www.shop.co.kr/product/123',
      'https://www.shop.co.kr/detail?no=123',
    ]) {
      expect((await open(to, image, mobile)).link, to);
    }
    // 가격이 있으면 상품 페이지다
    const price = '<meta property="product:price:amount" content="9000">';
    expect(
      (await open('https://www.shop.co.kr/', '$image$price', mobile)).price,
      '9,000원',
    );
    // 짧은 링크 → 다른 주소의 상품 페이지는 옮겨 간 주소를 저장한다
    const long = 'https://www.example.com/products/knit-7';
    expect((await open(long, image)).link, long);
  });

  test('이미지 주소는 요청 없이 사진으로만 쓴다', () async {
    final asked = <Uri>[];
    final found = await _shop('', asked: asked).find('https://c.kr/a.webp?w=9');
    expect(found.image, 'https://c.kr/a.webp?w=9');
    expect(found.link, '');
    expect(asked, isEmpty);
    // 확장자가 없어도 이미지면 같다
    final plain = await _shop('', type: 'image/jpeg').find(_link);
    expect((plain.image, plain.link), (_link, ''));
  });

  test('Pinterest 핀도 되고, 없는 핀은 링크를 남긴다', () async {
    final pins = LinkProductRepository(
      client: MockClient(
        (request) async => http.Response(
          jsonEncode({
            'data': [
              if (request.url.queryParameters['pin_ids'] == '42')
                {
                  'description': 'Beige knit',
                  'dominant_color': '#e77b60',
                  'images': {
                    '564x': {'url': 'https://i.pinimg.com/564x/a.jpg'},
                  },
                },
            ],
          }),
          200,
        ),
      ),
    );
    const link = 'https://www.pinterest.com/pin/42/';
    expect(await pins.find(link), (
      link: link,
      image: 'https://i.pinimg.com/564x/a.jpg',
      title: 'Beige knit',
      color: '#E77B60',
      price: '',
      shop: 'Pinterest',
    ));
    await expectLater(
      pins.find('https://www.pinterest.com/pin/7/'),
      throwsA(isA<LinkBlocked>().having((e) => e.shop, 'shop', 'Pinterest')),
    );
  });

  testWidgets('상품 페이지 열기: https만, 못 열면 false', (tester) async {
    const channel = MethodChannel('codi_palette/link');
    final messenger = tester.binding.defaultBinaryMessenger;
    final asked = <Object?>[];
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    messenger.setMockMethodCallHandler(channel, (call) async {
      asked.add(call.arguments);
      if ('${call.arguments}'.contains('broken')) {
        throw PlatformException(code: 'x');
      }
      return true;
    });
    expect(await openLink(_link), isTrue);
    expect(await openLink('https://broken.kr/'), isFalse);
    expect(await openLink('http://a.kr/'), isFalse);
    expect(await openLink('tel:119'), isFalse);
    expect(asked, [_link, 'https://broken.kr/']);
    messenger.setMockMethodCallHandler(
      channel,
      (_) async => throw MissingPluginException(),
    );
    expect(await openLink(_link), isFalse); // 여는 코드가 없는 기기
  });
}

/// 회색 바탕의 옷만 놓은 사진, 또는(worn) 아래가 잘린 사람처럼 변에 닿은 사진
Future<List<int>> _photo({required bool worn}) async {
  final recorder = ui.PictureRecorder();
  final c = ui.Canvas(recorder)
    ..drawColor(const ui.Color(0xFFE6E6E6), ui.BlendMode.src);
  final low = worn ? 500.0 : 400.0;
  final body = ui.Path()
    ..addPolygon([
      const ui.Offset(150, 60),
      const ui.Offset(250, 60),
      const ui.Offset(350, 230),
      const ui.Offset(290, 260),
      ui.Offset(280, low),
      ui.Offset(120, low),
      const ui.Offset(110, 260),
      const ui.Offset(50, 230),
    ], true);
  c.drawPath(body, ui.Paint()..color = const ui.Color(0xFF34405A));
  final image = await recorder.endRecording().toImage(400, 500);
  final png = await image.toByteData(format: ui.ImageByteFormat.png);
  return png!.buffer.asUint8List();
}

/// 어떤 주소를 물어도 [to]로 옮겨진 페이지를 준다
class _Moved extends http.BaseClient {
  _Moved(this.to, this.html);
  final Uri to;
  final String html;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async =>
      _MovedResponse(to, Stream.value(utf8.encode(html)));
}

class _MovedResponse extends http.StreamedResponse
    implements http.BaseResponseWithUrl {
  _MovedResponse(this.url, Stream<List<int>> body)
    : super(body, 200, headers: {'content-type': 'text/html'});
  @override
  final Uri url;
}
