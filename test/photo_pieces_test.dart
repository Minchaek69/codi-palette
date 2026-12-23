// 캡처에서 옷 찾기 테스트 — 진짜 옷 스티커(assets/closet)로 가짜 쇼핑 화면을 그려 확인한다.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui';

import 'package:codi_palette/data/photo_picker.dart';
import 'package:codi_palette/data/photo_pieces.dart';
import 'package:codi_palette/data/photo_sticker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

const _w = 738.0, _h = 1600.0; // 폰 캡처를 긴 변 1600으로 줄인 크기
const _white = Color(0xFFFFFFFF), _grey = Color(0xFFF1F0EE);

Future<Image> _load(List<int> bytes) async {
  final codec = await instantiateImageCodec(Uint8List.fromList(bytes));
  return (await codec.getNextFrame()).image;
}

Future<Image> _garment(String id) =>
    _load(File('assets/closet/$id.webp').readAsBytesSync());

Future<Image> _open(String data) => _load(base64Decode(data.split(',').last));

void _box(Canvas c, Rect r, Color color, [double round = 0]) => c.drawRRect(
  RRect.fromRectAndRadius(r, Radius.circular(round)),
  Paint()..color = color,
);

/// 글자 대신 글자 크기의 획을 늘어놓는다 (글꼴이 없어도 같은 그림이 나온다)
void _text(Canvas c, double x, double y, double width, [double size = 28]) {
  final ink = Paint()
    ..color = const Color(0xFF222222)
    ..strokeWidth = size / 9
    ..style = PaintingStyle.stroke;
  for (var at = x; at < x + width; at += size) {
    c.drawCircle(Offset(at + size * 0.35, y + size * 0.35), size * 0.22, ink);
    c.drawLine(
      Offset(at + size * 0.75, y),
      Offset(at + size * 0.75, y + size * 0.9),
      ink,
    );
  }
}

/// 방 · 모델 사진 대신 쓰는 어수선한 그림
void _busy(Canvas c, Rect area, [int bits = 900]) {
  final random = Random(3);
  c.save();
  c.clipRect(area);
  for (var i = 0; i < bits; i++) {
    final at = Offset(
      area.left + random.nextDouble() * area.width,
      area.top + random.nextDouble() * area.height,
    );
    final color = Color(0xFF000000 | random.nextInt(0xFFFFFF));
    _box(c, Rect.fromCenter(center: at, width: 70, height: 50), color);
  }
  c.restore();
}

/// [area] 안에 꽉 차게 그리고, 그린 자리를 돌려준다
Rect _put(Canvas c, Image im, Rect area) {
  final k = min(area.width / im.width, area.height / im.height);
  final to = Rect.fromCenter(
    center: area.center,
    width: im.width * k,
    height: im.height * k,
  );
  final from = Offset.zero & Size(im.width + 0.0, im.height + 0.0);
  c.drawImageRect(im, from, to, Paint()..filterQuality = FilterQuality.medium);
  return to;
}

/// 상태줄 · 메뉴 · 상품 설명 · 구매 버튼이 있는 화면을 그린다
Future<String> _screen(
  void Function(Canvas c) draw, {
  double infoAt = 940,
}) async {
  final recorder = PictureRecorder();
  final c = Canvas(recorder);
  _box(c, const Rect.fromLTWH(0, 0, _w, _h), _white);
  draw(c);
  _text(c, 40, 26, 90);
  _text(c, 40, 104, 200, 36);
  for (final (row, width) in [(0, 300.0), (1, 560.0), (2, 420.0), (3, 620.0)]) {
    _text(c, 36, infoAt + row * 46, width);
  }
  _box(c, const Rect.fromLTWH(0, 1470, _w, 1), const Color(0xFFE5E5E5));
  _box(c, const Rect.fromLTWH(120, 1484, 585, 84), const Color(0xFF111111), 42);
  return _png(recorder, _w, _h);
}

Future<String> _png(PictureRecorder recorder, double w, double h) async {
  final image = await recorder.endRecording().toImage(w.toInt(), h.toInt());
  final png = await image.toByteData(format: ImageByteFormat.png);
  return 'data:image/png;base64,${base64Encode(png!.buffer.asUint8List())}';
}

double _overlap(Rect a, Rect b) {
  final both = a.intersect(b);
  if (both.width <= 0 || both.height <= 0) return 0;
  final area = both.width * both.height;
  return area / (a.width * a.height + b.width * b.height - area);
}

