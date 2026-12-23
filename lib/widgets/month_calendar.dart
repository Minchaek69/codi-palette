// 달력 — 종이 위에 바로 그린 두 주 또는 한 달. 두 주는 기온과 일정 점만, 한 달은 정해 둔 옷 스티커를 단다.
// 일정 화면과 일정 폼의 날짜 고르기가 같이 쓴다. (패키지 없이 PageView로 만든다)
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/diary.dart';
import '../models/item.dart';
import '../models/plan.dart';
import '../models/weather.dart';
import 'collage.dart';
import 'diary_page.dart';
import 'garment.dart';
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

/// 그날이 든 주의 일요일부터 두 주 (달이 바뀌어도 이어진다)
List<DateTime> twoWeeks(DateTime day) => [
  for (var i = 0; i < 14; i++)
    DateTime(day.year, day.month, day.day - day.weekday % 7 + i),
];

/// '5°/-3°'
String tempRange(DayWeather w) => '${w.high.round()}°/${w.low.round()}°';

/// StatefulWidget: 보는 달과 펼침 상태는 이 달력만 쓰고, PageController도 여기서 정리한다.
class MonthCalendar extends StatefulWidget {
  const MonthCalendar({
    super.key,
    required this.selected,
    required this.today,
    required this.onSelect,
    required this.plansOn,
    required this.weatherOn,
    this.stickerOn,
    this.diaryOn,
    this.startSmall = false,
  });

  final DateTime selected;
  final DateTime today;
  final ValueChanged<DateTime> onSelect;
  final List<Plan> Function(DateTime day) plansOn;

  /// 예보가 아니면(isForecast == false) 달력에는 기온을 적지 않는다
  final DayWeather Function(DateTime day) weatherOn;

  /// 그날 입기로 정한 대표 옷. 없으면 일정이 있는 날에 점만 찍는다
  final Item? Function(DateTime day)? stickerOn;

  /// 그날의 코디 일기. 있으면 옷 스티커 대신 오린 전신 사진을 붙인다
  final DiaryEntry? Function(DateTime day)? diaryOn;

  /// 이번 주와 다음 주만 먼저 보여 주고, 누르면 한 달로 펼친다 (일정 화면)
  final bool startSmall;

  @override
  State<MonthCalendar> createState() => _MonthCalendarState();
}

class _MonthCalendarState extends State<MonthCalendar> {
  // 달 하나가 한 쪽: 쪽 번호 = 연도 × 12 + (월 - 1)
  static int _pageOf(DateTime d) => d.year * 12 + d.month - 1;
  static DateTime _monthOf(int page) => DateTime(page ~/ 12, page % 12 + 1);

  late int _page = _pageOf(widget.selected);
  late var _pages = PageController(initialPage: _page, keepPage: false);
  late bool _small = widget.startSmall;
  late List<DateTime> _weeks = twoWeeks(widget.selected);

  @override
  void didUpdateWidget(MonthCalendar old) {
    super.didUpdateWidget(old);
    if (dayKey(old.selected) == dayKey(widget.selected)) return;
    final page = _pageOf(widget.selected);
    if (_small) {
      // 보이는 두 주 안에서 고르면 줄이 움직이지 않는다
      if (!_weeks.contains(dayOf(widget.selected))) {
        _weeks = twoWeeks(widget.selected);
      }
      _page = page;
    } else {
      // 다른 달의 날짜가 골라지면(일정을 옮겨 저장했을 때) 그 달로 넘긴다
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _go(page);
      });
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// 두 주 ↔ 한 달. 접으면 고른 날이 든 두 주로 돌아온다
  void _fold(bool small, {int? page}) => setState(() {
    _small = small;
    _page = page ?? _pageOf(widget.selected);
    _weeks = twoWeeks(widget.selected);
    if (!small) {
      _pages.dispose();
      _pages = PageController(initialPage: _page, keepPage: false);
    }
  });

