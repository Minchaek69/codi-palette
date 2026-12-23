// 화면 5 — 종류 통계 · 앱 소개: 불러온 색들을 종류별로 세어 막대로 보여 준다.
// 같은 ItemViewModel(Provider)의 마지막 목록을 읽으므로 추가/수정하면 숫자가 바뀐다.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/item.dart';
import '../viewmodels/item_view_model.dart';
import '../widgets/garment.dart';

/// StatelessWidget: ViewModel의 마지막 목록을 읽어 종류별 개수를 그린다.
class ClosetScreen extends StatelessWidget {
  const ClosetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    final all = vm.lastLoaded;

    // 종류별 개수 세기
    final counts = <String, int>{for (final s in itemCategories) s: 0};
    for (final c in all) {
      counts[c.category] = (counts[c.category] ?? 0) + 1;
    }
    final maxCount = counts.values.fold<int>(1, (m, v) => v > m ? v : m);

    return Scaffold(
      appBar: AppBar(title: const Text('종류 통계')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            '전체 ${all.length}개 아이템 · 코디 ${vm.paletteCount}개',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),
          for (final s in itemCategories)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 92,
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
            '코디 팔레트는 가진 옷을 색과 함께 모아 두고, 종류로 정리하고, '
            '어울리는 색의 옷을 코디로 묶어 보는 앱입니다. '
            '아이템 목록을 서버에서 읽고(추가·수정), 상세에서 코디 아이디어를 봅니다.',
          ),
        ],
      ),
    );
  }
}