/// 찾은 네모가 [want]와 하나씩 맞는지 (남는 것도, 빠진 것도 없이)
void _expectPieces(List<Rect> got, List<Rect> want) {
  final px = [
    for (final r in got)
      Rect.fromLTRB(r.left * _w, r.top * _h, r.right * _w, r.bottom * _h),
  ];
  expect(px, hasLength(want.length), reason: '$px');
  for (final w in want) {
    expect(px.map((p) => _overlap(p, w)).reduce(max), greaterThan(0.7));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('흰 화면의 상품 하나 · 회색 카드의 상품 하나', () async {
    for (final (id, back) in [
      ('ow002', _white),
      ('ts045', _grey),
      ('pt059', const Color(0xFFB9C7DB)),
    ]) {
      final im = await _garment(id);
      late Rect at;
      final shot = await _screen((c) {
        const picture = Rect.fromLTWH(0, 170, _w, 740);
        _box(c, picture, back);
        at = _put(c, im, picture.deflate(80));
      });
      _expectPieces(await findPieces(shot), [at]);
    }
  });

  test('2×2 목록에서는 네 벌을 따로, 큰 것부터', () async {
    final all = [
      for (final id in ['ts045', 'pt008', 'sk004', 'bz004']) await _garment(id),
    ];
    for (final back in [_white, _grey]) {
      final at = <Rect>[];
      final shot = await _screen((c) {
        for (var k = 0; k < 4; k++) {
          final card = Rect.fromLTWH(
            12 + k % 2 * 363,
            180 + k ~/ 2 * 500,
            351,
            351,
          );
          _box(c, card, back);
          at.add(_put(c, all[k], card.deflate(30)));
          _text(c, card.left, card.bottom + 14, 200, 24);
          _text(c, card.left, card.bottom + 50, 300, 24);
        }
      }, infoAt: 1200);
      final got = await findPieces(shot);
      _expectPieces(got, at);
      final sizes = [for (final r in got) r.width * r.height];
      expect(sizes, [...sizes]..sort((a, b) => b.compareTo(a)));
    }
  });

  test('바탕이 복잡한 사진(방 · 모델)은 사진 전체를 권한다', () async {
    const picture = Rect.fromLTWH(0, 170, _w, 740);
    final shot = await _screen((c) => _busy(c, picture));
    _expectPieces(await findPieces(shot), [picture]);
  });

  test('복잡한 사진보다 단순한 바탕의 옷을 먼저 권한다', () async {
    final im = await _garment('ts045');
    const busy = Rect.fromLTWH(0, 170, 369, 560);
    late Rect at;
    final shot = await _screen((c) {
      _busy(c, busy);
      at = _put(c, im, const Rect.fromLTWH(395, 260, 320, 380));
    });
    final got = await findPieces(shot);
    _expectPieces(got, [at, busy]);
    expect(got.first.left, greaterThan(0.45)); // 작아도 단순한 쪽이 먼저
  });

  test('사진 위에 붙은 배너는 떼고 사진만 권한다', () async {
    const banner = Rect.fromLTWH(0, 100, _w, 230);
    const picture = Rect.fromLTWH(0, 330, _w, 740);
    final shot = await _screen((c) {
      _busy(c, picture);
      _busy(c, banner);
      _box(c, banner, const Color(0xD9101010));
      _text(c, 200, 190, 340, 40);
    }, infoAt: 1100);
    final got = await findPieces(shot);
    _expectPieces(got, [picture]);
    expect(got.single.top * _h, closeTo(330, 8)); // 배너가 섞이지 않았다
  });

  test('로고 · 색상 견본 줄 · 떠 있는 말풍선은 옷이 아니다', () async {
    final im = await _garment('ow002');
    void extras(Canvas c) {
      // 작은 로고 카드
      _box(c, const Rect.fromLTWH(30, 150, 140, 80), const Color(0xFFE4E4E4));
      _box(c, const Rect.fromLTWH(50, 168, 44, 44), const Color(0xFF1B1B1B));
      _box(c, const Rect.fromLTWH(104, 168, 44, 44), const Color(0xFFC8102E));
      // 색상 견본 줄과 그 위에 겹친 알림
      for (var k = 0; k < 5; k++) {
        _busy(c, Rect.fromLTWH(24 + k * 94, 1140, 84, 90), 40);
      }
      _box(c, const Rect.fromLTWH(14, 1220, 710, 96), const Color(0xFFE9E9EB));
      _text(c, 40, 1250, 420, 26);
      // 화면 아래에 뜬 말풍선
      _box(
        c,
        const Rect.fromLTWH(180, 1380, 400, 84),
        const Color(0xFFEDEDED),
        42,
      );
      _box(
        c,
        const Rect.fromLTWH(188, 1388, 68, 68),
        const Color(0xFF262626),
        34,
      );
      _text(c, 280, 1408, 260, 26);
    }

    expect(await findPieces(await _screen(extras)), isEmpty);
    late Rect at;
    final shot = await _screen((c) {
      at = _put(c, im, const Rect.fromLTWH(100, 260, 540, 620));
      extras(c);
    });
    _expectPieces(await findPieces(shot), [at]);
  });

  test('옷만 놓은 상품 사진을 알아본다', () async {
    final im = await _garment('ow002');
    Future<String> photo(void Function(Canvas c) draw) {
      final recorder = PictureRecorder();
      final c = Canvas(recorder);
      _box(c, const Rect.fromLTWH(0, 0, 600, 700), _grey);
      draw(c);
      return _png(recorder, 600, 700);
    }

    const middle = Rect.fromLTWH(90, 110, 420, 480);
    expect(await isPlainShot(await photo((c) => _put(c, im, middle))), isTrue);
    for (final draw in <void Function(Canvas)>[
      (c) => _busy(c, const Rect.fromLTWH(0, 0, 600, 700)),
      // 아래가 잘린 사람처럼 변에 닿은 것
      (c) => _box(
        c,
        const Rect.fromLTWH(170, 80, 260, 620),
        const Color(0xFF445566),
      ),
      (c) => _text(c, 60, 300, 480), // 글자뿐
      (c) {}, // 빈 사진
    ]) {
      expect(await isPlainShot(await photo(draw)), isFalse);
    }
    expect(await isPlainShot('data:image/png;base64,AAAA'), isFalse);
  });

  test('글자 · 버튼뿐인 화면과 깨진 사진은 빈 목록', () async {
    final shot = await _screen((c) {
      for (var y = 180.0; y < 900; y += 50) {
        _text(c, 36, y, 400 + y % 200);
      }
      _box(c, const Rect.fromLTWH(36, 1200, 666, 180), _grey, 16);
      _text(c, 60, 1240, 400);
    });
    expect(await findPieces(shot), isEmpty);
    expect(await findPieces('data:image/png;base64,AAAA'), isEmpty);
    expect(await findPieces('http://a.kr/a.jpg'), isEmpty);
  });

  test('자르기: 비율 그대로, 긴 변 900까지, 키우지는 않는다', () async {
    final shot = await _screen((c) {
      _box(c, const Rect.fromLTWH(0, 800, _w, 800), const Color(0xFF3355AA));
    });
    Future<(int, int)> size(Rect piece, {int maxSide = 900}) async {
      final cut = await cropPhoto(shot, piece, maxSide: maxSide);
      expect(cut, startsWith('data:image/png;base64,'));
      final im = await _open(cut!);
      return (im.width, im.height);
    }

    expect(await size(const Rect.fromLTRB(0, 0, 1, 1)), (415, 900));
    expect(await size(const Rect.fromLTRB(-1, 0, 2, 1), maxSide: 500), (
      231,
      500,
    ));
    expect(await size(const Rect.fromLTRB(0, 0.5, 0.5, 0.75)), (369, 400));
    // 아래 절반은 파란색이다 = 맞는 곳을 잘랐다
    final cut = await _open(
      (await cropPhoto(shot, const Rect.fromLTRB(0.4, 0.55, 0.6, 0.6)))!,
    );
    final rgba = (await cut.toByteData())!.buffer.asUint8List();
    expect(rgba.take(3), [0x33, 0x55, 0xAA]);
    expect(await cropPhoto(shot, Rect.zero), isNull);
    expect(await cropPhoto('data:image/png;base64,AAAA', _all), isNull);
  });

  test('단색 바탕의 상품 사진은 그림자가 있어도 스티커가 된다', () async {
    Future<String> product(Color back, Color cloth) {
      final recorder = PictureRecorder();
      final c = Canvas(recorder);
      _box(c, const Rect.fromLTWH(0, 0, 500, 500), back);
      final body = Path()
        ..addPolygon(const [
          Offset(170, 90),
          Offset(330, 90),
          Offset(430, 200),
          Offset(370, 250),
          Offset(345, 215),
          Offset(345, 410),
          Offset(155, 410),
          Offset(155, 215),
          Offset(130, 250),
          Offset(70, 200),
        ], true);
      c.drawPath(
        body.shift(const Offset(4, 14)),
        Paint()
          ..color = const Color(0x40000000)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 12),
      );
      c.drawPath(body, Paint()..color = cloth);
      return _png(recorder, 500, 500);
    }

    for (final cloth in [0xFF26282B, 0xFF7D8084, 0xFFA8483C]) {
      final photo = await product(_white, Color(cloth));
      final clear = await clearBackdrop(photo);
      expect(clear, isNotNull, reason: '$cloth');
      final im = await _open(clear!);
      final rgba = (await im.toByteData())!.buffer.asUint8List();
      int alpha(int x, int y) => rgba[(y * im.width + x) * 4 + 3];
      expect(alpha(5, 5), 0);
      expect(alpha(250, 250), 255);
      expect(alpha(250, 424), 0, reason: '그림자');
      expect(await makeSticker(photo), startsWith('data:image/png;sticker=1'));
    }
    // 바탕과 거의 같은 색의 옷은 지우지 않는다
    expect(
      await clearBackdrop(await product(_white, const Color(0xFFFBFBFA))),
      isNull,
    );
  });

  test('화면 캡처는 크게 달라고 한다 (안 정하면 800)', () async {
    const channel = MethodChannel('codi_palette/photo');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final asked = <Object?>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      asked.add((call.method, call.arguments));
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
    await pickPhoto(camera: true);
    await pickPhoto(camera: false, maxSide: screenshotSide);
    expect(asked, [('camera', 800), ('gallery', 1600)]);
  });
}

const _all = Rect.fromLTRB(0, 0, 1, 1);