  void _go(int page) {
    if (page == _page) return;
    if (_small) return _fold(false, page: page); // 다른 달을 보려면 펼쳐야 한다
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
    if (!_small) _go(_pageOf(widget.today));
    widget.onSelect(widget.today);
  }

  /// 한 주의 높이 — 적을 것이 없는 주는 낮게, 기온 · 옷이 있는 주만 그만큼 높게
  double _rowHeight(List<DateTime?> week, TextScaler scaler) {
    final days = week.nonNulls;
    final temp = _temps && days.any((d) => widget.weatherOn(d).isForecast);
    final sticker =
        _stickers &&
        days.any(
          (d) =>
              widget.stickerOn?.call(d) != null ||
              widget.diaryOn?.call(d) != null,
        );
    final dot = days.any((d) => widget.plansOn(d).isNotEmpty);
    final h =
        18 +
        scaler.scale(14) +
        (temp ? scaler.scale(14) : 0) +
        (sticker
            ? _stickerSize + 4
            : dot
            ? 14
            : 0);
    return math.max(h, 45); // 비어 있어도 손가락으로 누를 만큼
  }

  static const _stickerSize = 44.0;

  // 한 칸에 다 넣으면 아래의 고른 날보다 달력이 먼저 보인다 → 두 주는 기온, 한 달은 옷만
  bool get _stickers => !_small;
  bool get _temps => _small || widget.stickerOn == null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final month = _monthOf(_page);
    // 칸이 좁으니 글자는 1.5배까지만 키우고, 칸 높이도 글자만큼 늘린다
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
      child: Builder(
        builder: (context) {
          final scaler = MediaQuery.textScalerOf(context);
          final cells = _small ? _weeks : monthCells(month);
          final heights = [
            for (var i = 0; i < cells.length; i += 7)
              _rowHeight(cells.sublist(i, i + 7), scaler),
          ];
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const SizedBox(width: 12),
                  Expanded(
                    child: Semantics(
                      liveRegion: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text.rich(
                          TextSpan(
                            text: '${month.month}월',
                            children: [
                              TextSpan(
                                text: ' ${month.year}',
                                style: TextStyle(
                                  fontSize: 14,
                                  letterSpacing: 0,
                                  fontWeight: FontWeight.w500,
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                          semanticsLabel: '${month.year}년 ${month.month}월',
                          style: theme.textTheme.titleLarge,
                        ),
                      ),
                    ),
                  ),
                  if (dayKey(widget.selected) != dayKey(widget.today) ||
                      _page != _pageOf(widget.today))
                    TextButton(
                      key: const Key('calendar-today'),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: _goToday,
                      child: const Text('오늘'),
                    ),
                  IconButton(
                    tooltip: '이전 달',
                    icon: const Icon(Icons.chevron_left),
                    onPressed: () => _go(_page - 1),
                  ),
                  IconButton(
                    tooltip: '다음 달',
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => _go(_page + 1),
                  ),
                ],
              ),
              const SizedBox(height: 8),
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
                // 왜 움직이나: 펼치거나 달을 넘기면 높이가 달라, 아래 일정이 갑자기 튀지 않게 잇는다.
                duration: reduceMotion(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 200),
                height: heights.fold<double>(0, (a, b) => a + b),
                child: _small
                    ? _loose(_grid(_weeks, scaler))
                    : PageView.builder(
                        controller: _pages,
                        onPageChanged: (p) => setState(() => _page = p),
                        itemBuilder: (context, page) =>
                            _loose(_grid(monthCells(_monthOf(page)), scaler)),
                      ),
              ),
              if (widget.startSmall)
                TextButton.icon(
                  key: const Key('calendar-fold'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    foregroundColor: theme.colorScheme.onSurfaceVariant,
                  ),
                  onPressed: () => _fold(!_small),
                  iconAlignment: IconAlignment.end,
                  icon: Icon(
                    _small ? Icons.expand_more : Icons.expand_less,
                    size: 20,
                  ),
                  label: Text(_small ? '한 달 보기' : '두 주만 보기'),
                ),
            ],
          );
        },
      ),
    );
  }

  /// 높이가 바뀌는 동안에도 칸 크기는 그대로 둔다
  Widget _loose(Widget child) => OverflowBox(
    alignment: Alignment.topCenter,
    minHeight: 0,
    maxHeight: double.infinity,
    child: child,
  );

  Widget _grid(List<DateTime?> cells, TextScaler scaler) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var i = 0; i < cells.length; i += 7)
        SizedBox(
          height: _rowHeight(cells.sublist(i, i + 7), scaler),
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
                          sticker: _stickers
                              ? widget.stickerOn?.call(day)
                              : null,
                          showTemp: _temps,
                          diary: _stickers ? widget.diaryOn?.call(day) : null,
                          hasDiary: widget.diaryOn?.call(day) != null,
                          stickerSize: _stickerSize,
                          // 두 주 보기는 달이 바뀔 수 있어 1일에만 달을 붙인다
                          name: _small && day.day == 1
                              ? '${day.month}/1'
                              : '${day.day}',
                          onTap: () => widget.onSelect(day),
                        ),
                ),
            ],
          ),
        ),
    ],
  );
}

