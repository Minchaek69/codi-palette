// 위시 항아리 — 갖고 싶은 옷을 오린 스티커째 유리 항아리에 넣어 둔다. 누르면 그 옷이 열린다.
// 옷이 쌓이는 자리는 pileUp()이 옷의 id로만 정한다 → 다시 그려도 같은 자리에 있다.
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show BoxHitTestResult, RenderProxyBox;
import 'package:provider/provider.dart';

import '../data/photo_cutout.dart' show isSticker;
import '../models/item.dart';
import '../viewmodels/item_view_model.dart';
import 'app_style.dart';
import 'collage.dart';
import 'garment.dart';
import 'motion.dart';
import 'paper_bits.dart';
import 'sticker.dart';
import 'sticker_shapes.dart';

/// 이만큼까지는 크게 보인다. 더 많으면 먼저 넣은 옷이 작아져 아래에 깔린다
const jarFront = 14;

/// 항아리 안에서 옷 하나가 놓인 자리
typedef JarSpot = ({Offset center, Size size, double angle});

/// 오리지 못해 네모난 채로 둔 사진인지 (흰 테두리를 두른 사진으로 보인다)
bool isPlainPhoto(String src) =>
    src.isNotEmpty && !isSticker(src) && !src.startsWith(assetMark);

/// 네모난 사진을 보일 비율. 모르면 세로로 조금 긴 사진으로 본다
double photoAspect(String src) => (_pngAspect(src) ?? 0.8).clamp(0.6, 1.6);

/// PNG 머리말에서 가로 / 세로만 읽는다 (그림을 다 풀지 않아도 된다). PNG가 아니면 null
double? _pngAspect(String src) {
  final from = src.indexOf(',') + 1;
  if (!src.startsWith('data:image/png') || src.length < from + 32) return null;
  try {
    final head = ByteData.sublistView(
      base64Decode(src.substring(from, from + 32)),
    );
    final (w, h) = (head.getUint32(16), head.getUint32(20));
    return w == 0 || h == 0 ? null : (w / h).clamp(0.3, 3.0);
  } on FormatException {
    return null;
  }
}

/// 그 옷 그림의 가로 / 세로. 앱에 든 사진(asset:)은 열려야 알 수 있어 종류로 짐작한 값이다 → [watchAsset]
double pictureAspect(Item i) {
  final src = i.image;
  if (src.isEmpty) {
    final (w, h, _) = stickerShapes[stickerOfItem(i)]!;
    return w / h;
  }
  if (isPlainPhoto(src)) return photoAspect(src);
  return _pngAspect(src) ??
      switch (i.category) {
        '하의' => 0.72,
        '원피스' => 0.75,
        _ => 1.05,
      };
}

/// 앱에 든 사진이 열리면 진짜 비율을 한 번 알려 준다. 이미 열려 있으면 바로(now = true)
void watchAsset(String src, void Function(double aspect, bool now) then) {
  final stream = AssetImage(
    'assets/closet/${src.substring(assetMark.length)}.png',
  ).resolve(ImageConfiguration.empty);
  late final ImageStreamListener listener;
  listener = ImageStreamListener((info, sync) {
    final a = info.image.width / info.image.height;
    info.dispose();
    stream.removeListener(listener);
    then(a, sync);
  }, onError: (_, _) => stream.removeListener(listener));
  stream.addListener(listener);
}

/// 큰 제목 — 낱말 사이에서만 줄을 바꾸고, 가장 긴 낱말도 [maxLines]줄 안에 들어가게 글자를 줄인다
class WishTitle extends StatelessWidget {
  const WishTitle(this.text, {super.key, this.size = 40, this.maxLines = 3});

  final String text;
  final double size;
  final int maxLines;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final base = Theme.of(context).textTheme.displaySmall!;
      // 이미 크므로 글자를 키워도 1.2배까지만 커진다
      final most =
          size * math.min(1.2, MediaQuery.textScalerOf(context).scale(10) / 10);
      late TextStyle style;
      late List<String> lines;
      for (var px = most; ; px -= 2) {
        style = base.copyWith(
          fontSize: px,
          height: 1.12,
          letterSpacing: -px * 0.03,
        );
        final (wrapped, fits) = _wrap(style, box.maxWidth);
        lines = wrapped;
        if (fits && lines.length <= maxLines || px <= 20) break;
      }
      return Semantics(
        header: true,
        child: Text(
          lines.join('\n'),
          semanticsLabel: text,
          textScaler: TextScaler.noScaling,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
          style: style,
        ),
      );
    },
  );

  (List<String>, bool) _wrap(TextStyle style, double width) {
    double wide(String s) {
      final p = TextPainter(
        text: TextSpan(text: s, style: style),
        textDirection: TextDirection.ltr,
      )..layout();
      final w = p.width;
      p.dispose();
      return w;
    }

    final lines = <String>[];
    var fits = true;
    for (final part in text.split('\n')) {
      var line = '';
      for (final word in part.split(' ')) {
        final next = line.isEmpty ? word : '$line $word';
        if (line.isNotEmpty && wide(next) > width) {
          lines.add(line);
          line = word;
        } else {
          line = next;
        }
        if (wide(line) > width) fits = false;
      }
      lines.add(line);
    }
    return (lines, fits);
  }
}

