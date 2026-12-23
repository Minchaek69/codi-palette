// 화면 — 일정: 기온이 보이는 달력 + 고른 날의 일정. 일정을 누르면 고치고, 아래 버튼으로 추가한다.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/plan.dart';
import '../models/weather.dart';
import '../viewmodels/plan_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../viewmodels/weather_view_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/month_calendar.dart';
import '../widgets/motion.dart';
import '../widgets/state_views.dart';
import 'home_shell.dart';
import 'plan_form_screen.dart';

/// StatefulWidget: 고른 날짜는 이 화면만 쓰는 값이라 setState로 바꾼다.
class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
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

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PlanViewModel>();
    final weather = context.watch<WeatherViewModel>();
    final city = context.watch<SettingsViewModel>().homeCity;

    return Scaffold(
      appBar: AppBar(
        title: const Text('일정'),
        actions: [
          IconButton(
            tooltip: '새로고침',
            icon: const Icon(Icons.refresh),
            onPressed: () {
              reloadAll(context);
              weather.refresh(city);
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: const AppDrawer(),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'plan-add',
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('일정 추가'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 96),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(4, 8, 4, 12),
                    child: MonthCalendar(
                      selected: _selected,
                      today: vm.today,
                      plansOn: vm.plansOn,
                      weatherOn: (d) => weather.day(city, d),
                      onSelect: (d) => setState(() => _pick(d)),
                    ),
                  ),
                ),
                _WeatherNote(city),
                const SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: _DayHeader(_selected, city),
                ),
                const SizedBox(height: 8),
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
                      children: [
                        for (final p in plans)
                          _PlanCard(p, onTap: () => _openForm(p)),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 달력 아래 한 줄 — 기온이 어디까지, 어느 도시 것인지. 날씨를 못 받으면 다시 시도.
class _WeatherNote extends StatelessWidget {
  const _WeatherNote(this.city);

  final City city;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final weather = context.watch<WeatherViewModel>();
    final style = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 0),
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
          children: [
            Text('기온은 약 2주 뒤까지만 보여요', style: style),
            Text('${city.name} · 날씨: Open-Meteo.com', style: style),
          ],
        ),
      },
    );
  }
}

/// 고른 날의 날짜 · 날씨. 예보가 없으면 없다고 적는다.
class _DayHeader extends StatelessWidget {
  const _DayHeader(this.day, this.city);

  final DateTime day;
  final City city;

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(dayLabel(day), style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Row(
          children: [
            Icon(
              w.isForecast ? w.icon : Icons.cloud_off_outlined,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
          ],
        ),
        // 오늘 탭이 보여 주는 7일 안의 날이면 그날 코디로 바로 간다
        if (!day.isBefore(today) &&
            day.isBefore(DateTime(today.year, today.month, today.day + 7)))
          TextButton.icon(
            onPressed: () =>
                context.read<HomeTab>().go(HomeTab.today, day: day),
            icon: const Icon(Icons.checkroom),
            label: const Text('코디 추천 보기'),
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
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 8),
      child: Column(
        children: [
          Icon(
            Icons.event_available_outlined,
            size: 36,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 8),
          const Text('이날은 일정이 없어요'),
          const SizedBox(height: 2),
          Text(
            '일정을 적어 두면 그에 맞는 옷을 추천해요',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// 일정 하나 — 시각 · 종류 · 도시 · 메모 · 정해 둔 코디
class _PlanCard extends StatelessWidget {
  const _PlanCard(this.plan, {required this.onTap});

  final Plan plan;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                backgroundColor: theme.colorScheme.secondaryContainer,
                foregroundColor: theme.colorScheme.onSecondaryContainer,
                child: Icon(planIcon(plan.type), size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${plan.time.isEmpty ? '하루 종일' : plan.time} · ${plan.type}',
                      style: small,
                    ),
                    const SizedBox(height: 2),
                    Text(plan.title, style: theme.textTheme.titleMedium),
                    if (plan.city.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      _PlanCity(plan, style: small),
                    ],
                    if (plan.note.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(plan.note, style: small),
                    ],
                    if (plan.outfit.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      PlanOutfit(plan.outfit),
                    ],
                  ],
                ),
              ),
            ],
          ),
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
        Icon(Icons.place_outlined, size: 14, color: style?.color),
        const SizedBox(width: 4),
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
