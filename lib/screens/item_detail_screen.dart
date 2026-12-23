// 옷 상세 — 목록과 같은 ItemViewModel을 본다(코디 공유) + 수정 · 삭제 + Hero 전환
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/item.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../widgets/ai_suggestion_card.dart';
import '../widgets/app_style.dart';
import '../widgets/color_match.dart';
import '../widgets/garment.dart';
import '../widgets/motion.dart';
import 'item_form_screen.dart';

/// StatefulWidget: 수정 후 돌아오면 이 화면 안의 _card를 setState로 바꾼다.
/// (앱 전체가 같이 봐야 하는 코디는 Provider, 이 화면만 쓰는 값은 setState)
class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({super.key, required this.card});

  final Item card;

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  late Item _card = widget.card;
  bool _deleting = false;

  Future<void> _edit() async {
    // await: 폼 화면이 닫히며 돌려준 값(저장된 아이템)을 기다린다
    final saved = await Navigator.of(
      context,
    ).push<Item>(motionRoute(context, ItemFormScreen(initial: _card)));
    if (saved != null && mounted) setState(() => _card = saved);
  }

  Future<void> _delete() async {
    final vm = context.read<ItemViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    void say(String text) =>
        messenger.showSnackBar(SnackBar(content: Text(text)));
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('이 옷을 지울까요?'),
        content: Text('‘${_card.name}’\n지우면 되돌릴 수 없어요.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('취소'),
          ),
          FilledButton(
            key: const Key('btn-delete'),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => _deleting = true);
    try {
      await vm.delete(_card.id);
      say('삭제했습니다.');
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      say('삭제하지 못했습니다. 연결을 확인하고 다시 시도해 주세요.');
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    final inPalette = vm.isInPalette(_card.id);

    // 지우는 중에 뒤로 가면 응답이 온 뒤 다른 화면까지 닫히므로, 끝날 때까지 막는다
    return PopScope(
      canPop: !_deleting,
      child: Scaffold(
        appBar: AppBar(
          actions: [
            IconButton(
              tooltip: '수정',
              icon: const Icon(Icons.edit),
              onPressed: _deleting ? null : _edit,
            ),
            IconButton(
              tooltip: '삭제',
              icon: const Icon(Icons.delete_outline),
              onPressed: _deleting ? null : _delete,
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: ListView(
          padding: EdgeInsets.fromLTRB(sideOf(context), 4, sideOf(context), 32),
          children: [
            // 왜 움직이나: 목록에서 누른 그 옷이 이 화면의 큰 그림이 됐다는 맥락을 잇는다.
            // (Reduce Motion이면 motionRoute의 전환 시간이 0이라 날아가지 않고 바로 바뀐다)
            _ItemHeader(card: _card),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (!_card.owned) const Chip(label: Text('살까 고민 중')),
                Chip(label: Text('두께 · ${warmthLabels[_card.warmth]}')),
                Chip(label: Text('분위기 · ${_card.look}')),
              ],
            ),
            if (_card.note.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(_card.note),
            ],
            // 아직 사지 않은 후보는 코디에 담을 수 없다
            if (_card.owned) ...[
              const SizedBox(height: 24),
              FilledButton.icon(
                // 여기서 누르면 목록의 하트와 상단 코디 숫자도 같이 바뀐다
                onPressed: _deleting ? null : () => vm.togglePalette(_card.id),
                icon: Icon(inPalette ? Icons.favorite : Icons.favorite_border),
                label: Text(inPalette ? '코디에서 빼기' : '코디에 담기'),
              ),
            ],
            const SizedBox(height: 24),
            _NearbyColors(card: _card),
            const SizedBox(height: 16),
            AiSuggestionCard(card: _card),
          ],
        ),
      ),
    );
  }
}

/// 상세 위쪽 큰 그림 — 색 띠면 색면 전체, 옷장이면 카드 위의 옷
class _ItemHeader extends StatelessWidget {
  const _ItemHeader({required this.card});

  final Item card;

  @override
  Widget build(BuildContext context) {
    final band = context.watch<SettingsViewModel>().style == AppStyle.band;
    final theme = Theme.of(context);
    final radius = BorderRadius.circular(32);
    final fg = band ? onSwatch(card.swatch) : theme.colorScheme.onSurface;
    final tag = 'color-swatch-${card.id}';

    return SizedBox(
      height: 300,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (band)
            Hero(
              tag: tag,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: card.swatch,
                  borderRadius: radius,
                  border: swatchBorder,
                ),
              ),
            )
          else
            DecoratedBox(
              decoration: BoxDecoration(
                color: theme.cardTheme.color,
                borderRadius: radius,
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  card.image.isEmpty ? 24 : 12,
                  card.image.isEmpty ? 24 : 12,
                  card.image.isEmpty ? 24 : 12,
                  100,
                ),
                child: Hero(tag: tag, child: ItemPicture(card, radius: 22)),
              ),
            ),
          if (band && card.image.isNotEmpty)
            Positioned(
              top: 16,
              right: 16,
              width: 150,
              height: 180,
              child: ItemPicture(card, radius: 22),
            ),
          Padding(
            padding: const EdgeInsets.all(22),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  card.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineMedium?.copyWith(color: fg),
                ),
                const SizedBox(height: 2),
                Text(
                  [
                    card.category,
                    if (card.code.isNotEmpty) card.code,
                    card.hex.toUpperCase(),
                  ].join(' · '),
                  style: theme.textTheme.bodyMedium?.copyWith(color: fg),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 이 색과 가까운 내 옷 3벌 — 목록(Provider)을 기준으로 색 거리로 찾는다.
class _NearbyColors extends StatelessWidget {
  const _NearbyColors({required this.card});

  final Item card;

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<ItemViewModel>().lastLoaded;
    final matches = nearestColors(
      card.swatch,
      catalog,
      topN: 3,
      excludeId: card.id,
    );
    if (matches.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('이 색과 가까운 내 옷', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final m in matches)
              Expanded(
                child: Column(
                  children: [
                    ItemThumb(m.card, size: 72),
                    const SizedBox(height: 4),
                    Text(
                      m.card.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    Text(
                      '${m.similarity}%',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