/// 화면 아래에 늘 보이는 버튼의 자리 — 위의 내용이 뚝 잘리지 않고 종이색([paper])으로 흐려진다
class WishBar extends StatelessWidget {
  const WishBar({super.key, required this.paper, required this.child});

  final Color paper;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    clipBehavior: Clip.none,
    children: [
      Positioned(
        left: 0,
        right: 0,
        top: -24,
        height: 24,
        child: IgnorePointer(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [paper.withValues(alpha: 0), paper],
              ),
            ),
          ),
        ),
      ),
      SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            sideOf(context),
            4,
            sideOf(context),
            // 자판이 올라오면 버튼도 그 위로 올라온다
            MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: child,
        ),
      ),
    ],
  );
}

// ── 쌓기 ──

/// 같은 글자는 어느 기기에서나 같은 값 (0~1). String.hashCode는 실행할 때마다 다를 수 있다
double _dice(String id, int salt) {
  var h = 2166136 + salt * 7919;
  for (final c in id.codeUnits) {
    h = (h * 33 + c) & 0xFFFFFF;
  }
  h = ((h ^ (h >> 9)) * 97 + salt * 131) & 0xFFFFFF;
  return ((h ^ (h >> 11)) % 10007) / 10007;
}

/// 옷마다 다른 크기 — 신발 · 모자는 작게
double _bulk(Item i) => switch (i.category) {
  '원피스' => 1.12,
  '아우터' => 1.06,
  '신발' => 0.74,
  '포인트' => 0.66,
  _ => 1.0,
};

class _Body {
  _Body(this.item, this.old, this.angle);

  final Item item;
  final bool old; // 아래에 깔리는, 먼저 넣은 옷
  final double angle;
  late Size size;
  late double r; // 옷을 덮는 동그라미의 반지름
  late List<Offset> dots; // 동그라미 자리 (긴 옷은 둘이나 셋)
  Offset at = Offset.zero;

  void resize(double long, double aspect) {
    size = aspect > 1 ? Size(long, long / aspect) : Size(long * aspect, long);
    final ratio = size.longestSide / size.shortestSide;
    final count = ratio < 1.2
        ? 1
        : ratio < 1.75
        ? 2
        : 3;
    r = count == 1
        ? (size.width + size.height) / 4 * 0.94
        : size.shortestSide / 2 * 0.98;
    final reach = size.longestSide / 2 - r;
    final axis = aspect > 1
        ? Offset(math.cos(angle), math.sin(angle))
        : Offset(-math.sin(angle), math.cos(angle));
    dots = [
      for (var n = 0; n < count; n++)
        count == 1 ? Offset.zero : axis * (reach * (n * 2 / (count - 1) - 1)),
    ];
  }
}

