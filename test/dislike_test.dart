// 별로예요 · 한 가지만 바꾸기 — 싫다고 한 코디가 다시 나오지 않는지, 저장되는지, 바꿔 넣을 수 있는지
import 'package:codi_palette/data/catalog_items.dart';
import 'package:codi_palette/data/memory_item_repository.dart';
import 'package:codi_palette/logic/buy_look.dart';
import 'package:codi_palette/logic/dislike.dart';
import 'package:codi_palette/logic/outfit.dart';
import 'package:codi_palette/logic/swap.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/my_style.dart';
import 'package:codi_palette/models/weather.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:codi_palette/widgets/outfit_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

OutfitRequest _ask(MyStyle taste, {double high = 12, String look = '단정'}) =>
    OutfitRequest(
      closet: demoItems,
      weather: DayWeather(
        date: DateTime(2026, 12, 24),
        high: high,
        low: high - 6,
        code: 1,
        rainChance: 0,
      ),
      look: look,
      taste: taste,
    );

String _body(Outfit o) => [
  for (final i in o.items)
    if (const {'상의', '하의', '원피스'}.contains(i.category)) i.id,
].join('+');

void main() {
  test('별로라고 한 코디와 위아래가 같은 코디는 어느 날씨에도 다시 나오지 않는다', () {
    var taste = const MyStyle(wear: '여성');
    final hated = <String>{};
    for (var n = 0; n < 12; n++) {
      final first = recommendOutfits(_ask(taste), count: 6, vary: true).first;
      expect(hated, isNot(contains(_body(first))));
      hated.add(_body(first));
      taste = taste.dislike(dislikedLookOf(first.items));
    }
    for (final high in [2.0, 12.0, 20.0, 28.0]) {
      for (final look in ['캐주얼', '단정', '포멀']) {
        for (final vary in [true, false]) {
          for (final o in recommendOutfits(
            _ask(taste, high: high, look: look),
            count: 8,
            vary: vary,
          )) {
            expect(hated, isNot(contains(_body(o))));
          }
        }
      }
    }
  });

  test('새 옷 추천에서도 빠지고, 되돌리면 다시 나온다', () {
    const taste = MyStyle(wear: '여성');
    final first = outfitsToBuy(_ask(taste), catalogItems).first;
    final look = dislikedLookOf(first.items);
    final less = outfitsToBuy(_ask(taste.dislike(look)), catalogItems);
    expect(less.map(_body), isNot(contains(_body(first))));
    final back = taste.dislike(look).undislike(look);
    expect(back, taste);
    expect(_body(outfitsToBuy(_ask(back), catalogItems).first), _body(first));
  });

  test('저장했다 읽어도 그대로이고, 망가진 값은 버린다', () {
    final taste = const MyStyle().dislike(dislikedLookOf(demoItems.take(3)));
    expect(MyStyle.fromJson(taste.toJson()), taste);
    expect(taste.isEmpty, isTrue); // 스타일을 고른 것은 아니다
    expect(
      MyStyle.fromJson({
        'disliked': [
          1,
          'x',
          [],
          [
            {'id': 3},
          ],
        ],
      }).disliked,
      isEmpty,
    );
  });

  test('바꿀 옷은 같은 종류의 내 옷만, 지금 옷은 빼고 나온다', () {
    final r = _ask(const MyStyle(wear: '여성'));
    final items = recommendOutfits(r).first.items;
    for (final old in items) {
      final all = swapChoices(r, demoItems, items, old);
      expect(all, isNotEmpty);
      expect(all.every((i) => i.category == old.category), isTrue);
      expect(all.any((i) => i.id == old.id), isFalse);
      final next = swapped(items, old, all.first);
      expect(next.length, items.length);
      expect(next, contains(all.first));
    }
  });

  Future<void> open(
    WidgetTester tester, {
    Size size = const Size(390, 844),
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testApp(
        items: FakeItemRepository(seed: demoItems),
        tab: HomeTab.today,
      ),
    );
    await tester.pumpAndSettle();
  }

  List<Item> shown(WidgetTester tester) =>
      tester.widget<OutfitCard>(find.byType(OutfitCard).first).outfit.items;

  for (final size in const [Size(360, 640), Size(390, 844), Size(1280, 800)]) {
    testWidgets('별로예요 안내는 잠시 뒤 사라지고, 다른 탭으로 가면 바로 사라진다 $size', (tester) async {
      await open(tester, size: size);
      await tester.tap(find.byTooltip('별로예요').first);
      await tester.pumpAndSettle(); // 띠가 다 올라와야 시간을 재기 시작한다
      expect(find.text('되돌리기'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('되돌리기'), findsNothing);

      await tester.tap(find.byTooltip('별로예요').first);
      await tester.pump(const Duration(milliseconds: 800));
      expect(find.text('되돌리기'), findsOneWidget);
      await tester.tap(find.text('일정').last);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('되돌리기'), findsNothing);
      await tester.pumpAndSettle();
    });

    testWidgets('별로예요를 누르면 다른 코디가 나오고 되돌릴 수 있다 $size', (tester) async {
      await open(tester, size: size);
      final before = shown(tester);
      await tester.tap(find.byTooltip('별로예요').first);
      await tester.pumpAndSettle();
      expect(shown(tester), isNot(before));
      await tester.tap(find.text('되돌리기'));
      await tester.pumpAndSettle();
      expect(shown(tester), before);
      expect(tester.takeException(), isNull);
    });

    testWidgets('옷 하나만 바꾸고, 바꾼 대로 고정한다 $size', (tester) async {
      await open(tester, size: size);
      final before = shown(tester);
      final old = before.firstWhere((i) => i.category == '신발');
      await tester.tap(find.bySemanticsLabel('신발 ${old.name}'));
      await tester.pumpAndSettle();
      expect(find.text('신발 바꾸기'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel(RegExp('으로 바꾸기')).first);
      await tester.pumpAndSettle();
      final after = shown(tester);
      expect(after.length, before.length);
      expect(after.where((i) => !before.contains(i)).single.category, '신발');
      await tester.tap(find.text('오늘은 이걸로 고정'));
      await tester.pumpAndSettle();
      expect(shown(tester).map((i) => i.id), after.map((i) => i.id));
      expect(find.byIcon(Icons.lock_open), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
