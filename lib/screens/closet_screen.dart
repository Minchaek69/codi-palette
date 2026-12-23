// 종류 통계 · 앱 소개 — 내 옷을 종류별로 세어, 스티커를 겹쳐 늘어놓은 길이로 보여 준다.
// 같은 ItemViewModel(Provider)의 목록을 읽으므로 추가/수정하면 숫자가 바뀐다.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/josa.dart';
import '../logic/wear_log.dart';
import '../models/item.dart';
import '../viewmodels/item_view_model.dart';
import '../widgets/app_style.dart';
import '../widgets/collage.dart';
import '../widgets/garment.dart';
import '../widgets/motion.dart';
import '../widgets/paper_bits.dart';
import '../widgets/state_views.dart';
import '../widgets/wear_record.dart';
import 'item_detail_screen.dart';

/// StatelessWidget: ViewModel의 목록을 읽어 종류별 개수를 그린다.
class ClosetScreen extends StatelessWidget {
  const ClosetScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Paper.plain,
    appBar: AppBar(title: const Text('종류 통계')),
    body: ItemsLoader(builder: (items) => _Stats(items)),
  );
}

class _Stats extends StatelessWidget {
  const _Stats(this.all);

  final List<Item> all;

  @override
  Widget build(BuildContext context) {
    final hearts = context.watch<ItemViewModel>().paletteCount;
    final text = Theme.of(context).textTheme;
    final log = wearLogOf(context);

    // 종류별로 모으기
    final byKind = {
      for (final c in itemCategories)
        c: all.where((i) => i.category == c).toList(),
    };
    final most = byKind.values.fold(0, (m, v) => math.max(m, v.length));
    final top = [
      for (final MapEntry(:key, :value) in byKind.entries)
        if (value.length == most) key,
    ];

    return ListView(
      padding: EdgeInsets.fromLTRB(
        sideOf(context),
        8,
        sideOf(context),
        bottomOf(context),
      ),
      children: [
        BigTitle(
          all.isEmpty
              ? '아직\n비어 있어요'
              // 가장 많은 종류가 하나일 때만 그렇게 말한다
              : top.length == 1
              ? '${josa(top.single, '이', '가')}\n제일 많아요'
              : '골고루\n모았어요',
        ),
        const SizedBox(height: 8),
        Text('내 옷 ${all.length}벌 · 최애 $hearts벌', style: text.titleSmall),
        if (all.isEmpty) const Text('옷장에 옷을 추가하면 종류별로 세어 드려요.'),
        const SizedBox(height: 24),
        for (final MapEntry(:key, :value) in byKind.entries)
          _KindRow(key, value, most: most),
        if (all.isNotEmpty) ..._records(log, text),
        const SizedBox(height: 32),
        Text('이 앱은', style: text.titleLarge),
        const SizedBox(height: 8),
        const Text(
          '내 옷장은 가진 옷을 사진 · 링크로 모아 두고, 날씨와 그날의 일정에 '
          '맞춰 입을 옷을 골라 주는 앱입니다. '
          '옷을 사기 전에는 가진 옷과 먼저 맞춰 볼 수 있어요.',
          style: TextStyle(height: 1.6),
        ),
      ],
    );
  }

  /// 많이 입은 옷과, 옷장에서 잠자는 옷 — 일정과 일기에 남은 날만 센다
  List<Widget> _records(WearLog log, TextTheme text) {
    final most = log.mostWorn(all).take(6).toList();
    final never = log.neverWorn(all);
    return [
      const SizedBox(height: 24),
      Text('자주 입은 옷', style: text.titleLarge),
      if (most.isEmpty)
        const Text('오늘 코디를 고정하거나 일기를 쓰면 여기에 세어 드려요.')
      else
        _Shelf(most, tagOf: (i) => '${log.timesOf(i.id)}번'),
      if (most.isNotEmpty && never.isNotEmpty) ...[
        const SizedBox(height: 24),
        Text('잠자는 옷 ${never.length}벌', style: text.titleLarge),
        const Text('아직 입은 기록이 없어요. 하나 꺼내 볼까요?'),
        _Shelf(never.take(12).toList()),
      ],
    ];
  }
}

/// 옆으로 넘겨 보는 스티커 한 줄. 누르면 상세로
class _Shelf extends StatelessWidget {
  const _Shelf(this.items, {this.tagOf});

  final List<Item> items;
  final String Function(Item)? tagOf;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 132,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      padding: const EdgeInsets.only(top: 12),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(width: 10),
      itemBuilder: (context, n) {
        final item = items[n];
        final tag = tagOf?.call(item);
        return Semantics(
          button: true,
          label: [item.name, ?tag].join(', '),
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(
              context,
            ).push(motionRoute<void>(context, ItemDetailScreen(card: item))),
            child: SizedBox(
              width: 104,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: Tilted(
                      const [-5.0, 4.0, 6.0, -3.0][n % 4],
                      child: ItemPicture(item, radius: 12),
                    ),
                  ),
                  if (tag != null)
                    Positioned(right: 0, bottom: 4, child: StickerTag(tag)),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// 한 종류 — 큰 숫자와, 그 수만큼 겹쳐 늘어놓은 스티커. 모든 줄의 간격이 같아 길이로 견줄 수 있다
class _KindRow extends StatelessWidget {
  const _KindRow(this.kind, this.items, {required this.most});

  final String kind;
  final List<Item> items;
  final int most; // 가장 많은 종류의 개수

  static const _size = 78.0;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scale = MediaQuery.textScalerOf(context);
    return Semantics(
      label: '$kind ${items.length}벌',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          children: [
            SizedBox(
              // 글자를 키우면 이름 자리도 함께 넓어진다
              width: scale.scale(56),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${items.length}',
                    style: text.headlineMedium?.copyWith(height: 1),
                  ),
                  const SizedBox(height: 2),
                  Text(kind, style: text.bodySmall?.copyWith(color: inkColor)),
                ],
              ),
            ),
            Expanded(
              child: SizedBox(
                height: _size,
                child: LayoutBuilder(
                  builder: (context, box) {
                    final step = math.min(
                      _size * 0.72,
                      (box.maxWidth - _size) / math.max(1, most - 1),
                    );
                    return Stack(
                      children: [
                        for (final (n, item) in items.indexed)
                          Positioned(
                            left: n * step,
                            width: _size,
                            height: _size,
                            child: Tilted(
                              const [-5.0, 4.0, 7.0, -3.0][n % 4],
                              child: ItemPicture(item, radius: 10),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
