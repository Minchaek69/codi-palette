// 화면 — 같이 고르기: 오늘 코디 · 초대 · 옷장을 메시지로 보내고, 받은 메시지를 열어 맞춰 입거나 골라 준다.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../logic/dress.dart';
import '../logic/outfit.dart';
import '../logic/share.dart';
import '../logic/wear_log.dart';
import '../logic/wearer.dart';
import '../models/item.dart';
import '../models/my_style.dart';
import '../models/plan.dart';
import '../models/weather.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/plan_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../viewmodels/weather_view_model.dart';
import '../widgets/app_style.dart';
import '../widgets/collage.dart';
import '../widgets/garment.dart';
import '../widgets/look_tools.dart';
import '../widgets/motion.dart';
import '../widgets/paper_bits.dart';
import 'home_shell.dart';

/// 보내기 전에 무엇이 가는지 보여 주고, 누르면 글을 복사한다
Future<void> showShareSheet(BuildContext context, Shared s) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Paper.plain,
      barrierLabel: '닫기',
      // 왜 움직이나: 보던 화면 위에 잠깐 얹힌 것이라, 내리면 돌아간다는 것을 알려 준다.
      sheetAnimationStyle: reduceMotion(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (_) => _ShareSheet(s),
    );

/// StatefulWidget: 복사했는지는 이 시트만 쓴다.
class _ShareSheet extends StatefulWidget {
  const _ShareSheet(this.shared);

  final Shared shared;

  @override
  State<_ShareSheet> createState() => _ShareSheetState();
}

class _ShareSheetState extends State<_ShareSheet> {
  String _said = '';

