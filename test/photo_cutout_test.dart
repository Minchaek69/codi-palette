// 옷 오리기 테스트 — dart:ui로 그린 가짜 사진에서 바탕만 지우는지, 자신 없을 때 그만두는지
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';
import 'dart:ui';

import 'package:codi_palette/data/photo_color.dart';
import 'package:codi_palette/data/photo_cutout.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/widgets/garment.dart';
import 'package:flutter/widgets.dart'
    show Directionality, MemoryImage, SizedBox;
import 'package:flutter/widgets.dart' as widgets show Image;
import 'package:flutter_test/flutter_test.dart';

const _w = 600.0, _h = 800.0;
const _all = Rect.fromLTWH(0, 0, _w, _h);

/// 사진(기본 600×800)을 그려 data: 주소로 만든다. [noise]는 픽셀마다 더하는 잡티의 세기
Future<String> photo(
  void Function(Canvas canvas) draw, {
  double noise = 3,
  Size size = const Size(_w, _h),
}) async {
  final recorder = PictureRecorder();
  draw(Canvas(recorder));
  final image = await recorder.endRecording().toImage(
    size.width.toInt(),
    size.height.toInt(),
  );
  final rgba = (await image.toByteData())!.buffer.asUint8List();
  final random = Random(1);
  for (var i = 0; i < rgba.length && noise > 0; i += 4) {
    final add = (random.nextDouble() + random.nextDouble() - 1) * 2 * noise;
    for (var c = 0; c < 3; c++) {
      rgba[i + c] = (rgba[i + c] + add).round().clamp(0, 255);
    }
  }
  final noisy = Completer<Image>();
  decodeImageFromPixels(
    rgba,
    image.width,
    image.height,
    PixelFormat.rgba8888,
    noisy.complete,
  );
  final png = await (await noisy.future).toByteData(
    format: ImageByteFormat.png,
  );
  return 'data:image/png;base64,${base64Encode(png!.buffer.asUint8List())}';
}

Paint _paint(int rgb) => Paint()..color = Color(0xFF000000 | rgb);

/// 왼쪽 위에서 오른쪽 아래로 어두워지는 벽
void _wall(Canvas canvas, [int from = 0xF1EEE8, int to = 0xCFC9BE]) =>
    canvas.drawRect(
      _all,
      Paint()
        ..shader = Gradient.linear(Offset.zero, const Offset(_w, _h), [
          Color(0xFF000000 | from),
          Color(0xFF000000 | to),
        ]),
    );

/// 반팔 티: 몸통 x 180~420, y 200~620 · 소매 끝 x 90 · 510
final _tee = Path()
  ..addPolygon(const [
    Offset(240, 200),
    Offset(360, 200),
    Offset(430, 220),
    Offset(510, 340),
    Offset(450, 380),
    Offset(420, 340),
    Offset(420, 620),
    Offset(180, 620),
    Offset(180, 340),
    Offset(150, 380),
    Offset(90, 340),
    Offset(170, 220),
  ], true);

Paint _blurred(int argb, double sigma) => Paint()
  ..color = Color(argb)
  ..maskFilter = MaskFilter.blur(BlurStyle.normal, sigma);

void _shadow(Canvas canvas, Path path) =>
    canvas.drawPath(path.shift(const Offset(6, 9)), _blurred(0x44000000, 10));

/// 남색 티의 [part]만 다른 색
void _twoTone(Canvas canvas, Rect part, int color) {
  canvas.drawPath(_tee, _paint(0x26324C));
  canvas.save();
  canvas.clipPath(_tee);
  canvas.drawRect(part, _paint(color));
  canvas.restore();
}

/// 허리에 손을 얹은 모양: 몸통과 [sleeve] 두께의 소매 사이로 벽이 보인다
void _akimbo(Canvas canvas, double sleeve) {
  canvas.drawRect(const Rect.fromLTRB(200, 180, 400, 620), _paint(0x26324C));
  for (final to in [1.0, -1.0]) {
    canvas.drawPath(
      Path()..addPolygon([
        Offset(300 + 80 * to, 210),
        Offset(300 + 230 * to, 380),
        Offset(300 + 80 * to, 560),
      ], false),
      _paint(0x26324C)
        ..style = PaintingStyle.stroke
        ..strokeWidth = sleeve
        ..strokeJoin = StrokeJoin.round,
    );
  }
}

