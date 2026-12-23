// 화면 — 오늘: 그날의 날씨와 일정에 맞춰 고른 옷을 종이 위에 크게 붙여 보여 준다.
//   날씨(WeatherViewModel) + 일정(PlanViewModel) + 옷장(ItemViewModel) → recommendOutfits
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/catalog.dart';
import '../data/catalog_items.dart';
import '../logic/buy_look.dart';
import '../logic/josa.dart';
import '../logic/dress.dart';
import '../logic/outfit.dart';
import '../logic/share.dart';
import '../logic/swap.dart';
import '../logic/taste.dart';
import '../logic/wear_log.dart';
import '../logic/wearer.dart';
import '../models/item.dart';
import '../models/my_style.dart';
import '../models/plan.dart';
import '../models/weather.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/plan_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../viewmodels/weather_view_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_style.dart';
import '../widgets/buy_notes.dart';
import '../widgets/city_picker.dart';
import '../widgets/collage.dart';
import '../widgets/look_tools.dart';
import '../widgets/motion.dart';
import '../widgets/outfit_card.dart';
import '../widgets/paper_bits.dart' show NameText, keepWords;
import '../widgets/pill_switch.dart';
import '../widgets/state_views.dart';
import 'home_shell.dart';
import 'my_style_screen.dart';
import 'plan_form_screen.dart';
import 'share_screen.dart';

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

  /// 날씨 · 옷장 · 일정을 다시 읽는다. 다 읽을 때까지 당긴 표시가 남는다
  Future<void> _refreshAll(DateTime day) async {
    final settings = context.read<SettingsViewModel>();
    final weather = context.read<WeatherViewModel>();
    final items = context.read<ItemViewModel>();
    final plans = context.read<PlanViewModel>();
    // 같은 도시를 두 번 묻지 않게 이름으로 모은다
    final names = {
      settings.homeCity.name,
      for (final p in plans.plansOn(day)) settings.cityOf(p.city).name,
    };
    for (final n in names) {
      weather.refresh(City.byName(n));
    }
    reloadAll(context);
    // 실패는 화면의 오류 안내가 말한다
    await items.itemsFuture.then((_) {}, onError: (_) {});
    await plans.plansFuture.then((_) {}, onError: (_) {});
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    final plans = context.watch<PlanViewModel>();
    final today = plans.today;
    // 자정이 지나 고른 날이 어제가 됐으면 오늘로 돌아온다
    final day = _picked == null || _picked!.isBefore(today) ? today : _picked!;
    final city = context.watch<SettingsViewModel>().homeCity;
    final weather = context.watch<WeatherViewModel>();
    final side = _wide(context) ? _wideSide(context) : sideOf(context);

    // 아직 모르는 날씨를 바탕색으로 말하지 않는다
    final paper = weather.statusOf(city) == WeatherStatus.loading
        ? Paper.mist
        : weatherPaper(weather.day(city, day));
    // 아래 탭의 뒷면도 같은 색이 되게 알린다 (그리는 중에는 바꿀 수 없어 한 프레임 뒤에)
    final tab = context.read<HomeTab>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (tab.alive) tab.todayPaper.value = paper;
    });

    return Scaffold(
      backgroundColor: paper,
      appBar: AppBar(
        toolbarHeight: 52,
        title: Text(
          dayLabel(day),
          style: Theme.of(context).textTheme.titleSmall,
        ),
        actions: [
          Tooltip(
            message: '도시 바꾸기',
            child: TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              onPressed: () => showCityPicker(context),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(city.name),
                  const Icon(Icons.expand_more, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: const AppDrawer(),
      body: LayoutBuilder(
        builder: (context, box) => RefreshIndicator(
          // 왜 움직이나: 당긴 만큼 내려오는 표시라, 다시 읽는 중인지 끝났는지 알 수 있다.
          semanticsLabel: '새로고침',
          color: inkColor,
          backgroundColor: Colors.white,
          onRefresh: () => _refreshAll(day),
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              side - _bleed(context),
              0,
              side - _bleed(context),
              bottomOf(context),
            ),
            child: FutureBuilder<List<Item>>(
              future: vm.itemsFuture,
              builder: (context, closet) => FutureBuilder<List<Plan>>(
                future: plans.plansFuture,
                builder: (context, planned) {
                  bool waiting(AsyncSnapshot<Object?> s) =>
                      s.connectionState != ConnectionState.done && !s.hasData;
                  final error = closet.error ?? planned.error;
                  // 저장 뒤 다시 읽는 동안에는 보던 내용을 그대로 둔다
                  final notice = waiting(closet) || waiting(planned)
                      ? const _Waiting('옷장과 일정을 불러오는 중…')
                      : error != null
                      ? ErrorView(
                          message: '$error',
                          onRetry: () => reloadAll(context),
                        )
                      : null;
                  return _DayPage(
                    day: day,
                    taste: context.watch<SettingsViewModel>().myStyle,
                    looks: notice == null ? _looksOf(context, day) : const [],
                    notice: notice,
                    // 아래 탭 위까지, 스크롤 없이 보이는 높이
                    room:
                        box.maxHeight -
                        MediaQuery.paddingOf(context).bottom -
                        12,
                    onSelect: (d) => setState(() => _picked = d),
                    onRefresh: () => _refreshAll(day),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 넓은 창에서는 글과 단추를 왼쪽, 옷을 오른쪽에 나란히 둔다
bool _wide(BuildContext context) => MediaQuery.sizeOf(context).width >= 840;
double _wideSide(BuildContext context) =>
    math.max(24, (MediaQuery.sizeOf(context).width - 1080) / 2);

/// 좁은 폰에서도 요일 칸이 44px이 되도록 7일 줄만 바깥으로 더 넓히는 폭
double _bleed(BuildContext context) =>
    MediaQuery.sizeOf(context).width < 360 ? 12 : 0;

/// 일정 하나에 입을 옷 — 정해 둔 옷과 추천. 추천은 화면에 나올 때 한 번만 계산한다.
class _Look {
  _Look({
    required this.plan,
    required this.city,
    required this.weather,
    required this.look,
    required this.place,
    required this.status,
    required this.chosen,
    required this._ask,
    this.reserved = const [],
    this.leftOut = const [],
    this.twin,
    this.twinOutfit = const [],
  });

  final Plan? plan; // null이면 일정이 없는 날
  final City city;
  final DayWeather weather;
  final String look; // 그날의 분위기 — 일정이 없으면 자주 가는 곳이 정한다
  final String place; // 분위기를 정한 곳 (일정이 있거나 고른 곳이 없으면 '')
  final WeatherStatus status;
  final List<Item> chosen; // 정해 둔 옷 (없거나 하나라도 사라졌으면 빈 목록)
  final Plan? twin; // 같은 날 이미 옷을 정한 다른 일정
  final List<Item> twinOutfit;
  final List<Item> reserved; // 이날 입기로 해 둔 옷 — 추천에 꼭 넣는다
  final List<Item> leftOut; // 이날 입기로 했지만 자리가 겹쳐 뺀 옷
  final OutfitRequest Function() _ask; // 추천할 때 한 번만 묻는다

  String get id => plan?.id ?? '';
  bool get ready => status != WeatherStatus.loading;
  late final request = _ask();
  // 섞을 때마다 위아래뿐 아니라 겉옷과 신발도 돌아가며 바뀐다
  late final outfits = recommendOutfits(request, count: 6, vary: true);
  late final buys = outfitsToBuy(request, catalogItems);
}

/// [day]에 입기로 해 둔 옷을 자리마다 하나씩. 겹치면 옷장에 나중에 넣은 옷을 쓴다.
/// 원피스는 상의 · 하의 자리를 모두 맡는다. 자리를 내준 옷은 leftOut에 담는다
({List<Item> use, List<Item> leftOut}) reservedOn(
  List<Item> closet,
  DateTime day,
) {
  final all = [
    for (final i in closet)
      if (i.wearOn.contains(dayKey(day)) && itemCategories.contains(i.category))
        i,
  ];
  final use = <Item>[];
  for (final i in all) {
    bool clash(String a, String b) =>
        a == b || (a == '원피스' && (b == '상의' || b == '하의'));
    use
      ..removeWhere(
        (o) => clash(o.category, i.category) || clash(i.category, o.category),
      )
      ..add(i);
  }
  return (
    use: use,
    leftOut: [
      for (final i in all)
        if (!use.contains(i)) i,
    ],
  );
}

/// 그날의 일정마다 하나씩. 일정이 없으면 '일상' 하나
List<_Look> _looksOf(BuildContext context, DateTime day) {
  final vm = context.read<ItemViewModel>();
  final planVm = context.read<PlanViewModel>();
  final settings = context.read<SettingsViewModel>();
  final weatherVm = context.read<WeatherViewModel>();
  final closet = {for (final i in vm.lastLoaded) i.id: i};
  final plans = planVm.plansOn(day);

  List<Item> chosenOf(Plan? p) {
    final ids = p?.outfit ?? const <String>[];
    return ids.every(closet.containsKey)
        ? [for (final id in ids) closet[id]!]
        : const [];
  }

  final kept = reservedOn(vm.lastLoaded, day);
  final taste = settings.myStyle;
  final free = freeDayLook(taste, day);
  final looks = <_Look>[];
  for (final p in plans.isEmpty ? <Plan?>[null] : plans) {
    final city = settings.cityOf(p?.city ?? '');
    final weather = weatherVm.day(city, day);
    // 갈아입지 않는 사람을 위해, 같은 날 다른 일정에 정한 옷도 알려 준다
    final twin = plans
        .where((o) => o.id != p?.id && chosenOf(o).isNotEmpty)
        .firstOrNull;
    final before = [...looks];
    looks.add(
      _Look(
        plan: p,
        city: city,
        weather: weather,
        look: p?.look ?? free.look,
        place: p == null ? free.place : '',
        status: weatherVm.statusOf(city),
        chosen: chosenOf(p),
        twin: twin,
        twinOutfit: chosenOf(twin),
        reserved: kept.use,
        leftOut: kept.leftOut,
        ask: () => OutfitRequest(
          // 세탁 중인 옷은 빼고, 드레스코드가 있으면 그 안에서 고른다
          closet: dressCloset(
            wearableOn(vm.lastLoaded, day),
            p?.dress ?? '',
            wear: wearFor(taste, vm.lastLoaded),
          ),
          weather: weather,
          look: p?.look ?? free.look,
          taste: taste,
          free: p == null,
          liked: {for (final i in vm.paletteItems) i.id},
          fixed: kept.use,
          recentlyWorn: {
            ...planVm.wornAround(day, exceptPlan: p?.id),
            // 앞 일정의 첫 추천과 겉옷 · 윗옷이 똑같이 시작하지 않게 뒤로 미룬다
            for (final l in before)
              if (l.chosen.isEmpty && l.ready)
                for (final i in l.outfits.firstOrNull?.items ?? const <Item>[])
                  if (const {'아우터', '상의', '원피스'}.contains(i.category)) i.id,
          },
        ),
      ),
    );
  }
  return looks;
}

/// '오늘 낮 5도,\n롱코트 입는 날' — 날씨와 지금 보이는 옷을 말로 옮긴다. 모르는 날씨는 말하지 않는다.
String dayHeadline({
  required DateTime day,
  required DateTime today,
  DayWeather? weather,
  Item? lead,
  String city = '', // 다른 도시로 가는 날이면 그 도시 이름
}) {
  final tomorrow = DateTime(today.year, today.month, today.day + 1);
  final when = day == today
      ? '오늘'
      : day == tomorrow
      ? '내일'
      : '${weekdayLabel(day)}요일';
  final w = weather;
  final high = w?.high.round() ?? 0;
  final first = w == null
      ? '$when은'
      : w.code >= 51 && w.isForecast
      ? '${city.isEmpty ? '' : '$city, '}${w.isSnow ? '눈' : '비'} 오는 $when,'
      : '${city.isEmpty ? when : josa(city, '은', '는')} 낮 '
            '${high < 0 ? '영하 ${-high}' : '$high'}도${w.isForecast ? '' : '쯤'},';
  if (lead == null || w == null) return '$first\n뭐 입지?';
  // 이름의 마지막 말이 옷 종류다(블랙 롱코트 → 롱코트). 너무 길면 종류로 부른다
  final word = lead.name.trim().split(' ').last;
  final kind = word.isEmpty || word.length > 6 ? lead.category : word;
  return '$first\n$kind 입는 날';
}

String _temps(DayWeather w) => '${w.high.round()}° / ${w.low.round()}°';

/// 하루치 화면. StatefulWidget: 몇 번째 추천을 보는지 · 저장 중인지는 여기서만 쓴다.
/// 제목과 옷이 같은 추천을 가리키도록 일정마다가 아니라 한곳에 모아 둔다.
class _DayPage extends StatefulWidget {
  const _DayPage({
    required this.day,
    required this.taste,
    required this.looks,
    required this.notice,
    required this.room,
    required this.onSelect,
    required this.onRefresh,
  });

  final DateTime day;
  final MyStyle taste;
  final List<_Look> looks;
  final Widget? notice; // 옷장 · 일정을 읽는 중이거나 읽지 못했을 때
  final double room; // 스크롤 없이 보이는 높이
  final ValueChanged<DateTime> onSelect;
  final VoidCallback onRefresh;

  @override
  State<_DayPage> createState() => _DayPageState();
}

class _DayPageState extends State<_DayPage> {
  // 모두 일정 id를 열쇠로 쓴다 (일정이 없는 날은 '')
  final _turn = <String, int>{};
  final _swapped = <String, List<Item>>{}; // 한 가지라도 직접 바꾼 코디
  final _saving = <String>{};
  bool _toBuy = false; // '새 옷으로'를 보는 중인지
  final _ways = <String, int>{}; // 새 옷마다 가진 옷과 만들 수 있는 코디 수 (한 번만 센다)

  @override
  void didUpdateWidget(_DayPage old) {
    super.didUpdateWidget(old);
    // 날짜가 바뀌면 고르던 상태도 새로 시작한다
    if (old.day != widget.day) {
      _turn.clear();
      _swapped.clear();
      _saving.clear();
      _ways.clear();
    }
    // 내 스타일을 바꾸고 돌아오면 가장 알맞은 첫 추천부터 보여 준다
    if (old.taste.copyWith(disliked: const []) !=
        widget.taste.copyWith(disliked: const [])) {
      _turn.clear();
      _swapped.clear();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Scrollable.maybeOf(context)?.position.jumpTo(0);
      });
    }
  }

  /// 지금 보이는 추천의 번호. 옷장이 바뀌어 추천 수가 줄어도 안전하게
  int _at(_Look l) => (_turn[l.id] ?? 0) % (_toBuy ? l.buys : l.outfits).length;

  List<Item> _shown(_Look l) => _toBuy && l.ready && l.buys.isNotEmpty
      ? l.buys[_at(l)].items
      : l.chosen.isNotEmpty
      ? l.chosen
      : _mineOf(l) != null
      ? _mineOf(l)!
      : l.ready && l.outfits.isNotEmpty
      ? l.outfits[_at(l)].items
      : const [];

  /// 직접 바꿔 둔 코디. 그 사이 옷장에서 사라진 옷이 있으면 쓰지 않는다
  List<Item>? _mineOf(_Look l) {
    final mine = _swapped[l.id];
    if (mine == null) return null;
    final have = {
      for (final i in context.read<ItemViewModel>().lastLoaded) i.id,
    };
    return mine.every((i) => have.contains(i.id)) ? mine : null;
  }

  /// 누른 옷만 옷장의 다른 옷으로. 고정한 코디면 바꾼 대로 다시 고정한다
  Future<void> _swap(_Look l, List<Item> items, Item old) async {
    final next = await showSwapSheet(
      context,
      request: l.request,
      closet: wearableOn(context.read<ItemViewModel>().lastLoaded, widget.day),
      items: items,
      old: old,
    );
    if (next == null || !mounted) return;
    final mine = swapped(items, old, next);
    if (l.chosen.isNotEmpty) return _wear(l, mine);
    setState(() => _swapped[l.id] = mine);
  }

  /// 이 코디로 고정한다 — 일정에 저장되어 앱을 껐다 켜도 그대로다
  Future<void> _wear(_Look look, List<Item> items) => _write(
    look,
    (vm) => vm.wear(items, plan: look.plan, day: widget.day),
    failed: '코디를 저장하지 못했어요. 다시 시도해 주세요.',
  );

  /// 고정을 푼다 — 일정은 두고 정한 옷만 비운다.
  /// 옷을 고정하느라 저절로 생긴 '일상' 일정이면 그 일정도 함께 치운다
  Future<void> _unpin(_Look look) {
    final plan = look.plan!;
    final auto =
        plan.title == '일상' &&
        plan.type == '일상' &&
        plan.time.isEmpty &&
        plan.city.isEmpty &&
        plan.note.isEmpty;
    return _write(
      look,
      (vm) => auto
          ? vm.delete(plan.id)
          : vm.save(plan.copyWith(outfit: const []), isNew: false),
      failed: '고정을 풀지 못했어요. 다시 시도해 주세요.',
    );
  }

  Future<void> _write(
    _Look look,
    Future<Object?> Function(PlanViewModel vm) write, {
    required String failed,
  }) async {
    final vm = context.read<PlanViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    if (_saving.contains(look.id)) return; // 화면이 바뀌기 전의 두 번째 누름
    messenger.removeCurrentSnackBar(); // 별로예요 안내가 남아 단추를 가리지 않게
    setState(() => _saving.add(look.id));
    try {
      await write(vm);
      // 목록을 다시 읽을 때까지 버튼을 잠가, 일정이 두 번 생기지 않게 한다
      await vm.plansFuture.then((_) {}, onError: (_) {});
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
    } finally {
      if (mounted) setState(() => _saving.remove(look.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final home = context.watch<SettingsViewModel>().homeCity;
    final weather = context.watch<WeatherViewModel>();
    final text = Theme.of(context).textTheme;
    final looks = widget.looks;
    // 옷을 보여 준 뒤에만 한 번 권한다. 낮은 화면에서는 옷 자리를 줄이지 않게 단추 아래로 내린다
    final invite =
        context.watch<SettingsViewModel>().inviteStyle &&
        looks.any((l) => l.ready && l.outfits.isNotEmpty);
    final parts = widget.notice != null
        ? [
            _Part(before: [widget.notice!]),
          ]
        : context.watch<ItemViewModel>().lastLoaded.isEmpty
        ? [_emptyCloset(looks)]
        : [
            for (final (n, l) in looks.indexed)
              _part(l, n, home, invite: invite && n == 0),
          ];

    final head = [
      _pad(_headline(home, weather)),
      const SizedBox(height: 6),
      _pad(_WeatherLine(home, widget.day)),
      const SizedBox(height: 10),
      _WeekStrip(
        today: context.watch<PlanViewModel>().today,
        selected: widget.day,
        onSelect: widget.onSelect,
      ),
      const SizedBox(height: 8),
      // 옷장이 비었을 때는 옷부터 담게 하고, 날씨를 기다리는 동안에는 고를 것이 없다
      if (looks.any((l) => l.ready) &&
          context.watch<ItemViewModel>().lastLoaded.isNotEmpty) ...[
        _pad(
          Align(
            alignment: Alignment.centerLeft,
            child: PillSwitch(
              labels: const ('내 옷으로', '새 옷으로'),
              width: 92,
              second: _toBuy,
              onChanged: (v) => setState(() {
                _toBuy = v;
                _turn.clear();
                _swapped.clear();
              }),
            ),
          ),
        ),
        const SizedBox(height: 10),
      ],
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (n, p) in parts.indexed) ...[
          if (n > 0) const SizedBox(height: 40),
          _wide(context)
              ? _twoColumns(p, n == 0 ? head : const [])
              : _oneColumn(p, n == 0 ? head : const []),
        ],
        const SizedBox(height: 16),
        _pad(
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (widget.notice == null)
                _WhitePill(
                  icon: Icons.add,
                  label: '일정 추가',
                  onPressed: () => Navigator.of(context).push(
                    motionRoute(context, PlanFormScreen(date: widget.day)),
                  ),
                ),
              // 당기기 어려운 마우스 · 화면 읽기 사용자도 다시 읽을 수 있게 글자로도 둔다
              TextButton(
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                onPressed: widget.onRefresh,
                child: const Text('새로고침'),
              ),
              if (weather.statusOf(home) == WeatherStatus.ready)
                Text('날씨: Open-Meteo.com', style: text.labelSmall),
            ],
          ),
        ),
      ],
    );
  }

  Widget _pad(Widget child) => Padding(
    padding: EdgeInsets.symmetric(horizontal: _bleed(context)),
    child: child,
  );

  Widget _headline(City home, WeatherViewModel weather) {
    final first = widget.looks.firstOrNull;
    final city = first?.city ?? home;
    final style = Theme.of(context).textTheme.displaySmall;
    // 낮은 화면에서는 제목을 조금 줄여 옷과 단추에 자리를 준다
    final size = widget.room < 520 ? 28.0 : 32.0;
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.3, // 큰 글자라 여기까지만 더 키운다
      child: Semantics(
        header: true,
        child: Text(
          dayHeadline(
            day: widget.day,
            today: context.watch<PlanViewModel>().today,
            weather: weather.statusOf(city) == WeatherStatus.loading
                ? null
                : weather.day(city, widget.day),
            lead: first == null ? null : leadItem(_shown(first)),
            city: city.name == home.name ? '' : city.name,
          ),
          style: style?.copyWith(fontSize: size, height: 1.16),
        ),
      ),
    );
  }

  /// 폰: 제목 → 옷 → 단추 → 글. 첫 부분([head]가 있는 곳)은 단추까지 탭 위에 다 보이게
  /// 옷이 남는 높이를 갖는다. 글자가 아주 크면 옷은 200px까지만 줄고 화면이 길어진다.
  Widget _oneColumn(_Part p, List<Widget> head) {
    final fold = [
      ...head,
      for (final w in p.before) _pad(w),
      if (p.stage != null)
        // Expanded가 남는 높이로 늘린다. 200은 가장 작을 때의 높이
        Expanded(child: SizedBox(height: 200, child: p.stage)),
      if (p.actions.isNotEmpty) const SizedBox(height: 10),
      for (final w in p.actions) _pad(w),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 옷이 없으면(기다리는 중 · 오류) 늘릴 것도 없다
        if (p.stage == null)
          ...fold
        else
          ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: head.isEmpty ? 440 : math.min(widget.room, 760),
            ),
            child: IntrinsicHeight(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: fold,
              ),
            ),
          ),
        if (p.notes.isNotEmpty) const SizedBox(height: 18),
        for (final w in p.notes) _pad(w),
      ],
    );
  }

  /// 넓은 창: 왼쪽에 제목 · 단추 · 글, 오른쪽에 큰 옷
  Widget _twoColumns(_Part p, List<Widget> head) {
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ...head,
        ...p.before,
        const SizedBox(height: 8),
        ...p.actions,
        const SizedBox(height: 18),
        ...p.notes,
      ],
    );
    if (p.stage == null) return words;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 5, child: words),
        const SizedBox(width: 40),
        Expanded(
          flex: 6,
          child: Padding(
            padding: const EdgeInsets.only(top: 12), // 이름표가 위에 붙지 않게
            child: SizedBox(
              height: (widget.room - 24).clamp(260, 600),
              child: p.stage,
            ),
          ),
        ),
      ],
    );
  }

  /// 옷장이 비었어도 그날 일정은 보여 준다
  _Part _emptyCloset(List<_Look> looks) => _prompt(
    title: '옷장이 비어 있어요',
    message: '사진을 찍거나 링크를 붙여 넣어 옷을 담으면, 날씨와 일정에 맞춰 골라 드려요.',
    button: '옷장으로 가기',
    tab: HomeTab.closet,
    before: [
      for (final l in looks)
        if (l.plan != null) _PlanHeader(l.plan!),
    ],
  );

  /// 보여 줄 내 옷이 없을 때 — 도감의 옷 사진을 '예시'라고 적어 붙이고 다음 할 일을 알려 준다
  _Part _prompt({
    required String title,
    required String message,
    required String button,
    int tab = HomeTab.closet,
    VoidCallback? onPressed, // 없으면 그 탭으로 간다
    List<Widget> before = const [],
    List<Widget> notes = const [],
  }) {
    void go() =>
        onPressed == null ? context.read<HomeTab>().go(tab) : onPressed();
    return _Part(
      before: before,
      stage: _ExampleOutfit(onTap: go),
      actions: [
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(message),
        const SizedBox(height: 12),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(64, 56)),
          onPressed: go,
          child: Text(button),
        ),
      ],
      notes: notes,
    );
  }

  /// 일정 하나의 옷 · 단추 · 글. [n]은 그날의 몇 번째 일정인지
  _Part _part(_Look l, int n, City home, {bool invite = false}) {
    final plan = l.plan;
    final saving = _saving.contains(l.id);
    final small = Theme.of(context).textTheme.bodySmall;
    // 둘째부터는 위에 제목을 크게 적으니 이름표에는 시각만 남긴다
    final tag = plan == null
        ? '일상'
        : [
            if (plan.time.isNotEmpty) plan.time,
            if (n == 0) plan.title,
          ].join(' ');
    final about = plan == null
        ? l.place.isEmpty
              ? '정해 둔 일정이 없어 편한 옷차림으로 골라요'
              : '일정이 없어 ${l.place}에 어울리게'
        : [
            if (plan.time.isEmpty) '하루 종일',
            plan.type,
            if (plan.mood.isNotEmpty) plan.mood,
            if (plan.dress.isNotEmpty) '드레스코드 ${plan.dress}',
          ].join(' · ');
    final before = [
      if (n == 1)
        Padding(
          padding: const EdgeInsets.only(bottom: 20),
          child: Text(
            '일정이 ${widget.looks.length}개라 하나씩 따로 추천해요. '
            '하나를 정하면 다른 일정도 같은 옷으로 맞출 수 있어요.',
            style: small,
          ),
        ),
      if (plan != null && n > 0) _PlanHeader(plan),
      if (l.city.name != home.name) _CityWeather(l),
    ];

    if (_toBuy && l.ready) return _buyPart(l, before, about);

    // ① 고정한 코디
    if (l.chosen.isNotEmpty) {
      final w = l.weather;
      final outfit = Outfit(
        items: l.chosen,
        score: 0,
        cautions: [
          if (l.ready && w.isForecast && w.isWet)
            w.isSnow ? '눈 소식이 있어요. 미끄럽지 않은 신발이 좋아요' : '비 소식이 있어요. 우산을 챙기세요',
          // 고정한 뒤에 입을 날을 정한 옷은 고정을 풀어야 들어간다
          for (final i in l.reserved)
            if (!l.chosen.any((c) => c.id == i.id))
              '이날 입기로 한 ${josa(i.name, '은', '는')} 여기 없어요. 고정을 풀면 넣어 골라 드려요',
        ],
      );
      return _Part(
        before: before,
        stage: OutfitCard(
          outfit: outfit,
          tag: tag,
          chosen: true,
          onTap: saving ? null : (i) => _swap(l, l.chosen, i),
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(64, 56)),
            onPressed: () => showShareSheet(
              context,
              Shared(ShareKind.look, day: widget.day, items: l.chosen),
            ),
            child: const Text('이 코디 보내기'),
          ),
          Align(
            child: TextButton.icon(
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.only(right: 12),
              ),
              onPressed: saving ? null : () => _unpin(l),
              icon: const Icon(Icons.lock_open, size: 18),
              label: const Text('고정 풀기'),
            ),
          ),
        ],
        notes: [
          OutfitNotes(
            outfit,
            caption: _bound(context, about),
            advice: l.ready ? dressAdvice(w) : null,
          ),
        ],
      );
    }

    // ② 날씨를 기다리는 동안에는 엉뚱한 추천을 먼저 보여 주지 않는다
    if (!l.ready) {
      return _Part(before: [...before, const _Waiting('날씨에 맞는 옷을 고르는 중…')]);
    }

    // ③ 추천
    if (plan != null && plan.outfit.isNotEmpty) {
      before.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text('정해 둔 옷 중에 옷장에서 사라진 옷이 있어 다시 추천해요.', style: small),
        ),
      );
    }
    final twin = [
      if (l.twin != null) ...[
        Text(
          "같은 날 '${l.twin!.title}' 일정에 입을 옷은 되도록 빼고 골랐어요. "
          '갈아입지 않는다면 그대로 입어도 돼요.',
          style: small,
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: _WhitePill(
            icon: Icons.link,
            label: '같은 옷 그대로 입기',
            onPressed: saving ? null : () => _wear(l, l.twinOutfit),
          ),
        ),
      ],
    ];
    final total = l.outfits.length;
    // 신발만 있는 옷장처럼, 한 벌의 바탕이 될 옷이 없을 때
    if (total == 0 && widget.taste.disliked.isNotEmpty) {
      return _prompt(
        title: '보여 드릴 코디가 없어요',
        message: '별로라고 한 코디를 모두 빼고 나니 남은 것이 없어요.',
        button: '뺀 코디 다시 보기',
        onPressed: () => context.read<SettingsViewModel>().setMyStyle(
          widget.taste.copyWith(disliked: const []),
        ),
        before: before,
        notes: twin,
      );
    }
    if (total == 0) {
      return _prompt(
        title: '아직 맞출 수 있는 코디가 없어요',
        message: '상의나 하의, 원피스가 하나라도 있으면 추천할 수 있어요.',
        button: '쇼핑에서 살펴보기',
        tab: HomeTab.shop,
        before: before,
        notes: twin,
      );
    }
    final own = _mineOf(l);
    final found = own == null
        ? _withReserved(l, l.outfits[_at(l)])
        : Outfit(items: own, score: 0);
    // 내 스타일을 따른 까닭은 접어 두지 않고 바로 보여 준다
    final mine = tasteReason(found.items, widget.taste);
    final outfit = Outfit(
      items: found.items,
      score: found.score,
      off: found.off,
      reasons: [
        for (final r in found.reasons)
          if (r != mine) r,
      ],
      cautions: found.cautions,
      missing: found.missing,
    );
    final line = mine ?? (plan == null ? _styleMiss(l) : null);
    final style = plan == null ? styleOf(found.items, widget.taste) : null;
    final asks = invite ? const _StyleInvite() : null;
    final roomy = widget.room >= 600;
    final isToday = widget.day == context.watch<PlanViewModel>().today;
    return _Part(
      before: before,
      stage: OutfitCard(
        outfit: outfit,
        // 옷이 작게 놓이는 낮은 화면에서는 이름표가 옷을 덮지 않게 짧게 적는다
        tag: style == null
            ? tag
            : roomy
            ? '내 스타일 · $style'
            : style,
        onTap: (i) => _swap(l, found.items, i),
        reserved: [
          for (final i in outfit.items)
            if (l.reserved.any((r) => r.id == i.id)) i,
        ],
      ),
      actions: [
        // 낮은 화면에서는 옷 놓을 자리를 아끼려고 아래 설명으로 내린다
        if (roomy) ...[
          Text(
            '옷을 누르면 그것만 바꿀 수 있어요',
            textAlign: TextAlign.center,
            style: small,
          ),
          const SizedBox(height: 8),
        ],
        Row(
          children: [
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(64, 56)),
                onPressed: saving ? null : () => _wear(l, outfit.items),
                child: Text(
                  saving
                      ? '저장하는 중…'
                      : isToday
                      ? '오늘은 이걸로 고정'
                      : '이날은 이걸로 고정',
                ),
              ),
            ),
            const SizedBox(width: 8),
            RoundTool(
              Icons.thumb_down_outlined,
              '별로예요',
              saving ? null : () => _dislike(l, outfit.items),
            ),
            if (total > 1) ...[const SizedBox(width: 8), _shuffle(l, total)],
          ],
        ),
        if (roomy && asks != null) ...[const SizedBox(height: 10), asks],
      ],
      notes: [
        if (!roomy && asks != null) ...[asks, const SizedBox(height: 16)],
        if (line != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: NameText(
              line,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        if (!roomy) ...[
          Text('옷을 누르면 그것만 바꿀 수 있어요', style: small),
          const SizedBox(height: 6),
        ],
        OutfitNotes(
          outfit,
          caption: _bound(
            context,
            own != null
                ? '$about · 내가 바꾼 코디'
                : '$about · 추천 코디 ${total == 1 ? '' : '${_at(l) + 1} / $total'}'
                      .trim(),
          ),
          advice: dressAdvice(l.weather),
          onFindMissing: () => context.read<HomeTab>().go(HomeTab.shop),
        ),
        if (twin.isNotEmpty) const SizedBox(height: 8),
        ...twin,
      ],
    );
  }

  /// 새 옷으로 맞춘 한 벌 — 첫 벌은 모두 새 옷, 그다음은 가진 옷을 다시 쓰고 하나만 새로 산다
  _Part _buyPart(_Look l, List<Widget> before, String about) {
    final vm = context.watch<ItemViewModel>();
    final total = l.buys.length;
    if (total == 0) {
      return _Part(before: [...before, const Text('이날에 맞는 새 옷을 찾지 못했어요.')]);
    }
    final outfit = l.buys[_at(l)];
    final fresh = [
      for (final i in outfit.items)
        if (isCatalog(i)) i,
    ];
    final reused = outfit.items.length - fresh.length;
    final notYet = [
      for (final i in fresh)
        if (!vm.wishes.any((w) => w.image == i.image)) i,
    ];
    final saving = _saving.contains(l.id);
    return _Part(
      before: before,
      stage: OutfitCard(
        outfit: outfit,
        tag: reused == 0 ? '새 옷 한 벌' : '내 옷 $reused벌 + 새 옷 ${fresh.length}벌',
        fresh: reused == 0 ? const [] : fresh,
      ),
      actions: [
        Row(
          children: [
            Expanded(
              child: FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(64, 56)),
                onPressed: saving || notYet.isEmpty
                    ? null
                    : () => _wish(l, notYet),
                child: Text(
                  saving
                      ? '저장하는 중…'
                      : notYet.isEmpty
                      ? '위시 항아리에 담았어요'
                      : '새 옷 ${notYet.length}벌 위시에 담기',
                ),
              ),
            ),
            const SizedBox(width: 8),
            RoundTool(
              Icons.thumb_down_outlined,
              '별로예요',
              saving ? null : () => _dislike(l, outfit.items),
            ),
            if (total > 1) ...[const SizedBox(width: 8), _shuffle(l, total)],
          ],
        ),
      ],
      notes: [
        for (final r in outfit.reasons.take(1))
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: NameText(
              r,
              maxLines: 3,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        BuyNotes(
          outfit,
          caption: _bound(context, '$about · ${_at(l) + 1} / $total'),
          isNew: isCatalog,
          waysOf: (i) => _ways['${l.id}|${i.id}'] ??= waysOn(
            i,
            vm.lastLoaded,
            l.weather,
            l.look,
          ),
        ),
      ],
    );
  }

  // 다시 읽기(새로고침)와 헷갈리지 않게 '섞기' 그림을 쓴다
  Widget _shuffle(_Look l, int total) => RoundTool(
    Icons.shuffle,
    '다른 추천',
    _saving.contains(l.id)
        ? null
        : () => setState(() {
            _swapped.remove(l.id);
            _turn[l.id] = (_at(l) + 1) % total;
          }),
  );

  void _dislike(_Look l, List<Item> items) {
    setState(() => _swapped.remove(l.id));
    dislikeLook(context, items);
  }

  /// 새 옷을 위시 항아리에. 하나가 실패하면 남은 것만 다시 누르면 된다
  Future<void> _wish(_Look l, List<Item> fresh) async {
    final vm = context.read<ItemViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    if (_saving.contains(l.id)) return; // 화면이 바뀌기 전의 두 번째 누름
    setState(() => _saving.add(l.id));
    var said = '위시 항아리에 담았어요.';
    try {
      for (final i in fresh) {
        await vm.save(i.copyWith(id: '', owned: false), isNew: true);
      }
    } catch (_) {
      said = '다 담지 못했어요. 연결을 확인하고 다시 눌러 주세요.';
    }
    // 목록을 다시 읽을 때까지 잠가 같은 옷이 두 번 담기지 않게 한다
    await vm.itemsFuture.then((_) {}, onError: (_) {});
    messenger.showSnackBar(SnackBar(content: Text(said)));
    if (mounted) setState(() => _saving.remove(l.id));
  }
}

