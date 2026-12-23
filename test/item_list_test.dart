// 목록 화면 4상태 테스트 — 가짜 Repository를 넣어 서버 없이 돈다.
import 'dart:async';

import 'package:codi_palette/data/catalog_items.dart';
import 'package:codi_palette/data/profile_repository.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:codi_palette/screens/item_detail_screen.dart';
import 'package:codi_palette/screens/item_form_screen.dart';
import 'package:codi_palette/screens/palette_screen.dart';
import 'package:codi_palette/viewmodels/item_view_model.dart';
import 'package:codi_palette/viewmodels/settings_view_model.dart';
import 'package:codi_palette/widgets/garment.dart';
import 'package:codi_palette/widgets/paper_bits.dart';
import 'package:codi_palette/widgets/sticker.dart';
import 'package:codi_palette/widgets/sticker_size.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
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

/// 옷 이름 (긴 이름은 보이지 않는 글자가 섞여 find.text로 못 찾는다)
Finder nameOf(String name) =>
    find.byWidgetPredicate((w) => w is NameText && w.name == name);

/// '색' 보기에서 [name]이 적힌 띠
Finder bandOf(String name) =>
    find.ancestor(of: nameOf(name), matching: find.byType(AnimatedContainer));

/// 꺼져 있다가 켜지는 설정 서버
class _LateProfile extends MemoryProfileRepository {
  bool on = false;

  @override
  Future<Map<String, Object?>> fetch() async =>
      on ? {'style': 'band'} : throw Exception('꺼짐');
}

