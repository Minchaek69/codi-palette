// 화면 — 쇼핑: 갖고 싶은 옷을 항아리에 모으고, 사기 전에 내 옷장과 맞춰 본다.
//   ① 위시 항아리 : 갖고 싶은 옷 스티커. 누르면 내 옷과 맞춰 본 의견까지 열린다 (WishDetailScreen)
//   ② 필요한 옷   : 앞으로 2주의 일정 · 날씨에 모자란 옷. 색은 내 옷에, 그림은 색에 맞춘다 (findGaps)
//   ③ 하나만 더   : 모자란 옷이 없을 때, 도감에서 가진 옷과 코디가 많이 나오는 옷 (suggestFromCatalog)
// 넣어 둔 옷이 하나도 없으면 무엇이 모자란지 알 수 없다 → ② ③ 대신 가진 옷부터 넣게 한다.
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/catalog.dart';
import '../data/catalog_items.dart';
import '../logic/shopping.dart';
import '../models/item.dart';
import '../models/plan.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/plan_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../viewmodels/weather_view_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_style.dart';
import '../widgets/collage.dart';
import '../widgets/garment.dart';
import '../widgets/motion.dart';
import '../widgets/paper_bits.dart' show BigTitle, RoundButton, StickerPile;
import '../widgets/state_views.dart';
import '../widgets/wish_jar.dart';
import 'home_shell.dart';
import 'item_form_screen.dart';
import 'wish_add_screen.dart';
import 'wish_detail_screen.dart';

