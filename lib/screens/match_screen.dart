// 화면 5 — 색 매칭: 목표 색을 정하면, 내 아이템 중 가장 가까운 색 N개를 거리로 찾아 준다.
// 외부 패키지 없이 순수 Dart 계산(lib/widgets/color_match.dart). 같은 ItemViewModel의 목록을 쓴다.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/item.dart';
import '../viewmodels/item_view_model.dart';
import '../widgets/color_match.dart';
import '../widgets/motion.dart';
import 'item_detail_screen.dart';

/// StatefulWidget: 목표 색(R·G·B)과 개수(N)가 이 화면 안에서 바뀐다.
class MatchScreen extends StatefulWidget {
  const MatchScreen({super.key});

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen> {
  // 목표 색 (기본: 오트밀 베이지 비슷한 톤)
  double _r = 0xE8, _g = 0xDC, _b = 0xC8;
  int _topN = 5;
  int _mode = 0; // 0 = 비슷한 색, 1 = 어울리는 색(배색)

  Color get _target => Color.fromARGB(255, _r.round(), _g.round(), _b.round());

  String get _hex {
    String h(double v) => v.round().toRadixString(16).padLeft(2, '0');
    return '#${(h(_r) + h(_g) + h(_b)).toUpperCase()}';
  }

  /// 목록의 한 색을 목표로 가져오기
  void _useColor(Item c) {
    setState(() {
      _r = ((c.swatch.toARGB32() >> 16) & 0xFF).toDouble();
      _g = ((c.swatch.toARGB32() >> 8) & 0xFF).toDouble();
      _b = (c.swatch.toARGB32() & 0xFF).toDouble();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    final catalog = vm.lastLoaded;

    return Scaffold(
      appBar: AppBar(title: const Text('색 매칭 · 코디')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 모드 전환: 비슷한 색 / 어울리는 색
          Center(
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('비슷한 색')),
                ButtonSegment(value: 1, label: Text('어울리는 색')),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() => _mode = s.first),
            ),
          ),
          const SizedBox(height: 12),
          // 목표 색 미리보기
          Row(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: _target,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.black12),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('목표 색', style: Theme.of(context).textTheme.titleMedium),
                    Text(_hex),
                    const Text('아래 슬라이더로 색을 맞추거나, 목록의 아이템을 기준으로 가져오세요.'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _channel('R', _r, Colors.red, (v) => setState(() => _r = v)),
          _channel('G', _g, Colors.green, (v) => setState(() => _g = v)),
          _channel('B', _b, Colors.blue, (v) => setState(() => _b = v)),
          const SizedBox(height: 8),
          if (_mode == 0)
            Row(
              children: [
                const Text('개수(N): '),
                Expanded(
                  child: Slider(
                    value: _topN.toDouble(),
                    min: 1,
                    max: 8,
                    divisions: 7,
                    label: '$_topN',
                    onChanged: (v) => setState(() => _topN = v.round()),
                  ),
                ),
                Text('$_topN'),
              ],
            ),
          const Divider(height: 24),
          if (catalog.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: Text('먼저 목록을 불러와야 매칭할 색이 생깁니다.')),
            )
          else ...[
            if (_mode == 0)
              ..._similarSection(context, catalog)
            else
              ..._coordinatedSection(context, catalog),
            const SizedBox(height: 16),
            Text('목록의 아이템을 기준으로', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final c in catalog)
                  ActionChip(
                    avatar: Container(
                      width: 18,
                      height: 18,
                      decoration: BoxDecoration(
                        color: c.swatch,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.black12),
                      ),
                    ),
                    label: Text(c.name),
                    onPressed: () => _useColor(c),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // 비슷한 색 N개
  List<Widget> _similarSection(BuildContext context, List<Item> catalog) {
    final matches = nearestColors(_target, catalog, topN: _topN);
    return [
      Text('가까운 색 $_topN개', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 8),
      for (final m in matches)
        Card(
          child: ListTile(
            leading: _swatch(m.card.swatch, 40),
            title: Text(m.card.name),
            subtitle: Text(
              m.card.code.isEmpty ? m.card.category : '${m.card.category} · ${m.card.code}',
            ),
            trailing: Text('유사도 ${m.similarity}%',
                style: Theme.of(context).textTheme.labelLarge),
            onTap: () => Navigator.of(context)
                .push(motionRoute(context, ItemDetailScreen(card: m.card))),
          ),
        ),
    ];
  }

  // 어울리는 색(배색): 보색·유사색을 색상환에서 뽑고 내 아이템에서 가장 가까운 색으로 매칭
  List<Widget> _coordinatedSection(BuildContext context, List<Item> catalog) {
    final harmonies = coordinatedColors(_target, catalog);
    final picked =
        harmonies.where((h) => h.match != null).map((h) => h.match!.card).toList();
    return [
      Text('어울리는 배색', style: Theme.of(context).textTheme.titleMedium),
      const SizedBox(height: 4),
      Text('목표 색을 바탕으로, 색상환의 보색·유사색을 내 아이템에서 찾아 묶었습니다.',
          style: Theme.of(context).textTheme.bodySmall),
      const SizedBox(height: 12),
      // 바탕(목표색) + 뽑힌 색들을 한 띠로
      ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Row(
          children: [
            Expanded(child: Container(height: 64, color: _target)),
            for (final c in picked)
              Expanded(child: Container(height: 64, color: c.swatch)),
          ],
        ),
      ),
      const SizedBox(height: 12),
      for (final h in harmonies)
        Card(
          child: ListTile(
            leading: _swatch(h.match?.card.swatch ?? h.target, 40),
            title: Text(h.match?.card.name ?? '(가까운 색 없음)'),
            subtitle: Text(
              h.match == null
                  ? h.role
                  : '${h.role} · 유사도 ${h.match!.similarity}%',
            ),
            trailing: h.match == null
                ? null
                : IconButton(
                    tooltip: '상세 보기',
                    icon: const Icon(Icons.chevron_right),
                    onPressed: () => Navigator.of(context).push(
                      motionRoute(context, ItemDetailScreen(card: h.match!.card)),
                    ),
                  ),
          ),
        ),
    ];
  }

  Widget _swatch(Color c, double size) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: c,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.black12),
        ),
      );

  Widget _channel(
    String label,
    double value,
    Color color,
    ValueChanged<double> onChanged,
  ) {
    return Row(
      children: [
        SizedBox(width: 20, child: Text(label, style: TextStyle(color: color))),
        Expanded(
          child: Slider(
            value: value,
            min: 0,
            max: 255,
            onChanged: onChanged,
          ),
        ),
        SizedBox(width: 32, child: Text('${value.round()}')),
      ],
    );
  }
}