/// 고른 스타일의 옷이 이 코디에 없을 때 — 왜 없는지 사실대로 한 줄. 스타일을 안 골랐으면 null
String? _styleMiss(_Look l) {
  final r = l.request, looks = l.request.taste.looks;
  if (looks.isEmpty) return null;
  final word = looks.length == 1 ? styleWord(looks.first) : '고른 스타일의';
  if (l.outfits.any((o) => tasteReason(o.items, r.taste) != null)) {
    return '$word 옷은 다른 추천에 있어요';
  }
  final any = r.closet.any(
    (i) => i.owned && likesStyle(i, r.taste) && itemFit(i, r).off == 0,
  );
  return any ? '스타일보다 날씨에 먼저 맞춰 골랐어요' : '이날 입을 만한 $word 옷이 옷장에 없어요';
}

/// 글자를 키운 화면의 작은 설명 — 낱말과 '1 / 5' 가운데서 줄이 바뀌지 않게 묶는다
String _bound(BuildContext context, String text) =>
    MediaQuery.textScalerOf(context).scale(10) < 12
    ? text
    : keepWords(text.replaceAll(' / ', '\u00a0/\u00a0'));

/// 입기로 해 둔 옷은 날씨에 안 맞아도 넣되, 추천이 말하지 않은 아쉬운 점은 덧붙여 알린다
Outfit _withReserved(_Look l, Outfit o) {
  final target = targetFor(l.weather, l.look);
  return Outfit(
    items: o.items,
    score: o.score,
    off: o.off,
    reasons: o.reasons,
    missing: o.missing,
    cautions: [
      ...o.cautions,
      for (final i in l.reserved)
        if (warmthGap(i, target) != 0 &&
            !o.cautions.any((c) => c.contains(i.name)))
          '${josa(i.name, '은', '는')} 이 기온엔 '
              '${warmthGap(i, target) > 0 ? '더울' : '얇을'} 수 있어요',
      for (final i in l.leftOut) '${i.name}도 이날 입기로 했지만, 자리가 겹쳐 이번엔 뺐어요',
    ],
  );
}

