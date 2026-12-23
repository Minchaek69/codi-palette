// 코디 콜라주 — 오린 옷을 조금씩 겹쳐 놓은 한 벌. 누르면 그 옷의 상세가 열린다.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/item.dart';
import '../screens/item_detail_screen.dart';
import 'app_style.dart';
import 'garment.dart';
import 'motion.dart';

/// 스티커가 붙는 자리: 왼쪽 · 위 · 너비 · 높이(상자에 대한 비율), 기울기(도)
typedef _Spot = (double x, double y, double w, double h, double tilt);

class OutfitCollage extends StatelessWidget {
  const OutfitCollage(
    this.items, {
    super.key,
    this.aspectRatio = 1,
    this.onTap,
  });

  final List<Item> items;
  final double aspectRatio;
  final ValueChanged<Item>? onTap; // 없으면 옷 상세를 연다

  // 겉옷이 있을 때 / 없을 때의 자리
  static const _withOuter = {
    '아우터': (0.00, 0.05, 0.62, 0.64, -6.0),
    '상의': (0.45, 0.00, 0.55, 0.45, 6.0),
    '원피스': (0.46, 0.03, 0.52, 0.84, 5.0),
    '하의': (0.47, 0.32, 0.51, 0.67, 3.0),
    '신발': (0.02, 0.59, 0.52, 0.38, -7.0),
  };
  static const _noOuter = {
    '상의': (0.02, 0.02, 0.66, 0.54, -5.0),
    '원피스': (0.24, 0.00, 0.62, 0.95, -3.0),
    '하의': (0.44, 0.24, 0.56, 0.75, 4.0),
    '신발': (0.02, 0.57, 0.52, 0.39, -8.0),
  };
  static const _points = [
    (0.35, 0.55, 0.27, 0.29, 9.0),
    (0.72, 0.70, 0.26, 0.28, -10.0),
    (0.70, 0.00, 0.26, 0.26, 12.0),
  ];
  static const _order = ['하의', '원피스', '아우터', '상의', '신발', '포인트'];

  @override
  Widget build(BuildContext context) {
    final spots = items.any((i) => i.category == '아우터') ? _withOuter : _noOuter;
    var point = 0;
    _Spot spotOf(Item i) =>
        spots[i.category] ?? _points[point++ % _points.length];
    final sorted = [...items]
      ..sort((a, b) => _order.indexOf(a.category) - _order.indexOf(b.category));
    return AspectRatio(
      aspectRatio: aspectRatio,
      child: LayoutBuilder(
        builder: (context, box) {
          final (w, h) = (box.maxWidth, box.maxHeight);
          return Stack(
            clipBehavior: Clip.none,
            children: [
              for (final (i, (x, y, sw, sh, tilt)) in [
                for (final i in sorted) (i, spotOf(i)),
              ])
                Positioned(
                  left: x * w,
                  top: y * h,
                  width: sw * w,
                  height: sh * h,
                  child: Tilted(
                    tilt,
                    child: Semantics(
                      button: true,
                      label: '${i.category} ${i.name}',
                      excludeSemantics: true,
                      child: GestureDetector(
                        onTap: () => onTap == null
                            ? Navigator.of(context).push(
                                motionRoute(context, ItemDetailScreen(card: i)),
                              )
                            : onTap!(i),
                        child: ItemPicture(i),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// 이 안에서만 [Tilted]가 기운다. 옷을 고르는 화면은 반듯하게, 일기장은 손으로 붙인 듯하게 보인다
class Scrapbook extends InheritedWidget {
  const Scrapbook({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Scrapbook>() != null;

  @override
  bool updateShouldNotify(Scrapbook old) => false;
}

/// 일기장([Scrapbook])에서는 손으로 붙인 듯 [degrees]만큼 기울이고, 그 밖에서는 반듯하게 둔다
class Tilted extends StatelessWidget {
  const Tilted(this.degrees, {super.key, required this.child});

  final double degrees;
  final Widget child;

  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: Scrapbook.of(context) ? degrees * math.pi / 180 : 0,
    child: child,
  );
}

/// 스티커 옆에 붙이는 작은 이름표 (예: 14:00 기말 발표 · 아직 없어요)
class StickerTag extends StatelessWidget {
  const StickerTag(
    this.text, {
    super.key,
    this.icon,
    this.tilt = 0,
    this.light = false,
  });

  final String text;
  final IconData? icon;
  final double tilt;
  final bool light; // 흰 바탕에 먹색 글자

  @override
  Widget build(BuildContext context) {
    final fg = light ? inkColor : Colors.white;
    return Tilted(
      tilt,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: light ? Colors.white : inkColor,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 15, color: fg),
                const SizedBox(width: 5),
              ],
              Flexible(
                child: Text(
                  text,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.labelMedium?.copyWith(color: fg),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 코디 한 벌을 한 줄로 — [base]는 옷이 아닌 기준 색(색 매칭의 목표 색)이다
class OutfitView extends StatelessWidget {
  const OutfitView({super.key, required this.items, this.base});

  final List<Item> items;
  final Color? base;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 132,
    child: Row(
      children: [
        if (base != null)
          Expanded(
            child: Center(
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: base,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 4),
                ),
              ),
            ),
          ),
        for (final (n, i) in items.indexed)
          Expanded(child: Tilted(n.isEven ? -4 : 4, child: ItemPicture(i))),
      ],
    ),
  );
}
