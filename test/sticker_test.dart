// 옷 스티커: 도안이 모두 그려지고, 이름에 맞는 모양을 고르는지 확인한다.
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/widgets/sticker.dart';
import 'package:codi_palette/widgets/sticker_shapes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Item _item(String category, String name) =>
    Item(id: '1', name: name, category: category);

void main() {
  testWidgets('모든 도안이 오류 없이 그려진다', (tester) async {
    tester.view.physicalSize = const Size(1500, 2100);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: ColoredBox(
          color: const Color(0xFFDFE3EA),
          child: GridView.count(
            crossAxisCount: 10,
            padding: const EdgeInsets.all(20),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            children: [
              for (final (i, s) in stickerShapes.keys.indexed)
                Sticker(
                  shape: s,
                  color: const [
                    Color(0xFFD9D3C8),
                    Color(0xFF26282D),
                    Color(0xFFA9C0D3),
                    Color(0xFFF3F3F0),
                    Color(0xFF97A38F),
                    Color(0xFFB4A6C9),
                    Color(0xFFE6DCAE),
                  ][i % 7],
                ),
            ],
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(find.byType(Sticker), findsNWidgets(stickerShapes.length));
  });

  test('이름에 맞는 모양을 고르고, 모르는 이름은 종류의 기본 모양', () {
    const cases = {
      ('상의', '오트밀 니트'): '니트',
      ('상의', '그레이 후드티'): '후드',
      ('상의', '체크 셔츠'): '체크셔츠',
      ('상의', '티셔츠'): '티셔츠',
      ('상의', '셔츠'): '셔츠',
      ('하의', '세이지 카고 팬츠'): '카고',
      ('하의', '플리츠 스커트'): '플리츠',
      ('아우터', '블랙 롱코트'): '코트',
      ('아우터', '롱패딩'): '롱패딩',
      ('아우터', '스카이 숏패딩'): '패딩',
      ('신발', '블랙 로퍼'): '로퍼',
      ('신발', '실버 스니커즈'): '스니커즈',
      ('포인트', '네이비 머플러'): '머플러',
      ('포인트', '볼캡'): '볼캡',
      ('상의', '무언가'): '니트',
      ('모르는 종류', '무언가'): '가방',
    };
    for (final MapEntry(key: (category, name), value: shape) in cases.entries) {
      expect(stickerOfItem(_item(category, name)), shape, reason: name);
    }
  });
}