  Future<void> _copy() async {
    String said;
    try {
      await Clipboard.setData(ClipboardData(text: encodeShare(widget.shared)));
      said = '복사했어요. 메신저에 붙여 넣어 보내세요.';
    } catch (_) {
      said = '복사하지 못했어요. 다시 눌러 주세요.';
    }
    if (mounted) setState(() => _said = said);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final s = widget.shared;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BigTitle(switch (s.kind) {
              ShareKind.look => '내 코디 보내기',
              ShareKind.pick => '고른 코디 보내기',
              ShareKind.plan => '초대장 보내기',
              ShareKind.closet => '코디 부탁하기',
            }),
            const SizedBox(height: 16),
            if (s.kind == ShareKind.plan)
              _Invite(s)
            else if (s.kind == ShareKind.closet)
              StickerPile(s.items.take(3).toList())
            else
              _Look(s.items, height: 260),
            const SizedBox(height: 16),
            if (leavesPhotos(s)) ...[
              Text('직접 찍은 사진은 빼고 이름과 색만 보내요.', style: text.bodySmall),
              const SizedBox(height: 10),
            ],
            FilledButton.icon(
              onPressed: _copy,
              icon: Icon(_said.isEmpty ? Icons.copy : Icons.check, size: 18),
              label: const Text('메시지 복사'),
            ),
            if (_said.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Semantics(
                  liveRegion: true,
                  child: Text(_said, textAlign: TextAlign.center),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 코디 한 벌 — 공유한 옷은 내 옷장에 없으니 눌러도 상세로 가지 않는다
class _Look extends StatelessWidget {
  const _Look(this.items, {required this.height});

  final List<Item> items;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    label: items.map((i) => i.name).join(', '),
    child: ExcludeSemantics(
      child: IgnorePointer(
        child: SizedBox(
          height: height,
          child: Center(child: OutfitCollage(items)),
        ),
      ),
    ),
  );
}

/// 초대장 — 제목 · 날짜 · 시각 · 옷차림 · 드레스코드
class _Invite extends StatelessWidget {
  const _Invite(this.s);

  final Shared s;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget line(String name, String value, String hint) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(name, style: text.bodySmall),
        const SizedBox(height: 2),
        NameText(value, style: text.titleLarge),
        if (hint.isNotEmpty) Text(hint, style: text.bodySmall),
      ],
    );
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            [dayLabel(s.day), if (s.time.isNotEmpty) s.time].join(' · '),
            style: text.bodyMedium,
          ),
          const SizedBox(height: 4),
          NameText(s.title, style: text.headlineMedium, maxLines: 3),
          if (s.mood.isNotEmpty || s.dress.isNotEmpty) ...[
            const SizedBox(height: 18),
            Wrap(
              spacing: 36,
              runSpacing: 14,
              children: [
                if (s.mood.isNotEmpty) line('옷차림', s.mood, ''),
                if (s.dress.isNotEmpty)
                  line('드레스코드', s.dress, dressCodes[s.dress] ?? ''),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// 그날 날씨 · 자리 · 드레스코드에 맞춰 [closet]에서 고르는 조건
OutfitRequest askFor(
  BuildContext context, {
  required List<Item> closet,
  required DateTime day,
  required String look,
  String city = '',
  String dress = '',
  MyStyle taste = const MyStyle(), // 상대의 옷장에는 내 스타일을 쓰지 않는다
}) {
  final DayWeather weather = context.read<WeatherViewModel>().day(
    context.read<SettingsViewModel>().cityOf(city),
    day,
  );
  return OutfitRequest(
    closet: dressCloset(closet, dress, wear: wearFor(taste, closet)),
    weather: weather,
    look: look,
    taste: taste,
  );
}

/// StatefulWidget: 붙여 넣은 글과 읽은 결과는 이 화면만 쓴다. 입력 컨트롤러도 여기서 정리한다.
class ShareScreen extends StatefulWidget {
  const ShareScreen({super.key});

  @override
  State<ShareScreen> createState() => _ShareScreenState();
}

class _ShareScreenState extends State<ShareScreen> {
  final _input = TextEditingController();
  Shared? _got;
  String _error = '';

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _read(String text) {
    final got = decodeShare(text);
    setState(() {
      _got = got;
      _error = got == null ? "'내 옷장'에서 보낸 메시지가 아니에요. 메시지 전체를 복사해 주세요." : '';
    });
  }

  Future<void> _paste() async {
    String text = '';
    try {
      text = (await Clipboard.getData(Clipboard.kTextPlain))?.text ?? '';
    } catch (_) {
      // 붙여넣기를 허락하지 않았으면 아래 칸에 직접 넣을 수 있다
    }
    if (!mounted) return;
    if (text.trim().isEmpty) {
      setState(() => _error = '복사한 내용을 읽지 못했어요. 위 칸에 붙여 넣어 주세요.');
      return;
    }
    _read(text);
  }

  @override
  Widget build(BuildContext context) {
    final got = _got;
    final side = sideOf(context);
    return Scaffold(
      backgroundColor: Paper.plain,
      appBar: AppBar(
        leading: got == null
            ? null
            : BackButton(onPressed: () => setState(() => _got = null)),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(side, 0, side, bottomOf(context)),
        children: switch (got?.kind) {
          null => _start(),
          ShareKind.look => [_LookView(got!)],
          ShareKind.pick => [_PickView(got!)],
          ShareKind.plan => [_InviteView(got!)],
          ShareKind.closet => [_ClosetView(got!)],
        },
      ),
    );
  }

  List<Widget> _start() {
    final text = Theme.of(context).textTheme;
    final mine = [
      for (final i in context.watch<ItemViewModel>().lastLoaded)
        if (i.owned) i,
    ];
    return [
      const BigTitle('같이 고르기'),
      const SizedBox(height: 6),
      const Text('받은 메시지를 열면 코디나 옷장을 볼 수 있어요.'),
      const SizedBox(height: 22),
      FilledButton.icon(
        onPressed: _paste,
        icon: const Icon(Icons.content_paste, size: 18),
        label: const Text('복사한 메시지 열기'),
      ),
      const SizedBox(height: 10),
      TextField(
        key: const Key('share-input'),
        controller: _input,
        decoration: const InputDecoration(labelText: '또는 여기에 붙여 넣기'),
        onChanged: (v) {
          if (v.trim().length > 20) _read(v);
        },
      ),
      if (_error.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Semantics(
            liveRegion: true,
            child: Text(
              _error,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        ),
      if (mine.isNotEmpty) ...[
        const SizedBox(height: 44),
        StickerPile(mine.take(3).toList()),
        const SizedBox(height: 10),
        Text('내 코디도 부탁해 볼까요?', style: text.titleLarge),
        const SizedBox(height: 12),
        OutlinedButton(
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(64, 52),
            backgroundColor: Colors.white,
            foregroundColor: inkColor,
            side: BorderSide.none,
          ),
          onPressed: () => showShareSheet(
            context,
            Shared(
              ShareKind.closet,
              day: context.read<PlanViewModel>().today,
              items: mine,
            ),
          ),
          child: Text('내 옷장 ${mine.length}벌 보내기'),
        ),
      ],
    ];
  }
}

/// 상대가 입는 옷 + 내 옷장에서 색이 가장 잘 어울리는 한 벌
class _LookView extends StatelessWidget {
  const _LookView(this.s);

  final Shared s;

  @override
  Widget build(BuildContext context) {
    // 똑같은 옷을 겹쳐 입자고 하지 않게, 상대가 입는 옷은 빼고 고른다
    final theirs = {for (final i in s.items) i.name};
    final closet = [
      for (final i in wearableOn(
        context.watch<ItemViewModel>().lastLoaded,
        s.day,
      ))
        if (!theirs.contains(i.name)) i,
    ];
    context.watch<WeatherViewModel>();
    final mine = context.watch<SettingsViewModel>().myStyle;
    double near(Outfit o) => [
      for (final a in o.items)
        for (final b in s.items) itemHarmony(a, b),
    ].fold(0.0, (a, b) => a + b / (o.items.length * s.items.length));
    final request = askFor(
      context,
      closet: closet,
      day: s.day,
      look: '단정',
      taste: mine,
    );
    final looks = recommendOutfits(request, count: 6, vary: true)
      ..sort((a, b) => near(b).compareTo(near(a)));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BigTitle('코디가 도착했어요'),
        const SizedBox(height: 4),
        Text(dayLabel(s.day)),
        const SizedBox(height: 12),
        _Look(s.items, height: 340),
        if (looks.isNotEmpty) ...[
          const SizedBox(height: 28),
          Text('같이 입기 좋은 내 코디', style: Theme.of(context).textTheme.titleLarge),
          LookPicker(
            looks: looks,
            request: request,
            closet: closet,
            height: 280,
            button: (items) => _WearButton(items, s.day),
          ),
        ],
      ],
    );
  }
}

/// 상대가 내 옷장에서 골라 준 코디
class _PickView extends StatelessWidget {
  const _PickView(this.s);

  final Shared s;

  @override
  Widget build(BuildContext context) {
    final mine = mineOf(s.items, context.watch<ItemViewModel>().lastLoaded);
    final gone = s.items.length - mine.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BigTitle('골라 준 코디가\n도착했어요'),
        const SizedBox(height: 12),
        _Look(s.items, height: 360),
        const SizedBox(height: 16),
        if (gone > 0) ...[
          Text('내 옷장에 없는 $gone벌은 빼고 정해요.'),
          const SizedBox(height: 10),
        ],
        if (mine.isNotEmpty) _WearButton(mine, s.day),
      ],
    );
  }
}

/// 그날 입기로 정한다. StatefulWidget: 저장 중에는 두 번 눌리지 않게 잠근다.
class _WearButton extends StatefulWidget {
  const _WearButton(this.items, this.day);

