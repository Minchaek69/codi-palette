// 쇼핑 화면 테스트 — 가짜 Repository로 서버 없이 돈다.
import 'dart:async';

import 'package:codi_palette/data/catalog.dart';
import 'package:codi_palette/data/catalog_items.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/plan.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:codi_palette/screens/item_form_screen.dart';
import 'package:codi_palette/screens/wish_add_screen.dart';
import 'package:codi_palette/screens/wish_detail_screen.dart';
import 'package:codi_palette/viewmodels/item_view_model.dart';
import 'package:codi_palette/widgets/collage.dart';
import 'package:codi_palette/widgets/garment.dart';
import 'package:codi_palette/widgets/state_views.dart';
import 'package:codi_palette/widgets/wish_jar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'fakes.dart' hide sampleItems;
import 'outfit_test.dart' show sampleItems;

final talk = Plan(
  id: 'p1',
  title: '기말 발표',
  date: DateTime(2026, 12, 24),
  type: '발표·면접',
);

/// 스티커가 모두 보이도록 화면을 길게 잡고 쇼핑 탭을 연다
Future<FakeItemRepository> openShop(
  WidgetTester tester, {
  List<Item> seed = sampleItems,
  List<Plan> plans = const [],
  FakeWeatherRepository? weather,
  bool fail = false,
  Size size = const Size(360, 2600),
  FakeItemRepository? items,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repo = items ?? FakeItemRepository(seed: seed, fail: fail);
  await tester.pumpWidget(
    testApp(items: repo, plans: plans, weather: weather, tab: HomeTab.shop),
  );
  await tester.pumpAndSettle();
  return repo;
}

/// 항아리 안의 옷 (이름은 화면 읽기에만 있다)
Finder inJar(String id) => find.byKey(ValueKey('wish-$id'));
final burgundy = inJar('15'); // sampleItems의 위시 '버건디 니트'

/// 읽기는 되지만 쓰기는 답이 늦거나 실패하는 서버
class _BadWrites extends FakeItemRepository {
  _BadWrites({super.seed, this.gate});
  final Completer<void>? gate; // null이면 바로 실패한다

  @override
  Future<Item> create(Item draft) async {
    if (gate == null) throw Exception('ClientException localhost');
    await gate!.future;
    return super.create(draft);
  }

  @override
  Future<Item> update(Item card) async {
    if (gate == null) throw Exception('ClientException localhost');
    await gate!.future;
    return super.update(card);
  }

  @override
  Future<void> delete(String id) async =>
      throw Exception('ClientException localhost');
}

void main() {
  testWidgets('샀어요: 위시가 내 옷장으로 옮겨 간다', (tester) async {
    final repo = await openShop(tester, plans: [talk]);
    expect(burgundy, findsOneWidget);

    await tester.tap(burgundy);
    await tester.pumpAndSettle();
    expect(find.byType(WishDetailScreen), findsOneWidget);
    expect(find.text('버건디 니트'), findsWidgets);
    expect(find.text('사도 좋아요'), findsOneWidget);
    expect(find.text('이 옷으로 만드는 코디'), findsOneWidget);
    await tester.tap(find.text('샀어요'));
    await tester.pumpAndSettle();

    expect(repo.colors.last.owned, isTrue);
    expect(find.text('내 옷장에 넣었어요.'), findsOneWidget);
    expect(burgundy, findsNothing);
    expect(find.text('위시 항아리'), findsOneWidget); // 빈 항아리
  });

  testWidgets('안 살래요: 한 번 확인하고 지운다', (tester) async {
    final repo = await openShop(tester);
    await tester.tap(burgundy);
    await tester.pumpAndSettle();
    await tester.tap(find.text('안 살래요'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(repo.colors.length, sampleItems.length);

    await tester.tap(find.text('안 살래요'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('지우기'));
    await tester.pumpAndSettle();
    expect(repo.colors.any((i) => i.name == '버건디 니트'), isFalse);
    expect(burgundy, findsNothing);
  });

  testWidgets('똑같은 옷은 말리고, 가진 옷과 나란히 보여 준다', (tester) async {
    final twin = sampleItems[4].copyWith(id: 'w', name: '새 니트', owned: false);
    await openShop(tester, seed: [...sampleItems, twin]);
    await tester.tap(inJar('w'));
    await tester.pumpAndSettle();
    expect(find.text('비슷한 옷이 있어요'), findsOneWidget);
    expect(find.text('비슷한 내 옷과 나란히'), findsOneWidget);
    expect(find.text('버터 니트'), findsWidgets);

    await tester.tap(find.text('블록에서 입어 보기'));
    await tester.pumpAndSettle();
    final nav = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(nav.selectedIndex, HomeTab.inspire);
  });

  testWidgets('모자란 옷: 까닭을 적고, 검색어를 복사한다', (tester) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    final seed = [
      for (final i in sampleItems)
        if (i.name != '블랙 로퍼') i,
    ];
    await openShop(tester, seed: seed, plans: [talk]);
    expect(find.textContaining('기말 발표 · 최고 5°'), findsOneWidget);
    await tester.tap(find.byTooltip('검색어 복사'));
    await tester.pumpAndSettle();
    expect(copied, endsWith('구두'));
    expect(find.textContaining('검색어를 복사했어요'), findsOneWidget);
  });

  testWidgets('모자란 옷: 보이는 사진 · 이름 · 색 그대로 한 번에 담고, 담은 뒤에만 입어 본다', (
    tester,
  ) async {
    final seed = [
      for (final i in sampleItems)
        if (i.name != '블랙 로퍼') i,
    ];
    final gate = Completer<void>();
    final repo = _BadWrites(seed: seed, gate: gate);
    await openShop(tester, items: repo, plans: [talk]);
    expect(find.text('아직 없어요'), findsOneWidget);
    expect(find.text('블록에서 입어 보기'), findsNothing);
    final shown = tester
        .widgetList<ItemPicture>(find.byType(ItemPicture))
        .map((p) => p.item)
        .firstWhere((i) => !sampleItems.contains(i));

    // 글이 말하는 색이 그림의 색이다
    expect(
      find.textContaining('${shown.name.split(' ').first} '),
      findsOneWidget,
    );
    expect(find.textContaining('잘 맞아요'), findsOneWidget);

    await tester.tap(find.text('항아리에 담기'));
    await tester.pump(); // 저장하는 동안 한 번 더 눌러도 한 벌만
    await tester.tap(find.text('항아리에 담기'), warnIfMissed: false);
    gate.complete();
    await tester.pumpAndSettle();
    final saved = repo.created.single;
    expect((saved.owned, saved.category), (false, '신발'));
    expect(
      (saved.name, saved.hex, saved.image),
      (shown.name, shown.hex, shown.image),
    );
    expect(isCatalog(saved), isFalse); // 서버가 붙인 새 id
    expect(find.text('항아리에 담았어요.'), findsOneWidget);
    expect(find.text('아직 없어요'), findsNothing);
    expect(find.widgetWithText(StickerTag, '위시'), findsOneWidget);
    expect(find.text('항아리에 담기'), findsNothing);
    expect(find.text('위시 항아리 2'), findsOneWidget);

    // 위시 폼에서도 같은 값으로 고칠 수 있다
    await tester.tap(inJar(saved.id));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('수정'));
    await tester.pumpAndSettle();
    final form = tester.widget<ItemFormScreen>(find.byType(ItemFormScreen));
    expect((form.initial?.category, form.initial?.owned), ('신발', false));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    await tester.tap(find.text('블록에서 입어 보기'));
    await tester.pumpAndSettle();
    final nav = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(nav.selectedIndex, HomeTab.inspire);
  });

  testWidgets('담지 못하면 알리고, 다시 담을 수 있다', (tester) async {
    await openShop(
      tester,
      items: _BadWrites(seed: sampleItems.take(6).toList()),
    );
    final keep = find.text('항아리에 담기');
    final count = keep.evaluate().length;
    await tester.tap(keep.first);
    await tester.pumpAndSettle();
    expect(find.textContaining('담지 못했어요.'), findsOneWidget);
    expect(keep, findsNWidgets(count));
    final button = tester.widget<OutlinedButton>(
      find.ancestor(of: keep.first, matching: find.bySubtype<OutlinedButton>()),
    );
    expect(button.enabled, isTrue);
  });

  testWidgets('소원 넣기: 넣고 돌아오면 항아리에 새 옷이 들어 있다', (tester) async {
    final repo = await openShop(tester, size: const Size(390, 844));
    // 첫 화면에 항아리가 다 보인다
    expect(tester.getBottomLeft(find.text('자세히')).dy, lessThan(740));
    expect(find.byType(FloatingActionButton), findsNothing);
    await tester.tap(find.byTooltip('소원 넣기'));
    await tester.pumpAndSettle();
    expect(find.byType(WishAddScreen), findsOneWidget);

    final context = tester.element(find.byType(WishAddScreen));
    final saved = await context.read<ItemViewModel>().save(
      const Item(id: '', name: '새 가방', category: '포인트', owned: false),
      isNew: true,
    );
    Navigator.of(context).pop(saved);
    await tester.pumpAndSettle();
    expect(repo.created.single.owned, isFalse);
    expect(inJar(saved.id), findsOneWidget);
    expect(tester.widget<WishJar>(find.byType(WishJar)).newId, saved.id);
  });

  testWidgets('아래에서 담으면 항아리로 올라가고, 다 올라온 뒤에 그 옷이 떨어진다', (tester) async {
    final repo = await openShop(
      tester,
      seed: [
        for (final i in sampleItems)
          if (i.name != '블랙 로퍼') i,
      ],
      plans: [talk],
      size: const Size(390, 844),
    );
    final scroll = find
        .ancestor(of: find.byType(WishJar), matching: find.byType(Scrollable))
        .first;
    double offset() => tester.state<ScrollableState>(scroll).position.pixels;
    final keep = find.text('항아리에 담기');
    await tester.scrollUntilVisible(keep, 200, scrollable: scroll);
    await tester.drag(scroll, const Offset(0, -150));
    await tester.pumpAndSettle();
    expect(offset(), greaterThan(0));

    await tester.tap(keep);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    final id = repo.created.single.id;
    expect(offset(), greaterThan(0));
    expect(
      tester
          .widget<WishJar>(find.byType(WishJar, skipOffstage: false))
          .items
          .any((i) => i.id == id),
      isFalse,
    );
    await tester.pumpAndSettle();
    expect(offset(), 0);
    expect(inJar(id), findsOneWidget);
    expect(tester.widget<WishJar>(find.byType(WishJar)).newId, id);
  });

  testWidgets('모자란 옷이 없으면 도감에서 권하고, 상품이 아니라고 밝힌다', (tester) async {
    final repo = await openShop(tester, plans: [talk]);
    expect(find.textContaining('2주 동안 입을 옷은 충분해요'), findsOneWidget);
    expect(find.text('하나만 더한다면'), findsOneWidget);
    expect(find.textContaining('파는 상품이 아니에요'), findsOneWidget);
    // 더 사라는 말로 들리지 않게 내 위시보다 아래에 둔다
    expect(
      tester.getTopLeft(find.text('하나만 더한다면')).dy,
      greaterThan(tester.getBottomLeft(find.byType(WishJar)).dy),
    );
    final idea = tester
        .widgetList<ItemPicture>(find.byType(ItemPicture))
        .map((p) => p.item)
        .firstWhere(isCatalog);

    await tester.tap(find.text(idea.name));
    await tester.pumpAndSettle();
    expect(find.textContaining('하나 있으면'), findsOneWidget);
    expect(find.text('아직 없어요'), findsOneWidget);
    expect(find.textContaining('파는 상품이 아니에요'), findsOneWidget);
    expect(find.byType(OutfitCollage), findsWidgets);
    // 아직 내 위시가 아니라 살 수도, 입어 볼 수도 없다
    expect(find.text('샀어요'), findsNothing);
    expect(find.text('블록에서 입어 보기'), findsNothing);
    expect(find.byTooltip('수정'), findsNothing);

    await tester.tap(find.byType(FilledButton)); // 항아리에 담기
    await tester.pumpAndSettle();
    final saved = repo.created.single;
    expect((saved.owned, saved.image), (false, idea.image));
    expect(find.text('위시 항아리 2'), findsOneWidget);
    // 담은 옷은 다시 권하지 않는다
    expect(
      tester
          .widgetList<ItemPicture>(find.byType(ItemPicture))
          .where((p) => p.item.id == idea.id),
      isEmpty,
    );
  });

  testWidgets('다시 읽는 동안 보던 화면을 지키고, 다시 읽는 중임을 보인다', (tester) async {
    await openShop(tester);
    await tester.tap(find.byTooltip('새로고침'));
    await tester.pump();
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(burgundy, findsOneWidget);
    expect(find.byType(LoadingView), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('빈 옷장: 무엇이 모자란지 짐작하지 않고 가진 옷부터 넣게 한다', (tester) async {
    await openShop(tester, seed: [sampleItems.last], plans: [talk]);
    expect(find.text('가진 옷도 넣어 볼까요?'), findsOneWidget);
    expect(find.text('아직 없어요'), findsNothing);
    expect(find.textContaining('비어요'), findsNothing);
    expect(find.textContaining('충분해요'), findsNothing);
    expect(find.text('하나만 더한다면'), findsNothing);
    // 위시는 그대로 항아리에 있다
    expect(find.text('위시 항아리 1'), findsOneWidget);
    expect(burgundy, findsOneWidget);

    await tester.tap(find.text('옷 추가'));
    await tester.pumpAndSettle();
    final form = tester.widget<ItemFormScreen>(find.byType(ItemFormScreen));
    expect(form.owned, isTrue);
  });

  testWidgets('아무것도 없으면 먹색 버튼은 항아리의 소원 넣기 하나', (tester) async {
    await openShop(tester, seed: const []);
    expect(find.byType(FilledButton), findsOneWidget);
    expect(find.byTooltip('소원 넣기'), findsNothing);
    await tester.tap(find.text('소원 넣기'));
    await tester.pumpAndSettle();
    expect(find.byType(WishAddScreen), findsOneWidget);
  });

  testWidgets('몇 벌만 넣었으면 넣어 둔 옷 중에 없다고, 예보를 못 읽었으면 평년이라고 적는다', (tester) async {
    await openShop(
      tester,
      seed: [sampleItems.first],
      weather: FakeWeatherRepository(fail: true),
    );
    expect(find.textContaining('평년 기온으로 봤어요'), findsOneWidget);
    final gaps = find.textContaining('넣어 둔 옷 중에는').evaluate().length;
    expect(gaps, greaterThan(1));
    expect(find.textContaining('평년 최고'), findsNWidgets(gaps));
    expect(find.text('오늘 입을 옷 중에 $gaps가지가 비어요.'), findsOneWidget);
    expect(find.textContaining('하나도 없어요'), findsNothing);
    expect(find.textContaining('Open-Meteo'), findsNothing);
  });

  testWidgets('오류 상태: 다시 시도가 보인다', (tester) async {
    await openShop(tester, fail: true);
    expect(find.text('다시 시도'), findsOneWidget);
  });

  for (final (width, scale) in [(360.0, 1.3), (320.0, 1.6), (1280.0, 1.0)]) {
    testWidgets('폭 ${width.round()} · 글자 $scale배에서도 넘치지 않는다', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final long = sampleItems[4].copyWith(
        id: 'w',
        name: '이름이 아주 길고 긴 네이비 캐시미어 라운드 니트',
        owned: false,
      );
      for (final seed in [
        [
          for (final i in sampleItems)
            if (i.category != '신발') i, // 모자란 옷이 있을 때
          long,
        ],
        [...sampleItems, long, catalogItems.first], // 도감에서 권할 때
        [long, catalogItems.first.copyWith(id: 'w2')], // 옷장이 비었을 때
      ]) {
        await tester.pumpWidget(const SizedBox());
        await openShop(
          tester,
          seed: seed,
          plans: [talk],
          size: Size(width, 6000),
        );
        expect(tester.takeException(), isNull);
        await tester.tap(inJar('w'));
        await tester.pumpAndSettle();
        expect(
          find.text('비슷한 내 옷과 나란히'),
          seed.length > 2 ? findsOneWidget : findsNothing,
        );
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('누를 곳은 44px 이상이고 읽어 줄 이름이 있다', (tester) async {
    final handle = tester.ensureSemantics();
    final seed = [
      for (final i in sampleItems)
        if (i.name != '블랙 로퍼') i,
    ];
    await openShop(tester, seed: seed, plans: [talk]);
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await tester.tap(burgundy);
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await tester.pumpWidget(const SizedBox());
    await openShop(tester, seed: [sampleItems.last]); // 빈 옷장
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    handle.dispose();
  });

  testWidgets('저장하는 동안 뒤로 눌러도 앱이 빈 화면이 되지 않는다', (tester) async {
    final gate = Completer<void>();
    await openShop(
      tester,
      items: _BadWrites(seed: sampleItems, gate: gate),
    );
    await tester.tap(burgundy);
    await tester.pumpAndSettle();
    await tester.tap(find.text('샀어요'));
    await tester.pump();
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 100));
    gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('내 옷장에 넣었어요.'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('쓰지 못하면 하려던 일에 맞는 말로 알린다', (tester) async {
    await openShop(tester, items: _BadWrites(seed: sampleItems));
    await tester.tap(burgundy);
    await tester.pumpAndSettle();
    await tester.tap(find.text('샀어요'));
    await tester.pumpAndSettle();
    expect(find.textContaining('옷장에 넣지 못했어요.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));

    await tester.tap(find.text('안 살래요'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('지우기'));
    await tester.pumpAndSettle();
    expect(find.textContaining('지우지 못했어요.'), findsOneWidget);
    expect(find.textContaining('localhost'), findsNothing);
  });

  testWidgets('블록이 없는 포인트 위시에는 입어 보기가 없다', (tester) async {
    const bag = Item(id: 'w', name: '검정 가방', category: '포인트', owned: false);
    await openShop(tester, seed: [...sampleItems, bag]);
    await tester.tap(inJar('w'));
    await tester.pumpAndSettle();
    expect(find.text('샀어요'), findsOneWidget);
    expect(find.text('블록에서 입어 보기'), findsNothing);
  });

  testWidgets('넓은 창에서는 가운데 640px로 모인다', (tester) async {
    await openShop(tester, size: const Size(1280, 2600));
    expect(tester.getTopLeft(find.textContaining('갖고 싶은 옷')).dx, 320);
    expect(tester.getCenter(find.byType(WishJar)).dx, 640);
    expect(tester.getTopRight(find.byTooltip('소원 넣기')).dx, 960);
    await tester.tap(burgundy);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(FilledButton)).width, 640);
  });
}
