// 메뉴에서 여는 화면(최애 · 색 매칭 · 종류 통계)과 넓은 창 · 큰 글자 · 흰 옷 테두리 테스트
import 'package:codi_palette/viewmodels/plan_view_model.dart';
import 'package:codi_palette/viewmodels/diary_view_model.dart';
import 'package:codi_palette/data/plan_repository.dart';
import 'package:codi_palette/data/diary_repository.dart';
import 'dart:async';

import 'package:codi_palette/data/profile_repository.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/screens/closet_screen.dart';
import 'package:codi_palette/screens/item_detail_screen.dart';
import 'package:codi_palette/screens/item_form_screen.dart';
import 'package:codi_palette/screens/match_screen.dart';
import 'package:codi_palette/screens/palette_screen.dart';
import 'package:codi_palette/viewmodels/item_view_model.dart';
import 'package:codi_palette/viewmodels/settings_view_model.dart';
import 'package:codi_palette/widgets/collage.dart';
import 'package:codi_palette/widgets/garment.dart';
import 'package:codi_palette/widgets/state_views.dart';
import 'package:codi_palette/widgets/sticker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

/// 처음에는 꺼져 있다가 [on]을 켜면 응답하는 서버
class _OffThenOn extends FakeItemRepository {
  _OffThenOn() : super(seed: sampleItems);
  bool on = false;

  @override
  Future<List<Item>> fetchAll() =>
      on ? super.fetchAll() : Future.error(Exception('꺼짐'));
}

const _menu = {'최애': PaletteScreen, '색 매칭': MatchScreen, '종류 통계': ClosetScreen};

