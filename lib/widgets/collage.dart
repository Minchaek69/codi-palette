// 코디 콜라주 — 오린 옷을 조금씩 겹쳐 놓은 한 벌. 누르면 그 옷의 상세가 열린다.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/item.dart';
import '../screens/item_detail_screen.dart';
import 'app_style.dart';
import 'garment.dart';
import 'motion.dart';

/// 스티커가 붙는 자리: 왼쪽 · 위 · 너비 · 높이(상자에 대한 비율), 기울기(도), 붙일 쪽
typedef _Spot = (
  double x,
  double y,
  double w,
  double h,
  double tilt,
  Alignment side,
);

final _longOuter = RegExp('코트|롱');
final _shortBottom = RegExp('미니|반바지|쇼츠|버뮤다|지퍼|버튼|체크 치마');
final _skirt = RegExp('치마|스커트');
final _boots = RegExp('부츠|워커');

/// 사람이 입었을 때의 길이 (긴 바지 = 1). 신발이 치마보다 커 보이지 않게 이 비율로 놓는다
double bodyScale(Item i) => switch (i.category) {
  '아우터' => _longOuter.hasMatch(i.name) ? 1 : 0.84,
  '상의' => i.name.contains('크롭') ? 0.62 : 0.74,
  '하의' =>
    _shortBottom.hasMatch(i.name)
        ? 0.54
        : _skirt.hasMatch(i.name) && !i.name.contains('롱')
        ? 0.6
        : 1,
  '원피스' => 1,
  '신발' =>
    i.name.contains('롱부츠') ? 0.62 : (_boots.hasMatch(i.name) ? 0.46 : 0.4),
  _ => 0.42,
};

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

  // 원피스 안에 받쳐 입는 윗옷은 원피스보다 먼저(아래에) 놓는다
  static const _order = ['하의', '상의', '원피스', '아우터', '신발', '포인트'];

  @override
  Widget build(BuildContext context) {
    final spots = _spotsFor(items);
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
              for (final (i, (x, y, sw, sh, tilt, side)) in [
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
                      onTapHint: onTap == null ? null : '바꾸기',
                      excludeSemantics: true,
                      child: GestureDetector(
                        onTap: () => onTap == null
                            ? Navigator.of(context).push(
                                motionRoute(context, ItemDetailScreen(card: i)),
                              )
                            : onTap!(i),
                        child: ItemPicture(i, alignment: side),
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

const _points = <_Spot>[
  (0.33, 0.60, 0.20, 0.22, 9, Alignment.center),
  (0.02, 0.60, 0.22, 0.22, -10, Alignment.center),
  (0.80, 0.00, 0.20, 0.20, 12, Alignment.center),
];

/// 옷마다의 자리 — 겉옷은 왼쪽에 걸고, 오른쪽에는 윗옷 · 아래옷 · 신발을 몸에 입은 순서로 잇는다.
/// 긴 바지면 신발은 밑단 옆에, 짧은 치마나 반바지면 그 아래에 둔다
Map<String, _Spot> _spotsFor(List<Item> items) {
  Item? of(String c) => items.where((i) => i.category == c).firstOrNull;
  final outer = of('아우터'), bottom = of('하의'), shoes = of('신발');
  final dress = of('원피스') != null;
  final mid = outer == null ? 0.56 : 0.73; // 몸의 가운데 선
  const waist = 0.42;
  final long = !dress && (bottom == null || bodyScale(bottom) == 1);
  final leg = bottom == null ? 0.62 : bodyScale(bottom) * 0.6;
  final foot = shoes == null ? 0.2 : bodyScale(shoes) * 0.56;
  const tuck = 0.085; // 윗옷 밑단이 허리를 덮는 만큼
  final hem = dress ? 0.75 : waist - tuck + leg * 0.92;
  return {
    '아우터': (
      0,
      long ? 0.09 : 0.13, // 위쪽 이름표에 가리지 않게
      0.52,
      outer == null ? 0 : bodyScale(outer) * 0.72,
      -6,
      Alignment.topCenter,
    ),
    '상의': (mid - 0.27, 0, 0.54, waist, 6, Alignment.bottomCenter),
    '원피스': (
      mid - 0.25,
      of('상의') == null ? 0.01 : 0.07,
      0.50,
      0.68,
      5,
      Alignment.topCenter,
    ),
    '하의': (mid - 0.24, waist - tuck, 0.48, leg, 3, Alignment.topCenter),
    '신발': long
        ? (
            outer == null ? 0.02 : 0.10,
            0.99 - foot,
            foot + 0.11,
            foot,
            -7,
            Alignment.bottomCenter,
          )
        : (
            mid - foot / 2 - 0.02,
            hem + 0.03,
            foot + 0.04,
            foot,
            -7,
            Alignment.topCenter,
          ),
  };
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
    const fg = inkColor;
    return Tilted(
      tilt,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: light ? Colors.white : pickedColor,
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
