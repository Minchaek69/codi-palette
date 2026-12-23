// 종류 통계 · 앱 소개 — 내 옷을 종류별로 세어 막대로 보여 준다.
// 같은 ItemViewModel(Provider)의 목록을 읽으므로 추가/수정하면 숫자가 바뀐다.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/item.dart';
import '../viewmodels/item_view_model.dart';
import '../widgets/app_style.dart';
import '../widgets/garment.dart';
import '../widgets/state_views.dart';

/// StatelessWidget: ViewModel의 목록을 읽어 종류별 개수를 그린다.
class ClosetScreen extends StatelessWidget {
  const ClosetScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('종류 통계')),
    body: ItemsLoader(builder: (items) => _Stats(items)),
  );
}

class _Stats extends StatelessWidget {
  const _Stats(this.all);

  final List<Item> all;

  @override
  Widget build(BuildContext context) {
    final inOutfit = context.watch<ItemViewModel>().paletteCount;

    // 종류별 개수 세기
    final counts = <String, int>{for (final s in itemCategories) s: 0};
    for (final c in all) {
      counts[c.category] = (counts[c.category] ?? 0) + 1;
    }
    final maxCount = counts.values.fold<int>(1, (m, v) => v > m ? v : m);

    return ListView(
      padding: EdgeInsets.symmetric(horizontal: sideOf(context), vertical: 16),
      children: [
        Text(
          '내 옷 ${all.length}벌 · 코디에 담은 옷 $inOutfit벌',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (all.isEmpty) const Text('옷장에 옷을 추가하면 종류별로 세어 드려요.'),
        const SizedBox(height: 16),
        for (final s in itemCategories)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                SizedBox(
                  // 글자를 키우면 이름 자리도 함께 넓어진다
                  width: 36 + MediaQuery.textScalerOf(context).scale(56),
                  child: Row(
                    children: [
                      SizedBox.square(
                        dimension: 24,
                        child: Garment(
                          category: s,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(s),
                    ],
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, c) {
                      final frac = (counts[s] ?? 0) / maxCount;
                      return Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          height: 28,
                          width: (c.maxWidth * frac).clamp(2.0, c.maxWidth),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.primary,
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(width: 8),
                Text('${counts[s]}'),
              ],
            ),
          ),
        const Divider(height: 32),
        Text('이 앱은', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        const Text(
          '내 옷장은 가진 옷을 사진 · 링크로 모아 두고, 날씨와 그날의 일정에 '
          '맞춰 입을 옷을 골라 주는 앱입니다. '
          '옷을 사기 전에는 가진 옷과 먼저 맞춰 볼 수 있어요.',
        ),
      ],
    );
  }
}
