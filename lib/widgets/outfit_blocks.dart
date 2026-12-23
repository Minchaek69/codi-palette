// 옷 블록 — 겉옷 · 윗옷 · 아래옷 · 신발을 장난감 블록처럼 쌓아 한 사람을 만든다.
// 블록마다 옆으로 밀거나 화살표를 눌러 옷을 바꾸고, 자물쇠로 고정한다.
import 'dart:async';

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../logic/inspire.dart';
import '../models/item.dart';
import '../viewmodels/settings_view_model.dart';
import 'garment.dart';
import 'motion.dart';

/// 옆으로 미는 목록을 마우스로도 끌 수 있게 한다. 앱 전체에 켜면 글 칸에서
/// 마우스로 글자를 고를 수 없게 되어(화면이 대신 밀린다) 필요한 곳만 감싼다.
class MouseDrag extends StatelessWidget {
  const MouseDrag({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
    behavior: ScrollConfiguration.of(
      context,
    ).copyWith(dragDevices: PointerDeviceKind.values.toSet()),
    child: child,
  );
}

class OutfitBlocks extends StatelessWidget {
  const OutfitBlocks({
    super.key,
    required this.options,
    required this.blocks,
    required this.locked,
    required this.spin,
    required this.onPick,
    required this.onLock,
    required this.onAdd,
  });

  final BlockOptions options;
  final Blocks blocks;
  final Set<BlockSlot> locked;
  final int spin; // 무작위를 누를 때마다 1씩 커진다 → 고정하지 않은 블록이 돈다
  final void Function(BlockSlot slot, Item? item) onPick;
  final ValueChanged<BlockSlot> onLock;
  final ValueChanged<BlockSlot> onAdd;

  // 작은 폰에서도 신발까지 한눈에 들어오는 높이
  static const _gap = 8.0;
  static const _heights = {
    BlockSlot.outer: 96.0,
    BlockSlot.top: 108.0,
    BlockSlot.bottom: 108.0,
    BlockSlot.shoes: 96.0,
  };

  @override
  Widget build(BuildContext context) {
    final dress = isDress(blocks[BlockSlot.top]);
    return Column(
      children: [
        for (final slot in BlockSlot.values)
          // 원피스는 아래옷 자리까지 덮는다
          if (!(dress && slot == BlockSlot.bottom)) ...[
            if (slot != BlockSlot.outer) const _Pegs(),
            ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: SizedBox(
                height:
                    _heights[slot]! +
                    (dress && slot == BlockSlot.top
                        ? _gap + _heights[BlockSlot.bottom]!
                        : 0),
                width: double.infinity,
                child: options[slot]!.isEmpty
                    ? _EmptyBlock(slot, onAdd: () => onAdd(slot))
                    : _Block(
                        // 고를 옷이 달라지면 블록을 새로 만들어 자리를 맞춘다
                        key: ValueKey(
                          '${slot.name}:${options[slot]!.map((i) => i?.id)}',
                        ),
                        slot: slot,
                        options: options[slot]!,
                        pick: blocks[slot],
                        locked: locked.contains(slot),
                        spin: spin,
                        onPick: (item) => onPick(slot, item),
                        onLock: () => onLock(slot),
                      ),
              ),
            ),
          ],
      ],
    );
  }
}

/// 블록 사이를 잇는 돌기
class _Pegs extends StatelessWidget {
  const _Pegs();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: OutfitBlocks._gap,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < 2; i++)
          Container(
            width: 36,
            margin: const EdgeInsets.symmetric(horizontal: 14),
            color: Theme.of(context).colorScheme.outlineVariant,
          ),
      ],
    ),
  );
}

class _Block extends StatefulWidget {
  const _Block({
    super.key,
    required this.slot,
    required this.options,
    required this.pick,
    required this.locked,
    required this.spin,
    required this.onPick,
    required this.onLock,
  });

  final BlockSlot slot;
  final List<Item?> options;
  final Item? pick;
  final bool locked;
  final int spin;
  final ValueChanged<Item?> onPick;
  final VoidCallback onLock;

  @override
  State<_Block> createState() => _BlockState();
}

class _BlockState extends State<_Block> {
  // 끝에서 처음으로 이어지도록 쪽 번호를 크게 잡고 나머지로 옷을 찾는다
  late int _page = widget.options.length * 1000 + _index;
  late final _pages = PageController(initialPage: _page);
  int _run = 0; // 마지막 움직임만 _moving을 끄게 하는 번호표
  bool _moving = false; // 버튼 · 무작위로 움직이는 동안 지나가는 쪽은 고른 것이 아니다

  int get _count => widget.options.length;
  int get _index =>
      widget.options.indexWhere((i) => i?.id == widget.pick?.id).clamp(0, 9999);

