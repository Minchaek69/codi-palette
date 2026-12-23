// 언제 입을까요? — 옷마다 입을 날을 정해 둔다. 그날의 추천에는 이 옷이 꼭 들어간다.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/item.dart';
import '../models/plan.dart';
import '../models/weather.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/plan_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../viewmodels/weather_view_model.dart';
import 'app_style.dart';
import 'motion.dart';

/// 이 옷을 입기로 한 날 — 가까운 날부터. 지난 날은 뺀다
List<DateTime> wearDays(Item item, DateTime today) => [
  for (final d in item.wearOn)
    if (parseDay(d) case final day? when !day.isBefore(today)) day,
]..sort();

/// 옷장 목록에 붙이는 가장 가까운 입을 날 (오늘 · 내일 · 12/26). 없으면 null
String? nextWear(Item item, DateTime today) {
  final day = wearDays(item, today).firstOrNull;
  if (day == null) return null;
  return _near(day, today) ?? '${day.month}/${day.day}';
}

String? _near(DateTime day, DateTime today) => day == today
    ? '오늘'
    : day == DateTime(today.year, today.month, today.day + 1)
    ? '내일'
    : null;

/// '12/24 (목)'
String _short(DateTime d) => '${d.month}/${d.day} (${weekdayLabel(d)})';

/// 상세 화면의 '언제 입을까요?' 단추와, 정해 둔 날의 이름표(× 로 뺀다)
class WearDays extends StatelessWidget {
  const WearDays(this.item, {super.key, this.enabled = true});

  final Item item;
  final bool enabled;

  Future<void> _remove(BuildContext context, DateTime day) async {
    final messenger = ScaffoldMessenger.of(context);
    final saved = await context.read<ItemViewModel>().setWearDay(
      item.id,
      day,
      on: false,
      today: context.read<PlanViewModel>().today,
    );
    if (saved) return;
    messenger.showSnackBar(
      const SnackBar(content: Text('입을 날을 저장하지 못했어요. 다시 시도해 주세요.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final days = wearDays(item, context.watch<PlanViewModel>().today);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: inkColor,
          ),
          onPressed: enabled ? () => showWearWhen(context, item) : null,
          icon: const Icon(Icons.event_available, size: 19),
          label: const Text('언제 입을까요?'),
        ),
        if (days.isNotEmpty) ...[
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final d in days)
                InputChip(
                  label: Text('${_short(d)}에 입어요'),
                  deleteIcon: const Icon(Icons.close, size: 17),
                  deleteButtonTooltipMessage: '${_short(d)} 빼기',
                  onDeleted: enabled ? () => _remove(context, d) : null,
                ),
            ],
          ),
        ],
      ],
    );
  }
}

/// 아래에서 올라오는 날짜 고르기. 누르는 대로 바로 저장된다
Future<void> showWearWhen(BuildContext context, Item item) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: Paper.mist, // 흰 칸이 보이도록 색지 위에 둔다
      // 왜 움직이나: 보던 옷 위에 잠깐 얹힌 창이라, 내리면 닫힌다는 것을 알려 준다.
      sheetAnimationStyle: reduceMotion(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (_) => _WearWhen(item),
    );

/// StatefulWidget: 저장에 실패했는지는 이 창에서만 쓰는 값이다.
class _WearWhen extends StatefulWidget {
  const _WearWhen(this.item);

  final Item item;

  @override
  State<_WearWhen> createState() => _WearWhenState();
}

class _WearWhenState extends State<_WearWhen> {
  bool _failed = false;

  Future<void> _set(DateTime day, bool on) async {
    setState(() => _failed = false);
    final saved = await context.read<ItemViewModel>().setWearDay(
      widget.item.id,
      day,
      on: on,
      today: context.read<PlanViewModel>().today,
    );
    if (mounted) setState(() => _failed = !saved);
  }

  Future<void> _pick(DateTime today) async {
    final day = await showDatePicker(
      context: context,
      initialDate: today,
      firstDate: today,
      lastDate: DateTime(today.year + 1, today.month, today.day),
      helpText: '언제 입을까요?',
      cancelText: '취소',
      confirmText: '고르기',
    );
    if (day != null && mounted) await _set(dayOf(day), true);
  }