/// StatefulWidget: 계산한 추천을 들고 있다가 옷장 · 일정 · 날씨가 바뀔 때만 다시 계산하고,
/// 방금 담은 옷이 항아리에 떨어질 때를 맞춘다.
class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final _scroll = ScrollController();
  List<Object> _inputs = const [], _mine = const []; // 앞은 위시까지, 뒤는 옷장 · 날만
  Map<String, ShoppingAdvice> _known = {}; // 도감 옷마다의 의견 — 위시만 바뀌면 다시 쓴다
  List<UpcomingDay> _days = const [];
  List<ClosetGap> _gaps = const [];
  List<Suggestion> _ideas = const [];
  bool _ideasDue = false; // 도감을 다시 견줘 봐야 하는지
  bool _busy = false; // 담는 중 — 두 번 눌러 두 벌이 되지 않게
  Set<String>? _held; // 담는 동안 항아리에 보일 옷 — 새 옷은 항아리가 보일 때 떨어뜨린다
  String? _newId; // 방금 담은 옷

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _recompute(
    List<Item> closet,
    List<Item> wishes,
    List<UpcomingDay> days,
  ) {
    // 다시 읽어 온 옷은 내용이 같아도 새 객체라, 판단에 쓰는 값으로 견준다
    Object valueOf(Item i) => (
      (i.id, i.name, i.category, i.hex, i.warmth, i.look),
      (i.image, i.owned),
    );
    final mine = <Object>[
      ...closet.map(valueOf),
      for (final (:title, :look, weather: w) in days)
        (
          (title, look, w.date, w.high, w.low, w.feels),
          (w.isWet, w.isSnow, w.isWindy, w.isForecast),
        ),
    ];
    final inputs = [...mine, ...wishes.map(valueOf)];
    if (listEquals(inputs, _inputs)) return;
    if (!listEquals(mine, _mine)) _known = {};
    _mine = mine;
    _inputs = inputs;
    _days = days;
    _gaps = closet.isEmpty ? const [] : findGaps(closet, days);
    _ideasDue = closet.isNotEmpty && _gaps.isEmpty;
    if (!_ideasDue) _ideas = const [];
  }

  /// 도감 전체와 견주는 계산은 오래 걸린다 → 항아리를 먼저 그린 뒤에, 이 탭을 볼 때만 한다
  void _findIdeasLater(List<Item> closet, List<Item> wishes) {
    if (!_ideasDue) return;
    final inputs = _inputs;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_ideasDue || inputs != _inputs) return;
      _ideasDue = false;
      final found = suggestFromCatalog(
        catalogFor(context.read<SettingsViewModel>().myStyle, closet),
        closet,
        _days,
        wishes: wishes,
        known: _known,
      );
      setState(() => _ideas = found);
    });
  }

  void _addMine() => Navigator.of(
    context,
  ).push(motionRoute(context, const ItemFormScreen(owned: true)));

  void _addWish() => _drop(
    () => Navigator.of(
      context,
    ).push<Item>(motionRoute(context, const WishAddScreen())),
  );

  /// 의견은 그 옷을 열 때 계산한다
  void _open(Item wish) {
    final closet = context.read<ItemViewModel>().lastLoaded;
    Navigator.of(context).push(
      motionRoute(
        context,
        WishDetailScreen(wish, adviseOn(wish, closet, _days), _days),
      ),
    );
  }

  void _openIdea(Suggestion s) => _drop(
    () => Navigator.of(
      context,
    ).push(motionRoute(context, WishDetailScreen(s.item, s.advice, _days))),
  );

  /// 모자란 옷을 그림 · 이름 · 색 그대로 항아리에 담는다
  Future<void> _keep(Item draft) async {
    setState(() => _busy = true);
    final vm = context.read<ItemViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    await _drop(() async {
      var said = '항아리에 담았어요.';
      try {
        await vm.save(draft, isNew: true);
      } catch (_) {
        said = '담지 못했어요. 연결을 확인하고 다시 시도해 주세요.';
      }
      messenger.showSnackBar(SnackBar(content: Text(said)));
    });
    if (mounted) setState(() => _busy = false);
  }

  /// [act]에서 새 위시가 생기면, 항아리가 보이게 올라간 다음 그 옷을 떨어뜨린다
  Future<void> _drop(Future<void> Function() act) async {
    final vm = context.read<ItemViewModel>();
    final before = {for (final w in vm.wishes) w.id};
    setState(() => _held = before);
    await act();
    try {
      await vm.itemsFuture;
    } catch (_) {
      // 다시 읽지 못한 것은 화면(ErrorView)이 알린다
    }
    if (!mounted) return;
    final fresh = vm.wishes.where((w) => !before.contains(w.id)).lastOrNull;
    if (fresh != null && _scroll.hasClients && _scroll.offset > 0) {
      if (reduceMotion(context)) {
        _scroll.jumpTo(0);
      } else {
        // 왜 움직이나: 담은 옷이 맨 위 항아리로 들어간다는 것을 따라가며 보여 준다
        await _scroll.animateTo(
          0,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOutCubic,
        );
      }
    }
    if (!mounted) return;
    setState(() {
      _held = null;
      _newId = fresh?.id ?? _newId;
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    final plans = context.watch<PlanViewModel>();
    final seen = context.select<HomeTab, bool>((t) => t.index == HomeTab.shop);
    return Scaffold(
      backgroundColor: Paper.plain,
      appBar: AppBar(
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
            final loading =
                items.connectionState != ConnectionState.done ||
                planned.connectionState != ConnectionState.done;
            // 담거나 지운 뒤 다시 읽는 동안에는 보던 자리를 지키고, 위에 가는 띠만 보인다
            final keep =
                items.hasData &&
                (planned.hasData || planned.hasError) &&
                vm.demoState == DemoState.normal;
            if (loading && !keep) return const LoadingView();
            if (items.hasError) {
              return ErrorView(
                message: '${items.error}',
                onRetry: () => reloadAll(context),
              );
            }
            return Stack(
              children: [
                _content(vm, plans, planFailed: planned.hasError, seen: seen),
                if (loading)
                  const LinearProgressIndicator(
                    minHeight: 2,
                    semanticsLabel: '다시 읽는 중',
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _content(
    ItemViewModel vm,
    PlanViewModel plans, {
    required bool planFailed,
    required bool seen, // 지금 보는 탭인지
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
    if (seen) _findIdeasLater(closet, wishes);

    final failed = cities
        .where((c) => weather.statusOf(c) == WeatherStatus.error)
        .toList();
    final loading = cities.any(
      (c) => weather.statusOf(c) == WeatherStatus.loading,
    );

    final side = sideOf(context);
    // 보이는 줄만 그리도록 한 덩어리로 묶지 않고 줄마다 여백을 준다
    Widget line(Widget child) => Padding(
      padding: EdgeInsets.symmetric(horizontal: side),
      child: Align(alignment: Alignment.centerLeft, child: child),
    );
    // 일정이 없거나 읽지 못했으면 오늘만 본 것이다
    final span = soon.isEmpty ? '오늘' : '2주 동안';
    return ListView(
      controller: _scroll,
      padding: EdgeInsets.only(bottom: bottomOf(context)),
      children: [
        ...[
          _JarTitle(empty: wishes.isEmpty, onAdd: _addWish),
          const SizedBox(height: 4),
          WishJar(
            items: [
              for (final w in wishes)
                if (_held?.contains(w.id) ?? true) w,
            ],
            newId: _newId,
            onTap: _open,
            onAdd: _addWish,
          ),
          if (closet.isEmpty)
            _FirstClothes(onAdd: _addMine)
          else ...[
            const _Heading('필요한 옷'),
            Text(
              _gaps.isEmpty
                  ? '$span 입을 옷은 충분해요.'
                  : '$span 입을 옷 중에 ${_gaps.length}가지가 비어요.',
              style: text.bodyLarge,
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
            if (_gaps.isNotEmpty) const SizedBox(height: 16),
            for (final (n, g) in _gaps.indexed)
              _GapSticker(
                g,
                flip: n.isOdd,
                wish: _wishFor(g, wishes),
                onKeep: _busy ? null : _keep,
              ),
          ],
        ].map(line),
        if (_ideas.isNotEmpty) ...[
          line(const _Heading('하나만 더한다면')),
          line(
            Text(
              '가진 옷과 코디가 많이 나와요.\n사진은 예시일 뿐, 파는 상품이 아니에요.',
              style: text.bodyMedium,
            ),
          ),
          const SizedBox(height: 8),
          _Strip(
            children: [
              for (final (n, s) in _ideas.indexed)
                _Idea(s, n, onTap: () => _openIdea(s)),
            ],
          ),
        ],
        if (closet.isNotEmpty && days.any((d) => d.weather.isForecast))
          Padding(
            padding: EdgeInsets.fromLTRB(side, 24, side, 0),
            child: Text('날씨: Open-Meteo.com', style: text.bodySmall),
          ),
      ],
    );
  }
}

/// 제목 + 항아리에 넣는 단추. 빈 항아리에는 안에 큰 버튼이 있어 하나만 둔다
class _JarTitle extends StatelessWidget {
  const _JarTitle({required this.empty, required this.onAdd});

  final bool empty;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: BigTitle(empty ? '소원 하나\n빌어 볼까요?' : '요즘,\n갖고 싶은 옷')),
      if (!empty) ...[
        const SizedBox(width: 12),
        IconButton.filled(
          tooltip: '소원 넣기',
          onPressed: onAdd,
          icon: const Icon(Icons.add, size: 28),
          style: IconButton.styleFrom(fixedSize: const Size.square(56)),
        ),
      ],
    ],
  );
}

/// 아직 넣은 옷이 없을 때 — 무엇이 모자란지 짐작하지 않고, 가진 옷부터 넣게 한다
class _FirstClothes extends StatelessWidget {
  const _FirstClothes({required this.onAdd});

  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const _Heading('가진 옷도 넣어 볼까요?'),
      Text(
        '몇 벌만 있어도 무엇이 비는지 봐 드려요.',
        style: Theme.of(context).textTheme.bodyLarge,
      ),
      const SizedBox(height: 16),
      _PaperButton('옷 추가', icon: Icons.add, onPressed: onAdd),
      const SizedBox(height: 16),
      // 꾸미는 그림이라 누를 수도, 읽어 주지도 않는다
      ExcludeSemantics(
        child: IgnorePointer(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: StickerPile(_samples),
            ),
          ),
        ),
      ),
    ],
  );

  /// 종류마다 도감의 첫 사진
  static final _samples = [
    for (final c in const ['상의', '아우터', '하의', '신발', '원피스', '포인트'])
      ...catalogItems.where((i) => i.category == c).take(1),
  ];
}

/// 이 빈자리를 메우는 옷이 이미 항아리에 있으면 그 옷
Item? _wishFor(ClosetGap gap, List<Item> wishes) =>
    wishes.where((w) => fillsGap(w, gap)).firstOrNull;

Future<void> _copy(BuildContext context, String words) async {
  final messenger = ScaffoldMessenger.of(context);
  var said = '검색어를 복사했어요: $words';
  try {
    await Clipboard.setData(ClipboardData(text: words));
  } catch (_) {
    said = '복사하지 못했어요. 검색어: $words';
  }
  messenger.showSnackBar(SnackBar(content: Text(said)));
}

class _Heading extends StatelessWidget {
  const _Heading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 36, bottom: 4),
    child: Semantics(
      header: true,
      child: Text(title.trim(), style: Theme.of(context).textTheme.titleLarge),
    ),
  );
}

