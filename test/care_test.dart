// 세탁법 테스트 — 이름으로 짐작하는 규칙, 안전 문구, 카드와 화면의 흐름.
import 'package:codi_palette/data/catalog_items.dart';
import 'package:codi_palette/data/memory_item_repository.dart';
import 'package:codi_palette/logic/care.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/screens/care_screen.dart';
import 'package:codi_palette/screens/item_detail_screen.dart';
import 'package:codi_palette/widgets/care_card.dart';
import 'package:codi_palette/widgets/care_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

Item _item(
  String name,
  String category, {
  int warmth = 2,
  String look = '캐주얼',
  String hex = '#808080',
}) => Item(
  id: name,
  name: name,
  category: category,
  warmth: warmth,
  look: look,
  hex: hex,
);

CareKind _kind(String name, String category, {int warmth = 2}) =>
    careOf(_item(name, category, warmth: warmth)).kind;

void main() {
  group('careOf', () {
    test('이름의 낱말로 천을 짐작한다', () {
      const cases = [
        ('네이비 울 코트', '아우터', CareKind.woolCoat),
        ('오트밀 캐시미어 머플러', '포인트', CareKind.cashmere),
        ('크림 케이블 가디건', '상의', CareKind.knit),
        ('네이비 줄무늬 티셔츠', '상의', CareKind.tee),
        ('화이트 옥스포드 셔츠', '상의', CareKind.shirt),
        ('연청 데님 셔츠', '상의', CareKind.denim),
        ('차콜 울 슬랙스', '하의', CareKind.woolBottom),
        ('블랙 후드 숏패딩', '아우터', CareKind.down),
        ('화이트 플리스 자켓', '아우터', CareKind.fleece),
        ('블랙 라이더 자켓', '아우터', CareKind.leather),
        ('카멜 스웨이드 버킷백', '포인트', CareKind.suede),
        ('블랙 무스탕', '아우터', CareKind.shearling),
        ('베이지 린넨 반바지', '하의', CareKind.linen),
        ('그레이 새틴 셔츠', '상의', CareKind.silk),
        ('네이비 트랙 팬츠', '하의', CareKind.sport),
        ('하늘색 바람막이 자켓', '아우터', CareKind.windbreaker),
        ('악어 캔버스 에코백', '포인트', CareKind.fabricBag),
        ('블랙 레더 토트백', '포인트', CareKind.leatherBag),
        ('크림 검솔 스니커즈', '신발', CareKind.sneakers),
        ('다크브라운 첼시부츠', '신발', CareKind.boots),
        ('블랙 레더 더비슈즈', '신발', CareKind.shoes),
        ('베이지 코튼 볼캡', '포인트', CareKind.cap),
        ('블루 체크 울 머플러', '포인트', CareKind.scarf),
        ('그레이 니트 장갑', '포인트', CareKind.knitSmall),
      ];
      for (final (name, category, kind) in cases) {
        expect(_kind(name, category), kind, reason: name);
        expect(careOf(_item(name, category)).guessed, isTrue, reason: name);
      }
    });

    test('낱말 속에 숨은 글자에 속지 않는다', () {
      // 퍼프 · 지퍼 · 슬리퍼는 털이 아니고, 부츠컷은 신발이 아니다
      expect(_kind('블랙 퍼프 티셔츠', '상의'), CareKind.tee);
      expect(_kind('연청 지퍼 데님 치마', '하의'), CareKind.denim);
      expect(_kind('화이트 슬리퍼', '신발'), CareKind.shoes);
      expect(_kind('샌드 퍼 슬리퍼', '신발'), CareKind.shearling);
      expect(_kind('하운드투스 부츠컷 슬랙스', '하의'), CareKind.slacks);
      expect(_kind('올리브 점퍼', '아우터'), CareKind.outer);
      expect(_kind('그레이지 플리츠 치마', '하의'), CareKind.bottom);
    });

    test('천을 모르면 종류 · 두께 · 분위기로 고르고, 모른다고 말한다', () {
      final dress = careOf(_item('여름 원피스', '원피스'));
      expect(dress.kind, CareKind.dress);
      expect(dress.guessed, isFalse);
      expect(dress.note, contains('라벨이 먼저'));
      expect(careOf(_item('파란 옷', '하의', look: '운동')).kind, CareKind.sport);
      // 두꺼운 코트는 울로, 얇은 코트는 트렌치코트처럼 본다
      expect(_kind('그레이 코트', '아우터', warmth: 3), CareKind.woolCoat);
      expect(_kind('그레이 코트', '아우터'), CareKind.tailored);
      for (final c in itemCategories) {
        expect(careOf(_item('', c)).guessed, isFalse, reason: c);
      }
    });

    test('줄여 쓴 이름 · 흔한 이름도 알아듣는다', () {
      const cases = [
        ('블랙 반팔티', '상의', CareKind.tee),
        ('흰 티', '상의', CareKind.tee),
        ('그레이 후드티', '상의', CareKind.sweat),
        ('파티 드레스', '원피스', CareKind.dress),
        ('화이트 목폴라', '상의', CareKind.knit),
        ('그레이 후드집업', '아우터', CareKind.sweat),
        ('베이지 핸드메이드 코트', '아우터', CareKind.woolCoat),
        ('구스 롱자켓', '아우터', CareKind.down),
        ('브라운 뽀글이', '아우터', CareKind.fleece),
        ('흑청 반바지', '하의', CareKind.denim),
        ('베이지 치노 팬츠', '하의', CareKind.bottom),
        ('화이트 양말', '포인트', CareKind.socks),
        ('네이비 실크 스카프', '포인트', CareKind.silk),
        ('연청 데님 토트백', '포인트', CareKind.fabricBag),
        ('네이비 넥타이', '포인트', CareKind.accessory),
      ];
      for (final (name, category, kind) in cases) {
        expect(_kind(name, category), kind, reason: name);
      }
      expect(careOf(_item('아이보리 코튼 팬츠', '하의')).guessed, isTrue);
    });

    test('물 온도가 기호보다 뜨겁지 않다', () {
      for (final k in CareKind.values) {
        if (k.signs.contains(CareSign.wash40)) continue;
        expect(k.water, isNot(contains('40')), reason: k.name);
      }
    });

    test('진한 데님과 흰옷은 따로 빨라고 한다', () {
      expect(
        careOf(_item('인디고 데님', '하의', hex: '#1E2940')).colorTip,
        contains('따로'),
      );
      expect(
        careOf(_item('화이트 티셔츠', '상의', hex: '#FAFAF8')).colorTip,
        contains('밝은 옷끼리'),
      );
      // 사진 속 흰 셔츠는 회색에 가까운 값으로 읽힌다
      expect(
        careOf(_item('화이트 옥스포드 셔츠', '상의', hex: '#D9D8D5')).colorTip,
        contains('밝은 옷끼리'),
      );
      expect(careOf(_item('화이트 스니커즈', '신발', hex: '#FAFAF8')).colorTip, isEmpty);
    });

    test('갈래마다 기호 3~4개 · 하지 말 것 2개, 물과 기호가 서로 맞는다', () {
      for (final k in CareKind.values) {
        expect(k.signs.length, inInclusiveRange(3, 4), reason: k.name);
        expect(k.signs.toSet().length, k.signs.length, reason: k.name);
        expect(k.donts.length, 2, reason: k.name);
        expect(k.signs.contains(CareSign.noWash), !k.washable, reason: k.name);
        expect(k.water.isEmpty, !k.washable, reason: k.name);
      }
      for (final k in [CareKind.down, CareKind.sport, CareKind.fleece]) {
        expect(k.donts, contains('섬유유연제 넣기'));
      }
      // 라벨 읽기 화면에 빠진 기호가 없다
      expect(
        careSignGroups.values.expand((s) => s).toSet(),
        CareSign.values.toSet(),
      );
    });

    test('도감과 데모의 모든 옷에 세탁법이 있다', () {
      for (final i in [...demoItems, ...catalogItems]) {
        final kind = careOf(i).kind;
        if (i.category == '신발' || !kind.washable) {
          expect(kind.title, '이렇게 돌봐요', reason: i.name);
        }
        expect(kind.key, isNotEmpty);
      }
    });
  });

  group('화면', () {
    Future<void> open(
      WidgetTester tester,
      Widget page, {
      List<Item>? items,
      bool fail = false,
      Size size = const Size(390, 1600),
      double scale = 1,
    }) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(
        testApp(
          items: FakeItemRepository(seed: items ?? demoItems, fail: fail),
        ),
      );
      await tester.pumpAndSettle();
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(MaterialPageRoute<void>(builder: (_) => page));
      await tester.pumpAndSettle();
    }

    testWidgets('상세의 카드를 누르면 세탁법 전체가 열린다', (tester) async {
      final knit = demoItems.firstWhere((i) => i.name == '크림 케이블 가디건');
      await open(tester, ItemDetailScreen(card: knit));
      expect(find.text('이렇게 빨아요'), findsOneWidget);
      await tester.ensureVisible(find.byType(CareCard));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(CareCard));
      await tester.pumpAndSettle();
      expect(find.byType(CareScreen), findsOneWidget);
      expect(find.text('이건 하지 마세요'), findsOneWidget);
      expect(find.text('비틀어 짜기'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('라벨이 먼저예요')), findsOneWidget);
    });

    testWidgets('카드를 빠르게 두 번 눌러도 한 장만 열리고, 바로 돌아올 수 있다', (tester) async {
      final knit = demoItems.firstWhere((i) => i.name == '크림 케이블 가디건');
      await open(tester, ItemDetailScreen(card: knit));
      await tester.ensureVisible(find.byType(CareCard));
      await tester.pumpAndSettle();
      final spot = tester.getCenter(find.byType(CareCard));
      await tester.tapAt(spot);
      await tester.pump(const Duration(milliseconds: 40));
      await tester.tapAt(spot);
      await tester.pump(const Duration(milliseconds: 40));
      expect(find.byType(CareScreen, skipOffstage: false), findsOneWidget);
      // 전환이 끝나기 전에 돌아가도 상세가 그대로 있다
      tester.state<NavigatorState>(find.byType(Navigator).first).pop();
      await tester.pumpAndSettle();
      expect(find.byType(CareScreen, skipOffstage: false), findsNothing);
      expect(find.byType(CareCard), findsOneWidget);
    });

    testWidgets('아직 사지 않은 위시에는 카드가 없다', (tester) async {
      await open(
        tester,
        ItemDetailScreen(card: _item('버건디 니트', '상의').copyWith(owned: false)),
      );
      expect(find.byType(CareCard), findsNothing);
    });

    testWidgets('기호를 누르면 뜻이 바뀐다', (tester) async {
      await open(tester, const CareScreen());
      await tester.tap(find.bySemanticsLabel(CareSign.noTumble.label));
      await tester.pumpAndSettle();
      expect(find.text(CareSign.noTumble.meaning), findsOneWidget);
      expect(find.text(CareSign.wash30Wool.meaning), findsNothing);
    });

    testWidgets('내 옷을 갈래로 모아 보여 주고, 누르면 그 세탁법이 열린다', (tester) async {
      await open(tester, const CareScreen(), items: sampleItems);
      await tester.tap(find.text('내 옷'));
      await tester.pumpAndSettle();
      expect(find.text(CareKind.knit.label), findsOneWidget);
      expect(find.text(CareKind.denim.label), findsNothing);
      await tester.tap(find.text(CareKind.knit.label));
      await tester.pumpAndSettle();
      expect(find.text(CareKind.knit.key), findsOneWidget);
    });

    testWidgets('옷장이 비었으면 옷 추가로 이어 준다', (tester) async {
      await open(tester, const CareScreen(), items: []);
      await tester.tap(find.text('내 옷'));
      await tester.pumpAndSettle();
      expect(find.textContaining('빨 옷이 없어요'), findsOneWidget);
    });

    testWidgets('옷장을 못 읽으면 다시 시도할 수 있다', (tester) async {
      await open(tester, const CareScreen(), fail: true);
      await tester.tap(find.text('내 옷'));
      await tester.pumpAndSettle();
      expect(find.text('다시 시도'), findsOneWidget);
    });

    testWidgets('얼룩을 고르면 순서가 바뀌고, 락스 경고는 늘 보인다', (tester) async {
      await open(tester, const CareScreen());
      await tester.tap(find.text('얼룩'));
      await tester.pumpAndSettle();
      for (final s in stains) {
        await tester.tap(find.widgetWithText(ChoiceChip, s.name));
        await tester.pumpAndSettle();
        expect(s.steps.length, 3);
        expect(
          find.bySemanticsLabel(RegExp(RegExp.escape(s.steps.first))),
          findsOneWidget,
        );
        expect(find.bySemanticsLabel(RegExp('락스는 식초')), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('물에 빨 수 있는 옷만')), findsOneWidget);
      }
    });

    testWidgets('작은 화면 · 큰 글씨에서도 넘치지 않는다', (tester) async {
      for (final kind in CareKind.values) {
        final item = [
          ...demoItems,
          ...catalogItems,
        ].where((i) => careOf(i).kind == kind).firstOrNull;
        if (item == null) continue;
        await open(
          tester,
          CareScreen(item: item),
          size: const Size(360, 640),
          scale: 1.6,
        );
        await tester.drag(find.byType(ListView).last, const Offset(0, -2000));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: kind.label);
      }
    });

    testWidgets('기호마다 화면 읽기 이름이 있다', (tester) async {
      final handle = tester.ensureSemantics();
      for (final s in CareSign.values) {
        await tester.pumpWidget(MaterialApp(home: Center(child: CareIcon(s))));
        expect(find.bySemanticsLabel('세탁 기호, ${s.label}'), findsOneWidget);
      }
      handle.dispose();
    });
  });
}
