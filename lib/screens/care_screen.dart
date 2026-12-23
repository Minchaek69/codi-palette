// 세탁법 — 옷을 주면 그 옷의 빨래 방법, 주지 않으면(메뉴) 라벨 기호 · 내 옷 · 얼룩 안내.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../logic/care.dart';
import '../models/item.dart';
import '../widgets/app_style.dart';
import '../widgets/care_card.dart';
import '../widgets/care_icon.dart';
import '../widgets/collage.dart';
import '../widgets/garment.dart';
import '../widgets/motion.dart';
import '../widgets/paper_bits.dart';
import '../widgets/state_views.dart';
import 'item_form_screen.dart';

class CareScreen extends StatelessWidget {
  const CareScreen({super.key, this.item});

  final Item? item;

  @override
  Widget build(BuildContext context) => switch (item) {
    final item? => _ItemCare(item),
    null => const _CareGuide(),
  };
}

/// 본문 글 — 낱말 가운데에서 줄이 끊기지 않는다
class _Body extends StatelessWidget {
  const _Body(this.text, {this.color, this.bold = false});

  final String text;
  final Color? color;
  final bool bold;

  @override
  Widget build(BuildContext context) => NameText(
    text,
    maxLines: 8,
    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
      fontSize: 15,
      height: 1.45,
      color: color ?? inkColor,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
    ),
  );
}

/// 흰 종이 한 장
class _Sheet extends StatelessWidget {
  const _Sheet({required this.child, this.color = Colors.white});

  final Widget child;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(20),
    ),
    child: child,
  );
}

// ── 옷 한 벌의 세탁법 ──

class _ItemCare extends StatelessWidget {
  const _ItemCare(this.item);

  final Item item;

  @override
  Widget build(BuildContext context) {
    final guide = careOf(item);
    final kind = guide.kind;
    final ThemeData(textTheme: text, colorScheme: scheme) = Theme.of(context);
    final side = sideOf(context);
    final rows = [
      (kind.washable ? '빨기' : '손질', kind.wash),
      if (kind.water.isNotEmpty) ('물', kind.water),
      ('말리기', kind.dry),
      ('보관', kind.store),
      ('주기', kind.often),
      if (guide.colorTip.isNotEmpty) ('색', guide.colorTip),
    ];
    return Scaffold(
      backgroundColor: tintPaper(item.swatch),
      appBar: AppBar(),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 0, side, bottomOf(context)),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BigTitle(kind.title.replaceFirst(' ', '\n')),
                    const SizedBox(height: 10),
                    NameText(item.name, maxLines: 3, style: text.titleSmall),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              SizedBox.square(
                dimension: math.min(
                  148,
                  MediaQuery.sizeOf(context).width * 0.36,
                ),
                child: Tilted(5, child: ItemPicture(item)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _Sheet(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NameText(kind.key, maxLines: 5, style: text.titleMedium),
                const SizedBox(height: 20),
                CareSigns(kind.signs, size: 42),
                const SizedBox(height: 16),
                // 기호가 진짜 라벨처럼 보이므로, 짐작이라는 말을 바로 밑에 둔다
                _Body(guide.note, color: scheme.onSurfaceVariant),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _Sheet(
            child: Column(
              children: [
                for (final (n, (label, body)) in rows.indexed) ...[
                  if (n > 0) const SizedBox(height: 14),
                  _Fact(label, body),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          _Sheet(
            color: inkColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '이건 하지 마세요',
                  style: text.titleMedium?.copyWith(color: Colors.white),
                ),
                for (final d in kind.donts) ...[
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 첫 줄 높이의 가운데에 × 를 둔다 (큰 글씨에서도)
                      SizedBox(
                        height:
                            MediaQuery.textScalerOf(context).scale(15) * 1.45,
                        // 그림 둘레의 빈칸만큼 당겨 제목과 왼쪽 끝을 맞춘다
                        child: Transform.translate(
                          offset: const Offset(-4, 0),
                          child: const Icon(
                            Icons.close,
                            size: 18,
                            color: Colors.white,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(child: _Body(d, color: Colors.white)),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: inkColor,
            ),
            // 왜 움직이나: 새 화면이 위에 열렸음을 알린다. 움직임 줄이기면 바로 바뀐다
            onPressed: () => Navigator.of(
              context,
            ).push(motionRoute<void>(context, const CareScreen())),
            child: const Text('라벨 기호 읽기'),
          ),
        ],
      ),
    );
  }
}

/// 왼쪽 이름, 오른쪽 설명 — 이름 칸의 폭이 같아 설명이 한 줄로 선다
class _Fact extends StatelessWidget {
  const _Fact(this.label, this.body);

  final String label;
  final String body;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.textScalerOf(context).scale(15) / 15 * 58;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: width, child: _Body(label, bold: true)),
        Expanded(child: _Body(body)),
      ],
    );
  }
}

// ── 메뉴에서 여는 세탁법 안내 ──

enum _Part {
  label('라벨 기호'),
  mine('내 옷'),
  stain('얼룩');

  const _Part(this.name);
  final String name;
}

/// StatefulWidget: 어느 쪽을 보는지, 어느 기호 · 얼룩을 눌렀는지는 이 화면만 쓴다.
class _CareGuide extends StatefulWidget {
  const _CareGuide();

  @override
  State<_CareGuide> createState() => _CareGuideState();
}

class _CareGuideState extends State<_CareGuide> {
  _Part _part = _Part.label;
  CareSign _sign = CareSign.wash30Wool;
  Stain _stain = stains.first;

  @override
  Widget build(BuildContext context) {
    final side = sideOf(context);
    return Scaffold(
      backgroundColor: Paper.mist,
      appBar: AppBar(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: side),
            child: const BigTitle('세탁법'),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: side),
            child: Row(
              spacing: 8,
              children: [
                for (final p in _Part.values)
                  ChoiceChip(
                    label: Text(p.name),
                    selected: _part == p,
                    onSelected: (_) => setState(() => _part = p),
                  ),
              ],
            ),
          ),
          Expanded(
            child: switch (_part) {
              _Part.label => _Labels(
                _sign,
                onPick: (s) => setState(() => _sign = s),
              ),
              _Part.mine => ItemsLoader(builder: (items) => _Mine(items)),
              _Part.stain => _Stains(
                _stain,
                onPick: (s) => setState(() => _stain = s),
              ),
            },
          ),
        ],
      ),
    );
  }
}

