// 코디 일기 한 쪽 — 점 종이 위에 큰 날짜, 오린 내 사진, 그날 입은 옷 스티커, 글.
// 보기 · 꾸미기 · 한 달 모아 보기가 모두 이 위젯으로 그려 저장한 모습이 어디서나 같다.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/photo_cutout.dart' show isSticker;
import '../models/diary.dart';
import '../models/item.dart';
import '../models/plan.dart';
import 'app_style.dart';
import 'collage.dart';
import 'garment.dart';
import 'month_calendar.dart' show tempRange;
import 'motion.dart';
import 'paper_bits.dart' show keepWords;

/// 종이 한 장의 색: 바탕 · 짝이 되는 색종이 · 글자
class DiaryPaper {
  const DiaryPaper(this.label, this.color, this.piece, {this.ink = inkColor});

  final String label;
  final Color color;
  final Color piece;
  final Color ink;

  bool get isDark => ink != inkColor;

  /// 날짜 아래 작은 글씨 (바탕 · 색종이 위에서 4.5:1을 넘는다)
  Color get soft => isDark ? const Color(0xFFC4C7CE) : const Color(0xFF4A4F5A);

  SystemUiOverlayStyle get statusBar =>
      isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;

  /// 흰 종이 조각 · 빈 사람 모양
  Color get pale => isDark ? const Color(0xFF26282D) : const Color(0xFFF6F5F2);
}

/// diaryPaperNames와 같은 순서. 일기만의 색이다 — 앱의 색지(Paper)를 바꿔도 지난 일기는 그대로 있게.
/// 색종이는 바탕과 같은 색상에서 7%쯤 어둡다
const diaryPapers = {
  'mist': DiaryPaper('안개', Color(0xFFDFE3EA), Color(0xFFCBD3E0)),
  'lilac': DiaryPaper('라일락', Color(0xFFE4DFE9), Color(0xFFD2C9DC)),
  'sage': DiaryPaper('세이지', Color(0xFFDDE4DB), Color(0xFFC6D2C3)),
  'butter': DiaryPaper('버터', Color(0xFFF0EAD2), Color(0xFFE3D9B5)),
  'warm': DiaryPaper('살구', Color(0xFFF5E3D2), Color(0xFFEBD0B8)),
  'night': DiaryPaper(
    '밤',
    Color(0xFF17181B),
    Color(0xFF2A2D34),
    ink: Color(0xFFF4F4F2),
  ),
};

DiaryPaper paperOf(DiaryEntry e) =>
    diaryPapers[e.paper] ?? diaryPapers['mist']!;

/// 그날의 옷 — 옷장에 아직 있으면 지금 사진(더 선명하다), 지웠으면 일기에 적어 둔 그림
Item clothItem(DiaryCloth c, Map<String, Item> closet) =>
    closet[c.id] ?? c.item;

class DiaryPage extends StatelessWidget {
  const DiaryPage(
    this.entry, {
    super.key,
    this.closet = const {},
    this.mini = false,
    this.busy = false,
    this.pop = false,
    this.selected,
    this.wordsFrom,
    this.titleField,
    this.bodyField,
    this.titleHint = '',
    this.bodyHint = '',
    this.onDate,
    this.stickerSemantics,
    this.year,
  });

  final DiaryEntry entry;
  final Map<String, Item> closet; // 지금 옷장 (id → 옷)
  final bool mini; // 한 달 모아 보기의 작은 쪽 — 이름표와 글을 뺀다
  final bool busy; // 오리는 중
  final bool pop; // 사진이 톡 붙는 움직임
  final String? selected;

  /// 글자 자리를 정할 때 볼 모습 (끄는 동안 글이 오르내리지 않게)
  final DiaryEntry? wordsFrom;

  /// 꾸미는 중이면 글 대신 놓는 입력 칸. 글자 크기를 넘겨받는다
  final Widget Function(TextStyle style)? titleField;
  final Widget Function(TextStyle style)? bodyField;
  final String titleHint; // 비어 있을 때 자리를 재는 글
  final String bodyHint;
  final VoidCallback? onDate;

  /// 꾸미기 화면이 스티커마다 붙이는 접근성 동작
  final Widget Function(String key, String label, Widget child)?
  stickerSemantics;

  /// 올해. 다른 해의 일기에는 달 앞에 해를 적는다
  final int? year;

  static const _bodySizes = [16.0, 15.0, 14.0]; // 길어지면 조금 작게, 더 길면 아래로

