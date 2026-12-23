// 화면 — 오늘: 날짜를 고르면 그날의 날씨와 일정에 맞춰 내 옷장에서 코디를 추천한다.
//   날씨(WeatherViewModel) + 일정(PlanViewModel) + 옷장(ItemViewModel) → recommendOutfits
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/outfit.dart';
import '../models/item.dart';
import '../models/plan.dart';
import '../models/weather.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/plan_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../viewmodels/weather_view_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_style.dart';
import '../widgets/city_picker.dart';
import '../widgets/motion.dart';
import '../widgets/outfit_card.dart';
import '../widgets/state_views.dart';
import 'home_shell.dart';
import 'plan_form_screen.dart';

/// StatefulWidget: 고른 날짜는 이 화면만 쓰는 값이라 setState로 바꾼다.
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  DateTime? _picked; // null이면 오늘

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 일정 달력에서 날짜를 골라 넘어왔으면 그날을 연다
    _picked = context.watch<HomeTab>().takeDay() ?? _picked;
  }

  void _refreshAll(DateTime day) {
    final settings = context.read<SettingsViewModel>();
    final weather = context.read<WeatherViewModel>();
    final plans = context.read<PlanViewModel>().plansOn(day);
    // 같은 도시를 두 번 묻지 않게 이름으로 모은다
    final names = {
      settings.homeCity.name,
      for (final p in plans) settings.cityOf(p.city).name,
    };
    for (final n in names) {
      weather.refresh(City.byName(n));
    }
    reloadAll(context);
  }

  @override
  Widget build(BuildContext context) {
    final items = context.watch<ItemViewModel>();
    final plans = context.watch<PlanViewModel>();
    final today = plans.today;
    // 자정이 지나 고른 날이 어제가 됐으면 오늘로 돌아온다
    final day = _picked == null || _picked!.isBefore(today) ? today : _picked!;
    final side = sideOf(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('오늘'),
        actions: [
          IconButton(
            tooltip: '새로고침',
            icon: const Icon(Icons.refresh),
            onPressed: () => _refreshAll(day),
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: const AppDrawer(),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 4, side, 32),
        children: [
          _WeekStrip(
            today: today,
            selected: day,
            onSelect: (d) => setState(() => _picked = d),
          ),
          const SizedBox(height: 12),
          _WeatherCard(day),
          const SizedBox(height: 24),
          FutureBuilder<List<Item>>(
            future: items.itemsFuture,
            builder: (context, closet) => FutureBuilder<List<Plan>>(
              future: plans.plansFuture,
              builder: (context, planned) {
                bool waiting(AsyncSnapshot<Object?> s) =>
                    s.connectionState != ConnectionState.done && !s.hasData;
                // 저장 뒤 다시 읽는 동안에는 보던 내용을 그대로 둔다
                if (waiting(closet) || waiting(planned)) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: LoadingView(label: '옷장과 일정을 불러오는 중…'),
                  );
                }
                final error = closet.error ?? planned.error;
                if (error != null) {
                  return ErrorView(
                    message: '$error',
                    onRetry: () => reloadAll(context),
                  );
                }
                return _DayPlans(day: day, isToday: day == today);
              },
            ),
          ),
        ],
      ),
    );
  }
}

String _temps(DayWeather w) => '${w.high.round()}° / ${w.low.round()}°';

