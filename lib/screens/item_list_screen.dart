// 옷장 탭 — 내 옷 목록: json-server GET → FutureBuilder로 로딩 · 오류 · 빈 · 데이터 4상태
// 데이터는 두 가지 스타일로 본다: 색 띠(색이 주인공) / 옷장(옷 모양이 주인공)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../models/item.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_style.dart';
import '../widgets/garment.dart';
import '../widgets/motion.dart';
import '../widgets/state_views.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart';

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
    final settings = context.watch<SettingsViewModel>();

    return Scaffold(
      appBar: AppBar(
        // 데모 사이트(서버 없음)에서는 제목에 표시해 json-server 버전과 헷갈리지 않게 한다
        title: Text(demoMode ? '내 옷장 · 데모' : '내 옷장'),
        actions: [
          // 코디에 담은 옷 수 — 상세 화면에서 바꿔도 여기 숫자가 같이 바뀐다 (Provider 공유)
          Semantics(
            label: '코디에 담은 옷 ${vm.paletteCount}벌',
            excludeSemantics: true,
            child: Tooltip(
              message: '코디에 담은 옷 수',
              child: Chip(
                avatar: const Icon(Icons.palette_outlined, size: 18),
                label: Text('${vm.paletteCount}'),
              ),
            ),
          ),
          IconButton(
            tooltip: '새로고침',
            icon: const Icon(Icons.refresh),
            onPressed: vm.load,
          ),
          const SizedBox(width: 8),
        ],
      ),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              sideOf(context),
              4,
              sideOf(context),
              12,
            ),
            // 스타일 전환 — 화면 전체의 바탕색도 함께 바뀐다
            child: SegmentedButton<AppStyle>(
              expandedInsets: EdgeInsets.zero,
              showSelectedIcon: false,
              segments: [
                for (final s in AppStyle.values)
                  ButtonSegment(value: s, label: Text(s.label)),
              ],
              selected: {settings.style},
              onSelectionChanged: (s) =>
                  warnIfNotSaved(context, settings.setStyle(s.first)),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Item>>(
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
                    onRetry: vm.load,
                  );
                }
                final items = snapshot.data ?? const <Item>[];
                // ③ 빈
                if (items.isEmpty) return const EmptyView();
                // ④ 데이터
                final shown = _category == null
                    ? items
                    : items.where((i) => i.category == _category).toList();
                return Column(
                  children: [
                    _CategoryFilter(
                      items: items,
                      selected: _category,
                      onSelected: (c) => setState(() => _category = c),
                    ),
                    Expanded(
                      child: shown.isEmpty
                          ? _NoMatch(
                              onShowAll: () => setState(() => _category = null),
                            )
                          : RefreshIndicator(
                              onRefresh: () async => vm.load(),
                              child: settings.style == AppStyle.band
                                  ? _BandList(shown)
                                  : _ClosetGrid(shown),
                            ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
      // 넓은 창에서도 가운데로 모은 목록의 오른쪽 아래에 붙인다
      floatingActionButton: Padding(
        padding: EdgeInsets.only(right: sideOf(context) - 16),
        child: FloatingActionButton.extended(
          heroTag: 'fab-closet',
          onPressed: () => Navigator.of(
            context,
          ).push(motionRoute(context, const ItemFormScreen())),
          icon: const Icon(Icons.add),
          label: const Text('옷 추가'),
        ),
      ),
    );
  }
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
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    padding: EdgeInsets.fromLTRB(sideOf(context), 0, sideOf(context), 8),
    child: Row(
      spacing: 8,
      children: [
        for (final c in [null, ...itemCategories])
          ChoiceChip(
            showCheckmark: false,
            label: Text(
              c == null
                  ? '전체 ${items.length}'
                  : '$c ${items.where((i) => i.category == c).length}',
            ),
            selected: selected == c,
            onSelected: (_) => onSelected(c),
          ),
      ],
    ),
  );
}

/// 옷장은 비지 않았지만 고른 종류의 옷이 없을 때
class _NoMatch extends StatelessWidget {
  const _NoMatch({required this.onShowAll});

  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 96),
      child: Column(
        children: [
          const Icon(Icons.filter_list_off, size: 48),
          const SizedBox(height: 12),
          const Text('이 종류의 옷은 아직 없어요.'),
          const SizedBox(height: 8),
          TextButton(onPressed: onShowAll, child: const Text('전체 보기')),
        ],
      ),
    ),
  );
}