/// 하루 화면의 한 덩어리 — 폰에서는 위에서 아래로, 넓은 창에서는 글과 옷을 나란히 놓는다
class _Part {
  const _Part({
    this.before = const [],
    this.stage,
    this.actions = const [],
    this.notes = const [],
  });

  final List<Widget> before; // 옷 위의 안내
  final Widget? stage; // 옷 스티커 한 벌. 크기는 놓는 곳이 정한다
  final List<Widget> actions; // 첫 화면에 꼭 보여야 하는 할 일
  final List<Widget> notes; // 천천히 읽어도 되는 글
}

/// 흰 알약 단추 — 먹색 단추 하나를 뺀 나머지 할 일
class _WhitePill extends StatelessWidget {
  const _WhitePill({
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    style: FilledButton.styleFrom(
      backgroundColor: Colors.white,
      foregroundColor: inkColor,
      minimumSize: const Size(64, 48),
    ),
    onPressed: onPressed,
    icon: Icon(icon, size: 19),
    label: Text(label),
  );
}

/// 아직 내 스타일을 고르지 않은 사람에게 한 번만 — 닫으면 다시 나오지 않는다 (메뉴에서 언제든 연다)
class _StyleInvite extends StatelessWidget {
  const _StyleInvite();

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0x8CFFFFFF),
    shape: const StadiumBorder(),
    clipBehavior: Clip.antiAlias,
    child: Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: () => Navigator.of(
              context,
            ).push(motionRoute<void>(context, const MyStyleScreen())),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Padding(
                padding: const EdgeInsets.only(left: 20),
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        '내 스타일 알려 주기',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.arrow_forward, size: 17),
                  ],
                ),
              ),
            ),
          ),
        ),
        IconButton(
          tooltip: '다음에 하기',
          onPressed: () =>
              context.read<SettingsViewModel>().dismissStyleInvite(),
          icon: const Icon(Icons.close, size: 18),
        ),
      ],
    ),
  );
}