/// 옷([items], 먼저 넣은 순)을 하나씩 떨어뜨려 바닥부터 쌓는다. 돌려주는 순서 = 뒤 → 앞.
/// [shake]가 바뀌면 다르게 쌓이고, [front]는 더미에서 빠져나와 맨 앞 위쪽에 크게 놓인다.
/// [settled]에 있던 옷은 그 자리에서 조금 내려앉기만 하고, 없던 옷만 위에서 떨어진다.
Map<Item, JarSpot> pileUp(
  List<Item> items, {
  required Rect inside,
  required double corner,
  required double Function(Item) aspectOf,
  int shake = 0,
  String? front,
  Map<String, JarSpot> settled = const {},
}) {
  if (items.isEmpty) return const {};
  final star = items.where((i) => i.id == front).firstOrNull;
  final order = [
    for (final i in items)
      if (i.id != front) i,
  ];
  final oldCount = math.max(0, order.length - jarFront);
  final bodies = [
    for (final (n, i) in order.indexed)
      _Body(
        i,
        n < oldCount,
        settled[i.id]?.angle ?? (_dice(i.id, shake) - 0.5) * 0.95,
      ),
  ];
  double share(_Body b) => _bulk(b.item) * (b.old ? 0.62 : 1);

  // 옷 넓이의 합이 항아리를 알맞게 채우는 크기에서 시작해, 넘치면 조금씩 줄인다
  var area = 0.0;
  for (final b in bodies) {
    final a = aspectOf(b.item);
    area += share(b) * share(b) * math.min(a, 1 / a) * (b.old ? 0.45 : 1);
  }
  final cap = inside.width * (items.length == 1 ? 0.86 : 0.66);
  var long = bodies.isEmpty
      ? cap
      : math.min(cap, math.sqrt(inside.width * inside.height * 2.4 / area));
  // 한 벌 더 넣었다고 있던 옷이 커지지는 않는다
  final before = [
    for (final b in bodies)
      if (settled[b.item.id] case final s? when !b.old)
        s.size.longestSide / share(b),
  ];
  if (before.isNotEmpty && items.length > settled.length) {
    long = math.min(long, before.reduce(math.min));
  }
  final was = long;
  // 크기마다 몇 가지로 떨어뜨려 보고, 가장 크게 들어가는 더미를 쓴다
  final ways = order.length > jarFront ? 2 : 6;
  for (var tries = 0; tries < 14 && bodies.isNotEmpty; tries++) {
    for (final b in bodies) {
      b.resize(long * share(b), aspectOf(b.item));
    }
    List<Offset>? best;
    var least = double.infinity;
    for (var way = 0; way < ways; way++) {
      final top = _drop(
        bodies,
        inside,
        corner,
        shake * 10 + way,
        settled: settled,
        shrink: long / was,
      );
      final moved = [
        for (final b in bodies)
          if (settled[b.item.id] case final s?) (b.at - s.center).distance,
      ].fold(0.0, math.max);
      if (top < inside.top && (best != null || tries < 13)) continue;
      // 있던 옷이 가장 적게 움직인 더미를 고른다. 모두 새 옷이면 처음 들어간 것
      if (moved < least) {
        (best, least) = ([for (final b in bodies) b.at], moved);
      }
      if (settled.isEmpty) break;
    }
    if (best != null) {
      for (final (n, b) in bodies.indexed) {
        b.at = best[n];
      }
      break;
    }
    long *= settled.isEmpty ? 0.95 : 0.97;
  }
  final spots = {
    for (final b in bodies)
      b.item: (center: b.at, size: b.size, angle: b.angle),
  };
  if (star != null) {
    spots[star] = _starSpot(inside, aspectOf(star), _dice(star.id, shake));
  }
  return spots;
}

/// 뽑힌 옷의 자리 — 신발 · 가방도 주인공으로 보이게, 종류와 상관없이 넓이가 같다
JarSpot _starSpot(Rect inside, double a, double dice) {
  final wide = inside.width;
  final side = wide * 0.58;
  var size = Size(side * math.sqrt(a), side / math.sqrt(a));
  final long = size.longestSide;
  if (long > wide * 0.76) size *= wide * 0.76 / long;
  return (
    center: Offset(
      inside.center.dx,
      inside.top + math.max(size.height / 2, wide * 0.24),
    ),
    size: size,
    angle: (dice - 0.5) * 0.24,
  );
}

