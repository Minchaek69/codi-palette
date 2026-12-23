// 화면 — 가방 싸기: 여행지 날씨에 맞춰 챙길 옷과 날마다 입을 코디. 옷을 누르면 가방에 넣었다고 표시한다.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/outfit.dart';
import '../logic/pack.dart';
import '../logic/wear_log.dart';
import '../models/item.dart';
import '../models/plan.dart';
import '../models/weather.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/plan_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../viewmodels/weather_view_model.dart';
import '../widgets/app_style.dart';
import '../widgets/garment.dart';
import '../widgets/motion.dart';
import '../widgets/paper_bits.dart';
import 'item_form_screen.dart';

/// StatefulWidget: 표시한 것을 바로 보여 주고, 저장은 뒤에서 한다.
class PackScreen extends StatefulWidget {
  const PackScreen(this.plan, {super.key});

  final Plan plan;

  @override
  State<PackScreen> createState() => _PackScreenState();
}

class _PackScreenState extends State<PackScreen> {
  late Plan _plan = widget.plan;
  Future<void> _saving = Future.value(); // 빨리 눌러도 누른 순서대로 저장한다

  void _save(Plan next) {
    final vm = context.read<PlanViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _plan = next);
    _saving = _saving.then((_) async {
      try {
        await vm.save(next, isNew: false);
      } catch (_) {
        messenger
          ..clearSnackBars()
          ..showSnackBar(
            const SnackBar(content: Text('저장하지 못했어요. 연결을 확인해 주세요.')),
          );
      }
    });
  }

  void _tick(String key) => _save(
    _plan.copyWith(
      packed: _plan.packed.contains(key)
          ? ([..._plan.packed]..remove(key))
          : [..._plan.packed, key],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final settings = context.watch<SettingsViewModel>();
    final city = _plan.city.isEmpty
        ? settings.homeCity
        : City.byName(_plan.city);
    final weather = context.watch<WeatherViewModel>();
    final days = [
      for (var n = 0; n <= _plan.nights; n++)
        weather.day(
          city,
          DateTime(_plan.date.year, _plan.date.month, _plan.date.day + n),
        ),
    ];
    final items = context.watch<ItemViewModel>();
    final byId = {for (final i in items.lastLoaded) i.id: i};
    final pack = packFor(
      days,
      (w, closet) => OutfitRequest(
        closet: closet,
        weather: w,
        look: _plan.look,
        taste: settings.myStyle,
        liked: {for (final i in items.paletteItems) i.id},
      ),
      wearableOn(items.lastLoaded, _plan.date),
      first: [for (final id in _plan.outfit) ?byId[id]],
    );
    final extras = essentialsFor(days);
    final all = [for (final i in pack.items) i.id, ...extras];
    final done = all.where(_plan.packed.contains).length;
    final side = sideOf(context);

    return Scaffold(
      backgroundColor: Paper.plain,
      appBar: AppBar(),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 0, side, bottomOf(context)),
        children: [
          BigTitle(
            pack.items.isEmpty
                ? '${city.name} 여행,\n옷장이 비어 있어요'
                : '${city.name} ${tripText(_plan.nights)},\n옷 ${pack.items.length}벌이면 돼요',
          ),
          const SizedBox(height: 8),
          Text(
            pack.saved > 0 ? '돌려 입어서 ${pack.saved}벌 덜 챙겨요' : '날씨에 맞춰 골랐어요',
            style: text.bodyMedium,
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (var n = 0; n <= maxNights; n++)
                ChoiceChip(
                  label: Text(tripText(n)),
                  selected: _plan.nights == n,
                  onSelected: (_) => _save(_plan.copyWith(nights: n)),
                ),
            ],
          ),
          const SizedBox(height: 18),
          if (pack.items.isEmpty)
            Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: () => Navigator.of(
                  context,
                ).push(motionRoute<void>(context, const ItemFormScreen())),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('옷 추가'),
              ),
            )
          else ...[
            _Suitcase(
              pack: pack,
              packed: _plan.packed,
              done: done,
              total: all.length,
              onTick: _tick,
            ),
            const SizedBox(height: 22),
            Text('같이 챙겨요', style: text.titleLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final e in extras)
                  FilterChip(
                    label: Text(e),
                    selected: _plan.packed.contains(e),
                    onSelected: (_) => _tick(e),
                  ),
              ],
            ),
            const SizedBox(height: 26),
            Text('날마다 이렇게 입어요', style: text.titleLarge),
            const SizedBox(height: 4),
            for (final d in pack.days) _Day(d.weather, d.items, city),
          ],
        ],
      ),
    );
  }
}

