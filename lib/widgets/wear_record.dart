// 옷 상세의 '입은 기록 · 빨래' 줄 — 몇 번 입었는지 말해 주고, 빨래에 넣으면 마를 때까지 추천에서 뺀다.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/wear_log.dart';
import '../models/item.dart';
import '../models/plan.dart';
import '../viewmodels/diary_view_model.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/plan_view_model.dart';

/// 일정과 일기를 합친 입은 기록 (둘 중 하나가 바뀌면 다시 센다)
WearLog wearLogOf(BuildContext context) {
  final plans = context.watch<PlanViewModel>();
  final diary = context.watch<DiaryViewModel>();
  return WearLog(plans.plans, diary.entries, today: plans.today);
}

class WearRecord extends StatelessWidget {
  const WearRecord(this.item, {super.key, this.enabled = true});

  final Item item;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final today = context.watch<PlanViewModel>().today;
    final washing = inLaundry(item, today);
    final back = washing ? laundryEnd(parseDay(item.laundry)!) : null;

    Future<void> toggle() async {
      final messenger = ScaffoldMessenger.of(context);
      final ok = await context.read<ItemViewModel>().setLaundry(
        item.id,
        washing ? null : today,
      );
      if (ok) return;
      messenger
        ..clearSnackBars()
        ..showSnackBar(
          const SnackBar(content: Text('저장하지 못했어요. 연결을 확인하고 다시 눌러 주세요.')),
        );
    }

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                washing ? '세탁 중' : wearLogOf(context).wordFor(item.id),
                style: text.titleSmall,
              ),
              const SizedBox(height: 2),
              Text(
                washing
                    ? '${back!.month}/${back.day}부터 다시 추천해요'
                    : '빨래에 넣으면 사흘 동안 추천에서 빼요',
                style: text.bodySmall,
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        FilledButton.tonalIcon(
          key: const Key('btn-laundry'),
          style: FilledButton.styleFrom(
            backgroundColor: Colors.white,
            foregroundColor: text.titleSmall?.color,
            minimumSize: const Size(48, 48),
          ),
          onPressed: enabled ? toggle : null,
          icon: Icon(
            washing ? Icons.check : Icons.local_laundry_service_outlined,
            size: 20,
          ),
          label: Text(washing ? '다 말랐어요' : '빨래에 넣기'),
        ),
      ],
    );
  }
}