  @override
  void didUpdateWidget(_Block old) {
    super.didUpdateWidget(old);
    final ahead = (_index - _page) % _count; // 앞으로 몇 쪽 가면 그 옷인지
    if (widget.spin != old.spin && !widget.locked && _count > 1) {
      final rounds = (6 / _count).ceil(); // 옷이 적어도 여섯 장은 지나가게
      _page += ahead + rounds * _count;
      // 왜 움직이나: 위 블록부터 차례로 멈춰, 무엇이 새로 뽑혔는지 눈으로 따라갈 수 있다.
      _go(Duration(milliseconds: 450 + widget.slot.index * 170));
    } else if (ahead != 0) {
      _page += ahead;
      _go(_short);
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  static const _short = Duration(milliseconds: 220);

  void _step(int by) {
    _page += by;
    // 왜 움직이나: 누른 화살표 쪽에서 다음 옷이 들어와, 어느 방향으로 넘겼는지 보인다.
    _go(_short);
    widget.onPick(widget.options[_page % _count]);
  }

  void _go(Duration duration) {
    final run = ++_run;
    _moving = true;
    // 그리는 도중에 쪽을 옮기지 않도록 한 프레임 뒤에 움직인다
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || run != _run) return;
      if (reduceMotion(context)) {
        _pages.jumpToPage(_page);
      } else {
        await _pages.animateToPage(
          _page,
          duration: duration,
          curve: Curves.easeOutCubic,
        );
      }
      if (mounted && run == _run) setState(() => _moving = false);
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  void _swiped(int page) {
    if (_moving) return;
    _page = page;
    unawaited(HapticFeedback.selectionClick()); // 블록이 딸깍 물리는 느낌
    widget.onPick(widget.options[page % _count]);
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.slot.label;
    final many = _count > 1;
    return Stack(
      children: [
        IgnorePointer(
          ignoring: _moving,
          child: MouseDrag(
            child: PageView.builder(
              controller: _pages,
              physics: many ? null : const NeverScrollableScrollPhysics(),
              onPageChanged: _swiped,
              itemBuilder: (context, i) => _Face(widget.options[i % _count]),
            ),
          ),
        ),
        Positioned(left: 14, top: 12, child: _Tag(label)),
        Positioned(
          right: 4,
          top: 2,
          child: _RoundButton(
            icon: widget.locked ? Icons.lock : Icons.lock_open,
            tooltip: widget.locked ? '$label 고정 풀기' : '$label 고정하기',
            selected: widget.locked,
            onPressed: widget.onLock,
          ),
        ),
        if (many) ...[
          Positioned(
            left: 4,
            bottom: 2,
            child: _RoundButton(
              icon: Icons.chevron_left,
              tooltip: '이전 $label',
              onPressed: () => _step(-1),
            ),
          ),
          Positioned(
            right: 4,
            bottom: 2,
            child: _RoundButton(
              icon: Icons.chevron_right,
              tooltip: '다음 $label',
              onPressed: () => _step(1),
            ),
          ),
        ],
      ],
    );
  }
}

/// 블록 한 면 — 색 띠면 옷 색을 옅게 깐 바탕, 옷 그림이면 카드 위에 옷을 놓는다
class _Face extends StatelessWidget {
  const _Face(this.item);

  final Item? item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = this.item;
    if (item == null) {
      return ColoredBox(
        color: theme.colorScheme.secondaryContainer,
        child: Center(child: Text('겉옷 없음', style: theme.textTheme.titleSmall)),
      );
    }
    final band = context.watch<SettingsViewModel>().style == AppStyle.band;
    final card = theme.cardTheme.color!;
    // 옷 색을 옅게 풀어 바탕에 깔면 옷 그림이 또렷하게 도드라진다
    final back = band ? Color.lerp(item.swatch, card, 0.84)! : card;
    return ColoredBox(
      color: back,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(56, 8, 56, 8),
        child: Column(
          children: [
            Expanded(
              child: AspectRatio(
                aspectRatio: 1,
                child: ItemPicture(item, radius: 18),
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    item.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: onSwatch(back),
                    ),
                  ),
                ),
                if (!item.owned) ...[
                  const SizedBox(width: 6),
                  const _Tag('후보'),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 옷 색이나 사진 위에서도 읽히게 바탕을 깐 작은 이름표
class _Tag extends StatelessWidget {
  const _Tag(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: Text(text, style: theme.textTheme.labelSmall),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.selected = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IconButton(
      tooltip: tooltip,
      isSelected: selected,
      icon: Icon(icon, size: 20),
      style: IconButton.styleFrom(
        minimumSize: const Size.square(36),
        tapTargetSize: MaterialTapTargetSize.padded, // 보이는 원은 36, 누르는 곳은 48
        backgroundColor: selected
            ? scheme.primary
            : scheme.surface.withValues(alpha: 0.7),
        foregroundColor: selected ? scheme.onPrimary : scheme.onSurface,
      ),
      onPressed: onPressed,
    );
  }
}

/// 옷장에 그 종류가 하나도 없을 때
class _EmptyBlock extends StatelessWidget {
  const _EmptyBlock(this.slot, {required this.onAdd});

  final BlockSlot slot;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Theme.of(context).colorScheme.secondaryContainer,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('${slot.label} 자리가 비어 있어요'),
        TextButton.icon(
          onPressed: onAdd,
          icon: const Icon(Icons.add),
          label: Text('${slot.label} 추가'),
        ),
      ],
    ),
  );
}
