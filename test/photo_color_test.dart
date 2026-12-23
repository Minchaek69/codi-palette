// 사진 색 읽기 테스트 — dart:ui로 그린 가짜 사진에서 옷 색을 찾는지
import 'dart:convert';
import 'dart:ui';

import 'package:codi_palette/data/photo_color.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/widgets/color_match.dart';
import 'package:flutter_test/flutter_test.dart';

/// 300×400 사진을 그려 data: 주소로 만든다. 좌표는 0~1.
Future<String> photo(
  void Function(void Function(String hex, Rect area) box) draw,
) async {
  final recorder = PictureRecorder();
  final canvas = Canvas(recorder);
  draw((hex, a) {
    canvas.drawRect(
      Rect.fromLTRB(a.left * 300, a.top * 400, a.right * 300, a.bottom * 400),
      Paint()..color = _color(hex),
    );
  });
  final image = await recorder.endRecording().toImage(300, 400);
  final png = await image.toByteData(format: ImageByteFormat.png);
  return 'data:image/png;base64,${base64Encode(png!.buffer.asUint8List())}';
}

Color _color(String hex) =>
    Item(id: '', name: '', category: '', hex: hex).swatch;

Matcher closeTo_(String hex) => predicate<String?>(
  (got) => got != null && colorDistance(_color(got), _color(hex)) < 20,
  '$hex에 가까운 색',
);

const _full = Rect.fromLTRB(0, 0, 1, 1);

void main() {
  test('바탕이 더 넓어도 가운데 옷 색을 읽는다', () async {
    final image = await photo((box) {
      box('#FFFFFF', _full);
      box('#7A3B45', const Rect.fromLTRB(0.3, 0.3, 0.7, 0.7));
      box('#1C1D1F', const Rect.fromLTRB(0.45, 0.35, 0.55, 0.4)); // 단추
    });
    expect(await mainColorOf(image), closeTo_('#7A3B45'));
  });

  test('벽과 바닥처럼 바탕색이 둘이어도 뺀다', () async {
    final image = await photo((box) {
      box('#D9D4C8', _full);
      box('#8A6A55', const Rect.fromLTRB(0, 0.6, 1, 1));
      box('#2B3A55', const Rect.fromLTRB(0.3, 0.2, 0.7, 0.85));
    });
    expect(await mainColorOf(image), closeTo_('#2B3A55'));
  });

  test('옷이 사진을 꽉 채우면 그 색을 읽는다', () async {
    final image = await photo((box) {
      box('#E8DCC8', _full);
      box('#36393B', const Rect.fromLTRB(0.48, 0.45, 0.52, 0.48));
    });
    expect(await mainColorOf(image), closeTo_('#E8DCC8'));
  });

  test('배경을 지운(투명한) 사진은 옷만 센다', () async {
    final image = await photo(
      (box) => box('#6E6B4A', const Rect.fromLTRB(0.4, 0.1, 0.6, 0.9)),
    );
    expect(await mainColorOf(image), closeTo_('#6E6B4A'));
    expect(await mainColorOf(await photo((_) {})), isNull); // 전부 투명
  });

  test('전신 사진은 윗옷 · 아래옷 · 신발 자리를 나눠 읽는다', () async {
    final image = await photo((box) {
      box('#E6E9E5', _full);
      box('#D8A7A1', const Rect.fromLTRB(0.3, 0.2, 0.7, 0.5));
      box('#2B3A55', const Rect.fromLTRB(0.35, 0.5, 0.65, 0.88));
      box('#6F5542', const Rect.fromLTRB(0.35, 0.88, 0.65, 0.97));
    });
    final look = (await lookColorsOf(image))!;
    expect(look.top, closeTo_('#D8A7A1'));
    expect(look.bottom, closeTo_('#2B3A55'));
    expect(look.shoes, closeTo_('#6F5542'));
  });

  test('바탕과 구분되지 않는 자리는 비워 둔다', () async {
    final image = await photo((box) {
      box('#E6E9E5', _full);
      box('#D8A7A1', const Rect.fromLTRB(0.3, 0.2, 0.7, 0.5));
    });
    final look = (await lookColorsOf(image))!;
    expect(look.top, closeTo_('#D8A7A1'));
    expect((look.bottom, look.shoes), ('', ''));
    expect(await lookColorsOf(await photo((b) => b('#E6E9E5', _full))), isNull);
  });

  test('읽을 수 없는 사진은 null', () async {
    for (final bad in [
      '',
      'http://example.com/a.jpg',
      'data:image/png;base64,@@',
      'data:image/png;base64,AAAA',
    ]) {
      expect(await mainColorOf(bad), isNull, reason: bad);
      expect(await lookColorsOf(bad), isNull, reason: bad);
    }
  });
}