/// 하루 — 날짜(고른 날은 먹색 원, 오늘은 테두리 원) · 예보 기온 · 옷 스티커나 일정 점
class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.selected,
    required this.isToday,
    required this.plans,
    required this.weather,
    required this.sticker,
    required this.diary,
    required this.hasDiary,
    required this.showTemp,
    required this.stickerSize,
    required this.name,
    required this.onTap,
  });

  final DateTime day;
  final bool selected;
  final bool isToday;
  final List<Plan> plans;
  final DayWeather weather;
  final Item? sticker;
  final DiaryEntry? diary;
  final bool hasDiary; // 두 주에서는 그림 없이 읽어 주기만 한다
  final bool showTemp;
  final double stickerSize;
  final String name; // 칸에 적는 날짜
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
        if (hasDiary) '일기 있음',
        if (hasTemp) '최고 ${weather.high.round()}도, 최저 ${weather.low.round()}도',
        if (weather.needsUmbrella) '우산 챙기기',
      ].join(', '),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Column(
          children: [
            const SizedBox(height: 2),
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
                name,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.visible,
                style: TextStyle(
                  fontSize: 15,
                  height: 1,
                  fontWeight: isToday || selected
                      ? FontWeight.w800
                      : FontWeight.w600,
                  color: selected ? scheme.onPrimary : scheme.onSurface,
                ),
              ),
            ),
            if (hasTemp && showTemp)
              SizedBox(
                height: scaler.scale(14),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    '${weather.high.round()}°',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.2,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
            // 스티커가 기온 글자에 닿지 않게 조금 띄운다
            if (diary != null || sticker != null) const SizedBox(height: 4),
            if (diary != null)
              Expanded(
                child: FittedBox(child: DiaryFigure(diary!, size: stickerSize)),
              )
            else if (sticker != null)
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    // 화면 끝의 토요일도 여백을 지키게 칸보다 작게 둔다
                    final width = math.min(stickerSize, box.maxWidth - 2);
                    return OverflowBox(
                      minWidth: width,
                      maxWidth: width,
                      child: Tilted(
                        day.day.isEven ? -8 : 7,
                        child: ItemPicture(sticker!, radius: 6),
                      ),
                    );
                  },
                ),
              )
            else if (plans.isNotEmpty)
              Row(
                key: const Key('plan-dot'),
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (final _ in plans.take(2))
                    Container(
                      width: 5,
                      height: 5,
                      margin: const EdgeInsets.fromLTRB(1.5, 4, 1.5, 0),
                      decoration: BoxDecoration(
                        color: scheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
