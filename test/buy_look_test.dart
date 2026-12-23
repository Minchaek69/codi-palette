// 새 옷으로 맞춘 한 벌 · 돌려 입기
import 'package:codi_palette/data/catalog.dart';
import 'package:codi_palette/data/catalog_items.dart';
import 'package:codi_palette/logic/buy_look.dart';
import 'package:codi_palette/logic/outfit.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/weather.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:codi_palette/widgets/outfit_card.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  DayWeather w({
    double high = 8,
    int code = 1,
    int? rain,
    bool forecast = true,
  }) => DayWeather(
    date: testNow,
    code: code,
    high: high,
    low: high - 6,
    rainChance: rain,
    isForecast: forecast,
  );

  test('첫 벌은 모두 새 옷, 다음부터는 가진 옷을 다시 쓰고 하나만 새 옷이다', () {
    final all = outfitsToBuy(
      OutfitRequest(closet: sampleItems, weather: w(), look: '단정'),
      catalogItems,
    );
    expect(all.length, greaterThan(1));
    expect(all.first.items.every(isCatalog), isTrue);
    expect(all.first.missing, isEmpty);
    for (final o in all.skip(1)) {
      expect(o.items.where(isCatalog).length, 1, reason: '$o');
    }
    // 고르는 동안만 내 옷인 셈 쳤다 — 화면에는 아직 없는 옷으로 나온다
    expect(all.first.items.any((i) => i.owned), isFalse);
  });

  test('도감에서 이미 옷장에 넣은 옷은 새 옷으로 다시 권하지 않는다', () {
    final r = OutfitRequest(closet: const [], weather: w(), look: '단정');
    final first = outfitsToBuy(r, catalogItems).first.items.first;
    final again = outfitsToBuy(
      OutfitRequest(
        closet: [first.copyWith(id: 'mine', owned: true)],
        weather: w(),
        look: '단정',
      ),
      catalogItems,
    );
    expect(again.expand((o) => o.items).any((i) => i.id == first.id), isFalse);
  });

  test('돌려 입는 수: 빈 옷장이면 0, 한도를 넘으면 이상이라고 말한다', () {
    expect(waysInYear(sampleItems.first, const []), 0);
    expect(waysText(2), '2가지');
    expect(waysText(99), '6가지 이상');
  });

  testWidgets('오늘: 새 옷으로 바꾸면 없는 옷 한 벌이 나오고, 위시에 담으면 저장된다', (tester) async {
    final repo = FakeItemRepository(seed: sampleItems);
    await tester.pumpWidget(testApp(items: repo, tab: HomeTab.today));
    await tester.pumpAndSettle();
    final before = (await repo.fetchAll()).length;
    await tester.tap(find.text('새 옷으로'));
    await tester.pumpAndSettle();
    expect(find.text('새 옷 한 벌'), findsOneWidget);
    final items = tester
        .widget<OutfitCard>(find.byType(OutfitCard).first)
        .outfit
        .items;
    expect(items.every(isCatalog), isTrue);

    final save = find.text('새 옷 ${items.length}벌 위시에 담기');
    await tester.tap(save);
    await tester.tap(save, warnIfMissed: false); // 두 번 눌러도 한 번만
    await tester.pumpAndSettle();
    expect(find.text('위시 항아리에 담았어요'), findsOneWidget);
    final after = await repo.fetchAll();
    expect(after.length, before + items.length);
    expect(
      after.where((Item i) => !i.owned).length,
      greaterThanOrEqualTo(items.length),
    );

    await tester.pump(const Duration(seconds: 5)); // 알림 띠가 내려간 뒤
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('다른 추천'));
    await tester.tap(find.byTooltip('다른 추천'));
    await tester.pumpAndSettle();
    expect(find.textContaining('+ 새 옷 1벌'), findsOneWidget);
    expect(find.text('새 옷'), findsOneWidget);

    await tester.ensureVisible(find.text('내 옷으로'));
    await tester.tap(find.text('내 옷으로'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<OutfitCard>(find.byType(OutfitCard).first)
          .outfit
          .items
          .any(isCatalog),
      isFalse,
    );
  });
}
