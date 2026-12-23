// 일정 테스트 — 달력 칸 계산, 예보가 있는 날에만 기온, 일정 추가 · 수정 · 삭제
import 'dart:async';

import 'package:codi_palette/data/plan_repository.dart';
import 'package:codi_palette/models/plan.dart';
import 'package:codi_palette/models/weather.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:codi_palette/screens/plan_form_screen.dart';
import 'package:codi_palette/viewmodels/plan_view_model.dart';
import 'package:codi_palette/viewmodels/settings_view_model.dart';
import 'package:codi_palette/widgets/app_style.dart';
import 'package:codi_palette/widgets/garment.dart';
import 'package:codi_palette/widgets/month_calendar.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

final _today = dayOf(testNow);
Finder _day(DateTime d) => find.byKey(ValueKey('day-${dayKey(d)}'));
Finder _key(String k) => find.byKey(Key(k));

Future<void> _tap(WidgetTester tester, Finder f) async {
  // 입력 칸에 포커스가 남아 있으면 그쪽으로 되돌아가므로 먼저 푼다
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
  await tester.tap(f);
  await tester.pumpAndSettle();
}

/// 날짜 칸은 바로 누른다 (ensureVisible은 달력 쪽까지 넘겨 버린다)
Future<void> _tapDay(WidgetTester tester, DateTime d) async {
  await tester.tap(_day(d));
  await tester.pumpAndSettle();
}

/// 폰 크기(360 × 780)로 일정 탭을 연다
Future<void> _open(WidgetTester tester, Widget app) async {
  tester.view.physicalSize = const Size(360, 780);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
}

/// 응답 시점을 테스트가 정하는 Repository
class _SlowPlans extends MemoryPlanRepository {
  _SlowPlans() : super(seed: []);
  final waiting = <Completer<List<Plan>>>[];

  @override
  Future<List<Plan>> fetchAll() {
    waiting.add(Completer());
    return waiting.last.future;
  }
}

/// 읽기 · 쓰기를 실패시킬 수 있는 Repository
class _BrokenPlans extends MemoryPlanRepository {
  _BrokenPlans() : super(seed: []);
  bool fail = true;

  @override
  Future<List<Plan>> fetchAll() async =>
      fail ? throw Exception('가짜 오류') : super.fetchAll();

  @override
  Future<Plan> create(Plan draft) async =>
      fail ? throw Exception('가짜 오류') : super.create(draft);
}