/// 오늘부터 7일 — 요일 · 날짜 · 기본 도시의 날씨 · 일정이 있으면 점
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.today,
    required this.selected,
    required this.onSelect,
  });

  final DateTime today;
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 0; i < 7; i++)
        Expanded(
          child: _day(
            context,
            DateTime(today.year, today.month, today.day + i),
          ),
        ),
    ],
  );

  Widget _day(BuildContext context, DateTime d) {
    final city = context.watch<SettingsViewModel>().homeCity;
    final weather = context.watch<WeatherViewModel>();
    final w = weather.day(city, d);
    final loading = weather.statusOf(city) == WeatherStatus.loading;
    final count = context.watch<PlanViewModel>().plansOn(d).length;
    final theme = Theme.of(context);
    final on = d == selected;
    final fg = on ? theme.colorScheme.onPrimary : theme.colorScheme.onSurface;
    final small = theme.textTheme.labelMedium?.copyWith(color: fg);

    return Semantics(
      button: true,
      selected: on,
      excludeSemantics: true,
      label: [
        dayLabel(d),
        if (!loading)
          '${w.isForecast ? w.label : '평년 기온'} 최고 ${w.high.round()}도 '
              '최저 ${w.low.round()}도',
        if (count > 0) '일정 $count개',
      ].join(', '),
      onTap: () => onSelect(d),
      child: Material(
        key: ValueKey('day-${dayKey(d)}'),
        color: on ? theme.colorScheme.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => onSelect(d),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Column(
              children: [
                Text(d == today ? '오늘' : weekdayLabel(d), style: small),
                Text(
                  '${d.day}',
                  style: theme.textTheme.titleMedium?.copyWith(color: fg),
                ),
                const SizedBox(height: 6),
                // 예보가 아니면 날씨 그림 대신 온도계를 그린다
                Icon(
                  loading
                      ? Icons.more_horiz
                      : w.isForecast
                      ? w.icon
                      : Icons.thermostat,
                  size: 20,
                  color: fg,
                ),
                const SizedBox(height: 6),
                Text(loading ? '–' : '${w.high.round()}°', style: small),
                Text(
                  loading ? '–' : '${w.low.round()}°',
                  style: small?.copyWith(color: fg.withValues(alpha: 0.75)),
                ),
                const SizedBox(height: 6),
                CircleAvatar(
                  radius: 3,
                  backgroundColor: count > 0 ? fg : Colors.transparent,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 고른 날의 기본 도시 날씨 + 옷차림 한 줄
class _WeatherCard extends StatelessWidget {
  const _WeatherCard(this.day);

  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final city = context.watch<SettingsViewModel>().homeCity;
    final weather = context.watch<WeatherViewModel>();
    final w = weather.day(city, day);
    final status = weather.statusOf(city);
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final loading = status == WeatherStatus.loading;
    final card = theme.cardTheme.color!;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          // 아직 모르는 날씨를 색으로 말하지 않는다
          colors: loading ? [card, card] : weatherTint(w),
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Tooltip(
                  message: '도시 바꾸기',
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.only(right: 12),
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: () => showCityPicker(context),
                    icon: const Icon(Icons.place_outlined, size: 20),
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(city.name),
                        const Icon(Icons.expand_more, size: 20),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    dayLabel(day),
                    textAlign: TextAlign.end,
                    style: text.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            if (loading)
              const _WeatherLoading()
            else ...[
              Row(
                children: [
                  Icon(
                    w.isForecast ? w.icon : Icons.thermostat,
                    size: 48,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_temps(w), style: text.displaySmall),
                        Text(
                          w.isForecast
                              ? '${w.label} · 강수 확률 ${w.rainChance}%'
                              : '예보 없음 · 서울 평년 기온',
                          style: text.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(dressAdvice(w), style: text.bodyLarge),
              _WeatherFallback(city),
              if (status == WeatherStatus.ready) ...[
                const SizedBox(height: 10),
                Text('날씨: Open-Meteo.com', style: text.labelSmall),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _WeatherLoading extends StatelessWidget {
  const _WeatherLoading();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 24),
    child: LoadingView(label: '날씨를 확인하는 중…'),
  );
}

/// 날씨를 못 받아 왔을 때: 무엇으로 대신했는지 + 다시 시도
class _WeatherFallback extends StatelessWidget {
  const _WeatherFallback(this.city);

  final City city;

  @override
  Widget build(BuildContext context) {
    final weather = context.watch<WeatherViewModel>();
    if (weather.statusOf(city) != WeatherStatus.error) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${city.name} 날씨를 불러오지 못해 서울 평년 기온으로 대신했어요.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          TextButton.icon(
            onPressed: () => weather.refresh(city),
            icon: const Icon(Icons.refresh),
            label: const Text('날씨 다시 불러오기'),
          ),
        ],
      ),
    );
  }
}

/// 그날의 일정마다 코디 하나씩. 일정이 없으면 '일상' 한 칸
class _DayPlans extends StatelessWidget {
  const _DayPlans({required this.day, required this.isToday});

  final DateTime day;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final plans = context.watch<PlanViewModel>().plansOn(day);
    final empty = context.watch<ItemViewModel>().lastLoaded.isEmpty;
    final text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                isToday ? '오늘의 코디' : '${day.month}월 ${day.day}일의 코디',
                style: text.titleLarge,
              ),
            ),
            TextButton.icon(
              onPressed: () => Navigator.of(
                context,
              ).push(motionRoute(context, PlanFormScreen(date: day))),
              icon: const Icon(Icons.add),
              label: const Text('일정 추가'),
            ),
          ],
        ),
        if (empty) ...[
          const SizedBox(height: 8),
          const _EmptyCloset(),
          for (final p in plans) _PlanHeader(p),
        ] else ...[
          if (plans.length > 1)
            Text(
              '일정이 ${plans.length}개라 하나씩 따로 추천해요. '
              '하나를 정하면 다른 일정도 같은 옷으로 맞출 수 있어요.',
              style: text.bodySmall,
            ),
          for (final p in plans.isEmpty ? <Plan?>[null] : plans)
            _PlanSection(
              // 날짜나 일정이 바뀌면 고르던 상태도 새로 시작한다
              key: ValueKey('${dayKey(day)}/${p?.id}'),
              day: day,
              plan: p,
            ),
        ],
      ],
    );
  }
}

/// 시각 · 제목 · 종류, 그리고 기본 도시와 다르면 그 도시의 날씨
class _PlanHeader extends StatelessWidget {
  const _PlanHeader(this.plan);

  final Plan? plan;

  @override
  Widget build(BuildContext context) {
    final p = plan;
    final settings = context.watch<SettingsViewModel>();
    final text = Theme.of(context).textTheme;
    final city = settings.cityOf(p?.city ?? '');
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 16, 4, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(p?.title ?? '일상', style: text.titleMedium),
          const SizedBox(height: 2),
          Text(
            p == null
                ? '정해 둔 일정이 없어 편한 옷차림으로 골라요.'
                : '${p.time.isEmpty ? '하루 종일' : p.time} · ${p.type}',
            style: text.bodyMedium,
          ),
          if (p != null && city.name != settings.homeCity.name) ...[
            _CityWeather(city, p.date),
            _WeatherFallback(city),
          ],
        ],
      ),
    );
  }
}