/// 안내 한 줄 + (할 수 있으면) 다시 시도. 놓치면 안 되는 말이라 여기만 흰 바탕을 깐다
class _Notice extends StatelessWidget {
  const _Notice(this.message, {this.onAction});

  final String message;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: 14),
    padding: const EdgeInsets.fromLTRB(18, 8, 8, 8),
    constraints: const BoxConstraints(minHeight: 52),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
    ),
    child: Row(
      children: [
        Expanded(child: Text(message)),
        if (onAction != null)
          TextButton(onPressed: onAction, child: const Text('다시 시도')),
      ],
    ),
  );
}

/// 종이에 붙인 옷 하나 + 아래 모서리에 비스듬히 붙인 이름표
class _Stuck extends StatelessWidget {
  const _Stuck(
    this.item, {
    required this.height,
    this.tilt = -4,
    this.tag,
    this.light = false,
    this.over = EdgeInsets.zero,
    this.flies = false,
  });

  final Item item;
  final double height; // 가장 클 때의 높이. 자리가 좁으면 그만큼 낮아져 위아래가 비지 않는다
  final EdgeInsets over; // 자리 밖으로 넘겨 붙이는 폭 (화면 끝 · 옆 스티커 위)
  final double tilt;
  final String? tag;
  final bool light; // 흰 이름표
  final bool flies; // 목록 ↔ 자세히 화면을 잇는다

