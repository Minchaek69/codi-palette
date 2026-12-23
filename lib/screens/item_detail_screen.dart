// 옷 상세 — 목록과 같은 ItemViewModel을 본다(하트 공유) + 수정 · 삭제 + Hero 전환
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/color_kin.dart';
import '../logic/buy_look.dart';
import '../logic/josa.dart';
import '../models/item.dart';
import '../viewmodels/item_view_model.dart';
import '../widgets/ai_suggestion_card.dart';
import '../widgets/app_style.dart';
import '../widgets/care_card.dart';
import '../widgets/collage.dart';
import '../widgets/garment.dart';
import '../widgets/motion.dart';
import '../widgets/paper_bits.dart';
import '../widgets/sticker_size.dart';
import '../widgets/wear_record.dart';
import '../widgets/wear_when_sheet.dart';
import 'item_form_screen.dart';
import 'style_one_screen.dart';

/// 하트를 켜고 끈다. 저장하지 못해 되돌아갔으면 알려 준다 (목록 · 상세 · 최애 화면이 같이 쓴다)
Future<void> toggleFavorite(BuildContext context, Item item) async {
  final messenger = ScaffoldMessenger.of(context);
  if (await context.read<ItemViewModel>().togglePalette(item.id)) return;
  messenger
    ..clearSnackBars() // 빨리 여러 번 눌러도 안내는 하나만
    ..showSnackBar(
      const SnackBar(content: Text('최애를 저장하지 못했어요. 연결을 확인하고 다시 눌러 주세요.')),
    );
}

/// StatefulWidget: 수정 후 돌아오면 이 화면 안의 _saved를 setState로 바꾼다.
/// (앱 전체가 같이 봐야 하는 하트는 Provider, 이 화면만 쓰는 값은 setState)
class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({super.key, required this.card});

  final Item card;

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  late Item _saved = widget.card;
  bool _deleting = false;

  /// 목록에 있으면 그 값(하트 · 입을 날이 늘 최신), 없으면 받아 온 값
  Item get _card => context.read<ItemViewModel>().itemOf(_saved.id) ?? _saved;

  Future<void> _edit() async {
    // await: 폼 화면이 닫히며 돌려준 값(저장된 아이템)을 기다린다
    final saved = await Navigator.of(
      context,
    ).push<Item>(motionRoute(context, ItemFormScreen(initial: _card)));
    if (saved != null && mounted) setState(() => _saved = saved);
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
    final liked = vm.isInPalette(_card.id);
    final text = Theme.of(context).textTheme;
    final side = sideOf(context);
    // 지우는 중에 뒤로 가면 응답이 온 뒤 다른 화면까지 닫히므로, 끝날 때까지 막는다
    return PopScope(
      canPop: !_deleting,
      child: Scaffold(
        backgroundColor: tintPaper(_card.swatch),
        appBar: AppBar(
          actions: [
            IconButton(
              tooltip: '수정',
              icon: const Icon(Icons.edit_outlined),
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
        body: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(side, 0, side, bottomOf(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              BigTitle(_card.name, maxLines: 3),
              const SizedBox(height: 8),
              _Facts(_card),
              if (_card.owned) _Ways(_card),
              Measured([_card], builder: (context) => _Hero(_card)),
              if (_card.note.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(
                  _card.note,
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              // 아직 사지 않은 위시는 최애로 담거나 입을 날을 정할 수 없다
              if (_card.owned) ...[
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _deleting
                            ? null
                            : () => Navigator.of(context).push(
                                motionRoute<void>(
                                  context,
                                  StyleOneScreen(start: _card),
                                ),
                              ),
                        icon: const Icon(Icons.checkroom),
                        label: const Text('이 옷으로 코디'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // 여기서 누르면 목록의 하트와 위쪽 하트 숫자도 같이 바뀐다
                    RoundButton(
                      tooltip: liked ? '최애 빼기' : '최애로 담기',
                      icon: liked ? Icons.favorite : Icons.favorite_border,
                      onPressed: _deleting
                          ? null
                          : () => toggleFavorite(context, _card),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                WearDays(_card, enabled: !_deleting),
                const SizedBox(height: 24),
                WearRecord(_card, enabled: !_deleting),
                const SizedBox(height: 24),
                CareCard(_card, enabled: !_deleting),
              ],
              const SizedBox(height: 40),
              _NearbyColors(card: _card),
              AiSuggestionCard(card: _card),
            ],
          ),
        ),
      ),
    );
  }
}

/// 색 이름 · 종류 · 두께 · 분위기 · 품번 — 색은 작은 점으로 함께 보여 준다
class _Facts extends StatelessWidget {
  const _Facts(this.card);

  final Item card;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Tooltip(
        message: card.hex.toUpperCase(),
        excludeFromSemantics: true,
        child: Container(
          width: 18,
          height: 18,
          decoration: BoxDecoration(
            color: card.swatch,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
          ),
        ),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          [
            colorNameOfItem(card),
            card.category,
            warmthLabels[card.warmth]!,
            card.look,
            if (card.code.isNotEmpty) card.code,
          ].join(' · '),
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ),
    ],
  );
}

/// 가진 옷과 몇 가지로 돌려 입을 수 있는지. StatefulWidget: 옷장이 그대로면 다시 세지 않는다
class _Ways extends StatefulWidget {
  const _Ways(this.card);

  final Item card;

  @override
  State<_Ways> createState() => _WaysState();
}

class _WaysState extends State<_Ways> {
  Object? _from;
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    final closet = context.watch<ItemViewModel>().lastLoaded;
    final from = Object.hash(
      widget.card,
      Object.hashAll([
        for (final i in closet) (i.id, i.hex, i.warmth, i.look, i.category),
      ]),
    );
    if (_from != from) {
      _from = from;
      _count = waysInYear(widget.card, [
        for (final i in closet)
          if (i.id != widget.card.id) i,
      ]);
    }
    if (_count == 0) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Text(
        '가진 옷과 ${josa(waysText(_count), '으로', '로')} 돌려 입을 수 있어요',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}

/// 큰 옷 사진. 위시면 이름표를 붙인다
class _Hero extends StatelessWidget {
  const _Hero(this.card);

  final Item card;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // 낮은 화면에서도 '이 옷으로 코디'까지 한눈에 보이게 화면 높이의 절반까지만
      final ratio = stickerRatio(card);
      final height = math.min(
        box.maxWidth * 0.94 * ratio,
        MediaQuery.sizeOf(context).height / 2,
      );
      final width = height / ratio;
      final edge = (box.maxWidth - width) / 2; // 스티커 옆에 남는 자리
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 18),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // 왜 움직이나: 목록에서 누른 그 스티커가 이 화면의 큰 스티커가 됐다는 맥락을 잇는다.
            // (Reduce Motion이면 motionRoute의 전환 시간이 0이라 날아가지 않고 바로 바뀐다)
            SizedBox(
              width: width,
              height: height,
              child: Hero(
                tag: 'item-${card.id}',
                child: ItemPicture(card, radius: 24),
              ),
            ),
            if (!card.owned)
              Positioned(
                left: math.max(0, edge - 52),
                top: height * 0.02,
                child: const StickerTag('위시'),
              ),
          ],
        ),
      );
    },
  );
}

