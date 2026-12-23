// 화면 — 일정: 종이 위의 큰 달력 + 고른 날의 시간표. 일정을 누르면 고치고, 날짜 옆 버튼으로 추가한다.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/item.dart';
import '../models/plan.dart';
import '../models/weather.dart';
import '../viewmodels/diary_view_model.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/plan_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../viewmodels/weather_view_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_style.dart';
import '../widgets/month_calendar.dart';
import '../widgets/motion.dart';
import '../widgets/outfit_card.dart';
import '../widgets/state_views.dart';
import 'diary_screen.dart';
import 'home_shell.dart';
import 'plan_form_screen.dart';

/// StatefulWidget: 고른 날짜는 이 화면만 쓰는 값이라 setState로 바꾼다.
class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  bool _diary = false; // '일정 | 일기' 중 일기를 보는 중
  DateTime? _picked; // null이면 오늘 — 자정이 지나면 새 오늘을 따라간다

  DateTime get _selected => _picked ?? context.read<PlanViewModel>().today;
  void _pick(DateTime d) =>
      _picked = d == context.read<PlanViewModel>().today ? null : d;

  /// 폼을 열고, 저장했으면 그 일정이 있는 날을 보여 준다
  Future<void> _openForm([Plan? plan]) async {
    final saved = await Navigator.of(context).push(
      motionRoute<Plan>(
        context,
        PlanFormScreen(initial: plan, date: _selected),
      ),
    );
    if (saved != null && mounted) setState(() => _pick(saved.date));
  }

  /// 날씨 · 옷장 · 일정을 다시 읽는다. 다 읽을 때까지 당긴 표시가 남는다
  Future<void> _refresh(City city) async {
    final plans = context.read<PlanViewModel>();
    context.read<WeatherViewModel>().refresh(city);
    reloadAll(context);
    // 실패는 화면의 오류 안내가 말한다
    await plans.plansFuture.then((_) {}, onError: (_) {});
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _PageSwitch(
      diary: _diary,
      onChanged: (diary) => setState(() => _diary = diary),
    );
    if (_diary) return DiaryScreen(title: tabs, initialDay: _picked);

    final home = context.read<HomeTab>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (home.alive) home.planPaper.value = Paper.sage;
    });
    final vm = context.watch<PlanViewModel>();
    final weather = context.watch<WeatherViewModel>();
    final city = context.watch<SettingsViewModel>().homeCity;
    final closet = {
      for (final i in context.watch<ItemViewModel>().lastLoaded) i.id: i,
    };
    // 그날 정해 둔 옷 중 대표 하나 (옷장에서 지운 옷은 건너뛴다)
    Item? stickerOn(DateTime d) => [
      for (final p in vm.plansOn(d))
        ?leadItem([for (final id in p.outfit) ?closet[id]]),
    ].firstOrNull;
    final side = sideOf(context);

    return Scaffold(
      backgroundColor: Paper.sage,
      appBar: AppBar(title: tabs),
      drawer: const AppDrawer(),
      body: RefreshIndicator(
        // 왜 움직이나: 당긴 만큼 내려오는 표시라, 다시 읽는 중인지 끝났는지 알 수 있다.
        semanticsLabel: '새로고침',
        color: inkColor,
        backgroundColor: Colors.white,
        onRefresh: () => _refresh(city),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          // 옆: 좁은 폰에서도 날짜 칸이 44px보다 넓도록 달력만 바깥으로 12px 더 넓힌다
          padding: EdgeInsets.fromLTRB(
            side - 12,
            4,
            side - 12,
            bottomOf(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MonthCalendar(
                selected: _selected,
                today: vm.today,
                plansOn: vm.plansOn,
                weatherOn: (d) => weather.day(city, d),
                stickerOn: stickerOn,
                diaryOn: context.watch<DiaryViewModel>().entryOn,
                onSelect: (d) => setState(() => _pick(d)),
                startSmall: true,
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: _DayHeader(_selected, city, onAdd: _openForm),
              ),
              FutureBuilder<List<Plan>>(
                future: vm.plansFuture,
                builder: (context, snapshot) {
                  // ① 로딩 (다시 읽는 동안에는 보던 일정을 그대로 둔다)
                  if (snapshot.connectionState != ConnectionState.done &&
                      !snapshot.hasData) {
                    return const Padding(
                      padding: EdgeInsets.all(24),
                      child: LoadingView(),
                    );
                  }
                  // ② 오류
                  if (snapshot.hasError) {
                    return ErrorView(
                      message: '${snapshot.error}',
                      onRetry: () => reloadAll(context),
                    );
                  }
                  // ③ 빈 — 이날 일정이 없을 뿐, 달력은 계속 쓸 수 있다
                  final plans = vm.plansOn(_selected);
                  if (plans.isEmpty) return const _NoPlans();
                  // ④ 데이터 (ViewModel이 하루 종일 → 시각 순으로 정렬해 둔다)
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final p in plans)
                        _PlanRow(p, onTap: () => _openForm(p)),
                    ],
                  );
                },
              ),
              const SizedBox(height: 20),
              _WeatherNote(city, onRefresh: () => _refresh(city)),
            ],
          ),
        ),
      ),
    );
  }
}

