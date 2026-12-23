// 일정 테스트 — 달력 칸 계산, 예보가 있는 날에만 기온, 일정 추가 · 수정 · 삭제
import 'dart:async';

import 'package:codi_palette/data/plan_repository.dart';
import 'package:codi_palette/models/plan.dart';
import 'package:codi_palette/models/weather.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:codi_palette/viewmodels/plan_view_model.dart';
import 'package:codi_palette/viewmodels/settings_view_model.dart';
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
    expect(find.text('5°/-3°'), findsNWidgets(7));
    expect(
      find.descendant(
        of: _day(DateTime(2026, 12, 22)),
        matching: find.textContaining('°'),
      ),
      findsNothing,
    );
    expect(find.text('기온은 약 2주 뒤까지만 보여요'), findsOneWidget);

    await _tap(tester, find.byTooltip('다음 달'));
    expect(find.text('2027년 1월'), findsOneWidget);
    expect(find.text('5°/-3°'), findsNothing);
    await _tapDay(tester, DateTime(2027, 1, 31));
    expect(find.textContaining('예보 없음 · 서울 평년 기온'), findsOneWidget);

    // 손으로 밀어도 넘어가고, '오늘'로 돌아온다
    await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('2027년 2월'), findsOneWidget);
    await _tap(tester, _key('calendar-today'));
    expect(find.text('2026년 12월'), findsOneWidget);
    expect(find.text('12월 23일 (수)'), findsOneWidget);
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
    expect(find.text('09:00 · 일상'), findsOneWidget);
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
    await tester.enterText(_key('plan-note'), '가' * 101);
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
      expect(find.byType(ItemThumb), findsOneWidget); // 지운 옷은 건너뛴다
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
      expect(find.text('2027년 1월'), findsOneWidget);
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
    expect(find.text('정보를 불러오지 못했습니다.'), findsOneWidget);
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
    expect(find.text('5°/-3°'), findsNWidgets(7));
  });

  for (final style in AppStyle.values) {
    testWidgets('360px · 글자 1.3배에서도 넘치지 않는다 (${style.label})', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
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
      tester
          .element(find.byType(MonthCalendar))
          .read<SettingsViewModel>()
          .setStyle(style);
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

  testWidgets('고른 종류의 그림이 먹색 칩에서도 보인다', (tester) async {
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
    expect(icon('일상'), Colors.white);
    await _tap(tester, find.text('데이트'));
    expect((icon('일상'), icon('데이트')), (null, Colors.white));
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