  final List<Item> items;
  final DateTime day;

  @override
  State<_WearButton> createState() => _WearButtonState();
}

class _WearButtonState extends State<_WearButton> {
  bool _busy = false;

  Future<void> _wear() async {
    setState(() => _busy = true);
    final vm = context.read<PlanViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    try {
      await vm.wear(
        widget.items,
        plan: vm.plansOn(widget.day).firstOrNull,
        day: widget.day,
      );
      messenger.showSnackBar(
        SnackBar(content: Text('${dayLabel(widget.day)} 코디로 정했어요.')),
      );
      if (!mounted) return;
      context.read<HomeTab>().go(HomeTab.today, day: widget.day);
      Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('저장하지 못했습니다. 다시 시도해 주세요.')),
      );
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: _busy ? null : _wear,
    child: Text(_busy ? '저장하는 중…' : '이 코디로 정하기'),
  );
}

/// 받은 초대 — 드레스코드에 맞춘 내 코디를 바로 보여 주고, 일정에 함께 넣는다
class _InviteView extends StatefulWidget {
  const _InviteView(this.s);

  final Shared s;

  @override
  State<_InviteView> createState() => _InviteViewState();
}

class _InviteViewState extends State<_InviteView> {
  bool _busy = false;

  Future<void> _add(List<Item> items) async {
    setState(() => _busy = true);
    final s = widget.s;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await context.read<PlanViewModel>().save(
        Plan(
          id: '',
          title: s.title,
          date: s.day,
          time: s.time,
          type: s.type,
          city: cities.any((c) => c.name == s.city) ? s.city : '',
          dress: s.dress,
          mood: s.mood,
          outfit: [for (final i in items) i.id],
        ),
        isNew: true,
      );
      messenger.showSnackBar(const SnackBar(content: Text('내 일정에 넣었습니다.')));
      if (!mounted) return;
      context.read<HomeTab>().go(HomeTab.plan);
      Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('저장하지 못했습니다. 다시 시도해 주세요.')),
      );
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s;
    final text = Theme.of(context).textTheme;
    context.watch<WeatherViewModel>();
    final closet = wearableOn(context.watch<ItemViewModel>().lastLoaded, s.day);
    final request = askFor(
      context,
      closet: closet,
      day: s.day,
      look: lookFor(s.type, s.mood),
      city: s.city,
      dress: s.dress,
      taste: context.watch<SettingsViewModel>().myStyle,
    );
    final looks = recommendOutfits(request, count: 6, vary: true);
    Widget add(List<Item> items) => FilledButton(
      style: FilledButton.styleFrom(minimumSize: const Size(64, 56)),
      onPressed: _busy ? null : () => _add(items),
      child: Text(
        _busy
            ? '저장하는 중…'
            : items.isEmpty
            ? '내 일정에 넣기'
            : '이 코디로 일정에 넣기',
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BigTitle('초대장이 도착했어요'),
        const SizedBox(height: 14),
        _Invite(s),
        if (looks.isEmpty) ...[
          const SizedBox(height: 16),
          add(const []),
        ] else ...[
          const SizedBox(height: 26),
          Text('내 옷장에서 고른 코디', style: text.titleLarge),
          LookPicker(
            looks: looks,
            request: request,
            closet: closet,
            note: (items) => s.dress.isEmpty || outfitFitsDress(items, s.dress)
                ? null
                : '드레스코드에 맞는 옷이 부족해 비슷한 옷으로 골랐어요.',
            button: add,
          ),
        ],
      ],
    );
  }
}

