// 화면 1 — 목록: json-server GET → FutureBuilder로 로딩 · 오류 · 빈 · 데이터 4상태
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config.dart';
import '../models/item.dart';
import '../viewmodels/item_view_model.dart';
import '../widgets/app_drawer.dart';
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

    return Scaffold(
      appBar: AppBar(
        // 데모 사이트(서버 없음)에서는 제목에 표시해 json-server 버전과 헷갈리지 않게 한다
        title: Text(demoMode ? '코디 팔레트 · 데모' : '코디 팔레트'),
        actions: [
          // 팔레트에 담은 색 수 — 상세 화면에서 바꿔도 여기 숫자가 같이 바뀐다 (Provider 공유)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Chip(
              avatar: const Icon(Icons.palette, size: 18),
              label: Text('${vm.paletteCount}'),
            ),
          ),
          IconButton(
            tooltip: '새로고침',
            icon: const Icon(Icons.refresh),
            onPressed: vm.load,
          ),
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
            return ErrorView(message: '${snapshot.error}', onRetry: vm.load);
          }
          final colors = snapshot.data ?? const <Item>[];
          // ③ 빈
          if (colors.isEmpty) return const EmptyView();
          // ④ 데이터
          return RefreshIndicator(
            onRefresh: () async => vm.load(),
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 88),
              itemCount: colors.length,
              itemBuilder: (context, i) => ItemTile(colors[i]),
            ),
          );
        },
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

/// 아이템 한 줄. 왼쪽 색 견본은 Hero로 상세 화면의 큰 견본과 이어진다.
class ItemTile extends StatelessWidget {
  const ItemTile(this.card, {super.key});

  final Item card;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    final inPalette = vm.isInPalette(card.id);
    return ListTile(
      // Hero: 목록의 색 견본이 상세 화면 위쪽 큰 견본으로 이어진다
      leading: Hero(
        tag: 'color-swatch-${card.id}',
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: card.swatch,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.black12),
          ),
        ),
      ),
      title: Text(card.name),
      subtitle: Text(
        card.code.isEmpty ? card.category : '${card.category} · ${card.code}',
      ),
      trailing: IconButton(
        tooltip: inPalette ? '코디에서 빼기' : '코디에 담기',
        icon: Icon(inPalette ? Icons.favorite : Icons.favorite_border),
        color: inPalette ? Colors.pink : null,
        onPressed: () => vm.togglePalette(card.id),
      ),
      onTap: () => Navigator.of(
        context,
      ).push(motionRoute(context, ItemDetailScreen(card: card))),
    );
  }
}
