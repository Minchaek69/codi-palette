// 코디 한 벌 — 종이 위에 크게 붙인 옷 스티커와, 그 아래 옷 이름 · 챙길 것 · 고른 이유.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../data/catalog.dart';
import '../logic/outfit.dart';
import '../models/item.dart';
import 'collage.dart';
import 'garment.dart';
import 'motion.dart';

/// 그날 옷차림을 대표하는 한 벌 — 겉옷, 없으면 원피스 · 상의
Item? leadItem(List<Item> items) {
  for (final c in const ['아우터', '원피스', '상의']) {
    for (final i in items) {
      if (i.category == c) return i;
    }
  }
  return items.firstOrNull;
}

/// 옷 스티커 한 벌과 거기 붙인 이름표. 크기는 부모가 정한 상자에 맞춘다.
class OutfitCard extends StatelessWidget {
  const OutfitCard({
    super.key,
    required this.outfit,
    this.tag = '',
    this.chosen = false,
    this.reserved = const [],
    this.fresh = const [],
    this.onTap,
  });

  final Outfit outfit;
  final String tag; // 옷에 붙이는 이름표 (예: 14:00 기말 발표)
  final bool chosen; // 고정한 코디인지
  final List<Item> reserved; // 이날 입기로 해 둔 옷 — 그 스티커에 이름표를 붙인다
  final ValueChanged<Item>? onTap; // 옷을 눌렀을 때 (없으면 상세를 연다)
  final List<Item> fresh; // 아직 없는 옷 — '새 옷' 이름표를 붙인다

  /// 이름표를 붙일 자리 (콜라주에서 그 종류의 옷이 놓인 곳. 0~1)
  static FractionalOffset _tagSpot(String category, bool hasOuter) =>
      switch (category) {
        '아우터' => const FractionalOffset(0, 0.46),
        '상의' =>
          hasOuter
              ? const FractionalOffset(1, 0.27)
              : const FractionalOffset(0, 0.4),
        '원피스' => const FractionalOffset(0.9, 0.6),
        '하의' => const FractionalOffset(1, 0.78),
        '신발' => const FractionalOffset(0, 0.93),
        _ => const FractionalOffset(0.5, 0.72),
      };

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Center(
      child: SizedBox(
        // 낮고 넓은 상자에서도 옷이 흩어지지 않고 한 벌로 모이게
        width: math.min(box.maxWidth, box.maxHeight * 1.3),
        height: box.maxHeight,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(child: _collage(context)),
            if (tag.isNotEmpty)
              Positioned(
                left: 0,
                right: 40,
                top: 0,
                child: IgnorePointer(
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: StickerTag(tag, tilt: -4),
                  ),
                ),
              ),
            for (final i in [...reserved, ...fresh])
              Positioned.fill(
                child: IgnorePointer(
                  child: Align(
                    alignment: _tagSpot(
                      i.category,
                      outfit.items.any((o) => o.category == '아우터'),
                    ),
                    child: StickerTag(
                      fresh.contains(i) ? '새 옷' : '이날 입기로 한 옷',
                      light: true,
                    ),
                  ),
                ),
              ),
            if (chosen)
              const Positioned(
                right: 0,
                bottom: 4,
                child: IgnorePointer(
                  child: StickerTag(
                    '고정했어요',
                    icon: Icons.lock_outline,
                    tilt: 4,
                    light: true,
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _collage(BuildContext context) {
    final collage = OutfitCollage(
      outfit.items,
      onTap: onTap,
      key: ValueKey([for (final i in outfit.items) i.id].join('+')),
    );
    if (reduceMotion(context)) return collage;
    return AnimatedSwitcher(
      // 왜 움직이나: '다른 추천'을 누르면 새 옷이 톡 붙어, 정말 바뀌었다는 것을 알아차리게 한다.
      duration: const Duration(milliseconds: 260),
      // 앞의 옷은 바로 떼어 두 벌이 겹쳐 보이지 않게
      switchOutCurve: const Threshold(1),
      layoutBuilder: (child, old) =>
          Stack(fit: StackFit.expand, children: [...old, ?child]),
      transitionBuilder: (child, a) => FadeTransition(
        opacity: a,
        child: ScaleTransition(
          scale: Tween(
            begin: 0.93,
            end: 1.0,
          ).animate(CurvedAnimation(parent: a, curve: Curves.easeOutBack)),
          child: child,
        ),
      ),
      child: collage,
    );
  }
}

/// 옷 아래 글 — 몇 번째 추천인지 · 옷 이름 · 챙길 것 · 없는 종류 · 고른 이유
class OutfitNotes extends StatelessWidget {
  const OutfitNotes(
    this.outfit, {
    super.key,
    required this.caption,
    this.advice,
    this.onFindMissing,
  });

  final Outfit outfit;
  final String caption; // 맨 위 작은 한 줄 (예: 추천 코디 1 / 5)
  final String? advice; // 기온에 맞는 옷차림 한 문장
  final VoidCallback? onFindMissing; // 빠진 옷 찾기 (없으면 버튼을 숨긴다)

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final o = outfit;
    final why = [?advice, ...o.reasons];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          caption,
          style: text.labelMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        // 이름 가운데서 줄이 바뀌지 않게 한 벌씩 따로 적는다
        Wrap(
          spacing: 6,
          children: [
            for (final (n, i) in o.items.indexed)
              Text(
                n == o.items.length - 1 ? i.name : '${i.name},',
                style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
              ),
          ],
        ),
        const SizedBox(height: 6),
        for (final c in o.cautions) _Caution(c),
        if (o.missing.isNotEmpty)
          _Missing(o.missing, near: o.items, onFind: onFindMissing),
        if (why.isNotEmpty) _Why(why),
      ],
    );
  }
}

/// 챙길 것 — 접지 않고 늘 보여 준다
class _Caution extends StatelessWidget {
  const _Caution(this.message);