/// 상대의 옷장 — 위에는 지금 고른 한 벌, 아래에는 종류별 옷. 누르면 바뀐다
class _ClosetView extends StatefulWidget {
  const _ClosetView(this.s);

  final Shared s;

  @override
  State<_ClosetView> createState() => _ClosetViewState();
}

class _ClosetViewState extends State<_ClosetView> {
  final _picked = <String, Item>{}; // 종류 → 고른 옷
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // 빈 화면에서 시작하지 않게 오늘 날씨에 맞는 한 벌을 먼저 올려 둔다
    final first = recommendOutfits(
      askFor(
        context,
        closet: widget.s.items,
        day: context.read<PlanViewModel>().today,
        look: '단정',
      ),
      count: 1,
    ).firstOrNull;
    for (final i in first?.items ?? const <Item>[]) {
      _picked[i.category] = i;
    }
  }

  void _toggle(Item i) => setState(() {
    if (_picked[i.category]?.id == i.id) {
      _picked.remove(i.category);
      return;
    }
    // 원피스와 상의 · 하의는 같이 입지 않는다
    if (i.category == '원피스') {
      _picked
        ..remove('상의')
        ..remove('하의');
    } else if (i.category == '상의' || i.category == '하의') {
      _picked.remove('원피스');
    }
    _picked[i.category] = i;
  });

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final all = widget.s.items;
    final picked = [for (final c in itemCategories) ?_picked[c]];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const BigTitle('어떤 옷이 어울릴까요?'),
        const SizedBox(height: 10),
        if (picked.isEmpty)
          const SizedBox(
            height: 300,
            child: Center(child: Text('아래에서 옷을 골라 주세요')),
          )
        else
          _Look(picked, height: 300),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: picked.isEmpty
              ? null
              : () => showShareSheet(
                  context,
                  Shared(
                    ShareKind.pick,
                    day: context.read<PlanViewModel>().today,
                    items: picked,
                  ),
                ),
          child: const Text('이 코디 보내기'),
        ),
        const SizedBox(height: 22),
        for (final c in itemCategories)
          if (all.any((i) => i.category == c)) ...[
            Text(c, style: text.titleMedium),
            const SizedBox(height: 6),
            SizedBox(
              height: 92,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final i in all)
                    if (i.category == c)
                      _Choice(
                        i,
                        selected: _picked[c]?.id == i.id,
                        onTap: () => _toggle(i),
                      ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
      ],
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice(this.item, {required this.selected, required this.onTap});

  final Item item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: item.name,
    excludeSemantics: true,
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Material(
        color: selected ? pickedColor : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: SizedBox(
            width: 88,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: ItemPicture(item),
            ),
          ),
        ),
      ),
    ),
  );
}
