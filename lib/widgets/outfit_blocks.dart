// 옷 블록 — 겉옷 · 윗옷 · 아래옷 · 신발을 화면 끝까지 채운 색 블록으로 쌓아 한 벌을 만든다.
// 블록마다 옆으로 밀거나 화살표를 눌러 옷을 바꾸고, 자물쇠로 고정한다.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/catalog.dart';
import '../data/photo_cutout.dart' show isSticker;
import '../logic/inspire.dart';
import '../models/item.dart';
import 'app_style.dart';
import 'collage.dart';
import 'color_match.dart' show colorDistance;
import 'garment.dart';
import 'motion.dart';
import 'sticker.dart' show stickerOfItem;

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

/// 블록 바탕 — 옷 색을 차분하게 눌러 크게 깐다. 흰 옷은 조금 어둡게, 검은 옷은 조금 밝게 해서
/// 스티커의 흰 테두리와 옷이 모두 또렷하다. [above]는 바로 위 블록의 색이고, 비슷하면 밝기를 벌린다.
Color blockColor(Item? item, {Color? above}) {
  final own = HSLColor.fromColor(item == null ? _bare : _ownColor(item));
  // 제 밝기에서 가까운 쪽부터 찾아 제 색을 덜 잃는다. 되도록 밝은 쪽으로 간다
  for (var step = 0.0; step < 0.6; step += 0.01) {
    for (final l in [own.lightness + step, own.lightness - step]) {
      if (l < 0.22 || l > 0.85) continue;
      final c = own.withLightness(l).toColor();
      // 흰 글자에도 먹색 글자에도 어중간한 밝기는 넓게 깔면 탁하다
      final y = c.computeLuminance();
      if (y > 0.175 && y < 0.29) continue;
      if (above == null || colorDistance(c, above) >= blockGap) return c;
    }
  }
  return own.toColor();
}

/// 지금 놓인 네 블록의 바탕. 위에서부터 정해서, 이웃한 두 블록은 늘 눈으로 나뉜다.
/// 원피스에 덮인 아래옷 자리는 건너뛴다.
Map<BlockSlot, Color> blockColors(Blocks blocks) {
  final colors = <BlockSlot, Color>{};
  Color? above;
  for (final slot in BlockSlot.values) {
    if (slot == BlockSlot.bottom && isDress(blocks[BlockSlot.top])) continue;
    above = colors[slot] = blockColor(blocks[slot], above: above);
  }
  return colors;
}

Color _ownColor(Item item) {
  final hsl = HSLColor.fromColor(item.swatch);
  final light = hsl.lightness;
  var hue = hsl.hue;
  var chroma = hsl.saturation * (1 - (2 * light - 1).abs());
  final black = light < 0.2 && chroma < 0.06;
  final dull = light < 0.36 && chroma < 0.12;
  if (dull && item.name.contains('네이비')) {
    (hue, chroma) = (222, 0.17); // 사진에서 읽은 짙은 색은 거의 회색이라 이름을 믿는다
  } else if (dull && item.name.contains('브라운')) {
    (hue, chroma) = (20, 0.14);
  } else if (black || chroma < 0.025) {
    (hue, chroma) = (
      222,
      black ? 0.08 : 0.055,
    ); // 검정 · 회색 · 흰색은 죽은 회색 대신 먹빛이 돈다
  } else {
    // 짙은 옷일수록 색감을 되살린다 (짙은 갈색이 회색으로 보이지 않게). 넓은 면이라 너무 진하지 않게
    final deep = (1 - light / 0.45).clamp(0.0, 1.0);
    chroma = math.max(chroma, math.min(chroma * (1.1 + 3 * deep), 0.15));
  }
  // 누런 중간색은 넓게 깔면 낡아 보여서 더 옅게 푼다
  if (hue > 25 && hue < 70 && light > 0.36 && light < 0.75) chroma *= 0.7;
  final l = black ? 0.27 : math.min(0.24 + light * 0.65, 0.84);
  final s = (chroma / (1 - (2 * l - 1).abs())).clamp(0.0, 0.32);
  return HSLColor.fromAHSL(1, hue, s, l).toColor();
}

/// 이보다 가까운 두 색은 넓게 깔았을 때 한 덩어리로 보인다 (회색이면 밝기 0.12 차이)
const blockGap = 92.0;