/// 이 색과 가까운 내 옷 — 정말 비슷한 것만, 숫자 대신 말로 알려 준다
class _NearbyColors extends StatelessWidget {
  const _NearbyColors({required this.card});

  final Item card;

  @override
  Widget build(BuildContext context) {
    final closet = context.watch<ItemViewModel>().lastLoaded;
    final text = Theme.of(context).textTheme;
    if (closet.every((i) => i.id == card.id)) return const SizedBox.shrink();
    final matches = closestColors(
      card.swatch,
      closet,
      within: closeGap,
      except: {card.id},
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('이 색과 가까운 내 옷', style: text.titleLarge),
        const SizedBox(height: 6),
        if (matches.isEmpty)
          const Text('비슷한 색은 아직 없어요.')
        else
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (n, m) in matches.indexed)
                Expanded(
                  child: Column(
                    children: [
                      AspectRatio(
                        aspectRatio: 1,
                        child: Tilted(
                          const [-6.0, 4.0, -3.0][n],
                          child: ItemPicture(m.item),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: NameText(
                          m.item.name,
                          maxLines: 3,
                          textAlign: TextAlign.center,
                          style: text.titleSmall,
                        ),
                      ),
                      Text(
                        kinWord(m.gap)!,
                        textAlign: TextAlign.center,
                        style: text.bodySmall,
                      ),
                    ],
                  ),
                ),
              // 한두 벌뿐이면 왼쪽에 모아 둔다
              for (var n = matches.length; n < 3; n++)
                const Expanded(child: SizedBox.shrink()),
            ],
          ),
        const SizedBox(height: 32),
      ],
    );
  }
}
