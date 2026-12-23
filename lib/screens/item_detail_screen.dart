// 화면 2 — 상세: 목록과 같은 ItemViewModel을 본다(팔레트 공유) + Hero 색 견본 전환
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/item.dart';
import '../viewmodels/item_view_model.dart';
import '../widgets/ai_suggestion_card.dart';
import '../widgets/color_match.dart';
import '../widgets/motion.dart';
import 'item_form_screen.dart';

/// StatefulWidget: 수정 후 돌아오면 이 화면 안의 _card를 setState로 바꾼다.
/// (앱 전체가 같이 봐야 하는 팔레트는 Provider, 이 화면만 쓰는 값은 setState)
class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({super.key, required this.card});

  final Item card;

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  late Item _card = widget.card;

  Future<void> _edit() async {
    // await: 폼 화면이 닫히며 돌려준 값(저장된 아이템)을 기다린다
    final saved = await Navigator.of(
      context,
    ).push<Item>(motionRoute(context, ItemFormScreen(initial: _card)));
    if (saved != null && mounted) setState(() => _card = saved);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    final inPalette = vm.isInPalette(_card.id);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_card.name),
        actions: [
          IconButton(
            tooltip: '수정',
            icon: const Icon(Icons.edit),
            onPressed: _edit,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            // 왜 움직이나: 목록에서 누른 그 색이 이 화면의 큰 견본이 됐다는 맥락을 잇는다.
            // (Reduce Motion이면 motionRoute의 전환 시간이 0이라 날아가지 않고 바로 바뀐다)
            child: Hero(
              tag: 'color-swatch-${_card.id}',
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  color: _card.swatch,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.black12),
                ),
                alignment: Alignment.bottomRight,
                padding: const EdgeInsets.all(10),
                child: Text(
                  _card.hex.toUpperCase(),
                  style: TextStyle(
                    color: onSwatch(_card.swatch),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(_card.name, style: text.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 4),
          Text(
            _card.code.isEmpty
                ? _card.category
                : '${_card.category} · ${_card.code}',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(_card.note.isEmpty ? '(메모 없음)' : _card.note),
          const SizedBox(height: 24),
          FilledButton.tonalIcon(
            // 여기서 누르면 목록의 하트와 상단 팔레트 숫자도 같이 바뀐다
            onPressed: () => vm.togglePalette(_card.id),
            icon: Icon(inPalette ? Icons.favorite : Icons.favorite_border),
            label: Text(inPalette ? '코디에서 빼기' : '코디에 담기'),
          ),
          const SizedBox(height: 24),
          _NearbyColors(card: _card),
          const SizedBox(height: 16),
          AiSuggestionCard(card: _card),
        ],
      ),
    );
  }
}

/// 이 색과 가까운 아이템 3개 — 목록(Provider)을 기준으로 색 거리로 찾는다.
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
        Text('이 색과 가까운 아이템', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final m in matches)
              Expanded(
                child: Column(
                  children: [
                    Container(
                      height: 44,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: m.card.swatch,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.black12),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(m.card.name, style: Theme.of(context).textTheme.bodySmall),
                    Text('${m.similarity}%',
                        style: Theme.of(context).textTheme.labelSmall),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