/// 라벨 기호 — 누르면 아래 먹색 종이에 뜻이 나온다
class _Labels extends StatelessWidget {
  const _Labels(this.picked, {required this.onPick});

  final CareSign picked;
  final ValueChanged<CareSign> onPick;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final side = sideOf(context);
    final columns = MediaQuery.sizeOf(context).width > 600 ? 7 : 4;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: EdgeInsets.fromLTRB(side, 12, side, 24),
            children: [
              const _Body('라벨에서 본 기호를 눌러 보세요.'),
              const SizedBox(height: 18),
              for (final MapEntry(:key, :value) in careSignGroups.entries) ...[
                Semantics(
                  header: true,
                  child: Text(key, style: text.titleMedium),
                ),
                const SizedBox(height: 10),
                GridView.count(
                  crossAxisCount: columns,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  padding: EdgeInsets.zero,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (final s in value)
                      _SignButton(
                        s,
                        selected: s == picked,
                        onTap: () => onPick(s),
                      ),
                  ],
                ),
                const SizedBox(height: 22),
              ],
              const _Body(
                '한국 라벨에는 ‘약 30℃’, ‘드라이’처럼 글자도 적혀 있어요. '
                '짜는 방법을 알려 주는 기호가 더 있기도 해요.',
              ),
            ],
          ),
        ),
        // 고른 기호의 뜻 — 목록을 내려도 늘 보인다
        Container(
          width: double.infinity,
          color: inkColor,
          padding: EdgeInsets.fromLTRB(
            side,
            16,
            side,
            MediaQuery.paddingOf(context).bottom + 16,
          ),
          child: Semantics(
            liveRegion: true,
            child: Row(
              children: [
                Transform.translate(
                  offset: const Offset(-4, 0), // 제목과 왼쪽 끝을 맞춘다
                  child: CareIcon(
                    picked,
                    size: 48,
                    color: Colors.white,
                    quiet: true,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        picked.label,
                        style: text.titleMedium?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 2),
                      _Body(picked.meaning, color: Colors.white),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _SignButton extends StatelessWidget {
  const _SignButton(this.sign, {required this.selected, required this.onTap});

  final CareSign sign;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: sign.label,
    excludeSemantics: true,
    onTap: onTap,
    child: Material(
      color: selected ? inkColor : Colors.white,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: LayoutBuilder(
          builder: (context, box) => Center(
            child: CareIcon(
              sign,
              size: box.maxWidth * 0.62,
              color: selected ? Colors.white : inkColor,
              quiet: true,
            ),
          ),
        ),
      ),
    ),
  );
}

/// 내 옷을 천 갈래로 모아, 갈래마다 한 벌씩 붙인다
class _Mine extends StatelessWidget {
  const _Mine(this.items);

  final List<Item> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      final text = Theme.of(context).textTheme;
      return ListView(
        padding: EdgeInsets.fromLTRB(
          sideOf(context),
          24,
          sideOf(context),
          bottomOf(context),
        ),
        children: [
          Text('아직 빨 옷이 없어요', style: text.titleLarge),
          const SizedBox(height: 6),
          const _Body('이름에 니트, 데님처럼 천을 적으면 세탁법을 짐작해 드려요.'),
          const SizedBox(height: 20),
          FilledButton.icon(
            // 왜 움직이나: 새 화면이 위에 열렸음을 알린다. 움직임 줄이기면 바로 바뀐다
            onPressed: () => Navigator.of(
              context,
            ).push(motionRoute<void>(context, const ItemFormScreen())),
            icon: const Icon(Icons.add),
            label: const Text('옷 추가'),
          ),
        ],
      );
    }
    final byKind = <CareKind, List<Item>>{};
    for (final i in items) {
      byKind.putIfAbsent(careOf(i).kind, () => []).add(i);
    }
    final kinds = [
      for (final k in CareKind.values)
        if (byKind[k] case final list?) (k, list),
    ];
    final side = sideOf(context);
    final wide = MediaQuery.sizeOf(context).width > 600;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(side, 12, side, bottomOf(context)),
      child: LayoutBuilder(
        builder: (context, box) {
          final columns = wide ? 3 : 2;
          final width = (box.maxWidth - 12 * (columns - 1)) / columns;
          return Wrap(
            spacing: 12,
            runSpacing: 24,
            children: [
              for (final (n, (kind, list)) in kinds.indexed)
                SizedBox(
                  width: width,
                  child: _KindSticker(
                    kind,
                    list,
                    tilt: const [-4.0, 3.0, 4.0, -3.0][n % 4],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _KindSticker extends StatelessWidget {
  const _KindSticker(this.kind, this.items, {required this.tilt});

  final CareKind kind;
  final List<Item> items;
  final double tilt;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      label: '${kind.label} ${items.length}개, 세탁법 보기',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        // 왜 움직이나: 고른 옷의 화면이 위에 열렸음을 알린다. 움직임 줄이기면 바로 바뀐다
        onTap: () => Navigator.of(
          context,
        ).push(motionRoute<void>(context, CareScreen(item: items.first))),
        child: Column(
          children: [
            AspectRatio(
              aspectRatio: 1.1,
              child: Tilted(tilt, child: ItemPicture(items.first)),
            ),
            const SizedBox(height: 10),
            NameText(
              kind.label,
              textAlign: TextAlign.center,
              style: text.titleMedium,
            ),
          ],
        ),
      ),
    );
  }
}

/// 얼룩 응급처치 — 얼룩을 누르면 세 단계가 나온다
class _Stains extends StatelessWidget {
  const _Stains(this.picked, {required this.onPick});

  final Stain picked;
  final ValueChanged<Stain> onPick;

  @override
  Widget build(BuildContext context) {
    final ThemeData(textTheme: text, colorScheme: scheme) = Theme.of(context);
    final side = sideOf(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(side, 12, side, bottomOf(context)),
      children: [
        Wrap(
          spacing: 8,
          children: [
            for (final s in stains)
              _StainButton(s, selected: s == picked, onTap: () => onPick(s)),
          ],
        ),
        const SizedBox(height: 14),
        _Sheet(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(picked.name, style: text.titleLarge),
              const SizedBox(height: 4),
              _Body(stainScope, color: scheme.onSurfaceVariant),
              for (final (n, step) in picked.steps.indexed) ...[
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: MediaQuery.textScalerOf(context).scale(26),
                      child: _Body('${n + 1}', bold: true),
                    ),
                    Expanded(child: _Body(step)),
                  ],
                ),
              ],
              const SizedBox(height: 16),
              _Body(picked.avoid, bold: true),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const _Sheet(
          color: inkColor,
          child: _Body(bleachWarning, color: Colors.white, bold: true),
        ),
        const SizedBox(height: 16),
        const _Body(stainRule),
      ],
    );
  }
}

class _StainButton extends StatelessWidget {
  const _StainButton(this.stain, {required this.selected, required this.onTap});

  final Stain stain;
  final bool selected;
  final VoidCallback onTap;

  // 눈으로 고르게 얼룩의 색을 점으로 보여 준다
  static const _colors = {
    '커피': Color(0xFF7A5641),
    '김치 국물': Color(0xFFC4553A),
    '파운데이션': Color(0xFFDDB899),
    '볼펜': Color(0xFF38508C),
    '땀': Color(0xFFE3D9A2),
  };

  @override
  Widget build(BuildContext context) => ChoiceChip(
    avatar: DecoratedBox(
      decoration: BoxDecoration(
        color: _colors[stain.name] ?? inkColor,
        shape: BoxShape.circle,
      ),
      child: const SizedBox.square(dimension: 16),
    ),
    label: Text(stain.name),
    selected: selected,
    onSelected: (_) => onTap(),
  );
}
