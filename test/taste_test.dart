// 내 스타일 테스트 — 규칙 · 힘의 순서(날씨 > 일정 > 내 스타일) · 저장 · 첫 안내 · 화면
import 'package:codi_palette/data/catalog_items.dart';
import 'package:codi_palette/data/memory_item_repository.dart';
import 'package:codi_palette/data/profile_repository.dart';
import 'package:codi_palette/logic/outfit.dart';
import 'package:codi_palette/logic/taste.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/my_style.dart';
import 'package:codi_palette/models/plan.dart';
import 'package:codi_palette/models/weather.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:codi_palette/screens/my_style_screen.dart';
import 'package:codi_palette/viewmodels/settings_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

DayWeather sky(double high, {int code = 0}) => DayWeather(
  date: testNow,
  code: code,
  high: high,
  low: high - 8,
  rainChance: code == 0 ? 0 : 90,
);

OutfitRequest ask(
  double high, {
  String look = '캐주얼',
  MyStyle taste = const MyStyle(),
  bool free = false,
  List<Item> closet = demoItems,
}) => OutfitRequest(
  closet: closet,
  weather: sky(high),
  look: look,
  taste: taste,
  free: free,
);

String ids(Outfit o) => o.items.map((i) => i.id).join('+');

const shirt = Item(
  id: 'a',
  name: '화이트 셔츠',
  category: '상의',
  hex: '#FFFFFF',
  look: '단정',
);

/// 읽기는 되지만 저장은 늘 실패하는 서버
class _BrokenProfile extends MemoryProfileRepository {
  @override
  Future<void> save(Map<String, Object?> changes) async =>
      throw Exception('가짜 서버 오류');
}

/// 줄바꿈을 막으려고 넣은 보이지 않는 글자(U+2060)를 빼고 찾는다
Finder said(String text) => find.byWidgetPredicate(
  (w) => w is Text && (w.data ?? '').replaceAll('\u2060', '').contains(text),
);

