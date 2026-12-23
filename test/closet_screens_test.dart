// 메뉴에서 여는 화면(내 코디 · 색 매칭 · 종류 통계)과 넓은 창 · 큰 글자 · 흰 옷 테두리 테스트
import 'package:codi_palette/data/profile_repository.dart';
import 'package:codi_palette/logic/outfit.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/screens/closet_screen.dart';
import 'package:codi_palette/screens/item_detail_screen.dart';
import 'package:codi_palette/screens/item_form_screen.dart';
import 'package:codi_palette/screens/match_screen.dart';
import 'package:codi_palette/screens/palette_screen.dart';
import 'package:codi_palette/viewmodels/item_view_model.dart';
import 'package:codi_palette/viewmodels/settings_view_model.dart';
import 'package:codi_palette/widgets/garment.dart';
import 'package:codi_palette/widgets/outfit_card.dart';
import 'package:codi_palette/widgets/state_views.dart';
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

const _menu = {
  '내 코디': PaletteScreen,
  '색 매칭': MatchScreen,
  '종류 통계': ClosetScreen,
};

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
      expect(find.text('내 옷 0벌 · 코디에 담은 옷 0벌'), findsNothing);

      repo.on = true;
      await tester.tap(inScreen(find.text('다시 시도')));
      await tester.pump();
      expect(inScreen(find.byType(LoadingView)), findsOneWidget);
      await tester.pumpAndSettle();
      expect(inScreen(find.byType(ErrorView)), findsNothing);
      expect(
        find.text(switch (entry) {
          '내 코디' => '아직 코디에 담은 옷이 없습니다.',
          '색 매칭' => '내 옷을 기준으로',
          _ => '내 옷 2벌 · 코디에 담은 옷 0벌',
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

    centred(find.byType(SegmentedButton<AppStyle>));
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
    centred(find.byType(Slider).first);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await openMenu(tester, '종류 통계');
    await tester.pumpAndSettle();
    centred(find.text('원피스'));
    centred(find.text('내 옷 2벌 · 코디에 담은 옷 0벌'));
  });

  testWidgets('흰 옷의 색 견본에도 테두리가 보인다', (tester) async {
    const white = Item(id: '1', name: '화이트 셔츠', category: '상의', hex: '#F4F4F1');
    await tester.pumpWidget(testApp(items: FakeItemRepository(seed: [white])));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pumpAndSettle();
    await openMenu(tester, '내 코디');
    await tester.pumpAndSettle();
    final box = tester.widget<DecoratedBox>(
      find.descendant(
        of: find.byType(ItemThumb),
        matching: find.byType(DecoratedBox),
      ),
    );
    expect((box.decoration as BoxDecoration).border, swatchBorder);
  });

  testWidgets('색 띠 코디 카드: 흰 옷 타일에도 테두리가 있다', (tester) async {
    const white = Item(id: '1', name: '화이트 셔츠', category: '상의', hex: '#F4F4F1');
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => SettingsViewModel(MemoryProfileRepository()),
        child: const MaterialApp(
          home: OutfitCard(outfit: Outfit(items: [white], score: 0)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final tile = tester
        .widgetList<Material>(find.byType(Material))
        .singleWhere((m) => m.color == white.swatch);
    expect((tile.shape! as OutlinedBorder).side, swatchBorder.top);
  });
}
