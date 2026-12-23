// 영감 탭 테스트 — 블록 계산(원피스 · 의견 · 사진 색)과 화면의 날씨 추천 · 고정 · 오늘 옷으로 정하기
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:codi_palette/data/catalog.dart';
import 'package:codi_palette/data/catalog_items.dart';
import 'package:codi_palette/data/look_repository.dart';
import 'package:codi_palette/data/plan_repository.dart';
import 'package:codi_palette/logic/inspire.dart';
import 'package:codi_palette/logic/outfit.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/look_photo.dart';
import 'package:codi_palette/models/plan.dart';
import 'package:codi_palette/models/weather.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:codi_palette/viewmodels/settings_view_model.dart';
import 'package:codi_palette/widgets/app_style.dart';
import 'package:codi_palette/widgets/color_match.dart';
import 'package:codi_palette/widgets/garment.dart';
import 'package:codi_palette/widgets/outfit_blocks.dart';
import 'package:codi_palette/widgets/photo_source.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

Item _item(
  String id,
  String name,
  String category, {
  String hex = '#A7A9AB',
  int warmth = 2,
  String look = '단정',
  bool owned = true,
}) => Item(
  id: id,
  name: name,
  category: category,
  hex: hex,
  warmth: warmth,
  look: look,
  owned: owned,
);

final _closet = [
  _item('o1', '카멜 코트', '아우터', hex: '#A9774B', warmth: 3),
  _item('t1', '아이보리 셔츠', '상의', hex: '#F5F1E6', warmth: 1),
  _item('t2', '네이비 니트', '상의', hex: '#2B3A55', warmth: 3),
  _item('b1', '차콜 슬랙스', '하의', hex: '#36393B'),
  _item('b2', '라이트 데님', '하의', hex: '#8FA8C8', look: '캐주얼'),
  _item('s1', '브라운 로퍼', '신발', hex: '#6F5542'),
  _item('s2', '화이트 스니커즈', '신발', hex: '#ECEBE6', look: '캐주얼'),
];

final _cold = DayWeather(date: testNow, code: 0, high: 2, low: -6);

/// 저장이 끝나는 때를 테스트가 정하는 사진 창고
class _SlowLooks extends MemoryLookRepository {
  final gate = Completer<void>();

  @override
  Future<LookPhoto> create(LookPhoto draft) async {
    await gate.future;
    return super.create(draft);
  }
}