void main() {
  group('규칙', () {
    test('스타일마다 보여 주는 도감 옷 세 벌이 모두 그 스타일의 규칙에 맞는다', () {
      expect(styleSamples.keys, styleNames);
      for (final MapEntry(key: style, value: list) in styleSamples.entries) {
        expect(list, hasLength(3));
        for (final id in list) {
          final item = catalogItems.firstWhere((i) => i.id == 'catalog-$id');
          expect(styleFit(style, item), 1, reason: '$style ${item.name}');
        }
      }
    });

    test('맞는 옷은 6~10점 더하고, 어긋난 옷은 조금만 뺀다', () {
      const hoodie = Item(
        id: 'b',
        name: '그레이 후드티',
        category: '상의',
        look: '캐주얼',
      );
      const classic = MyStyle(looks: ['클래식']);
      expect(tasteScore(shirt, classic), inInclusiveRange(6, 10));
      expect(tasteScore(hoodie, classic), inInclusiveRange(-2, -0.1));
      // 하나라도 좋아하는 스타일에 맞으면 빼지 않는다
      expect(
        tasteScore(hoodie, const MyStyle(looks: ['클래식', '스트리트'])),
        greaterThan(6),
      );
    });

    test('나이대는 아주 조금만 — 스타일을 이기지 못하고, 빼는 옷도 없다', () {
      for (final age in ageGroups) {
        final moved = {
          for (final i in demoItems) tasteScore(i, MyStyle(age: age)),
        };
        expect(moved.length, 2, reason: '$age: 실제로 순서가 달라진다');
        expect(moved.every((s) => s >= 0 && s <= 0.5), isTrue);
      }
    });

    test('나이대가 점수가 같은 두 옷의 순서를 정한다', () {
      Item tee(String id, String look) =>
          Item(id: id, name: '상의 $id', category: '상의', look: look, warmth: 1);
      const pants = Item(id: 'p', name: '바지', category: '하의', warmth: 1);
      final closet = [
        tee('1', '캐주얼').copyWith(name: '티셔츠'),
        tee('2', '캐주얼').copyWith(name: '린넨 티셔츠'),
        pants,
      ];
      String first(String age) => ids(
        recommendOutfits(
          ask(
            25,
            closet: closet,
            taste: MyStyle(age: age),
          ),
        ).first,
      );
      expect(first(''), contains('1'));
      expect(first('40대 이상'), contains('2'));
    });

    test('많이 걷는 곳을 다니면 굽 높은 신발보다 편한 신발이 먼저다', () {
      const s = MyStyle(places: ['야외']);
      const heel = Item(id: 'h', name: '블랙 펌프스 힐', category: '신발');
      const flat = Item(id: 's', name: '화이트 스니커즈', category: '신발');
      expect(tasteScore(flat, s), greaterThan(tasteScore(heel, s) + 5));
      expect(tasteScore(heel, const MyStyle(places: ['카페'])), 0);
    });

    test('일정이 없는 날의 분위기: 평일과 주말이 다르다', () {
      final wed = DateTime(2026, 12, 23), sat = DateTime(2026, 12, 26);
      String look(List<String> places, DateTime d) =>
          freeDayLook(MyStyle(places: places), d).look;
      expect(look([], wed), '캐주얼');
      expect(look(['회사', '카페'], wed), '단정');
      expect(look(['회사', '카페'], sat), '캐주얼');
      expect(look(['학교', '모임'], wed), '캐주얼');
      expect(look(['학교', '모임'], sat), '단정');
      expect(look(['운동하는 곳'], sat), '운동');
      expect(look(['운동하는 곳', '집 근처'], sat), '캐주얼');
    });
  });

  group('추천', () {
    test('비어 있으면 모든 추천이 예전과 똑같다', () {
      // 내 스타일을 넣기 전의 계산으로 얻은 첫 코디를 그대로 적어 두었다 (옷차림 규칙을 더하며 17° 캐주얼만 바뀜)
      const before = {
        (5, '캐주얼'): '37+5+27+24+6',
        (5, '단정'): '1+5+53+16+42',
        (5, '포멀'): '1+32+7+47',
        (5, '운동'): '37+35+31+40',
        (17, '캐주얼'): '10+20+27+36',
        (17, '단정'): '34+14+52+4',
        (17, '포멀'): '22+32+7+47',
        (17, '운동'): '45+35+31+40',
        (30, '캐주얼'): '29+39+28',
        (30, '단정'): '9+4',
        (30, '포멀'): '9+47',
        (30, '운동'): '35+43+40',
      };
      for (final MapEntry(key: (high, look), value: want) in before.entries) {
        for (final free in [false, true]) {
          final o = recommendOutfits(
            ask(high.toDouble(), look: look, free: free),
          ).first;
          expect(ids(o), want, reason: '$high $look');
          expect(o.reasons.join(), isNot(contains('좋아하는')));
        }
      }
      for (final i in catalogItems) {
        expect(tasteScore(i, const MyStyle()), 0);
      }
    });

    test('고른 스타일의 옷이 더 많이 들어간다', () {
      for (final style in styleNames) {
        int n(Outfit o) => o.items.where((i) => styleFit(style, i) == 1).length;
        final with_ = recommendOutfits(
          ask(5, free: true, taste: MyStyle(looks: [style])),
        );
        final without = recommendOutfits(ask(5));
        expect(
          n(with_.first),
          greaterThanOrEqualTo(n(without.first)),
          reason: style,
        );
        expect(n(with_.first), greaterThan(0), reason: style);
      }
      expect(
        ids(
          recommendOutfits(
            ask(5, free: true, taste: const MyStyle(looks: ['미니멀'])),
          ).first,
        ),
        isNot(ids(recommendOutfits(ask(5)).first)),
      );
    });

    test('날씨와 일정의 분위기를 이기지 못한다', () {
      for (final high in [-2.0, 5.0, 12.0, 17.0, 22.0, 30.0]) {
        for (final look in itemLooks) {
          final base = recommendOutfits(ask(high, look: look)).first;
          for (final style in styleNames) {
            final o = recommendOutfits(
              ask(
                high,
                look: look,
                taste: MyStyle(looks: [style], age: '20대', places: placeNames),
              ),
            ).first;
            expect(o.off, base.off, reason: '$high $look $style');
            final free = recommendOutfits(
              ask(high, free: true, taste: MyStyle(looks: [style])),
            ).first;
            expect(free.off, recommendOutfits(ask(high)).first.off);
          }
        }
      }
      // 한 벌씩 견줘도, 분위기 한 단계(9점)를 뒤집지 못한다
      for (final i in catalogItems) {
        for (final style in styleNames) {
          final s = tasteScore(i, MyStyle(looks: [style], age: '30대'));
          expect(s, inInclusiveRange(-1.8, 7));
        }
      }
    });

    test('이유는 사실일 때만 말한다', () {
      const minimal = MyStyle(looks: ['미니멀']);
      final o = recommendOutfits(ask(5, free: true, taste: minimal)).first;
      expect(styleOf(o.items, minimal), '미니멀');
      expect(o.reasons, contains('좋아하는 미니멀한 옷으로 골랐어요'));
      const sweet = MyStyle(looks: ['러블리']);
      expect(tasteReason(const [shirt], sweet), isNull);
      expect(tasteReason(const [shirt], const MyStyle()), isNull);
      expect(
        tasteReason(const [shirt], const MyStyle(looks: ['클래식'])),
        '좋아하는 클래식한 셔츠를 넣었어요',
      );
    });
  });

  test('추운 날엔 좋아하는 가방이나 볼캡이 비니 · 머플러 자리를 빼앗지 않는다', () {
    for (final style in styleNames) {
      for (final high in [-4.0, 5.0]) {
        final o = recommendOutfits(
          ask(high, free: true, taste: MyStyle(looks: [style])),
        ).first;
        final point = o.items.where((i) => i.category == '포인트').firstOrNull;
        expect(point?.warmth, 3, reason: '$style $high ${point?.name}');
      }
    }
  });

  test('더운 날 러블리를 고르면 퍼프 원피스가 먼저다. 일정이 있는 날은 그대로', () {
    const sweet = MyStyle(looks: ['러블리']);
    final free = recommendOutfits(ask(30, free: true, taste: sweet)).first;
    expect(free.items.first.name, '블랙 퍼프 원피스');
    expect(free.off, 0);
    expect(tasteReason(free.items, sweet), '좋아하는 러블리한 원피스를 넣었어요');
    final planned = recommendOutfits(ask(30, look: '포멀', taste: sweet)).first;
    expect(ids(planned), ids(recommendOutfits(ask(30, look: '포멀')).first));
  });

  test('이름으로 알아보는 스타일: 항공점퍼 · 플리스 · 양털 부츠 · 러너', () {
    Item named(String n, String c) =>
        Item(id: n, name: n, category: c, look: '캐주얼');
    expect(styleFit('스트리트', named('베이지 항공점퍼 자켓', '아우터')), 1);
    expect(styleFit('캐주얼', named('화이트 플리스 자켓', '아우터')), 1);
    expect(styleFit('캐주얼', named('카멜 양털 미니부츠', '신발')), 1);
    expect(
      styleFit('러블리', named('누드핑크 러너', '신발').copyWith(hex: '#E8B8B0')),
      isNot(1),
    );
    // '자켓' · '팬츠'만으로는 어떤 옷인지 몰라 앞말까지 말한다
    expect(
      tasteReason([named('카키 카고 조거 팬츠', '하의')], const MyStyle(looks: ['스트리트'])),
      '좋아하는 스트리트 느낌의 조거 팬츠를 넣었어요',
    );
  });

  group('저장', () {
    test('저장했다가 다시 읽는다. 틀린 형식은 버린다', () async {
      final repo = MemoryProfileRepository();
      final vm = SettingsViewModel(repo);
      await vm.restoreIfNeeded();
      expect(vm.inviteStyle, isTrue);
      const mine = MyStyle(looks: ['빈티지'], age: '20대', places: ['학교']);
      expect(await vm.setMyStyle(mine), isTrue);
      expect(vm.inviteStyle, isFalse);
      final again = SettingsViewModel(repo);
      await again.restoreIfNeeded();
      expect(again.myStyle, mine);

      for (final Object? bad in [
        null,
        3,
        'x',
        [1],
        {'looks': 'x', 'age': 7, 'places': 1},
      ]) {
        expect(MyStyle.fromJson(bad).isEmpty, isTrue);
      }
      final odd = MyStyle.fromJson({
        'looks': ['미니멀', '없는 것', 4, '미니멀', '캐주얼', '클래식', '빈티지'],
        'age': '99대',
      });
      expect(odd.looks, ['미니멀', '캐주얼', '클래식']);
      expect(odd.age, '');
    });

    test('안내를 닫으면 다시 켜도 묻지 않는다', () async {
      final repo = MemoryProfileRepository();
      final vm = SettingsViewModel(repo);
      await vm.restoreIfNeeded();
      await vm.dismissStyleInvite();
      final again = SettingsViewModel(repo);
      await again.restoreIfNeeded();
      expect(again.inviteStyle, isFalse);
    });
  });

  group('화면', () {
    void phone(WidgetTester t, {double w = 390, double h = 844}) {
      t.view.physicalSize = Size(w, h);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
    }

    Future<void> tapText(WidgetTester t, String text) async {
      await t.ensureVisible(find.text(text));
      await t.pumpAndSettle();
      await t.tap(find.text(text));
      await t.pumpAndSettle();
    }

    testWidgets('오늘의 안내 → 고르기 → 추천과 이름표가 바로 따라온다', (t) async {
      phone(t);
      final profile = MemoryProfileRepository();
      await t.pumpWidget(
        testApp(
          items: MemoryItemRepository(),
          profile: profile,
          tab: HomeTab.today,
        ),
      );
      await t.pumpAndSettle();
      await tapText(t, '내 스타일 알려 주기');
      expect(find.byType(MyStyleScreen), findsOneWidget);
      for (final s in ['미니멀', '빈티지', '클래식', '스트리트']) {
        await tapText(t, s);
      }
      expect(said('세 가지까지예요'), findsOneWidget); // 넷째는 막는다
      await tapText(t, '20대');
      await tapText(t, '회사');
      await t.tap(find.text('이대로 추천받기'));
      await t.pumpAndSettle();
      expect(find.byType(MyStyleScreen), findsNothing);
      expect(find.text('내 스타일 알려 주기'), findsNothing);
      expect(find.textContaining('내 스타일 · '), findsOneWidget);
      expect(MyStyle.fromJson(profile.data['myStyle']).looks, [
        '미니멀',
        '빈티지',
        '클래식',
      ]);
    });

    testWidgets('안내는 닫을 수 있고, 건너뛰어도 다시 나오지 않는다', (t) async {
      phone(t);
      await t.pumpWidget(
        testApp(items: MemoryItemRepository(), tab: HomeTab.today),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('내 스타일 알려 주기'));
      await t.pumpAndSettle();
      await t.tap(find.text('건너뛰기'));
      await t.pumpAndSettle();
      expect(find.text('내 스타일 알려 주기'), findsNothing);
    });

    testWidgets('일정이 있는 날은 일정의 분위기와 이름표를 지킨다', (t) async {
      phone(t);
      final profile = MemoryProfileRepository()
        ..data['myStyle'] = const MyStyle(
          looks: ['스트리트'],
          places: ['운동하는 곳'],
        ).toJson();
      await t.pumpWidget(
        testApp(
          items: MemoryItemRepository(),
          profile: profile,
          plans: [
            Plan(id: '1', title: '기말 발표', date: dayOf(testNow), type: '발표·면접'),
          ],
          tab: HomeTab.today,
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('기말 발표'), findsOneWidget);
      expect(find.textContaining('내 스타일 · '), findsNothing);
    });

    Future<void> openToday(
      WidgetTester t, {
      required ProfileRepository profile,
      List<Item>? closet,
      List<Plan> plans = const [],
      double high = 5,
    }) async {
      phone(t);
      await t.pumpWidget(
        testApp(
          items: closet == null
              ? MemoryItemRepository()
              : FakeItemRepository(seed: closet),
          profile: profile,
          plans: plans,
          weather: FakeWeatherRepository(high: high, low: high - 7),
          tab: HomeTab.today,
        ),
      );
      await t.pumpAndSettle();
    }

    testWidgets('고른 스타일의 옷이 코디에 없으면 왜 없는지 말한다', (t) async {
      await openToday(
        t,
        profile: MemoryProfileRepository()
          ..data['myStyle'] = const MyStyle(looks: ['러블리']).toJson(),
        closet: [
          for (final i in demoItems)
            if (styleFit('러블리', i) != 1) i,
        ],
      );
      expect(said('이날 입을 만한 러블리한 옷이 옷장에 없어요'), findsOneWidget);
      expect(said('좋아하는 러블리한'), findsNothing);
    });

    testWidgets('저장에 실패해도 고른 스타일로 추천하고, 실패를 알린다', (t) async {
      await openToday(t, profile: _BrokenProfile());
      await tapText(t, '내 스타일 알려 주기');
      await tapText(t, '미니멀');
      expect(find.text('건너뛰기'), findsNothing); // 고른 뒤에는 건너뛸 것이 없다
      // 두 번 눌러도 한 번 닫히고 끝난다
      await t.tap(find.text('이대로 추천받기'));
      await t.tap(find.text('이대로 추천받기'), warnIfMissed: false);
      await t.pumpAndSettle();
      expect(find.byType(MyStyleScreen), findsNothing);
      expect(find.text('내 스타일 · 미니멀'), findsOneWidget);
      expect(find.textContaining('서버에 저장하지 못했어요'), findsOneWidget);
    });

    testWidgets('고르다가 뒤로 가면 아무것도 바뀌지 않는다', (t) async {
      final profile = MemoryProfileRepository();
      await openToday(t, profile: profile);
      await tapText(t, '내 스타일 알려 주기');
      await tapText(t, '미니멀');
      await t.pageBack();
      await t.pumpAndSettle();
      expect(profile.data, isEmpty);
      expect(find.text('내 스타일 알려 주기'), findsOneWidget);
    });

    testWidgets('오늘 옷을 고정해 두었으면 왜 그대로인지 알려 준다', (t) async {
      await openToday(
        t,
        profile: MemoryProfileRepository()
          ..data['myStyle'] = const MyStyle(looks: ['미니멀']).toJson(),
        plans: [
          Plan(
            id: '1',
            title: '일상',
            date: dayOf(testNow),
            outfit: [demoItems.first.id],
          ),
        ],
      );
      final nav = t.state<NavigatorState>(find.byType(Navigator).first);
      nav.push(MaterialPageRoute<void>(builder: (_) => const MyStyleScreen()));
      await t.pumpAndSettle();
      await tapText(t, '캐주얼');
      await t.tap(find.text('이대로 추천받기'));
      await t.pumpAndSettle();
      expect(find.textContaining('고정한 옷이 있어 그대로예요'), findsOneWidget);
    });

    testWidgets('빈 옷장이어도 스타일을 고를 수 있다', (t) async {
      await openToday(
        t,
        closet: const [],
        profile: MemoryProfileRepository()
          ..data['myStyle'] = const MyStyle(looks: ['빈티지']).toJson(),
      );
      expect(find.text('옷장이 비어 있어요'), findsOneWidget);
      expect(t.takeException(), isNull);
    });

    for (final scale in [1.3, 1.6]) {
      testWidgets('360×640 · 글자 $scale배에서 넘치지 않는다', (t) async {
        phone(t, w: 360, h: 640);
        t.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(t.platformDispatcher.clearTextScaleFactorTestValue);
        await t.pumpWidget(
          testApp(items: MemoryItemRepository(), tab: HomeTab.today),
        );
        await t.pumpAndSettle();
        await tapText(t, '내 스타일 알려 주기');
        await t.drag(
          find.byType(SingleChildScrollView).last,
          const Offset(0, -2000),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }
  });
}