/// 맨 아래 한 줄 — 기온이 어디까지, 어느 도시 것인지. 날씨를 못 받으면 다시 시도.
class _WeatherNote extends StatelessWidget {
  const _WeatherNote(this.city, {required this.onRefresh});

  final City city;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final weather = context.watch<WeatherViewModel>();
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: switch (weather.statusOf(city)) {
        WeatherStatus.loading => Text('날씨를 불러오는 중…', style: style),
        WeatherStatus.error => Row(
          children: [
            Expanded(child: Text('날씨를 불러오지 못해 기온이 비어 있어요', style: style)),
            TextButton(
              key: const Key('weather-retry'),
              onPressed: () => weather.refresh(city),
              child: const Text('다시 시도'),
            ),
          ],
        ),
        WeatherStatus.ready => Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text('기온은 약 2주 뒤까지만 보여요', style: style),
            Text('${city.name} · 날씨: Open-Meteo.com', style: style),
            // 당기기 어려운 마우스 · 화면 읽기 사용자도 다시 읽을 수 있게 글자로도 둔다
            TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(64, 48),
                alignment: Alignment.centerLeft,
              ),
              onPressed: onRefresh,
              child: const Text('새로고침'),
            ),
          ],
        ),
      },
    );
  }
}

/// 고른 날의 날짜 · 날씨. 예보가 없으면 없다고 적는다.
class _DayHeader extends StatelessWidget {
  const _DayHeader(this.day, this.city, {required this.onAdd});

  final DateTime day;
  final City city;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final vm = context.watch<WeatherViewModel>();
    final today = context.watch<PlanViewModel>().today;
    final w = vm.day(city, day);
    final high = w.high.round(), low = w.low.round();
    final text = w.isForecast
        ? '${city.name} ${w.label} · 최고 $high° · 최저 $low°'
              '${w.rainChance > 0 ? ' · 강수 ${w.rainChance}%' : ''}'
        : switch (vm.statusOf(city)) {
            WeatherStatus.loading => '날씨를 불러오는 중…',
            WeatherStatus.error => '예보 없음 · 날씨를 불러오지 못했어요',
            WeatherStatus.ready =>
              day.isBefore(today)
                  ? '예보 없음 · 지난 날짜예요'
                  // DayWeather.typical은 서울 값이라 도시 이름을 밝힌다
                  : '예보 없음 · 서울 평년 기온 $high° / $low°',
          };
    // 오늘 탭이 보여 주는 7일 안의 날이면 그날 코디로 바로 간다
    final soon =
        !day.isBefore(today) &&
        day.isBefore(DateTime(today.year, today.month, today.day + 7));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          runSpacing: 6,
          children: [
            Text(
              dayLabel(day),
              style: theme.textTheme.headlineMedium?.copyWith(fontSize: 26),
            ),
            // 떠 있으면 그날의 옷을 가려서, 고른 날짜 옆에 붙여 둔다
            SizedBox(
              height: 48,
              child: FloatingActionButton.extended(
                heroTag: 'plan-add',
                extendedPadding: const EdgeInsets.fromLTRB(14, 0, 18, 0),
                extendedIconLabelSpacing: 6,
                onPressed: onAdd,
                icon: const Icon(Icons.add, size: 20),
                label: const Text('일정 추가'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 12,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: Icon(
                        w.isForecast ? w.icon : Icons.cloud_off_outlined,
                        size: 18,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  TextSpan(text: text),
                ],
              ),
              style: theme.textTheme.bodyMedium,
            ),
            if (soon)
              TextButton.icon(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(48, 48),
                ),
                onPressed: () =>
                    context.read<HomeTab>().go(HomeTab.today, day: day),
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward, size: 17),
                label: const Text('코디 추천 보기'),
              ),
          ],
        ),
      ],
    );
  }
}

