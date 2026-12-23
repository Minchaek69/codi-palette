// 오늘 화면 테스트 — 날씨 · 일정에 따라 추천이 달라지고, 고른 코디가 일정에 저장되는지 본다.
import 'dart:async';
import 'small_closet.dart';

import 'package:codi_palette/data/catalog.dart';
import 'package:codi_palette/data/plan_repository.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/plan.dart';
import 'package:codi_palette/models/weather.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:codi_palette/screens/item_detail_screen.dart';
import 'package:codi_palette/screens/today_screen.dart';
import 'package:codi_palette/viewmodels/settings_view_model.dart';
import 'package:codi_palette/widgets/app_style.dart';
import 'package:codi_palette/widgets/collage.dart';
import 'package:codi_palette/widgets/garment.dart';
import 'package:codi_palette/widgets/outfit_card.dart';
import 'package:codi_palette/widgets/sticker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

final _today = dayOf(testNow);

Plan _plan(
  String id,
  String title, {
  String type = '일상',
  String time = '',
  String city = '',
  List<String> outfit = const [],
}) => Plan(
  id: id,
  title: title,
  date: _today,
  type: type,
  time: time,
  city: city,
  outfit: outfit,
);

/// 저장이 늘 실패하는 일정 서버
class _ReadOnlyPlans extends MemoryPlanRepository {
  _ReadOnlyPlans(List<Plan> plans) : super(seed: plans);

  @override
  Future<Plan> update(Plan plan) async => throw Exception('가짜 저장 오류');
}

/// 처음 한 번만 읽기에 실패하는 일정 서버
class _FlakyPlans extends MemoryPlanRepository {
  _FlakyPlans() : super(seed: const []);
  bool _failed = false;

  @override
  Future<List<Plan>> fetchAll() {
    if (_failed) return super.fetchAll();
    _failed = true;
    return Future.error(Exception('가짜 일정 오류'));
  }
}

/// 풀어 줄 때까지 답하지 않는 날씨 서버
class _SlowWeather extends FakeWeatherRepository {
  _SlowWeather({super.high, super.low});
  final gate = Completer<void>();

  @override
  Future<List<DayWeather>> fetch(City city) async {
    await gate.future;
    return super.fetch(city);
  }
}

