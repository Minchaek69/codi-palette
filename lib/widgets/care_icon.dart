// 세탁 기호 — 라벨에 있는 그림(ISO 3758)을 먹색 선으로 직접 그린다.
// 대야 = 물세탁 · 세모 = 표백 · 네모 = 말리기 · 다리미 · 동그라미 = 드라이클리닝, × = 하지 않기.
import 'dart:math' as math;
import 'dart:ui' as ui show ClipOp;

import 'package:flutter/material.dart';

import '../logic/care.dart';
import 'app_style.dart';

class CareIcon extends StatelessWidget {
  const CareIcon(
    this.sign, {
    super.key,
    this.size = 40,
    this.color = inkColor,
    this.quiet = false,
  });

  final CareSign sign;
  final double size;
  final Color color;
  final bool quiet; // 옆에 같은 말이 적혀 있으면 화면 읽기에서 뺀다

  @override
  Widget build(BuildContext context) {
    final icon = CustomPaint(
      size: Size.square(size),
      painter: _CarePainter(
        sign,
        color,
        DefaultTextStyle.of(context).style.fontFamily,
      ),
    );
    if (quiet) return ExcludeSemantics(child: icon);
    return Semantics(image: true, label: '세탁 기호, ${sign.label}', child: icon);
  }
}

/// 48 × 48 칸에 그리고 크기에 맞춰 키운다
class _CarePainter extends CustomPainter {
  _CarePainter(this.sign, this.color, this.font);

  final CareSign sign;
  final Color color;
  final String? font;

