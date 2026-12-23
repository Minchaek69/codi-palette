// 목록 화면 4상태 테스트 — 가짜 Repository를 넣어 서버 없이 돈다.
import 'dart:async';

import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:codi_palette/screens/item_detail_screen.dart';
import 'package:codi_palette/viewmodels/item_view_model.dart';
import 'package:codi_palette/widgets/garment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

/// 응답 순서를 테스트가 정하는 Repository
class _ManualRepo extends FakeItemRepository {
  final requests = <Completer<List<Item>>>[];

  @override
  Future<List<Item>> fetchAll() {
    requests.add(Completer());
    return requests.last.future;
  }
}

class _NoDelete extends FakeItemRepository {
  _NoDelete() : super(seed: sampleItems);

  @override
  Future<void> delete(String id) => Future.error(Exception('끊김'));
}

/// 지우는 데 400ms 걸리는 서버. 스크롤을 볼 수 있게 옷이 많다
class _BigRepo extends FakeItemRepository {
  _BigRepo()
    : super(
        seed: [
          for (var i = 0; i < 20; i++)
            Item(id: '$i', name: '옷 $i번', category: '상의'),
        ],
      );

  @override
  Future<void> delete(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    await super.delete(id);
  }
}

void main() {
  /// 목록(ListView · GridView)의 스크롤 위치
  ScrollPosition positionOf(WidgetTester tester, Type list) => tester
      .state<ScrollableState>(
        find
            .descendant(
              of: find.byType(list),
              matching: find.byType(Scrollable),
            )
            .first,
      )
      .position;

  testWidgets('데이터 상태: 목록이 보이고, 상세에서 담은 코디가 목록에도 반영된다', (tester) async {
    await tester.pumpWidget(
      testApp(items: FakeItemRepository(seed: sampleItems)),
    );
    await tester.pumpAndSettle();

    expect(find.text('베이지 니트'), findsOneWidget);
    expect(find.text('카멜 코트'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsNWidgets(2));

    // 상세로 이동 → 코디에 담기
    await tester.tap(find.text('베이지 니트'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('코디에 담기'));
    await tester.pumpAndSettle();
    expect(find.text('코디에서 빼기'), findsOneWidget);

    // 뒤로 → 목록의 하트도 채워져 있다 (Provider로 같은 상태 공유)
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsWidgets);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });

  testWidgets('빈 상태: 서버가 빈 배열을 주면 안내가 보인다', (tester) async {
    await tester.pumpWidget(testApp(items: FakeItemRepository()));
    await tester.pumpAndSettle();

    expect(find.text('아직 옷장에 옷이 없어요.'), findsOneWidget);
  });

  testWidgets('오류 상태: 실패하면 다시 시도 버튼이 보인다', (tester) async {
    await tester.pumpWidget(testApp(items: FakeItemRepository(fail: true)));
    await tester.pumpAndSettle();

    expect(find.text('정보를 불러오지 못했습니다.'), findsOneWidget);
    expect(find.text('다시 시도'), findsOneWidget);
  });

  testWidgets('데모 스위치 empty: 데이터가 있어도 빈 상태를 일부러 볼 수 있다', (tester) async {
    await tester.pumpWidget(
      testApp(
        items: FakeItemRepository(seed: sampleItems),
        demoState: DemoState.empty,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('아직 옷장에 옷이 없어요.'), findsOneWidget);
  });

  testWidgets('스타일 전환: 옷장으로 바꿔도 같은 아이템과 담은 코디가 유지된다', (tester) async {
    await tester.pumpWidget(
      testApp(items: FakeItemRepository(seed: sampleItems)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Garment), findsNothing); // 처음은 색 띠
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('옷 그림'));
    await tester.pumpAndSettle();

    expect(find.byType(Garment), findsNWidgets(2));
    expect(find.text('베이지 니트'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });

  testWidgets('종류 필터: 개수가 보이고, 고른 종류만 남고, 없으면 따로 안내한다', (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    expect(find.text('전체 2'), findsOneWidget);

    await tester.tap(find.text('상의 1'));
    await tester.pumpAndSettle();
    expect(find.text('베이지 니트'), findsOneWidget);
    expect(find.text('카멜 코트'), findsNothing);

    await tester.tap(find.text('하의 0'));
    await tester.pumpAndSettle();
    expect(find.text('이 종류의 옷은 아직 없어요.'), findsOneWidget);
    await tester.tap(find.text('전체 보기'));
    await tester.pumpAndSettle();
    expect(find.text('카멜 코트'), findsOneWidget);
  });

  testWidgets('상세에서 삭제: 확인해야 지워지고 목록으로 돌아온다', (tester) async {
    final repo = FakeItemRepository(seed: sampleItems);
    await tester.pumpWidget(testApp(items: repo));
    await tester.pumpAndSettle();
    await tester.tap(find.text('베이지 니트'));
    await tester.pumpAndSettle();
    expect(find.text('두께 · 보통'), findsOneWidget);
    expect(find.text('분위기 · 단정'), findsOneWidget);

    await tester.tap(find.byTooltip('삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(repo.colors.length, 2);

    await tester.tap(find.byTooltip('삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn-delete')));
    await tester.pumpAndSettle();
    expect(repo.colors.single.name, '카멜 코트');
    expect(find.byType(ItemDetailScreen), findsNothing);
    expect(find.text('베이지 니트'), findsNothing);
  });

  testWidgets('삭제에 실패하면 안내하고 상세에 남는다', (tester) async {
    await tester.pumpWidget(testApp(items: _NoDelete()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('베이지 니트'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn-delete')));
    await tester.pumpAndSettle();
    expect(find.textContaining('삭제하지 못했습니다'), findsOneWidget);
    expect(find.byType(ItemDetailScreen), findsOneWidget);
  });

  testWidgets('후보 옷은 옷장 목록에 없고, 상세에서 코디에 담을 수 없다', (tester) async {
    final wish = sampleItems.first.copyWith(id: '9', name: '후보', owned: false);
    await tester.pumpWidget(
      testApp(items: FakeItemRepository(seed: [...sampleItems, wish])),
    );
    await tester.pumpAndSettle();
    expect(find.text('전체 2'), findsOneWidget);

    final nav = Navigator.of(tester.element(find.text('전체 2')));
    unawaited(
      nav.push(
        MaterialPageRoute<void>(builder: (_) => ItemDetailScreen(card: wish)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('살까 고민 중'), findsOneWidget);
    expect(find.text('코디에 담기'), findsNothing);
  });

  testWidgets('메뉴: 탭으로 옮기고, 옷 추가 폼을 연다', (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    final tab = tester.element(find.text('전체 2')).read<HomeTab>();
    Future<void> openMenu(String entry) async {
      tester
          .firstState<ScaffoldState>(find.byType(Scaffold).at(1))
          .openDrawer();
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(of: find.byType(Drawer), matching: find.text(entry)),
      );
      await tester.pumpAndSettle();
    }

    await openMenu('일정');
    expect(tab.index, HomeTab.plan);
    tab.go(HomeTab.closet);
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsNothing); // 돌아와도 닫혀 있다

    await openMenu('옷 추가');
    expect(find.byKey(const Key('field-name')), findsOneWidget);
  });

  testWidgets('지우는 중에 뒤로 가도 옷장까지 닫히지 않는다', (tester) async {
    final repo = _BigRepo();
    await tester.pumpWidget(testApp(items: repo));
    await tester.pumpAndSettle();
    await tester.tap(find.text('옷 0번'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn-delete')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.binding.handlePopRoute(); // 기기의 뒤로
    await tester.pumpAndSettle();
    expect(find.byType(ItemDetailScreen), findsNothing);
    expect(find.byType(HomeShell), findsOneWidget);
    expect(repo.colors.length, 19);
  });

  testWidgets('다시 읽어도 보던 자리가 그대로다 (두 스타일 모두)', (tester) async {
    await tester.pumpWidget(testApp(items: _BigRepo()));
    await tester.pumpAndSettle();
    for (final (style, list) in [('색 띠', ListView), ('옷 그림', GridView)]) {
      await tester.tap(find.text(style));
      await tester.pumpAndSettle();
      ScrollPosition position() => positionOf(tester, list);
      await tester.drag(find.byType(list), const Offset(0, -300));
      await tester.pumpAndSettle();
      final before = position().pixels;
      expect(before, greaterThan(200));
      await tester.tap(find.byTooltip('새로고침'));
      await tester.pumpAndSettle();
      expect(position().pixels, before);
    }
  });

  testWidgets('맨 아래 옷을 지우면 남은 목록의 끝에 머문다', (tester) async {
    await tester.pumpWidget(testApp(items: _BigRepo()));
    await tester.pumpAndSettle();
    ScrollPosition position() => positionOf(tester, ListView);
    position().jumpTo(position().maxScrollExtent);
    await tester.pumpAndSettle();
    await tester.tap(find.text('옷 19번'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn-delete')));
    await tester.pumpAndSettle();
    expect(find.text('옷 18번').hitTestable(), findsOneWidget);
    expect(position().pixels, position().maxScrollExtent);
  });

  testWidgets('위쪽 숫자 칩은 무엇을 센 것인지 읽어 준다', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('코디에 담은 옷 0벌'), findsOneWidget);
    expect(find.byTooltip('코디에 담은 옷 수'), findsOneWidget);
    semantics.dispose();
  });

  testWidgets('좁은 화면 · 큰 글자에서 목록 · 상세 · 메뉴가 넘치지 않는다', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    for (final style in ['옷 그림', '색 띠']) {
      await tester.tap(find.text(style));
      await tester.pumpAndSettle();
      await tester.tap(find.text('베이지 니트'));
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
    }
    tester.firstState<ScaffoldState>(find.byType(Scaffold).at(1)).openDrawer();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  test('겹친 요청: 늦게 온 옛 응답이 새 목록을 덮지 않는다', () async {
    final repo = _ManualRepo();
    final vm = ItemViewModel(repo);
    final old = vm.itemsFuture;
    vm.load();
    repo.requests[1].complete([sampleItems[1]]);
    await vm.itemsFuture;
    repo.requests[0].complete([sampleItems[0]]);
    expect((await old).single.name, '카멜 코트'); // 옛 요청도 새 결과로 이어진다
    expect(vm.lastLoaded.single.name, '카멜 코트');
  });
}
