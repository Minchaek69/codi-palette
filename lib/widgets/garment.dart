// 옷 그림 — 종류(itemCategories)별 모양을 그 옷의 색으로 칠한다.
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
    // 옅은 그림자로 바탕에서 띄우고, 아래로 갈수록 조금 짙어지게 칠해 두께를 준다
    canvas.drawPath(
      path.shift(const Offset(0, 1.2)),
      Paint()
        ..color = const Color(0x33141518)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6),
    );
    canvas.drawPath(
      path,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color.lerp(color, Colors.white, 0.1)!,
            Color.lerp(color, _shade, 0.1)!,
          ],
        ).createShader(const Rect.fromLTWH(0, 0, 64, 64)),
    );
    if (category == '신발') {
      // 두툼한 밑창은 윗부분과 다른 밝기로
      canvas.drawRRect(
        RRect.fromLTRBR(4, 42, 61, 51, const Radius.circular(4)),
        Paint()
          ..color = Color.lerp(
            color,
            color.computeLuminance() > 0.5 ? _shade : Colors.white,
            color.computeLuminance() > 0.5 ? 0.18 : 0.75,
          )!,
      );
    }
    canvas.drawPath(
      _details(category),
      Paint()
        ..color = onSwatch(color).withValues(alpha: 0.26)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..strokeCap = StrokeCap.round,
    );
  }

  static const _shade = Color(0xFF141518);

  /// 여밈 · 시보리 · 주름 같은 안쪽 선
  static Path _details(String category) {
    final p = Path();
    void line(double x1, double y1, double x2, double y2) => p
      ..moveTo(x1, y1)
      ..lineTo(x2, y2);
    switch (category) {
      case '상의':
        p
          ..moveTo(22.5, 10.5)
          ..quadraticBezierTo(32, 18.5, 41.5, 10.5);
        line(17.5, 51.5, 46.5, 51.5);
        line(5, 43, 12.6, 45);
        line(59, 43, 51.4, 45);
      case '하의':
        line(19.6, 10, 44.4, 10);
        line(26, 13, 24, 34);
        line(38, 13, 40, 34);
      case '원피스':
        line(24, 30, 40, 30);
        line(28, 39, 25, 54);
        line(36, 39, 39, 54);
      case '아우터':
        p
          ..moveTo(23, 5)
          ..lineTo(26, 19)
          ..lineTo(32, 30)
          ..lineTo(38, 19)
          ..lineTo(41, 5);
        line(32, 30, 32, 59);
        line(20, 43, 26, 42);
        line(44, 43, 38, 42);
      case '신발':
        line(27, 25, 32, 22);
        line(31, 28.5, 36, 25.5);
        line(35, 32, 40, 29);
      case '머플러':
        for (final x in [35.0, 38.5, 42.0]) {
          line(x, 51, x, 57);
        }
        line(21, 21, 43, 21);
      default:
        line(9.5, 36, 54.5, 36);
    }
    return p;
  }

  // 요즘 옷의 넉넉한 품으로 그린다: 어깨가 내려온 상의, 통 넓은 바지, 긴 코트, 밑창 두꺼운 신발
  static Path _shape(String category) => switch (category) {
    '상의' =>
      Path()
        ..moveTo(23, 8)
        ..quadraticBezierTo(32, 15, 41, 8)
        ..lineTo(48, 11)
        ..quadraticBezierTo(54, 14, 56, 22)
        ..lineTo(61, 44)
        ..quadraticBezierTo(61.5, 47, 58.5, 47.6)
        ..lineTo(51.5, 49)
        ..lineTo(47, 32)
        ..lineTo(47.4, 53)
        ..quadraticBezierTo(47.4, 56, 44, 56)
        ..lineTo(20, 56)
        ..quadraticBezierTo(16.6, 56, 16.6, 53)
        ..lineTo(17, 32)
        ..lineTo(12.5, 49)
        ..lineTo(5.5, 47.6)
        ..quadraticBezierTo(2.5, 47, 3, 44)
        ..lineTo(8, 22)
        ..quadraticBezierTo(10, 14, 16, 11)
        ..close(),
    '하의' =>
      Path()
        ..moveTo(20, 5)
        ..lineTo(44, 5)
        ..lineTo(45, 13)
        ..quadraticBezierTo(52, 36, 53, 58)
        ..quadraticBezierTo(53, 60, 51, 60)
        ..lineTo(36, 60)
        ..lineTo(32, 26)
        ..lineTo(28, 60)
        ..lineTo(13, 60)
        ..quadraticBezierTo(11, 60, 11, 58)
        ..quadraticBezierTo(12, 36, 19, 13)
        ..close(),
    '원피스' =>
      Path()
        ..moveTo(22, 5)
        ..lineTo(26, 5)
        ..quadraticBezierTo(32, 21, 38, 5)
        ..lineTo(42, 5)
        ..quadraticBezierTo(40, 13, 44, 18)
        ..quadraticBezierTo(40, 24, 41, 30)
        ..lineTo(53, 57)
        ..quadraticBezierTo(32, 62, 11, 57)
        ..lineTo(23, 30)
        ..quadraticBezierTo(24, 24, 20, 18)
        ..quadraticBezierTo(24, 13, 22, 5)
        ..close(),
    '아우터' =>
      Path()
        ..moveTo(23, 4)
        ..lineTo(32, 9)
        ..lineTo(41, 4)
        ..lineTo(48, 7)
        ..quadraticBezierTo(54, 10, 55.5, 18)
        ..lineTo(60, 43)
        ..quadraticBezierTo(60.4, 45.6, 58, 46)
        ..lineTo(52, 47)
        ..lineTo(48.6, 30)
        ..lineTo(50.5, 58)
        ..quadraticBezierTo(50.6, 60, 48.6, 60)
        ..lineTo(15.4, 60)
        ..quadraticBezierTo(13.4, 60, 13.5, 58)
        ..lineTo(15.4, 30)
        ..lineTo(12, 47)
        ..lineTo(6, 46)
        ..quadraticBezierTo(3.6, 45.6, 4, 43)
        ..lineTo(8.5, 18)
        ..quadraticBezierTo(10, 10, 16, 7)
        ..close(),
    '신발' =>
      Path()
        ..moveTo(6, 25)
        ..quadraticBezierTo(6, 19, 11, 19)
        ..quadraticBezierTo(15, 19, 17, 22)
        ..quadraticBezierTo(20, 25, 25, 21)
        ..quadraticBezierTo(29, 17, 32, 20)
        ..lineTo(42, 29)
        ..quadraticBezierTo(48, 32, 54, 33)
        ..quadraticBezierTo(60, 35, 60, 44)
        ..lineTo(5, 44)
        ..close(),
    '머플러' =>
      Path()
        ..moveTo(18, 14)
        ..quadraticBezierTo(32, 6, 46, 14)
        ..quadraticBezierTo(50, 20, 45, 27)
        ..lineTo(45, 55)
        ..quadraticBezierTo(45, 57, 43, 57)
        ..lineTo(34, 57)
        ..quadraticBezierTo(32, 57, 32, 55)
        ..lineTo(32, 31)
        ..quadraticBezierTo(24, 31, 19, 27)
        ..quadraticBezierTo(14, 20, 18, 14)
        ..close(),
    // 포인트: 어깨에 메는 가방
    _ => Path.combine(
      PathOperation.union,
      Path.combine(
        PathOperation.difference,
        Path()..addOval(const Rect.fromLTRB(13, 7, 51, 58)),
        Path()..addOval(const Rect.fromLTRB(17, 11, 47, 60)),
      ),
      Path()..addRRect(
        RRect.fromRectAndCorners(
          const Rect.fromLTRB(8, 29, 56, 56),
          topLeft: const Radius.circular(5),
          topRight: const Radius.circular(5),
          bottomLeft: const Radius.circular(13),
          bottomRight: const Radius.circular(13),
        ),
      ),
    ),
  };

  @override
  bool shouldRepaint(_GarmentPainter old) =>
      old.color != color || old.category != category;
}

