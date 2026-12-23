// 위시 항아리 테스트 — 쌓기 · 넣는 흐름(ViewModel) · 화면. 서버와 인터넷 없이 돈다.
import 'dart:async';
import 'dart:convert';

import 'package:codi_palette/data/catalog_items.dart';
import 'package:codi_palette/data/link_product.dart';
import 'package:codi_palette/data/profile_repository.dart';
import 'package:codi_palette/logic/shopping.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/weather.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:codi_palette/screens/wish_add_screen.dart';
import 'package:codi_palette/screens/wish_detail_screen.dart';
import 'package:codi_palette/viewmodels/item_view_model.dart';
import 'package:codi_palette/viewmodels/settings_view_model.dart';
import 'package:codi_palette/viewmodels/wish_view_model.dart';
import 'package:codi_palette/widgets/app_style.dart';
import 'package:codi_palette/widgets/wish_jar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

/// 1×1 투명 PNG
final _png = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==',
);
final photo = 'data:image/png;base64,${base64Encode(_png)}';
final sticker = 'data:image/png;sticker=1;base64,${base64Encode(_png)}';

const shopLink = 'https://www.shop.com/p/1';
const LinkProduct knit = (
  link: shopLink,
  image: 'https://img.shop.com/1.jpg',
  title: '울 케이블 니트',
  color: '',
  price: '39,000원',
  shop: 'shop.com',
);

List<Item> wishesOf(int n) => [
  for (var i = 0; i < n; i++)
    catalogItems[(i * 37 + 5) % catalogItems.length].copyWith(id: 'w$i'),
];

WishViewModel model({
  Future<LinkProduct> Function(String)? findLink,
  List<Rect> pieces = const [
    Rect.fromLTWH(0.1, 0.1, 0.5, 0.4),
    Rect.fromLTWH(0.2, 0.6, 0.4, 0.3),
  ],
  Future<String?> Function(String, Rect)? crop,
  Future<String?> Function(String)? cutOut,
  Future<Item> Function(Item)? save,
}) => WishViewModel(
  findLink: findLink ?? (_) async => knit,
  findPieces: (_) async => pieces,
  crop: crop ?? (_, _) async => photo,
  cutOut: cutOut ?? (_) async => sticker,
  readColor: (_) async => '#F2EEE3',
  shrink: (_) async => null,
  save: save ?? (i) async => i.copyWith(id: 'new'),
);

Widget host(Widget home, {FakeItemRepository? repo, HomeTab? tab}) =>
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => SettingsViewModel(MemoryProfileRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => ItemViewModel(repo ?? FakeItemRepository()),
        ),
        ChangeNotifierProvider(create: (_) => tab ?? HomeTab(HomeTab.shop)),
      ],
      child: MaterialApp(theme: buildAppTheme(), home: home),
    );

Widget jarPage(
  List<Item> items, {
  ValueChanged<Item>? onTap,
  VoidCallback? onAdd,
  String? newId,
}) => Scaffold(
  body: SingleChildScrollView(
    padding: const EdgeInsets.all(16),
    child: WishJar(
      items: items,
      newId: newId,
      onTap: onTap ?? (_) {},
      onAdd: onAdd ?? () {},
    ),
  ),
);

/// 버튼을 누르면 [page]를 여는 화면 — 닫힐 때 돌려준 값을 볼 수 있다
class _Opener extends StatelessWidget {
  const _Opener(this.page, this.onBack);

  final Widget page;
  final ValueChanged<Object?> onBack;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: TextButton(
      onPressed: () async => onBack(
        await Navigator.of(
          context,
        ).push<Object?>(MaterialPageRoute(builder: (_) => page)),
      ),
      child: const Text('열기'),
    ),
  );
}

void screen(WidgetTester tester, Size size, [double scale = 1]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
}