/// 위에서부터 떨어뜨린다. 돌려주는 값은 더미의 맨 위 높이
double _drop(
  List<_Body> bodies,
  Rect inside,
  double corner,
  int shake, {
  Map<String, JarSpot> settled = const {},
  double shrink = 1,
}) {
  const rounds = 300;
  final step = inside.width * 0.03;
  final floor = inside.bottomCenter;
  var y = settled.isEmpty ? inside.bottom : inside.top;
  for (final (n, b) in bodies.indexed) {
    // 있던 옷은 그 자리에서 (작아진 만큼만 바닥 쪽으로 모여) 시작한다
    if (settled[b.item.id] case final s?) {
      b.at = floor + (s.center - floor) * shrink;
      continue;
    }
    // 왼쪽 · 오른쪽을 번갈아 떨어뜨려 한쪽에만 쌓이지 않게 한다
    final lean =
        (n.isEven ? -0.22 : 0.22) + (_dice(b.item.id, shake + 7) - 0.5) * 0.5;
    y -= b.size.longestSide * (b.old ? 0.18 : 0.42);
    b.at = Offset(
      inside.center.dx + (bodies.length == 1 ? 0 : lean * inside.width),
      y,
    );
  }
  for (var t = 0; t < rounds; t++) {
    final pull = step * (t < rounds * 0.6 ? 1 : (1 - t / rounds) * 1.2);
    for (final (n, b) in bodies.indexed) {
      // 살살 흔들며 내려야 빈틈으로 미끄러져 들어간다
      final still = settled.containsKey(b.item.id);
      b.at += Offset(
        still ? 0 : math.sin(t * 0.5 + n) * pull * 0.35,
        still ? pull * 0.4 : pull,
      );
    }
    for (var i = 0; i < bodies.length; i++) {
      for (var j = i + 1; j < bodies.length; j++) {
        final (a, b) = (bodies[i], bodies[j]);
        // 스티커끼리는 조금 겹친다. 먼저 넣은 옷은 더 촘촘히 깔린다
        final tight = a.old && b.old
            ? 0.5
            : a.old || b.old
            ? 0.66
            : 0.72;
        for (final p in a.dots) {
          for (final q in b.dots) {
            final gap = (b.at + q) - (a.at + p);
            final want = (a.r + b.r) * tight;
            final d = gap.distance;
            if (d >= want) continue;
            final push = d < 0.01
                ? Offset(want / 4, 0)
                : gap / d * ((want - d) / 2);
            a.at -= push;
            b.at += push;
          }
        }
      }
    }
    for (final b in bodies) {
      for (final p in b.dots) {
        b.at += _pushIn(b.at + p, b.r, inside, corner);
      }
      // 소매 끝도 유리에 잘리지 않게, 기울인 네모의 끝까지 안에 둔다
      final (c, s) = (math.cos(b.angle).abs(), math.sin(b.angle).abs());
      final half = Offset(
        (b.size.width * c + b.size.height * s) * 0.47,
        (b.size.height * c + b.size.width * s) * 0.47,
      );
      b.at = Offset(
        half.dx * 2 < inside.width
            ? b.at.dx.clamp(inside.left + half.dx, inside.right - half.dx)
            : inside.center.dx,
        math.min(b.at.dy, inside.bottom - half.dy),
      );
    }
  }
  return bodies
      .expand((b) => b.dots.map((p) => b.at.dy + p.dy - b.r))
      .reduce(math.min);
}

/// 동그라미가 유리벽 밖으로 나간 만큼 안으로 민다
Offset _pushIn(Offset c, double r, Rect inside, double corner) {
  final x = inside.width > r * 2
      ? c.dx.clamp(inside.left + r, inside.right - r)
      : inside.center.dx;
  final y = math.min(c.dy, inside.bottom - r);
  var to = Offset(x, y);
  final bend = math.max(corner, r); // 둥근 바닥 모서리
  final hub = Offset(
    x < inside.center.dx ? inside.left + bend : inside.right - bend,
    inside.bottom - bend,
  );
  final off = to - hub;
  final past = x < inside.center.dx ? off.dx < 0 : off.dx > 0;
  if (past && off.dy > 0 && off.distance > bend - r) {
    to = hub + off / off.distance * (bend - r);
  }
  return to - c;
}

// ── 모양 ──

/// 항아리의 치수 — 모두 너비에 대한 비율이라 어느 폭에서나 같은 모양이다
class _Glass {
  _Glass(this.w);

  final double w;
  double get h => w * 1.13;
  double get line => w * 0.021; // 흰 테두리 굵기
  double get corner => w * 0.17;

  Rect get inside => Rect.fromLTRB(w * 0.055, w * 0.335, w * 0.945, w * 1.075);
  RRect get rim => RRect.fromLTRBR(
    w * 0.17,
    w * 0.135,
    w * 0.83,
    w * 0.205,
    Radius.circular(w * 0.035),
  );

  Path get body {
    double x(double v) => v * w;
    return Path()
      ..moveTo(x(0.215), x(0.205))
      ..cubicTo(x(0.215), x(0.275), x(0.03), x(0.255), x(0.03), x(0.43))
      ..lineTo(x(0.03), x(0.92))
      ..arcToPoint(
        Offset(x(0.21), x(1.1)),
        radius: Radius.circular(x(0.18)),
        clockwise: false,
      )
      ..lineTo(x(0.79), x(1.1))
      ..arcToPoint(
        Offset(x(0.97), x(0.92)),
        radius: Radius.circular(x(0.18)),
        clockwise: false,
      )
      ..lineTo(x(0.97), x(0.43))
      ..cubicTo(x(0.97), x(0.255), x(0.785), x(0.275), x(0.785), x(0.205))
      ..close();
  }

  /// 옷이 보이는 곳 — 항아리 안 + 입구 위(새 옷이 떨어지는 길)
  Path get opening => Path.combine(
    PathOperation.union,
    body,
    Path()..addRect(Rect.fromLTRB(w * 0.215, -w, w * 0.785, w * 0.21)),
  );
}

/// 뒤쪽 유리 — 옷보다 먼저 그린다
class _BackGlass extends CustomPainter {
  const _BackGlass();