void main() {
  Future<void> open(
    WidgetTester tester, {
    List<Item> items = smallCloset,
    List<Plan> plans = const [],
    PlanRepository? repository,
    FakeWeatherRepository? weather,
    Size size = const Size(400, 2600), // 스크롤 없이 한 화면에 다 보이게
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      testApp(
        items: FakeItemRepository(seed: items),
        plans: plans,
        planRepository: repository,
        weather: weather,
        tab: HomeTab.today,
      ),
    );
    await tester.pumpAndSettle();
  }

  Iterable<OutfitCard> cards(WidgetTester tester) =>
      tester.widgetList<OutfitCard>(find.byType(OutfitCard));
  Set<String> kinds(WidgetTester tester) => {
    for (final i in cards(tester).first.outfit.items) i.category,
  };

  Future<void> tap(WidgetTester tester, String label) async {
    await tester.tap(find.text(label).first);
    await tester.pumpAndSettle();
  }

  Future<void> next(WidgetTester tester) async {
    await tester.tap(find.byTooltip('다른 추천').first);
    await tester.pumpAndSettle();
  }

  Color? paper(WidgetTester tester) => tester
      .widget<Scaffold>(
        find.descendant(
          of: find.byType(TodayScreen),
          matching: find.byType(Scaffold),
        ),
      )
      .backgroundColor;

  testWidgets('추운 날에는 아우터를, 더운 날에는 아우터 없이 추천한다', (tester) async {
    await open(tester);
    expect(kinds(tester), contains('아우터'));
    expect(find.text('5° / -3°'), findsOneWidget);
    expect(find.text('날씨: Open-Meteo.com'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await open(tester, weather: FakeWeatherRepository(high: 31, low: 24));
    expect(kinds(tester), isNot(contains('아우터')));
  });

  testWidgets('오늘은 이걸로 고정: 일정에 저장되고 고정한 코디로 보인다', (tester) async {
    final repo = MemoryPlanRepository(
      seed: [_plan('1', '기말 발표', type: '발표·면접', time: '14:00')],
    );
    await open(tester, repository: repo);
    expect(find.text('14:00 기말 발표'), findsOneWidget); // 옷에 붙인 이름표
    expect(find.textContaining('발표·면접 · 추천 코디 1 /'), findsOneWidget);

    await next(tester);
    expect(find.textContaining('추천 코디 2 /'), findsOneWidget);
    final ids = [for (final i in cards(tester).first.outfit.items) i.id];
    await tap(tester, '오늘은 이걸로 고정');

    expect(find.text('고정했어요'), findsOneWidget);
    expect((await repo.fetchAll()).single.outfit, ids);

    // 고정한 동안에는 섞지 못하고, 풀면 일정은 남고 정한 옷만 비워진다
    expect(find.byTooltip('다른 추천'), findsNothing);
    expect(find.text('오늘은 이걸로 고정'), findsNothing);
    await tap(tester, '고정 풀기');
    expect(find.text('고정했어요'), findsNothing);
    expect(find.text('오늘은 이걸로 고정'), findsOneWidget);
    final kept = (await repo.fetchAll()).single;
    expect((kept.title, kept.time), ('기말 발표', '14:00'));
    expect(kept.outfit, isEmpty);
  });

  testWidgets('일정이 없는 날에 고르면 일상 일정이 하나 생긴다', (tester) async {
    final repo = MemoryPlanRepository(seed: const []);
    await open(tester, repository: repo);
    final tomorrow = _today.add(const Duration(days: 1));
    await tester.tap(find.byKey(ValueKey('day-${dayKey(tomorrow)}')));
    await tester.pumpAndSettle();
    await tap(tester, '이날은 이걸로 고정');

    final saved = (await repo.fetchAll()).single;
    expect(saved.title, '일상');
    expect(saved.date, tomorrow);
    expect(saved.outfit, isNotEmpty);
    expect(find.text('고정했어요'), findsOneWidget);
  });

  testWidgets('저장에 실패하면 알리고 다시 누를 수 있다', (tester) async {
    await open(tester, repository: _ReadOnlyPlans([_plan('1', '약속')]));
    await tap(tester, '오늘은 이걸로 고정');

    expect(find.textContaining('코디를 저장하지 못했어요'), findsOneWidget);
    expect(find.text('고정했어요'), findsNothing);
    expect(find.text('오늘은 이걸로 고정'), findsOneWidget);
  });

  testWidgets('같은 날 일정이 둘이면 따로 추천하고, 정한 옷을 그대로 쓸 수 있다', (tester) async {
    final repo = MemoryPlanRepository(
      seed: [
        _plan('1', '수업', type: '학교·출근', time: '10:00'),
        _plan('2', '저녁 약속', type: '데이트', time: '18:00'),
      ],
    );
    await open(tester, repository: repo);
    expect(cards(tester), hasLength(2));

    await tap(tester, '오늘은 이걸로 고정');
    expect(find.textContaining("같은 날 '수업' 일정에"), findsOneWidget);
    await tap(tester, '같은 옷 그대로 입기');

    final saved = await repo.fetchAll();
    expect(saved.last.outfit, saved.first.outfit);
    expect(find.text('고정했어요'), findsNWidgets(2));
  });

  testWidgets('다른 도시 일정은 그 도시의 날씨로 고른다', (tester) async {
    final weather = FakeWeatherRepository();
    await open(
      tester,
      plans: [_plan('1', '여행', city: '부산')],
      weather: weather,
    );
    expect(weather.asked, containsAll(['서울', '부산']));
    expect(find.textContaining('부산 5° / -3°'), findsOneWidget);
  });

  testWidgets('지운 옷이 든 코디는 보여 주지 않고 다시 추천한다', (tester) async {
    await open(
      tester,
      plans: [
        _plan('1', '약속', outfit: ['1', '없는 옷']),
      ],
    );
    expect(find.textContaining('사라진 옷이 있어'), findsOneWidget);
    expect(find.text('오늘은 이걸로 고정'), findsOneWidget);
  });

  testWidgets('날씨 실패: 평년 기온이라고 밝히고, 다시 시도하면 예보로 바뀐다', (tester) async {
    final weather = FakeWeatherRepository(fail: true);
    await open(tester, weather: weather);
    expect(find.textContaining('평년 기온으로 대신했어요'), findsOneWidget);
    expect(find.text('예보 없음 · 서울 평년 기온'), findsOneWidget);
    expect(find.text('날씨: Open-Meteo.com'), findsNothing);
    expect(cards(tester), hasLength(1));

    weather.fail = false;
    await tap(tester, '날씨 다시 불러오기');
    expect(find.text('5° / -3°'), findsOneWidget);
    expect(find.textContaining('평년 기온'), findsNothing);
  });

  testWidgets('날씨를 기다리는 동안에는 추천을 보여 주지 않는다', (tester) async {
    tester.view
      ..physicalSize = const Size(400, 2600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final weather = _SlowWeather(high: 25, low: 18);
    await tester.pumpWidget(
      testApp(
        items: FakeItemRepository(seed: smallCloset),
        weather: weather,
        tab: HomeTab.today,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('날씨를 확인하는 중…'), findsWidgets);
    // 아직 모르는 날씨를 바탕색이나 제목으로 말하지 않는다
    expect(paper(tester), Paper.mist);
    expect(find.text('오늘은\n뭐 입지?'), findsOneWidget);
    expect(find.byType(OutfitCard), findsNothing);

    weather.gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(OutfitCard), findsOneWidget);
    expect(paper(tester), Paper.warm);
    expect(find.textContaining('오늘 낮 25도,'), findsOneWidget);
  });

  testWidgets('일정을 못 읽으면 오류를 보이고, 다시 시도하면 추천이 나온다', (tester) async {
    await open(tester, repository: _FlakyPlans());
    expect(find.text('지금은 못 불러왔어요'), findsOneWidget);
    await tap(tester, '다시 시도');
    expect(find.byType(OutfitCard), findsOneWidget);
  });

  testWidgets('빈 옷장: 옷을 담으라고 안내하고 옷장 탭으로 보낸다', (tester) async {
    await open(tester, items: const []);
    expect(find.text('옷장이 비어 있어요'), findsOneWidget);
    await tap(tester, '옷장으로 가기');
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      HomeTab.closet,
    );
  });

  testWidgets('옷을 누르면 바꿀 옷과 상세가, 도시를 고르면 그 도시의 날씨가 열린다', (tester) async {
    final weather = FakeWeatherRepository();
    await open(tester, weather: weather);
    await tap(tester, '서울');
    await tap(tester, '제주');
    expect(find.text('제주'), findsOneWidget);
    expect(weather.asked, contains('제주'));

    final item = cards(tester).first.outfit.items.first;
    await tester.tap(find.bySemanticsLabel('${item.category} ${item.name}'));
    await tester.pumpAndSettle();
    expect(find.text('${item.category} 바꾸기'), findsOneWidget);
    await tap(tester, '지금 옷 자세히 보기');
    expect(find.byType(ItemDetailScreen), findsOneWidget);
  });

  testWidgets('제목은 지금 보이는 옷을 말하고, 다른 추천을 누르면 따라 바뀐다', (tester) async {
    await open(tester, weather: FakeWeatherRepository(high: 24, low: 18));
    final seen = <String>{};
    for (var i = 0; i < 3; i++) {
      final lead = leadItem(cards(tester).first.outfit.items)!;
      final title = '오늘 낮 24도,\n${lead.name.split(' ').last} 입는 날';
      expect(find.text(title), findsOneWidget);
      seen.add(lead.id);
      await next(tester);
    }
    expect(seen.length, greaterThan(1));
  });

  test('제목 문장: 비 · 눈 · 영하 · 예보 없음 · 다른 도시 · 긴 이름', () {
    DayWeather w({double high = 5, int code = 0, bool forecast = true}) =>
        DayWeather(
          date: _today,
          code: code,
          high: high,
          low: -9,
          isForecast: forecast,
        );
    String say(DayWeather? w, {int after = 0, String city = '', Item? lead}) =>
        dayHeadline(
          day: _today.add(Duration(days: after)),
          today: _today,
          weather: w,
          city: city,
          lead: lead,
        ).split('\n').join(' ');
    const coat = Item(id: 'a', name: '블랙 롱코트', category: '아우터');
    const odd = Item(id: 'b', name: '엄마가준제일좋아하는옷', category: '상의');
    expect(say(w(), lead: coat), '오늘 낮 5도, 롱코트 입는 날');
    expect(say(w(code: 61), lead: coat), '비 오는 오늘, 롱코트 입는 날');
    expect(say(w(code: 73), after: 1, lead: coat), '눈 오는 내일, 롱코트 입는 날');
    expect(say(w(high: -3), after: 2, lead: odd), '금요일 낮 영하 3도, 상의 입는 날');
    expect(say(w(forecast: false)), '오늘 낮 5도쯤, 뭐 입지?');
    expect(say(w(), city: '부산', lead: coat), '부산은 낮 5도, 롱코트 입는 날');
    expect(say(null, lead: coat), '오늘은 뭐 입지?');
  });

  testWidgets('챙길 것은 늘 보이고, 고른 이유는 누르면 펼쳐진다', (tester) async {
    await open(tester, weather: FakeWeatherRepository(code: 61));
    final outfit = cards(tester).first.outfit;
    for (final c in outfit.cautions) {
      expect(find.text(c), findsOneWidget);
    }
    expect(find.text('비 소식이 있어요. 우산을 챙기세요'), findsOneWidget);
    expect(find.text('우산 챙기기'), findsWidgets); // 날씨 줄에도 바로 보인다
    expect(find.text(outfit.reasons.first), findsNothing);

    await tap(tester, '왜 이 옷이냐면');
    for (final r in outfit.reasons) {
      expect(find.text(r), findsOneWidget);
    }
    expect(find.text('두꺼운 겉옷에 니트를 받쳐 입으세요.'), findsOneWidget);
  });

  testWidgets('옷장에 없는 종류는 도감 사진에 아직 없다고 적어 보여 준다', (tester) async {
    await open(
      tester,
      items: smallCloset.where((i) => i.category != '신발').toList(),
    );
    expect(find.text('지금 없는 종류: 신발'), findsOneWidget);
    expect(find.text('아직 없어요'), findsOneWidget);
    final borrowed = [
      for (final p in tester.widgetList<ItemPicture>(find.byType(ItemPicture)))
        if (isCatalog(p.item)) p.item,
    ];
    expect(borrowed.single.category, '신발');
    // 입기로 할 옷에는 섞이지 않는다
    expect(cards(tester).first.outfit.items.any(isCatalog), isFalse);

    await tap(tester, '쇼핑에서 살펴보기');
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      HomeTab.shop,
    );
  });

  testWidgets('사진 없는 흰 옷도 흰 테두리 스티커로 붙는다', (tester) async {
    const white = Item(id: '1', name: '화이트 셔츠', category: '상의', hex: '#F4F4F1');
    await open(tester, items: const [white]);
    final sticker = tester.widget<Sticker>(
      find.descendant(
        of: find.byType(OutfitCollage),
        matching: find.byType(Sticker),
      ),
    );
    expect(sticker.color, white.swatch);
  });

  testWidgets('움직임 줄이기면 다음 추천이 바로 붙는다', (tester) async {
    await open(tester);
    tester
        .element(find.byType(OutfitCard))
        .read<SettingsViewModel>()
        .setForceReduceMotion(true);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('다른 추천'));
    for (var i = 0; i < 3; i++) {
      await tester.pump(); // 시간은 흐르지 않는다
    }
    expect(find.byType(OutfitCollage), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(OutfitCard),
        matching: find.byType(AnimatedSwitcher),
      ),
      findsNothing,
    );
  });

  testWidgets('폰 첫 화면에 제목 · 7일 · 코디가 거의 다 보인다', (tester) async {
    await open(tester, size: const Size(390, 844));
    final collage = tester.getRect(find.byType(OutfitCollage));
    final bar = tester.getRect(find.byType(NavigationBar));
    expect(find.textContaining('입는 날').hitTestable(), findsOneWidget);
    expect(collage.width, greaterThan(340));
    expect(bar.top - collage.top, greaterThan(collage.height * 0.8));
  });

  testWidgets('입기 단추가 첫 화면에서 아래 탭에 가리지 않는다', (tester) async {
    // 기기처럼 글자가 한글 너비가 되도록 조금 줄인다(테스트 글꼴은 넓다)
    tester.platformDispatcher.textScaleFactorTestValue = 0.85;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    for (final size in const [
      Size(360, 640),
      Size(390, 844),
      Size(768, 1024),
      Size(1280, 800),
    ]) {
      await open(
        tester,
        size: size,
        plans: [_plan('1', '기말 발표', time: '14:00')],
      );
      final button = tester.getRect(
        find.widgetWithText(FilledButton, '오늘은 이걸로 고정'),
      );
      final collage = tester.getRect(find.byType(OutfitCollage));
      final bar = tester.getRect(find.byType(NavigationBar));
      expect(button.bottom, lessThan(bar.top), reason: '$size');
      expect(collage.bottom, lessThan(bar.top), reason: '$size');
      expect(collage.height, greaterThanOrEqualTo(200), reason: '$size');
      // 넓은 창에서는 글과 단추 옆에 옷이 선다
      expect(collage.left > button.right, size.width > 840, reason: '$size');
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('다른 추천은 섞기 그림이고, 새로고침은 글자와 당기기로 한다', (tester) async {
    final repo = MemoryPlanRepository(seed: const []);
    final weather = FakeWeatherRepository();
    await open(
      tester,
      repository: repo,
      weather: weather,
      size: const Size(390, 844),
    );
    final other = find.byTooltip('다른 추천');
    expect(
      find.descendant(of: other, matching: find.byIcon(Icons.shuffle)),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.refresh), findsNothing);

    await repo.create(_plan('', '새 약속'));
    weather.asked.clear();
    await tester.fling(find.byType(OutfitCard), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('새 약속'), findsOneWidget);
    expect(weather.asked, ['서울']);

    await repo.create(_plan('', '또 약속'));
    await tester.ensureVisible(find.text('새로고침'));
    await tester.pumpAndSettle();
    await tap(tester, '새로고침');
    expect(cards(tester), hasLength(2));
  });

  testWidgets('빈 옷장: 예시 사진이라 적고, 다음 할 일이 첫 화면에 보인다', (tester) async {
    tester.view
      ..padding = const FakeViewPadding(top: 47, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 47, bottom: 34);
    // 기기처럼 글자가 한글 너비가 되도록 조금 줄인다(테스트 글꼴은 넓다)
    tester.platformDispatcher.textScaleFactorTestValue = 0.85;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, items: const [], size: const Size(390, 844));
    expect(find.text('예시 사진이에요'), findsOneWidget);
    final button = tester.getRect(find.widgetWithText(FilledButton, '옷장으로 가기'));
    final bar = tester.getRect(find.byType(NavigationBar));
    expect(button.bottom, lessThan(bar.top));
  });

  for (final (width, scale) in const [
    (320.0, 1.6),
    (360.0, 1.3),
    (1280.0, 1.0),
  ]) {
    testWidgets('너비 $width · 글자 $scale배에서도 넘치지 않는다', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(
        tester,
        plans: [
          _plan('1', '아주 길고 긴 제목의 기말 프로젝트 발표와 뒤풀이', time: '14:00', city: '부산'),
          _plan('2', '아주 길고 긴 제목의 저녁 약속과 또 다른 약속', type: '데이트'),
        ],
        items: smallCloset.where((i) => i.category != '신발').toList(),
        weather: FakeWeatherRepository(high: -10, low: -20, code: 61),
        size: Size(width, 4000),
      );
      expect(tester.takeException(), isNull);
      expect(cards(tester), hasLength(2));
      await tap(tester, '왜 이 옷이냐면');
      await tap(tester, '오늘은 이걸로 고정');
      expect(find.text('고정했어요'), findsOneWidget);
      expect(tester.takeException(), isNull);
      // 단추와 요일 칸이 손가락으로 누를 만큼 크다
      for (final f in [
        find.byTooltip('다른 추천'),
        find.text('왜 이 옷이냐면'),
        find.byKey(ValueKey('day-${dayKey(_today)}')),
      ]) {
        final box = find.ancestor(of: f, matching: find.byType(InkWell));
        final target = box.evaluate().isEmpty ? f : box;
        expect(
          tester.getSize(target.first).shortestSide,
          greaterThanOrEqualTo(44),
        );
      }
    });
  }
}
