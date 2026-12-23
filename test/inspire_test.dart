// 영감 탭 테스트 — 블록 계산(무작위 · 고정 · 날씨 무게 · 사진 색)과 화면에서 오늘 옷으로 정하기
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:codi_palette/data/look_repository.dart';
import 'package:codi_palette/data/plan_repository.dart';
import 'package:codi_palette/logic/inspire.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/look_photo.dart';
import 'package:codi_palette/models/plan.dart';
import 'package:codi_palette/models/weather.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:codi_palette/viewmodels/settings_view_model.dart';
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

String _key(Blocks b) => outfitOf(b).map((i) => i.id).join('+');

void main() {
  group('무작위', () {
    final options = blockOptions(_closet);

    test('고정한 블록은 그대로이고, 같은 조합이 연달아 나오지 않는다', () {
      final random = math.Random(1);
      var now = placeBlocks(options, {});
      for (var i = 0; i < 200; i++) {
        final next = shuffleBlocks(
          options: options,
          current: now,
          locked: {BlockSlot.top, BlockSlot.outer},
          random: random,
        );
        expect(next[BlockSlot.top]?.id, 't1');
        expect(next[BlockSlot.outer]?.id, 'o1');
        expect(_key(next), isNot(_key(now)));
        now = next;
      }
    });

    test('다른 조합이 없으면 그대로 둔다', () {
      final one = blockOptions([_closet[1], _closet[3]]);
      final now = placeBlocks(one, {});
      final next = shuffleBlocks(
        options: one,
        current: now,
        locked: {},
        random: math.Random(1),
      );
      expect(_key(next), 't1+b1');
    });

    test('원피스는 아래옷 자리를 덮고, 아래옷을 고정하면 뽑히지 않는다', () {
      final dress = _item('d1', '니트 원피스', '원피스');
      final withDress = blockOptions([..._closet, dress]);
      final now = placeBlocks(withDress, {BlockSlot.top: dress});
      expect(_key(now), 'o1+d1+s1');

      final random = math.Random(3);
      for (var i = 0; i < 100; i++) {
        final next = shuffleBlocks(
          options: withDress,
          current: now,
          locked: {BlockSlot.bottom},
          random: random,
        );
        expect(isDress(next[BlockSlot.top]), isFalse);
      }
    });

    test('추운 날 날씨에 맞게 뽑으면 두꺼운 옷과 겉옷이 훨씬 자주 나온다', () {
      final random = math.Random(7);
      var now = placeBlocks(options, {});
      var warmTops = 0, coats = 0;
      for (var i = 0; i < 300; i++) {
        now = shuffleBlocks(
          options: options,
          current: now,
          locked: {},
          random: random,
          weightOf: (item) => todayWeight(item, _cold, usualLook: '단정'),
        );
        if (now[BlockSlot.top]!.warmth == 3) warmTops++;
        if (now[BlockSlot.outer] != null) coats++;
      }
      expect(warmTops, greaterThan(240));
      expect(coats, greaterThan(270));
    });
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
    }) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        testApp(
          items: FakeItemRepository(seed: items ?? _closet),
          plans: plans,
          planRepository: planRepository,
          looks: looks,
          tab: HomeTab.inspire,
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('화살표로 바꾸고, 고정한 블록은 무작위에도 남는다', (tester) async {
      await open(tester);
      expect(find.text('아이보리 셔츠'), findsOneWidget);

      await tester.tap(find.byTooltip('다음 윗옷'));
      await tester.pumpAndSettle();
      expect(find.text('네이비 니트'), findsOneWidget);
      expect(find.text('아이보리 셔츠'), findsNothing);

      await tester.tap(find.byTooltip('윗옷 고정하기'));
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.text('무작위'));
        await tester.pumpAndSettle();
        expect(find.text('네이비 니트'), findsOneWidget);
      }
    });

    testWidgets('오늘 일정이 있으면 골라서 저장한다', (tester) async {
      final repo = MemoryPlanRepository(
        seed: [
          Plan(id: '1', title: '기말 발표', date: dayOf(testNow), time: '14:00'),
        ],
      );
      await open(tester, planRepository: repo);
      await tester.tap(find.text('오늘 이걸로 입기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('기말 발표'));
      await tester.pumpAndSettle();

      expect(find.textContaining('입을 옷으로 정했어요'), findsOneWidget);
      final saved = await repo.fetchAll();
      expect(saved.single.outfit, ['o1', 't1', 'b1', 's1']);
    });

    testWidgets('도는 중에 또 눌러도 화면에 멈춘 옷과 저장한 옷이 같다', (tester) async {
      final repo = MemoryPlanRepository(seed: const []);
      await open(tester, planRepository: repo);
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.text('무작위'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 130));
      }
      await tester.tap(find.byTooltip('이전 아래옷'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('오늘 이걸로 입기'));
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
      await tester.tap(find.text('무작위'));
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
      await tester.fling(find.text('아이보리 셔츠'), const Offset(-250, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('네이비 니트'), findsOneWidget);

      await tester.ensureVisible(find.byTooltip('사진 지우기'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('사진 지우기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('지우기'));
      await tester.pumpAndSettle();
      expect(await looks.fetchAll(), isEmpty);
      expect(find.text('아직 모아 둔 사진이 없어요.'), findsOneWidget);
    });

    testWidgets('후보 옷은 맞춰 볼 수만 있고 오늘 옷으로 정하지 못한다', (tester) async {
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

      await tester.tap(find.text('살까 고민 중인 옷도 넣기'));
      await tester.pumpAndSettle();
      expect(find.text('버건디 니트'), findsOneWidget);
      expect(find.text('후보'), findsOneWidget);

      await tester.tap(find.text('오늘 이걸로 입기'));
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
        find.text('아이보리 셔츠'),
        const Offset(-250, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(find.text('네이비 니트'), findsOneWidget);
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
      await tester.tap(find.text('오늘 이걸로 입기'));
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
      expect(tester.getSize(find.byType(SegmentedButton<bool>)).width, 640);
      final left = tester.getTopLeft(find.byIcon(Icons.casino_outlined)).dx;
      expect(left, greaterThan(320));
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
        find.byKey(const Key('field-hex')),
      );
      expect(hex.controller!.text, '#'); // 고르지 않은 색을 채우지 않는다
    });
  });
}