  @override
  Widget build(BuildContext context) =>
      LayoutBuilder(builder: (context, box) => _page(context, box.maxWidth));

  Widget _page(BuildContext context, double w) {
    final h = w * diaryRatio;
    final paper = paperOf(entry);
    final theme = Theme.of(context);
    final layout = layoutOf(entry);
    // 좁은 칸에 놓이는 제목 · 이름표는 1.3배까지만, 글은 설정한 만큼 다 키운다
    final scaler = MediaQuery.textScalerOf(context);
    final snug = scaler.clamp(maxScaleFactor: 1.3);
    final dir = Directionality.of(context);
    final base = theme.textTheme.bodyLarge!.copyWith(color: paper.ink);

    double tall(String text, TextStyle style, double width, TextScaler s) {
      final p = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: dir,
        textScaler: s,
      )..layout(maxWidth: math.max(1, width - 4)); // 4: 입력 칸의 커서 자리
      final height = p.height;
      p.dispose();
      return height;
    }

    // ── 날짜 ──
    final head = Rect.fromLTRB(
      layout.head.left * w,
      layout.head.top * h,
      layout.head.right * w,
      layout.head.bottom * h,
    );
    final lineStyle = base.copyWith(
      fontSize: 15,
      height: 1.2,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
    );
    final otherYear = entry.date.year != (year ?? DateTime.now().year);
    final month = otherYear
        ? '${entry.date.year}. ${entry.date.month}'
        : '${entry.date.month}월';
    final weekday = '${weekdayLabel(entry.date)}요일';
    final lineH = tall(month, lineStyle, 1e4, snug);
    final bigSize = w * (layout.big ? 0.52 : 0.31);
    final numeral = Text(
      '${entry.date.day}',
      textScaler: TextScaler.noScaling, // 이미 아주 큰 글자
      // 글꼴마다 숫자 너비가 달라도 두 자리가 두 줄로 갈라지지 않게
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.visible,
      style: base.copyWith(
        fontSize: bigSize,
        height: 0.98,
        fontWeight: FontWeight.w800,
        letterSpacing: -bigSize * 0.055,
        leadingDistribution: TextLeadingDistribution.even,
      ),
    );

    // ── 이름표 ──
    final weather = entry.weather?.on(entry.date);
    final tags = [
      if (weather != null)
        StickerTag(
          '${weather.label} ${tempRange(weather)}',
          icon: weather.icon,
          tilt: -3,
          light: !layout.inkTags,
        ),
      if (entry.plan.isNotEmpty)
        StickerTag(
          entry.plan,
          tilt: 2.5,
          light: paper.isDark && !layout.inkTags,
        ),
    ];
    final tagH = math.max(15.0, snug.scale(12) * 1.34) + 12;
    final lift = bigSize * 0.09; // 숫자 아래의 빈 곳만큼 요일을 끌어올린다
    final dateEnd = head.top + lineH * 2 + bigSize * 0.98 - lift;
    final tagBox = layout.tags == null
        ? Rect.fromLTRB(head.left, dateEnd + 10, head.right, h)
        : _scaled(layout.tags!, w, h);
    final y = mini || tags.isEmpty || layout.tags != null
        ? dateEnd
        : tagBox.top + tags.length * (tagH + 5);

    // ── 제목과 글: 한 덩어리로 다닌다. 사람 옆에 다 들어가면 옆에, 하나라도 넘치거나
    //    스티커에 가리면 둘 다 그림 아래에 ──
    final (large, less) = layout.big ? (32.0, 27.0) : (23.0, 20.0);
    // 자간은 좁히지 않는다: 낱말을 묶는 보이지 않는 글자에도 먹어 끝 획이 잘린다
    TextStyle titleOf(double size) => base.copyWith(
      fontSize: size,
      height: 1.22,
      fontWeight: FontWeight.w800,
      letterSpacing: 0,
    );
    TextStyle bodyOf(double size) =>
        base.copyWith(fontSize: size, height: 1.6, letterSpacing: 0);
    final wordy = !mini || layout.big; // 글만 있는 날은 작은 쪽에도 글을 보인다
    final hasTitle = wordy && (titleField != null || entry.title.isNotEmpty);
    final hasBody = wordy && (bodyField != null || entry.text.isNotEmpty);
    // 입력 칸은 낱말을 묶지 않고 그리므로 재는 글도 그대로 둔다
    String shown(String text, String hint, bool field) => text.isEmpty
        ? hint
        : field
        ? text
        : _words(text);
    final titleText = shown(entry.title, titleHint, titleField != null);
    final bodyText = shown(entry.text, bodyHint, bodyField != null);
    final from = wordsFrom ?? entry;
    bool free(Rect r) => from.allPlaces.entries.every((p) {
      // 오린 그림은 상자의 모서리가 비어 있어 조금 줄여 보고, 네모 사진은 그대로 본다
      final (:key, :value) = (key: p.key, value: p.value);
      final trim = _isCut(from, key) ? 0.84 : 1.0;
      final box = Rect.fromLTRB(
        r.left / w,
        r.top / w,
        r.right / w,
        r.bottom / w,
      );
      return !value.covers(box, from.ratioOf(key), trim: trim);
    });

