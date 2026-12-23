// 화면 — 영감: 겉옷 · 윗옷 · 아래옷 · 신발 블록을 손으로 또는 무작위로 맞춰 보고, 오늘 옷으로 정한다.
// 사고 싶은 옷(후보)을 끼워 보거나, 마음에 든 코디 사진과 비슷한 내 옷을 블록에 올릴 수도 있다.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/photo_color.dart' show hexOf;
import '../logic/inspire.dart';
import '../models/item.dart';
import '../models/look_photo.dart';
import '../models/plan.dart';
import '../models/weather.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/look_view_model.dart';
import '../viewmodels/plan_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../viewmodels/weather_view_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_style.dart';
import '../widgets/color_match.dart';
import '../widgets/garment.dart';
import '../widgets/motion.dart';
import '../widgets/outfit_blocks.dart';
import '../widgets/photo_source.dart';
import '../widgets/state_views.dart';
import 'home_shell.dart';
import 'item_form_screen.dart';

/// StatefulWidget: 고른 블록 · 고정 · 무작위 횟수는 이 화면만 쓰는 값이라 setState로 바꾼다.
class InspireScreen extends StatefulWidget {
  const InspireScreen({super.key});

  @override
  State<InspireScreen> createState() => _InspireScreenState();
}

class _InspireScreenState extends State<InspireScreen> {
  final _random = math.Random();
  final _scroll = ScrollController();
  final Set<BlockSlot> _locked = {};
  Blocks _chosen = {}; // 손이나 무작위로 고른 옷. 고르기 전에는 첫 옷을 보여 준다
  bool _byWeather = false; // false면 마음대로
  bool _withWishes = false;
  int _spin = 0;
  bool _saving = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 쇼핑 화면에서 '블록에서 입어 보기'로 넘어온 옷
    final item = context.watch<HomeTab>().takeTryOn();
    final slot = item == null ? null : _slotOf(item);
    if (item == null || slot == null) return;
    if (!item.owned) _withWishes = true;
    _place({slot: item});
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  /// 옷이 놓일 블록. 포인트(가방 · 목도리)는 블록이 없어 null이다.
  static BlockSlot? _slotOf(Item item) => isDress(item)
      ? BlockSlot.top
      : BlockSlot.values.where((s) => s.category == item.category).firstOrNull;

  BlockOptions _optionsOf(ItemViewModel vm) =>
      blockOptions([...vm.lastLoaded, if (_withWishes) ...vm.wishes]);

