// 색 매칭 — 내 옷 하나를 누르면 그 색과 가까운 옷 N벌, 또는 어울리는 색의 옷을 찾아 준다.
// 외부 패키지 없이 순수 Dart 계산(lib/logic/color_kin.dart · color_match.dart). 같은 ItemViewModel의 목록을 쓴다.
import 'package:flutter/material.dart';

import '../logic/color_kin.dart';
import '../models/item.dart';
import '../widgets/app_style.dart';
import '../widgets/color_match.dart';
import '../widgets/collage.dart';
import '../widgets/garment.dart';
import '../widgets/motion.dart';
import '../widgets/outfit_blocks.dart' show MouseDrag;
import '../widgets/paper_bits.dart';
import '../widgets/state_views.dart';
import 'item_detail_screen.dart';

/// StatefulWidget: 고른 옷 · 직접 맞춘 색 · 개수(N)가 이 화면 안에서 바뀐다.
class MatchScreen extends StatefulWidget {
  const MatchScreen({super.key});

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> {
  String? _pickedId; // 목표로 고른 내 옷 (아직 안 골랐으면 색이 가장 또렷한 옷)
  Color? _custom; // R · G · B로 직접 맞춘 색
  static const _loose = 0.2; // 이보다 먼 색은 가깝다고 하지 않는다
  int _topN = 5;
  int _mode = 0; // 0 = 비슷한 색, 1 = 어울리는 색(배색)
  bool _tuning = false; // '직접 맞추기'를 폈는지

  void _open(Item c) => Navigator.of(
    context,
  ).push(motionRoute(context, ItemDetailScreen(card: c)));

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Paper.lilac,
    appBar: AppBar(title: const Text('색 매칭 · 코디')),
    body: ItemsLoader(builder: (items) => _body(context, items)),
  );

