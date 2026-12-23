// 화면을 넘나드는 흐름 — 달력에서 고른 날이 오늘 탭으로, 위시가 영감 블록으로 이어진다.
import 'package:codi_palette/data/diary_repository.dart';
import 'package:codi_palette/data/look_repository.dart';
import 'package:codi_palette/data/plan_repository.dart';
import 'package:codi_palette/data/profile_repository.dart';
import 'package:codi_palette/main.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/plan.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:codi_palette/viewmodels/item_view_model.dart';
import 'package:codi_palette/widgets/outfit_blocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

/// 켤 때는 꺼져 있다가 나중에 켜지는 서버
class _Server {
  bool off = true;
  T check<T>(T value) => off ? throw Exception('서버 꺼짐') : value;
}

class _Items extends FakeItemRepository {
  _Items(this.server) : super(seed: sampleItems);
  final _Server server;
  @override
  Future<List<Item>> fetchAll() async => server.check(List.of(colors));
}

class _Plans extends MemoryPlanRepository {
  _Plans(this.server) : super(seed: const []);
  final _Server server;
  int reads = 0;
  @override
  Future<List<Plan>> fetchAll() async {
    reads++;
    return server.check(await super.fetchAll());
  }
}

class _Profile extends MemoryProfileRepository {
  _Profile(this.server);
  final _Server server;
  @override
  Future<Map<String, Object?>> fetch() async => server.check(data);
}