  /// 옷을 블록에 놓는다. 원피스가 덮은 자리에 아래옷을 놓으면, 보이도록 윗옷도 바꾼다.
  void _place(Blocks picked) {
    _chosen = {..._chosen, ...picked};
    if (isDress(picked[BlockSlot.top])) _locked.remove(BlockSlot.bottom);
    if (picked[BlockSlot.bottom] == null) return;
    final options = _optionsOf(context.read<ItemViewModel>());
    if (!isDress(placeBlocks(options, _chosen)[BlockSlot.top])) return;
    final top = options[BlockSlot.top]!.where((i) => !isDress(i)).firstOrNull;
    if (top != null) {
      _chosen = {..._chosen, BlockSlot.top: top};
      _locked.remove(BlockSlot.top);
      return;
    }
    // 그리는 도중일 수 있어 한 프레임 뒤에 알린다
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('원피스가 아래옷 자리를 덮고 있어요. 윗옷을 담으면 함께 맞춰 볼 수 있어요.'),
        ),
      );
    });
  }

  /// 고정한 블록인지. 고정한 원피스에 덮인 아래옷 자리와, 고정한 아래옷을 덮을 원피스도 막는다.
  bool _isKept(BlockSlot slot, Item? item) {
    if (_locked.contains(slot)) return true;
    if (isDress(item)) return _locked.contains(BlockSlot.bottom);
    if (slot != BlockSlot.bottom || !_locked.contains(BlockSlot.top)) {
      return false;
    }
    final options = _optionsOf(context.read<ItemViewModel>());
    return isDress(placeBlocks(options, _chosen)[BlockSlot.top]);
  }

  void _pick(BlockSlot slot, Item? item) => setState(() {
    _chosen = {..._chosen, slot: item};
    // 원피스가 덮은 아래옷은 보이지 않으니 고정도 푼다
    if (isDress(item)) _locked.remove(BlockSlot.bottom);
  });

  void _toggleLock(BlockSlot slot) => setState(() {
    if (!_locked.remove(slot)) _locked.add(slot);
  });

  void _shuffle(BlockOptions options, Blocks now, _Today today) {
    unawaited(HapticFeedback.mediumImpact());
    setState(() {
      _chosen = shuffleBlocks(
        options: options,
        current: now,
        locked: _locked,
        random: _random,
        weightOf: _byWeather
            ? (i) => todayWeight(i, today.weather, usualLook: today.usualLook)
            : null,
      );
      _spin++;
    });
  }

  /// 후보를 켜면 고정하지 않은 자리의 첫 후보를 바로 블록에 끼워 보여 준다
  void _toggleWishes(bool on, List<Item> wishes) => setState(() {
    _withWishes = on;
    if (!on) return;
    for (final item in wishes) {
      final slot = _slotOf(item);
      if (slot == null || _isKept(slot, item)) continue;
      return _place({slot: item});
    }
  });

  void _addItem(BlockSlot slot) => Navigator.of(context).push(
    motionRoute(
      context,
      ItemFormScreen(
        // 색은 비워 둔다 → 고르지 않은 회색이 그대로 저장되지 않게
        prefill: Item(id: '', name: '', category: slot.category, hex: '#'),
      ),
    ),
  );

  Future<void> _wear(List<Item> outfit) async {
    final wishes = outfit.where((i) => !i.owned).toList();
    if (wishes.isNotEmpty) return _explainWish(wishes);

    final vm = context.read<PlanViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      // 일정을 다 읽은 뒤에 오늘 일정이 있는지 본다. 앞서 실패했으면 한 번 다시 읽는다
      try {
        await vm.plansFuture;
      } catch (_) {
        vm.load();
        await vm.plansFuture;
      }
      if (!mounted) return;
      final plans = vm.plansOn(vm.today);
      Plan? plan;
      if (plans.isNotEmpty) {
        final choice = await showModalBottomSheet<({Plan? plan})>(
          context: context,
          showDragHandle: true,
          isScrollControlled: true,
          // 왜 움직이나: 블록 위에 잠깐 얹힌 목록이라, 내리면 그만둘 수 있다는 것을 알려 준다.
          sheetAnimationStyle: reduceMotion(context)
              ? AnimationStyle.noAnimation
              : null,
          builder: (_) => _PlanSheet(plans),
        );
        if (choice == null) return;
        plan = choice.plan;
      }
      await vm.wear(outfit, plan: plan, day: vm.today);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            plan == null
                ? '오늘 입을 옷으로 정했어요.'
                : "'${plan.title}' 일정에 입을 옷으로 정했어요.",
          ),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('저장하지 못했어요. 잠시 뒤 다시 시도해 주세요.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _explainWish(List<Item> wishes) async {
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('아직 옷장에 없는 옷이에요'),
        content: Text(
          '후보: ${wishes.map((i) => i.name).join(', ')}\n\n'
          '맞춰 보기만 할 수 있고, 오늘 입을 옷으로는 정할 수 없어요. '
          '쇼핑 탭에서 살지 말지 살펴볼까요?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('닫기'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('쇼핑 탭으로'),
          ),
        ],
      ),
    );
    if (go == true && mounted) context.read<HomeTab>().go(HomeTab.shop);
  }

  Future<void> _openLook(LookPhoto look) async {
    final picked = await Navigator.of(
      context,
    ).push<Blocks>(motionRoute(context, LookScreen(look)));
    if (picked == null || !mounted) return;
    final free = {
      for (final MapEntry(key: slot, value: item) in picked.entries)
        if (!_isKept(slot, item)) slot: item,
    };
    final kept = [
      for (final s in picked.keys)
        if (_locked.contains(s)) s.label,
    ].join(' · ');
    setState(() => _place(free));
    // 블록이 보이는 맨 위로 돌아간다
    _scroll.jumpTo(0);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          free.isEmpty
              ? '고정한 블록이라 그대로 뒀어요. 고정을 풀면 올릴 수 있어요.'
              : '사진과 가장 가까운 옷을 블록에 올렸어요.'
                    '${kept.isEmpty ? '' : ' 고정한 $kept은 그대로 뒀어요.'}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    final today = _Today.of(context);
    final side = sideOf(context);

    return FutureBuilder<List<Item>>(
      future: vm.itemsFuture,
      builder: (context, snapshot) {
        final ready =
            snapshot.connectionState == ConnectionState.done &&
            !snapshot.hasError;
        final closet = snapshot.data ?? const <Item>[];
        final wishes = [
          for (final i in vm.wishes)
            if (i.category != '포인트') i, // 포인트 블록은 없다
        ];
        final nothing = closet.isEmpty && wishes.isEmpty;
        final options = _optionsOf(vm);
        final blocks = placeBlocks(options, _chosen);
        final outfit = outfitOf(blocks);
        final remarks = today.remarksFor(outfit);
        // 아래 줄에는 한 가지만: 고칠 점이 있으면 그것부터
        final summary =
            remarks.where((r) => !r.good).firstOrNull ?? remarks.firstOrNull;
        final canShuffle = BlockSlot.values.any(
          (s) => !_locked.contains(s) && options[s]!.length > 1,
        );

        return Scaffold(
          appBar: AppBar(title: const Text('영감')),
          drawer: const AppDrawer(),
          body: SingleChildScrollView(
            controller: _scroll,
            padding: EdgeInsets.fromLTRB(side, 4, side, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (snapshot.connectionState != ConnectionState.done)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 120),
                    child: LoadingView(label: '옷장을 여는 중…'),
                  )
                else if (snapshot.hasError)
                  ErrorView(
                    message: '${snapshot.error}',
                    onRetry: () => reloadAll(context),
                  )
                else if (nothing)
                  _EmptyCloset(onAdd: () => _addItem(BlockSlot.top))
                else ...[
                  SegmentedButton<bool>(
                    expandedInsets: EdgeInsets.zero,
                    showSelectedIcon: false,
                    segments: const [
                      ButtonSegment(value: false, label: Text('마음대로')),
                      ButtonSegment(value: true, label: Text('오늘 날씨에 맞게')),
                    ],
                    selected: {_byWeather},
                    onSelectionChanged: (s) =>
                        setState(() => _byWeather = s.first),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: wishes.isEmpty
                        ? ActionChip(
                            avatar: const Icon(Icons.shopping_bag_outlined),
                            label: const Text('쇼핑 후보 담으러 가기'),
                            onPressed: () =>
                                context.read<HomeTab>().go(HomeTab.shop),
                          )
                        : FilterChip(
                            label: const Text('살까 고민 중인 옷도 넣기'),
                            selected: _withWishes,
                            onSelected: (on) => _toggleWishes(on, wishes),
                          ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: ConstrainedBox(
                      // 넓은 화면에서도 한 사람처럼 보이게 폭을 묶는다
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: OutfitBlocks(
                        options: options,
                        blocks: blocks,
                        locked: _locked,
                        spin: _spin,
                        onPick: _pick,
                        onLock: _toggleLock,
                        onAdd: _addItem,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _Remarks(outfit, today),
                ],
                const SizedBox(height: 32),
                _LookSection(onOpen: _openLook),
              ],
            ),
          ),
          // 스크롤해도 늘 손닿는 곳에 둔다
          bottomNavigationBar: !ready || nothing
              ? null
              : Padding(
                  padding: EdgeInsets.fromLTRB(side, 6, side, 8),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (summary != null)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: Row(
                            children: [
                              Icon(
                                summary.good
                                    ? Icons.check_circle_outline
                                    : Icons.info_outline,
                                size: 16,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  summary.text,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ),
                            ],
                          ),
                        ),
                      Row(
                        children: [
                          Expanded(
                            flex: 5,
                            child: FilledButton.tonalIcon(
                              style: _barButton,
                              onPressed: canShuffle
                                  ? () => _shuffle(options, blocks, today)
                                  : null,
                              icon: const Icon(Icons.casino_outlined),
                              label: const Text('무작위'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 6,
                            child: FilledButton(
                              style: _barButton,
                              onPressed: _saving || outfit.isEmpty
                                  ? null
                                  : () => _wear(outfit),
                              child: Text(
                                _saving ? '정하는 중…' : '오늘 이걸로 입기',
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }

  static final _barButton = FilledButton.styleFrom(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  );
}

/// 오늘의 조건 — 기본 도시의 날씨와 평소 스타일
class _Today {
  const _Today(this.city, this.status, this.weather, this.usualLook);

  factory _Today.of(BuildContext context) {
    final city = context.watch<SettingsViewModel>().homeCity;
    final plans = context.watch<PlanViewModel>();
    final weather = context.watch<WeatherViewModel>();
    final closet = context.watch<ItemViewModel>().lastLoaded;
    return _Today(
      city,
      weather.statusOf(city),
      weather.day(city, plans.today),
      recentStyle(plans.plans, closet, plans.today).look,
    );
  }

  final City city;
  final WeatherStatus status;
  final DayWeather weather;
  final String? usualLook;

  /// 아직 불러오는 중이면 날씨 의견을 미룬다 (평년 기온으로 말했다가 바뀌지 않게)
  List<Remark> remarksFor(List<Item> outfit) => remarksOn(
    outfit,
    status == WeatherStatus.loading ? null : weather,
    usualLook: usualLook,
  );

  /// 예보가 아니면 예보가 아니라고 말한다 (평년 기온은 서울 기준)
  String get line {
    final temp = '${weather.high.round()}° / ${weather.low.round()}°';
    if (weather.isForecast) return '${city.name} · ${weather.label} · $temp';
    return switch (status) {
      WeatherStatus.loading => '${city.name} 날씨를 불러오는 중…',
      WeatherStatus.error => '날씨를 불러오지 못했어요 · 서울 평년 기온 $temp 기준',
      WeatherStatus.ready => '예보 없음 · 서울 평년 기온 $temp 기준',
    };
  }
}

/// 블록 아래의 살아 있는 의견 — 옷을 바꿀 때마다 다시 계산한다
class _Remarks extends StatelessWidget {
  const _Remarks(this.outfit, this.today);

  final List<Item> outfit;
  final _Today today;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final plans = context.watch<PlanViewModel>();
    final closet = context.watch<ItemViewModel>().lastLoaded;

    Widget row(IconData icon, String text, {Color? color, Widget? action}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 20, color: color ?? theme.colorScheme.outline),
              const SizedBox(width: 10),
              Expanded(child: Text(text)),
              ?action,
            ],
          ),
        );

    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(today.weather.isForecast ? today.weather.icon : Icons.cloud),
              const SizedBox(width: 8),
              Expanded(
                child: Text(today.line, style: theme.textTheme.titleSmall),
              ),
              if (today.status == WeatherStatus.error)
                IconButton(
                  tooltip: '날씨 다시 불러오기',
                  icon: const Icon(Icons.refresh),
                  onPressed: () =>
                      context.read<WeatherViewModel>().refresh(today.city),
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (final r in today.remarksFor(outfit))
            row(
              r.good ? Icons.check_circle_outline : Icons.info_outline,
              r.text,
              color: r.good ? theme.colorScheme.primary : null,
            ),
          const Divider(height: 20),
          FutureBuilder<List<Plan>>(
            future: plans.plansFuture,
            builder: (context, snapshot) => row(
              Icons.person_outline,
              snapshot.connectionState != ConnectionState.done
                  ? '평소 스타일을 살펴보는 중…'
                  : snapshot.hasError
                  ? '일정을 불러오지 못해 평소 스타일은 볼 수 없어요.'
                  : usualStyleLine(
                      recentStyle(snapshot.data!, closet, plans.today),
                    ),
              action:
                  snapshot.hasError &&
                      snapshot.connectionState == ConnectionState.done
                  ? IconButton(
                      tooltip: '일정 다시 불러오기',
                      icon: const Icon(Icons.refresh),
                      onPressed: () => reloadAll(context),
                    )
                  : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Theme.of(context).cardTheme.color,
      borderRadius: BorderRadius.circular(28),
    ),
    child: child,
  );
}

class _EmptyCloset extends StatelessWidget {
  const _EmptyCloset({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => _Panel(
    child: Column(
      children: [
        const SizedBox(height: 12),
        const Icon(Icons.auto_awesome_mosaic_outlined, size: 40),
        const SizedBox(height: 12),
        const Text(
          '옷장이 아직 비어 있어요.\n윗옷부터 하나 넣으면 블록으로 맞춰 볼 수 있어요.',
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add),
          label: const Text('윗옷 추가'),
        ),
      ],
    ),
  );
}

/// 오늘 일정이 있을 때 — 어느 일정에 입을지 고른다
class _PlanSheet extends StatelessWidget {
  const _PlanSheet(this.plans);

  final List<Plan> plans;

  @override
  Widget build(BuildContext context) {
    final nav = Navigator.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(
                '어느 일정에 입을까요?',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            for (final p in plans)
              ListTile(
                leading: const Icon(Icons.event_outlined),
                title: Text(p.title),
                subtitle: Text(
                  '${p.time.isEmpty ? '하루 종일' : p.time} · ${p.type}'
                  '${p.outfit.isEmpty ? '' : ' · 정해 둔 옷을 바꿔요'}',
                ),
                onTap: () => nav.pop((plan: p)),
              ),
            ListTile(
              leading: const Icon(Icons.checkroom_outlined),
              title: const Text('일정과 상관없이 입기'),
              subtitle: const Text("오늘 날짜에 '일상' 일정이 하나 생겨요"),
              onTap: () => nav.pop((plan: null)),
            ),
          ],
        ),
      ),
    );
  }
}

// ── 사진 따라 입기 ──────────────────────────────────────────

class _LookSection extends StatefulWidget {
  const _LookSection({required this.onOpen});

  final ValueChanged<LookPhoto> onOpen;

  @override
  State<_LookSection> createState() => _LookSectionState();
}

class _LookSectionState extends State<_LookSection> {
  bool _adding = false;

  Future<void> _add(String image, {String title = ''}) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _adding = true);
    try {
      final look = await context.read<LookViewModel>().add(image, title: title);
      if (mounted) widget.onOpen(look);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('사진을 저장하지 못했어요. 다시 시도해 주세요.')),
      );
    } finally {
      if (mounted) setState(() => _adding = false);
    }
  }

  Future<void> _delete(LookPhoto look) async {
    final vm = context.read<LookViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('이 사진을 지울까요?'),
        content: const Text('영감 모음에서만 사라지고, 옷장의 옷은 그대로예요.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('지우기'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await vm.delete(look.id);
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('사진을 지우지 못했어요.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LookViewModel>();
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('사진 따라 입기', style: text.titleMedium),
        const SizedBox(height: 4),
        const Text('마음에 든 코디 사진을 넣으면, 색이 가장 비슷한 내 옷을 찾아 드려요.'),
        const SizedBox(height: 12),
        if (_adding)
          const SizedBox(
            height: 48,
            child: Row(
              children: [
                SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 12),
                Expanded(child: Text('사진에서 색을 읽는 중…')),
              ],
            ),
          )
        else
          PhotoSourceBar(
            onPhoto: _add,
            onLink: (link) => _add(link.image, title: link.title),
          ),
        const SizedBox(height: 12),
        FutureBuilder<List<LookPhoto>>(
          future: vm.looksFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const SizedBox(
                height: 120,
                child: LoadingView(label: '사진을 불러오는 중…'),
              );
            }
            if (snapshot.hasError) {
              return _Panel(
                child: Row(
                  children: [
                    const Expanded(child: Text('모아 둔 사진을 불러오지 못했어요.')),
                    TextButton(onPressed: vm.load, child: const Text('다시 시도')),
                  ],
                ),
              );
            }
            final looks = snapshot.data!.reversed.toList(); // 새 사진부터
            if (looks.isEmpty) {
              return const _Panel(child: Text('아직 모아 둔 사진이 없어요.'));
            }
            return SizedBox(
              height: 200,
              child: MouseDrag(
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: looks.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, i) => _LookTile(
                    looks[i],
                    key: ValueKey(looks[i].id),
                    onOpen: () => widget.onOpen(looks[i]),
                    onDelete: () => _delete(looks[i]),
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _LookTile extends StatelessWidget {
  const _LookTile(
    this.look, {
    super.key,
    required this.onOpen,
    required this.onDelete,
  });

  final LookPhoto look;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 150,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Stack(
        fit: StackFit.expand,
        children: [
          _LookPicture(look),
          Material(
            type: MaterialType.transparency,
            child: Tooltip(
              message: '사진과 비슷한 내 옷 보기',
              child: InkWell(onTap: onOpen),
            ),
          ),
          Positioned(
            top: 2,
            right: 2,
            child: IconButton(
              tooltip: '사진 지우기',
              icon: const Icon(Icons.close, size: 18),
              style: IconButton.styleFrom(
                minimumSize: const Size.square(34),
                tapTargetSize: MaterialTapTargetSize.padded,
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.surface.withValues(alpha: 0.85),
              ),
              onPressed: onDelete,
            ),
          ),
        ],
      ),
    ),
  );
}

/// 영감 사진. ItemPhoto가 옷(Item)을 받으므로 한 번만 만들어 두고 다시 그릴 때 디코딩을 아낀다.
class _LookPicture extends StatefulWidget {
  const _LookPicture(this.look);

  final LookPhoto look;

  @override
  State<_LookPicture> createState() => _LookPictureState();
}

class _LookPictureState extends State<_LookPicture> {
  late final _item = Item(
    id: widget.look.id,
    name: widget.look.title.isEmpty ? '코디' : widget.look.title,
    category: '',
    image: widget.look.image,
  );

  @override
  Widget build(BuildContext context) => ItemPhoto(
    _item,
    fallback: ColoredBox(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: const Center(
        child: Text('사진을 열 수\n없어요', textAlign: TextAlign.center),
      ),
    ),
  );
}

/// 사진 한 장 보기 — 세 자리의 색과 가장 가까운 내 옷. '블록에 올리기'를 누르면 고른 옷을 돌려준다.
/// StatefulWidget: 고치는 중인 색은 이 화면만 쓰는 값이고, 닫힐 때 한 번 저장한다.
class LookScreen extends StatefulWidget {
  const LookScreen(this.look, {super.key});

  final LookPhoto look;

  @override
  State<LookScreen> createState() => _LookScreenState();
}

class _LookScreenState extends State<LookScreen> {
  /// 이보다 멀면 비슷한 색이라고 말하지 않는다 (남색과 세이지는 350쯤)
  static const _nearColor = 75.0;

  static const _slots = [BlockSlot.top, BlockSlot.bottom, BlockSlot.shoes];

  /// 옷장에 없는 색도 고를 수 있게 두는 기본 색
  static const _basicColors = {
    '흰색': Color(0xFFF7F7F5),
    '검정': Color(0xFF1F2122),
    '회색': Color(0xFF9A9D9F),
    '베이지': Color(0xFFD9C7A8),
    '갈색': Color(0xFF6F4E37),
    '남색': Color(0xFF26324F),
    '하늘색': Color(0xFFA9C4DE),
    '빨강': Color(0xFFB23A3A),
    '초록': Color(0xFF55704F),
  };

  late final Map<BlockSlot, Color> _zones = {
    for (final (slot, hex) in [
      (BlockSlot.top, widget.look.top),
      (BlockSlot.bottom, widget.look.bottom),
      (BlockSlot.shoes, widget.look.shoes),
    ])
      if (hex.isNotEmpty)
        slot: Item(id: '', name: '', category: '', hex: hex).swatch,
  };
  late final bool _unread = _zones.isEmpty; // 사진에서 색을 하나도 못 읽었다
  late BlockSlot? _editing = _unread ? BlockSlot.top : null;

  bool _changed = false;

  void _setColor(BlockSlot slot, Color color) => setState(() {
    _zones[slot] = color;
    _changed = true;
    // 못 읽은 사진이면 아직 색이 없는 다음 자리를 이어서 고르게 한다
    _editing = _slots.where((s) => !_zones.containsKey(s)).firstOrNull;
  });

  /// 손으로 고른 색을 사진과 함께 저장해, 다음에 열어도 그대로 보인다
  Future<void> _saveColors() async {
    if (!_changed) return;
    final messenger = ScaffoldMessenger.of(context);
    String hex(BlockSlot s) => _zones[s] == null ? '' : hexOf(_zones[s]!);
    try {
      await context.read<LookViewModel>().update(
        LookPhoto(
          id: widget.look.id,
          image: widget.look.image,
          title: widget.look.title,
          top: hex(BlockSlot.top),
          bottom: hex(BlockSlot.bottom),
          shoes: hex(BlockSlot.shoes),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('고른 색은 저장하지 못했어요.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final closet = context.watch<ItemViewModel>().lastLoaded;
    final matches = matchLook(_zones, closet);
    final colors = {
      ..._basicColors,
      for (final i in closet)
        if (!_basicColors.values.contains(i.swatch)) i.name: i.swatch,
    };

    final side = sideOf(context);
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) _saveColors();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('사진 따라 입기')),
        body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(side, 4, side, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 300),
                  child: AspectRatio(
                    aspectRatio: 3 / 4,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(28),
                      child: ColoredBox(
                        color: Theme.of(context).cardTheme.color!,
                        // Center가 크기를 풀어 주면 사진이 제 비율대로 줄어, 발끝까지 다 보인다
                        child: Center(child: _LookPicture(widget.look)),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _unread
                    ? '이 사진에서는 색을 읽지 못했어요. 사진을 보고 자리마다 비슷한 색을 골라 주세요.'
                    : '사진의 윗옷 · 아래옷 · 신발 자리에서 어림한 색이에요. '
                          '배경이나 자세에 따라 다를 수 있으니, 다르면 눌러서 바꿔 주세요.',
              ),
              const SizedBox(height: 12),
              _Panel(
                child: Column(
                  children: [
                    for (final slot in _slots) ...[
                      _zoneRow(slot, matches[slot]),
                      if (_editing == slot) _colorRow(slot, colors),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: matches.isEmpty
                    ? null
                    : () => Navigator.of(context).pop<Blocks>({
                        for (final m in matches.entries) m.key: m.value.card,
                      }),
                icon: const Icon(Icons.auto_awesome_mosaic_outlined),
                label: const Text('블록에 올리기'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _zoneRow(BlockSlot slot, ColorMatch? match) {
    final theme = Theme.of(context);
    final color = _zones[slot];
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => setState(() => _editing = _editing == slot ? null : slot),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              _ColorDot(color, size: 44),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward, size: 16),
              const SizedBox(width: 8),
              if (match == null)
                const SizedBox.square(dimension: 44)
              else
                ItemThumb(match.card),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      color == null
                          ? '${slot.label} 색을 골라 주세요'
                          : match?.card.name ?? '옷장에 ${slot.label} 없음',
                      style: theme.textTheme.titleSmall,
                    ),
                    if (color != null)
                      Text(
                        match == null
                            ? hexOf(color)
                            : match.distance < _nearColor
                            ? '${slot.label} · 비슷한 색'
                            : '${slot.label} · 비슷한 색이 없어 그나마 가까운 옷',
                        style: theme.textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
              Icon(_editing == slot ? Icons.expand_less : Icons.expand_more),
            ],
          ),
        ),
      ),
    );
  }

  Widget _colorRow(BlockSlot slot, Map<String, Color> colors) => SizedBox(
    height: 52,
    child: MouseDrag(
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final MapEntry(key: name, value: color) in colors.entries)
            IconButton(
              tooltip: '${slot.label} 색: $name',
              padding: const EdgeInsets.all(6),
              icon: _ColorDot(color, size: 32),
              onPressed: () => _setColor(slot, color),
            ),
        ],
      ),
    ),
  );
}

class _ColorDot extends StatelessWidget {
  const _ColorDot(this.color, {required this.size});

  final Color? color; // null이면 아직 모르는 색
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: scheme.outlineVariant, width: 2),
      ),
      child: color == null
          ? Icon(Icons.question_mark, size: size / 2, color: scheme.outline)
          : null,
    );
  }
}