/// 다른 도시로 가는 일정의 날씨 한 줄
class _CityWeather extends StatelessWidget {
  const _CityWeather(this.city, this.day);

  final City city;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final weather = context.watch<WeatherViewModel>();
    final w = weather.day(city, day);
    final detail = weather.statusOf(city) == WeatherStatus.loading
        ? '날씨 확인 중'
        : '${_temps(w)} · ${w.isForecast ? w.label : '예보 없음(서울 평년 기온)'}';
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          const Icon(Icons.place_outlined, size: 18),
          const SizedBox(width: 4),
          Expanded(child: Text('${city.name} $detail')),
        ],
      ),
    );
  }
}

/// 일정 하나의 코디 — 정해 둔 코디가 있으면 그것을, 없으면 추천을 보여 준다.
class _PlanSection extends StatefulWidget {
  const _PlanSection({super.key, required this.day, required this.plan});

  final DateTime day;
  final Plan? plan; // null이면 일정이 없는 날

  @override
  State<_PlanSection> createState() => _PlanSectionState();
}

class _PlanSectionState extends State<_PlanSection> {
  bool _saving = false;
  bool _choosing = false; // '다시 고르기'를 눌렀는지

  Future<void> _wear(List<Item> items) async {
    final vm = context.read<PlanViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      await vm.wear(items, plan: widget.plan, day: widget.day);
      // 목록을 다시 읽을 때까지 버튼을 잠가, 일정이 두 번 생기지 않게 한다
      await vm.plansFuture.then((_) {}, onError: (_) {});
      if (mounted) setState(() => _choosing = false);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('코디를 저장하지 못했어요. 다시 시도해 주세요.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// 정해 둔 옷. 하나라도 옷장에서 사라졌으면 빈 목록
  static List<Item> _chosenOf(Plan? plan, Map<String, Item> closet) {
    final ids = plan?.outfit ?? const <String>[];
    return ids.every(closet.containsKey)
        ? [for (final id in ids) closet[id]!]
        : const [];
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [_PlanHeader(widget.plan), ..._outfit(context)],
  );

  List<Widget> _outfit(BuildContext context) {
    final plan = widget.plan;
    final vm = context.watch<ItemViewModel>();
    final planVm = context.watch<PlanViewModel>();
    final weatherVm = context.watch<WeatherViewModel>();
    final city = context.watch<SettingsViewModel>().cityOf(plan?.city ?? '');
    final weather = weatherVm.day(city, widget.day);
    final weatherReady = weatherVm.statusOf(city) != WeatherStatus.loading;
    final closet = {for (final i in vm.lastLoaded) i.id: i};
    final chosen = _chosenOf(plan, closet);
    final small = Theme.of(context).textTheme.bodySmall;

    // ① 이미 정한 코디
    if (chosen.isNotEmpty && !_choosing) {
      return [
        OutfitCard(
          label: '입기로 한 코디',
          labelIcon: Icons.check_circle,
          outfit: Outfit(
            items: chosen,
            score: 0,
            cautions: [
              if (weatherReady && weather.isForecast && weather.isWet)
                weather.isSnow
                    ? '눈 소식이 있어요. 미끄럽지 않은 신발이 좋아요'
                    : '비 소식이 있어요. 우산을 챙기세요',
            ],
          ),
          actions: [
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(minimumSize: const Size(64, 48)),
              onPressed: _saving
                  ? null
                  : () => setState(() => _choosing = true),
              icon: const Icon(Icons.refresh),
              label: const Text('다시 고르기'),
            ),
          ],
        ),
      ];
    }

    // ② 날씨를 기다리는 동안에는 엉뚱한 추천을 먼저 보여 주지 않는다
    if (!weatherReady) return const [_WeatherLoading()];

    // ③ 추천
    final outfits = recommendOutfits(
      OutfitRequest(
        closet: vm.lastLoaded,
        weather: weather,
        look: plan?.look ?? planTypes['일상']!,
        liked: {for (final i in vm.paletteItems) i.id},
        recentlyWorn: planVm.wornAround(widget.day, exceptPlan: plan?.id),
      ),
      count: 5,
    );
    // 같은 날 다른 일정에 이미 정한 코디 — 갈아입지 않는 사람을 위해 그대로 쓸 수 있게 한다
    final other = planVm
        .plansOn(widget.day)
        .where((p) => p.id != plan?.id && _chosenOf(p, closet).isNotEmpty)
        .firstOrNull;

    return [
      if (plan != null && plan.outfit.isNotEmpty && chosen.isEmpty)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
          child: Text('정해 둔 옷 중에 옷장에서 사라진 옷이 있어 다시 추천해요.', style: small),
        ),
      if (other != null)
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "같은 날 '${other.title}' 일정에 입을 옷은 되도록 빼고 골랐어요. "
                '갈아입지 않는다면 그대로 입어도 돼요.',
                style: small,
              ),
              TextButton.icon(
                onPressed: _saving
                    ? null
                    : () => _wear(_chosenOf(other, closet)),
                icon: const Icon(Icons.link),
                label: const Text('같은 옷 그대로 입기'),
              ),
            ],
          ),
        ),
      if (outfits.isEmpty)
        const _NoOutfit()
      else
        _Recommendations(
          outfits: outfits,
          saving: _saving,
          onWear: _wear,
          onKeep: chosen.isEmpty
              ? null
              : () => setState(() => _choosing = false),
        ),
    ];
  }
}

