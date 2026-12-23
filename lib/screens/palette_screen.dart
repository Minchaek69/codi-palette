// 최애 — 하트를 누른 옷만 모아 스티커로 겹쳐 붙인다.
// 같은 ItemViewModel(Provider)을 보므로, 목록·상세에서 하트를 누르고 빼면 여기도 바로 바뀐다.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/item.dart';
import '../viewmodels/item_view_model.dart';
import '../widgets/app_style.dart';
import '../widgets/collage.dart';
import '../widgets/motion.dart';
import '../widgets/paper_bits.dart';
import '../widgets/state_views.dart';
import 'home_shell.dart';
import 'item_detail_screen.dart';

/// StatelessWidget: 스스로 바뀌는 상태 없이 ViewModel의 최애를 읽어 그린다.
class PaletteScreen extends StatelessWidget {
  const PaletteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    final items = vm.paletteItems;

    return Scaffold(
      backgroundColor: Paper.plain,
      appBar: AppBar(),
      body: ItemsLoader(
        builder: (all) => items.isEmpty
            ? EmptyView(
                title: '최애를\n골라 볼까요?',
                message: '아직 최애가 없어요.',
                hint: '옷장에서 하트를 누르면 여기에 모이고, 오늘 코디에서도 먼저 골라 드려요.',
                button: '옷장으로 가기',
                stickers: all,
                onPressed: () {
                  context.read<HomeTab>().go(HomeTab.closet);
                  Navigator.of(context).pop();
                },
              )
            : _Liked(items, onRemove: (i) => toggleFavorite(context, i)),
      ),
    );
  }
}

class _Liked extends StatelessWidget {
  const _Liked(this.items, {required this.onRemove});

  final List<Item> items;
  final ValueChanged<Item> onRemove;

  /// 한 벌로 입을 수 있는 묶음인가 — 같은 종류가 겹치면 콜라주 자리도 겹친다
  bool get _isOneOutfit {
    final kinds = [
      for (final i in items)
        if (i.category != '포인트') i.category,
    ];
    return kinds.toSet().length == kinds.length &&
        items.length - kinds.length <= 3 &&
        kinds.length > 1 &&
        !(kinds.contains('원피스') &&
            (kinds.contains('상의') || kinds.contains('하의')));
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: EdgeInsets.fromLTRB(
      sideOf(context),
      0,
      sideOf(context),
      bottomOf(context),
    ),
    children: [
      Padding(
        padding: const EdgeInsets.only(left: 4),
        child: BigTitle('최애\n${items.length}벌'),
      ),
      const SizedBox(height: 22),
      if (_isOneOutfit) ...[
        // 한 벌이 되면 입은 모습대로 겹쳐 붙인다 — 배색이 한눈에 보인다
        OutfitCollage(items, aspectRatio: 0.92),
        const SizedBox(height: 20),
        for (final i in items)
          Row(
            children: [
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  i.name,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: '${i.name} 최애 빼기',
                onPressed: () => onRemove(i),
                icon: const Icon(Icons.favorite, size: 20, color: inkColor),
              ),
            ],
          ),
      ] else
        StickerPile(
          items,
          // 세 벌까지는 한 줄 부채, 네 벌은 두 벌씩
          columns: switch (items.length) {
            1 => 1,
            2 || 4 => 2,
            _ => 3,
          },
          onTap: (i) => Navigator.of(
            context,
          ).push(motionRoute(context, ItemDetailScreen(card: i))),
          onRemove: onRemove,
          removeLabel: '최애 빼기',
        ),
    ],
  );
}
