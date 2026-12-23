// 옷장 탭 — 내 옷 목록: json-server GET → FutureBuilder로 로딩 · 오류 · 빈 · 데이터 4상태
// 데이터는 두 가지로 본다: 스티커(색지 위에 흩어 붙인 옷) / 색(옷 색을 화면 끝까지 채운 띠)
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../logic/josa.dart';
import '../logic/wear_log.dart';
import '../models/item.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/plan_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_style.dart';
import '../widgets/collage.dart';
import '../widgets/garment.dart';
import '../widgets/motion.dart';
import '../widgets/outfit_blocks.dart' show MouseDrag;
import '../widgets/paper_bits.dart';
import '../widgets/state_views.dart';
import '../widgets/sticker_size.dart';
import '../widgets/wear_when_sheet.dart';
import 'home_shell.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart';
import 'palette_screen.dart';

/// StatefulWidget: 고른 종류(필터)만 이 화면이 갖는다. 옷 목록은 ItemViewModel(Provider)에 있다.
class ItemListScreen extends StatefulWidget {
  const ItemListScreen({super.key});

  @override
  State<ItemListScreen> createState() => _ItemListScreenState();
}

class _ItemListScreenState extends State<ItemListScreen> {
  String? _category; // null = 전체

  @override
  Widget build(BuildContext context) {
    // watch: ViewModel이 notifyListeners()하면 이 화면이 다시 그려진다
    final vm = context.watch<ItemViewModel>();
    final style = context.watch<SettingsViewModel>().style;
    // 셀 옷도 나눠 볼 옷도 없으면 하트 수와 보기 바꾸기는 감춘다
    final hasItems = vm.lastLoaded.isNotEmpty;
    void add() => Navigator.of(
      context,
    ).push(motionRoute(context, const ItemFormScreen()));

    return Scaffold(
      backgroundColor: Paper.lilac,
      appBar: AppBar(
        actions: [
          if (hasItems) _HeartCount(vm.paletteCount),
          IconButton(
            tooltip: '새로고침',
            icon: const Icon(Icons.refresh),
            onPressed: () => reloadAll(context),
          ),
          if (hasItems) _StyleToggle(style),
          const SizedBox(width: 12),
        ],
      ),
      drawer: const AppDrawer(),
      body: FutureBuilder<List<Item>>(
        future: vm.itemsFuture,
        builder: (context, snapshot) {
          // ① 로딩
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView();
          }
          // ② 오류
          if (snapshot.hasError) {
            return ErrorView(
              message: '${snapshot.error}',
              onRetry: () => reloadAll(context),
            );
          }
          // 응답이 온 뒤 바꾼 하트 · 입을 날까지 든 목록
          final items = vm.lastLoaded;
          // ③ 빈
          if (items.isEmpty) {
            return EmptyView(
              title: '첫 옷을\n붙여 볼까요?',
              message: '아직 옷장에 옷이 없어요.',
              hint: '사진을 찍으면 옷만 오려서 여기에 붙여 드려요.',
              button: '옷 추가',
              icon: Icons.add,
              onPressed: add,
            );
          }
          // ④ 데이터
          final shown = _category == null
              ? items
              : items.where((i) => i.category == _category).toList();
          return RefreshIndicator(
            onRefresh: () async => reloadAll(context),
            child: CustomScrollView(
              // 저장 · 삭제 뒤 목록을 다시 읽어도 보던 자리로 돌아온다
              key: PageStorageKey('closet-${style.name}'),
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(child: _Headline(items.length)),
                // 종류 고르기는 목록을 내려도 위에 남는다
                PinnedHeaderSliver(
                  child: _CategoryFilter(
                    items: items,
                    selected: _category,
                    onSelected: (c) => setState(() => _category = c),
                  ),
                ),
                if (shown.isEmpty)
                  SliverToBoxAdapter(
                    child: _NoMatch(
                      onShowAll: () => setState(() => _category = null),
                    ),
                  )
                else if (style == AppStyle.band) ...[
                  // 첫 스티커가 띠 위로 올라올 자리
                  const SliverToBoxAdapter(child: SizedBox(height: 40)),
                  Measured(
                    shown,
                    builder: (_) => SliverList.builder(
                      itemCount: shown.length,
                      itemBuilder: (context, i) => _Band(shown[i], i),
                    ),
                  ),
                ] else
                  Measured(shown, builder: (_) => _StickerSheet(shown)),
                // 떠 있는 아래 탭과 '옷 추가' 버튼에 마지막 줄이 가리지 않게
                SliverToBoxAdapter(
                  child: SizedBox(height: bottomOf(context) + 64),
                ),
              ],
            ),
          );
        },
      ),
      // 넓은 창에서도 가운데로 모은 목록의 오른쪽 아래에 붙인다
      floatingActionButton: FutureBuilder(
        future: vm.itemsFuture,
        // 빈 옷장에서는 글 바로 밑의 큰 버튼 하나만 둔다
        builder: (context, snapshot) => (snapshot.data?.isEmpty ?? false)
            ? const SizedBox.shrink()
            : Padding(
                padding: EdgeInsets.only(right: sideOf(context) - 16),
                // 글자 없이 동그라미만 — 스티커를 되도록 가리지 않는다
                child: FloatingActionButton(
                  heroTag: 'fab-closet',
                  tooltip: '옷 추가',
                  onPressed: add,
                  child: const Icon(Icons.add),
                ),
              ),
      ),
    );
  }
}