/// 추천을 한 벌씩 넘겨 본다. 몇 번째인지는 여기서만 쓰는 값이라, 넘길 때 다시 계산하지 않는다.
class _Recommendations extends StatefulWidget {
  const _Recommendations({
    required this.outfits,
    required this.saving,
    required this.onWear,
    this.onKeep,
  });

  final List<Outfit> outfits;
  final bool saving;
  final ValueChanged<List<Item>> onWear;
  final VoidCallback? onKeep; // 다시 고르다가 원래 코디로 돌아가기

  @override
  State<_Recommendations> createState() => _RecommendationsState();
}

class _RecommendationsState extends State<_Recommendations> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final saving = widget.saving;
    final total = widget.outfits.length;
    final at = _index % total; // 옷장이 바뀌어 추천 수가 줄어도 안전하게
    final outfit = widget.outfits[at];
    return AnimatedSwitcher(
      // 왜 움직이나: '다른 추천'을 눌렀을 때 옷이 정말 바뀌었다는 것을 알아차리게 한다.
      duration: reduceMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 220),
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.topCenter,
        children: [...previous, ?current],
      ),
      child: OutfitCard(
        key: ValueKey([for (final i in outfit.items) i.id].join('+')),
        label: total == 1 ? '추천 코디' : '추천 코디 ${at + 1} / $total',
        outfit: outfit,
        onFindMissing: () => context.read<HomeTab>().go(HomeTab.shop),
        actions: [
          FilledButton(
            onPressed: saving ? null : () => widget.onWear(outfit.items),
            child: Text(saving ? '저장하는 중…' : '이걸로 입기'),
          ),
          if (total > 1)
            OutlinedButton(
              style: OutlinedButton.styleFrom(minimumSize: const Size(64, 52)),
              onPressed: saving
                  ? null
                  : () => setState(() => _index = (at + 1) % total),
              child: const Text('다른 추천'),
            ),
          if (widget.onKeep != null)
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(64, 52)),
              onPressed: saving ? null : widget.onKeep,
              child: const Text('그대로 두기'),
            ),
        ],
      ),
    );
  }
}