    /// 제목 → 글 순서로 [at]부터 놓는다
    ({Rect? title, Rect? body, double end}) stack(
      Offset at,
      double width,
      double titleSize,
      double bodySize,
    ) {
      var end = at.dy;
      Rect? title, body;
      if (hasTitle) {
        final hi = tall(titleText, titleOf(titleSize), width, snug);
        title = Rect.fromLTWH(at.dx, end, width, hi);
        end = title.bottom;
      }
      if (hasBody) {
        if (title != null) end += 8;
        final hi = tall(bodyText, bodyOf(bodySize), width, scaler);
        body = Rect.fromLTWH(at.dx, end, width, hi);
        end = body.bottom;
      }
      return (title: title, body: body, end: end);
    }

    // 조금 줄여서 줄 수가 줄면 그렇게 한다 (낱말 하나만 다음 줄로 넘어가지 않게)
    double titleSize(double width) =>
        tall(titleText, titleOf(less), width, snug) <
            tall(titleText, titleOf(large), width, snug) * 0.8
        ? less
        : large;

    final slot = layout.words == null
        ? Rect.fromLTRB(head.left, y + 12, head.right, head.bottom)
        : _scaled(layout.words!, w, h);
    var foot = h; // 쪽의 끝
    var (titleAt, bodyAt) = (large, 16.0);
    ({Rect? title, Rect? body, double end})? words;
    if (layout.big) {
      titleAt = titleSize(slot.width);
      bodyAt = 17;
      words = stack(slot.topLeft, slot.width, titleAt, bodyAt);
      if (words.end > h - 20) foot = words.end + 20;
    } else if (!layout.below) {
      titleAt = titleSize(slot.width);
      for (final size in _bodySizes) {
        final all = stack(slot.topLeft, slot.width, titleAt, size);
        final fits = all.end <= slot.bottom;
        if (fits && [all.title, all.body].nonNulls.every(free)) {
          (words, bodyAt) = (all, size);
          break;
        }
      }
    }
    if (words == null) {
      final wide = Rect.fromLTWH(w * 0.055, h + 16, w * 0.89, 0);
      titleAt = titleSize(wide.width);
      bodyAt = 16;
      words = stack(wide.topLeft, wide.width, titleAt, bodyAt);
      if (hasTitle || hasBody) foot = words.end + 12;
    }
    final titleBox = words.title, bodyBox = words.body;

    final places = entry.allPlaces;
    final order = places.keys.toList()
      ..sort((a, b) => places[a]!.z.compareTo(places[b]!.z));
    final names = {for (final c in entry.clothes) c.id: c};
    final date =
        '${otherYear ? '${entry.date.year}년 ' : ''}${dayLabel(entry.date)}';