/// 여행 가방 — 옷을 누르면 가방에 넣은 표시가 붙는다
class _Suitcase extends StatelessWidget {
  const _Suitcase({
    required this.pack,
    required this.packed,
    required this.done,
    required this.total,
    required this.onTick,
  });

  final Pack pack;
  final List<String> packed;
  final int done, total;
  final ValueChanged<String> onTick;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final full = done == total;
    return Column(
      children: [
        // 손잡이
        ClipRect(
          child: Align(
            alignment: Alignment.topCenter,
            heightFactor: 0.5,
            child: Container(
              width: 92,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: inkColor, width: 6),
              ),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: inkColor, width: 3),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                liveRegion: true,
                child: Text(
                  full ? '다 챙겼어요' : '$done / $total 챙겼어요',
                  style: text.titleMedium,
                ),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                // 왜 움직이나: 하나 넣을 때마다 차오르는 막대라, 얼마나 남았는지 바로 보인다.
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: done / total),
                  duration: reduceMotion(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 260),
                  builder: (context, v, _) =>
                      LinearProgressIndicator(value: v, minHeight: 5),
                ),
              ),
              const SizedBox(height: 12),
              LayoutBuilder(
                builder: (context, box) {
                  final perRow = box.maxWidth > 440 ? 4 : 3;
                  return Wrap(
                    runSpacing: 10,
                    children: [
                      for (final i in pack.items)
                        SizedBox(
                          width: box.maxWidth / perRow,
                          child: _Packed(
                            i,
                            days: pack.daysOf(i),
                            on: packed.contains(i.id),
                            onTap: () => onTick(i.id),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Packed extends StatelessWidget {
  const _Packed(
    this.item, {
    required this.days,
    required this.on,
    required this.onTap,
  });

  final Item item;
  final int days; // 며칠 입는지
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Semantics(
        button: true,
        checked: on,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Column(
              children: [
                Stack(
                  children: [
                    Opacity(
                      opacity: on ? 0.35 : 1,
                      child: ItemThumb(item, size: 88),
                    ),
                    if (on)
                      const Positioned.fill(
                        child: Center(
                          child: CircleAvatar(
                            radius: 15,
                            backgroundColor: inkColor,
                            child: Icon(
                              Icons.check,
                              size: 18,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  kindOf(item),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.labelMedium,
                ),
                if (days > 1) Text('$days일 입기', style: text.bodySmall),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 하루 — 날짜 · 그곳 날씨 · 그날 코디
class _Day extends StatelessWidget {
  const _Day(this.weather, this.items, this.city);

  final DayWeather weather;
  final List<Item> items;
  final City city;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final w = weather;
    final temp = '${w.high.round()}° / ${w.low.round()}°';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          NameText(dayLabel(w.date), style: text.titleMedium),
          NameText(
            w.isForecast
                ? '${city.name} ${w.label} $temp${w.needsUmbrella ? ' · 우산 챙기기' : ''}'
                : '예보 없음 · 서울 평년 기온 $temp',
            maxLines: 2,
            style: text.bodyMedium,
          ),
          const SizedBox(height: 8),
          Semantics(
            label: items.map((i) => i.name).join(', '),
            excludeSemantics: true,
            child: Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [for (final i in items) ItemThumb(i, size: 68)],
            ),
          ),
        ],
      ),
    );
  }
}