class _Waiting extends StatelessWidget {
  const _Waiting(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 96),
    child: LoadingView(label: label),
  );
}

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
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.4, // 일곱 칸이 나란해야 해서 여기까지만 키운다
    child: Row(
      children: [
        for (var i = 0; i < 7; i++)
          Expanded(
            child: Builder(
              builder: (context) => _day(
                context,
                DateTime(today.year, today.month, today.day + i),
              ),
            ),
          ),
      ],
    ),
  );

  Widget _day(BuildContext context, DateTime d) {
    final city = context.watch<SettingsViewModel>().homeCity;
    final weather = context.watch<WeatherViewModel>();
    final w = weather.day(city, d);
    final loading = weather.statusOf(city) == WeatherStatus.loading;
    final count = context.watch<PlanViewModel>().plansOn(d).length;
    final theme = Theme.of(context);
    final on = d == selected;
    final small = theme.textTheme.labelMedium?.copyWith(
      color: on ? inkColor : theme.colorScheme.onSurfaceVariant,
    );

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
        color: on ? pickedColor : Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => onSelect(d),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
            child: Column(
              children: [
                Text(d == today ? '오늘' : weekdayLabel(d), style: small),
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Text(
                      '${d.day}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 17,
                      ),
                    ),
                    if (count > 0)
                      Positioned(
                        right: -7,
                        top: 2,
                        child: CircleAvatar(
                          radius: 2.5,
                          backgroundColor: inkColor,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                FittedBox(
                  child: Row(
                    children: [
                      // 예보가 아니면 날씨 그림 대신 온도계를 그린다
                      Icon(
                        loading
                            ? Icons.more_horiz
                            : w.isForecast
                            ? w.icon
                            : Icons.thermostat,
                        size: 13,
                        color: small?.color,
                      ),
                      const SizedBox(width: 2),
                      Text(loading ? '–' : '${w.high.round()}°', style: small),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 고른 날의 기본 도시 날씨 한 줄 — 모르면 모른다고, 대신한 값이면 대신했다고 적는다
class _WeatherLine extends StatelessWidget {
  const _WeatherLine(this.city, this.day);

  final City city;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final weather = context.watch<WeatherViewModel>();
    final text = Theme.of(context).textTheme;
    if (weather.statusOf(city) == WeatherStatus.loading) {
      return Text('날씨를 확인하는 중…', style: text.bodyMedium);
    }
    final w = weather.day(city, day);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 7,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Icon(w.isForecast ? w.icon : Icons.thermostat, size: 18),
            Text(
              _temps(w),
              style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              w.isForecast
                  ? '${w.label} · 강수 확률 ${w.rainChance}%'
                  : '예보 없음 · 서울 평년 기온',
              style: text.bodyMedium,
            ),
            // 비 오는 날 가장 자주 잊는 것이라, 아래 주의 문구까지 내리지 않아도 보이게 한다
            if (w.needsUmbrella)
              const StickerTag('우산 챙기기', icon: Icons.umbrella),
          ],
        ),
        _WeatherFallback(city),
      ],
    );
  }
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
      padding: const EdgeInsets.only(top: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${city.name} 날씨를 불러오지 못해 서울 평년 기온으로 대신했어요.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          _WhitePill(
            icon: Icons.refresh,
            label: '날씨 다시 불러오기',
            onPressed: () => weather.refresh(city),
          ),
        ],
      ),
    );
  }
}

