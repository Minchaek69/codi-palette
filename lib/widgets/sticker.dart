// 옷 스티커 — 흰 테두리로 오려 낸 옷. 도안(sticker_shapes.dart)을 그 옷의 색으로 칠한다.
// 이름에 '코트' '카고' '비니' 같은 말이 있으면 그 모양으로, 없으면 종류의 기본 모양으로 그린다.
import 'package:flutter/material.dart';

import '../models/item.dart';
import 'sticker_shapes.dart';

/// 이름에서 모양 찾기 — 위에서부터 먼저 맞는 것 (좁은 말이 넓은 말보다 앞에 온다)
final _byName = <String, List<(RegExp, String)>>{
  '상의': _rules({
    '집업': '후드집업',
    '후드|후디': '후드',
    '조끼|베스트': '니트조끼',
    '가디건|카디건': '가디건',
    '터틀|폴라|목폴라': '터틀넥',
    '스트라이프|줄무늬': '스트라이프',
    '체크|플란넬': '체크셔츠',
    '블라우스|리본': '블라우스',
    '폴로|피케|카라': '폴로',
    '민소매|나시|슬리브리스|탱크': '민소매',
    '크롭': '크롭티',
    '긴팔|롱슬리브': '긴팔티',
    '맨투맨|스웨트|스웻': '맨투맨',
    '티셔츠|반팔|티\$': '티셔츠',
    '셔츠|남방': '셔츠',
    '니트|스웨터|풀오버': '니트',
  }),
  '하의': _rules({
    '플리츠|주름': '플리츠',
    '미니': '미니스커트',
    '치마|스커트': '치마',
    '조거|트레이닝|추리닝|스웨트': '조거',
    '레깅스': '레깅스',
    '반바지|쇼츠|숏팬츠': '반바지',
    '부츠컷|플레어|나팔': '부츠컷',
    '카고': '카고',
    '데님|청바지|진\$': '데님',
  }),
  '원피스': _rules({'오버올|멜빵|점프': '오버올', '셔츠': '셔츠원피스', '니트': '니트원피스'}),
  '아우터': _rules({
    '조끼|베스트': '패딩조끼',
    '롱패딩|벤치': '롱패딩',
    '패딩|다운|푸퍼': '패딩',
    '트렌치|바바리': '트렌치',
    '코트': '코트',
    '청자켓|청재킷|데님|트러커': '청자켓',
    '라이더|가죽|레더|무스탕': '라이더',
    '플리스|후리스|뽀글이|양털': '플리스',
    '블루종|항공|바람막이|점퍼|야상': '블루종',
    '집업|후드': '후드집업',
    '가디건|카디건': '가디건',
    '자켓|재킷|블레이저|정장': '자켓',
  }),
  '신발': _rules({
    '러닝|운동화|트레일': '러닝화',
    '하이탑|캔버스|컨버스': '하이탑',
    '첼시': '첼시부츠',
    '롱부츠|레인부츠|장화': '롱부츠',
    '어그|털': '어그',
    '부츠|워커': '부츠',
    '힐|펌프스': '힐',
    '플랫|메리제인|발레': '플랫슈즈',
    '슬리퍼|쪼리|슬라이드|뮬': '슬리퍼',
    '샌들': '샌들',
    '로퍼|구두|더비|옥스퍼드': '로퍼',
  }),
  '포인트': _rules({
    '머플러|목도리': '머플러',
    '스카프|반다나': '스카프',
    '백팩|배낭': '백팩',
    '토트|에코': '토트백',
    '크로스|숄더|미니백': '크로스백',
    '버킷': '버킷햇',
    '비니': '비니',
    '모자|캡|햇': '볼캡',
    '벨트': '벨트',
    '안경|선글라스': '안경',
    '양말|삭스': '양말',
    '장갑': '장갑',
    '시계|워치': '시계',
  }),
};

List<(RegExp, String)> _rules(Map<String, String> m) => [
  for (final e in m.entries) (RegExp(e.key), e.value),
];

const _byCategory = {
  '상의': '니트',
  '하의': '슬랙스',
  '원피스': '원피스',
  '아우터': '자켓',
  '신발': '스니커즈',
};