  final String message;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 2),
          child: Icon(Icons.error_outline, size: 17),
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    ),
  );
}

/// 옷장에 없는 종류 — 도감의 실제 옷 사진으로 '이런 것이 있으면' 하고 보여 준다. 내 옷이 아니라고 적는다.
class _Missing extends StatelessWidget {
  const _Missing(this.kinds, {required this.near, this.onFind});

  final List<String> kinds;
  final List<Item> near; // 함께 입을 옷 — 분위기와 두께를 여기에 맞춘다
  final VoidCallback? onFind;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final base = near.first;
    final examples = [
      for (final k in kinds)
        ?catalogMatch(
          base.copyWith(name: k, category: k, hex: '#5A5D63', warmth: 2),
        ),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          if (examples.isNotEmpty) ...[
            ExcludeSemantics(
              child: SizedBox(
                width: 104,
                height: 104,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Tilted(-6, child: ItemPicture(examples.first)),
                    ),
                    const Positioned(
                      left: 0,
                      bottom: 0,
                      child: StickerTag('아직 없어요', tilt: 5, light: true),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 14),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('지금 없는 종류: ${kinds.join(', ')}', style: text.titleSmall),
                if (onFind != null)
                  TextButton.icon(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: onFind,
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(Icons.arrow_forward, size: 17),
                    label: const Text('쇼핑에서 살펴보기'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// StatefulWidget: 이유를 펼쳤는지는 여기서만 쓰는 값이다.
class _Why extends StatefulWidget {
  const _Why(this.lines);

  final List<String> lines;

  @override
  State<_Why> createState() => _WhyState();
}

class _WhyState extends State<_Why> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final soft = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          button: true,
          expanded: _open,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _open = !_open),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  Text('왜 이 옷이냐면', style: theme.textTheme.titleSmall),
                  Icon(_open ? Icons.expand_less : Icons.expand_more, size: 20),
                ],
              ),
            ),
          ),
        ),
        if (_open)
          for (final l in widget.lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Text(l, style: soft),
            ),
      ],
    );
  }
}
