// 화면 1 — 목록: json-server GET → FutureBuilder로 로딩 · 오류 · 빈 · 데이터 4상태
// 데이터는 두 가지 스타일로 본다: 색 띠(색이 주인공) / 옷장(옷 모양이 주인공)
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../models/item.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/garment.dart';
import '../widgets/motion.dart';
import '../widgets/state_views.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart';

/// StatelessWidget: 이 화면은 상태를 직접 갖지 않는다. 상태는 ItemViewModel(Provider)에 있다.
class ItemListScreen extends StatelessWidget {
  const ItemListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // watch: ViewModel이 notifyListeners()하면 이 화면이 다시 그려진다
    final vm = context.watch<ItemViewModel>();
    final settings = context.watch<SettingsViewModel>();

    return Scaffold(
      appBar: AppBar(
        // 데모 사이트(서버 없음)에서는 제목에 표시해 json-server 버전과 헷갈리지 않게 한다
        title: Text(demoMode ? '코디 팔레트 · 데모' : '코디 팔레트'),
        actions: [
          // 팔레트에 담은 색 수 — 상세 화면에서 바꿔도 여기 숫자가 같이 바뀐다 (Provider 공유)
          Chip(
            avatar: const Icon(Icons.palette_outlined, size: 18),
            label: Text('${vm.paletteCount}'),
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
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            // 스타일 전환 — 화면 전체의 바탕색도 함께 바뀐다
            child: SegmentedButton<AppStyle>(
              expandedInsets: EdgeInsets.zero,
              showSelectedIcon: false,
              segments: [
                for (final s in AppStyle.values)
                  ButtonSegment(value: s, label: Text(s.label)),
              ],
              selected: {settings.style},
              onSelectionChanged: (s) => settings.setStyle(s.first),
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
                return RefreshIndicator(
                  onRefresh: () async => vm.load(),
                  child: settings.style == AppStyle.band
                      ? _BandList(items)
                      : _ClosetGrid(items),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(
          context,
        ).push(motionRoute(context, const ItemFormScreen())),
        icon: const Icon(Icons.add),
        label: const Text('아이템 추가'),
      ),
    );
  }
}

const _listPadding = EdgeInsets.fromLTRB(16, 0, 16, 96);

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

/// 스타일 1 — 색 띠: 옷 색을 끊김 없는 넓은 띠로 쌓는다
class _BandList extends StatelessWidget {
  const _BandList(this.items);

  final List<Item> items;

  @override
  Widget build(BuildContext context) {
    const r = Radius.circular(28);
    return ListView.builder(
      padding: _listPadding,
      itemCount: items.length,
      itemBuilder: (context, i) => _Band(
        items[i],
        radius: BorderRadius.vertical(
          top: i == 0 ? r : Radius.zero,
          bottom: i == items.length - 1 ? r : Radius.zero,
        ),
      ),
    );
  }
}

class _Band extends StatelessWidget {
  const _Band(this.item, {required this.radius});

  final Item item;
  final BorderRadius radius;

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
      height: inPalette ? 116 : 74,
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
      padding: _listPadding,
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