  @override
  bool shouldRepaint(_CarePainter old) =>
      old.sign != sign || old.color != color || old.font != font;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 48);
    final pen = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    void line(double x1, double y1, double x2, double y2) =>
        canvas.drawLine(Offset(x1, y1), Offset(x2, y2), pen);
    void dot(double x, double y) =>
        canvas.drawCircle(Offset(x, y), 2.1, Paint()..color = color);
    void word(String text, Offset center, double fontSize) {
      final painter = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            fontFamily: font,
            color: color,
            fontSize: fontSize,
            height: 1,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(
        canvas,
        center - Offset(painter.width / 2, painter.height / 2),
      );
      painter.dispose();
    }

    // 대야: 위가 넓은 통과 물결. 아래 줄은 약하게 빨라는 뜻
    void tub({String? text, int bars = 0}) {
      final path = Path()
        ..moveTo(5, 12)
        ..lineTo(10, 36)
        ..lineTo(38, 36)
        ..lineTo(43, 12);
      canvas.drawPath(path, pen);
      final wave = Path()..moveTo(6.2, 17);
      const step = 35.6 / 4;
      for (var i = 0; i < 4; i++) {
        wave.relativeQuadraticBezierTo(step / 2, i.isEven ? -5 : 5, step, 0);
      }
      canvas.save();
      if (sign == CareSign.hand) {
        // 물결이 손을 가로지르지 않게 손 자리는 비운다
        canvas.clipRect(
          const Rect.fromLTRB(16.2, 0, 33, 48),
          clipOp: ui.ClipOp.difference,
        );
      }
      canvas.drawPath(wave, pen);
      canvas.restore();
      if (text != null) word(text, const Offset(24, 27.5), 13);
      for (var i = 0; i < bars; i++) {
        line(11, 40.5 + i * 4.2, 37, 40.5 + i * 4.2);
      }
    }

    // 네모: 가운데 동그라미는 건조기, 선은 자연 건조
    void square() => canvas.drawRect(
      const Rect.fromLTRB(8, 8, 40, 40),
      pen..strokeJoin = StrokeJoin.miter,
    );
    void drum() {
      square();
      canvas.drawCircle(const Offset(24, 24), 13.2, pen);
    }

    void shade() => line(8, 21, 21, 8);

    void triangle() => canvas.drawPath(
      Path()
        ..moveTo(24, 7)
        ..lineTo(43, 40)
        ..lineTo(5, 40)
        ..close(),
      pen,
    );

    void iron(int dots) {
      canvas.drawPath(
        Path()
          ..moveTo(15, 12)
          ..lineTo(35, 12)
          ..quadraticBezierTo(38, 12, 38.6, 15)
          ..lineTo(42, 37)
          ..lineTo(5, 37)
          ..cubicTo(6, 27, 13, 22, 22, 22)
          ..lineTo(39.7, 22),
        pen,
      );
      for (var i = 0; i < dots; i++) {
        dot(26 + (i - (dots - 1) / 2) * 7, 30);
      }
    }

    void circle() => canvas.drawCircle(const Offset(24, 24), 17, pen);

    void cross() {
      line(6, 7, 42, 41);
      line(42, 7, 6, 41);
    }

    switch (sign) {
      case CareSign.wash40:
        tub(text: '40');
      case CareSign.wash30:
        tub(text: '30');
      case CareSign.wash30Mild:
        tub(text: '30', bars: 1);
      case CareSign.wash30Wool:
        tub(text: '30', bars: 2);
      case CareSign.hand:
        tub();
        _hand(canvas, pen);
      case CareSign.noWash:
        tub();
        cross();
      case CareSign.bleach:
        triangle();
      case CareSign.bleachOxygen:
        triangle();
        line(21, 40, 31.6, 20.4);
        line(29, 40, 35.8, 27.6);
      case CareSign.noBleach:
        triangle();
        cross();
      case CareSign.tumble:
        drum();
        dot(20.4, 24);
        dot(27.6, 24);
      case CareSign.tumbleLow:
        drum();
        dot(24, 24);
      case CareSign.noTumble:
        drum();
        cross();
      case CareSign.lineDry:
        square();
        line(24, 14, 24, 34);
      case CareSign.lineShade:
        square();
        shade();
        line(24, 14, 24, 34);
      case CareSign.flatDry:
        square();
        line(14, 24, 34, 24);
      case CareSign.flatShade:
        square();
        shade();
        line(14, 24, 34, 24);
      case CareSign.ironHigh:
        iron(3);
      case CareSign.ironMid:
        iron(2);
      case CareSign.ironLow:
        iron(1);
      case CareSign.noIron:
        iron(0);
        cross();
      case CareSign.dryClean:
        circle();
        // 글꼴마다 글자 높이가 달라 P는 선으로 그려 한가운데에 둔다
        canvas.drawPath(
          Path()
            ..moveTo(20, 31.5)
            ..lineTo(20, 16.5)
            ..lineTo(25, 16.5)
            ..arcToPoint(
              const Offset(25, 25.3),
              radius: const Radius.circular(4.4),
            )
            ..lineTo(20, 25.3),
          pen,
        );
      case CareSign.noDryClean:
        circle();
        cross();
    }
  }

  /// 대야에 담근 손 — 위에서 내려온 손등과 손가락 넷, 옆으로 벌린 엄지
  void _hand(Canvas canvas, Paint pen) {
    final hand = Path()
      ..moveTo(20.5, 8)
      ..lineTo(18.4, 17)
      ..lineTo(14.6, 23.4)
      ..arcToPoint(
        const Offset(17.4, 25.2),
        radius: const Radius.circular(1.7),
        clockwise: false,
      )
      ..lineTo(19.4, 22.6)
      ..lineTo(19.4, 29.6);
    const width = 2.9;
    for (var i = 0; i < 4; i++) {
      final x = 19.4 + i * width;
      final tip = const [29.6, 31.6, 31.6, 29.8][i];
      hand
        ..lineTo(x, tip)
        ..arcToPoint(
          Offset(x + width, tip),
          radius: const Radius.circular(width / 2),
          clockwise: false,
        );
    }
    hand
      ..lineTo(19.4 + 4 * width, 17)
      ..lineTo(29.4, 8);
    canvas.drawPath(hand, pen..strokeWidth = 1.7);
    for (var i = 1; i < 4; i++) {
      final x = 19.4 + i * width;
      canvas.drawLine(Offset(x, 22.5), Offset(x, 29.8), pen);
    }
  }
}

/// 기호와 짧은 말 — 카드에서는 한 줄에 나란히, 말은 띄어쓰기에서 두 줄로 나눈다. 카드의 글과 왼쪽 끝을 맞춘다
class CareSignTile extends StatelessWidget {
  const CareSignTile(
    this.sign, {
    super.key,
    this.size = 40,
    this.color = inkColor,
  });

  final CareSign sign;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: 1.3, // 네 칸이 나란히 서므로 이보다 커지면 낱말이 끊긴다
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 그림 둘레의 빈칸만큼 당겨, 그림과 글자의 왼쪽 끝을 맞춘다
        Transform.translate(
          offset: Offset(-size * 0.1, 0),
          child: CareIcon(sign, size: size, color: color, quiet: true),
        ),
        SizedBox(height: math.max(6, size * 0.16)),
        Text(
          sign.label.replaceAll(' ', '\n'),
          semanticsLabel: sign.label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: color,
            height: 1.25,
            letterSpacing: 0,
          ),
        ),
      ],
    ),
  );
}