  @override
  void paint(Canvas canvas, Size size) {
    final g = _Glass(size.width);
    final shape = Path.combine(
      PathOperation.union,
      g.body,
      Path()..addRRect(g.rim),
    );
    canvas
      ..drawPath(
        shape.shift(Offset(0, g.w * 0.012)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = g.line * 1.5
          ..color = const Color(0x2422252C)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, g.w * 0.014),
      )
      ..drawPath(g.body, Paint()..color = const Color(0xBFF5F8FA));
  }

  @override
  bool shouldRepaint(_BackGlass old) => false;
}

/// 앞쪽 유리 — 옷 위에 두꺼운 흰 테두리와 빛 한 줄을 얹는다
class _FrontGlass extends CustomPainter {
  const _FrontGlass();

  @override
  void paint(Canvas canvas, Size size) {
    final g = _Glass(size.width);
    final w = g.w;
    final white = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = g.line
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = Colors.white;
    canvas
      ..drawPath(g.body, white)
      ..drawRRect(g.rim, Paint()..color = const Color(0xFFFAF8F1))
      ..drawRRect(g.rim, white);
    final shine = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = w * 0.03
      ..color = const Color(0xB8FFFFFF);
    canvas
      ..drawPath(
        Path()
          ..moveTo(w * 0.095, w * 0.60)
          ..lineTo(w * 0.095, w * 0.43)
          ..quadraticBezierTo(w * 0.097, w * 0.365, w * 0.155, w * 0.335),
        shine,
      )
      ..drawLine(
        Offset(w * 0.095, w * 0.675),
        Offset(w * 0.095, w * 0.69),
        shine,
      )
      ..drawPath(
        Path()
          ..moveTo(w * 0.915, w * 0.9)
          ..quadraticBezierTo(w * 0.91, w * 1.01, w * 0.81, w * 1.045),
        shine..strokeWidth = w * 0.018,
      );
  }

  @override
  bool shouldRepaint(_FrontGlass old) => false;
}

// ── 위젯 ──

/// StatefulWidget: 흔든 횟수 · 떨어지는 움직임 · 사진의 비율은 이 항아리만 쓰는 값이다.
class WishJar extends StatefulWidget {
  const WishJar({
    super.key,
    required this.items,
    required this.onTap,
    required this.onAdd,
    this.newId,
  });

  final List<Item> items; // 먼저 넣은 순 (ItemViewModel.wishes 그대로)
  final ValueChanged<Item> onTap;
  final VoidCallback onAdd;
  final String? newId; // 방금 넣은 옷 — 위에서 떨어진다

  @override
  State<WishJar> createState() => _WishJarState();
}