Future<void> openMenu(WidgetTester tester, String entry) async {
  tester.firstState<ScaffoldState>(find.byType(Scaffold).at(1)).openDrawer();
  await tester.pumpAndSettle();
  final item = find.descendant(
    of: find.byType(Drawer),
    matching: find.text(entry),
  );
  await tester.scrollUntilVisible(
    item,
    100,
    scrollable: find.descendant(
      of: find.byType(Drawer),
      matching: find.byType(Scrollable),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(item);
}

void windowSize(WidgetTester tester, double width, double height) {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  for (final MapEntry(key: entry, value: screen) in _menu.entries) {
    testWidgets('$entry: 서버가 꺼져 있으면 오류와 다시 시도를 보이고, 켜지면 이어진다', (tester) async {
      final repo = _OffThenOn();
      await tester.pumpWidget(testApp(items: repo));
      await tester.pumpAndSettle();
      await openMenu(tester, entry);
      await tester.pumpAndSettle();
      Finder inScreen(Finder f) =>
          find.descendant(of: find.byType(screen), matching: f);
      expect(inScreen(find.byType(ErrorView)), findsOneWidget);
      expect(find.text('내 옷 0벌 · 최애 0벌'), findsNothing);

      repo.on = true;
      await tester.tap(inScreen(find.text('다시 시도')));
      await tester.pump();
      expect(inScreen(find.byType(LoadingView)), findsOneWidget);
      await tester.pumpAndSettle();
      expect(inScreen(find.byType(ErrorView)), findsNothing);
      expect(
        find.text(switch (entry) {
          '최애' => '아직 최애가 없어요.',
          '색 매칭' => '내 옷을 기준으로',
          _ => '내 옷 2벌 · 최애 0벌',
        }, skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets('$entry: 움직임 줄이기를 켜면 바로 열린다', (tester) async {
      await tester.pumpWidget(testApp());
      await tester.pumpAndSettle();
      tester
          .element(find.text('전체 2'))
          .read<SettingsViewModel>()
          .setForceReduceMotion(true);
      await openMenu(tester, entry);
      await tester.pump();
      await tester.pump();
      final route = ModalRoute.of(tester.element(find.byType(screen)))!;
      expect(route.transitionDuration, Duration.zero);
      expect(route.animation!.isCompleted, isTrue);
    });
  }

  testWidgets('색 매칭: 옷장이 비었으면 다음 할 일을 알려 준다', (tester) async {
    windowSize(tester, 390, 1000);
    await tester.pumpWidget(testApp(items: FakeItemRepository()));
    await tester.pumpAndSettle();
    await openMenu(tester, '색 매칭');
    await tester.pumpAndSettle();
    expect(find.text('옷장에 옷을 추가하면 비슷한 색을 찾아 드려요.'), findsOneWidget);
  });

  testWidgets('종류 통계: 좁은 화면 · 두 배 글자에서도 이름이 넘치지 않는다', (tester) async {
    windowSize(tester, 320, 640);
    // 다른 탭과 섞이지 않게 이 화면만 띄운다
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(
            create: (_) => ItemViewModel(FakeItemRepository(seed: sampleItems)),
          ),
          ChangeNotifierProvider(
            create: (_) => SettingsViewModel(MemoryProfileRepository()),
          ),
          ChangeNotifierProvider(
            create: (_) => PlanViewModel(MemoryPlanRepository()),
          ),
          ChangeNotifierProvider(
            create: (_) => DiaryViewModel(MemoryDiaryRepository()),
          ),
        ],
        child: const MaterialApp(home: ClosetScreen()),
      ),
    );
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final scale in [1.6, 2.0]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$scale배');
    }
  });

  testWidgets('넓은 창: 내용이 가운데 640px에 모이고 옷 추가 버튼은 그 안에 있다', (tester) async {
    windowSize(tester, 1280, 900);
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    void centred(Finder finder) {
      final box = tester.getRect(finder);
      expect(box.left, greaterThanOrEqualTo(320), reason: '$finder');
      expect(box.right, lessThanOrEqualTo(960), reason: '$finder');
    }

    centred(find.text('전체 2'));
    centred(find.text('베이지 니트'));
    centred(find.byIcon(Icons.favorite_border).first);
    final fab = find.byType(FloatingActionButton);
    centred(fab);
    expect(tester.getRect(fab).right, 960);

    await tester.tap(fab);
    await tester.pumpAndSettle();
    expect(find.byType(ItemFormScreen), findsOneWidget);
    centred(find.byKey(const Key('field-name')));
    centred(find.byKey(const Key('btn-save')));
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(find.text('베이지 니트'));
    await tester.pumpAndSettle();
    centred(
      find.descendant(
        of: find.byType(ItemDetailScreen),
        matching: find.byType(Hero),
      ),
    );
    await tester.pageBack();
    await tester.pumpAndSettle();

    await openMenu(tester, '색 매칭');
    await tester.pumpAndSettle();
    await tester.tap(find.text('직접 맞추기'));
    await tester.pumpAndSettle();
    centred(find.byType(Slider).first);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await openMenu(tester, '종류 통계');
    await tester.pumpAndSettle();
    centred(find.text('원피스'));
    centred(find.text('내 옷 2벌 · 최애 0벌'));
  });

  testWidgets('흰 옷 스티커에도 흰 테두리와 그림자가 있어 색지에 묻히지 않는다', (tester) async {
    const white = Item(id: '1', name: '화이트 셔츠', category: '상의', hex: '#F4F4F1');
    await tester.pumpWidget(testApp(items: FakeItemRepository(seed: [white])));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('최애로 담기'));
    await tester.pumpAndSettle();
    await openMenu(tester, '최애');
    await tester.pumpAndSettle();
    final sticker = tester.widget<Sticker>(find.byType(Sticker));
    expect(sticker.cut, isTrue);
    expect(sticker.color, white.swatch);
  });

  const shirt = Item(id: '3', name: '화이트 셔츠', category: '상의');

  testWidgets('최애: 한 벌이면 콜라주로, 같은 종류가 겹치면 서로 가리지 않게 붙인다', (tester) async {
    windowSize(tester, 390, 844);
    await tester.pumpWidget(
      testApp(items: FakeItemRepository(seed: [...sampleItems, shirt])),
    );
    await tester.pumpAndSettle();
    final vm = tester.element(find.text('전체 3')).read<ItemViewModel>()
      ..togglePalette('1')
      ..togglePalette('2');
    await openMenu(tester, '최애');
    await tester.pumpAndSettle();
    expect(find.byType(OutfitCollage), findsOneWidget);

    vm.togglePalette('3');
    await tester.pumpAndSettle();
    expect(find.byType(OutfitCollage), findsNothing);
    final centers = {
      for (final e in find.byType(ItemPicture).evaluate())
        tester.getCenter(find.byWidget(e.widget)),
    };
    expect(centers.length, 3);

    // 장마다 붙은 × 로 그 옷만 뺀다
    await tester.tap(find.byTooltip('화이트 셔츠 최애 빼기'));
    await tester.pumpAndSettle();
    expect(vm.isInPalette('3'), isFalse);
    expect(find.byType(OutfitCollage), findsOneWidget);
    // 한 벌일 때는 이름 옆 하트로 뺀다
    await tester.tap(find.byTooltip('카멜 코트 최애 빼기'));
    await tester.pumpAndSettle();
    expect(vm.paletteItems.single.name, '베이지 니트');

    // 스티커를 누르면 상세가 열린다
    await tester.tap(find.byType(ItemPicture).first);
    await tester.pumpAndSettle();
    expect(find.byType(ItemDetailScreen), findsOneWidget);
  });

  testWidgets('종류 통계: 종류마다 옷 수만큼 스티커를 놓고, 화면 읽기로도 센다', (tester) async {
    windowSize(tester, 390, 1000);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(
      testApp(items: FakeItemRepository(seed: [...sampleItems, shirt])),
    );
    await tester.pumpAndSettle();
    await openMenu(tester, '종류 통계');
    await tester.pumpAndSettle();
    expect(find.text('상의가\n제일 많아요'), findsOneWidget);
    expect(find.byType(ItemPicture), findsNWidgets(3));
    for (final label in ['상의 2벌', '아우터 1벌', '하의 0벌']) {
      expect(find.bySemanticsLabel(label), findsOneWidget, reason: label);
    }
    semantics.dispose();
  });

  testWidgets('색 매칭: 내 옷을 누르면 목표 색이 되고, 배색은 띠로 보인다', (tester) async {
    windowSize(tester, 390, 1400);
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    await openMenu(tester, '색 매칭');
    await tester.pumpAndSettle();
    // 처음에는 색이 가장 또렷한 옷으로 찾고, 그 옷 자신은 빼고 견준다
    expect(find.text('카멜'), findsOneWidget);
    expect(find.text('#A9774B'), findsOneWidget);
    expect(find.text('비슷한 색은 아직 없어요. 그중 가장 가까운 옷이에요.'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('상의 베이지 니트'));
    await tester.pumpAndSettle();
    expect(find.text('베이지'), findsOneWidget);
    expect(find.text('#E8DCC8'), findsOneWidget);

    // 접어 둔 막대로 직접 맞추면 옷 대신 색 이름이 제목이 된다
    expect(find.byType(Slider), findsNothing);
    await tester.tap(find.text('직접 맞추기'));
    await tester.pumpAndSettle();
    expect(find.byType(Slider), findsNWidgets(4));
    tester.widget<Slider>(find.byType(Slider).at(2)).onChanged!(0);
    await tester.pumpAndSettle();
    expect(find.text('#E8DC00'), findsOneWidget);
    expect(find.text('목표 색'), findsOneWidget);

    await tester.tap(find.text('어울리는 색'));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('보색 · 유사도'));
    await tester.pumpAndSettle();
    expect(find.byType(ItemDetailScreen), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('메뉴 화면들과 상세: 320px · 1.6배 글자에서 넘치지 않는다', (tester) async {
    windowSize(tester, 320, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      testApp(
        items: FakeItemRepository(
          seed: [
            sampleItems.first.copyWith(
              note: '메모' * 40,
              wearOn: ['2026-12-23', '2026-12-31'],
            ),
            sampleItems.last,
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    tester.element(find.text('전체 2')).read<ItemViewModel>()
      ..togglePalette('1')
      ..togglePalette('2');
    await tester.pumpAndSettle();
    for (final page in [
      const PaletteScreen(),
      const MatchScreen(),
      const ClosetScreen(),
      ItemDetailScreen(card: sampleItems.first),
    ]) {
      unawaited(
        Navigator.of(
          tester.element(find.text('전체 2')),
        ).push(MaterialPageRoute<void>(builder: (_) => page)),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$page');
      if (page is MatchScreen) {
        await tester.tap(find.text('어울리는 색'));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
  });
}