  Widget _body(BuildContext context, List<Item> items) {
    final side = EdgeInsets.symmetric(horizontal: sideOf(context));
    final text = Theme.of(context).textTheme;
    // 색이 또렷한 옷부터 늘어놓고, 처음에는 그 첫 벌로 찾는다
    final closet = [
      ...items,
    ]..sort((a, b) => colorfulness(b.swatch).compareTo(colorfulness(a.swatch)));
    final picked = _custom != null
        ? null
        : closet.where((i) => i.id == _pickedId).firstOrNull ??
              closet.firstOrNull;
    final target = _custom ?? picked?.swatch ?? const Color(0xFFA5AF9B);

    return SingleChildScrollView(
      padding: EdgeInsets.only(bottom: bottomOf(context)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: side,
            child: Wrap(
              spacing: 6,
              children: [
                for (final (i, label) in const [(0, '비슷한 색'), (1, '어울리는 색')])
                  ChoiceChip(
                    label: Text(label),
                    selected: _mode == i,
                    onSelected: (_) => setState(() => _mode = i),
                  ),
              ],
            ),
          ),
          if (closet.isNotEmpty) ...[
            const SizedBox(height: 10),
            Padding(
              padding: side + const EdgeInsets.only(left: 4),
              child: Text('내 옷을 기준으로', style: text.titleMedium),
            ),
            _ItemStrip(
              closet,
              selected: picked?.id,
              onPick: (i) => setState(() {
                _custom = null;
                _pickedId = i.id;
              }),
            ),
          ],
          const SizedBox(height: 10),
          // 목표 색을 화면 끝까지 칠하고, 찾은 옷을 그 색 위에 바로 붙여 견준다
          _targetBlock(context, closet, target, picked),
          if (_mode == 1 && closet.isNotEmpty)
            for (final h in _harmonies(target, closet, picked))
              _HarmonyBand(h, onOpen: _open),
          const SizedBox(height: 12),
          Padding(
            padding: side,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FoldButton(
                  '직접 맞추기',
                  open: _tuning,
                  onTap: () => setState(() => _tuning = !_tuning),
                ),
                if (_tuning) _sliders(target),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 색상환의 보색 · 유사색마다 색이 가장 가까운 내 옷. 한 벌은 한 번만 쓴다
  static List<_Harmony> _harmonies(
    Color target,
    List<Item> closet,
    Item? picked,
  ) {
    final used = {?picked?.id};
    final found = <_Harmony>[];
    for (final h in coordinatedColors(target, const [])) {
      final best = closestColors(
        h.target,
        closet,
        topN: 1,
        except: used,
      ).firstOrNull;
      if (best != null) used.add(best.item.id);
      found.add((role: h.role, target: h.target, match: best));
    }
    return found;
  }

  Widget _targetBlock(
    BuildContext context,
    List<Item> closet,
    Color target,
    Item? picked,
  ) {
    final text = Theme.of(context).textTheme;
    final fg = onSwatch(target);
    final hex = '#${target.toARGB32().toRadixString(16).substring(2)}';
    return Container(
      color: target,
      padding: EdgeInsets.symmetric(
        horizontal: sideOf(context) + 4,
        vertical: 22,
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: fg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(picked == null ? '목표 색' : '${picked.name}의 색'),
            BigTitle(
              picked == null ? colorNameOf(target) : colorNameOfItem(picked),
              color: fg,
            ),
            const SizedBox(height: 2),
            Text(hex.toUpperCase(), style: text.bodySmall?.copyWith(color: fg)),
            const SizedBox(height: 14),
            if (closet.isEmpty)
              const Text('옷장에 옷을 추가하면 비슷한 색을 찾아 드려요.')
            else if (_mode == 0) ...[
              Text('이 색과 가까운 내 옷', style: text.titleSmall?.copyWith(color: fg)),
              const SizedBox(height: 14),
              _similar(context, closet, target, picked, fg),
            ] else
              const Text('색상환의 보색 · 유사색을 내 옷에서 찾아 아래에 붙였어요.'),
          ],
        ),
      ),
    );
  }

  // 비슷한 색 N벌 — 가까운 순서로. 기준으로 고른 옷 자신은 뺀다
  Widget _similar(
    BuildContext context,
    List<Item> closet,
    Color target,
    Item? picked,
    Color fg,
  ) {
    final text = Theme.of(context).textTheme;
    List<({Item item, double gap})> find(int topN, double within) =>
        closestColors(
          target,
          closet,
          topN: topN,
          within: within,
          except: {?picked?.id},
        );
    final near = find(_topN, _loose);
    // 전혀 다른 색을 '가까운 옷'으로 늘어놓지 않는다. 하나도 없으면 가장 나은 한 벌만
    final matches = near.isEmpty ? find(1, double.infinity) : near;
    if (matches.isEmpty) return const Text('견줄 다른 옷이 아직 없어요.');
    final list = LayoutBuilder(
      builder: (context, box) {
        final big = MediaQuery.textScalerOf(context).scale(10) > 13;
        final cell = box.maxWidth / (box.maxWidth > 500 ? 5 : (big ? 2 : 3));
        return Wrap(
          runSpacing: 16,
          children: [
            for (final (n, m) in matches.indexed)
              SizedBox(
                width: cell,
                child: Semantics(
                  button: true,
                  child: InkWell(
                    onTap: () => _open(m.item),
                    child: Column(
                      children: [
                        SizedBox(
                          height: cell * 0.96,
                          width: cell,
                          child: Tilted(
                            const [-6.0, 4.0, -3.0, 7.0][n % 4],
                            child: ItemPicture(m.item),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: NameText(
                            m.item.name,
                            textAlign: TextAlign.center,
                            style: text.titleSmall?.copyWith(color: fg),
                          ),
                        ),
                        Text(
                          '유사도 ${kinPercent(m.gap)}%',
                          style: text.bodySmall?.copyWith(color: fg),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
    if (near.isNotEmpty) return list;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('비슷한 색은 아직 없어요. 그중 가장 가까운 옷이에요.'),
        const SizedBox(height: 12),
        list,
      ],
    );
  }

  Widget _sliders(Color target) {
    double of(double v) => (v * 255).roundToDouble();
    final (r, g, b) = (of(target.r), of(target.g), of(target.b));
    void tune(double r, double g, double b) => setState(
      () => _custom = Color.fromARGB(255, r.round(), g.round(), b.round()),
    );
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        trackHeight: 10,
        activeTrackColor: inkColor,
        inactiveTrackColor: Colors.white,
        activeTickMarkColor: Colors.transparent,
        inactiveTickMarkColor: Colors.transparent,
        trackShape: const RoundedRectSliderTrackShape(),
        thumbColor: inkColor,
      ),
      child: Column(
        children: [
          _channel('R', r, (v) => tune(v, g, b)),
          _channel('G', g, (v) => tune(r, v, b)),
          _channel('B', b, (v) => tune(r, g, v)),
          if (_mode == 0)
            _channel(
              '개수',
              _topN.toDouble(),
              (v) => setState(() => _topN = v.round()),
              min: 1,
              max: 8,
              divisions: 7,
            ),
        ],
      ),
    );
  }

  Widget _channel(
    String label,
    double value,
    ValueChanged<double> onChanged, {
    double min = 0,
    double max = 255,
    int? divisions,
  }) {
    final scale = MediaQuery.textScalerOf(context);
    return Row(
      children: [
        SizedBox(width: scale.scale(32), child: Text(label)),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            divisions: divisions,
            semanticFormatterCallback: (v) => '$label ${v.round()}',
            onChanged: onChanged,
          ),
        ),
        SizedBox(width: scale.scale(32), child: Text('${value.round()}')),
      ],
    );
  }
}

/// 옆으로 넘기는 내 옷 줄 — 누르면 그 옷의 색이 목표 색이 된다. 고른 옷만 크다
class _ItemStrip extends StatelessWidget {
  const _ItemStrip(this.items, {required this.selected, required this.onPick});

  final List<Item> items;
  final String? selected;
  final ValueChanged<Item> onPick;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 116,
    child: MouseDrag(
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        padding: EdgeInsets.symmetric(horizontal: sideOf(context) - 6),
        itemCount: items.length,
        itemBuilder: (context, n) {
          final item = items[n];
          final on = item.id == selected;
          return Semantics(
            button: true,
            selected: on,
            label: '${item.category} ${item.name}',
            excludeSemantics: true,
            onTap: () => onPick(item),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onPick(item),
              child: SizedBox(
                width: on ? 104 : 76,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      height: on ? 96 : 68,
                      child: Tilted(
                        const [-6.0, 5.0, -3.0, 7.0][n % 4],
                        child: ItemPicture(item),
                      ),
                    ),
                    // 고른 옷 밑의 점 — 크기만으로 알기 어려울 때를 위해
                    if (on)
                      const Padding(
                        padding: EdgeInsets.only(top: 6),
                        child: CircleAvatar(
                          radius: 3,
                          backgroundColor: inkColor,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    ),
  );
}

typedef _Harmony = ({
  String role,
  Color target,
  ({Item item, double gap})? match,
});

/// 어울리는 색 한 자리 — 색상환에서 계산한 색을 띠로 칠하고, 그 색과 가장 가까운 내 옷을 붙인다
class _HarmonyBand extends StatelessWidget {
  const _HarmonyBand(this.harmony, {required this.onOpen});

  final _Harmony harmony;
  final ValueChanged<Item> onOpen;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final fg = onSwatch(harmony.target);
    final match = harmony.match;
    return Material(
      color: harmony.target,
      child: InkWell(
        onTap: match == null ? null : () => onOpen(match.item),
        child: Container(
          constraints: const BoxConstraints(minHeight: 112),
          padding: EdgeInsets.symmetric(
            horizontal: sideOf(context),
            vertical: 6,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    NameText(
                      match?.item.name ?? '(가까운 색 없음)',
                      maxLines: 3,
                      style: text.titleLarge?.copyWith(color: fg),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      match == null
                          ? harmony.role
                          : '${harmony.role} · 유사도 ${kinPercent(match.gap)}%',
                      style: text.bodySmall?.copyWith(color: fg),
                    ),
                  ],
                ),
              ),
              if (match != null)
                SizedBox.square(
                  dimension: 108,
                  child: Tilted(5, child: ItemPicture(match.item)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
