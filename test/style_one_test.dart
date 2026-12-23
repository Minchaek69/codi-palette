// 옷 하나로 코디 — 추천 규칙 · 이유 문장 · 검색어, ViewModel의 늦은 결과와 두 번 누르기, 화면 흐름
import 'dart:async';

import 'package:codi_palette/viewmodels/diary_view_model.dart';
import 'package:codi_palette/data/diary_repository.dart';
import 'package:codi_palette/data/catalog_items.dart';
import 'package:codi_palette/data/plan_repository.dart';
import 'package:codi_palette/data/profile_repository.dart';
import 'package:codi_palette/data/shop_search.dart';
import 'package:codi_palette/logic/style_one.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/plan.dart';
import 'package:codi_palette/models/weather.dart';
import 'package:codi_palette/screens/item_detail_screen.dart';
import 'package:codi_palette/screens/style_one_screen.dart';
import 'package:codi_palette/viewmodels/item_view_model.dart';
import 'package:codi_palette/viewmodels/plan_view_model.dart';
import 'package:codi_palette/viewmodels/settings_view_model.dart';
import 'package:codi_palette/viewmodels/style_one_view_model.dart';
import 'package:codi_palette/viewmodels/weather_view_model.dart';
import 'package:codi_palette/widgets/app_style.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';
import 'small_closet.dart';

DayWeather _day(double high, double low) =>
    DayWeather(date: testNow, code: 0, high: high, low: low);

Item _item(String name, String category, String hex, {int warmth = 2}) => Item(
  id: name,
  name: name,
  category: category,
  hex: hex,
  warmth: warmth,
  look: '캐주얼',
);

final _shirt = _item('화이트 셔츠', '상의', '#F4F4F1');
final _slacks = _item('네이비 슬랙스', '하의', '#2B3A55');
const _photo = 'data:image/jpeg;base64,AAAA';

List<OneLook> _looks(
  Item one, {
  List<Item> closet = smallCloset,
  DayWeather? weather,
  bool withNew = false,
}) => styleOne(
  one: one,
  closet: closet,
  catalog: catalogItems,
  weather: weather ?? _day(5, -3),
  look: '캐주얼',
  withNew: withNew,
);

String _ids(OneLook l) => l.items.map((i) => i.id).join('+');

/// 저장을 붙잡아 둘 수 있는 서버
class _SlowRepository extends FakeItemRepository {
  _SlowRepository({super.seed});
  Completer<void>? gate;
  bool broken = false;

  @override
  Future<Item> create(Item draft) async {
    await gate?.future;
    if (broken) throw Exception('끊김');
    return super.create(draft);
  }
}

/// 줄이 바뀐 글에는 낱말을 묶는 보이지 않는 글자(U+2060)가 끼어 있어 빼고 찾는다
Finder said(String words) => find.byWidgetPredicate(
  (w) => w is Text && (w.data ?? '').replaceAll('\u2060', '').contains(words),
);