void main() {
  group('쌓기', () {
    const inside = Rect.fromLTWH(20, 120, 320, 265);
    Map<Item, JarSpot> pile(List<Item> items, {int shake = 0, String? front}) =>
        pileUp(
          items,
          inside: inside,
          corner: 60,
          aspectOf: (i) => i.category == '하의' ? 0.7 : 1.1,
          shake: shake,
          front: front,
        );

    test('같은 옷이면 늘 같은 자리, 흔들면 다른 자리', () {
      final items = wishesOf(8);
      expect(pile(items), pile(items));
      expect(pile(items, shake: 1), isNot(pile(items)));
    });

    for (final n in [0, 1, 2, 3, 8, 14, 20, 40]) {
      test('$n벌: 항아리 안에 들어가고, 새 옷이 맨 앞이다', () {
        final items = wishesOf(n);
        final spots = pile(items);
        expect(spots.length, n);
        if (n == 0) return;
        expect(spots.keys.last.id, 'w${n - 1}');
        for (final s in spots.values) {
          expect(inside.inflate(1).contains(s.center), isTrue);
          expect(
            s.center.dy + s.size.shortestSide / 2 * 0.9,
            lessThan(inside.bottom + 1),
          );
          expect(s.size.longestSide, greaterThan(32));
        }
      });
    }

    test('적을수록 크게 보인다', () {
      double biggest(int n) => pile(
        wishesOf(n),
      ).values.map((s) => s.size.longestSide).reduce((a, b) => a > b ? a : b);
      expect(biggest(1), greaterThan(biggest(3)));
      expect(biggest(3), greaterThan(biggest(14)));
    });

    test('뽑힌 옷은 맨 앞에 온다', () {
      expect(pile(wishesOf(20), front: 'w3').keys.last.id, 'w3');
    });
  });

  group('항아리', () {
    testWidgets('누르면 그 옷이 열리고, 겹친 곳은 위의 옷이 열린다', (tester) async {
      screen(tester, const Size(390, 900));
      final tapped = <String>[];
      await tester.pumpWidget(
        host(jarPage(wishesOf(8), onTap: (i) => tapped.add(i.id))),
      );
      await tester.tap(find.byKey(const ValueKey('wish-w7')));
      expect(tapped, ['w7']);
    });

    testWidgets('빈 항아리는 넣기를 권한다', (tester) async {
      screen(tester, const Size(390, 900));
      var added = 0;
      await tester.pumpWidget(host(jarPage(const [], onAdd: () => added++)));
      expect(find.text('흔들기'), findsNothing);
      await tester.tap(find.text('소원 넣기'));
      expect(added, 1);
    });

    testWidgets('흔들면 한 벌이 뽑히고, 움직임 줄이기에서는 바로 바뀐다', (tester) async {
      screen(tester, const Size(390, 900));
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      await tester.pumpWidget(host(jarPage(wishesOf(5))));
      await tester.tap(find.text('흔들기'));
      await tester.pump();
      expect(find.text('오늘은 이 소원?'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('새 옷은 위에서 떨어져 제자리에 놓인다', (tester) async {
      screen(tester, const Size(390, 900));
      final all = wishesOf(4);
      await tester.pumpWidget(host(jarPage(all.take(3).toList())));
      // 저장한 번호가 먼저 오고, 목록은 조금 뒤에 온다
      await tester.pumpWidget(host(jarPage(all.take(3).toList(), newId: 'w3')));
      await tester.pumpWidget(host(jarPage(all, newId: 'w3')));
      await tester.pump();
      final key = find.byKey(const ValueKey('wish-w3'));
      final start = tester.getCenter(key).dy;
      await tester.pumpAndSettle();
      expect(tester.getCenter(key).dy, greaterThan(start + 100));
    });

    testWidgets('모두 보기: 깔린 옷까지 모두 있고 누르면 열린다', (tester) async {
      screen(tester, const Size(390, 6000));
      final tapped = <String>[];
      final items = wishesOf(20);
      await tester.pumpWidget(
        host(
          jarPage(items, onTap: (i) => tapped.add(i.id)),
          repo: FakeItemRepository(seed: items),
        ),
      );
      await tester.pump();
      await tester.tap(find.text('모두 보기 20'));
      await tester.pumpAndSettle();
      expect(find.text('소원 20개'), findsOneWidget);
      await tester.tap(find.text(items.first.name));
      expect(tapped, ['w0']);
    });

    testWidgets('읽어 줄 이름이 있고 누를 곳은 44px 이상이다', (tester) async {
      final handle = tester.ensureSemantics();
      screen(tester, const Size(390, 900));
      final items = wishesOf(3);
      await tester.pumpWidget(host(jarPage(items)));
      expect(find.bySemanticsLabel('위시 항아리, 옷 3개'), findsOneWidget);
      expect(
        find.bySemanticsLabel('${items[0].category} ${items[0].name}'),
        findsOneWidget,
      );
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

      // 좁은 화면에 40벌이 쌓여도
      screen(tester, const Size(320, 900));
      await tester.pumpWidget(host(jarPage(wishesOf(40))));
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      handle.dispose();
    });
  });

  group('넣는 흐름', () {
    test('링크: 사진 · 이름 · 가격을 찾아 바로 확인으로 간다', () async {
      final vm = model();
      await vm.openLink('[가게] 니트 $shopLink');
      expect(vm.step, WishStep.confirm);
      final item = vm.drafts.single.toItem();
      expect(
        (item.name, item.category, item.price, item.link, item.owned),
        ('울 케이블 니트', '상의', '39,000원', shopLink, false),
      );
      expect(item.image, sticker);
      expect(await vm.saveAll(), isTrue);
      expect(vm.saved.single.id, 'new');
    });

    test('막힌 링크는 챙겨 두고, 올린 캡처에 붙는다', () async {
      final vm = model(
        findLink: (_) async => throw const LinkBlocked((
          link: shopLink,
          image: '',
          title: '와이드 데님 팬츠',
          color: '',
          price: '',
          shop: '가게',
        )),
        pieces: const [Rect.fromLTWH(0, 0, 0.5, 0.5)],
      );
      await vm.openLink(shopLink);
      expect((vm.step, vm.needsShot), (WishStep.start, true));
      expect(vm.problem, contains('캡처'));
      await vm.openPicture(photo);
      await vm.cut();
      final d = vm.drafts.single;
      expect((d.link, d.category), (shopLink, '하의'));
    });

    test('잘못된 글은 무엇이 문제인지 말하고 그 자리에 있는다', () async {
      final vm = model(
        findLink: (_) async => throw const FormatException('링크가 아니에요'),
      );
      await vm.openLink('안녕');
      expect(
        (vm.step, vm.problem, vm.busy),
        (WishStep.start, '링크가 아니에요', null),
      );
    });

    test('늦게 온 링크는 그만둔 뒤에 끼어들지 않는다', () async {
      final late = Completer<LinkProduct>();
      final vm = model(findLink: (_) => late.future);
      final opening = vm.openLink(shopLink);
      vm.cancel();
      late.complete(knit);
      await opening;
      expect((vm.step, vm.found), (WishStep.start, null));
    });

    test('캡처: 여러 칸이면 한 벌씩 스티커가 되고, 종류를 골라야 저장된다', () async {
      final sent = <Item>[];
      final vm = model(
        save: (i) async {
          sent.add(i);
          return i;
        },
      );
      await vm.openPicture(photo);
      expect((vm.frames.length, vm.chosen), (2, 1));
      vm.tapFrame(1);
      await vm.cut();
      expect(vm.drafts.length, 2);
      expect(await vm.saveAll(), isFalse); // 아직 종류를 모른다
      expect(sent, isEmpty);
      for (final d in vm.drafts) {
        vm.edit(d.copyWith(category: '신발', categoryByUser: true));
      }
      expect(await vm.saveAll(), isTrue);
      expect(sent.map((i) => i.name), ['아이보리 신발', '아이보리 신발']);
    });

    test('옷이 칸에 꽉 차 못 오리면 조금 넓게 다시 오린다', () async {
      final areas = <Rect>[];
      final vm = model(
        crop: (_, r) async {
          areas.add(r);
          return '$photo#${areas.length}';
        },
        cutOut: (i) async => i.endsWith('#2') ? sticker : null,
      );
      await vm.openPicture(photo);
      await vm.cut();
      expect(areas[1].width, greaterThan(areas[0].width));
      expect(vm.drafts.single.sticker, sticker);
    });

    test('못 오린 사진은 줄여서 그대로 넣는다', () async {
      final sent = <Item>[];
      final vm = WishViewModel(
        findLink: (_) async => knit,
        findPieces: (_) async => const [],
        crop: (_, _) async => photo,
        cutOut: (_) async => null,
        readColor: (_) async => null,
        shrink: (_) async => 'data:image/png;base64,작은사진',
        save: (i) async {
          sent.add(i);
          return i;
        },
      );
      await vm.openPicture(photo);
      expect(vm.problem, contains('찾지 못했어요'));
      expect(vm.chosen, 1); // 손으로 맞출 칸이 하나 있다
      await vm.cut();
      vm.edit(vm.drafts.single.copyWith(category: '상의'));
      await vm.saveAll();
      expect(sent.single.image, 'data:image/png;base64,작은사진');
    });

    test('하나가 저장되지 않아도 나머지는 들어가고, 다시 하면 그 하나만 보낸다', () async {
      final tries = <String>[];
      final vm = model(
        save: (i) async {
          tries.add(i.name);
          if (i.name == '둘째' && tries.length < 3) throw Exception('끊김');
          return i;
        },
      );
      await vm.openPicture(photo);
      vm.tapFrame(1);
      await vm.cut();
      for (final (n, d) in vm.drafts.indexed) {
        vm.edit(d.copyWith(name: ['첫째', '둘째'][n], category: '상의'));
      }
      expect(await vm.saveAll(), isFalse);
      expect(vm.saved.single.name, '첫째');
      expect(vm.drafts.single.name, '둘째');
      expect(vm.problem, contains('1벌은 넣었고'));
      expect(await vm.saveAll(), isTrue);
      expect(tries, ['첫째', '둘째', '둘째']);
    });

    test('두 번 눌러도 한 번만 저장한다', () async {
      var count = 0;
      final gate = Completer<void>();
      final vm = model(
        save: (i) async {
          count++;
          await gate.future;
          return i;
        },
      );
      await vm.openLink(shopLink);
      final first = vm.saveAll();
      expect(await vm.saveAll(), isFalse);
      gate.complete();
      expect(await first, isTrue);
      expect(count, 1);
    });

    test('칸은 사진 밖으로 나가지 않고 너무 작아지지 않는다', () async {
      final vm = model();
      await vm.openPicture(photo);
      vm.moveFrame(0, const Offset(5, 5));
      expect(vm.frames[0].rect.right, closeTo(1, 1e-9));
      vm.resizeFrame(0, (left: false, top: false), const Offset(-9, -9));
      expect(vm.frames[0].rect.width, closeTo(WishViewModel.minSide, 1e-9));
      vm.useWhole();
      expect((vm.isWhole, vm.chosen), (true, 1));
      vm.useWhole();
      expect((vm.isWhole, vm.chosen), (false, 1));
    });

    test('이름으로 종류 · 두께 · 분위기를 짐작한다', () {
      for (final (name, category) in const [
        ('니트 가디건', '아우터'),
        ('데님 셔츠', '상의'),
        ('와이드 데님 팬츠', '하의'),
        ('셔츠 원피스', '원피스'),
        ('니트 조끼', '상의'),
        ('패딩 조끼', '아우터'),
        ('레더 숄더백', '포인트'),
        ('메리제인 슈즈 구두', '신발'),
        ('Wool Blend Coat', '아우터'),
      ]) {
        expect(guessCategory(name), category, reason: name);
      }
      expect(guessCategory('예쁜 것'), isNull);
      expect((guessWarmth('롱패딩'), guessWarmth('린넨 셔츠')), (3, 1));
      expect(guessWarmth('지퍼 슬리브 점퍼'), 2);
      for (final n in ['정장 자켓', '조거 팬츠', '옥스포드 셔츠', '그래픽 티셔츠']) {
        expect(itemLooks, contains(guessLook(n)));
      }
    });
  });

  group('넣기 화면', () {
    testWidgets('캡처 → 칸 → 확인 → 항아리에 넣기', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      screen(tester, const Size(390, 844));
      final vm = model();
      Object? back;
      await tester.pumpWidget(
        host(
          _Opener(
            WishAddScreen(model: vm, pick: ({required camera}) async => photo),
            (v) => back = v,
          ),
        ),
      );
      await tester.tap(find.text('열기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('스크린샷 올리기'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('오리기'));
      await tester.pumpAndSettle();
      expect(find.text('옷 종류를 골라 주세요'), findsOneWidget);
      await tester.tap(find.widgetWithText(ChoiceChip, '아우터'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('항아리에 넣기'));
      await tester.pumpAndSettle();
      expect((back! as Item).category, '아우터');
      expect(find.text('항아리에 넣었어요.'), findsOneWidget);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('링크를 붙여 넣으면 버튼을 누르지 않아도 찾는다', (tester) async {
      screen(tester, const Size(390, 844));
      final vm = model();
      await tester.pumpWidget(host(WishAddScreen(model: vm)));
      await tester.enterText(find.byKey(const Key('wish-link')), shopLink);
      await tester.pumpAndSettle();
      expect(find.text('이렇게 넣을까요?'), findsOneWidget);
      expect(find.text('39,000원'), findsOneWidget);
    });

    testWidgets('손잡이를 끌면 칸이 커지고, 안을 끌면 옮겨진다', (tester) async {
      screen(tester, const Size(390, 844));
      final vm = model();
      await tester.pumpWidget(host(WishAddScreen(model: vm)));
      await vm.openPicture(photo);
      await tester.pumpAndSettle();
      final before = vm.frames[0].rect;
      await tester.drag(
        find.byKey(const ValueKey((left: false, top: false))),
        const Offset(30, 30),
      );
      await tester.pump();
      final bigger = vm.frames[0].rect;
      expect(bigger.right, greaterThan(before.right));
      expect(bigger.topLeft, before.topLeft);
      await tester.drag(find.bySemanticsLabel('옷 칸 1'), const Offset(20, 0));
      await tester.pump();
      expect(vm.frames[0].rect.left, greaterThan(bigger.left));
      expect(vm.frames[0].rect.width, closeTo(bigger.width, 1e-6));
    });

    testWidgets('저장하는 동안 뒤로 눌러도 화면이 닫히지 않는다', (tester) async {
      screen(tester, const Size(390, 844));
      final gate = Completer<void>();
      final vm = model(
        save: (i) async {
          await gate.future;
          return i;
        },
      );
      Object? back;
      await tester.pumpWidget(
        host(_Opener(WishAddScreen(model: vm), (v) => back = v)),
      );
      await tester.tap(find.text('열기'));
      await tester.pumpAndSettle();
      await vm.openLink(shopLink);
      await tester.pumpAndSettle();
      await tester.tap(find.text('항아리에 넣기'));
      await tester.pump();
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(WishAddScreen), findsOneWidget);
      gate.complete();
      await tester.pumpAndSettle();
      expect(back, isA<Item>());
    });

    testWidgets('고친 뒤 뒤로 가면 먼저 묻는다', (tester) async {
      screen(tester, const Size(390, 844));
      final vm = model();
      await tester.pumpWidget(host(WishAddScreen(model: vm)));
      await vm.openLink(shopLink);
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(Key('wish-name-${vm.drafts.single.id}')),
        '크림 니트',
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('계속 쓰기'));
      await tester.pumpAndSettle();
      expect(vm.drafts.single.name, '크림 니트');
    });

    for (final (w, h, scale) in [(320.0, 640.0, 1.6), (1280.0, 800.0, 1.0)]) {
      testWidgets('폭 ${w.round()} · 글자 $scale배에서도 넘치지 않는다', (tester) async {
        screen(tester, Size(w, h), scale);
        final vm = model(cutOut: (_) async => null);
        await tester.pumpWidget(host(WishAddScreen(model: vm)));
        expect(tester.takeException(), isNull);
        await vm.openPicture(photo);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        vm.tapFrame(1);
        await vm.cut();
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(host(jarPage(wishesOf(20))));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('자세히', () {
    final wish = Item(
      id: 'w1',
      name: '아이보리 니트',
      category: '상의',
      hex: '#F2EEE3',
      image: sticker,
      owned: false,
      link: shopLink,
      price: '39,000원',
    );
    final closet = [
      for (final i in catalogItems.take(40))
        i.copyWith(id: 'o${i.id}', owned: true),
    ];
    final days = <UpcomingDay>[
      (
        title: '오늘 편한 차림',
        look: '캐주얼',
        weather: DayWeather(
          date: testNow,
          code: 0,
          high: 12,
          low: 5,
          rainChance: 0,
        ),
      ),
    ];

    Future<FakeItemRepository> open(
      WidgetTester tester, {
      Item? item,
      Future<bool> Function(String)? openLink,
      HomeTab? tab,
    }) async {
      final i = item ?? wish;
      final repo = FakeItemRepository(seed: [...closet, wish]);
      await tester.pumpWidget(
        host(
          _Opener(
            WishDetailScreen(
              i,
              adviseOn(i, closet, days),
              days,
              openLink: openLink ?? (_) async => true,
            ),
            (_) {},
          ),
          repo: repo,
          tab: tab,
        ),
      );
      await tester.tap(find.text('열기'));
      await tester.pumpAndSettle();
      return repo;
    }

    testWidgets('가격 · 가게 · 의견이 보이고, 못 열면 링크를 복사한다', (tester) async {
      screen(tester, const Size(390, 3000));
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
      await open(tester, openLink: (_) async => false);
      expect(find.text('39,000원'), findsOneWidget);
      expect(find.text('shop.com'), findsOneWidget);
      expect(
        find.text(adviseOn(wish, closet, days).verdict.label),
        findsOneWidget,
      );
      await tester.tap(find.text('상품 페이지 열기'));
      await tester.pump();
      expect(copied, shopLink);
      expect(find.textContaining('링크를 복사했어요'), findsOneWidget);
    });

    testWidgets('샀어요 → 옷장으로, 안 살래요 → 확인하고 지운다', (tester) async {
      screen(tester, const Size(390, 3000));
      var repo = await open(tester);
      await tester.tap(find.text('샀어요'));
      await tester.pumpAndSettle();
      expect(repo.colors.last.owned, isTrue);
      expect(repo.colors.last.link, shopLink);

      await tester.pumpWidget(const SizedBox());
      repo = await open(tester);
      await tester.tap(find.text('안 살래요'));
      await tester.pumpAndSettle();
      expect(repo.colors.any((i) => i.id == 'w1'), isTrue);
      await tester.tap(find.text('지우기'));
      await tester.pumpAndSettle();
      expect(repo.colors.any((i) => i.id == 'w1'), isFalse);
    });

    testWidgets('블록에서 입어 보기: 영감 탭으로 옷을 넘긴다', (tester) async {
      screen(tester, const Size(390, 3000));
      final tab = HomeTab(HomeTab.shop);
      await open(tester, tab: tab);
      await tester.tap(find.text('블록에서 입어 보기'));
      await tester.pumpAndSettle();
      expect((tab.index, tab.takeTryOn()?.id), (HomeTab.inspire, 'w1'));
      expect(find.byType(WishDetailScreen), findsNothing);
    });

    testWidgets('도감의 옷은 항아리에 넣을 수 있고 링크 버튼이 없다', (tester) async {
      screen(tester, const Size(390, 3000));
      final repo = await open(tester, item: catalogItems.first);
      expect(find.text('상품 페이지 열기'), findsNothing);
      expect(find.textContaining('파는 상품이 아니에요'), findsOneWidget);
      await tester.tap(find.text('항아리에 넣기'));
      await tester.pumpAndSettle();
      expect(repo.created.single.owned, isFalse);
    });

    for (final (w, scale) in [(320.0, 1.6), (1280.0, 1.0)]) {
      testWidgets('폭 ${w.round()} · 글자 $scale배에서도 넘치지 않는다', (tester) async {
        final handle = tester.ensureSemantics();
        screen(tester, Size(w, 4000), scale);
        await open(
          tester,
          item: wish.copyWith(
            name: '이름이 아주 길고 긴 네이비 캐시미어 라운드 니트',
            link: 'https://very-long-shop-name.example-store.com/p/1',
          ),
        );
        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });
    }
  });
}
