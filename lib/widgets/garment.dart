// 옷 그림 — 종류(상의 · 하의 · 아우터 · 신발 · 포인트)별 모양을 그 옷의 색으로 칠한다.
// 이미지 파일이나 패키지 없이 CustomPaint로 그린다.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/item.dart';
import '../viewmodels/settings_view_model.dart';
import 'motion.dart';

class Garment extends StatelessWidget {
  const Garment({super.key, required this.category, required this.color});

  final String category;
  final Color color;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: 1,
    child: CustomPaint(painter: _GarmentPainter(category, color)),
  );
}

class _GarmentPainter extends CustomPainter {
  const _GarmentPainter(this.category, this.color);

  final String category;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64, size.height / 64); // 64×64 좌표로 그린다
    final path = _shape(category);
    Paint stroke(Color c, double width) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    // 밝은 옷도 바탕과 구분되도록 옅은 윤곽을 먼저 깔고, 같은 색 획으로 모서리를 둥글린다
    canvas.drawPath(path, stroke(const Color(0x2E2D3133), 5));
    canvas.drawPath(path, stroke(color, 4));
    canvas.drawPath(path, Paint()..color = color);

    // 여밈 · 주름 같은 안쪽 선
    final detail = stroke(onSwatch(color).withValues(alpha: 0.35), 1);
    for (final l in _details(category)) {
      canvas.drawLine(Offset(l[0], l[1]), Offset(l[2], l[3]), detail);
    }
  }

  static List<List<double>> _details(String category) => switch (category) {
    '상의' => [
      [19, 50, 45, 50],
    ],
    '하의' => [
      [19, 11, 45, 11],
    ],
    '아우터' => [
      [25, 6, 32, 27],
      [39, 6, 32, 27],
      [32, 27, 32, 59],
      [21, 42, 26, 42],
      [38, 42, 43, 42],
    ],
    '신발' => [
      [7, 43, 57, 43],
    ],
    _ => [
      [10, 36, 54, 36],
    ],
  };

  static Path _polygon(List<double> p) {
    final path = Path()..moveTo(p[0], p[1]);
    for (var i = 2; i < p.length; i += 2) {
      path.lineTo(p[i], p[i + 1]);
    }
    return path..close();
  }

  static Path _shape(String category) => switch (category) {
    '상의' =>
      Path()
        ..moveTo(21, 10)
        ..lineTo(8, 18)
        ..lineTo(13, 31)
        ..lineTo(18, 28)
        ..lineTo(18, 55)
        ..lineTo(46, 55)
        ..lineTo(46, 28)
        ..lineTo(51, 31)
        ..lineTo(56, 18)
        ..lineTo(43, 10)
        ..quadraticBezierTo(32, 19, 21, 10)
        ..close(),
    '하의' => _polygon([19, 5, 45, 5, 49, 60, 36, 60, 32, 24, 28, 60, 15, 60]),
    '아우터' => _polygon([
      23, 5, 11, 13, 7, 42, 14, 43, 17, 27, 16, 60, //
      48, 60, 47, 27, 50, 43, 57, 42, 53, 13, 41, 5, 32, 17,
    ]),
    '신발' =>
      Path()
        ..moveTo(7, 24)
        ..quadraticBezierTo(16, 29, 25, 22)
        ..quadraticBezierTo(33, 33, 47, 35)
        ..quadraticBezierTo(58, 37, 58, 47)
        ..lineTo(7, 47)
        ..close(),
    // 포인트: 가방
    _ =>
      Path()
        ..fillType = PathFillType.evenOdd
        ..addRRect(RRect.fromLTRBR(10, 26, 54, 56, const Radius.circular(6)))
        ..addPath(
          Path()
            ..moveTo(20, 26)
            ..arcToPoint(
              const Offset(44, 26),
              radius: const Radius.circular(12),
            )
            ..lineTo(40, 26)
            ..arcToPoint(
              const Offset(24, 26),
              radius: const Radius.circular(8),
              clockwise: false,
            )
            ..close(),
          Offset.zero,
        ),
  };

  @override
  bool shouldRepaint(_GarmentPainter old) =>
      old.color != color || old.category != category;
}

final _photoBytes = Expando<Uint8List>(); // 다시 그릴 때마다 디코딩하지 않게 보관

/// 아이템의 사진. 사진이 없거나 열리지 않으면 [fallback]을 보여 준다.
class ItemPhoto extends StatelessWidget {
  const ItemPhoto(this.item, {super.key, required this.fallback});

  final Item item;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final provider = _provider();
    if (provider == null) return fallback;
    return Image(
      image: provider,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      semanticLabel: '${item.name} 사진',
      errorBuilder: (_, _, _) => fallback,
    );
  }

  ImageProvider? _provider() {
    final src = item.image;
    if (src.startsWith('https://')) {
      return NetworkImage(
        src,
        webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
      );
    }
    if (!src.startsWith('data:image/')) return null;
    try {
      final bytes = _photoBytes[item] ??= base64Decode(
        src.substring(src.indexOf(',') + 1),
      );
      return MemoryImage(bytes);
    } on FormatException {
      return null;
    }
  }
}

/// 사진이 있으면 사진을, 없으면 옷 모양을 보여 준다.
class ItemPicture extends StatelessWidget {
  const ItemPicture(this.item, {super.key, this.radius = 14});

  final Item item;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final garment = Center(
      child: Garment(category: item.category, color: item.swatch),
    );
    if (item.image.isEmpty) return garment;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: ItemPhoto(item, fallback: garment),
    );
  }
}

/// 작은 아이템 그림 — 색 띠 스타일이면 색 견본, 옷장 스타일이면 옷 모양
class ItemThumb extends StatelessWidget {
  const ItemThumb(this.item, {super.key, this.size = 44});

  final Item item;
  final double size;

  @override
  Widget build(BuildContext context) {
    final style = context.watch<SettingsViewModel>().style;
    return SizedBox.square(
      dimension: size,
      child: style == AppStyle.closet
          ? ItemPicture(item, radius: size * 0.28)
          : DecoratedBox(
              decoration: BoxDecoration(
                color: item.swatch,
                borderRadius: BorderRadius.circular(size * 0.28),
              ),
            ),
    );
  }
}

/// 코디 한 벌 — 색 띠면 색을 이어 붙이고, 옷장이면 옷을 나란히 놓는다.
/// [base]는 아이템이 아닌 기준 색(색 매칭의 목표 색)이다.
class OutfitView extends StatelessWidget {
  const OutfitView({super.key, required this.items, this.base});

  final List<Item> items;
  final Color? base;

  @override
  Widget build(BuildContext context) {
    final style = context.watch<SettingsViewModel>().style;
    if (style == AppStyle.band) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: SizedBox(
          height: 150,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (base != null) Expanded(child: ColoredBox(color: base!)),
              for (final c in items)
                Expanded(child: ColoredBox(color: c.swatch)),
            ],
          ),
        ),
      );
    }
    return Container(
      height: 150,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Row(
        children: [
          if (base != null)
            Expanded(
              child: Center(
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: base,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          for (final c in items)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ItemPicture(c),
              ),
            ),
        ],
      ),
    );
  }
}
