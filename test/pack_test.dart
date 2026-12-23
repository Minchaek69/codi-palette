// 여행 가방 싸기
import 'package:codi_palette/data/memory_item_repository.dart';
import 'package:codi_palette/data/plan_repository.dart';
import 'package:codi_palette/logic/outfit.dart';
import 'package:codi_palette/logic/pack.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/plan.dart';
import 'package:codi_palette/models/weather.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  List<DayWeather> days(int n, {int code = 1, int rain = 0}) => [
    for (var i = 0; i < n; i++)
      DayWeather(
        date: DateTime(2026, 12, 26 + i),
        code: code,
        high: 6,
        low: -1,
        rainChance: rain,
      ),
  ];
  OutfitRequest ask(DayWeather w, List<Item> closet) =>
      OutfitRequest(closet: closet, weather: w, look: '캐주얼');

  test('겉옷과 신발은 하나만 챙기고 윗옷은 날마다 바꾼다', () {
    final p = packFor(days(3), ask, demoItems);
    int count(String c) => p.items.where((i) => i.category == c).length;
    expect(p.days.length, 3);
    expect(count('아우터'), 1);
    expect(count('신발'), 1);
    expect(count('상의'), 3);
    expect(p.items.map((i) => i.id).toSet().length, p.items.length);
    // 사흘 내내 다르게 입어도 일곱 벌을 넘지 않는다
    expect(p.items.length, lessThanOrEqualTo(7));
    expect(p.saved, greaterThanOrEqualTo(5));
  });

  test('첫날 입기로 정한 옷은 그대로 가방에 든다', () {
    final first = [demoItems.firstWhere((i) => i.category == '하의')];
    final p = packFor(days(2), ask, demoItems, first: first);
    expect(p.days.first.items, first);
    expect(p.items, contains(first.single));
  });

  test('윗옷이 하나뿐이면 다시 입고, 빈 옷장이면 빈 가방이다', () {
    final p = packFor(days(3), ask, sampleItems);
    expect(p.items.length, 2);
    expect(p.days.every((d) => d.items.isNotEmpty), isTrue);
    expect(packFor(days(3), ask, const []).items, isEmpty);
  });

  test('우산은 비 예보가 있을 때만, 당일치기엔 잠옷이 없다', () {
    expect(essentialsFor(days(2, code: 63, rain: 90)), contains('우산'));
    expect(essentialsFor(days(2)), isNot(contains('우산')));
    expect(essentialsFor(days(1)), ['충전기']);
  });

  testWidgets('일정에서 가방을 열고, 표시한 옷과 밤 수가 저장된다', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = MemoryPlanRepository(
      seed: [
        Plan(id: '1', title: '부산 여행', date: testNow, type: '여행', city: '부산'),
      ],
    );
    await tester.pumpWidget(
      testApp(
        items: FakeItemRepository(seed: demoItems),
        planRepository: repo,
        tab: HomeTab.plan,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('가방 싸기'));
    await tester.pumpAndSettle();
    expect(find.textContaining('부산 1박 2일'), findsOneWidget);

    await tester.tap(find.text('2박 3일'));
    await tester.tap(find.text('충전기'));
    await tester.pumpAndSettle();
    expect(find.textContaining('1 / '), findsOneWidget);
    final saved = (await repo.fetchAll()).single;
    expect(saved.nights, 2);
    expect(saved.packed, ['충전기']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('작은 화면 · 큰 글자에서도 넘치지 않는다', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await tester.pumpWidget(
      testApp(
        items: FakeItemRepository(seed: demoItems),
        plans: [Plan(id: '1', title: '제주 여행', date: testNow, type: '여행')],
        tab: HomeTab.plan,
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('가방 싸기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('가방 싸기'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 8; i++) {
      await tester.drag(find.byType(ListView).last, const Offset(0, -500));
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
  });
}
