// 오늘 화면 테스트 — 날씨 · 일정에 따라 추천이 달라지고, 고른 코디가 일정에 저장되는지 본다.
import 'dart:async';

import 'package:codi_palette/data/memory_item_repository.dart';
import 'package:codi_palette/data/plan_repository.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/plan.dart';
import 'package:codi_palette/models/weather.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:codi_palette/screens/item_detail_screen.dart';
import 'package:codi_palette/widgets/outfit_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
    List<Item> items = demoItems,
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

  testWidgets('추운 날에는 아우터를, 더운 날에는 아우터 없이 추천한다', (tester) async {
    await open(tester);
    expect(kinds(tester), contains('아우터'));
    expect(find.text('5° / -3°'), findsOneWidget);
    expect(find.text('날씨: Open-Meteo.com'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await open(tester, weather: FakeWeatherRepository(high: 31, low: 24));
    expect(kinds(tester), isNot(contains('아우터')));
  });

  testWidgets('이걸로 입기: 일정에 저장되고 입기로 한 코디로 보인다', (tester) async {
    final repo = MemoryPlanRepository(
      seed: [_plan('1', '기말 발표', type: '발표·면접', time: '14:00')],
    );
    await open(tester, repository: repo);
    expect(find.text('14:00 · 발표·면접'), findsOneWidget);

    await tap(tester, '다른 추천');
    expect(find.textContaining('추천 코디 2 /'), findsOneWidget);
    final ids = [for (final i in cards(tester).first.outfit.items) i.id];
    await tap(tester, '이걸로 입기');

    expect(find.text('입기로 한 코디'), findsOneWidget);
    expect((await repo.fetchAll()).single.outfit, ids);

    // 다시 고르다가 그만두면 정한 코디가 그대로다
    await tap(tester, '다시 고르기');
    expect(find.text('이걸로 입기'), findsOneWidget);
    await tap(tester, '그대로 두기');
    expect(find.text('입기로 한 코디'), findsOneWidget);
  });

  testWidgets('일정이 없는 날에 고르면 일상 일정이 하나 생긴다', (tester) async {
    final repo = MemoryPlanRepository(seed: const []);
    await open(tester, repository: repo);
    final tomorrow = _today.add(const Duration(days: 1));
    await tester.tap(find.byKey(ValueKey('day-${dayKey(tomorrow)}')));
    await tester.pumpAndSettle();
    await tap(tester, '이걸로 입기');

    final saved = (await repo.fetchAll()).single;
    expect(saved.title, '일상');
    expect(saved.date, tomorrow);
    expect(saved.outfit, isNotEmpty);
    expect(find.text('입기로 한 코디'), findsOneWidget);
  });

  testWidgets('저장에 실패하면 알리고 다시 누를 수 있다', (tester) async {
    await open(tester, repository: _ReadOnlyPlans([_plan('1', '약속')]));
    await tap(tester, '이걸로 입기');

    expect(find.textContaining('코디를 저장하지 못했어요'), findsOneWidget);
    expect(find.text('입기로 한 코디'), findsNothing);
    expect(find.text('이걸로 입기'), findsOneWidget);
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

    await tap(tester, '이걸로 입기');
    expect(find.textContaining("같은 날 '수업' 일정에"), findsOneWidget);
    await tap(tester, '같은 옷 그대로 입기');

    final saved = await repo.fetchAll();
    expect(saved.last.outfit, saved.first.outfit);
    expect(find.text('입기로 한 코디'), findsNWidgets(2));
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
    expect(find.text('이걸로 입기'), findsOneWidget);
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
    final weather = _SlowWeather();
    await tester.pumpWidget(
      testApp(
        items: FakeItemRepository(seed: demoItems),
        weather: weather,
        tab: HomeTab.today,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('날씨를 확인하는 중…'), findsWidgets);
    // 아직 모르는 날씨를 바탕색으로 말하지 않는다
    List<Color> tint() => tester
        .widgetList<Container>(find.byType(Container))
        .map((c) => c.decoration)
        .whereType<BoxDecoration>()
        .map((d) => d.gradient)
        .nonNulls
        .single
        .colors;
    expect(tint().toSet(), hasLength(1));
    expect(find.byType(OutfitCard), findsNothing);

    weather.gate.complete();
    await tester.pumpAndSettle();
    expect(find.byType(OutfitCard), findsOneWidget);
    expect(tint().toSet(), hasLength(2));
  });

  testWidgets('일정을 못 읽으면 오류를 보이고, 다시 시도하면 추천이 나온다', (tester) async {
    await open(tester, repository: _FlakyPlans());
    expect(find.text('정보를 불러오지 못했습니다.'), findsOneWidget);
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

  testWidgets('옷을 누르면 상세가, 도시를 고르면 그 도시의 날씨가 열린다', (tester) async {
    final weather = FakeWeatherRepository();
    await open(tester, weather: weather);
    await tap(tester, '서울');
    await tap(tester, '제주');
    expect(find.text('제주'), findsOneWidget);
    expect(weather.asked, contains('제주'));

    await tap(tester, cards(tester).first.outfit.items.first.name);
    expect(find.byType(ItemDetailScreen), findsOneWidget);
  });

  testWidgets('좁은 화면 · 큰 글씨에서도 두 스타일 모두 넘치지 않는다', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final plans = [
      _plan('1', '아주 길고 긴 제목의 기말 프로젝트 발표와 뒤풀이', time: '14:00', city: '부산'),
    ];
    await open(tester, plans: plans, size: const Size(360, 2600));
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('옷장'));
    await tester.pumpAndSettle();
    await tap(tester, '옷 그림');
    await tester.tap(find.text('오늘').last);
    await tester.pumpAndSettle();
    expect(find.byType(OutfitCard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