void main() {
  test('원피스는 아래옷 자리를 덮는다', () {
    final dress = _item('d1', '니트 원피스', '원피스');
    final options = blockOptions([..._closet, dress]);
    final now = placeBlocks(options, {BlockSlot.top: dress});
    expect(outfitOf(now).map((i) => i.id), ['o1', 'd1', 's1']);
  });

  test('의견: 추운 날 겉옷이 없으면 알리고, 예보가 아니면 평년 기온이라고 말한다', () {
    final outfit = [_closet[1], _closet[3], _closet[5]];
    final texts = remarksOn(outfit, _cold).map((r) => r.text);
    expect(texts, contains('오늘 기온에는 겉옷이 필요해요'));
    expect(texts, contains('맞닿는 색끼리 잘 어울려요'));

    final typical = remarksOn(outfit, DayWeather.typical(testNow));
    expect(typical.first.text, '평년 기온에는 겉옷이 필요해요');
  });

  test('평소 스타일: 최근 7번만 세고, 기록이 없으면 없다고 말한다', () {
    expect(
      usualStyleLine(recentStyle([], _closet, testNow)),
      contains('아직 입은 기록이 없어'),
    );
    final plans = [
      for (var d = 1; d <= 20; d++)
        Plan(
          id: '$d',
          title: '일상',
          date: DateTime(2026, 12, d),
          outfit: d <= 13 ? ['b2', 's2'] : ['b1', 's1'],
        ),
      Plan(
        id: 'later',
        title: '내일',
        date: DateTime(2026, 12, 24),
        outfit: const ['b2'],
      ),
    ];
    expect(
      usualStyleLine(recentStyle(plans, _closet, testNow)),
      '최근 7번 중 단정한 옷을 가장 자주 골랐어요',
    );
  });

  test('사진 색: 자리마다 같은 종류에서 가장 가까운 옷을 찾는다', () {
    final m = matchLook({
      BlockSlot.top: const Color(0xFF223050),
      BlockSlot.bottom: const Color(0xFF90A0C0),
      BlockSlot.shoes: const Color(0xFFFFFFFF),
    }, _closet);
    expect(m.values.map((v) => v.card.id), ['t2', 'b2', 's2']);
    expect(matchLook({BlockSlot.top: const Color(0xFF000000)}, []), isEmpty);
  });

  group('화면', () {
    Future<void> open(
      WidgetTester tester, {
      List<Item>? items,
      List<Plan> plans = const [],
      PlanRepository? planRepository,
      LookRepository? looks,
      Size size = const Size(360, 780),
      FakeItemRepository? repository,
      FakeWeatherRepository? weather,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        testApp(
          items: repository ?? FakeItemRepository(seed: items ?? _closet),
          plans: plans,
          planRepository: planRepository,
          looks: looks,
          weather: weather,
          tab: HomeTab.inspire,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('화살표로 바꾸고, 고정한 블록은 다른 추천에도 남는다', (tester) async {
      await open(tester);
      expect(find.text('네이비 니트'), findsOneWidget);

      await tester.tap(find.byTooltip('다음 윗옷'));
      await tester.pumpAndSettle();
      expect(find.text('아이보리 셔츠'), findsOneWidget);
      expect(find.text('네이비 니트'), findsNothing);

      await tester.tap(find.byTooltip('윗옷 고정하기'));
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.text('다른 추천'));
        await tester.pumpAndSettle();
        expect(find.text('아이보리 셔츠'), findsOneWidget);
      }
    });

    testWidgets('오늘 일정이 있으면 골라서 저장한다', (tester) async {
      final repo = MemoryPlanRepository(
        seed: [
          Plan(id: '1', title: '기말 발표', date: dayOf(testNow), time: '14:00'),
        ],
      );
      await open(tester, planRepository: repo);
      await tester.tap(find.text('오늘 고정'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('기말 발표'));
      await tester.pumpAndSettle();

      expect(find.text("'기말 발표' 일정에 이 코디를 고정했어요."), findsOneWidget);
      final saved = await repo.fetchAll();
      expect(saved.single.outfit, ['o1', 't2', 'b2', 's2']); // 일상 = 캐주얼
    });

    testWidgets('도는 중에 또 눌러도 화면에 멈춘 옷과 저장한 옷이 같다', (tester) async {
      final repo = MemoryPlanRepository(seed: const []);
      await open(tester, planRepository: repo);
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.text('다른 추천'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 130));
      }
      await tester.tap(find.byTooltip('이전 아래옷'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('오늘 고정'));
      await tester.pumpAndSettle();

      final worn = (await repo.fetchAll()).single.outfit;
      for (final item in _closet) {
        expect(
          find.text(item.name),
          worn.contains(item.id) ? findsOneWidget : findsNothing,
        );
      }
    });

    testWidgets('움직임 줄이기면 돌지 않고 바로 바뀐다', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await open(tester);
      final position = tester
          .state<ScrollableState>(
            find.descendant(
              of: find.byType(PageView).first,
              matching: find.byType(Scrollable),
            ),
          )
          .position;
      await tester.tap(find.text('다른 추천'));
      await tester.pump();
      await tester.pump();
      final landed = position.pixels;
      await tester.pump(const Duration(milliseconds: 200));
      expect(position.pixels, landed);
      expect(landed % position.viewportDimension, 0);
    });

    testWidgets('밀어서 바꾸고, 모아 둔 사진은 확인한 뒤에 지운다', (tester) async {
      final looks = MemoryLookRepository();
      await looks.create(
        const LookPhoto(id: '', image: 'data:image/png;base64,!'),
      );
      await open(tester, looks: looks);
      await tester.fling(find.text('네이비 니트'), const Offset(-250, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('아이보리 셔츠'), findsOneWidget);

      await tester.ensureVisible(find.byTooltip('사진 지우기'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('사진 지우기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('지우기'));
      await tester.pumpAndSettle();
      expect(await looks.fetchAll(), isEmpty);
      expect(find.text('아직 모아 둔 사진이 없어요.'), findsOneWidget);
    });

    testWidgets('위시는 맞춰 볼 수만 있고 오늘 옷으로 정하지 못한다', (tester) async {
      final repo = MemoryPlanRepository(seed: const []);
      await open(
        tester,
        items: [
          ..._closet,
          _item('w1', '버건디 니트', '상의', hex: '#7A3B45', owned: false),
        ],
        planRepository: repo,
      );
      expect(find.text('버건디 니트'), findsNothing);

      await tester.tap(find.text('위시도'));
      await tester.pumpAndSettle();
      expect(find.text('버건디 니트'), findsOneWidget);
      expect(find.text('위시'), findsOneWidget);

      await tester.tap(find.text('오늘 고정'));
      await tester.pumpAndSettle();
      expect(find.text('아직 옷장에 없는 옷이에요'), findsOneWidget);
      expect(await repo.fetchAll(), isEmpty);

      await tester.tap(find.text('쇼핑 탭으로'));
      await tester.pumpAndSettle();
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, HomeTab.shop);
    });

    testWidgets('사진과 비슷한 옷을 블록에 올린다', (tester) async {
      final looks = MemoryLookRepository();
      await looks.create(
        const LookPhoto(
          id: '',
          image: 'data:image/png;base64,!', // 열 수 없는 사진 → 대체 그림
          top: '#223050',
          bottom: '#90A0C0',
          shoes: '#FFFFFF',
        ),
      );
      await open(tester, looks: looks);
      await tester.ensureVisible(find.byTooltip('사진과 비슷한 내 옷 보기'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('사진과 비슷한 내 옷 보기'));
      await tester.pumpAndSettle();
      expect(find.textContaining('어림한 색'), findsOneWidget);

      await tester.ensureVisible(find.text('블록에 올리기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('블록에 올리기'));
      await tester.pumpAndSettle();
      expect(find.text('네이비 니트'), findsOneWidget);
      expect(find.text('라이트 데님'), findsOneWidget);
    });

    testWidgets('색을 못 읽은 사진은 솔직히 말하고 손으로 고르게 한다', (tester) async {
      final looks = MemoryLookRepository();
      await looks.create(
        const LookPhoto(id: '', image: 'data:image/png;base64,!'),
      );
      await open(tester, looks: looks);
      await tester.ensureVisible(find.byTooltip('사진과 비슷한 내 옷 보기'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('사진과 비슷한 내 옷 보기'));
      await tester.pumpAndSettle();
      expect(find.textContaining('색을 읽지 못했어요'), findsOneWidget);

      await tester.ensureVisible(find.byTooltip('윗옷 색: 검정'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('윗옷 색: 검정'));
      await tester.pumpAndSettle();
      expect(find.text('네이비 니트'), findsOneWidget);
      // 가까운 색이 없으면 비슷하다고 하지 않는다 (유사도 %도 보이지 않는다)
      expect(find.text('윗옷 · 비슷한 색'), findsNothing);
      expect(find.text('윗옷 · 비슷한 색이 없어 그나마 가까운 옷'), findsOneWidget);
      expect(find.textContaining('%'), findsNothing);

      // 그냥 뒤로 나가도 고른 색이 남는다
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect((await looks.fetchAll()).single.top, '#1F2122');
      await tester.tap(find.byTooltip('사진과 비슷한 내 옷 보기'));
      await tester.pumpAndSettle();
      expect(find.textContaining('어림한 색'), findsOneWidget);
    });

    testWidgets('사진을 올려도 고정한 블록은 그대로다', (tester) async {
      final looks = MemoryLookRepository();
      await looks.create(
        const LookPhoto(
          id: '',
          image: 'data:image/png;base64,!',
          top: '#223050',
          bottom: '#90A0C0',
        ),
      );
      await open(tester, looks: looks);
      await tester.tap(find.byTooltip('다음 윗옷'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('윗옷 고정하기'));
      await tester.ensureVisible(find.byTooltip('사진과 비슷한 내 옷 보기'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('사진과 비슷한 내 옷 보기'));
      await tester.pumpAndSettle();
      expect(find.text('윗옷 · 비슷한 색'), findsOneWidget);
      await tester.ensureVisible(find.text('블록에 올리기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('블록에 올리기'));
      await tester.pumpAndSettle();
      expect(find.text('아이보리 셔츠'), findsOneWidget);
      expect(find.text('라이트 데님'), findsOneWidget);
      expect(find.textContaining('고정한 윗옷은 그대로 뒀어요'), findsOneWidget);
    });

    testWidgets('전신 사진은 잘리지 않고 다 보인다', (tester) async {
      // 300 × 1200, 세로로 긴 사진
      final looks = MemoryLookRepository();
      late final String image;
      await tester.runAsync(() async {
        final recorder = ui.PictureRecorder();
        Canvas(recorder).drawColor(Colors.teal, BlendMode.src);
        final picture = await recorder.endRecording().toImage(300, 1200);
        final png = await picture.toByteData(format: ui.ImageByteFormat.png);
        image =
            'data:image/png;base64,${base64Encode(png!.buffer.asUint8List())}';
      });
      await looks.create(LookPhoto(id: '', image: image, top: '#223050'));
      await open(tester, looks: looks);
      Future<void> decode() async {
        for (final e in find.byType(Image).evaluate()) {
          await tester.runAsync(
            () => precacheImage((e.widget as Image).image, e),
          );
        }
        await tester.pumpAndSettle();
      }

      await decode();
      await tester.ensureVisible(find.byTooltip('사진과 비슷한 내 옷 보기'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('사진과 비슷한 내 옷 보기'));
      await tester.pumpAndSettle();
      await decode();
      final size = tester.getSize(find.byType(Image));
      expect(size.height, closeTo(400, 0.1));
      expect(size.width, closeTo(100, 0.1)); // 1 : 4 그대로
    });

    testWidgets('마우스로도 블록을 밀 수 있다', (tester) async {
      await open(tester);
      await tester.drag(
        find.text('네이비 니트'),
        const Offset(-250, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(find.text('아이보리 셔츠'), findsOneWidget);
    });

    testWidgets('움직임 줄이기면 일정 고르기가 바로 열린다', (tester) async {
      await open(
        tester,
        plans: [Plan(id: '1', title: '기말 발표', date: dayOf(testNow))],
      );
      tester
          .element(find.byType(NavigationBar))
          .read<SettingsViewModel>()
          .setForceReduceMotion(true);
      await tester.pumpAndSettle();
      await tester.tap(find.text('오늘 고정'));
      await tester.pump();
      await tester.pump();
      final top = tester.getTopLeft(find.text('어느 일정에 입을까요?'));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('어느 일정에 입을까요?')), top);
    });

    testWidgets('넓은 창에서는 가운데 640px로 모인다', (tester) async {
      await open(tester);
      tester.view.physicalSize = const Size(1280, 780);
      await tester.pumpAndSettle();
      // 색 블록은 창 끝까지, 이름과 버튼은 가운데 640px 안에
      expect(tester.getSize(find.byType(OutfitBlocks)).width, 1280);
      expect(
        tester.getTopLeft(find.text('네이비 니트')).dx,
        greaterThanOrEqualTo(320),
      );
      expect(
        tester.getTopRight(find.byTooltip('다음 윗옷')).dx,
        lessThanOrEqualTo(960),
      );
      final shuffle = find.widgetWithText(FilledButton, '다른 추천');
      final wear = find.widgetWithText(FilledButton, '오늘 고정');
      expect(tester.getTopLeft(shuffle).dx, 320);
      expect(tester.getTopRight(wear).dx, 960);
    });

    testWidgets('빈 자리에는 추가 버튼이 보이고, 큰 글씨에서도 넘치지 않는다', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester, items: _closet.take(5).toList());
      expect(find.text('신발 추가'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('신발 추가'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('신발 추가'));
      await tester.pumpAndSettle();
      final hex = tester.widget<TextFormField>(
        find.byKey(const Key('field-hex'), skipOffstage: false), // 접혀 있다
      );
      expect(hex.controller!.text, '#'); // 고르지 않은 색을 채우지 않는다
    });

    testWidgets('390×844 한 화면에 네 블록과 막대가 모두 들어온다', (tester) async {
      await open(tester, size: const Size(390, 844));
      final bar = tester.getTopLeft(find.byType(NavigationBar)).dy;
      expect(tester.getSize(find.byType(OutfitBlocks)).width, 390);
      expect(
        tester.getBottomLeft(find.byType(OutfitBlocks)).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.byTooltip(_all)).dy + 1),
      );
      expect(
        tester.getBottomLeft(find.widgetWithText(FilledButton, '오늘 고정')).dy,
        lessThan(bar),
      );
    });

    testWidgets('작은 폰 · 큰 글씨에서도 넘치지 않고 버튼은 44 이상이다', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final looks = MemoryLookRepository();
      await looks.create(
        const LookPhoto(id: '', image: 'data:image/png;base64,!'),
      );
      await open(tester, size: const Size(320, 568), looks: looks);
      for (final tip in ['윗옷 고정하기', '이전 윗옷', '다음 윗옷', _all, '사진 지우기']) {
        final button = find.ancestor(
          of: find.byTooltip(tip),
          matching: find.byType(IconButton),
        );
        final size = tester.getSize(tip == _all ? find.byTooltip(tip) : button);
        expect(size.shortestSide, greaterThanOrEqualTo(44), reason: tip);
      }
      await tester.tap(find.byTooltip('사진 따라 입기로 내려가기'));
      await tester.pumpAndSettle();
      expect(find.text('사진 따라 입기').hitTestable(), findsOneWidget);
      await tester.ensureVisible(find.byTooltip('사진과 비슷한 내 옷 보기'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('사진과 비슷한 내 옷 보기'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('한 줄 의견을 누르면 의견이 모두 보인다', (tester) async {
      await open(tester);
      final all = find.text('이렇게 고른 이유');
      expect(all.hitTestable(), findsNothing);
      await tester.tap(find.byTooltip(_all));
      await tester.pumpAndSettle();
      expect(all.hitTestable(), findsOneWidget);
    });

    /// 지금 블록에 놓인 옷 이름 (위에서 아래로)
    String shown(WidgetTester tester, List<Item> items) => [
      for (final i in items)
        if (find.text(i.name).evaluate().isNotEmpty) i.id,
    ].join('+');

    testWidgets('처음은 가장 좋은 추천이고, 다른 추천은 다 볼 때까지 되풀이하지 않는다', (tester) async {
      await open(tester, size: const Size(390, 844));
      final best = recommendOutfits(
        OutfitRequest(
          closet: _closet,
          weather: DayWeather(date: testNow, code: 0, high: 5, low: -3),
          look: '캐주얼',
        ),
      ).first;
      final first = shown(tester, _closet);
      expect(first.split('+').toSet(), {for (final i in best.items) i.id});
      expect(find.text('낮 5° — 코트에 니트'), findsOneWidget);

      final seen = {first};
      while (true) {
        await tester.tap(find.text('다른 추천'));
        await tester.pumpAndSettle();
        // 추운 날이라 늘 두꺼운 윗옷과 코트다
        expect(find.text('네이비 니트'), findsOneWidget);
        expect(find.text('카멜 코트'), findsOneWidget);
        final now = shown(tester, _closet);
        if (find.textContaining('추천을 다 봤어요').evaluate().isNotEmpty) {
          expect(now, first); // 가장 좋은 것부터 다시
          break;
        }
        expect(seen.add(now), isTrue, reason: now);
      }
      expect(seen.length, greaterThan(1));
      await tester.tap(find.text('다른 추천'));
      await tester.pumpAndSettle();
      expect(find.textContaining('추천을 다 봤어요'), findsNothing);
      expect(
        find.descendant(
          of: find.byTooltip(_all),
          matching: find.textContaining('낮 5° — '),
        ),
        findsOneWidget,
      );
    });

    testWidgets('날씨는 늘 본다: 켜고 끄는 칩 대신 이름표가 있다', (tester) async {
      await open(tester, size: const Size(390, 844));
      expect(find.byType(FilterChip), findsNothing);
      expect(
        find.descendant(of: find.byType(AppBar), matching: find.text('5°')),
        findsOneWidget,
      );
    });

    testWidgets('손으로 바꾸면 추천 대신 의견을 말한다', (tester) async {
      await open(tester);
      await tester.tap(find.byTooltip('다음 윗옷'));
      await tester.pumpAndSettle();
      expect(find.text('오늘 기온에는 얇아요: 아이보리 셔츠'), findsWidgets);
      expect(find.text('이 조합은 어때요?'), findsOneWidget);
      expect(find.text('이렇게 고른 이유'), findsNothing);
    });

    testWidgets('더운 날에는 겉옷을 빼고 까닭을 말하며, 손으로는 입어 볼 수 있다', (tester) async {
      await open(
        tester,
        weather: FakeWeatherRepository(high: 33, low: 25),
        size: const Size(390, 844),
      );
      expect(find.text('겉옷 없이'), findsOneWidget);
      expect(find.text('더운 날이라 겉옷은 뺐어요'), findsWidgets);
      expect(find.text('아이보리 셔츠'), findsOneWidget);
      expect(find.text('낮 33° — 겉옷 없이 가볍게'), findsOneWidget);

      await tester.tap(find.byTooltip('다음 겉옷'));
      await tester.pumpAndSettle();
      expect(find.text('카멜 코트'), findsOneWidget);
      expect(find.textContaining('더울 수 있어요: 카멜 코트'), findsWidgets);
    });

    testWidgets('오늘 입기로 한 옷은 고정되어 있고, 고정을 풀 수 있다', (tester) async {
      await open(
        tester,
        size: const Size(390, 844),
        items: [
          for (final i in _closet)
            i.id == 't1' ? i.copyWith(wearOn: ['2026-12-23']) : i,
        ],
      );
      for (var i = 0; i < 3; i++) {
        expect(find.text('아이보리 셔츠'), findsOneWidget);
        expect(find.text('오늘 입기로 했어요'), findsOneWidget);
        await tester.tap(find.text('다른 추천'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.byTooltip('윗옷 고정 풀기'));
      await tester.pumpAndSettle();
      expect(find.text('아이보리 셔츠'), findsOneWidget); // 풀어도 바로 바뀌지는 않는다
      await tester.tap(find.text('다른 추천'));
      await tester.pumpAndSettle();
      expect(find.text('네이비 니트'), findsOneWidget);
      expect(find.byTooltip('윗옷 고정하기'), findsOneWidget);
    });

    testWidgets('오늘 고정해도 놓인 옷은 그대로다', (tester) async {
      final repo = MemoryPlanRepository(seed: const []);
      await open(tester, planRepository: repo);
      final before = shown(tester, _closet);
      await tester.tap(find.text('오늘 고정'));
      await tester.pumpAndSettle();
      expect(find.text('오늘은 이 코디로 고정했어요.'), findsOneWidget);
      expect(shown(tester, _closet), before);
      expect((await repo.fetchAll()).single.outfit.toSet(), {
        ...before.split('+'),
      });
    });

    testWidgets('오늘 일정이 있으면 그 분위기로 추천한다', (tester) async {
      final formal = [
        ..._closet,
        _item('b3', '정장 바지', '하의', hex: '#1F2122', look: '포멀'),
        _item('s3', '블랙 구두', '신발', hex: '#1F2122', look: '포멀'),
      ];

      await open(
        tester,
        items: formal,
        plans: [
          Plan(id: '1', title: '면접', date: dayOf(testNow), type: '발표·면접'),
        ],
      );
      expect(find.text('정장 바지'), findsOneWidget);
      expect(find.text('블랙 구두'), findsOneWidget);
    });

    testWidgets('날씨에 안 맞는 위시는 권하지 않고, 왜 안 보이는지 말한다', (tester) async {
      await open(
        tester,
        weather: FakeWeatherRepository(high: 33, low: 25),
        items: [
          ..._closet,
          _item('w1', '버건디 니트', '상의', warmth: 3, owned: false),
        ],
      );
      await tester.tap(find.text('위시도'));
      await tester.pumpAndSettle();
      expect(find.text('버건디 니트'), findsNothing);
      expect(find.textContaining('오늘 날씨에 맞는 위시가 없어요'), findsOneWidget);
    });

    testWidgets('낮은 화면에서도 신발까지 온전히 보이고, 네 블록이 똑같이 줄어든다', (tester) async {
      await open(tester, size: const Size(360, 640));
      final top = tester.getTopLeft(find.byType(OutfitBlocks)).dy;
      final bottom = tester.getBottomLeft(find.byType(OutfitBlocks)).dy;
      expect(
        bottom,
        lessThanOrEqualTo(tester.getTopLeft(find.byTooltip(_all)).dy),
      );
      final heights = {
        for (final p in find.byType(PageView).evaluate()) p.size!.height,
      };
      expect(heights, hasLength(1));
      expect(heights.single * 4, bottom - top);
    });

    testWidgets('겹쳐 붙인 스티커가 아래 블록에 잘리지 않고 이름을 가리지 않는다', (tester) async {
      await open(tester, size: const Size(390, 844));
      for (final item in ['카멜 코트', '네이비 니트', '라이트 데님', '화이트 스니커즈']) {
        final page = find.ancestor(
          of: find.text(item),
          matching: find.byType(PageView),
        );
        final block = tester.getRect(page);
        final picture = find.descendant(
          of: page,
          matching: find.byType(ItemPicture),
        );
        final box = tester.getSize(picture);
        expect(box.height, greaterThan(block.height * 0.85), reason: item);
        expect(
          tester.getCenter(picture).dy + box.height / 2,
          lessThanOrEqualTo(block.bottom),
          reason: item,
        );
        expect(
          tester.getTopRight(find.text(item)).dx,
          lessThanOrEqualTo(block.width * 0.4),
          reason: item,
        );
      }
    });

    testWidgets('담아 둔 위시가 없으면 알려 주고 쇼핑으로 갈 수 있다', (tester) async {
      await open(tester);
      await tester.tap(find.text('위시도'));
      await tester.pumpAndSettle();
      expect(find.text('위시 항아리가 아직 비어 있어요.'), findsOneWidget);
      await tester.tap(find.text('담으러 가기'));
      await tester.pumpAndSettle();
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, HomeTab.shop);
    });

    testWidgets('없는 옷도: 한 벌만 끼우고 표시하며, 담으면 위시가 된다', (tester) async {
      final repo = FakeItemRepository(seed: _closet);
      final plans = MemoryPlanRepository(seed: const []);
      await open(tester, repository: repo, planRepository: plans);
      await tester.tap(find.text('없는 옷도'));
      await tester.pumpAndSettle();
      expect(find.text('아직 없어요'), findsOneWidget);
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.text('다른 추천'));
        await tester.pumpAndSettle();
        expect(find.text('아직 없어요'), findsOneWidget);
        expect(find.textContaining('아직 없는 옷이에요: '), findsOneWidget);
      }

      await tester.tap(find.text('오늘 고정'));
      await tester.pumpAndSettle();
      expect(find.text('아직 없는 옷이 있어요'), findsOneWidget);
      await tester.tap(find.text('항아리에 담기'));
      await tester.pumpAndSettle();
      expect(find.text('위시 항아리에 담았어요.'), findsOneWidget);
      expect(await plans.fetchAll(), isEmpty);
      final saved = repo.created.single;
      expect(saved.owned, isFalse);
      expect(isCatalog(saved), isFalse);
      expect(catalogItems.map((i) => i.image), contains(saved.image));

      // 담은 옷은 블록에 그대로 있고, 이제 '위시'라고 적힌다
      expect(find.text('아직 없어요'), findsNothing);
      expect(find.text('위시'), findsOneWidget);
      expect(
        find.bySemanticsLabel(RegExp(RegExp.escape(saved.name))),
        findsWidgets,
      );
      // 안내는 스스로 사라지고, 다시 눌러도 또 담기지 않는다
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text('위시 항아리에 담았어요.'), findsNothing);
      await tester.tap(find.text('오늘 고정'));
      await tester.pumpAndSettle();
      expect(find.text('아직 옷장에 없는 옷이에요'), findsOneWidget);
      expect(repo.created, hasLength(1));
    });

    testWidgets('옷장이 비어도 없는 옷만으로 추천받을 수 있다', (tester) async {
      await open(tester, items: []);
      expect(find.text('윗옷 추가'), findsOneWidget);
      expect(find.text('다른 추천'), findsNothing);
      await tester.ensureVisible(find.text('없는 옷으로 추천받기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('없는 옷으로 추천받기'));
      await tester.pumpAndSettle();
      expect(find.text('아직 없어요'), findsWidgets);
      await tester.tap(find.text('다른 추천'));
      await tester.pumpAndSettle();
      expect(find.text('아직 없어요'), findsWidgets);
      expect(tester.takeException(), isNull);
    });

    group('사진 저장이 늦게 끝나면', () {
      Future<_SlowLooks> add(WidgetTester tester) async {
        final looks = _SlowLooks();
        await open(tester, looks: looks);
        tester
            .widget<PhotoSourceBar>(find.byType(PhotoSourceBar))
            .onPhoto('data:image/png;base64,!');
        await tester.pump();
        expect(find.text('사진에서 색을 읽는 중…'), findsOneWidget);
        return looks;
      }

      testWidgets('그대로 기다렸으면 사진 화면을 연다', (tester) async {
        final looks = await add(tester);
        looks.gate.complete();
        await tester.pumpAndSettle();
        expect(find.text('블록에 올리기'), findsOneWidget);
      });

      testWidgets('다른 탭으로 갔으면 열지 않고 알리기만 한다', (tester) async {
        final looks = await add(tester);
        await tester.tap(find.text('일정'));
        await tester.pump(const Duration(milliseconds: 300));
        looks.gate.complete();
        await tester.pumpAndSettle();
        expect(find.text('블록에 올리기'), findsNothing);
        expect(find.text('사진을 저장했어요.'), findsOneWidget);
      });

      testWidgets('다른 화면을 열었으면 그 위를 덮지 않는다', (tester) async {
        final looks = await add(tester);
        unawaited(
          Navigator.of(tester.element(find.byType(NavigationBar))).push(
            MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: Text('다른 화면')),
            ),
          ),
        );
        await tester.pump(const Duration(milliseconds: 500));
        looks.gate.complete();
        await tester.pumpAndSettle();
        expect(find.text('블록에 올리기'), findsNothing);
        expect(find.text('다른 화면'), findsOneWidget);
        expect(find.text('사진을 저장했어요.'), findsOneWidget);
        expect(await looks.fetchAll(), hasLength(1));
      });
    });
  });

  test('블록 색 위의 글자는 어떤 옷 색에서도 대비 4.5:1을 넘고, 흰 테두리가 보인다', () {
    double contrast(Color a, Color b) {
      final (x, y) = (a.computeLuminance(), b.computeLuminance());
      return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
    }

    final random = math.Random(5);
    for (var n = 0; n < 4000; n++) {
      final hex = random.nextInt(0x1000000).toRadixString(16).padLeft(6, '0');
      final item = _item('x', '옷', '상의', hex: '#$hex');
      expect(contrast(item.swatch, textOn(item.swatch)), greaterThan(4.5));
      final back = blockColor(item);
      expect(contrast(back, textOn(back)), greaterThan(4.5), reason: hex);
      expect(contrast(back, Colors.white), greaterThan(1.3), reason: hex);
      expect(contrast(back, Paper.night), greaterThan(1.3), reason: hex);
    }
  });

  group('블록 색', () {
    double contrast(Color a, Color b) {
      final (x, y) = (a.computeLuminance(), b.computeLuminance());
      return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05);
    }

    Blocks wear(String outer, String top, String bottom, String shoes) => {
      BlockSlot.outer: _item('o', '겉옷', '아우터', hex: outer),
      BlockSlot.top: _item('t', '윗옷', '상의', hex: top),
      BlockSlot.bottom: _item('b', '아래옷', '하의', hex: bottom),
      BlockSlot.shoes: _item('s', '신발', '신발', hex: shoes),
    };

    void apart(Blocks blocks) {
      final colors = blockColors(blocks).values.toList();
      for (var i = 0; i < colors.length; i++) {
        final c = colors[i];
        expect(contrast(c, textOn(c)), greaterThan(4.5), reason: '$blocks');
        expect(contrast(c, Colors.white), greaterThan(1.3));
        if (i == 0) continue;
        expect(
          colorDistance(c, colors[i - 1]),
          greaterThanOrEqualTo(blockGap),
          reason: '$blocks',
        );
      }
    }

    test('이웃한 블록은 어떤 옷이 놓여도 눈으로 나뉜다', () {
      const black = '#141416', gray = '#808080', white = '#FFFFFF';
      for (final one in [black, gray, white, '#433F3B', '#26324F']) {
        apart(wear(one, one, one, one));
      }
      apart(wear(black, '#E8DCC8', '#36393B', black));
      final random = math.Random(9);
      String any() =>
          '#${random.nextInt(0x1000000).toRadixString(16).padLeft(6, '0')}';
      for (var n = 0; n < 2000; n++) {
        apart(wear(any(), any(), any(), any()));
      }
      // 겉옷 없음 · 원피스가 아래옷 자리를 덮을 때
      final dress = {
        ...wear(black, black, black, black),
        BlockSlot.outer: null,
        BlockSlot.top: _item('d', '원피스', '원피스', hex: black),
      };
      apart(dress);
      expect(blockColors(dress), hasLength(3));
    });

    test('똑같은 회색이 이웃하면 밝기가 0.12 가까이 벌어진다', () {
      final colors = blockColors(
        wear('#141416', '#141416', '#141416', '#141416'),
      ).values.map((c) => HSLColor.fromColor(c).lightness).toList();
      for (var i = 1; i < 4; i++) {
        expect((colors[i] - colors[i - 1]).abs(), greaterThan(0.115));
      }
    });

    test('짙은 옷도 제 색으로 보인다: 갈색은 갈색, 남색은 남색, 검정은 먹빛', () {
      HSLColor of(String name, String hex) =>
          HSLColor.fromColor(blockColor(_item('x', name, '하의', hex: hex)));
      final brown = of('다크브라운 슬랙스', '#433F3B');
      expect(brown.hue, inInclusiveRange(10, 40));
      expect(brown.saturation, greaterThan(0.15));
      final navy = of('네이비 봄버', '#3E3B3D'); // 사진에서 읽은 색은 거의 회색
      expect(navy.hue, inInclusiveRange(210, 235));
      expect(navy.saturation, greaterThan(0.15));
      final ink = of('블랙 코트', '#121315');
      expect(ink.hue, inInclusiveRange(210, 235));
      expect(ink.lightness, lessThan(0.3));
    });
  });
}

const _all = '이 조합에 대한 의견 모두 보기';