/// 색 위의 글자 — 어느 밝기에서도 대비 4.5:1을 넘는다
Color textOn(Color c) {
  final l = c.computeLuminance();
  if (l < 0.18) return Colors.white;
  return l < 0.27 ? Colors.black : inkColor;
}

const _bare = Color(0xFF34373E); // 옷이 없는 자리

class OutfitBlocks extends StatelessWidget {
  const OutfitBlocks({
    super.key,
    required this.options,
    required this.blocks,
    required this.locked,
    required this.spin,
    required this.height,
    required this.onPick,
    required this.onLock,
    required this.onAdd,
    this.bareNote,
    this.promised = const {},
  });

  final BlockOptions options;
  final Blocks blocks;
  final Set<BlockSlot> locked;
  final int spin; // 다른 추천을 볼 때마다 1씩 커진다 → 고정하지 않은 블록이 돈다
  final double height; // 네 블록이 채울 높이. 모자라면 가장 작은 높이로 쌓는다
  final void Function(BlockSlot slot, Item? item) onPick;
  final ValueChanged<BlockSlot> onLock;
  final ValueChanged<BlockSlot> onAdd;
  final String? bareNote; // 겉옷이 필요 없는 날, 겉옷 자리가 빈 까닭
  final Set<String> promised; // 오늘 입기로 한 옷의 id

  // 키가 큰 옷일수록 넓은 자리를 준다
  static const _share = {
    BlockSlot.outer: 0.27,
    BlockSlot.top: 0.245,
    BlockSlot.bottom: 0.265,
    BlockSlot.shoes: 0.22,
  };

  @override
  Widget build(BuildContext context) {
    final dress = isDress(blocks[BlockSlot.top]);
    final colors = blockColors(blocks);
    final scale = MediaQuery.textScalerOf(context).scale(18) / 18;
    // 이름 두 줄(큰 글씨에서는 한 줄)과 버튼이 겹치지 않는 가장 작은 높이
    final least = scale > _bigText ? 104 + 24 * scale : 40 + 38 * scale;
    // 낮은 화면에서는 네 블록이 똑같이 줄어, 신발까지 온전히 보인다
    final short = height * _share[BlockSlot.shoes]! < least;
    // 소수점 높이는 블록 사이에 가는 틈을 만든다
    double tall(BlockSlot s) => math
        .max(least, short ? height / 4 : height * _share[s]!)
        .floorToDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final slot in BlockSlot.values)
          // 원피스는 아래옷 자리까지 덮는다
          if (!(dress && slot == BlockSlot.bottom))
            SizedBox(
              height:
                  tall(slot) +
                  (dress && slot == BlockSlot.top ? tall(BlockSlot.bottom) : 0),
              child: options[slot]!.isEmpty
                  ? _EmptyBlock(
                      slot,
                      color: colors[slot]!,
                      note: slot == BlockSlot.outer ? bareNote : null,
                      onAdd: () => onAdd(slot),
                    )
                  : _Block(
                      // 고를 옷이 달라지면 블록을 새로 만들어 자리를 맞춘다
                      key: ValueKey(
                        '${slot.name}:${options[slot]!.map((i) => i?.id)}',
                      ),
                      slot: slot,
                      options: options[slot]!,
                      pick: blocks[slot],
                      above: slot.index == 0
                          ? null
                          : colors[BlockSlot.values[slot.index - 1]] ??
                                colors[BlockSlot.top], // 원피스 아래의 신발
                      nameSize: short ? 18 : 23,
                      locked: locked.contains(slot),
                      spin: spin,
                      bareNote: bareNote,
                      promised: promised,
                      onPick: (item) => onPick(slot, item),
                      onLock: () => onLock(slot),
                    ),
            ),
      ],
    );
  }
}

/// 글자를 이보다 크게 쓰면 이름을 한 줄로 길게 두고 옷을 그 아래로 내린다
const _bigText = 1.22;

/// StatefulWidget: 몇 번째 쪽인지와 도는 중인지는 이 블록만 쓰는 값이다.
class _Block extends StatefulWidget {
  const _Block({
    super.key,
    required this.slot,
    required this.options,
    required this.pick,
    required this.above,
    required this.nameSize,
    required this.locked,
    required this.spin,
    required this.bareNote,
    required this.promised,
    required this.onPick,
    required this.onLock,
  });

  final BlockSlot slot;
  final List<Item?> options;
  final Item? pick;
  final Color? above; // 바로 위 블록의 색
  final double nameSize;
  final bool locked;
  final int spin;
  final String? bareNote;
  final Set<String> promised;
  final ValueChanged<Item?> onPick;
  final VoidCallback onLock;