/// 최애 수 — 상세 화면에서 바꿔도 여기 숫자가 같이 바뀐다 (Provider 공유). 누르면 최애만 보인다
class _HeartCount extends StatelessWidget {
  const _HeartCount(this.count);

  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: '최애 $count벌',
    excludeSemantics: true,
    onTap: () => _open(context),
    child: Tooltip(
      message: '최애 보기',
      child: InkWell(
        borderRadius: BorderRadius.circular(99),
        onTap: () => _open(context),
        child: SizedBox(
          height: 48,
          child: Center(
            child: StickerTag('$count', icon: Icons.favorite, light: true),
          ),
        ),
      ),
    ),
  );

  void _open(BuildContext context) => Navigator.of(
    context,
  ).push(motionRoute<void>(context, const PaletteScreen()));
}

/// 보기 바꾸기 — 스티커 ↔ 색. 지금 보기는 먹색 동그라미
class _StyleToggle extends StatelessWidget {
  const _StyleToggle(this.style);

  final AppStyle style;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final (s, icon) in const [
        (AppStyle.closet, Icons.checkroom),
        (AppStyle.band, Icons.view_day),
      ])
        MergeSemantics(
          child: Semantics(
            selected: s == style,
            child: IconButton(
              tooltip: '${josa(s.label, '으로', '로')} 보기',
              onPressed: () => warnIfNotSaved(
                context,
                context.read<SettingsViewModel>().setStyle(s),
              ),
              icon: Icon(icon, size: 19),
              style: IconButton.styleFrom(
                minimumSize: const Size.square(36),
                fixedSize: const Size.square(36),
                padding: EdgeInsets.zero,
                backgroundColor: s == style ? inkColor : Colors.transparent,
                foregroundColor: s == style ? Colors.white : inkColor,
              ),
            ),
          ),
        ),
    ],
  );
}

class _Headline extends StatelessWidget {
  const _Headline(this.count);

  final int count;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(sideOf(context), 0, sideOf(context), 14),
    child: Wrap(
      spacing: 10,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        BigTitle('옷 $count벌,\n오늘 뭐 입지?'),
        // 데모 사이트(서버 없음)는 json-server 버전과 헷갈리지 않게 표시한다
        if (demoMode) const StickerTag('데모', tilt: -6, light: true),
      ],
    ),
  );
}

/// 종류 고르기 — 전체 · 상의 · 하의 … 에 몇 벌 있는지 함께 보여 준다
class _CategoryFilter extends StatelessWidget {
  const _CategoryFilter({
    required this.items,
    required this.selected,
    required this.onSelected,
  });