void main() {
  /// 목록(CustomScrollView)의 스크롤 위치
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

  testWidgets('데이터 상태: 목록이 보이고, 상세에서 누른 하트가 목록에도 반영된다', (tester) async {
    await tester.pumpWidget(
      testApp(items: FakeItemRepository(seed: sampleItems)),
    );
    await tester.pumpAndSettle();

    expect(find.text('베이지 니트'), findsOneWidget);
    expect(find.text('카멜 코트'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsNWidgets(2));

    // 상세로 이동 → 최애로 담기
    await tester.tap(find.text('베이지 니트'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('최애로 담기'));
    await tester.pumpAndSettle();
    expect(find.text('최애 빼기'), findsOneWidget);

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
    // 보여 주는 옷은 예시라고 적고, 쓸모없는 하트 수 · 보기 바꾸기는 감춘다
    expect(find.text('예시 사진이에요'), findsOneWidget);
    expect(find.byTooltip('최애 보기'), findsNothing);
    expect(find.byTooltip('색으로 보기'), findsNothing);
    expect(find.byType(FloatingActionButton), findsNothing);
    await tester.tap(find.text('옷 추가'));
    await tester.pumpAndSettle();
    expect(find.byType(ItemFormScreen), findsOneWidget);
  });

  testWidgets('오류 상태: 실패하면 다시 시도 버튼이 보인다', (tester) async {
    await tester.pumpWidget(testApp(items: FakeItemRepository(fail: true)));
    await tester.pumpAndSettle();

    expect(find.text('지금은 못 불러왔어요'), findsOneWidget);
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

  testWidgets('스타일 전환: 색으로 바꿔도 같은 아이템과 하트가 유지된다', (tester) async {
    await tester.pumpWidget(
      testApp(items: FakeItemRepository(seed: sampleItems)),
    );
    await tester.pumpAndSettle();
    // 처음은 스티커: 옷마다 도안이 하나씩, 색 띠는 없다
    expect(find.byType(Sticker), findsNWidgets(2));
    expect(bandOf('베이지 니트'), findsNothing);
    await tester.tap(find.byTooltip('최애로 담기').first);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('색으로 보기'));
    await tester.pumpAndSettle();
    // 색: 띠가 화면 끝에서 끝까지 옷 색으로 찬다
    final band = bandOf('베이지 니트');
    expect(tester.getRect(band).left, 0);
    expect(tester.getSize(band).width, 800);
    // 하트한 옷의 띠가 더 넓다
    expect(
      tester.getSize(band).height,
      greaterThan(tester.getSize(bandOf('카멜 코트')).height),
    );
    expect(find.byType(Sticker), findsNWidgets(2));
    expect(find.text('베이지 니트'), findsOneWidget);
    expect(find.byTooltip('최애 빼기'), findsOneWidget);

    await tester.tap(find.byTooltip('스티커로 보기'));
    await tester.pumpAndSettle();
    expect(bandOf('베이지 니트'), findsNothing);
    expect(find.byTooltip('최애 빼기'), findsOneWidget);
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

  testWidgets('위시는 옷장 목록에 없고, 상세에서 최애로 담을 수 없다', (tester) async {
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
    expect(find.text('위시'), findsOneWidget);
    expect(find.text('최애로 담기'), findsNothing);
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
    const list = CustomScrollView;
    for (final style in ['색으로', '스티커로']) {
      await tester.tap(find.byTooltip('$style 보기'));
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
    ScrollPosition position() => positionOf(tester, CustomScrollView);
    position().jumpTo(position().maxScrollExtent);
    await tester.pumpAndSettle();
    await tester.tap(find.text('옷 19번'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn-delete')));
    await tester.pumpAndSettle();
    expect(find.text('옷 18번').hitTestable(), findsOneWidget);
    expect(position().pixels, closeTo(position().maxScrollExtent, 0.01));
  });

  testWidgets('위쪽 숫자 칩은 무엇을 센 것인지 읽어 준다', (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('최애 0벌'), findsOneWidget);
    expect(find.byTooltip('최애 보기'), findsOneWidget);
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
    for (final style in ['스티커로 보기', '색으로 보기']) {
      await tester.tap(find.byTooltip(style));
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

  testWidgets('위쪽 숫자를 누르면 최애가 열린다', (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('최애로 담기').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('최애 보기'));
    await tester.pumpAndSettle();
    expect(find.byType(PaletteScreen), findsOneWidget);
    expect(find.text('최애\n1벌'), findsOneWidget);
    await tester.tap(find.byTooltip('베이지 니트 최애 빼기'));
    await tester.pumpAndSettle();
    expect(find.text('아직 최애가 없어요.'), findsOneWidget);

    // 다음 할 일: 옷장으로 돌아간다
    await tester.tap(find.text('옷장으로 가기'));
    await tester.pumpAndSettle();
    expect(find.byType(PaletteScreen), findsNothing);
    expect(find.text('전체 2'), findsOneWidget);
  });

  testWidgets('서버를 나중에 켜면 새로고침 한 번에 설정도 돌아온다', (tester) async {
    final profile = _LateProfile();
    await tester.pumpWidget(testApp(profile: profile));
    await tester.pumpAndSettle();
    AppStyle style() =>
        tester.element(find.text('전체 2')).read<SettingsViewModel>().style;
    expect(style(), AppStyle.closet);
    profile.on = true;
    await tester.tap(find.byTooltip('새로고침'));
    await tester.pumpAndSettle();
    expect(style(), AppStyle.band);
  });

  testWidgets('종류 줄은 마우스로도 끌 수 있다', (tester) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    expect(find.text('포인트 0').hitTestable(), findsNothing);
    await tester.drag(
      find.text('상의 1'),
      const Offset(-400, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('포인트 0'));
    await tester.pumpAndSettle();
    expect(find.text('이 종류의 옷은 아직 없어요.'), findsOneWidget);
  });

  testWidgets('사진 스티커가 많은 옷장도 320px · 1.6배 글자에서 넘치지 않는다', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final items = [for (final c in catalogItems) c.copyWith(owned: true)];
    await tester.pumpWidget(testApp(items: FakeItemRepository(seed: items)));
    await tester.pumpAndSettle();
    final position = positionOf(tester, CustomScrollView);
    for (var step = 0; step < 6; step++) {
      position.jumpTo(position.maxScrollExtent * step / 5);
      await tester.pump();
      expect(tester.takeException(), isNull);
    }
    await tester.tap(find.byTooltip('색으로 보기'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  /// 도감 사진 스티커를 내 옷으로 넣은 옷장
  List<Item> photoCloset() => [
    for (final c in catalogItems.take(12)) c.copyWith(owned: true),
  ];

  testWidgets('색 보기: 스티커의 밑단이 다음 띠에 덮여 잘리지 않는다', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final items = photoCloset();
    await tester.pumpWidget(testApp(items: FakeItemRepository(seed: items)));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('최애로 담기').first);
    await tester.tap(find.byTooltip('색으로 보기'));
    await tester.pumpAndSettle();
    final lefts = <double>{};
    for (final item in items.take(4)) {
      final band = tester.getRect(bandOf(item.name));
      // 기울인 네 모서리까지 잰다
      final box = tester.renderObject<RenderBox>(
        find.descendant(
          of: bandOf(item.name),
          matching: find.byType(ItemPicture),
        ),
      );
      final sticker = MatrixUtils.transformRect(
        box.getTransformTo(null),
        Offset.zero & box.size,
      );
      expect(sticker.bottom, lessThanOrEqualTo(band.bottom), reason: item.name);
      expect(sticker.top, lessThan(band.top + 20), reason: item.name);
      lefts.add(sticker.left.roundToDouble());
    }
    expect(lefts.length, greaterThan(2)); // 한 줄로 서 있지 않다
  });

  testWidgets('스티커 보기: 이름이 실제 사진 비율에 맞춰 스티커 바로 밑에 있다', (tester) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final items = photoCloset();
    await tester.pumpWidget(testApp(items: FakeItemRepository(seed: items)));
    await tester.pumpAndSettle();
    expect({for (final i in items) stickerRatio(i)}.length, greaterThan(6));
    for (final item in items.take(6)) {
      final hero = find.byWidgetPredicate(
        (w) => w is Hero && w.tag == 'item-${item.id}',
      );
      final gap =
          tester.getRect(nameOf(item.name)).top - tester.getRect(hero).bottom;
      expect(gap, inInclusiveRange(2, 10), reason: item.name);
    }
    // 하트는 바탕 없이 작아도 누르는 자리는 48
    final heart = tester.getSize(find.byTooltip('최애로 담기').first);
    expect(heart.shortestSide, greaterThanOrEqualTo(48));
  });

  testWidgets('상세: 가까운 색은 정말 비슷할 때만 말로 알려 준다', (tester) async {
    const navy = Item(id: '1', name: '네이비 자켓', category: '아우터', hex: '#2A3849');
    const brown = Item(id: '2', name: '브라운 구두', category: '신발', hex: '#3D2E29');
    const denim = Item(id: '3', name: '진청 데님', category: '하의', hex: '#253043');
    Future<void> open(List<Item> seed) async {
      await tester.pumpWidget(
        KeyedSubtree(
          key: UniqueKey(),
          child: testApp(items: FakeItemRepository(seed: seed)),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('네이비 자켓'));
      await tester.pumpAndSettle();
    }

    await open([navy, brown]);
    expect(find.text('네이비 · 아우터'), findsOneWidget);
    expect(find.text('비슷한 색은 아직 없어요.'), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
    await open([navy, brown, denim]);
    expect(find.text('거의 같은 색'), findsOneWidget);
    expect(find.text('비슷한 색은 아직 없어요.'), findsNothing);
  });

  testWidgets('상세: 코디 팁을 누르면 기다렸다가 예시라고 적은 답을 보여 준다', (tester) async {
    await tester.pumpWidget(testApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('베이지 니트'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('코디 팁 받기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('코디 팁 받기'));
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.text('AI가 생각하는 중…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(find.textContaining('미리 준비한 답입니다'), findsOneWidget);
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
