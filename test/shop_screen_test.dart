// 쇼핑 화면 테스트 — 가짜 Repository로 서버 없이 돈다.
import 'dart:async';

import 'package:codi_palette/data/memory_item_repository.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/plan.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:codi_palette/screens/item_form_screen.dart';
import 'package:codi_palette/viewmodels/settings_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

final talk = Plan(
  id: 'p1',
  title: '기말 발표',
  date: DateTime(2026, 12, 24),
  type: '발표·면접',
);

/// 카드가 모두 보이도록 화면을 길게 잡고 쇼핑 탭을 연다
Future<FakeItemRepository> openShop(
  WidgetTester tester, {
  List<Item> seed = demoItems,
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

/// 읽기는 되지만 쓰기는 답이 늦거나 실패하는 서버
class _BadWrites extends FakeItemRepository {
  _BadWrites({super.seed, this.gate});
  final Completer<void>? gate; // null이면 바로 실패한다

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
  testWidgets('샀어요: 후보가 내 옷장으로 옮겨 간다', (tester) async {
    final repo = await openShop(tester, plans: [talk]);
    expect(find.text('버건디 니트'), findsOneWidget);
    expect(find.text('사도 좋아요'), findsOneWidget);

    await tester.tap(find.text('버건디 니트'));
    await tester.pumpAndSettle();
    expect(find.text('이 옷으로 만드는 코디'), findsOneWidget);
    await tester.tap(find.text('샀어요'));
    await tester.pumpAndSettle();

    expect(repo.colors.last.owned, isTrue);
    expect(find.text('내 옷장에 넣었어요.'), findsOneWidget);
    expect(find.text('버건디 니트'), findsNothing);
    expect(find.textContaining('아직 후보가 없어요'), findsOneWidget);
  });

  testWidgets('안 살래요: 한 번 확인하고 지운다', (tester) async {
    final repo = await openShop(tester);
    await tester.tap(find.text('버건디 니트'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('안 살래요'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('취소'));
    await tester.pumpAndSettle();
    expect(repo.colors.length, demoItems.length);

    await tester.tap(find.text('안 살래요'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('지우기'));
    await tester.pumpAndSettle();
    expect(repo.colors.any((i) => i.name == '버건디 니트'), isFalse);
    expect(find.text('버건디 니트'), findsNothing);
  });

  testWidgets('똑같은 옷은 말리고, 가진 옷과 나란히 보여 준다', (tester) async {
    final twin = demoItems[4].copyWith(id: 'w', name: '새 니트', owned: false);
    await openShop(tester, seed: [...demoItems, twin]);
    expect(find.text('비슷한 옷이 있어요'), findsOneWidget);
    await tester.tap(find.text('새 니트'));
    await tester.pumpAndSettle();
    expect(find.text('비슷한 내 옷과 나란히'), findsOneWidget);
    expect(find.text('버터 니트'), findsWidgets);

    await tester.tap(find.text('블록에서 입어 보기'));
    await tester.pumpAndSettle();
    final nav = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(nav.selectedIndex, HomeTab.inspire);
  });

  testWidgets('모자란 옷: 검색어를 복사하고, 후보 폼으로 넘긴다', (tester) async {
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
      for (final i in demoItems)
        if (i.name != '블랙 로퍼') i,
    ];
    await openShop(tester, seed: seed, plans: [talk]);
    expect(find.textContaining('기말 발표 · 최고 5°'), findsOneWidget);
    await tester.tap(find.text('검색어 복사'));
    await tester.pumpAndSettle();
    expect(copied, endsWith('구두'));
    expect(find.textContaining('검색어를 복사했어요'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, '후보 추가'));
    await tester.pumpAndSettle();
    final form = tester.widget<ItemFormScreen>(find.byType(ItemFormScreen));
    expect(form.owned, isFalse);
    expect(form.prefill?.category, '신발');
  });

  testWidgets('빈 옷장 · 예보 실패에도 멈추지 않고 사실대로 적는다', (tester) async {
    await openShop(
      tester,
      seed: const [],
      weather: FakeWeatherRepository(fail: true),
    );
    expect(find.textContaining('옷장이 비어 있어요'), findsOneWidget);
    expect(find.textContaining('평년 기온으로 봤어요'), findsOneWidget);
    expect(find.textContaining('평년 최고'), findsNWidgets(4));
    expect(find.textContaining('Open-Meteo'), findsNothing);
  });

  testWidgets('오류 상태: 다시 시도가 보인다', (tester) async {
    await openShop(tester, fail: true);
    expect(find.text('다시 시도'), findsOneWidget);
  });

  for (final style in AppStyle.values) {
    testWidgets('큰 글자(1.3배) · 폭 360에서도 넘치지 않는다: ${style.label}', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      final seed = [
        for (final i in demoItems)
          if (i.category != '신발') i,
        demoItems[4].copyWith(
          id: 'w',
          name: '이름이 아주 길고 긴 네이비 캐시미어 라운드 니트',
          owned: false,
        ),
      ];
      await openShop(tester, seed: seed, plans: [talk]);
      tester
          .element(find.byType(NavigationBar))
          .read<SettingsViewModel>()
          .setStyle(style);
      await tester.pumpAndSettle();
      await tester.tap(find.textContaining('이름이 아주'));
      await tester.pumpAndSettle();
      expect(find.text('비슷한 내 옷과 나란히'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('저장하는 동안 뒤로 눌러도 앱이 빈 화면이 되지 않는다', (tester) async {
    final gate = Completer<void>();
    await openShop(
      tester,
      items: _BadWrites(seed: demoItems, gate: gate),
    );
    await tester.tap(find.text('버건디 니트'));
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
    await openShop(tester, items: _BadWrites(seed: demoItems));
    await tester.tap(find.text('버건디 니트'));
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

  testWidgets('블록이 없는 포인트 후보에는 입어 보기가 없다', (tester) async {
    const bag = Item(id: 'w', name: '검정 가방', category: '포인트', owned: false);
    await openShop(tester, seed: [...demoItems, bag]);
    await tester.tap(find.text('검정 가방'));
    await tester.pumpAndSettle();
    expect(find.text('샀어요'), findsOneWidget);
    expect(find.text('블록에서 입어 보기'), findsNothing);
  });

  testWidgets('넓은 창에서는 가운데 640px로 모인다', (tester) async {
    await openShop(tester, size: const Size(1280, 2600));
    expect(tester.getSize(find.byType(Card).first).width, 640);
    await tester.tap(find.text('버건디 니트'));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(FilledButton)).width, 640);
  });
}
