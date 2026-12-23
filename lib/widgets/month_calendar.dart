// 달력 — 한 달을 일요일부터 보여 주고, 날짜마다 일정 점과 예보 기온을 단다.
// 일정 화면과 일정 폼의 날짜 고르기가 같이 쓴다. (패키지 없이 PageView로 만든다)
import 'package:flutter/material.dart';

import '../models/plan.dart';
import '../models/weather.dart';
import 'motion.dart';

/// 그 달의 칸 — 일요일부터 시작하고, 다른 달 자리는 null. 길이는 늘 7의 배수다.
List<DateTime?> monthCells(DateTime month) {
  final lead = DateTime(month.year, month.month).weekday % 7; // 일요일이면 0
  final days = DateTime(month.year, month.month + 1, 0).day; // 다음 달 0일 = 말일
  final weeks = (lead + days + 6) ~/ 7;
  return [
    for (var i = 1 - lead; i <= weeks * 7 - lead; i++)
      i < 1 || i > days ? null : DateTime(month.year, month.month, i),
  ];
}

/// '5°/-3°'
String tempRange(DayWeather w) => '${w.high.round()}°/${w.low.round()}°';

class MonthCalendar extends StatefulWidget {
  const MonthCalendar({
    super.key,
    required this.selected,
    required this.today,
    required this.onSelect,
    required this.plansOn,
    required this.weatherOn,
  });

  final DateTime selected;
  final DateTime today;
  final ValueChanged<DateTime> onSelect;
  final List<Plan> Function(DateTime day) plansOn;

  /// 예보가 아니면(isForecast == false) 달력에는 기온을 적지 않는다
  final DayWeather Function(DateTime day) weatherOn;

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  // 달 하나가 한 쪽: 쪽 번호 = 연도 × 12 + (월 - 1)
  static int _pageOf(DateTime d) => d.year * 12 + d.month - 1;
  static DateTime _monthOf(int page) => DateTime(page ~/ 12, page % 12 + 1);

  late int _page = _pageOf(widget.selected);
  late final _pages = PageController(initialPage: _page, keepPage: false);

  @override
  void didUpdateWidget(MonthCalendar old) {
    super.didUpdateWidget(old);
    // 다른 달의 날짜가 골라지면(일정을 옮겨 저장했을 때) 그 달로 넘긴다
    if (dayKey(old.selected) != dayKey(widget.selected)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _go(_pageOf(widget.selected));
      });
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int page) {
    if (page == _page) return;
    if (reduceMotion(context) || (page - _page).abs() > 1) {
      _pages.jumpToPage(page);
    } else {
      // 왜 움직이나: 옆으로 밀려 앞달 · 뒷달 어느 쪽으로 갔는지 보인다.
      _pages.animateToPage(
        page,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  void _goToday() {
    _go(_pageOf(widget.today));
    widget.onSelect(widget.today);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final month = _monthOf(_page);
    // 칸이 좁으니 글자는 1.5배까지만 키우고, 칸 높이도 글자만큼 늘린다
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
      child: Builder(
        builder: (context) {
          final rowHeight = 28 + MediaQuery.textScalerOf(context).scale(28);
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: '이전 달',
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => _go(_page - 1),
                  ),
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${month.year}년 ${month.month}월',
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: '다음 달',
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => _go(_page + 1),
                  ),
                  TextButton(
                    key: const Key('calendar-today'),
                    onPressed: _goToday,
                    child: const Text('오늘'),
                  ),
                ],
              ),
              ExcludeSemantics(
                child: Row(
                  children: [
                    for (final w in const ['일', '월', '화', '수', '목', '금', '토'])
                      Expanded(
                        child: Text(
                          w,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                // 왜 움직이나: 달마다 주 수(4~6)가 달라, 아래 일정이 갑자기 튀지 않게 잇는다.
                duration: reduceMotion(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                height: rowHeight * monthCells(month).length / 7,
                child: PageView.builder(
                  controller: _pages,
                  onPageChanged: (p) => setState(() => _page = p),
                  itemBuilder: (context, page) => OverflowBox(
                    alignment: Alignment.topCenter,
                    minHeight: 0,
                    maxHeight: double.infinity,
                    child: _monthGrid(_monthOf(page), rowHeight),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _monthGrid(DateTime month, double rowHeight) {
    final cells = monthCells(month);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < cells.length; i += 7)
          SizedBox(
            height: rowHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final day in cells.sublist(i, i + 7))
                  Expanded(
                    child: day == null
                        ? const SizedBox.shrink()
                        : _DayCell(
                            day: day,
                            selected: dayKey(day) == dayKey(widget.selected),
                            isToday: dayKey(day) == dayKey(widget.today),
                            plans: widget.plansOn(day),
                            weather: widget.weatherOn(day),
                            onTap: () => widget.onSelect(day),
                          ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// 하루 — 날짜(고른 날은 채운 원, 오늘은 테두리 원) · 예보 기온 · 일정 점
class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selected,
    required this.isToday,
    required this.plans,
    required this.weather,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final bool isToday;
  final List<Plan> plans;
  final DayWeather weather;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final scaler = MediaQuery.textScalerOf(context);
    final hasTemp = weather.isForecast;
    return Semantics(
      key: ValueKey('day-${dayKey(day)}'),
      container: true,
      button: true,
      selected: selected,
      excludeSemantics: true,
      onTap: onTap,
      label: [
        dayLabel(day),
        if (isToday) '오늘',
        plans.isEmpty
            ? '일정 없음'
            : '일정 ${plans.length}개: ${plans.map((p) => p.title).join(', ')}',
        if (hasTemp) '최고 ${weather.high.round()}도, 최저 ${weather.low.round()}도',
      ].join(', '),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 14 + scaler.scale(14),
              height: 14 + scaler.scale(14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? scheme.primary : null,
                border: isToday
                    ? Border.all(color: scheme.primary, width: 1.5)
                    : null,
              ),
              child: Text(
                '${day.day}',
                style: TextStyle(
                  fontSize: 14,
                  height: 1,
                  fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? scheme.onPrimary : scheme.onSurface,
                ),
              ),
            ),
            SizedBox(
              height: scaler.scale(14),
              child: hasTemp
                  ? FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        tempRange(weather),
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.2,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    )
                  : null,
            ),
            SizedBox(
              height: 6,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final _ in plans.take(2))
                    Container(
                      width: 5,
                      height: 5,
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