  final List<Item> items;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) => Material(
    color: Paper.lilac,
    child: MouseDrag(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: sideOf(context) - 4),
        child: Row(
          children: [
            for (final c in [null, ...itemCategories])
              // 고른 것만 먹색 알약, 나머지는 종이 위의 글자
              Semantics(
                selected: selected == c,
                child: TextButton(
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    backgroundColor: selected == c ? inkColor : null,
                    foregroundColor: selected == c ? Colors.white : inkColor,
                  ),
                  onPressed: () => onSelected(c),
                  child: Text(
                    c == null
                        ? '전체 ${items.length}'
                        : '$c ${items.where((i) => i.category == c).length}',
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// 옷장은 비지 않았지만 고른 종류의 옷이 없을 때
class _NoMatch extends StatelessWidget {
  const _NoMatch({required this.onShowAll});

  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 48, 24, 24),
    child: Column(
      children: [
        const Text('이 종류의 옷은 아직 없어요.'),
        const SizedBox(height: 8),
        TextButton(onPressed: onShowAll, child: const Text('전체 보기')),
      ],
    ),
  );
}

void _openDetail(BuildContext context, Item item) => Navigator.of(
  context,
).push(motionRoute(context, ItemDetailScreen(card: item)));

/// 하트 버튼 — 두 보기가 같이 쓴다. 바탕 없이 하트만 보이고, 누르는 자리는 48
class _HeartButton extends StatelessWidget {
  const _HeartButton(this.item, {this.color = inkColor});

  final Item item;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    final liked = vm.isInPalette(item.id);
    return IconButton(
      tooltip: liked ? '최애 빼기' : '최애로 담기',
      onPressed: () => toggleFavorite(context, item),
      icon: Icon(liked ? Icons.favorite : Icons.favorite_border, size: 20),
      style: IconButton.styleFrom(
        fixedSize: const Size.square(_target),
        padding: EdgeInsets.zero,
        foregroundColor: color,
      ),
    );
  }

  static const _target = 48.0;
}

/// 한 스티커의 크기와 자리 (칸 안에서)
typedef _Place = ({double left, double width, double height});

/// 보기 1 — 스티커: 실제 비율대로 크기를 달리해 색지에 바로 흩어 붙인다. 큰 옷은 옆 칸으로 살짝 넘어가 겹친다
class _StickerSheet extends StatelessWidget {
  const _StickerSheet(this.items);

  final List<Item> items;

  // 종류마다 다른 너비 (칸에 대한 비율) — 겉옷은 크게, 신발 · 소품은 작게
  static const _wide = {
    '상의': 1.0,
    '하의': 0.84,
    '원피스': 0.94,
    '아우터': 1.13,
    '신발': 0.74,
    '포인트': 0.66,
  };
  static const _tilts = [-5.0, 4.0, 6.0, -4.0, 3.0, -7.0, 5.0];

  @override
  Widget build(BuildContext context) {
    final side = sideOf(context) - 8;
    final width = MediaQuery.sizeOf(context).width - side * 2;
    final columns = width > 560 ? 3 : 2;
    final cell = width / columns;
    final scale = MediaQuery.textScalerOf(context);
    final lines = scale.scale(10) > 13 ? 3 : 2; // 큰 글씨에서는 이름을 세 줄까지
    final label = scale.scale(17) * lines + 14;

    _Place placeOf(int n, int column) {
      final item = items[n];
      final ratio = stickerRatio(item);
      var w = cell * (_wide[item.category] ?? 0.9);
      if (w * ratio > cell * 1.5) w = cell * 1.5 / ratio;
      final free = cell - w;
      // 작은 옷은 가운데 · 왼쪽 · 오른쪽으로 번갈아, 넘치는 옷은 화면 안쪽으로 넘어간다
      final left = free > 0
          ? free * const [0.5, 0.15, 0.85][n % 3]
          : free * (column / (columns - 1));
      return (left: left, width: w, height: w * ratio);
    }

    // 가장 짧은 줄에 다음 옷을 붙인다. 둘째 줄은 조금 내려 시작해 표처럼 보이지 않게
    final stacks = List.generate(columns, (_) => <(int, _Place)>[]);
    final ends = [for (var c = 0; c < columns; c++) c.isOdd ? cell * 0.2 : 0.0];
    for (var n = 0; n < items.length; n++) {
      var at = 0;
      for (var c = 1; c < columns; c++) {
        if (ends[c] < ends[at] - 1) at = c;
      }
      final place = placeOf(n, at);
      stacks[at].add((n, place));
      ends[at] += place.height + label;
    }

    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: side),
      sliver: SliverCrossAxisGroup(
        slivers: [
          for (final (c, stack) in stacks.indexed)
            SliverPadding(
              padding: EdgeInsets.only(top: 14 + (c.isOdd ? cell * 0.2 : 0)),
              // 높이를 미리 알려 주면 보이는 스티커만 그려도 스크롤 길이가 정확하다
              sliver: SliverVariedExtentList.builder(
                itemCount: stack.length,
                itemExtentBuilder: (i, _) =>
                    i < stack.length ? stack[i].$2.height + label : null,
                itemBuilder: (context, i) => _StickerTile(
                  items[stack[i].$1],
                  place: stack[i].$2,
                  cell: cell,
                  tilt: _tilts[stack[i].$1 % _tilts.length],
                  lines: lines,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StickerTile extends StatelessWidget {
  const _StickerTile(
    this.item, {
    required this.place,
    required this.cell,
    required this.tilt,
    required this.lines,
  });

  final Item item;
  final _Place place;
  final double cell;
  final double tilt;
  final int lines;

  @override
  Widget build(BuildContext context) {
    // 이름은 스티커 한가운데 밑에. 이웃 스티커가 넘어오는 가장자리는 비운다
    // (작은 옷이 한쪽에 치우쳐도 이름이 한 줄에 들어가게 가운데 쪽으로 조금 당긴다)
    final centre = (place.left + place.width / 2).clamp(
      cell * 0.44,
      cell * 0.56,
    );
    final half = math.min(centre, cell - centre) - 2;
    return InkWell(
      borderRadius: BorderRadius.circular(28),
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      onTap: () => _openDetail(context, item),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: place.left,
            width: place.width,
            top: 0,
            height: place.height,
            // Hero: 이 스티커가 상세 화면의 큰 스티커로 이어진다
            child: Hero(
              tag: 'item-${item.id}',
              child: Tilted(tilt, child: ItemPicture(item, radius: 18)),
            ),
          ),
          if (inLaundry(item, context.watch<PlanViewModel>().today))
            Positioned(
              left: math.max(2, place.left),
              top: place.height * 0.1,
              child: const StickerTag('세탁 중', tilt: -6, light: true),
            )
          else if (nextWear(item, context.watch<PlanViewModel>().today)
              case final day?)
            Positioned(
              left: math.max(2, place.left),
              top: place.height * 0.1,
              child: StickerTag(
                day,
                icon: Icons.event_available,
                tilt: -6,
                light: true,
              ),
            ),
          // 하트의 누르는 자리(48)는 스티커 쪽으로 넓혀, 이름이 스티커에 바로 붙어 보인다
          Positioned(
            left: centre - half,
            width: half * 2,
            top: place.height - 10,
            child: Align(
              alignment: Alignment.topCenter,
              child: Stack(
                children: [
                  Padding(
                    // 오른쪽은 보이는 하트 자리, 왼쪽은 합친 가운데를 맞추는 자리
                    padding: const EdgeInsets.fromLTRB(12, 15, 36, 0),
                    child: NameText(
                      item.name,
                      maxLines: lines,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                  ),
                  Positioned(right: 0, top: 0, child: _HeartButton(item)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 보기 2 — 색: 옷 색을 화면 끝까지 채운 띠. 스티커는 위 띠로 올라가 걸친다
/// (뒤에 그리는 띠가 앞 스티커를 덮으므로, 아래로 넘기면 밑단이 잘린다)
class _Band extends StatelessWidget {
  const _Band(this.item, this.index);

  final Item item;
  final int index;

  // 줄마다 다른 기울기와 자리 (0 = 하트 옆, 1 = 가장 왼쪽)
  static const _tilts = [5.0, -6.0, 3.0, -4.0];
  static const _shifts = [0.15, 1.0, 0.0, 0.7];

  @override
  Widget build(BuildContext context) {
    final liked = context.watch<ItemViewModel>().isInPalette(item.id);
    final today = context.watch<PlanViewModel>().today;
    final washing = inLaundry(item, today);
    final day = nextWear(item, today);
    final fg = onSwatch(item.swatch);
    final text = Theme.of(context).textTheme;
    // 큰 글씨에서는 이름 세 줄이 들어갈 만큼 높아진다
    final scale = MediaQuery.textScalerOf(context);
    final big = scale.scale(10) > 13;
    final base = math.max(96.0, scale.scale(big ? 98 : 72));
    final height = liked ? base + 52 : base;

    // 실제 비율 그대로, 신발 · 소품은 조금 작게
    final ratio = stickerRatio(item);
    final small = const {'신발', '포인트'}.contains(item.category);
    final width = math.min(
      (small ? 104.0 : 128.0) * (liked ? 1.25 : 1),
      (height + 14) / ratio,
    );
    final room = MediaQuery.sizeOf(context).width;
    final right =
        sideOf(context) +
        34 +
        ((room - 340) * 0.95).clamp(0.0, 48.0) * _shifts[index % 4];

    return AnimatedContainer(
      // 왜 움직이나: 최애의 띠가 넓어져, 무엇을 골랐는지 색 면적으로 보인다.
      duration: reduceMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      height: height,
      color: item.swatch,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: () => _openDetail(context, item),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: sideOf(context) + 4,
                right: right + math.max(width, 100) + 6,
                top: 0,
                bottom: 0,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NameText(
                      item.name,
                      maxLines: big ? 3 : 2,
                      style: text.titleLarge?.copyWith(color: fg),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (washing) '세탁 중' else if (day != null) '$day 입어요',
                        item.category,
                        if (item.code.isNotEmpty) item.code,
                      ].join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(color: fg),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: right,
                bottom: 9, // 기울어진 모서리도 띠 안에 든다
                width: width,
                height: width * ratio,
                child: Hero(
                  tag: 'item-${item.id}',
                  child: Tilted(_tilts[index % 4], child: ItemPicture(item)),
                ),
              ),
              Positioned(
                right: sideOf(context) - 14,
                top: 0,
                bottom: 0,
                child: Center(child: _HeartButton(item, color: fg)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