class _EmptyCloset extends StatelessWidget {
  const _EmptyCloset();

  @override
  Widget build(BuildContext context) => _Prompt(
    title: '옷장이 비어 있어요',
    message: '사진을 찍거나 링크를 붙여 넣어 옷을 담으면, 날씨와 일정에 맞춰 골라 드려요.',
    button: '옷장으로 가기',
    onPressed: () => context.read<HomeTab>().go(HomeTab.closet),
  );
}

/// 신발만 있는 옷장처럼, 한 벌의 바탕이 될 옷이 없을 때
class _NoOutfit extends StatelessWidget {
  const _NoOutfit();

  @override
  Widget build(BuildContext context) => _Prompt(
    title: '아직 맞출 수 있는 코디가 없어요',
    message: '상의나 하의, 원피스가 하나라도 있으면 추천할 수 있어요.',
    button: '쇼핑에서 살펴보기',
    onPressed: () => context.read<HomeTab>().go(HomeTab.shop),
  );
}

class _Prompt extends StatelessWidget {
  const _Prompt({
    required this.title,
    required this.message,
    required this.button,
    required this.onPressed,
  });

  final String title;
  final String message;
  final String button;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: theme.cardTheme.color,
      borderRadius: BorderRadius.circular(28),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.checkroom, size: 44, color: theme.colorScheme.primary),
            const SizedBox(height: 12),
            Text(
              title,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 18),
            FilledButton(onPressed: onPressed, child: Text(button)),
          ],
        ),
      ),
    );
  }
}