final _photoBytes = <String, Uint8List>{}; // 다시 그릴 때마다 디코딩하지 않게 보관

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
      if (_photoBytes.length > 80) _photoBytes.clear();
      final bytes = _photoBytes[src] ??= base64Decode(
        src.substring(src.indexOf(',') + 1),
      );
      return MemoryImage(bytes);
    } on FormatException {
      return null;
    }
  }
}

/// 가방과 모양이 전혀 다른 목도리는 이름을 보고 따로 그린다
String _drawingOf(Item i) =>
    i.category == '포인트' && RegExp('머플러|목도리|스카프').hasMatch(i.name)
    ? '머플러'
    : i.category;

/// 사진이 있으면 사진을, 없으면 옷 모양을 보여 준다.
class ItemPicture extends StatelessWidget {
  const ItemPicture(this.item, {super.key, this.radius = 14});

  final Item item;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final garment = Center(
      child: Garment(category: _drawingOf(item), color: item.swatch),
    );
    if (item.image.isEmpty) return garment;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: ItemPhoto(item, fallback: garment),
    );
  }
}

/// 색면에 두르는 옅은 선 — 흰 옷도 바탕에 묻히지 않는다
const swatchBorder = Border.fromBorderSide(
  BorderSide(color: Color(0x1F141518)),
);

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
                border: swatchBorder,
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
      return Container(
        height: 150,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(28)),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          border: swatchBorder,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (base != null) Expanded(child: ColoredBox(color: base!)),
            for (final c in items) Expanded(child: ColoredBox(color: c.swatch)),
          ],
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
                    border: swatchBorder,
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