EdgeInsets _listPadding(BuildContext context) =>
    EdgeInsets.fromLTRB(sideOf(context), 0, sideOf(context), 96);

void _openDetail(BuildContext context, Item item) => Navigator.of(
  context,
).push(motionRoute(context, ItemDetailScreen(card: item)));

/// 하트 버튼 — 두 스타일이 같이 쓴다
class _HeartButton extends StatelessWidget {
  const _HeartButton(this.item, {this.color});

  final Item item;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    final inPalette = vm.isInPalette(item.id);
    return IconButton(
      tooltip: inPalette ? '코디에서 빼기' : '코디에 담기',
      icon: Icon(inPalette ? Icons.favorite : Icons.favorite_border),
      color: color,
      onPressed: () => vm.togglePalette(item.id),
    );
  }
}

/// 스타일 1 — 색 띠: 옷 색을 넓은 띠로 쌓는다
class _BandList extends StatelessWidget {
  const _BandList(this.items);

  final List<Item> items;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      // 저장 · 삭제 뒤 목록을 다시 읽어도 보던 자리로 돌아온다
      key: const PageStorageKey('closet-band'),
      padding: _listPadding(context),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, i) => _Band(items[i]),
    );
  }
}

class _Band extends StatelessWidget {
  const _Band(this.item);

  final Item item;
  static final radius = BorderRadius.circular(24);

  @override
  Widget build(BuildContext context) {
    final inPalette = context.watch<ItemViewModel>().isInPalette(item.id);
    final fg = onSwatch(item.swatch);
    return AnimatedContainer(
      // 왜 움직이나: 코디에 담은 옷의 띠가 넓어져, 무엇을 골랐는지 색 면적으로 보인다.
      duration: reduceMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      height: inPalette ? 120 : 80,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Hero: 이 띠가 상세 화면의 큰 색면으로 이어진다
          Hero(
            tag: 'color-swatch-${item.id}',
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: item.swatch,
                borderRadius: radius,
                border: swatchBorder,
              ),
            ),
          ),
          Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: radius,
              onTap: () => _openDetail(context, item),
              child: Padding(
                padding: const EdgeInsets.only(left: 20, right: 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(
                              context,
                            ).textTheme.titleMedium?.copyWith(color: fg),
                          ),
                          Text(
                            item.code.isEmpty
                                ? item.category
                                : '${item.category} · ${item.code}',
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(color: fg),
                          ),
                        ],
                      ),
                    ),
                    if (item.image.isNotEmpty)
                      SizedBox.square(dimension: 54, child: ItemPicture(item)),
                    _HeartButton(item, color: fg),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 스타일 2 — 옷장: 종류별 옷 모양을 그 옷의 색으로 보여 준다
class _ClosetGrid extends StatelessWidget {
  const _ClosetGrid(this.items);

  final List<Item> items;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return GridView.builder(
      key: const PageStorageKey('closet-grid'),
      padding: _listPadding(context),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 240,
        mainAxisExtent: 196,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: items.length,
      itemBuilder: (context, i) {
        final item = items[i];
        return Material(
          color: Theme.of(context).cardTheme.color,
          borderRadius: BorderRadius.circular(28),
          child: InkWell(
            borderRadius: BorderRadius.circular(28),
            onTap: () => _openDetail(context, item),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 22, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        // Hero: 옷 그림이 상세 화면의 큰 그림으로 이어진다
                        child: Hero(
                          tag: 'color-swatch-${item.id}',
                          child: SizedBox(
                            width: double.infinity,
                            child: ItemPicture(item, radius: 18),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: text.titleSmall,
                      ),
                      Row(
                        children: [
                          // 사진을 넣어도 등록한 색을 알 수 있게 작은 점으로 남긴다
                          if (item.image.isNotEmpty) ...[
                            CircleAvatar(
                              radius: 5,
                              backgroundColor: item.swatch,
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(item.category, style: text.bodySmall),
                        ],
                      ),
                    ],
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: Material(
                    // 사진 위에서도 하트가 보이게 바탕을 깐다
                    color: item.image.isEmpty
                        ? Colors.transparent
                        : Theme.of(context).cardTheme.color,
                    shape: const CircleBorder(),
                    child: _HeartButton(item),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