    return SizedBox(
      width: w,
      height: foot,
      child: Stack(
        clipBehavior: mini ? Clip.hardEdge : Clip.none,
        children: [
          Positioned.fill(
            child: ExcludeSemantics(
              child: CustomPaint(painter: _PaperPainter(layout, paper)),
            ),
          ),
          // 날짜는 스티커 밑에 깔려도 좋다 — 사람이 숫자 앞에 선 것처럼 보인다
          Positioned(
            left: head.left,
            width: head.width,
            top: head.top,
            child: Align(
              alignment: Alignment.topLeft,
              child: Semantics(
                label: onDate == null ? date : '$date, 날짜 바꾸기',
                button: onDate != null,
                excludeSemantics: true,
                child: GestureDetector(
                  key: const Key('diary-date'),
                  behavior: HitTestBehavior.opaque,
                  onTap: onDate,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              mini ? '' : month, // 작은 쪽에서는 읽히지 않는다
                              maxLines: 1,
                              textScaler: snug,
                              style: lineStyle,
                            ),
                          ),
                          if (onDate != null)
                            Icon(Icons.expand_more, size: 18, color: paper.ink),
                        ],
                      ),
                      numeral,
                      if (!mini)
                        Transform.translate(
                          offset: Offset(0, -lift),
                          child: Text(
                            weekday,
                            maxLines: 1,
                            textScaler: snug,
                            style: lineStyle,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          for (final key in order)
            _at(
              places[key]!,
              entry.ratioOf(key),
              w,
              _sticker(context, key, names[key], paper),
              outline: key == selected ? paper.ink : null,
            ),
          if (!mini)
            for (final (n, tag) in tags.indexed)
              Positioned(
                left: tagBox.left - 2,
                width: tagBox.width + 2,
                top: tagBox.top + n * (tagH + 5),
                child: IgnorePointer(
                  child: MediaQuery.withClampedTextScaling(
                    maxScaleFactor: 1.3,
                    child: Align(alignment: Alignment.topLeft, child: tag),
                  ),
                ),
              ),
          if (titleBox != null)
            Positioned(
              key: const ValueKey('title'), // 자리가 바뀌어도 입력을 이어 간다
              left: titleBox.left,
              top: titleBox.top,
              width: titleBox.width,
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 1.3,
                child:
                    titleField?.call(titleOf(titleAt)) ??
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: Text(
                        titleText,
                        semanticsLabel: entry.title,
                        style: titleOf(titleAt),
                      ),
                    ),
              ),
            ),
          if (bodyBox != null)
            Positioned(
              key: const ValueKey('body'),
              left: bodyBox.left,
              top: bodyBox.top,
              width: bodyBox.width,
              child:
                  bodyField?.call(bodyOf(bodyAt)) ??
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Text(
                      bodyText,
                      semanticsLabel: entry.text,
                      style: bodyOf(bodyAt),
                    ),
                  ),
            ),
        ],
      ),
    );
  }

  static Rect _scaled(Rect r, double w, double h) =>
      Rect.fromLTRB(r.left * w, r.top * h, r.right * w, r.bottom * h);

  /// 낱말 가운데서 줄이 바뀌지 않게 한다 (줄바꿈은 그대로)
  static String _words(String text) =>
      text.split('\n').map(keepWords).join('\n');

  /// 모양대로 오린 그림인지 (아니면 네모난 사진)
  static bool _isCut(DiaryEntry e, String key) {
    if (key == figureKey) return e.photo.isEmpty || isSticker(e.photo);
    final image = e.clothes.firstWhere((c) => c.id == key).image;
    return image.isEmpty || image.startsWith(assetMark) || isSticker(image);
  }

  Widget _at(
    DiaryPlace p,
    double ratio,
    double w,
    Widget child, {
    Color? outline,
  }) {
    final (sw, sh) = p.sizeOf(ratio);
    return Positioned(
      left: (p.x - sw / 2) * w,
      top: p.y * w * diaryRatio - sh * w / 2,
      width: sw * w,
      height: sh * w,
      child: Tilted(
        p.rotation,
        child: outline == null
            ? child
            : DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  border: Border.all(color: outline, width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: child,
              ),
      ),
    );
  }

  Widget _sticker(
    BuildContext context,
    String key,
    DiaryCloth? cloth,
    DiaryPaper paper,
  ) {
    final figure = cloth == null;
    if (figure && entry.photo.isEmpty) {
      final slot = PhotoSlot(paper);
      const label = '사진 자리. $photoSlotLabel';
      return stickerSemantics?.call(key, label, slot) ??
          Semantics(label: label, excludeSemantics: true, child: slot);
    }
    Widget child = figure
        ? DiaryPhoto(entry.photo)
        : ItemPicture(clothItem(cloth, closet), radius: 10);
    if (figure && busy) child = Opacity(opacity: 0.55, child: child);
    if (figure && pop && !reduceMotion(context)) {
      // 왜 움직이나: 오려 낸 내가 방금 이 자리에 붙었다는 것을 보여 준다.
      child = TweenAnimationBuilder<double>(
        key: ValueKey(entry.photo.hashCode),
        tween: Tween(begin: 0.86, end: 1),
        duration: const Duration(milliseconds: 420),
        curve: Curves.easeOutBack,
        builder: (_, v, child) => Transform.scale(scale: v, child: child),
        child: child,
      );
    }
    final label = figure ? '내 전신 사진' : '${cloth.category} ${cloth.name}';
    return stickerSemantics?.call(key, label, child) ??
        Semantics(
          image: true,
          label: label,
          excludeSemantics: true,
          child: child,
        );
  }
}

