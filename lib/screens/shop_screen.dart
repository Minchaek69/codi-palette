// 화면 — 쇼핑: 사기 전에 내 옷장과 맞춰 본다.
//   ① 필요한 옷 : 앞으로 2주의 일정 · 날씨에 모자란 옷 (findGaps)
//   ② 고민 중   : 후보마다 비슷한 옷 · 만들 수 있는 코디 · 입을 날을 보고 의견을 준다 (adviseAll)
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../logic/shopping.dart';
import '../models/item.dart';
import '../models/plan.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/plan_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../viewmodels/weather_view_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_style.dart';
import '../widgets/garment.dart';
import '../widgets/motion.dart';
import '../widgets/state_views.dart';
import 'home_shell.dart';
import 'item_form_screen.dart';

/// StatefulWidget: 계산한 의견을 들고 있다가, 옷장 · 일정 · 날씨가 바뀔 때만 다시 계산한다.
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  List<Object> _inputs = const [];
  List<ClosetGap> _gaps = const [];
  List<ShoppingAdvice> _advice = const [];

  void _recompute(
    List<Item> closet,
    List<Item> wishes,
    List<UpcomingDay> days,
  ) {
    final inputs = <Object>[
      ...closet,
      '후보', // 옷장과 후보의 경계
      ...wishes,
      for (final (:title, :look, weather: w) in days)
        (title, look, w.date, w.high, w.low, w.wind, w.isWet, w.isForecast),
    ];
    if (listEquals(inputs, _inputs)) return;
    _inputs = inputs;
    _gaps = findGaps(closet, days);
    _advice = adviseAll(wishes, closet, days);
  }

  void _add([Item? prefill]) => Navigator.of(
    context,
  ).push(motionRoute(context, ItemFormScreen(owned: false, prefill: prefill)));

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    final plans = context.watch<PlanViewModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('쇼핑'),
        actions: [
          IconButton(
            tooltip: '새로고침',
            icon: const Icon(Icons.refresh),
            onPressed: () => reloadAll(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: const AppDrawer(),
      body: FutureBuilder<List<Item>>(
        future: vm.itemsFuture,
        builder: (context, items) => FutureBuilder<List<Plan>>(
          future: plans.plansFuture,
          builder: (context, planned) {
            if (items.connectionState != ConnectionState.done ||
                planned.connectionState != ConnectionState.done) {
              return const LoadingView();
            }
            if (items.hasError) {
              return ErrorView(
                message: '${items.error}',
                onRetry: () => reloadAll(context),
              );
            }
            return _content(vm, plans, planFailed: planned.hasError);
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'shop-add',
        onPressed: _add,
        icon: const Icon(Icons.add),
        label: const Text('후보 추가'),
      ),
    );
  }

  Widget _content(
    ItemViewModel vm,
    PlanViewModel plans, {
    required bool planFailed,
  }) {
    final weather = context.watch<WeatherViewModel>();
    final settings = context.watch<SettingsViewModel>();
    final text = Theme.of(context).textTheme;

    // 오늘은 일정이 없어도 '편한 차림'으로 본다
    final today = plans.today;
    final last = DateTime(today.year, today.month, today.day + 14);
    final soon = [
      for (final p in plans.plans)
        if (!p.date.isBefore(today) && !p.date.isAfter(last)) p,
    ];
    final cities = {
      settings.homeCity,
      for (final p in soon) settings.cityOf(p.city),
    };
    final days = <UpcomingDay>[
      (
        title: '오늘 편한 차림',
        look: '캐주얼',
        weather: weather.day(settings.homeCity, today),
      ),
      for (final p in soon)
        (
          title: p.title,
          look: p.look,
          weather: weather.day(settings.cityOf(p.city), p.date),
        ),
    ];
    final closet = vm.lastLoaded, wishes = vm.wishes;
    _recompute(closet, wishes, days);

    final failed = cities
        .where((c) => weather.statusOf(c) == WeatherStatus.error)
        .toList();
    final loading = cities.any(
      (c) => weather.statusOf(c) == WeatherStatus.loading,
    );

    final side = sideOf(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(side, 4, side, 96),
      children: [
        Text('사기 전에 내 옷장과 맞춰 봐요', style: text.titleLarge),
        const SizedBox(height: 4),
        Text(
          '옷 ${closet.length}개와 앞으로 2주의 일정 · 기온을 같이 봐요.',
          style: text.bodyMedium,
        ),
        if (planFailed)
          _Notice(
            '일정을 불러오지 못해 오늘 날씨만 봤어요.',
            onAction: () => reloadAll(context),
          ),
        if (failed.isNotEmpty)
          _Notice(
            '예보를 불러오지 못한 곳은 서울 평년 기온으로 봤어요: '
            '${failed.map((c) => c.name).join(', ')}',
            onAction: () => failed.forEach(weather.refresh),
          )
        else if (loading)
          const _Notice('예보를 확인하는 중이에요. 우선 서울 평년 기온으로 볼게요.'),
        const _SectionTitle('앞으로 2주, 필요한 옷'),
        if (closet.isEmpty)
          _Notice(
            '옷장이 비어 있어요. 가진 옷부터 넣으면 더 정확해져요.',
            action: '옷장으로',
            onAction: () => context.read<HomeTab>().go(HomeTab.closet),
          ),
        if (_gaps.isEmpty)
          const _Notice('다가오는 날에 입을 옷이 모두 있어요. 더 사지 않아도 괜찮아요.'),
        for (final g in _gaps) _GapCard(g, onAdd: () => _add(g.draft)),
        _SectionTitle('살까 고민 중 ${wishes.isEmpty ? '' : wishes.length}'),
        if (wishes.isEmpty)
          const _Notice('아직 후보가 없어요. 사고 싶은 옷을 넣으면 가진 옷과 비교해 드려요.'),
        for (final (i, w) in wishes.indexed) _WishCard(w, _advice[i], days),
        if (days.any((d) => d.weather.isForecast))
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text('날씨: Open-Meteo.com', style: text.bodySmall),
          ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 28, bottom: 8),
    child: Text(title.trim(), style: Theme.of(context).textTheme.titleMedium),
  );
}

/// 쇼핑 화면의 둥근 카드
class _Panel extends StatelessWidget {
  const _Panel({required this.child, this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.symmetric(vertical: 6),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(18), child: child),
    ),
  );
}

/// 안내 한 줄 + (있으면) 다음 행동
class _Notice extends StatelessWidget {
  const _Notice(this.message, {this.action = '다시 시도', this.onAction});

  final String message;
  final String action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: _Panel(
      child: Row(
        children: [
          Expanded(child: Text(message)),
          if (onAction != null)
            TextButton(onPressed: onAction, child: Text(action)),
        ],
      ),
    ),
  );
}

/// 모자란 옷 하나 — 어울리는 색으로 그린 옷 + 이유 + 다음 행동
class _GapCard extends StatelessWidget {
  const _GapCard(this.gap, {required this.onAdd});

  final ClosetGap gap;
  final VoidCallback onAdd;

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    var said = '검색어를 복사했어요: ${gap.query}';
    try {
      await Clipboard.setData(ClipboardData(text: gap.query));
    } catch (_) {
      said = '복사하지 못했어요. 검색어: ${gap.query}';
    }
    messenger.showSnackBar(SnackBar(content: Text(said)));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return _Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox.square(
                dimension: 72,
                child: Garment(category: gap.category, color: gap.draft.swatch),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(gap.query, style: text.titleMedium),
                    const SizedBox(height: 4),
                    Text(gap.reason, style: text.bodyMedium),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 4,
            children: [
              TextButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text('후보 추가'),
              ),
              TextButton.icon(
                onPressed: () => _copy(context),
                icon: const Icon(Icons.copy_outlined),
                label: const Text('검색어 복사'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 사진이 있으면 사진, 없으면 화면 스타일에 맞는 그림
class _Picture extends StatelessWidget {
  const _Picture(this.item, {required this.size});

  final Item item;
  final double size;

  @override
  Widget build(BuildContext context) => item.image.isEmpty
      ? ItemThumb(item, size: size)
      : SizedBox.square(
          dimension: size,
          child: ItemPicture(item, radius: size * 0.28),
        );
}

/// 의견 — 색만으로 구분하지 않게 아이콘과 글을 같이 쓴다
class _VerdictBadge extends StatelessWidget {
  const _VerdictBadge(this.verdict);

  final Verdict verdict;

  @override
  Widget build(BuildContext context) {
    final c = Theme.of(context).colorScheme;
    final (icon, bg, fg) = switch (verdict) {
      Verdict.buy => (Icons.check, c.primary, c.onPrimary),
      Verdict.think => (
        Icons.hourglass_empty,
        c.secondaryContainer,
        c.onSecondaryContainer,
      ),
      Verdict.skip => (Icons.layers_outlined, c.onSurface, c.surface),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: ShapeDecoration(color: bg, shape: const StadiumBorder()),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              verdict.label,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

class _WishCard extends StatelessWidget {
  const _WishCard(this.item, this.advice, this.days);

  final Item item;
  final ShoppingAdvice advice;
  final List<UpcomingDay> days;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return _Panel(
      onTap: () => Navigator.of(
        context,
      ).push(motionRoute(context, _WishScreen(item, advice, days))),
      child: Row(
        children: [
          _Picture(item, size: 84),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleMedium,
                ),
                const SizedBox(height: 6),
                _VerdictBadge(advice.verdict),
                if (advice.reasons.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(advice.reasons.first, style: text.bodyMedium),
                ],
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

/// 후보 상세 — 근거를 모두 펼쳐 보고 결정한다.
/// StatefulWidget: 저장 중인지, 고친 뒤의 옷과 의견은 이 화면만 쓰는 값이다.
class _WishScreen extends StatefulWidget {
  const _WishScreen(this.item, this.advice, this.days);

  final Item item;
  final ShoppingAdvice advice;
  final List<UpcomingDay> days;

  @override
  State<_WishScreen> createState() => _WishScreenState();
}

class _WishScreenState extends State<_WishScreen> {
  late Item _item = widget.item;
  late ShoppingAdvice _advice = widget.advice;
  bool _busy = false;

  /// 서버에 쓰고 성공하면 목록으로 돌아간다
  Future<void> _finish(
    Future<void> Function() write, {
    required String done,
    required String failed,
  }) async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await write();
      messenger.showSnackBar(SnackBar(content: Text(done)));
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text('$failed 연결을 확인하고 다시 시도해 주세요.')),
      );
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _bought() {
    final vm = context.read<ItemViewModel>();
    return _finish(
      () => vm.save(_item.copyWith(owned: true), isNew: false),
      done: '내 옷장에 넣었어요.',
      failed: '옷장에 넣지 못했어요.',
    );
  }

  Future<void> _drop() async {
    final vm = context.read<ItemViewModel>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('후보에서 지울까요?'),
        content: Text('${_item.name}\n지우면 되돌릴 수 없어요.'),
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
    if (yes != true || !mounted) return;
    await _finish(
      () => vm.delete(_item.id),
      done: '후보에서 지웠어요.',
      failed: '지우지 못했어요.',
    );
  }

  Future<void> _edit() async {
    final vm = context.read<ItemViewModel>();
    final saved = await Navigator.of(
      context,
    ).push<Item>(motionRoute(context, ItemFormScreen(initial: _item)));
    if (saved == null || !mounted) return;
    if (saved.owned) return Navigator.of(context).pop(); // 폼에서 옷장으로 옮겼다
    setState(() {
      _item = saved;
      _advice = adviseOn(saved, vm.lastLoaded, widget.days);
    });
  }

  void _tryOn() {
    context.read<HomeTab>().go(HomeTab.inspire, tryOn: _item);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final a = _advice;
    final side = sideOf(context);
    return PopScope(
      canPop: !_busy, // 저장 중에 나가면 뒤 화면까지 닫힌다
      child: Scaffold(
        appBar: AppBar(
          title: const Text('살까 고민 중'),
          actions: [
            IconButton(
              tooltip: '수정',
              icon: const Icon(Icons.edit),
              onPressed: _busy ? null : _edit,
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: ListView(
          padding: EdgeInsets.fromLTRB(side, 4, side, 32),
          children: [
            _Panel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(child: _Picture(_item, size: 160)),
                  const SizedBox(height: 16),
                  Text(_item.name, style: text.titleLarge),
                  Text(
                    '${_item.category} · ${warmthLabels[_item.warmth]} · ${_item.look}',
                    style: text.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  _VerdictBadge(a.verdict),
                  for (final r in a.reasons)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text('· $r'),
                    ),
                ],
              ),
            ),
            if (a.similar.isNotEmpty) ...[
              const _SectionTitle('비슷한 내 옷과 나란히'),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _Compared(_item, label: '후보'),
                  for (final i in a.similar.take(5)) _Compared(i, label: '내 옷'),
                ],
              ),
            ],
            if (a.outfits.isNotEmpty) ...[
              const _SectionTitle('이 옷으로 만드는 코디'),
              for (final o in a.outfits.take(3)) ...[
                OutfitView(items: o.items),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 8, 16),
                  child: Text(
                    o.items.map((i) => i.name).join(' · '),
                    style: text.bodySmall,
                  ),
                ),
              ],
            ],
            if (a.usefulDays.isNotEmpty) ...[
              const _SectionTitle('입을 수 있는 날'),
              for (final d in a.usefulDays) _DayRow(d),
            ],
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _busy ? null : _bought,
              icon: const Icon(Icons.check),
              label: Text(_busy ? '저장 중…' : '샀어요'),
            ),
            const SizedBox(height: 8),
            if (_item.category != '포인트') // 가방 · 목도리는 놓을 블록이 없다
              OutlinedButton.icon(
                onPressed: _busy ? null : _tryOn,
                icon: const Icon(Icons.auto_awesome_mosaic_outlined),
                label: const Text('블록에서 입어 보기'),
              ),
            TextButton(
              onPressed: _busy ? null : _drop,
              child: const Text('안 살래요'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Compared extends StatelessWidget {
  const _Compared(this.item, {required this.label});

  final Item item;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return SizedBox(
      width: 96,
      child: Column(
        children: [
          _Picture(item, size: 96),
          const SizedBox(height: 6),
          Text(label, style: text.labelSmall),
          Text(
            item.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: text.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow(this.day);

  final UpcomingDay day;

  @override
  Widget build(BuildContext context) {
    final w = day.weather;
    final temp = '${w.high.round()}° / ${w.low.round()}°';
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      // 예보가 없는 날에는 날씨 그림 대신 달력을 둔다
      leading: Icon(w.isForecast ? w.icon : Icons.event_outlined),
      title: Text(day.title),
      subtitle: Text(
        '${dayLabel(w.date)} · '
        '${w.isForecast ? temp : '서울 평년 기온 $temp (예보 없음)'}',
      ),
    );
  }
}