/// 하루에 일정이 여럿일 때 일정의 큰 제목
class _PlanHeader extends StatelessWidget {
  const _PlanHeader(this.plan);

  final Plan plan;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      plan.title,
      style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontSize: 28),
    ),
  );
}

/// 다른 도시로 가는 일정의 날씨 한 줄
class _CityWeather extends StatelessWidget {
  const _CityWeather(this.look);

  final _Look look;

  @override
  Widget build(BuildContext context) {
    final w = look.weather;
    final detail = !look.ready
        ? '날씨 확인 중'
        : '${_temps(w)} · ${w.isForecast ? w.label : '예보 없음(서울 평년 기온)'}';
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.place_outlined, size: 18),
              const SizedBox(width: 4),
              Expanded(child: Text('${look.city.name} $detail')),
            ],
          ),
          _WeatherFallback(look.city),
        ],
      ),
    );
  }
}

/// 도감의 옷 사진으로 만든 예시 한 벌 — 내 옷이 아니라고 적어 둔다
class _ExampleOutfit extends StatelessWidget {
  const _ExampleOutfit({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    Item? of(String category) =>
        catalogItems.where((i) => i.category == category).firstOrNull;
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, box) => Center(
          child: SizedBox(
            width: math.min(box.maxWidth, box.maxHeight * 1.3),
            height: box.maxHeight,
            child: Stack(
              children: [
                Positioned.fill(
                  child: OutfitCollage([
                    for (final c in const ['아우터', '상의', '하의', '신발']) ?of(c),
                  ], onTap: (_) => onTap()),
                ),
                const Positioned(
                  right: 0,
                  bottom: 0,
                  child: StickerTag('예시 사진이에요', tilt: 4, light: true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