/// 넓은 창에서는 쪽을 종이 한 장으로 보이게 가장자리를 준다. 폰에서는 화면 전체가 종이다
class DiarySheet extends StatelessWidget {
  const DiarySheet(this.paper, {super.key, required this.child});

  final DiaryPaper paper;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < 520) return child;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: paper.color,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(
              color: Color(0x2422252C),
              blurRadius: 20,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(borderRadius: BorderRadius.circular(8), child: child),
      ),
    );
  }
}

/// 내 사진 — 오린 것은 그대로, 오리지 못한 것은 흰 테두리 사진으로
class DiaryPhoto extends StatelessWidget {
  const DiaryPhoto(this.photo, {super.key});

  final String photo;

  @override
  Widget build(BuildContext context) {
    final item = Item(id: '', name: '전신', category: '', image: photo);
    const broken = ColoredBox(
      color: Color(0xFFE6E8EC),
      child: Center(
        child: Icon(Icons.broken_image_outlined, color: Color(0xFF565B66)),
      ),
    );
    if (isSticker(photo)) {
      return ItemPhoto(item, fit: BoxFit.contain, fallback: broken);
    }
    return LayoutBuilder(
      builder: (context, box) => Container(
        padding: EdgeInsets.all((box.maxWidth * 0.035).clamp(2, 10)),
        decoration: const BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Color(0x2622252C),
              blurRadius: 8,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: SizedBox.expand(child: ItemPhoto(item, fallback: broken)),
      ),
    );
  }
}

/// 달력 칸 · 오늘 탭에 붙이는 작은 그림 — 내 사진, 없으면 그날의 대표 옷
class DiaryFigure extends StatelessWidget {
  const DiaryFigure(this.entry, {super.key, required this.size});

  final DiaryEntry entry;
  final double size; // 높이

  @override
  Widget build(BuildContext context) {
    final lead = entry.clothes.firstOrNull;
    final ratio = entry.photo.isEmpty ? 1.0 : entry.photoRatio.clamp(0.2, 1.4);
    return Semantics(
      image: true,
      label: '${dayLabel(entry.date)} 일기',
      excludeSemantics: true,
      child: SizedBox(
        height: size,
        width: size * ratio,
        child: entry.photo.isNotEmpty
            ? DiaryPhoto(entry.photo)
            : lead != null
            ? ItemPicture(lead.item, radius: size * 0.16)
            : Icon(Icons.notes, size: size * 0.5, color: inkColor),
      ),
    );
  }
}

/// 종이의 점과 납작한 색종이
class _PaperPainter extends CustomPainter {
  const _PaperPainter(this.layout, this.paper);

  final DiaryLayout layout;
  final DiaryPaper paper;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = w * diaryRatio;
    // 점: 불릿 저널처럼 아주 옅게
    final dot = Paint()..color = paper.ink.withValues(alpha: 0.09);
    final gap = w / 22;
    for (var y = gap / 2; y < size.height; y += gap) {
      for (var x = gap / 2; x < w; x += gap) {
        canvas.drawCircle(Offset(x, y), w * 0.0023, dot);
      }
    }
    for (final p in layout.pieces) {
      final box = Rect.fromLTRB(
        p.box.left * w,
        p.box.top * h,
        p.box.right * w,
        p.box.bottom * h,
      );
      final fill = Paint()..color = p.pale ? paper.pale : paper.piece;
      canvas
        ..save()
        ..clipRect(Rect.fromLTWH(0, 0, w, size.height));
      p.round
          ? canvas.drawCircle(box.center, box.width / 2, fill)
          : canvas.drawRect(box, fill);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PaperPainter old) =>
      old.layout.pieces != layout.pieces || old.paper != paper;
}

const photoSlotLabel = '여기에 오늘의 나';

/// 아직 사진이 없는 자리 — 오려 붙일 사람의 점선
class PhotoSlot extends StatelessWidget {
  const PhotoSlot(this.paper, {super.key});

  final DiaryPaper paper;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _SlotPainter(paper),
    child: Align(
      alignment: const Alignment(0, -0.12),
      child: MediaQuery.withNoTextScaling(
        child: const FittedBox(
          fit: BoxFit.scaleDown,
          child: StickerTag(photoSlotLabel, tilt: -3),
        ),
      ),
    ),
  );
}

class _SlotPainter extends CustomPainter {
  const _SlotPainter(this.paper);

  final DiaryPaper paper;