  @override
  State<_Block> createState() => _BlockState();
}

class _BlockState extends State<_Block> {
  // 끝에서 처음으로 이어지도록 쪽 번호를 크게 잡고 나머지로 옷을 찾는다
  late int _page = widget.options.length * 1000 + _index;
  late final _pages = PageController(initialPage: _page);
  static const _maxTurn = 12; // 옷이 많아도 이만큼만 지나가게 해서 너무 빨리 돌지 않는다
  int _run = 0; // 마지막 움직임만 _moving을 끄게 하는 번호표
  bool _moving = false; // 버튼 · 추천으로 움직이는 동안 지나가는 쪽은 고른 것이 아니다

  int get _count => widget.options.length;
  int get _index =>
      widget.options.indexWhere((i) => i?.id == widget.pick?.id).clamp(0, 9999);

  @override
  void didUpdateWidget(_Block old) {
    super.didUpdateWidget(old);
    final ahead = (_index - _page) % _count; // 앞으로 몇 쪽 가면 그 옷인지
    if (widget.spin != old.spin && !widget.locked && _count > 1) {
      final rounds = (6 / _count).ceil(); // 옷이 적어도 여섯 장은 지나가게
      final turn = ahead + rounds * _count;
      _page += turn;
      // 왜 움직이나: 위 블록부터 차례로 멈춰, 무엇이 새 추천인지 눈으로 따라갈 수 있다.
      _go(
        Duration(milliseconds: 450 + widget.slot.index * 170),
        from: turn > _maxTurn ? _page - _maxTurn : null,
      );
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

  /// [from]이 있으면 그 쪽에서 돌기 시작한다
  void _go(Duration duration, {int? from}) {
    final run = ++_run;
    _moving = true;
    // 그리는 도중에 쪽을 옮기지 않도록 한 프레임 뒤에 움직인다
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || run != _run) return;
      if (reduceMotion(context)) {
        _pages.jumpToPage(_page);
      } else {
        if (from != null) _pages.jumpToPage(from);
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
    final fg = textOn(blockColor(widget.pick, above: widget.above));
    return LayoutBuilder(
      builder: (context, box) {
        // 색은 화면 끝까지, 이름과 버튼은 넓은 창에서도 가운데로 모은다
        final side = math.max(0.0, (box.maxWidth - 640) / 2);
        return Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none, // 옷이 위 블록에 살짝 걸친다
          children: [
            IgnorePointer(
              ignoring: _moving,
              child: MouseDrag(
                child: PageView.builder(
                  controller: _pages,
                  clipBehavior: Clip.none,
                  physics: many ? null : const NeverScrollableScrollPhysics(),
                  onPageChanged: _swiped,
                  itemBuilder: (context, i) => _Face(
                    widget.options[i % _count],
                    slot: widget.slot,
                    above: widget.above,
                    nameSize: widget.nameSize,
                    side: side,
                    bareNote: widget.bareNote,
                    promised: widget.promised,
                  ),
                ),
              ),
            ),
            // 버튼은 이름 아래에 모아, 오른쪽은 모두 옷의 자리로 둔다
            Positioned(
              left: side + 2,
              bottom: 0,
              child: Row(
                children: [
                  if (many) ...[
                    _BlockButton(
                      icon: Icons.arrow_back,
                      tooltip: '이전 $label',
                      color: fg,
                      onPressed: () => _step(-1),
                    ),
                    _BlockButton(
                      icon: Icons.arrow_forward,
                      tooltip: '다음 $label',
                      color: fg,
                      onPressed: () => _step(1),
                    ),
                  ],
                  _BlockButton(
                    icon: widget.locked ? Icons.lock : Icons.lock_open,
                    tooltip: widget.locked ? '$label 고정 풀기' : '$label 고정하기',
                    color: fg,
                    selected: widget.locked,
                    onPressed: widget.onLock,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// 블록 한 면 — 옷 색으로 가득 채우고, 이름은 왼쪽 위에, 스티커는 오른쪽에 블록보다 크게 붙인다
class _Face extends StatelessWidget {
  const _Face(
    this.item, {
    required this.slot,
    required this.above,
    required this.nameSize,
    required this.side,
    required this.bareNote,
    required this.promised,
  });

  final Item? item;
  final BlockSlot slot;
  final Color? above;
  final double nameSize;
  final double side;
  final String? bareNote;
  final Set<String> promised;

  /// 오려 낸 스티커인지. 오리지 못한 사진은 블록의 옷 자리를 가득 채운다
  static bool _isCut(Item i) =>
      i.image.isEmpty || isSticker(i.image) || i.image.startsWith(assetMark);

  static const _tilts = [-5.0, 4.0, -5.0, 5.0]; // 위에서부터 번갈아 기울인다
  static const _shift = [6.0, -4.0, 6.0, -4.0];

  /// 긴 바지는 많이 눕혀 옆자리까지 쓴다. 치마 · 반바지는 이미 넓다
  static double _tiltOf(Item i, BlockSlot slot) =>
      slot == BlockSlot.bottom &&
          !const {'치마', '미니스커트', '플리츠', '반바지'}.contains(stickerOfItem(i))
      ? -24
      : _tilts[slot.index];

  @override
  Widget build(BuildContext context) {
    final item = this.item;
    final back = blockColor(item, above: above);
    final scaler = MediaQuery.textScalerOf(context);
    final big = scaler.scale(18) / 18 > _bigText;
    final title = item?.name ?? (bareNote == null ? '겉옷 없음' : '겉옷 없이');
    return LayoutBuilder(
      builder: (context, box) {
        final (width, height) = (box.maxWidth - side * 2, box.maxHeight);
        final left = math.max(146.0, math.min(width * 0.4, 220.0));
        final name = _fitName(
          context,
          title,
          Theme.of(context).textTheme.titleMedium?.copyWith(
            color: textOn(back),
            fontSize: nameSize,
            fontWeight: FontWeight.w800,
            height: 1.15,
          ),
          big ? width - 32 : left - 22,
          lines: big ? 1 : 2,
        );
        // 큰 글씨에서는 이름 줄 아래가 옷의 자리다
        final under = big ? scaler.scale(nameSize) * 1.15 + 8 : 0.0;
        // 내 옷이 아니거나 오늘 입기로 한 옷이면 늘 알린다
        final tag = item == null
            ? null
            : !item.owned
            ? (isCatalog(item) ? '아직 없어요' : '위시')
            : promised.contains(item.id)
            ? '오늘 입기로 했어요'
            : null;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              // 왜 움직이나: 위 블록의 옷이 바뀌어 색이 겹치면 밝기를 벌리는데, 번쩍하지 않고 스며들게 한다.
              child: AnimatedContainer(
                duration: reduceMotion(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 220),
                color: back,
              ),
            ),
            if (item == null && bareNote != null)
              Positioned(
                left: side + left,
                width: width - left - 12,
                top: under,
                bottom: 0,
                child: _BareNote(bareNote!, color: textOn(back)),
              ),
            if (item != null && !_isCut(item))
              Positioned(
                left: side + left,
                width: width - left,
                top: under,
                bottom: 0,
                // 넘치면 아래를 자른다 → 옷깃과 어깨가 남아 무슨 옷인지 보인다
                child: ItemPhoto(
                  item,
                  alignment: Alignment.topCenter,
                  fallback: ItemPicture(item.copyWith(image: '')),
                ),
              )
            else if (item != null)
              _sticker(
                item,
                left: side + left + _shift[slot.index],
                width: width - left - 8,
                // 큰 글씨에서는 이름 줄을 비우고, 아니면 위 블록에 조금 걸친다
                room: big
                    ? height - under
                    : height * (_tiltOf(item, slot) < -10 ? 1.2 : 1.1),
              ),
            Positioned(
              left: side + 16,
              top: height < 100 ? 7 : 12,
              width: name.width,
              child: Text(
                name.text,
                semanticsLabel: title,
                maxLines: big ? 1 : 2,
                overflow: TextOverflow.ellipsis,
                style: name.style,
              ),
            ),
            if (tag != null)
              Positioned(
                right: side + 10,
                // 내 옷이면 옷깃을 가리지 않게 아래에 붙인다
                top: big || item!.owned ? null : 10,
                bottom: big || item!.owned ? 10 : null,
                child: StickerTag(tag, tilt: 5, light: true),
              ),
          ],
        );
      },
    );
  }

  /// 스티커를 바닥에 맞춰 붙인다. 아래 블록이 덮으므로 넘치는 쪽은 늘 위다. [room]은 기울인 뒤의 높이
  Widget _sticker(
    Item item, {
    required double left,
    required double width,
    required double room,
  }) {
    final tilt = _tiltOf(item, slot);
    // 기울이면 가로 폭만큼 위아래로 더 나온다 (폭은 높이의 0.7~1.2배쯤)
    final lean = math.sin(tilt.abs() * math.pi / 180) * (tilt < -10 ? 0.7 : 1);
    final height = room / (1 + lean);
    return Positioned(
      left: left,
      width: width,
      bottom: (room - height) / 2 + 3,
      height: height - 3,
      child: Tilted(tilt, child: ItemPicture(item)),
    );
  }
}

/// 이름이 [lines]줄 안에 낱말째 들어가는 가장 큰 글자와 그 너비 (한글은 아무 글자에서나 줄이 바뀐다)
({String text, TextStyle? style, double width}) _fitName(
  BuildContext context,
  String text,
  TextStyle? style,
  double max, {
  required int lines,
}) {
  final words = text.split(' ');
  for (final by in const [1.0, 0.88, 0.76]) {
    final sized = style?.copyWith(fontSize: style.fontSize! * by);
    double measure(Iterable<String> part) {
      final p = TextPainter(
        text: TextSpan(
          text: part.join(' '),
          style: DefaultTextStyle.of(context).style.merge(sized),
        ),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final width = p.width + 1;
      p.dispose();
      return width;
    }

    if (measure(words) <= max) return (text: text, style: sized, width: max);
    // 두 줄의 길이가 가장 비슷해지는 자리에서 끊는다 ('뮬'만 혼자 남지 않게)
    ({String text, TextStyle? style, double width})? found;
    for (var n = 1; lines > 1 && n < words.length; n++) {
      final first = measure(words.take(n)), rest = measure(words.skip(n));
      final width = math.max(first, rest);
      if (width > max || width >= (found?.width ?? double.infinity)) continue;
      // 첫 줄이 짧아 다음 낱말의 앞 글자가 딸려 올라올 때만 줄을 직접 바꾼다
      final loose = rest >= measure([...words.take(n), words[n][0]]);
      found = (
        text: loose
            ? '${words.take(n).join(' ')}\n${words.skip(n).join(' ')}'
            : text,
        style: sized,
        width: width,
      );
    }
    if (found != null) return found;
  }
  final last = style?.copyWith(fontSize: style.fontSize! * 0.76);
  return (text: text, style: last, width: max);
}

/// 블록 위의 버튼 — 색을 가리지 않게 그림만 둔다. 고정하면 알약처럼 채워진다
class _BlockButton extends StatelessWidget {
  const _BlockButton({
    required this.icon,
    required this.tooltip,
    required this.color,
    required this.onPressed,
    this.selected = false,
  });

  final IconData icon;
  final String tooltip;
  final Color color;
  final VoidCallback onPressed;
  final bool selected;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    isSelected: selected,
    padding: EdgeInsets.zero,
    icon: Icon(icon, size: 20),
    style: IconButton.styleFrom(
      minimumSize: const Size.square(36),
      fixedSize: const Size.square(36),
      tapTargetSize: MaterialTapTargetSize.padded, // 보이는 원은 36, 누르는 곳은 48
      backgroundColor: selected ? color : Colors.transparent,
      foregroundColor: !selected
          ? color
          : color == Colors.white
          ? inkColor
          : Colors.white,
    ),
    onPressed: onPressed,
  );
}

/// 겉옷이 필요 없는 날의 빈 자리 — 빠뜨린 것이 아니라 일부러 뺐다고 말한다
class _BareNote extends StatelessWidget {
  const _BareNote(this.text, {required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.wb_sunny_outlined, size: 44, color: color),
        const SizedBox(height: 8),
        Text(
          text,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: color),
        ),
      ],
    ),
  );
}

/// 옷장에 그 종류가 하나도 없을 때
class _EmptyBlock extends StatelessWidget {
  const _EmptyBlock(
    this.slot, {
    required this.color,
    required this.note,
    required this.onAdd,
  });

  final BlockSlot slot;
  final Color color;
  final String? note; // 비어 있어도 되는 날이면 그 까닭
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: color,
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          note ?? '${slot.label} 자리가 비어 있어요',
          style: const TextStyle(color: Colors.white),
        ),
        TextButton.icon(
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          onPressed: onAdd,
          icon: const Icon(Icons.add),
          label: Text('${slot.label} 추가'),
        ),
      ],
    ),
  );
}
