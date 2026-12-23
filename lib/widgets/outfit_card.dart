// 코디 카드 — 옷 한 벌을 크게 보여 주고, 고른 이유 · 챙길 것 · 빠진 옷을 함께 적는다.
//   색 띠   : 옷 색으로 채운 타일
//   옷 그림 : 바닥에 펼쳐 놓은 옷
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/outfit.dart';
import '../models/item.dart';
import '../screens/item_detail_screen.dart';
import '../viewmodels/settings_view_model.dart';
import 'garment.dart';
import 'motion.dart';

class OutfitCard extends StatelessWidget {
  const OutfitCard({
    super.key,
    required this.outfit,
    this.label,
    this.labelIcon,
    this.onFindMissing,
    this.actions = const [],
  });

  final Outfit outfit;
  final String? label; // 카드 위쪽 한 줄 (예: 입기로 한 코디)
  final IconData? labelIcon;
  final VoidCallback? onFindMissing; // 빠진 옷 찾기 (없으면 버튼을 숨긴다)
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final band = context.watch<SettingsViewModel>().style == AppStyle.band;
    final o = outfit;
    return Material(
      color: theme.cardTheme.color,
      borderRadius: BorderRadius.circular(28),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (label != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
              child: Row(
                children: [
                  if (labelIcon != null) ...[
                    Icon(labelIcon, size: 20, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(label!, style: theme.textTheme.titleSmall),
                  ),
                ],
              ),
            ),
          _FlatLay(o.items, band: band),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final r in o.reasons) _Note(Icons.check, r),
                for (final c in o.cautions) _Note(Icons.info_outline, c),
                if (o.missing.isNotEmpty) ...[
                  _Note(
                    Icons.checkroom_outlined,
                    '옷장에 없는 종류: ${o.missing.join(', ')}',
                  ),
                  if (onFindMissing != null)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: onFindMissing,
                        icon: const Icon(Icons.shopping_bag_outlined),
                        label: const Text('쇼핑에서 살펴보기'),
                      ),
                    ),
                ],
                if (actions.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(spacing: 8, runSpacing: 8, children: actions),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

void _openDetail(BuildContext context, Item item) => Navigator.of(
  context,
).push(motionRoute(context, ItemDetailScreen(card: item)));

/// 색 타일 — 옷 색을 가득 채우고 이름을 아래에. 사진이 있으면 오른쪽 위에 얹는다
class _ColorTile extends StatelessWidget {
  const _ColorTile(this.item);

  final Item item;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final fg = onSwatch(item.swatch);
    return Padding(
      padding: const EdgeInsets.all(3),
      child: Material(
        color: item.swatch,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: swatchBorder.top,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => _openDetail(context, item),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 132),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.category,
                          style: text.labelSmall?.copyWith(color: fg),
                        ),
                      ),
                      if (item.image.isNotEmpty)
                        SizedBox.square(
                          dimension: 52,
                          child: ItemPicture(item),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleSmall?.copyWith(color: fg),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 옷을 바닥에 펼쳐 놓은 모습 — 세 벌까지는 한 줄, 그보다 많으면 두 줄
class _FlatLay extends StatelessWidget {
  const _FlatLay(this.items, {required this.band});

  final List<Item> items;
  final bool band;

  @override
  Widget build(BuildContext context) {
    final split = items.length <= 3 ? items.length : items.length ~/ 2;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        children: [
          for (final row in [items.take(split), items.skip(split)])
            if (row.isNotEmpty)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final i in row)
                    Expanded(child: band ? _ColorTile(i) : _FlatTile(i)),
                ],
              ),
        ],
      ),
    );
  }
}

class _FlatTile extends StatelessWidget {
  const _FlatTile(this.item);

  final Item item;

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(20),
    onTap: () => _openDetail(context, item),
    child: Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          SizedBox(
            height: 116,
            width: double.infinity,
            child: ItemPicture(item, radius: 18),
          ),
          const SizedBox(height: 6),
          Text(
            item.name,
            maxLines: 2,
            textAlign: TextAlign.center,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
  );
}

class _Note extends StatelessWidget {
  const _Note(this.icon, this.message);

  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(child: Text(message, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
