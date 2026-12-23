// 옷장 화면들이 같이 쓰는 종이 조각 — 큰 제목 · 옷 색으로 물들인 색지 · 흰 동그라미 버튼 · 겹쳐 붙인 스티커 더미
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/item.dart';
import 'app_style.dart';
import 'collage.dart';
import 'garment.dart';

/// 화면 맨 위 큰 제목. 이미 크므로 글자를 키워도 1.2배까지만 커진다(좁은 화면에서 낱말이 잘리지 않게)
class BigTitle extends StatelessWidget {
  const BigTitle(this.text, {super.key, this.color, this.maxLines});

  final String text;
  final Color? color;
  final int? maxLines;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.2,
    child: Semantics(
      header: true,
      child: Text(
        text,
        maxLines: maxLines,
        overflow: maxLines == null ? null : TextOverflow.ellipsis,
        style: Theme.of(
          context,
        ).textTheme.displaySmall?.copyWith(color: color, height: 1.12),
      ),
    ),
  );
}

/// 낱말 안에서는 줄이 끊기지 않게 한다 — U+2060은 보이지 않는 '여기서 끊지 마세요' 글자다.
/// 화면 읽기에는 원래 글을 semanticsLabel로 준다
String keepWords(String text) =>
    text.split(' ').map((w) => w.characters.join('\u2060')).join(' ');

/// 옷 이름 — 한 줄에 안 들어가면 낱말 사이에서만 줄을 바꾼다 (카라티셔 / 츠 처럼 끊기지 않게)
class NameText extends StatelessWidget {
  const NameText(
    this.name, {
    super.key,
    this.style,
    this.maxLines = 2,
    this.textAlign = TextAlign.start,
  });

  final String name;
  final TextStyle? style;
  final int maxLines;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final line = TextPainter(
        text: TextSpan(
          text: name,
          style: DefaultTextStyle.of(context).style.merge(style),
        ),
        textDirection: TextDirection.ltr,
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final fits = line.width <= box.maxWidth;
      line.dispose();
      return Text(
        fits ? name : keepWords(name),
        semanticsLabel: fits ? null : name,
        maxLines: maxLines,
        overflow: TextOverflow.ellipsis,
        textAlign: textAlign,
        // 낱말을 묶는 보이지 않는 글자에도 자간이 먹어, 좁은 자간이면 끝 획이 잘린다
        style: fits
            ? style
            : (style ?? const TextStyle()).copyWith(letterSpacing: 0),
      );
    },
  );
}

/// 옷 색으로 물들인 색지 — 채도를 낮추고 밝게 맞춰 먹색 글자가 늘 잘 읽힌다. 무채색 옷은 기본 색지
Color tintPaper(Color swatch) {
  final hsl = HSLColor.fromColor(swatch);
  if (hsl.saturation < 0.08) return Paper.mist;
  return hsl
      .withSaturation(hsl.saturation.clamp(0.0, 0.34))
      .withLightness(0.86)
      .toColor();
}

/// 흰 동그라미 버튼 (보조 행동)
class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.size = 52,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double size;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    icon: Icon(icon),
    style: IconButton.styleFrom(
      backgroundColor: Colors.white,
      disabledBackgroundColor: Colors.white,
      foregroundColor: inkColor,
      fixedSize: Size.square(size),
    ),
  );
}

/// 접고 펴는 글자 버튼 (예: 색상코드로 입력)
class FoldButton extends StatelessWidget {
  const FoldButton(
    this.label, {
    super.key,
    required this.open,
    required this.onTap,
  });

  final String label;
  final bool open;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: MergeSemantics(
      child: Semantics(
        expanded: open,
        child: TextButton.icon(
          style: TextButton.styleFrom(
            foregroundColor: inkColor,
            minimumSize: const Size(48, 48),
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
          onPressed: onTap,
          iconAlignment: IconAlignment.end,
          icon: Icon(open ? Icons.expand_less : Icons.expand_more),
          label: Text(label),
        ),
      ),
    ),
  );
}

/// 스티커 여러 장을 부채처럼 겹쳐 붙인 더미. 줄마다 가운데로 모은다.
/// [onTap]이 있으면 한 장씩 누를 수 있고, [onRemove]가 있으면 장마다 작은 × 가 붙는다
class StickerPile extends StatelessWidget {
  const StickerPile(
    this.items, {
    super.key,
    this.columns = 3,
    this.onTap,
    this.onRemove,
    this.removeLabel = '빼기',
  });

  final List<Item> items;
  final int columns;
  final ValueChanged<Item>? onTap;
  final ValueChanged<Item>? onRemove;
  final String removeLabel;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = box.maxWidth;
      // 한 장이면 크게, 줄에 여럿이면 칸보다 크게 그려 이웃과 겹친다
      final size =
          width *
          switch (columns) {
            1 => 0.8,
            2 => 0.58,
            _ => 0.5,
          };
      final row = size * 0.98;
      final spots = [
        for (final (n, item) in items.indexed) _spot(n, item, width, size, row),
      ];
      final rows = (items.length / columns).ceil();
      return SizedBox(
        height: rows * row + size * 0.16,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (final (item, at, tilt) in spots)
              Positioned.fromRect(
                rect: at & Size.square(size),
                child: Tilted(
                  tilt,
                  child: onTap == null
                      ? ItemPicture(item)
                      : Semantics(
                          button: true,
                          label: '${item.category} ${item.name}',
                          excludeSemantics: true,
                          child: GestureDetector(
                            onTap: () => onTap!(item),
                            child: ItemPicture(item),
                          ),
                        ),
                ),
              ),
            // × 는 스티커를 모두 붙인 뒤 위에 놓아 이웃에 가리지 않는다
            if (onRemove case final remove?)
              for (final (item, at, _) in spots)
                Positioned(
                  left: at.dx + size * 0.4 - 24,
                  top: at.dy + size * 0.8 - 24,
                  child: IconButton(
                    tooltip: '${item.name} $removeLabel',
                    onPressed: () => remove(item),
                    icon: const Icon(Icons.close, size: 16),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: inkColor,
                      fixedSize: const Size.square(28),
                      minimumSize: const Size.square(28),
                      padding: EdgeInsets.zero,
                    ),
                  ),
                ),
          ],
        ),
      );
    },
  );

  /// [n]번째 스티커의 자리와 기울기 — 줄 가운데에서 멀수록 더 기울고 조금 내려온다
  (Item, Offset, double) _spot(
    int n,
    Item item,
    double width,
    double size,
    double row,
  ) {
    final line = n ~/ columns;
    final count = math.min(columns, items.length - line * columns);
    final step = count < 2
        ? 0.0
        : math.min(size * 0.84, (width - size) / (count - 1));
    final off = n % columns - (count - 1) / 2; // 가운데가 0
    return (
      item,
      Offset(
        width / 2 - size / 2 + off * step,
        line * row + off.abs() * size * 0.08,
      ),
      count == 1
          ? (line.isEven ? -5.0 : 4.0)
          : off * 10 + (line.isEven ? 0 : 3),
    );
  }
}