  @override
  Widget build(BuildContext context) {
    final item =
        context.watch<ItemViewModel>().itemOf(widget.item.id) ?? widget.item;
    final plans = context.watch<PlanViewModel>();
    final today = plans.today;
    final chosen = wearDays(item, today);
    final week = [
      for (var i = 0; i < 7; i++)
        DateTime(today.year, today.month, today.day + i),
    ];
    final far = chosen.where((d) => d.isAfter(week.last)).toList();
    final text = Theme.of(context).textTheme;
    // 큰 글씨에서는 한 줄에 하나씩
    final columns = MediaQuery.textScalerOf(context).scale(10) > 13 ? 1 : 2;
    final tiles = [
      for (final d in week)
        _DayTile(
          key: ValueKey('wear-${dayKey(d)}'),
          day: d,
          name: _near(d, today) ?? '${weekdayLabel(d)}요일',
          plans: [for (final p in plans.plansOn(d)) p.title],
          selected: chosen.contains(d),
          onTap: () => _set(d, !chosen.contains(d)),
        ),
      _PickTile(onTap: () => _pick(today)),
    ];
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '언제 입을까요?',
              style: text.headlineMedium?.copyWith(fontSize: 25),
            ),
            const SizedBox(height: 4),
            Text('고른 날의 추천에 이 옷을 꼭 넣어 드려요.', style: text.bodyMedium),
            const SizedBox(height: 16),
            for (var n = 0; n < tiles.length; n += columns)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var c = 0; c < columns; c++) ...[
                        if (c > 0) const SizedBox(width: 8),
                        Expanded(child: tiles[n + c]),
                      ],
                    ],
                  ),
                ),
              ),
            // 이번 주 밖에서 고른 날
            Wrap(
              spacing: 8,
              children: [
                for (final d in far)
                  InputChip(
                    label: Text(_short(d)),
                    selected: true,
                    deleteIconColor: Colors.white,
                    deleteIcon: const Icon(Icons.close, size: 17),
                    deleteButtonTooltipMessage: '${_short(d)} 빼기',
                    onDeleted: () => _set(d, false),
                  ),
              ],
            ),
            if (_failed)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    '저장하지 못했어요. 연결을 확인하고 다시 눌러 주세요.',
                    style: text.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 10),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('다 골랐어요'),
            ),
          ],
        ),
      ),
    );
  }
}

/// 하루 한 칸 — 날 · 기온 · 그날의 일정. 고른 날은 먹색
class _DayTile extends StatelessWidget {
  const _DayTile({
    super.key,
    required this.day,
    required this.name,
    required this.plans,
    required this.selected,
    required this.onTap,
  });

  final DateTime day;
  final String name; // 오늘 · 내일 · 금요일
  final List<String> plans;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final weather = context.watch<WeatherViewModel>();
    final City city = context.watch<SettingsViewModel>().homeCity;
    final w = weather.day(city, day);
    final loading = weather.statusOf(city) == WeatherStatus.loading;
    final theme = Theme.of(context);
    final fg = selected ? Colors.white : inkColor;
    final soft = theme.textTheme.bodySmall?.copyWith(
      color: selected ? Colors.white : theme.colorScheme.onSurfaceVariant,
    );
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? inkColor : Colors.white,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text.rich(
                          TextSpan(
                            text: name,
                            children: [
                              TextSpan(
                                text: '  ${day.month}/${day.day}',
                                style: soft,
                              ),
                            ],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: fg,
                          ),
                        ),
                      ),
                      // 예보가 아니면 날씨 그림 대신 온도계를 그린다
                      Icon(
                        loading
                            ? Icons.more_horiz
                            : w.isForecast
                            ? w.icon
                            : Icons.thermostat,
                        size: 14,
                        color: soft?.color,
                      ),
                      const SizedBox(width: 3),
                      Text(loading ? '–' : '${w.high.round()}°', style: soft),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    plans.isEmpty ? '일정 없음' : plans.join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: soft,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 이번 주가 아닌 날은 달력에서 고른다
class _PickTile extends StatelessWidget {
  const _PickTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton.icon(
    style: TextButton.styleFrom(
      foregroundColor: inkColor,
      minimumSize: const Size(48, 56),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    onPressed: onTap,
    icon: const Icon(Icons.calendar_month_outlined, size: 19),
    label: const Text('날짜 고르기'),
  );
}