void main() {
  group('코디 고르기', () {
    test('고른 옷은 늘 들어 있고, 같은 조건이면 늘 같은 순서다', () {
      final one = _item('네이비 상의', '상의', '#2B3A55');
      final first = _looks(one);
      expect(first.length, greaterThanOrEqualTo(3));
      for (final l in first) {
        expect(l.items, contains(one));
        expect(l.items.every((i) => i.owned), isTrue);
        expect(l.why.length, lessThanOrEqualTo(2));
      }
      final again = _looks(one, closet: smallCloset.reversed.toList());
      expect(again.map(_ids), first.map(_ids));
      expect(first.map(_ids).toSet(), hasLength(first.length));
    });

    test('더운 날에는 겉옷을 넣지 않는다 (새 옷도)', () {
      for (final withNew in [false, true]) {
        for (final l in _looks(
          _shirt.copyWith(warmth: 1),
          weather: _day(31, 25),
          withNew: withNew,
        )) {
          expect(l.items.map((i) => i.category), isNot(contains('아우터')));
        }
      }
    });

    test('새 옷도: 모든 코디에 없는 옷이 있고 그렇게 표시된다', () {
      final looks = _looks(_slacks, withNew: true);
      expect(looks, isNotEmpty);
      for (final l in looks) {
        final fresh = l.items.where((i) => !i.owned);
        expect(fresh, isNotEmpty);
        expect(fresh.every((i) => i.id.startsWith('catalog-')), isTrue);
      }
    });

    test('이미 가진 도감 옷은 없는 옷으로 다시 권하지 않는다', () {
      final before = _looks(_slacks, closet: const [], withNew: true).first;
      final bought = before.items.firstWhere((i) => !i.owned);
      final after = _looks(
        _slacks,
        closet: [bought.copyWith(id: 'mine', owned: true)],
        withNew: true,
      );
      for (final l in after) {
        expect(
          l.items.where((i) => !i.owned).map((i) => i.image),
          isNot(contains(bought.image)),
        );
      }
    });

    test('더운 날의 머플러 · 면접날의 볼캡은 어긋난다고 말한다', () {
      final scarf = _item('그레이 머플러', '포인트', '#97999E', warmth: 3);
      expect(
        _looks(scarf, weather: _day(31, 25)).first.cautions.first,
        '그레이 머플러는 이 기온엔 더워요',
      );
      final cap = _item('블랙 볼캡', '포인트', '#1C1D1F', warmth: 1);
      // 추운 날이면 운동하러 가도 비니는 덥지 않다
      final beanie = _item('크림 비니', '포인트', '#F2EEE3');
      final gym = styleOne(
        one: beanie,
        closet: smallCloset,
        catalog: catalogItems,
        weather: _day(5, -3),
        look: '운동',
      ).first;
      expect(gym.cautions.join(), isNot(contains('비니')));
      for (final name in ['베이지 볼캡', '네이비 포인트']) {
        final light = _item(name, '포인트', '#C9B79A');
        expect(
          _looks(light, weather: _day(31, 25)).first.cautions.join(),
          isNot(contains(name)),
        );
      }
      final formal = styleOne(
        one: cap,
        closet: smallCloset,
        catalog: catalogItems,
        weather: _day(20, 14),
        look: '포멀',
      ).first;
      expect(formal.cautions, contains("블랙 볼캡은 '포멀' 분위기와 조금 달라요"));
    });

    test('소품 하나로 기본이 깨지면 소품을 뺀다. 직접 고른 소품은 남긴다', () {
      final bag = _item('레드 가방', '포인트', '#B0413E', warmth: 1);
      final shoes = _item('머스터드 로퍼', '신발', '#D3AC4E');
      final closet = [_shirt, _slacks, bag, shoes];
      for (final l in _looks(shoes, closet: closet)) {
        expect(l.items, isNot(contains(bag)));
      }
      for (final l in _looks(bag, closet: closet)) {
        expect(l.items, contains(bag));
      }
    });

    test('빈 옷장이면 도감의 옷으로 한 벌이 다 찬다', () {
      for (final c in itemCategories) {
        final l = _looks(
          _item('그레이 $c', c, '#97999E'),
          closet: const [],
          withNew: true,
        ).first;
        expect(l.missing, isEmpty, reason: c);
      }
    });
  });

  group('쉬운 이유', () {
    test('흰 윗옷에 네이비 바지', () {
      expect(
        plainWhy([_shirt, _slacks], _shirt),
        contains('화이트 셔츠에 네이비 슬랙스, 실패 없는 조합이에요'),
      );
    });

    test('넉넉한 윗옷과 신발 · 바지 색은 사실일 때만 말한다', () {
      final roomy = _item('그레이 오버핏 니트', '상의', '#97999E');
      final shoes = _item('네이비 로퍼', '신발', '#2B3A55');
      expect(plainWhy([roomy, _slacks, shoes], roomy), [
        '위가 넉넉하니 아래는 차분한 색으로',
        '신발과 바지 색을 이어 다리가 길어 보여요',
      ]);
      final white = _item('화이트 스니커즈', '신발', '#F7F7F5');
      expect(
        plainWhy([_shirt, _slacks, white], _shirt).join(),
        isNot(contains('다리가 길어')),
      );
    });

    test('바지인지 모르는 찍은 하의는 바지라고 하지 않는다', () {
      final photo = _item('네이비 하의', '하의', '#2B3A55');
      final shoes = _item('네이비 로퍼', '신발', '#2B3A55');
      expect(
        plainWhy([_shirt, photo, shoes], photo).join(),
        isNot(contains('바지')),
      );
    });

    test('그린 라인 스니커즈는 튀는 소품으로 센다', () {
      final green = _item('그린 라인 스니커즈', '신발', '#E8E6DF');
      final bag = _item('레드 가방', '포인트', '#B0413E');
      expect(basicsOf([_shirt, _slacks, green, bag]).last.kept, isFalse);
      expect(
        plainWhy([_shirt, _slacks, green], _shirt),
        contains('그린 라인 스니커즈가 은은한 포인트예요'),
      );
    });

    test('색이 부딪히면 색을 칭찬하지 않는다', () {
      final red = _item('레드 니트', '상의', '#B0413E');
      final green = _item('그린 팬츠', '하의', '#3C8F48');
      expect(plainWhy([red, green], red), isEmpty);
    });

    test('기본 3가지를 센다', () {
      final basics = basicsOf([
        _item('체크 셔츠', '상의', '#B0413E'),
        _item('줄무늬 팬츠', '하의', '#2B3A55'),
        _item('머스터드 로퍼', '신발', '#D3AC4E'),
        _item('그린 가방', '포인트', '#3C8F48'),
      ]);
      expect(basics.map((b) => b.kept), [false, false, false]);
      expect(basicsOf([_shirt, _slacks]).every((b) => b.kept), isTrue);
    });
  });

  test('검색어에는 색과 옷 종류만 들어가고, 주소는 모두 https다', () {
    const mine = Item(
      id: '7',
      name: '홍길동이 준 네이비 니트',
      category: '상의',
      hex: '#2B3A55',
    );
    expect(searchWordsOf(mine), '네이비 니트');
    expect(
      searchWordsOf(mine.copyWith(name: '생일 선물', category: '포인트')),
      '네이비 패션 소품',
    );
    for (final s in shopLinks('네이비 니트')) {
      final uri = Uri.parse(s.url);
      expect(uri.scheme, 'https');
      expect(uri.queryParameters.values.single, '네이비 니트');
    }
  });

  group('ViewModel', () {
    test('늦게 끝난 앞 사진의 결과는 버린다', () async {
      final cuts = {'a': Completer<String?>(), 'b': Completer<String?>()};
      final photos = ['a', 'b'];
      final vm = StyleOneViewModel(
        cutOut: (p) => cuts[p]!.future,
        readColor: (p) async => p == 'cut-b' ? '#2B3A55' : '#B0413E',
        pick: ({required camera}) async => photos.removeAt(0),
      );
      final first = vm.takePhoto(camera: true);
      await pumpEventQueue();
      expect(vm.working, isTrue);
      vm.back();
      final second = vm.takePhoto(camera: true);
      await pumpEventQueue();
      cuts['b']!.complete('cut-b');
      await second;
      cuts['a']!.complete('cut-a');
      await first;
      expect(vm.draft.image, 'cut-b');
      expect(vm.hex, '#2B3A55');
      expect(vm.canStyle, isFalse); // 종류는 앱이 짐작하지 않는다
      vm.answer(kind: '상의');
      expect(vm.canStyle, isTrue);
    });

    test('오리기도 색 읽기도 실패하면 사진 그대로, 색은 물어본다', () async {
      final vm = StyleOneViewModel(
        cutOut: (_) async => throw Exception(),
        readColor: (_) async => throw Exception(),
        pick: ({required camera}) async => _photo,
      );
      await vm.takePhoto(camera: false);
      expect(vm.cutFailed, isTrue);
      expect(vm.draft.image, _photo);
      vm.answer(kind: '신발');
      expect(vm.canStyle, isFalse);
      vm.answer(hex: '#1C1D1F');
      expect(vm.canStyle, isTrue);
    });

    test('상세에서 고친 옷으로 맞추고, 다른 옷에는 속지 않는다', () {
      final vm = StyleOneViewModel(
        cutOut: (_) async => null,
        readColor: (_) async => null,
        start: _shirt,
      );
      vm.follow(_slacks);
      expect(vm.one, _shirt);
      vm.follow(_shirt.copyWith(name: '블랙 셔츠', hex: '#1C1D1F'));
      expect(vm.one.name, '블랙 셔츠');
      vm.follow(null); // 그사이 지웠다
      expect(vm.one.name, '블랙 셔츠');
    });

    test('사진을 못 가져오면 까닭을 적고, 취소하면 아무 일도 없다', () async {
      var answer = Future<String?>.error(
        PlatformException(code: 'x', message: '카메라를 허용해 주세요.'),
      );
      final vm = StyleOneViewModel(
        cutOut: (_) async => null,
        readColor: (_) async => null,
        pick: ({required camera}) => answer,
      );
      await vm.takePhoto(camera: true);
      expect(vm.problem, '카메라를 허용해 주세요.');
      answer = Future.value();
      await vm.takePhoto(camera: true);
      expect(vm.problem, '');
      expect(vm.step, OneStep.pick);
    });
  });

  group('화면', () {
    late _SlowRepository repo;
    late MemoryPlanRepository plans;
    final opened = <String>[];

    Future<void> open(
      WidgetTester tester, {
      List<Item> closet = smallCloset,
      Item? start,
      List<Plan> today = const [],
      Widget? page,
      Size size = const Size(390, 844),
      double scale = 1,
    }) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      repo = _SlowRepository(seed: closet);
      plans = MemoryPlanRepository(seed: today);
      opened.clear();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) => ItemViewModel(
                repo,
                cutOut: (_) async => null,
                readColor: (_) async => '#2B3A55',
              ),
            ),
            ChangeNotifierProvider(
              create: (_) => DiaryViewModel(MemoryDiaryRepository()),
            ),
            ChangeNotifierProvider(
              create: (_) => PlanViewModel(plans, now: () => testNow),
            ),
            ChangeNotifierProvider(
              create: (_) =>
                  WeatherViewModel(FakeWeatherRepository(), now: () => testNow),
            ),
            ChangeNotifierProvider(
              create: (_) => SettingsViewModel(MemoryProfileRepository()),
            ),
          ],
          child: MaterialApp(
            theme: buildAppTheme(),
            home:
                page ??
                StyleOneScreen(
                  start: start,
                  pick: ({required camera}) async => _photo,
                  openLink: (url) async {
                    opened.add(url);
                    return false;
                  },
                ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tap(WidgetTester tester, Finder f) async {
      await tester.ensureVisible(f);
      await tester.pumpAndSettle();
      await tester.tap(f);
      await tester.pumpAndSettle();
    }

    testWidgets('찍기 → 종류 → 코디 → 옷장에 넣기(두 번 눌러도 한 벌) → 오늘 입기', (tester) async {
      await open(tester);
      await tap(tester, find.text('옷 찍기'));
      expect(said('사진 그대로 쓸게요'), findsOneWidget);
      expect(find.text('종류를 골라 주세요'), findsOneWidget);
      await tap(tester, find.text('상의'));
      await tap(tester, find.text('코디 보기'));
      expect(find.text('이 옷'), findsWidgets);
      expect(find.text('오늘 입기'), findsNothing); // 아직 저장하지 않은 옷이다

      repo.gate = Completer();
      final keep = find.text('옷장에 넣기');
      await tester.ensureVisible(keep);
      await tester.pumpAndSettle();
      await tester.tap(keep);
      await tester.tap(keep);
      await tester.pump();
      expect(find.text('저장하는 중…'), findsOneWidget);
      repo.gate!.complete();
      await tester.pumpAndSettle();
      expect(repo.created.single.name, '네이비 상의');

      await tap(tester, find.text('오늘 입기'));
      final plan = (await plans.fetchAll()).single;
      expect(plan.outfit, contains(repo.created.single.id));
      expect(find.text('오늘 입기로 했어요'), findsOneWidget);
    });

    testWidgets('뒤로 가면 한 단계씩, 답은 그대로. 동작 줄이기도 된다', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await open(tester);
      await tap(tester, find.text('옷 찍기'));
      await tap(tester, find.text('상의'));
      await tap(tester, find.text('코디 보기'));
      await tap(tester, find.textContaining('다른 코디'));
      expect(find.textContaining('다른 코디 2/'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('코디 보기'), findsOneWidget); // 종류를 다시 묻지 않는다
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('옷 찍기'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('오늘 일정에 정한 옷이 있으면 먼저 묻는다', (tester) async {
      await open(
        tester,
        start: smallCloset.first,
        today: [
          Plan(id: 'p', title: '팀 회의', date: dayOf(testNow), outfit: ['4']),
        ],
      );
      await tap(tester, find.text('오늘 입기'));
      expect(said('정해 둔 옷을 이 코디로 바꿔요'), findsOneWidget);
      await tap(tester, find.text('팀 회의'));
      final saved = (await plans.fetchAll()).single;
      expect(saved.id, 'p');
      expect(saved.outfit, contains(smallCloset.first.id));
    });

    testWidgets('빈 옷장: 도감으로 맞추고 항아리에 넣는다. 실패하면 말한다', (tester) async {
      await open(tester, closet: [_slacks], start: _slacks);
      // 이 옷은 있으니 비었다고 하지 않는다
      expect(said('이 옷뿐이라 아직 없는 옷으로 맞췄어요'), findsOneWidget);
      expect(find.text('없는 옷'), findsWidgets);
      expect(find.text('오늘 입기'), findsNothing);
      repo.broken = true;
      await tap(tester, find.textContaining('항아리에 넣기'));
      expect(find.textContaining('다 넣지 못했어요'), findsOneWidget);
      repo.broken = false;
      await tap(tester, find.textContaining('항아리에 넣기'));
      expect(repo.created, isNotEmpty);
      expect(repo.created.every((i) => !i.owned), isTrue);
      expect(find.text('항아리에 넣었어요'), findsOneWidget);
    });

    testWidgets('쇼핑몰을 열지 못하면 주소를 복사하고 말한다', (tester) async {
      final copied = <Object?>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') copied.add(call.arguments);
          return null;
        },
      );
      await open(tester, start: _slacks);
      await tap(tester, find.text('비슷한 옷 찾기'));
      expect(find.text('네이비 슬랙스'), findsWidgets);
      await tap(tester, find.text('29CM에서 보기'));
      expect(opened.single, startsWith('https://www.29cm.co.kr/'));
      expect(copied, [
        {'text': opened.single},
      ]);
      expect(said('주소를 복사했어요'), findsOneWidget);
    });

    testWidgets('상세 화면의 단추로 바로 결과가 열린다', (tester) async {
      await open(tester, page: ItemDetailScreen(card: smallCloset.first));
      await tap(tester, find.text('이 옷으로 코디'));
      expect(find.byType(StyleOneScreen), findsOneWidget);
      expect(find.text('이렇게 입어요'), findsOneWidget);
    });

    for (final scale in [1.3, 1.6]) {
      testWidgets('360×640, 글자 $scale배에서 넘치지 않는다', (tester) async {
        await open(
          tester,
          start: smallCloset.first,
          size: const Size(360, 640),
          scale: scale,
        );
        await tap(tester, find.text('새 옷도'));
        await tap(tester, find.text('코디 기본 3가지'));
        expect(said('색은 세 가지까지'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