class _WishJarState extends State<WishJar>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  // 목록을 내렸다 올려도 흔든 자리가 남고, 새 옷이 또 떨어지지 않는다
  @override
  bool get wantKeepAlive => true;

  late final _move = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    value: 1,
  );
  final _aspects = <String, double>{}; // 사진 → 가로 / 세로
  int _shake = 0;
  bool _shaking = false;
  String? _front; // 흔들어 나온 옷
  String? _falling;
  String? _dropped; // 이미 떨어뜨린 옷 — 다시 그려도 또 떨어지지 않는다

  double _width = 0;
  Map<Item, JarSpot> _spots = const {};
  Map<String, JarSpot> _from = const {}; // 움직이기 전 자리
  Map<String, JarSpot> _settled =
      const {}; // 옷이 늘거나 줄기 전 자리 — 있던 옷은 여기서 거의 안 움직인다
  ({double width, int shake, String ids})? _made; // 지금 더미를 무엇으로 쌓았는지
  Object? _key; // 무엇으로 쌓은 더미인지 — 같으면 다시 계산하지 않는다

  @override
  void initState() {
    super.initState();
    _measure();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkNew();
  }

  @override
  void didUpdateWidget(WishJar old) {
    super.didUpdateWidget(old);
    _checkNew();
    if (!widget.items.any((i) => i.id == _front)) _front = null;
    _measure();
  }

  @override
  void dispose() {
    _move.dispose();
    super.dispose();
  }

  /// newId가 먼저 오고 목록은 서버에서 다시 읽은 뒤에 온다 → 그 옷이 목록에 보일 때 한 번 떨어뜨린다
  void _checkNew() {
    final id = widget.newId;
    if (id == null || id == _dropped || !widget.items.any((i) => i.id == id)) {
      return;
    }
    _falling = _dropped = id;
    _front = null;
    _shaking = false;
    if (!reduceMotion(context)) _move.forward(from: 0);
  }

  /// 앱에 든 사진은 열려야 비율을 안다. 알게 되면 그 비율로 다시 쌓는다
  void _measure() {
    for (final i in widget.items) {
      final src = i.image;
      if (!src.startsWith(assetMark) || _aspects.containsKey(src)) continue;
      _aspects[src] = pictureAspect(i);
      watchAsset(src, (a, now) {
        if (!mounted) return;
        now ? _aspects[src] = a : setState(() => _aspects[src] = a);
      });
    }
  }

  double _aspectOf(Item i) => i.image.isEmpty
      ? pictureAspect(i)
      : _aspects[i.image] ??= pictureAspect(i);

  void _pile(double width) {
    final key = (
      width,
      _shake,
      _front,
      [
        for (final i in widget.items) '${i.id} ${_aspectOf(i)} ${i.category}',
      ].join(','),
    );
    if (key == _key) {
      // 자리는 같아도 고친 이름 · 사진은 새 것으로
      final now = {for (final i in widget.items) i.id: i};
      _spots = {for (final e in _spots.entries) now[e.key.id]!: e.value};
      return;
    }
    _key = key;
    if (width == _width) {
      _from = {for (final e in _spots.entries) e.key.id: e.value};
    } else {
      _from = const {};
    }
    _width = width;
    // 옷만 늘거나 줄었으면 지금 자리에서 이어 쌓는다. 사진의 비율이 늦게 와도 같은 자리에서 시작한다
    final now = (
      width: width,
      shake: _shake,
      ids: widget.items.map((i) => i.id).join(','),
    );
    final last = _made;
    if (now != last) {
      final same = last?.width == width && last?.shake == _shake;
      _settled = same ? _from : const {};
      _made = now;
    }
    final g = _Glass(width);
    _spots = pileUp(
      widget.items,
      inside: g.inside,
      corner: g.corner,
      aspectOf: _aspectOf,
      shake: _shake,
      front: _front,
      settled: _settled,
    );
  }

  void _shakeIt() {
    final others = [
      for (final i in widget.items)
        if (i.id != _front) i.id,
    ];
    setState(() {
      _shake++;
      _falling = null;
      _shaking = true;
      _front = others[math.Random().nextInt(others.length)];
    });
    if (!reduceMotion(context)) _move.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final count = widget.items.length;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Column(
          children: [
            LayoutBuilder(
              builder: (context, box) {
                _pile(box.maxWidth);
                return _jar(context, _Glass(box.maxWidth));
              },
            ),
            const SizedBox(height: 16),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                if (count > 1)
                  _JarButton('흔들기', icon: Icons.vibration, onPressed: _shakeIt),
                if (count == 1)
                  _JarButton(
                    '자세히',
                    icon: Icons.open_in_full,
                    onPressed: () => widget.onTap(widget.items.first),
                  )
                else if (count > 1)
                  _JarButton(
                    '모두 보기 $count',
                    icon: Icons.grid_view_rounded,
                    onPressed: () => Navigator.of(
                      context,
                    ).push(motionRoute(context, _AllWishes(widget.onTap))),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _jar(BuildContext context, _Glass g) {
    final w = g.w;
    final front = widget.items.where((i) => i.id == _front).firstOrNull;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.items.isEmpty
          ? '빈 위시 항아리'
          : '위시 항아리, 옷 ${widget.items.length}개',
      child: SizedBox(
        width: w,
        height: g.h,
        // 왜 움직이나: 새 옷이 항아리에 들어갔다는 것 · 흔들어서 순서가 섞였다는 것을 보여 준다
        child: AnimatedBuilder(
          animation: _move,
          builder: (context, _) {
            final t = _move.value;
            final sway = _shaking
                ? math.sin(t * math.pi * 6) * (1 - t) * 0.05
                : 0.0;
            return Transform.rotate(
              angle: sway,
              alignment: Alignment.bottomCenter,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(painter: _BackGlass()),
                    ),
                  ),
                  if (widget.items.isEmpty) _empty(context, g),
                  Positioned.fill(
                    child: ClipPath(
                      clipper: const _JarClip(),
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          for (final MapEntry(key: i, value: s)
                              in _spots.entries)
                            _sticker(i, s, t, w),
                        ],
                      ),
                    ),
                  ),
                  const Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(painter: _FrontGlass()),
                    ),
                  ),
                  _lid(w, _falling == null || _shaking ? 0 : _lift(t)),
                  Positioned(
                    left: w * 0.02,
                    top: w * 0.225,
                    child: MediaQuery.withClampedTextScaling(
                      maxScaleFactor: 1.4,
                      child: ExcludeSemantics(
                        child: StickerTag(
                          widget.items.isEmpty
                              ? '위시 항아리'
                              : '위시 항아리 ${widget.items.length}',
                          tilt: -6,
                        ),
                      ),
                    ),
                  ),
                  if (front != null && t == 1)
                    _starTag(front, _spots[front]!, w),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// 뽑힌 옷의 아래 끝에 이름표를 단다
  Widget _starTag(Item i, JarSpot s, double w) => Positioned(
    left: w * 0.08,
    right: w * 0.08,
    top:
        s.center.dy +
        (s.size.height * math.cos(s.angle) +
                s.size.width * math.sin(s.angle).abs()) /
            2 -
        w * 0.045,
    child: Center(
      child: IgnorePointer(
        child: Semantics(
          liveRegion: true,
          label: '오늘은 ${i.name}',
          excludeSemantics: true,
          child: StickerTag('오늘은 ${i.name}', tilt: -3),
        ),
      ),
    ),
  );

  Widget _sticker(Item i, JarSpot s, double t, double w) {
    var (:center, :size, :angle) = s;
    if (t < 1) {
      // 한 번에 여러 벌을 넣었으면 새 옷이 모두 떨어진다
      if (i.id == _falling ||
          (_falling != null && _from.isNotEmpty && !_from.containsKey(i.id))) {
        // 입구에서 떨어져 두 번 작게 튄다
        // 뚜껑이 먼저 열린 다음에 떨어진다
        final late = ((t - 0.14) / 0.86).clamp(0.0, 1.0);
        final fall = Curves.bounceOut.transform(late);
        final start = Offset(w / 2, -size.height * 0.4);
        center = Offset(
          start.dx + (center.dx - start.dx) * Curves.easeIn.transform(late),
          start.dy + (center.dy - start.dy) * fall,
        );
        angle += (1 - fall) * 0.5;
      } else if (_from[i.id] case final from?) {
        final e = Curves.easeInOutCubic.transform(t);
        final hop = _shaking
            ? math.sin(t * math.pi) * w * 0.12 * (0.4 + _dice(i.id, _shake))
            : 0.0;
        center = Offset.lerp(from.center, center, e)! - Offset(0, hop);
        angle = from.angle + (angle - from.angle) * e;
        size = Size.lerp(from.size, size, e)!;
      }
    }
    // 아래에 깔린 작은 옷도 손가락으로 누를 만큼 자리를 준다
    final (tapW, tapH) = (
      math.max(size.width, 44.0),
      math.max(size.height, 44.0),
    );
    return Positioned(
      key: ValueKey('wish-${i.id}'),
      left: center.dx - tapW / 2,
      top: center.dy - tapH / 2,
      width: tapW,
      height: tapH,
      child: Transform.rotate(
        angle: angle,
        child: _RoundHit(
          child: Semantics(
            button: true,
            label: '${i.category} ${i.name}',
            excludeSemantics: true,
            onTap: () => widget.onTap(i),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => widget.onTap(i),
              // 왜 움직이나: 누른 스티커가 그대로 커져, 같은 옷을 자세히 보는 중임을 안다
              child: Center(
                child: SizedBox.fromSize(
                  size: size,
                  child: Hero(
                    tag: 'shop-${i.id}',
                    child: ItemPicture(i, radius: 12),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 뚜껑이 열린 정도 — 얼른 열렸다가, 옷이 들어간 뒤에 천천히 내려온다
  static double _lift(double t) => t < 0.16
      ? Curves.easeOut.transform(t / 0.16)
      : 1 - Curves.easeInOut.transform(((t - 0.55) / 0.45).clamp(0.0, 1.0));

  /// 비스듬히 열어 둔 뚜껑
  Widget _lid(double w, double lift) => Positioned(
    // 새 옷이 들어가는 동안 오른쪽 끝을 딛고 일어선다 (항아리 너비를 넘지 않는다)
    left: w * (0.38 + lift * 0.11),
    top: w * (0.01 - lift * 0.14),
    width: w * 0.58,
    height: w * 0.12,
    child: IgnorePointer(
      child: Tilted(-10 + lift * 66, child: const CustomPaint(painter: _Lid())),
    ),
  );

  /// 빈 항아리 — 아직 색이 없는 옷 세 벌이 자리를 보여 준다
  Widget _empty(BuildContext context, _Glass g) {
    final w = g.w;
    return Positioned.fill(
      child: Stack(
        children: [
          for (final (shape, x, y, size, tilt) in const [
            ('데님', 0.10, 0.68, 0.36, -16.0),
            ('맨투맨', 0.52, 0.66, 0.38, 12.0),
            ('스니커즈', 0.37, 0.84, 0.23, -6.0),
          ])
            Positioned(
              left: x * w,
              top: y * w,
              width: size * w,
              height: size * w,
              child: ExcludeSemantics(
                child: Tilted(
                  tilt,
                  child: Sticker(shape: shape, color: const Color(0xFFE2E6E8)),
                ),
              ),
            ),
          Positioned(
            left: w * 0.1,
            right: w * 0.1,
            top: w * 0.36, // 왼쪽 위 이름표에 글자가 가리지 않게
            child: Column(
              children: [
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.2,
                  child: Text(
                    '요즘 갖고 싶은 옷,\n여기에 넣어 두세요',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: widget.onAdd,
                  child: const Text('소원 넣기'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// 뚜껑 — 윗면과 옆면 두 조각. 스티커처럼 흰 테두리를 두른다
class _Lid extends CustomPainter {
  const _Lid();

  static const _top = Color(0xFFA9B7C6);
  static const _side = Color(0xFF8799AD);

  @override
  void paint(Canvas canvas, Size size) {
    final (w, h) = (size.width, size.height);
    final top = RRect.fromLTRBAndCorners(
      w * 0.05,
      h * 0.06,
      w * 0.95,
      h * 0.5,
      topLeft: Radius.circular(h * 0.4),
      topRight: Radius.circular(h * 0.4),
    );
    final side = RRect.fromLTRBR(0, h * 0.4, w, h, Radius.circular(h * 0.2));
    final shape = Path.combine(
      PathOperation.union,
      Path()..addRRect(top),
      Path()..addRRect(side),
    );
    final edge = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.055
      ..strokeJoin = StrokeJoin.round;
    canvas
      ..drawPath(
        shape.shift(Offset(0, h * 0.06)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = w * 0.055
          ..color = const Color(0x2422252C)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      )
      ..drawPath(shape, edge..color = Colors.white)
      ..drawRRect(top, Paint()..color = _top)
      ..drawRRect(side, Paint()..color = _side);
    final rib = Paint()
      ..strokeWidth = w * 0.012
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x40FFFFFF);
    for (var x = 0.08; x < 0.95; x += 0.07) {
      canvas.drawLine(Offset(w * x, h * 0.56), Offset(w * x, h * 0.84), rib);
    }
  }

  @override
  bool shouldRepaint(_Lid old) => false;
}

class _JarClip extends CustomClipper<Path> {
  const _JarClip();

  @override
  Path getClip(Size size) => _Glass(size.width).opening;

  @override
  bool shouldReclip(_JarClip old) => false;
}

/// 스티커의 빈 모서리는 누르지 않은 것으로 친다 → 뒤에 보이는 옷을 누를 수 있다
class _RoundHit extends SingleChildRenderObjectWidget {
  const _RoundHit({super.child});

  @override
  RenderProxyBox createRenderObject(BuildContext context) => _RenderRoundHit();
}

class _RenderRoundHit extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    final x = (position.dx / size.width - 0.5) * 2;
    final y = (position.dy / size.height - 0.5) * 2;
    // 네모와 동그라미의 중간 모양 (모서리만 뺀다)
    if (x * x * x * x + y * y * y * y > 1) return false;
    return super.hitTest(result, position: position);
  }
}

class _JarButton extends StatelessWidget {
  const _JarButton(this.label, {required this.icon, required this.onPressed});

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      backgroundColor: Colors.white,
      side: BorderSide.none,
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 16),
    ),
    onPressed: onPressed,
    icon: Icon(icon, size: 18),
    label: Text(label),
  );
}

/// 항아리를 쏟아 놓은 화면 — 아래에 깔린 옷까지 모두 고를 수 있다 (최근에 넣은 순)
class _AllWishes extends StatelessWidget {
  const _AllWishes(this.onTap);

  final ValueChanged<Item> onTap;

  @override
  Widget build(BuildContext context) {
    final all = context.watch<ItemViewModel>().wishes.reversed.toList();
    final side = sideOf(context);
    final text = Theme.of(context).textTheme;
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    return Scaffold(
      backgroundColor: Paper.butter,
      appBar: AppBar(),
      body: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(side, 0, side, 20),
            sliver: SliverToBoxAdapter(
              child: BigTitle(all.isEmpty ? '항아리가 비었어요' : '소원 ${all.length}개'),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(side, 0, side, bottomOf(context)),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220 * math.min(scale, 1.4),
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                mainAxisExtent: 170 + 56 * scale,
              ),
              delegate: SliverChildBuilderDelegate(
                childCount: all.length,
                (context, n) => MergeSemantics(
                  child: Semantics(
                    button: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () => onTap(all[n]),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            height: 160,
                            width: double.infinity,
                            child: Hero(
                              tag: 'shop-${all[n].id}',
                              child: Tilted(
                                const [-5.0, 4.0, 3.0, -4.0][n % 4],
                                child: ItemPicture(all[n]),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            all[n].name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleSmall,
                          ),
                          if (all[n].price.isNotEmpty)
                            Text(
                              all[n].price,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodySmall,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