typedef _Sticker = ({Uint8List rgba, int width, int height});

Future<_Sticker> _open(String sticker) async {
  final codec = await instantiateImageCodec(
    base64Decode(sticker.substring(sticker.indexOf(',') + 1)),
  );
  final image = (await codec.getNextFrame()).image;
  final data = await image.toByteData(format: ImageByteFormat.rawStraightRgba);
  return (
    rgba: data!.buffer.asUint8List(),
    width: image.width,
    height: image.height,
  );
}

extension on _Sticker {
  /// 0~1 자리의 색 [r, g, b, a]
  List<int> at(double x, double y) {
    final i = ((y * height).floor() * width + (x * width).floor()) * 4;
    return rgba.sublist(i, i + 4);
  }

  /// 조건에 맞는 픽셀의 비율
  double share(bool Function(int r, int g, int b, int a) test) {
    var count = 0;
    for (var i = 0; i < rgba.length; i += 4) {
      if (test(rgba[i], rgba[i + 1], rgba[i + 2], rgba[i + 3])) count++;
    }
    return count * 4 / rgba.length;
  }
}

Matcher near(int rgb, [int by = 14]) => predicate<List<int>>(
  (c) =>
      c[3] == 255 &&
      (c[0] - (rgb >> 16)).abs() <= by &&
      (c[1] - (rgb >> 8 & 255)).abs() <= by &&
      (c[2] - (rgb & 255)).abs() <= by,
  '#${rgb.toRadixString(16)}에 가까운 불투명한 색',
);

const _white = 0xFFFFFF;