  @override
  Widget build(BuildContext context) {
    final picture = Tilted(tilt, child: ItemPicture(item, radius: 20));
    // 신발 · 모자는 옷보다 작게 — 크기가 달라야 한 장씩 붙인 것처럼 보인다
    final small = const {'신발', '포인트'}.contains(item.category);
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth + over.horizontal;
        final h = math.min(height, wide * 1.05) * (small ? 0.84 : 1);
        return SizedBox(
          height: h,
          child: Center(
            child: ConstrainedBox(
              // 넓은 창에서 이름표가 옷에서 멀어지지 않게
              constraints: BoxConstraints(maxWidth: height * 1.25),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    top: 0,
                    bottom: 0,
                    left: -over.left,
                    right: -over.right,
                    // 왜 움직이나: 누른 스티커가 그대로 커져, 같은 옷을 자세히 보는 중임을 안다
                    child: flies
                        ? Hero(tag: 'shop-${item.id}', child: picture)
                        : picture,
                  ),
                  if (tag != null)
                    // 납작한 옷 아래에 이름표만 떨어져 보이지 않게 조금 올려 붙인다
                    Align(
                      alignment: Alignment(tilt < 0 ? -0.9 : 0.9, 0.86),
                      child: StickerTag(tag!, tilt: -tilt, light: light),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// 스티커와 글을 나란히 놓기 어려운 화면인지 (폭이 좁거나 글자를 키웠다)
bool _tight(BuildContext context) =>
    MediaQuery.sizeOf(context).width * 10 <
    MediaQuery.textScalerOf(context).scale(10) * 330;

/// 큰 스티커 옆에 글. 폭이 좁거나 글자가 크면 글이 스티커 아래로 내려간다
class _Beside extends StatelessWidget {
  const _Beside({required this.sticker, required this.body, this.flip = false});

  final Widget sticker;
  final Widget body;
  final bool flip; // 글이 왼쪽

  @override
  Widget build(BuildContext context) {
    if (_tight(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [sticker, const SizedBox(height: 12), body],
      );
    }
    final parts = [
      Expanded(flex: 11, child: sticker),
      const SizedBox(width: 12),
      Expanded(flex: 10, child: body),
    ];
    return Row(children: flip ? parts.reversed.toList() : parts);
  }
}

/// 옆으로 넘겨 보는 줄 — 화면 끝까지 이어진다
class _Strip extends StatelessWidget {
  const _Strip({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
    // 데스크톱에서도 마우스로 끌어 넘긴다
    behavior: ScrollConfiguration.of(
      context,
    ).copyWith(dragDevices: PointerDeviceKind.values.toSet()),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      padding: EdgeInsets.symmetric(horizontal: sideOf(context)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (n, c) in children.indexed) ...[
            if (n > 0) const SizedBox(width: 18),
            c,
          ],
        ],
      ),
    ),
  );
}

/// 종이 위에 놓는 흰 알약 버튼
class _PaperButton extends StatelessWidget {
  const _PaperButton(this.label, {this.icon, required this.onPressed});

  final String label;
  final IconData? icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      backgroundColor: Colors.white,
      side: BorderSide.none,
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 16),
    ),
    onPressed: onPressed,
    icon: icon == null ? null : Icon(icon, size: 18),
    label: Text(label),
  );
}