  /// 100 × 238 도안: 한 손은 코트 주머니에, 한 손엔 가방을 들고 한쪽 다리에 힘을 뺀 사람
  static final _shape = () {
    final coat = Path()
      ..moveTo(44, 40)
      ..cubicTo(38, 44, 31, 44, 28, 50)
      ..cubicTo(29, 80, 28, 110, 25, 141)
      ..cubicTo(40, 145, 60, 145, 75, 141)
      ..cubicTo(72, 110, 71, 80, 72, 50)
      ..cubicTo(69, 44, 62, 44, 56, 40)
      ..close();
    final parts = [
      Path()..addOval(const Rect.fromLTRB(38.5, 4, 61.5, 35)),
      _limb(const Offset(50, 32), 6.5, const Offset(50, 42), 8.5),
      _limb(const Offset(34, 54), 7.5, const Offset(25, 88), 6.4),
      _limb(const Offset(25, 88), 6.4, const Offset(21, 118), 5),
      Path()..addOval(const Rect.fromLTRB(16.5, 116, 25.5, 128)),
      _limb(const Offset(66, 54), 7.5, const Offset(81, 86), 6.4),
      _limb(const Offset(81, 86), 6.4, const Offset(69, 109), 5.4),
      Path()..addPolygon(const [
        Offset(64, 56),
        Offset(78, 84),
        Offset(68, 108),
      ], true), // 팔과 몸 사이의 작은 틈을 메운다
      _limb(const Offset(42.5, 138), 9.5, const Offset(41.5, 184), 7.6),
      _limb(const Offset(41.5, 184), 7.6, const Offset(41, 219), 6.4),
      _limb(const Offset(58, 138), 9.5, const Offset(62, 184), 7.6),
      _limb(const Offset(62, 184), 7.6, const Offset(66, 217), 6.4),
      _limb(const Offset(41, 224), 5.6, const Offset(38, 229), 5.2),
      _limb(const Offset(67, 222), 5.6, const Offset(75, 228), 4.6),
      Path()..addRRect(
        RRect.fromLTRBR(2, 139, 29, 171, const Radius.circular(3.5)),
      ),
    ];
    return parts.fold(coat, (a, b) => Path.combine(PathOperation.union, a, b));
  }();

  /// 안쪽 선 — 깃 · 여밈 · 주머니 · 가방끈
  static final _folds = Path()
    ..moveTo(43, 42)
    ..lineTo(50, 68)
    ..lineTo(57, 42)
    ..moveTo(50, 68)
    ..lineTo(50, 143)
    ..moveTo(62, 103)
    ..lineTo(71, 116)
    ..moveTo(34, 62)
    ..lineTo(32, 100)
    ..moveTo(66, 62)
    ..lineTo(68, 88)
    ..moveTo(8, 139)
    ..quadraticBezierTo(11, 125, 20, 124)
    ..moveTo(23, 139)
    ..quadraticBezierTo(23, 130, 20, 124);

  /// 두 끝의 굵기가 다른 팔다리 한 마디
  static Path _limb(Offset a, double ra, Offset b, double rb) {
    final d = (b - a) / (b - a).distance, n = Offset(-d.dy, d.dx);
    Path dot(Offset o, double r) =>
        Path()..addOval(Rect.fromCircle(center: o, radius: r));
    final sides = Path()
      ..addPolygon([a + n * ra, b + n * rb, b - n * rb, a - n * ra], true);
    return [
      dot(a, ra),
      dot(b, rb),
    ].fold(sides, (p, q) => Path.combine(PathOperation.union, p, q));
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width / 100, size.height / 238);
    canvas
      ..translate((size.width - 100 * s) / 2, (size.height - 238 * s) / 2)
      ..scale(s)
      ..drawPath(
        _shape,
        Paint()
          ..color = paper.pale.withValues(alpha: paper.isDark ? 0.9 : 0.72),
      );
    final line = Paint()
      ..color = paper.ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 1.7 / s;
    canvas.drawPath(
      _folds,
      Paint()
        ..color = paper.ink.withValues(alpha: 0.26)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = 1.3 / s,
    );
    for (final m in _shape.computeMetrics()) {
      // 이음매가 어긋나지 않게 둘레를 딱 나누어 떨어지는 점선으로
      final count = (m.length * s / 11).round();
      final step = m.length / count;
      for (var i = 0; i < count; i++) {
        canvas.drawPath(m.extractPath(i * step, (i + 0.55) * step), line);
      }
    }
  }

  @override
  bool shouldRepaint(_SlotPainter old) => old.paper != paper;
}
