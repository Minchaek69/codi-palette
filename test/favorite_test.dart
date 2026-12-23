// 최애 · 입을 날 · 고정 테스트 — 서버에 저장되고, 실패하면 되돌아가고, 그날의 추천에 꼭 들어가는지 본다.
import 'dart:async';
import 'small_closet.dart';

import 'package:codi_palette/data/plan_repository.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/plan.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:codi_palette/screens/item_detail_screen.dart';
import 'package:codi_palette/screens/item_form_screen.dart';
import 'package:codi_palette/screens/today_screen.dart';
import 'package:codi_palette/viewmodels/item_view_model.dart';
import 'package:codi_palette/widgets/outfit_card.dart';
import 'package:codi_palette/widgets/state_views.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

final _today = dayOf(testNow);
DateTime _day(int n) => DateTime(_today.year, _today.month, _today.day + n);

/// PATCH를 언제 끝낼지 테스트가 정하는 서버
class _SlowPatch extends FakeItemRepository {
  _SlowPatch() : super(seed: sampleItems);
  final gates = <Completer<void>>[];

  @override
  Future<Item> update(Item card) async {
    gates.add(Completer());
    await gates.last.future;
    return super.update(card);
  }
}

class _NoPatch extends FakeItemRepository {
  _NoPatch() : super(seed: sampleItems);

  @override
  Future<Item> update(Item card) => Future.error(Exception('끊김'));
}