class _NoPlans extends StatelessWidget {
  const _NoPlans();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('이날은 일정이 없어요', style: theme.textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(
            '일정을 적어 두면 그에 맞는 옷을 추천해요',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// 시간표의 한 줄 — 왼쪽에 큰 시각, 오른쪽에 제목 · 종류 · 도시 · 메모 · 정해 둔 옷
class _PlanRow extends StatelessWidget {
  const _PlanRow(this.plan, {required this.onTap});

  final Plan plan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final small = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final allDay = plan.time.isEmpty;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 80,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.topLeft,
                child: Text(
                  allDay ? '하루 종일' : plan.time,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontSize: allDay ? 17 : 27,
                    height: allDay ? 1.5 : 1.05,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plan.title,
                    style: theme.textTheme.titleLarge?.copyWith(fontSize: 19),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Icon(planIcon(plan.type), size: 16, color: small?.color),
                      const SizedBox(width: 5),
                      Flexible(child: Text(plan.type, style: small)),
                    ],
                  ),
                  if (plan.city.isNotEmpty) _PlanCity(plan, style: small),
                  if (plan.note.isNotEmpty) Text(plan.note, style: small),
                  if (plan.outfit.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    PlanOutfit(plan.outfit, size: 76),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 다른 도시로 가는 일정이면 그 도시의 예보도 함께 적는다
class _PlanCity extends StatelessWidget {
  const _PlanCity(this.plan, {this.style});

  final Plan plan;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final w = context.watch<WeatherViewModel>().day(
      City.byName(plan.city),
      plan.date,
    );
    return Row(
      children: [
        Icon(Icons.place_outlined, size: 16, color: style?.color),
        const SizedBox(width: 5),
        Expanded(
          child: Text(
            w.isForecast
                ? '${plan.city} · ${w.label} ${w.high.round()}° / ${w.low.round()}°'
                : plan.city,
            style: style,
          ),
        ),
      ],
    );
  }
}

/// 일정 | 일기 — 고른 쪽만 흰 알약
class _PageSwitch extends StatelessWidget {
  const _PageSwitch({required this.diary, required this.onChanged});

  final bool diary;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    height: 40,
    padding: const EdgeInsets.all(3),
    decoration: ShapeDecoration(
      color: inkColor.withValues(alpha: 0.07),
      shape: const StadiumBorder(),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (value, label) in const [(false, '일정'), (true, '일기')])
          Semantics(
            button: true,
            selected: diary == value,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(value),
              child: Container(
                width: 76,
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  color: diary == value ? Colors.white : null,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  label,
                  textScaler: MediaQuery.textScalerOf(
                    context,
                  ).clamp(maxScaleFactor: 1.4),
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: 15,
                    fontWeight: diary == value
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ),
            ),
          ),
      ],
    ),
  );
}