void main() {
  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('일정에서 고른 날짜의 코디 추천이 오늘 탭에 열린다', (tester) async {
    phone(tester);
    await tester.pumpWidget(
      testApp(
        tab: HomeTab.plan,
        plans: [
          Plan(
            id: '1',
            title: '저녁 약속',
            date: DateTime(2026, 12, 24),
            type: '데이트',
          ),
        ],
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('day-2026-12-24')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('코디 추천 보기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('코디 추천 보기'));
    await tester.pumpAndSettle();

    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      HomeTab.today,
    );
    await tester.scrollUntilVisible(
      find.text('저녁 약속'),
      200,
      scrollable: find
          .byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
          )
          .first,
    );
    expect(find.text('저녁 약속'), findsOneWidget);
  });

  testWidgets('위시를 영감 블록에 끼워 본다', (tester) async {
    phone(tester);
    const wish = Item(
      id: '9',
      name: '버건디 니트',
      category: '상의',
      hex: '#7A3B45',
      owned: false,
    );
    await tester.pumpWidget(
      testApp(
        items: FakeItemRepository(seed: [...sampleItems, wish]),
        tab: HomeTab.shop,
      ),
    );
    await tester.pumpAndSettle();
    // 항아리 안의 위시는 스티커뿐이고 이름은 화면 읽기에만 있다
    final inJar = find.byWidgetPredicate(
      (w) => w is Semantics && w.properties.label == '상의 버건디 니트',
    );
    await tester.ensureVisible(inJar);
    await tester.pumpAndSettle();
    await tester.tap(inJar);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('블록에서 입어 보기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('블록에서 입어 보기'));
    await tester.pumpAndSettle();

    expect(
      find.descendant(
        of: find.byType(OutfitBlocks),
        matching: find.text('버건디 니트'),
      ),
      findsOneWidget,
    );
  });

  int tabOf(WidgetTester tester) =>
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex;

  testWidgets('어제 켜 둔 앱을 아침에 다시 열면 오늘로 넘어간다', (tester) async {
    phone(tester);
    var now = testNow;
    final plans = _Plans(_Server()..off = false);
    await tester.pumpWidget(
      AppRoot(
        repository: FakeItemRepository(seed: sampleItems),
        plans: plans,
        looks: MemoryLookRepository(),
        profile: MemoryProfileRepository(),
        diary: MemoryDiaryRepository(),
        weather: FakeWeatherRepository(),
        now: () => now,
      ),
    );
    await tester.pumpAndSettle();
    Future<void> comeBack() async {
      for (final s in const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(s);
      }
      await tester.pumpAndSettle();
    }

    expect(find.text('12월 23일 (수)'), findsOneWidget);
    final reads = plans.reads;
    await comeBack(); // 같은 날이면 다시 읽지 않는다
    expect(plans.reads, reads);

    now = DateTime(2026, 12, 24, 8);
    await comeBack();
    expect(find.text('12월 24일 (목)'), findsOneWidget);
    expect(find.text('12월 23일 (수)'), findsNothing);

    await tester.tap(find.text('일정'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FloatingActionButton, '일정 추가'));
    await tester.pumpAndSettle();
    expect(find.text('2026년 12월 24일 (목)'), findsOneWidget);
  });

  testWidgets('뒤로 가기: 메뉴를 먼저 닫고, 다른 탭이면 오늘로 돌아간다', (tester) async {
    phone(tester);
    await tester.pumpWidget(testApp(tab: HomeTab.shop));
    await tester.pumpAndSettle();
    final exits = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'SystemNavigator.pop') exits.add(call.method);
        return null;
      },
    );
    Future<void> back() async {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    await tester.tap(find.byIcon(Icons.menu));
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsOneWidget);
    await back();
    expect(find.byType(Drawer), findsNothing);
    expect(tabOf(tester), HomeTab.shop);

    await back();
    expect(tabOf(tester), HomeTab.today);
    expect(exits, isEmpty);
    await back(); // 오늘에서는 앱을 나간다
    expect(exits, hasLength(1));
  });

  testWidgets('서버를 나중에 켜도 영감에서 다시 시도하면 설정이 돌아오고 저장된다', (tester) async {
    phone(tester);
    final server = _Server();
    final plans = _Plans(server);
    await tester.pumpWidget(
      testApp(
        items: _Items(server),
        planRepository: plans,
        profile: _Profile(server)..data['homeCity'] = '부산',
        tab: HomeTab.inspire,
      ),
    );
    await tester.pumpAndSettle();
    server.off = false;
    await tester.tap(find.text('다시 시도').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('부산 · '), findsOneWidget);
    await tester.tap(find.text('오늘 고정'));
    await tester.pumpAndSettle();
    expect(find.text('오늘은 이 코디로 고정했어요.'), findsOneWidget);
    expect(await plans.fetchAll(), hasLength(1));
  });

  testWidgets('옷만 다시 읽은 뒤에도 오늘 옷으로 정할 수 있다', (tester) async {
    phone(tester);
    final server = _Server();
    final plans = _Plans(server);
    await tester.pumpWidget(
      testApp(
        items: _Items(server),
        planRepository: plans,
        tab: HomeTab.inspire,
      ),
    );
    await tester.pumpAndSettle();
    server.off = false;
    tester
        .element(find.byType(NavigationBar))
        .read<ItemViewModel>()
        .load(); // 옷장 탭의 '다시 시도'
    await tester.pumpAndSettle();
    expect(find.byTooltip('일정 다시 불러오기'), findsOneWidget);
    await tester.tap(find.text('오늘 고정'));
    await tester.pumpAndSettle();
    expect(find.text('오늘은 이 코디로 고정했어요.'), findsOneWidget);
  });

  group('원피스가 놓인 블록에 바지 후보를 끼우면', () {
    const dress = Item(id: 'd', name: '니트 원피스', category: '원피스');
    const slacks = Item(id: 'w', name: '와이드 슬랙스', category: '하의', owned: false);

    Future<void> tryOn(WidgetTester tester, List<Item> items) async {
      phone(tester);
      await tester.pumpWidget(
        testApp(
          items: FakeItemRepository(seed: items),
          tab: HomeTab.inspire,
        ),
      );
      await tester.pumpAndSettle();
      if (find.text('니트 원피스').evaluate().isEmpty) {
        await tester.tap(find.byTooltip('다음 윗옷'));
        await tester.pumpAndSettle();
      }
      expect(find.text('니트 원피스'), findsOneWidget);
      tester
          .element(find.byType(NavigationBar))
          .read<HomeTab>()
          .go(HomeTab.inspire, tryOn: slacks);
      await tester.pumpAndSettle();
    }

    testWidgets('윗옷으로 바뀌어 바지가 보인다', (tester) async {
      await tryOn(tester, [...sampleItems, dress, slacks]);
      expect(find.text('와이드 슬랙스'), findsOneWidget);
      expect(find.text('베이지 니트'), findsOneWidget);
      expect(find.text('니트 원피스'), findsNothing);
    });

    testWidgets('윗옷이 없으면 왜 안 보이는지 알려 준다', (tester) async {
      await tryOn(tester, [dress, slacks]);
      expect(find.text('니트 원피스'), findsOneWidget);
      expect(find.textContaining('원피스가 아래옷 자리를 덮고 있어요'), findsOneWidget);
    });
  });
}
