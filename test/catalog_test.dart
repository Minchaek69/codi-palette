// 단품 도감 테스트 — 사진 파일이 빠짐없이 있고, 추천이 읽을 수 있는 값으로 적혀 있는지 본다.
import 'dart:io';

import 'package:codi_palette/data/catalog.dart';
import 'package:codi_palette/data/catalog_items.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/widgets/garment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('도감의 옷은 모두 사진이 있고, 내 옷이 아니다', () {
    expect({
      for (final i in catalogItems) i.id,
    }, hasLength(catalogItems.length));
    for (final i in catalogItems) {
      expect(isCatalog(i), isTrue, reason: i.id);
      expect(i.owned, isFalse, reason: i.id);
      expect(i.name.trim(), isNotEmpty, reason: i.id);
      expect(itemCategories, contains(i.category), reason: i.id);
      expect(itemLooks, contains(i.look), reason: i.id);
      expect(warmthLabels.keys, contains(i.warmth), reason: i.id);
      expect(i.hex, matches(RegExp(r'^#[0-9A-Fa-f]{6}$')), reason: i.id);
      expect(i.image, startsWith(assetMark), reason: i.id);
      final file = 'assets/closet/${i.image.substring(assetMark.length)}.png';
      expect(File(file).existsSync(), isTrue, reason: file);
    }
  });

  test('닮은 옷 찾기: 종류를 지키고, 똑같은 옷이 있으면 그것을 고른다', () {
    for (final i in catalogItems) {
      expect(catalogMatch(i)?.category, i.category);
      final same = catalogMatch(i.copyWith(id: ''))!;
      expect((same.warmth, same.look), (i.warmth, i.look), reason: i.name);
    }
    expect(catalogMatch(const Item(id: '', name: '', category: '모자')), isNull);
    expect(isCatalog(const Item(id: '3', name: '', category: '상의')), isFalse);
  });

  testWidgets('사진 스티커가 화면에 그려진다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SizedBox.square(
          dimension: 200,
          child: ItemPicture(catalogItems.first),
        ),
      ),
    );
    final image = tester.widget<Image>(find.byType(Image));
    final loaded = await tester.runAsync(() async {
      var ok = true;
      await precacheImage(
        image.image,
        tester.element(find.byType(Image)),
        onError: (_, _) => ok = false,
      );
      return ok;
    });
    expect(loaded, isTrue);
    expect(find.bySemanticsLabel('${catalogItems.first.name} 사진'), findsOne);
  });
}