void main() {
  test('그러데이션 벽 · 그림자 · 잡티가 있어도 옷만 남기고 옅은 그림자를 두른다', () async {
    final image = await photo((canvas) {
      _wall(canvas);
      _shadow(canvas, _tee);
      canvas.drawPath(_tee, _paint(0x7A2E3A));
    });
    final result = await stickerOf(image);
    expect(isSticker(result!), isTrue);
    final s = await _open(result);

    expect(max(s.width, s.height), inInclusiveRange(320, 600));
    expect(s.width / s.height, closeTo(1, 0.05)); // 가로세로가 같은 티에 딱 맞게 잘렸다
    expect(s.at(0.5, 0.5), near(0x7A2E3A));
    expect(s.at(0.02, 0.02)[3], 0); // 귀퉁이는 투명
    expect(s.at(0.1, 0.8)[3], 0); // 소매 아래도 투명
    // 몸통 바로 아래는 반투명한 그림자이고, 흰 테두리는 남지 않았다
    final x = s.width ~/ 2;
    final below = [
      for (var y = s.height ~/ 2; y < s.height; y++)
        s.rgba[(y * s.width + x) * 4 + 3],
    ];
    expect(below.where((a) => a > 8 && a < 90), isNotEmpty);
    expect(
      s.share((r, g, b, a) => a > 200 && r > 230 && g > 230 && b > 230),
      lessThan(0.002),
    );

    // 전신 사진(일기)은 흰 테두리를 두른다
    final person = await _open((await stickerOf(image, outline: 0.014))!);
    expect(
      person.share((r, g, b, a) => a > 200 && r > 230 && g > 230 && b > 230),
      greaterThan(0.005),
    );
    // 그림자 색(붉지도 희지도 않은 불투명)이 남지 않았다
    expect(
      s.share((r, g, b, a) => a > 200 && r < 205 && (r - g).abs() < 25),
      lessThan(0.002),
    );
  });

  test('막힌 바탕(가방 손잡이)은 뚫고, 바탕과 같은 색의 무늬는 남긴다', () async {
    final image = await photo((canvas) {
      canvas.drawRect(_all, _paint(0xE9E6E0));
      canvas.drawRRect(
        RRect.fromLTRBR(200, 150, 400, 420, const Radius.circular(90)),
        _paint(0x3B5B45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 20,
      );
      canvas.drawRect(
        const Rect.fromLTRB(130, 350, 470, 690),
        _paint(0x3B5B45),
      );
      canvas.drawRect(
        const Rect.fromLTRB(240, 470, 360, 570),
        _paint(0xE9E6E0),
      );
    });
    final s = await _open((await stickerOf(image))!);
    expect(s.at(0.5, 0.2)[3], 0); // 손잡이 안쪽
    expect(s.at(0.5, 0.68), near(0xE9E6E0)); // 가운데 무늬
    expect(s.at(0.2, 0.68), near(0x3B5B45));
  });

  test('벽과 바닥처럼 바탕이 둘이어도, 신발처럼 옷이 둘이어도 된다', () async {
    final image = await photo((canvas) {
      canvas.drawRect(_all, _paint(0xEDEAE4));
      canvas.drawRect(const Rect.fromLTRB(0, 500, _w, _h), _paint(0xB08D6B));
      for (final x in [80.0, 330.0]) {
        canvas.drawOval(Rect.fromLTWH(x, 400, 190, 200), _paint(0x2B3A55));
      }
    });
    final s = await _open((await stickerOf(image))!);
    expect(s.at(0.2, 0.5), near(0x2B3A55));
    expect(s.at(0.8, 0.5), near(0x2B3A55));
    expect(s.at(0.5, 0.05)[3], 0);
  });

  test('이미 바탕이 투명한 PNG는 그 모양대로 테두리만 두른다', () async {
    final image = await photo(
      (canvas) => canvas.drawPath(_tee, _paint(0xF6F5F2)),
      noise: 0,
    );
    expect(isSticker(image), isFalse); // 올린 PNG는 스티커가 아니다
    final result = (await stickerOf(image))!;
    expect((await _open(result)).at(0.5, 0.5), near(0xF6F5F2));
    expect(await stickerOf(result), result); // 스티커는 다시 오리지 않는다
  });

  test('딱 맞게 잘린 투명 PNG도 되고, 같이 구워진 그림자는 뺀다', () async {
    final tight = await stickerOf(
      await photo(
        (canvas) => canvas.drawPath(
          _tee.shift(const Offset(-90, -200)),
          _paint(0x26324C),
        ),
        noise: 0,
        size: const Size(420, 420),
      ),
    );
    expect((await _open(tight!)).at(0.5, 0.5), near(0x26324C));

    final dropped = await stickerOf(
      await photo((canvas) {
        canvas.drawPath(
          _tee.shift(const Offset(20, 24)),
          _blurred(0xB3000000, 16),
        );
        canvas.drawPath(_tee, _paint(0xD8A43C));
      }, noise: 0),
    );
    final s = await _open(dropped!);
    expect(
      s.share((r, g, b, a) => a > 200 && r < 120 && (r - g).abs() < 20),
      lessThan(0.002),
    );
  });

  test('바닥 줄눈 · 옷걸이 봉은 잘라 내고 옷만 남긴다', () async {
    for (final (thick, line) in [(6.0, 0x33383F), (10.0, 0x5A5A5A)]) {
      final image = await photo((canvas) {
        _wall(canvas, 0xE4E2DD, 0xD2CFC8);
        canvas.drawRect(Rect.fromLTWH(298, 0, thick, _h), _paint(line));
        _shadow(canvas, _tee);
        canvas.drawPath(_tee, _paint(0x33383F));
      });
      final s = await _open((await stickerOf(image))!);
      expect(s.width / s.height, closeTo(1, 0.05)); // 위아래로 꼬리가 없다
    }
  });

  test('진한 이불 위의 밝은 옷에 이불 색 테가 남지 않는다', () async {
    final image = await photo((canvas) {
      _wall(canvas, 0x9A1420, 0x7C0E18);
      canvas.drawPath(_tee, _blurred(0xCC200206, 6)); // 옷 밑의 진한 그늘
      canvas.drawPath(_tee, _paint(0xE9E6DA));
    });
    final s = await _open((await stickerOf(image))!);
    expect(s.share((r, g, b, a) => a > 100 && r > g + 30), lessThan(0.0003));
  });

  test('어두운 옷이 흰 이불의 그늘 위에 있어도 오린다', () async {
    final image = await photo((canvas) {
      _wall(canvas, 0xF1EFEA, 0xDEDBD4);
      canvas.drawPath(_tee.shift(const Offset(3, 4)), _blurred(0xAA000000, 4));
      canvas.drawPath(_tee, _paint(0x17181B));
    });
    final s = await _open((await stickerOf(image))!);
    expect(s.width / s.height, closeTo(1, 0.05));
    expect(
      s.share((r, g, b, a) => a > 200 && r > 90 && r < 200),
      lessThan(0.02),
    );
  });

  test('팔과 몸통 사이는 뚫고, 뚫어도 되는지 모르면 그만둔다', () async {
    Future<String?> cut(double sleeve) async => stickerOf(
      await photo((canvas) {
        _wall(canvas, 0xE9E6E0, 0xDCD8D0);
        _akimbo(canvas, sleeve);
      }),
    );
    final s = await _open((await cut(40))!);
    expect(s.at(0.24, 0.45)[3], 0);
    expect(await cut(75), isNull);
  });

  group('자신이 없으면 null', () {
    final unsure = <String, void Function(Canvas)>{
      '흰 벽의 흰 옷': (canvas) {
        _wall(canvas, 0xF1F1EF, 0xDEDEDC);
        _shadow(canvas, _tee);
        canvas.drawPath(_tee, _paint(0xF2F1EE));
      },
      '한쪽 소매만 바탕과 닮은 옷': (canvas) {
        _wall(canvas, 0xF0EFEC, 0xDEDCD7);
        _shadow(canvas, _tee);
        canvas.drawPath(_tee, _paint(0x26324C));
        canvas.clipPath(_tee);
        canvas.drawRect(const Rect.fromLTRB(0, 0, 190, _h), _paint(0xF1F0ED));
      },
      '흰 티의 큰 무늬': (canvas) {
        _wall(canvas, 0xEDEBE6, 0xDAD7D0);
        _shadow(canvas, _tee);
        canvas.drawPath(_tee, _paint(0xF4F3F0));
        canvas.drawRect(
          const Rect.fromLTRB(200, 280, 400, 500),
          _paint(0x2A4D8F),
        );
      },
      '어수선한 바탕': (canvas) {
        final random = Random(2);
        for (var i = 0; i < 500; i++) {
          canvas.drawCircle(
            Offset(random.nextDouble() * _w, random.nextDouble() * _h),
            15 + random.nextDouble() * 40,
            _paint(random.nextInt(0xFFFFFF)),
          );
        }
        canvas.drawPath(_tee, _paint(0x333333));
      },
      '사진을 꽉 채운 옷': (canvas) {
        _wall(canvas, 0x6A4B5E, 0x5A3E50);
        canvas.drawRect(
          const Rect.fromLTRB(260, 300, 340, 380),
          _paint(0xEEEEEE),
        );
      },
      '가장자리에 많이 닿은 옷': (canvas) {
        _wall(canvas);
        canvas.drawRect(
          const Rect.fromLTRB(80, 200, 520, _h),
          _paint(0x2B3A55),
        );
      },
      '또렷한 그림자': (canvas) {
        _wall(canvas);
        canvas.drawPath(_tee.shift(const Offset(28, 24)), _paint(0x9C9890));
        canvas.drawPath(_tee, _paint(0x2E6B5E));
      },
      '여백을 두른 네모난 사진': (canvas) {
        canvas.drawRect(_all, _paint(_white));
        canvas.drawRect(
          const Rect.fromLTRB(60, 100, 540, 700),
          _paint(0x7D8B4F),
        );
      },
      '아무것도 없는 벽': _wall,
      '꽃무늬 이불': (canvas) {
        _wall(canvas, 0xC9CED6, 0xBCC2CB);
        // 옷 밑에 반쯤 깔린 꽃들
        for (final (x, y) in [
          (478.0, 400.0), (425.0, 555.0), (300.0, 632.0), (180.0, 560.0), //
          (122.0, 405.0), (176.0, 250.0), (300.0, 190.0), (430.0, 250.0),
        ]) {
          canvas.drawOval(
            Rect.fromCenter(center: Offset(x, y), width: 70, height: 60),
            _paint(0x8FA3C0),
          );
        }
        canvas.drawPath(_tee, _paint(0x1C1C20));
      },
      '옆선 가까이의 흰 무늬': (canvas) {
        _wall(canvas, 0xEEEDEA, 0xE6E4E0);
        _shadow(canvas, _tee);
        canvas.drawPath(_tee, _paint(0x232F4E));
        canvas.drawRect(
          const Rect.fromLTRB(195, 370, 270, 580),
          _paint(0xECEBE7),
        );
      },
      '바닥과 색이 같은 밑단': (canvas) {
        _wall(canvas, 0xEEECE8, 0xE4E1DB);
        canvas.drawRect(const Rect.fromLTRB(0, 580, _w, _h), _paint(0xB08D6B));
        _shadow(canvas, _tee);
        _twoTone(canvas, const Rect.fromLTRB(0, 480, _w, _h), 0xAA8765);
      },
      '그림자 없는 흰 밑단': (canvas) {
        canvas.drawRect(_all, _paint(0xF4F4F4));
        _twoTone(canvas, const Rect.fromLTRB(0, 480, _w, _h), 0xFCFCFB);
      },
      '가운데 흰 띠': (canvas) {
        canvas.drawRect(_all, _paint(_white));
        _twoTone(canvas, const Rect.fromLTRB(0, 440, _w, 480), 0xFEFEFE);
      },
      '옷 끝의 번쩍임': (canvas) {
        _wall(canvas, 0xEEECE8, 0xE4E1DB);
        _shadow(canvas, _tee);
        canvas.drawPath(_tee, _paint(0x8090A8));
        canvas.clipPath(_tee);
        canvas.drawOval(
          const Rect.fromLTRB(380, 420, 480, 560),
          _blurred(0xFFF0EEEA, 14),
        );
      },
      '옆에 선 기둥': (canvas) {
        _wall(canvas);
        canvas.drawRect(const Rect.fromLTRB(530, 0, 560, _h), _paint(0x6B4A2F));
        canvas.drawPath(_tee, _paint(0x26324C));
      },
      '화면을 채운 옷의 둥근 무늬': (canvas) {
        _wall(canvas, 0xF2F0EC, 0xE2DFD8);
        canvas.drawOval(
          const Rect.fromLTRB(140, 240, 460, 460),
          _paint(0xC02030),
        );
      },
      '누런 그림자 덩어리': (canvas) {
        _wall(canvas, 0xD2D5D2, 0xC4C8C5);
        canvas.drawPath(_tee.shift(const Offset(26, 30)), _paint(0x76705A));
        canvas.drawPath(_tee, _paint(0x1F5C93));
      },
    };
    for (final MapEntry(key: name, value: draw) in unsure.entries) {
      test(
        name,
        () async => expect(await stickerOf(await photo(draw)), isNull),
      );
    }

    test('거친 카펫', () async {
      final image = await photo((canvas) {
        _wall(canvas);
        canvas.drawPath(_tee, _paint(0x8E2F2F));
      }, noise: 40);
      expect(await stickerOf(image), isNull);
    });

    test('읽을 수 없는 사진', () async {
      for (final bad in [
        '',
        'http://example.com/a.jpg',
        'data:image/png;base64,@@',
        'data:image/png;base64,AAAA',
        'data:image/png',
      ]) {
        expect(await stickerOf(bad), isNull, reason: bad);
      }
    });
  });

  testWidgets('스티커 표시가 붙어도 저장 · 색 읽기 · 화면이 그대로 된다', (tester) async {
    late String sticker;
    late String? color;
    await tester.runAsync(() async {
      sticker = (await stickerOf(
        await photo((canvas) {
          _wall(canvas);
          canvas.drawPath(_tee, _paint(0x2B3A55));
        }),
      ))!;
      color = await mainColorOf(sticker);
    });
    expect(color, isNotNull);
    final item = Item(id: '1', name: '티', category: '상의', image: sticker);
    final saved = Item.fromJson(
      jsonDecode(jsonEncode({...item.toJson(), 'id': 1})),
    )!;
    expect(isSticker(saved.image), isTrue);
    expect(
      Item(id: '', name: '', category: '', hex: color!).swatch.b,
      closeTo(0x55 / 255, 0.06),
    );
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: ItemPhoto(saved, fallback: const SizedBox()),
      ),
    );
    final shown = tester.widget<widgets.Image>(find.byType(widgets.Image));
    expect(shown.image, isA<MemoryImage>());
  });
}