void main() {
  // 가려진 버튼을 눌러 놓고 통과하는 일이 없게 한다
  WidgetController.hitTestWarningShouldBeFatal = true;

  group('달력 칸', () {
    test('2028년 2월은 윤년이라 29일까지, 화요일에 시작한다', () {
      final cells = monthCells(DateTime(2028, 2));
      expect(cells.whereType<DateTime>().length, 29);
      expect(cells.indexWhere((d) => d != null), 2); // 일 · 월이 빈칸
      expect(cells.length, 35);
    });

    test('100년 치 모든 달: 날 수 · 요일 자리 · 순서가 맞다', () {
      for (var m = 0; m < 1200; m++) {
        final month = DateTime(2000, 1 + m);
        final cells = monthCells(month);
        expect(cells.length % 7, 0);
        var day = 0;
        for (final (i, d) in cells.indexed) {
          if (d == null) continue;
          expect(d, DateTime(month.year, month.month, ++day));
          expect(i % 7, d.weekday % 7);
        }
        expect(DateTime(month.year, month.month, day + 1).day, 1);
      }
    });
  });

  group('PlanViewModel', () {
    final a = Plan(id: 'a', title: '옛 응답', date: _today);
    final b = Plan(id: 'b', title: '새 응답', date: _today, time: '09:00');

    test('늦게 온 옛 응답이 새 목록을 덮지 않고, 원본 목록도 그대로다', () async {
      final repo = _SlowPlans();
      final vm = PlanViewModel(repo)..load();
      final source = [b, a];
      repo.waiting[1].complete(source);
      expect((await vm.plansFuture).map((p) => p.id), ['a', 'b']);
      expect(source, [b, a]);
      repo.waiting[0].complete([a]);
      await pumpEventQueue();
      expect(vm.plans.length, 2);
    });

    test('dispose한 뒤 응답이 와도 오류가 없다', () async {
      final repo = _SlowPlans();
      final vm = PlanViewModel(repo)..dispose();
      repo.waiting.single.complete([a]);
      await vm.plansFuture;
    });
  });

  testWidgets('기온은 예보가 있는 7일에만 보이고, 12월 다음은 이듬해 1월이다', (tester) async {
    await _open(tester, testApp(tab: HomeTab.plan));
    expect(find.text('5°'), findsNWidgets(7));
    expect(
      find.descendant(
        of: _day(DateTime(2026, 12, 22)),
        matching: find.textContaining('°'),
      ),
      findsNothing,
    );

    await _tap(tester, find.byTooltip('다음 달'));
    expect(find.text('1월 2027'), findsOneWidget);
    expect(find.text('5°'), findsNothing);
    await _tapDay(tester, DateTime(2027, 1, 31));
    expect(find.textContaining('예보 없음 · 서울 평년 기온'), findsOneWidget);

    // 손으로 밀어도 넘어가고, '오늘'로 돌아온다
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('2월 2027'), findsOneWidget);
    await _tap(tester, _key('calendar-today'));
    expect(find.text('12월 2026'), findsOneWidget);
    expect(find.text('12월 23일 (수)'), findsOneWidget);
  });

  /// 지금 보이는 날짜 칸
  Set<String> days(WidgetTester tester) => {
    for (final e
        in find
            .byWidgetPredicate(
              (w) => w.key is ValueKey<String> && '${w.key}'.contains('day-'),
            )
            .evaluate())
      (e.widget.key! as ValueKey<String>).value.substring(4),
  };

  test('두 주는 그 주의 일요일부터 열나흘이고, 해가 바뀌어도 이어진다', () {
    final w = twoWeeks(DateTime(2026, 12, 27)); // 일요일
    expect((w.first, w.last), (DateTime(2026, 12, 27), DateTime(2027, 1, 9)));
    expect(twoWeeks(DateTime(2027, 1, 2)).first, DateTime(2026, 12, 27));
  });

  testWidgets('달력은 두 주로 시작하고, 펼치면 한 달 · 접으면 고른 날의 두 주다', (tester) async {
    await _open(tester, testApp(tab: HomeTab.plan));
    expect(days(tester), hasLength(14));
    expect(_day(DateTime(2027, 1, 2)), findsOneWidget);
    expect(find.text('1/1'), findsOneWidget); // 달이 바뀐 곳을 알려 준다
    final before = tester.getTopLeft(_day(_today));
    await _tapDay(tester, DateTime(2026, 12, 30));
    expect(tester.getTopLeft(_day(_today)), before); // 골라도 줄이 움직이지 않는다

    await _tap(tester, _key('calendar-fold'));
    expect(days(tester), hasLength(31));
    await _tapDay(tester, DateTime(2026, 12, 8));
    await _tap(tester, _key('calendar-fold'));
    expect(days(tester), hasLength(14));
    expect(_day(DateTime(2026, 12, 6)), findsOneWidget);

    await _tap(tester, _key('calendar-today'));
    expect(find.text('12월 23일 (수)'), findsOneWidget);
    expect(_day(_today), findsOneWidget);
  });

  testWidgets('폰 첫 화면에 고른 날의 제목과 옷이 다 보인다', (tester) async {
    tester.view
      ..padding = const FakeViewPadding(top: 47, bottom: 34)
      ..viewPadding = const FakeViewPadding(top: 47, bottom: 34);
    await _open(
      tester,
      testApp(
        tab: HomeTab.plan,
        plans: [
          for (var d = 1; d < 29; d++) // 매일 옷을 정하는 사람도
            Plan(
              id: '$d',
              title: '약속 $d',
              date: DateTime(2026, 12, d),
              outfit: const ['1', '2'],
            ),
        ],
      ),
    );
    tester.view.physicalSize = const Size(390, 844);
    await tester.pumpAndSettle();
    final bar = tester.getRect(find.byType(NavigationBar)).top;
    expect(tester.getRect(find.text('약속 23')).bottom, lessThan(bar));
    expect(tester.getRect(find.byType(PlanOutfit)).bottom, lessThan(bar));
    // 고른 날의 옷이 주인공이다 — 두 주 달력에는 옷을 그리지 않고, 펼치면 칸 폭에 가깝게 크다
    expect(tester.getSize(find.byType(PlanOutfit)).height, greaterThan(100));
    final sticker = find.descendant(
      of: _day(_today),
      matching: find.byType(ItemPicture),
    );
    expect(sticker, findsNothing);
    await _tap(tester, _key('calendar-fold'));
    expect(tester.getSize(sticker).shortestSide, greaterThanOrEqualTo(40));
  });

  testWidgets('적을 것이 없는 주는 낮고, 옷이 있는 주만 높다', (tester) async {
    await _open(
      tester,
      testApp(
        tab: HomeTab.plan,
        plans: [
          Plan(
            id: '1',
            title: '약속',
            date: DateTime(2026, 12, 10),
            outfit: const ['2'],
          ),
        ],
      ),
    );
    await _tap(tester, _key('calendar-fold'));
    double height(int d) => tester.getSize(_day(DateTime(2026, 12, d))).height;
    expect(height(3), inInclusiveRange(44, 48));
    expect(height(10), greaterThan(70));
  });

  testWidgets('글자 새로고침과 당기기로 일정을 다시 읽는다', (tester) async {
    final repo = MemoryPlanRepository(seed: []);
    await _open(tester, testApp(tab: HomeTab.plan, planRepository: repo));
    await repo.create(Plan(id: '', title: '새 약속', date: _today));
    await _tap(tester, find.text('새로고침'));
    expect(find.text('새 약속'), findsOneWidget);

    await repo.create(Plan(id: '', title: '또 약속', date: _today));
    final list = find.byType(SingleChildScrollView).hitTestable().first;
    await tester.drag(list, const Offset(0, 900)); // 맨 위로
    await tester.pumpAndSettle();
    await tester.fling(list, const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text('또 약속'), findsOneWidget);
  });

  testWidgets('날짜 칸은 날짜 · 일정 · 기온을 읽어 준다', (tester) async {
    final semantics = tester.ensureSemantics();
    await _open(
      tester,
      testApp(
        tab: HomeTab.plan,
        plans: [Plan(id: '1', title: '기말 발표', date: _today)],
      ),
    );
    expect(
      find.bySemanticsLabel('12월 23일 (수), 오늘, 일정 1개: 기말 발표, 최고 5도, 최저 -3도'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('옷을 정한 날에는 대표 옷 스티커를, 아직이면 점을 붙인다', (tester) async {
    final decided = DateTime(2026, 12, 24), open = DateTime(2026, 12, 25);
    await _open(
      tester,
      testApp(
        tab: HomeTab.plan,
        plans: [
          Plan(id: '1', title: '약속', date: decided, outfit: const ['1', '2']),
          Plan(id: '2', title: '모임', date: open),
          Plan(id: '3', title: '지운 옷', date: _today, outfit: const ['없음']),
        ],
      ),
    );
    Finder thumb(DateTime d) =>
        find.descendant(of: _day(d), matching: find.byType(ItemPicture));
    Finder dot(DateTime d) => find.descendant(
      of: _day(d),
      matching: find.byKey(const Key('plan-dot')),
    );
    // 두 주에서는 정했든 아니든 점만 찍어, 고른 날의 옷이 먼저 보이게 한다
    expect(dot(decided), findsOneWidget);
    await _tap(tester, _key('calendar-fold'));
    expect(tester.widget<ItemPicture>(thumb(decided)).item.name, '카멜 코트');
    expect(dot(decided), findsNothing);
    for (final d in [open, _today]) {
      expect(thumb(d), findsNothing);
      expect(dot(d), findsOneWidget);
    }
  });

  testWidgets('시각을 정해 추가하면 그날에 보인다', (tester) async {
    await _open(tester, testApp(tab: HomeTab.plan));
    final day = DateTime(2026, 12, 25);
    await _tapDay(tester, day);
    expect(find.text('이날은 일정이 없어요'), findsOneWidget);

    await _tap(tester, find.text('일정 추가'));
    expect(find.text('2026년 12월 25일 (금)'), findsOneWidget);
    await tester.enterText(_key('plan-title'), '  성탄 모임 ');
    await _tap(tester, _key('plan-all-day')); // 끄면 바로 시계가 뜬다
    expect(find.text('시각 고르기'), findsOneWidget);
    await _tap(tester, find.text('확인'));
    expect(find.text('09:00'), findsOneWidget);
    await _tap(tester, _key('plan-save'));

    expect(find.text('성탄 모임'), findsOneWidget);
    expect(find.text('09:00'), findsOneWidget);
    expect(find.text('일상'), findsOneWidget);
    await _tapDay(tester, _today);
    expect(find.text('성탄 모임'), findsNothing);
  });

  testWidgets('제목이 비었거나 30자를 넘으면 저장되지 않는다', (tester) async {
    final repo = MemoryPlanRepository(seed: []);
    await _open(tester, testApp(tab: HomeTab.plan, planRepository: repo));
    await _tap(tester, find.text('일정 추가'));
    await tester.enterText(_key('plan-title'), '   ');
    await _tap(tester, _key('plan-save'));
    expect(find.text('제목을 입력하세요.').hitTestable(), findsOneWidget);
    await tester.enterText(_key('plan-title'), '가' * 31);
    await _tap(tester, _key('plan-more'));
    await tester.enterText(_key('plan-note'), '가' * 101);
    await _tap(tester, _key('plan-more')); // 접어 두어도 저장할 때 펼쳐 알려 준다
    expect(_key('plan-note'), findsNothing);
    await _tap(tester, _key('plan-save'));
    expect(find.text('제목은 30자 이하로 줄여 주세요.'), findsOneWidget);
    expect(find.text('메모는 100자 이하로 적어 주세요.'), findsOneWidget);
    expect(await repo.fetchAll(), isEmpty);
  });

  group('수정 · 삭제', () {
    final plan = Plan(
      id: '7',
      title: '발표',
      date: _today,
      time: '14:00',
      type: '발표·면접',
      outfit: const ['1', '지운 옷'],
    );
    late MemoryPlanRepository repo;
    setUp(() => repo = MemoryPlanRepository(seed: [plan]));

    testWidgets('제목만 고치면 id와 정해 둔 코디가 그대로다', (tester) async {
      await _open(tester, testApp(tab: HomeTab.plan, planRepository: repo));
      expect(
        find.descendant(
          of: find.byType(PlanOutfit),
          matching: find.byType(ItemThumb),
        ),
        findsOneWidget, // 지운 옷은 건너뛴다
      );
      await _tap(tester, find.text('발표'));
      await tester.enterText(_key('plan-title'), '기말 발표');
      expect(_key('plan-keep-outfit'), findsNothing);
      await _tap(tester, _key('plan-save'));

      final saved = (await repo.fetchAll()).single;
      expect((saved.id, saved.title, saved.time), ('7', '기말 발표', '14:00'));
      expect(saved.outfit, plan.outfit);
      expect(find.text('기말 발표'), findsOneWidget);
    });

    testWidgets('날짜를 옮기면 알리고 코디를 비운다 · 새 날짜를 보여 준다', (tester) async {
      await _open(tester, testApp(tab: HomeTab.plan, planRepository: repo));
      await _tap(tester, find.text('발표'));
      await _tap(tester, _key('plan-date'));
      await _tap(tester, find.byTooltip('다음 달'));
      await _tapDay(tester, DateTime(2027, 1, 5));
      expect(find.text('2027년 1월 5일 (화)'), findsOneWidget);
      expect(_key('plan-keep-outfit'), findsOneWidget);
      await _tap(tester, _key('plan-save'));

      final saved = (await repo.fetchAll()).single;
      expect((saved.id, dayKey(saved.date)), ('7', '2027-01-05'));
      expect(saved.outfit, isEmpty);
      expect(find.text('1월 2027'), findsOneWidget);
      expect(find.text('발표'), findsOneWidget);
    });

    testWidgets('종류가 바뀌어도 그대로 두기를 켜면 코디가 남는다', (tester) async {
      await _open(tester, testApp(tab: HomeTab.plan, planRepository: repo));
      await _tap(tester, find.text('발표'));
      await _tap(tester, find.text('데이트'));
      await _tap(tester, _key('plan-keep-outfit'));
      await _tap(tester, _key('plan-save'));
      final saved = (await repo.fetchAll()).single;
      expect((saved.type, saved.outfit), ('데이트', plan.outfit));
    });

    testWidgets('삭제는 한 번 더 묻고, 취소하면 남는다', (tester) async {
      await _open(tester, testApp(tab: HomeTab.plan, planRepository: repo));
      await _tap(tester, find.text('발표'));
      await _tap(tester, _key('plan-delete'));
      await _tap(tester, find.text('취소'));
      expect(await repo.fetchAll(), hasLength(1));
      await _tap(tester, _key('plan-delete'));
      await _tap(tester, find.text('삭제'));
      expect(await repo.fetchAll(), isEmpty);
      expect(find.text('이날은 일정이 없어요'), findsOneWidget);
    });
  });

  testWidgets('일정을 못 읽거나 저장하지 못하면 알리고, 다시 시도할 수 있다', (tester) async {
    final repo = _BrokenPlans();
    await _open(tester, testApp(tab: HomeTab.plan, planRepository: repo));
    expect(find.text('지금은 못 불러왔어요'), findsOneWidget);
    await _tapDay(tester, DateTime(2026, 12, 25)); // 달력은 계속 쓸 수 있다

    await _tap(tester, find.text('일정 추가'));
    await tester.enterText(_key('plan-title'), '모임 약속');
    await _tap(tester, _key('plan-save'));
    expect(find.text('저장하지 못했습니다. 다시 시도해 주세요.'), findsOneWidget);
    repo.fail = false;
    expect(find.text('일정 추가'), findsOneWidget); // 폼에 그대로 남아 있다
    await _tap(tester, _key('plan-save')); // 안내가 떠 있어도 다시 누를 수 있다
    expect(_key('plan-save'), findsNothing);
    expect(find.text('모임 약속'), findsOneWidget);
  });

  testWidgets('날씨를 못 받으면 알리고 다시 시도한다', (tester) async {
    final weather = FakeWeatherRepository(fail: true);
    await _open(tester, testApp(tab: HomeTab.plan, weather: weather));
    expect(find.textContaining('°'), findsNothing);
    weather.fail = false;
    await _tap(tester, _key('weather-retry'));
    expect(find.text('5°'), findsNWidgets(7));
  });

  for (final (width, scale) in const [(320.0, 1.6), (360.0, 1.3)]) {
    testWidgets('$width · 글자 $scale배에서도 넘치지 않는다', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await _open(
        tester,
        testApp(
          tab: HomeTab.plan,
          weather: FakeWeatherRepository(high: -10, low: -20, rainChance: 80),
          plans: [
            for (final city in cities.take(3))
              Plan(
                id: city.name,
                title: '아주 긴 제목 ' * 4,
                date: _today,
                time: '14:00',
                type: '학교·출근',
                city: city.name,
                note: '긴 메모 ' * 20,
                outfit: const ['1', '2'],
              ),
          ],
        ),
      );
      tester.view.physicalSize = Size(width, 780);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_day(_today)).shortestSide, greaterThan(44));

      await _tap(tester, find.textContaining('아주 긴 제목').first);
      await _tap(tester, find.text('경조사'));
      expect(_key('plan-keep-outfit'), findsOneWidget);
      await _tap(tester, _key('plan-date'));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('폼: 저장은 스크롤 없이 보이고, 예시 옷이 종류를 따라 바뀐다', (tester) async {
    final semantics = tester.ensureSemantics();
    await _open(tester, testApp(tab: HomeTab.plan));
    await _tap(tester, find.text('일정 추가'));
    expect(find.text('무슨 날이에요?'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('제목, 꼭 적어')), findsOneWidget);
    expect(_key('plan-save').hitTestable(), findsOneWidget);
    expect(_key('plan-note'), findsNothing);
    Set<String> sample() => {
      for (final p in tester.widgetList<ItemPicture>(find.byType(ItemPicture)))
        p.item.id,
    };
    expect(find.text('예시'), findsOneWidget); // 내 옷이 아니라고 적는다
    final seen = <String>{};
    for (final t in planTypes.keys) {
      await _tap(tester, find.widgetWithText(ChoiceChip, t));
      final s = sample();
      expect(s, hasLength(3), reason: t);
      expect(s.every((id) => id.startsWith('catalog-')), isTrue);
      seen.add((s.toList()..sort()).join());
    }
    expect(seen, hasLength(planTypes.length));

    // 칩의 틈은 위아래 · 양옆 모두 8px이고, 누르는 자리는 44px이 넘는다
    Rect chip(String t) => tester.getRect(find.widgetWithText(ChoiceChip, t));
    expect(chip('학교·출근').left - chip('일상').right, 8);
    expect(chip('일상').height, greaterThanOrEqualTo(44));
    final below = planTypes.keys
        .map(chip)
        .firstWhere((r) => r.left < 17 && r.top > chip('일상').top);
    expect(below.top - chip('일상').bottom, 8);
    semantics.dispose();
  });

  testWidgets('옷차림은 종류를 따르다가, 고르면 그대로 저장된다', (tester) async {
    await _open(tester, testApp(tab: HomeTab.plan));
    await _tap(tester, find.text('일정 추가'));
    bool on(String m) =>
        tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, m)).selected;
    await _tap(tester, find.widgetWithText(ChoiceChip, '모임'));
    expect((on('편하게'), on('격식 있게')), (true, false));
    await _tap(tester, find.widgetWithText(ChoiceChip, '격식 있게'));
    expect((on('편하게'), on('격식 있게')), (false, true));
    await _tap(tester, find.widgetWithText(ChoiceChip, '운동'));
    expect(find.text('옷차림'), findsNothing);
    await _tap(tester, find.widgetWithText(ChoiceChip, '모임'));
    expect(on('편하게'), isTrue);
    await _tap(tester, find.widgetWithText(ChoiceChip, '격식 있게'));
    await tester.enterText(_key('plan-title'), '송년 파티');
    await _tap(tester, _key('plan-save'));
    expect(find.text('송년 파티'), findsWidgets);
    expect(find.text('격식 있게'), findsWidgets);
  });

  testWidgets('글자판이 올라와도 저장이 그 위에 있다', (tester) async {
    await _open(tester, testApp(tab: HomeTab.plan));
    await _tap(tester, find.text('일정 추가'));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    expect(tester.getRect(_key('plan-save')).bottom, lessThanOrEqualTo(480));
    expect(_key('plan-title').hitTestable(), findsOneWidget);
  });

  testWidgets('고른 종류의 그림이 회색 칩에서도 보인다', (tester) async {
    await _open(tester, testApp(tab: HomeTab.plan));
    await _tap(tester, find.text('일정 추가'));
    Color? icon(String type) => tester
        .widget<Icon>(
          find.descendant(
            of: find.widgetWithText(ChoiceChip, type),
            matching: find.byType(Icon),
          ),
        )
        .color;
    expect(icon('일상'), inkColor);
    await _tap(tester, find.text('데이트'));
    expect((icon('일상'), icon('데이트')), (inkColor, inkColor));
  });

  testWidgets('움직임 줄이기면 날짜 고르기가 바로 열린다', (tester) async {
    await _open(tester, testApp(tab: HomeTab.plan));
    await _tap(tester, find.text('일정 추가'));
    tester
        .element(find.byType(Form))
        .read<SettingsViewModel>()
        .setForceReduceMotion(true);
    await tester.pumpAndSettle();
    await tester.tap(_key('plan-date'));
    await tester.pump();
    await tester.pump();
    final top = tester.getTopLeft(find.text('날짜 고르기'));
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(find.text('날짜 고르기')), top);
  });

  testWidgets('넓은 창에서는 폼이 640px로 모이고, 메모 글자를 마우스로 고를 수 있다', (tester) async {
    await _open(tester, testApp(tab: HomeTab.plan));
    tester.view.physicalSize = const Size(1280, 700);
    await tester.pumpAndSettle();
    await _tap(tester, find.text('일정 추가'));
    expect(tester.getSize(_key('plan-title')).width, 640);

    await _tap(tester, _key('plan-more'));
    final note = _key('plan-note');
    await tester.ensureVisible(note);
    // 칸보다 긴 글: 앱 전체에서 마우스 끌기를 켜면 글자 대신 화면이 밀린다
    await tester.enterText(note, '긴 메모\n' * 6);
    await tester.pumpAndSettle();
    final mouse = await tester.startGesture(
      tester.getTopLeft(note) + const Offset(20, 30),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pump(const Duration(milliseconds: 50));
    for (var i = 0; i < 5; i++) {
      await mouse.moveBy(const Offset(4, 9));
      await tester.pump();
    }
    await mouse.up();
    await tester.pumpAndSettle();
    final field = tester.widget<TextFormField>(note);
    expect(field.controller!.selection.isCollapsed, isFalse);
  });
}