/// 모자란 옷 하나 — 큰 스티커 + 왜 필요한지 + 다음 행동
class _GapSticker extends StatelessWidget {
  const _GapSticker(
    this.gap, {
    required this.flip,
    required this.wish,
    required this.onKeep,
  });

  final ClosetGap gap;
  final bool flip;
  final Item? wish; // 이미 항아리에 있는 옷
  final ValueChanged<Item>? onKeep;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final shown = wish ?? gap.draft;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: _Beside(
        flip: flip,
        sticker: _Stuck(
          shown,
          height: 230,
          over: flip
              ? const EdgeInsets.only(right: 14)
              : const EdgeInsets.only(left: 14),
          tilt: flip ? 5 : -5,
          tag: wish == null ? '아직 없어요' : '위시',
          light: wish != null,
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 담은 뒤에는 추천이 아니라 그 옷의 이름을 적는다
            Text(wish?.name ?? gap.headline, style: text.titleLarge),
            const SizedBox(height: 6),
            Text(gap.reason, style: text.bodyMedium),
            const SizedBox(height: 12),
            if (wish == null)
              Wrap(
                spacing: 6, // 390px 화면에서 두 버튼이 한 줄에 들어간다
                runSpacing: 8,
                children: [
                  _PaperButton(
                    '항아리에 담기',
                    onPressed: onKeep == null ? null : () => onKeep!(shown),
                  ),
                  RoundButton(
                    icon: Icons.copy_outlined,
                    tooltip: '검색어 복사',
                    size: 48,
                    onPressed: () => _copy(context, gap.query),
                  ),
                ],
              )
            else
              _PaperButton(
                '블록에서 입어 보기',
                icon: Icons.auto_awesome_mosaic_outlined,
                onPressed: () =>
                    context.read<HomeTab>().go(HomeTab.inspire, tryOn: wish),
              ),
          ],
        ),
      ),
    );
  }
}

/// '하나만 더한다면' 한 벌 — 누르면 근거를 펼친다
class _Idea extends StatelessWidget {
  const _Idea(this.suggestion, this.index, {required this.onTap});

  final Suggestion suggestion;
  final int index;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final item = suggestion.item;
    return Semantics(
      button: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: EdgeInsets.only(top: index.isOdd ? 28 : 0),
          child: SizedBox(
            width: 164,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Stuck(
                  item,
                  height: 200,
                  tilt: const [-5.0, 4.0, -3.0, 6.0][index % 4],
                  tag: '코디 ${suggestion.advice.outfitCount}벌',
                  flies: true,
                ),
                const SizedBox(height: 8),
                Text(
                  item.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: text.titleSmall,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