void main() {
  void phone(WidgetTester tester, [Size size = const Size(400, 2600)]) {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> tap(WidgetTester tester, Finder f) async {
    await tester.ensureVisible(f.first);
    await tester.pumpAndSettle();
    await tester.tap(f.first);
    await tester.pumpAndSettle();
  }

  group('최애 저장', () {
    test('누르자마자 바뀌고, 서버에 저장되어 앱을 다시 켜도 남는다', () async {
      final repo = FakeItemRepository(seed: sampleItems);
      final vm = ItemViewModel(repo);
      await vm.itemsFuture;
      final future = vm.itemsFuture;
      final saved = vm.togglePalette('1');
      expect(vm.isInPalette('1'), isTrue);
      expect(vm.paletteCount, 1);
      expect(vm.itemsFuture, same(future)); // 목록을 다시 읽지 않는다
      expect(await saved, isTrue);
      expect(repo.colors.first.favorite, isTrue);

      final again = ItemViewModel(repo);
      await again.itemsFuture;
      expect(again.paletteItems.single.name, '베이지 니트');
    });

    test('실패하면 되돌리고 false를 돌려준다', () async {
      final vm = ItemViewModel(_NoPatch());
      await vm.itemsFuture;
      final saved = vm.togglePalette('1');
      expect(vm.isInPalette('1'), isTrue);
      expect(await saved, isFalse);
      expect(vm.isInPalette('1'), isFalse);
    });

    test('빨리 여러 번 눌러도 마지막 상태로 끝난다', () async {
      final repo = _SlowPatch();
      final vm = ItemViewModel(repo);
      await vm.itemsFuture;
      final first = vm.togglePalette('1'); // 켬
      await pumpEventQueue();
      expect(repo.gates, hasLength(1));
      unawaited(vm.togglePalette('1')); // 끔 — 앞의 것이 끝난 뒤에 보낸다
      expect(repo.gates, hasLength(1));
      repo.gates[0].complete();
      await pumpEventQueue();
      expect(repo.gates, hasLength(2));
      repo.gates[1].complete();
      expect(await first, isTrue);
      expect(vm.isInPalette('1'), isFalse);
      expect(repo.colors.first.favorite, isFalse);
    });

    test('저장하는 사이에 목록을 다시 읽어도 누른 하트가 꺼지지 않는다', () async {
      final repo = _SlowPatch();
      final vm = ItemViewModel(repo);
      await vm.itemsFuture;
      final saved = vm.togglePalette('1');
      await pumpEventQueue();
      vm.load(); // 서버에는 아직 옛 값이 있다
      await vm.itemsFuture;
      expect(vm.isInPalette('1'), isTrue);
      repo.gates.single.complete();
      expect(await saved, isTrue);
      expect(vm.isInPalette('1'), isTrue);
    });

    testWidgets('목록에서 누르면 깜빡이지 않고 바뀌고, 실패하면 안내한다', (tester) async {
      await tester.pumpWidget(testApp(items: _NoPatch()));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('최애로 담기').first);
      await tester.pump();
      expect(find.byType(LoadingView), findsNothing);
      await tester.pumpAndSettle();
      expect(find.textContaining('최애를 저장하지 못했어요'), findsOneWidget);
      expect(find.byTooltip('최애 빼기'), findsNothing);
    });
  });

  test('입을 날: 지난 날은 저장할 때 조용히 지우고, 같은 날은 한 번만 적는다', () async {
    final repo = FakeItemRepository(
      seed: [
        sampleItems.first.copyWith(wearOn: ['2026-12-01', '2026-12-25']),
      ],
    );
    final vm = ItemViewModel(repo);
    await vm.itemsFuture;
    await vm.setWearDay('1', _day(1), on: true, today: _today);
    await vm.setWearDay('1', _day(1), on: true, today: _today);
    expect(repo.colors.single.wearOn, ['2026-12-25', '2026-12-24']);
    await vm.setWearDay('1', _day(2), on: false, today: _today);
    expect(repo.colors.single.wearOn, ['2026-12-24']);
  });

  testWidgets('상세에서 입을 날을 고르면 이름표와 옷장 표시가 생기고, × 로 뺀다', (tester) async {
    phone(tester, const Size(390, 844));
    final repo = FakeItemRepository(seed: sampleItems);
    await tester.pumpWidget(
      testApp(
        items: repo,
        plans: [Plan(id: '1', title: '저녁 약속', date: _day(1))],
      ),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.text('베이지 니트'));
    await tap(tester, find.text('언제 입을까요?'));
    expect(find.text('저녁 약속'), findsOneWidget);
    expect(find.text('5°'), findsNWidgets(7));
    await tap(tester, find.byKey(ValueKey('wear-${dayKey(_day(1))}')));
    expect(repo.colors.first.wearOn, ['2026-12-24']);

    await tap(tester, find.text('날짜 고르기'));
    await tap(tester, find.text('31'));
    await tap(tester, find.text('고르기'));
    expect(repo.colors.first.wearOn, ['2026-12-24', '2026-12-31']);
    await tap(tester, find.text('다 골랐어요'));

    expect(find.text('12/24 (목)에 입어요'), findsOneWidget);
    await tap(tester, find.byTooltip('12/31 (목) 빼기'));
    expect(repo.colors.first.wearOn, ['2026-12-24']);
    expect(find.text('12/31 (목)에 입어요'), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('내일'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('입을 날 창: 저장하지 못하면 그 자리에서 알린다', (tester) async {
    phone(tester, const Size(320, 640));
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(testApp(items: _NoPatch()));
    await tester.pumpAndSettle();
    await tap(tester, find.byType(Hero)); // 큰 글씨라 이름에 보이지 않는 글자가 섞인다
    await tap(tester, find.text('언제 입을까요?'));
    await tap(tester, find.byKey(ValueKey('wear-${dayKey(_today)}')));
    expect(find.textContaining('저장하지 못했어요'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('같은 자리의 옷이 겹치면 나중에 넣은 옷을 쓴다. 원피스는 위아래를 맡는다', () {
    Item of(String id, String category, {bool on = true}) => Item(
      id: id,
      name: id,
      category: category,
      wearOn: [if (on) dayKey(_today)],
    );
    List<String> use(List<Item> closet) => [
      for (final i in reservedOn(closet, _today).use) i.id,
    ];
    expect(use([of('a', '상의'), of('b', '상의'), of('c', '상의', on: false)]), [
      'b',
    ]);
    expect(use([of('a', '상의'), of('b', '하의'), of('d', '원피스')]), ['d']);
    expect(use([of('d', '원피스'), of('b', '하의')]), ['b']);
    expect(use([of('x', '모르는 종류')]), isEmpty);
    expect(
      reservedOn([of('a', '상의'), of('b', '상의')], _today).leftOut.single.id,
      'a',
    );
  });

  Iterable<OutfitCard> cards(WidgetTester tester) =>
      tester.widgetList<OutfitCard>(find.byType(OutfitCard));

  testWidgets('이날 입기로 한 옷은 날씨에 안 맞아도 모든 추천에 들고, 아쉬운 점을 알린다', (tester) async {
    phone(tester);
    final thin = Item(
      id: 'thin',
      name: '린넨 반팔티',
      category: '상의',
      warmth: 1,
      look: '캐주얼',
      wearOn: [dayKey(_today)],
    );
    await tester.pumpWidget(
      testApp(
        items: FakeItemRepository(seed: [...smallCloset, thin]),
        tab: HomeTab.today,
      ),
    );
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      final outfit = cards(tester).single.outfit;
      expect(outfit.items.map((i) => i.id), contains('thin'));
      expect(outfit.cautions.join(), contains('린넨 반팔티'));
      expect(find.text('이날 입기로 한 옷'), findsOneWidget);
      await tap(tester, find.byTooltip('다른 추천'));
    }
    // 정하지 않은 날에는 표시가 없다
    await tap(tester, find.byKey(ValueKey('day-${dayKey(_day(1))}')));
    expect(find.text('이날 입기로 한 옷'), findsNothing);
  });

  testWidgets('고정은 앱을 다시 켜도 남고, 풀면 저절로 생긴 일정까지 사라진다', (tester) async {
    phone(tester);
    final plans = MemoryPlanRepository(seed: const []);
    Future<void> start() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        testApp(
          items: FakeItemRepository(seed: smallCloset),
          planRepository: plans,
          tab: HomeTab.today,
        ),
      );
      await tester.pumpAndSettle();
    }

    await start();
    await tap(tester, find.text('오늘은 이걸로 고정'));
    await start();
    expect(find.text('고정했어요'), findsOneWidget);
    expect(find.byTooltip('다른 추천'), findsNothing);
    await tap(tester, find.text('고정 풀기'));
    expect(await plans.fetchAll(), isEmpty);
    expect(find.text('오늘은 이걸로 고정'), findsOneWidget);
  });

  testWidgets('같은 날 일정이 둘이면 겉옷과 윗옷이 똑같이 시작하지 않는다', (tester) async {
    phone(tester, const Size(400, 4000));
    await tester.pumpWidget(
      testApp(
        items: FakeItemRepository(seed: smallCloset),
        plans: [
          Plan(id: '1', title: '점심', date: _today, type: '데이트', time: '12:00'),
          Plan(id: '2', title: '저녁', date: _today, type: '데이트', time: '18:00'),
        ],
        tab: HomeTab.today,
      ),
    );
    await tester.pumpAndSettle();
    Set<String> upper(OutfitCard c) => {
      for (final i in c.outfit.items)
        if (const {'아우터', '상의', '원피스'}.contains(i.category)) i.id,
    };
    final [a, b] = cards(tester).map(upper).toList();
    expect(a, isNot(b));
  });

  group('수정 폼', () {
    const wish = Item(
      id: '9',
      name: '울 머플러',
      category: '포인트',
      owned: false,
      link: 'https://shop.example.com/1',
      price: '39,000원',
    );

    Future<FakeItemRepository> edit(WidgetTester tester, Item item) async {
      phone(tester, const Size(400, 3000));
      final repo = FakeItemRepository(seed: [item]);
      await tester.pumpWidget(testApp(items: repo));
      await tester.pumpAndSettle();
      final nav = tester.state<NavigatorState>(find.byType(Navigator).first);
      unawaited(
        nav.push(
          MaterialPageRoute<void>(builder: (_) => ItemDetailScreen(card: item)),
        ),
      );
      await tester.pumpAndSettle();
      return repo;
    }

    testWidgets('고치지 않은 최애 · 입을 날 · 링크 · 가격을 지우지 않는다', (tester) async {
      final repo = await edit(
        tester,
        wish.copyWith(owned: true, wearOn: ['2026-12-25']),
      );
      // 상세에서 방금 바꾼 최애까지 폼으로 이어진다
      await tap(tester, find.byTooltip('최애로 담기'));
      await tap(tester, find.byTooltip('수정'));
      expect(find.text('더 적기'), findsNothing);
      await tester.enterText(find.byKey(const Key('field-name')), '새 머플러');
      await tap(tester, find.byKey(const Key('btn-save')));
      final saved = repo.colors.single;
      expect(saved.name, '새 머플러');
      expect(
        (saved.favorite, saved.link, saved.price),
        (true, wish.link, wish.price),
      );
      expect(saved.wearOn, ['2026-12-25']);
      expect(find.text('새 머플러'), findsWidgets);
    });

    testWidgets('위시는 링크 · 가격을 고치고, 틀린 주소는 저장하지 않는다', (tester) async {
      final repo = await edit(tester, wish.copyWith(link: '', price: ''));
      await tap(tester, find.byTooltip('수정'));
      expect(find.byType(ItemFormScreen), findsOneWidget);
      expect(find.byKey(const Key('field-price')), findsNothing); // 접혀 있다
      await tap(tester, find.text('더 적기'));
      await tester.enterText(find.byKey(const Key('field-price')), '29,000원');
      final link = find.byKey(const Key('field-product-link'));
      await tester.enterText(link, 'http://a');
      await tap(tester, find.text('더 적기')); // 접어 두어도 틀린 칸은 펴서 알려 준다
      await tap(tester, find.byKey(const Key('btn-save')));
      expect(find.text('https://로 시작하는 주소를 넣어 주세요.'), findsOneWidget);
      expect(repo.colors.single.price, '');
      await tester.enterText(link, 'https://shop.example.com/2');
      await tap(tester, find.byKey(const Key('btn-save')));
      expect(repo.colors.single.price, '29,000원');
      expect(repo.colors.single.link, 'https://shop.example.com/2');
    });
  });
}