/// 이 옷에 쓸 도안 이름
String stickerOfItem(Item i) {
  for (final (word, shape)
      in _byName[i.category] ?? const <(RegExp, String)>[]) {
    if (word.hasMatch(i.name)) return shape;
  }
  return _byCategory[i.category] ?? '가방';
}

/// 도안을 [color]로 칠한 그림. [cut]이면 흰 테두리와 옅은 그림자를 두른다.
class Sticker extends StatelessWidget {
  const Sticker({
    super.key,
    required this.shape,
    required this.color,
    this.cut = true,
  });

  final String shape;
  final Color color;
  final bool cut;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: SizedBox.expand(
      child: CustomPaint(painter: _StickerPainter(shape, color, cut: cut)),
    ),
  );
}

class _StickerPainter extends CustomPainter {
  const _StickerPainter(this.shape, this.color, {required this.cut});

  final String shape;
  final Color color;
  final bool cut;

  static const _edge = 6.5; // 흰 테두리 굵기 (도안 좌표)

  @override
  void paint(Canvas canvas, Size size) {
    final (w, h, _) = stickerShapes[shape]!;
    final layers = _parsed[shape] ??= [
      for (final (d, tone) in stickerShapes[shape]!.$3) (_path(d), tone),
    ];
    // 테두리까지 상자 안에 들어오게 맞춘다
    final fit = applyBoxFit(
      BoxFit.contain,
      Size(w + _edge * 2, h + _edge * 2),
      size,
    ).destination;
    final scale = fit.width / (w + _edge * 2);
    canvas
      ..save()
      ..translate((size.width - fit.width) / 2, (size.height - fit.height) / 2)
      ..scale(scale)
      ..translate(_edge, _edge);
    if (cut) {
      final edge = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _edge
        ..strokeJoin = StrokeJoin.round;
      final shadow = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = _edge
        ..color = const Color(0x2622252C)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.4);
      for (final (path, _) in layers) {
        canvas.drawPath(path.shift(const Offset(0, 2)), shadow);
      }
      for (final (path, _) in layers) {
        canvas
          ..drawPath(path, edge..color = Colors.white)
          ..drawPath(path, Paint()..color = Colors.white);
      }
    }
    for (final (path, tone) in layers) {
      canvas.drawPath(path, Paint()..color = _tone(color, tone));
    }
    canvas.restore();
  }

  /// 어두운 옷은 그늘 대신 밝은 선으로 주름을 보여 준다
  static Color _tone(Color c, int tone) {
    const ink = Color(0xFF12141C);
    final dark = c.computeLuminance() < 0.09;
    final (to, amount) = switch (tone) {
      -1 => dark ? (Colors.white, 0.10) : (ink, 0.11),
      -2 => dark ? (Colors.white, 0.18) : (ink, 0.24),
      -3 => (ink, 0.45),
      1 => (Colors.white, dark ? 0.16 : 0.35),
      2 => (Colors.white, dark ? 0.30 : 0.70),
      3 => (Colors.white, 0.80),
      _ => (c, 0.0),
    };
    return Color.lerp(c, to, amount)!;
  }

  @override
  bool shouldRepaint(_StickerPainter old) =>
      old.color != color || old.shape != shape || old.cut != cut;
}

final _parsed = <String, List<(Path, int)>>{};
final _token = RegExp(r'[MLCAZ]|-?\d+(?:\.\d+)?');

/// SVG 경로 글자 → Path (M L C A Z, 절대 좌표만)
Path _path(String d) {
  final t = _token.allMatches(d).map((m) => m[0]!).toList();
  final p = Path();
  var i = 0;
  double n() => double.parse(t[i++]);
  Offset at() => Offset(n(), n());
  while (i < t.length) {
    switch (t[i++]) {
      case 'M':
        final o = at();
        p.moveTo(o.dx, o.dy);
      case 'L':
        final o = at();
        p.lineTo(o.dx, o.dy);
      case 'C':
        final (a, b, o) = (at(), at(), at());
        p.cubicTo(a.dx, a.dy, b.dx, b.dy, o.dx, o.dy);
      case 'A':
        final r = Radius.elliptical(n(), n());
        i++; // 기울기는 쓰지 않는다
        final (large, sweep) = (n() == 1, n() == 1);
        p.arcToPoint(at(), radius: r, largeArc: large, clockwise: sweep);
      case 'Z':
        p.close();
    }
  }
  return p;
}
