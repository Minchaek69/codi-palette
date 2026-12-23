// 화면 — 일정 추가/수정 폼: 무엇을 · 언제 · 어디서. 종류가 그날 추천할 옷의 분위기를 정한다.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/item.dart';
import '../models/plan.dart';
import '../models/weather.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/plan_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../viewmodels/weather_view_model.dart';
import '../widgets/app_style.dart';
import '../widgets/garment.dart';
import '../widgets/month_calendar.dart';
import '../widgets/motion.dart';

/// 일정 종류의 아이콘 (일정 화면과 같이 쓴다)
IconData planIcon(String type) => switch (type) {
  '학교·출근' => Icons.work_outline,
  '발표·면접' => Icons.co_present_outlined,
  '데이트' => Icons.favorite_outline,
  '모임' => Icons.groups_outlined,
  '경조사' => Icons.card_giftcard,
  '운동' => Icons.directions_run,
  '여행' => Icons.luggage_outlined,
  _ => Icons.wb_twilight,
};

/// 닫힐 때 저장된 Plan을 돌려준다(취소 · 삭제면 null).
/// StatefulWidget: 적는 중인 값은 저장하기 전까지 이 화면만 쓴다. 입력 컨트롤러도 여기서 정리한다.
class PlanFormScreen extends StatefulWidget {
  const PlanFormScreen({super.key, this.initial, this.date});

  final Plan? initial; // null이면 새 일정
  final DateTime? date; // 새 일정의 처음 날짜 (없으면 오늘)

  @override
  State<PlanFormScreen> createState() => _PlanFormScreenState();
}

class _PlanFormScreenState extends State<PlanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleFocus = FocusNode();
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _note = TextEditingController(text: widget.initial?.note);
  late String _type = widget.initial?.type ?? planTypes.keys.first;
  late DateTime _date = dayOf(
    widget.initial?.date ?? widget.date ?? context.read<PlanViewModel>().today,
  );
  late String _time = widget.initial?.time ?? ''; // ''이면 하루 종일
  // 목록에 없는 도시 이름이면 기본 도시로 본다 (드롭다운이 멈추지 않게)
  late String _city = cities.any((c) => c.name == widget.initial?.city)
      ? widget.initial!.city
      : '';
  bool _keepOutfit = false; // 조건이 바뀌어도 정해 둔 코디를 그대로 둘지
  bool _busy = false; // 저장 · 삭제 중
  bool _triedSubmit = false;

  bool get _isNew => widget.initial == null;

  @override
  void dispose() {
    _titleFocus.dispose();
    _title.dispose();
    _note.dispose();
    super.dispose();
  }

  // ── 입력 검증 규칙 (테스트: test/plan_test.dart) ──
  static String? _validateTitle(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return '제목을 입력하세요.';
    if (t.length > 30) return '제목은 30자 이하로 줄여 주세요.';
    return null;
  }

  static String? _validateNote(String? v) =>
      (v ?? '').trim().length > 100 ? '메모는 100자 이하로 적어 주세요.' : null;

  /// 코디를 정한 뒤 날짜 · 종류 · 도시가 바뀌었는지 — 날씨나 분위기가 달라질 수 있다
  bool _outfitMayNotSuit(SettingsViewModel settings) {
    final p = widget.initial;
    return p != null &&
        p.outfit.isNotEmpty &&
        (dayKey(p.date) != dayKey(_date) ||
            p.type != _type ||
            settings.cityOf(p.city).name != settings.cityOf(_city).name);
  }

  Future<void> _pickDate() async {
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      barrierLabel: '닫기',
      // 왜 움직이나: 적던 폼 위에 잠깐 얹힌 달력이라, 내리면 폼으로 돌아온다는 것을 알려 준다.
      sheetAnimationStyle: reduceMotion(context)
          ? AnimationStyle.noAnimation
          : null,
      builder: (sheet) {
        final plans = sheet.watch<PlanViewModel>();
        final weather = sheet.watch<WeatherViewModel>();
        final city = sheet.watch<SettingsViewModel>().cityOf(_city);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      '날짜 고르기',
                      style: Theme.of(sheet).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: '닫기',
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(sheet),
                  ),
                ],
              ),
              MonthCalendar(
                selected: _date,
                today: plans.today,
                plansOn: plans.plansOn,
                weatherOn: (d) => weather.day(city, d),
                onSelect: (d) => Navigator.pop(sheet, d),
              ),
            ],
          ),
        );
      },
    );
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final now = _time.isEmpty ? const ['9', '0'] : _time.split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.parse(now[0]) % 24,
        minute: int.parse(now[1]) % 60,
      ),
      // 입력 방식 전환 버튼은 영어 툴팁뿐이라 시계판만 쓴다
      initialEntryMode: TimePickerEntryMode.dialOnly,
      helpText: '시각 고르기',
      cancelText: '취소',
      confirmText: '확인',
      barrierLabel: '닫기',
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          alwaysUse24HourFormat: true,
          // 24시간 시계판은 숫자가 두 겹이라 글자가 커지면 서로 겹친다
          textScaler: MediaQuery.textScalerOf(
            context,
          ).clamp(maxScaleFactor: 1.1),
        ),
        child: child!,
      ),
    );
    if (picked == null || !mounted) return;
    String two(int n) => n.toString().padLeft(2, '0');
    setState(() => _time = '${two(picked.hour)}:${two(picked.minute)}');
  }

  /// 저장 · 삭제가 같이 쓰는 틀: 버튼을 잠그고, 끝나면 닫고, 실패하면 알린다
  Future<void> _run(
    Future<Plan?> Function(PlanViewModel vm) work, {
    required String done,
    required String failed,
  }) async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final vm = context.read<PlanViewModel>();
    try {
      final result = await work(vm);
      messenger.showSnackBar(SnackBar(content: Text(done)));
      if (mounted) Navigator.of(context).pop(result);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(failed)));
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    setState(() => _triedSubmit = true);
    if (!_formKey.currentState!.validate()) {
      // 제목 칸이 화면 밖이어도 안내가 보이게 그 칸으로 올라간다
      if (_validateTitle(_title.text) != null) _titleFocus.requestFocus();
      return;
    }
    final clears =
        _outfitMayNotSuit(context.read<SettingsViewModel>()) && !_keepOutfit;
    final plan = Plan(
      id: widget.initial?.id ?? '',
      title: _title.text.trim(),
      date: _date,
      time: _time,
      type: _type,
      city: _city,
      note: _note.text.trim(),
      outfit: clears ? const [] : widget.initial?.outfit ?? const [],
    );
    await _run(
      (vm) => vm.save(plan, isNew: _isNew),
      done: _isNew
          ? '일정을 추가했습니다.'
          : clears
          ? '수정했습니다. 코디는 비웠으니 다시 골라 주세요.'
          : '수정했습니다.',
      failed: '저장하지 못했습니다. 다시 시도해 주세요.',
    );
  }

  Future<void> _delete() async {
    final yes = await showDialog<bool>(
      context: context,
      barrierLabel: '닫기',
      builder: (dialog) => AlertDialog(
        title: const Text('일정을 삭제할까요?'),
        content: Text("'${widget.initial!.title}' 일정이 사라지고 되돌릴 수 없어요."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('삭제'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    await _run(
      (vm) async {
        await vm.delete(widget.initial!.id);
        return null;
      },
      done: '일정을 삭제했습니다.',
      failed: '삭제하지 못했습니다. 다시 시도해 주세요.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = context.watch<SettingsViewModel>();
    final small = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final tileShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
    );
    final outfit = widget.initial?.outfit ?? const <String>[];
    final side = sideOf(context);

    return PopScope(
      canPop: !_busy, // 저장이 끝나기 전에 나가 결과를 놓치지 않게
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isNew ? '일정 추가' : '일정 수정'),
          actions: [
            if (!_isNew)
              IconButton(
                key: const Key('plan-delete'),
                tooltip: '일정 삭제',
                icon: const Icon(Icons.delete_outline),
                onPressed: _busy ? null : _delete,
              ),
            const SizedBox(width: 8),
          ],
        ),
        body: Form(
          key: _formKey,
          autovalidateMode: _triedSubmit
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: SingleChildScrollView(
            // 아래 여백: 실패 안내(SnackBar)가 떠도 저장 버튼을 가리지 않게
            padding: EdgeInsets.fromLTRB(side, 8, side, 96),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  key: const Key('plan-title'),
                  controller: _title,
                  focusNode: _titleFocus,
                  decoration: const InputDecoration(
                    labelText: '제목 *',
                    hintText: '예: 기말 발표',
                  ),
                  validator: _validateTitle,
                ),
                const SizedBox(height: 24),
                Text('종류', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final t in planTypes.keys)
                      ChoiceChip(
                        avatar: Icon(
                          planIcon(t),
                          size: 18,
                          // 고른 칩은 먹색이라 그림도 글자처럼 희게
                          color: _type == t
                              ? theme.colorScheme.onPrimary
                              : null,
                        ),
                        label: Text(t),
                        showCheckmark: false,
                        selected: _type == t,
                        onSelected: (_) => setState(() => _type = t),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  "$_type에는 '${planTypes[_type]}' 분위기의 옷을 추천해요",
                  style: small,
                ),
                const SizedBox(height: 24),
                Text('언제', style: theme.textTheme.titleSmall),
                const SizedBox(height: 8),
                ListTile(
                  key: const Key('plan-date'),
                  tileColor: theme.cardTheme.color,
                  shape: tileShape,
                  leading: const Icon(Icons.event_outlined),
                  title: Text('${_date.year}년 ${dayLabel(_date)}'),
                  trailing: const Icon(Icons.expand_more),
                  onTap: _pickDate,
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  key: const Key('plan-all-day'),
                  tileColor: theme.cardTheme.color,
                  shape: tileShape,
                  title: const Text('하루 종일'),
                  value: _time.isEmpty,
                  // 끄면 바로 시각을 묻는다. 취소하면 하루 종일로 남는다
                  onChanged: (allDay) =>
                      allDay ? setState(() => _time = '') : _pickTime(),
                ),
                if (_time.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  ListTile(
                    key: const Key('plan-time'),
                    tileColor: theme.cardTheme.color,
                    shape: tileShape,
                    leading: const Icon(Icons.schedule),
                    title: Text(_time),
                    trailing: const Icon(Icons.expand_more),
                    onTap: _pickTime,
                  ),
                ],
                const SizedBox(height: 24),
                DropdownButtonFormField<String>(
                  key: const Key('plan-city'),
                  initialValue: _city,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: '도시 (날씨를 볼 곳)'),
                  items: [
                    DropdownMenuItem(
                      value: '',
                      child: Text('내 기본 도시 (${settings.homeCity.name})'),
                    ),
                    for (final c in cities)
                      DropdownMenuItem(value: c.name, child: Text(c.name)),
                  ],
                  onChanged: (v) => setState(() => _city = v ?? ''),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('plan-note'),
                  controller: _note,
                  decoration: const InputDecoration(
                    labelText: '메모',
                    hintText: '예: 많이 걷는 날',
                  ),
                  maxLines: 3,
                  validator: _validateNote,
                ),
                if (outfit.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text('정해 둔 코디', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  PlanOutfit(outfit),
                  if (_outfitMayNotSuit(settings)) ...[
                    const SizedBox(height: 8),
                    SwitchListTile(
                      key: const Key('plan-keep-outfit'),
                      tileColor: theme.cardTheme.color,
                      shape: tileShape,
                      title: const Text('이 코디 그대로 두기'),
                      subtitle: const Text(
                        '날짜나 종류, 도시가 바뀌어 안 맞을 수 있어요. 끄면 저장할 때 비워요.',
                      ),
                      value: _keepOutfit,
                      onChanged: (v) => setState(() => _keepOutfit = v),
                    ),
                  ],
                ],
                const SizedBox(height: 24),
                FilledButton.icon(
                  key: const Key('plan-save'),
                  onPressed: _busy ? null : _submit,
                  icon: _busy
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.check),
                  label: Text(_busy ? '처리 중…' : '저장'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 일정에 정해 둔 옷 그림. 옷장에서 지운 옷은 건너뛴다. (일정 화면과 같이 쓴다)
class PlanOutfit extends StatelessWidget {
  const PlanOutfit(this.ids, {super.key});

  final List<String> ids;

  @override
  Widget build(BuildContext context) {
    final byId = {
      for (final i in context.watch<ItemViewModel>().lastLoaded) i.id: i,
    };
    final items = <Item>[for (final id in ids) ?byId[id]];
    if (items.isEmpty) return const SizedBox.shrink();
    return Semantics(
      label: '정해 둔 코디: ${items.map((i) => i.name).join(', ')}',
      excludeSemantics: true,
      child: Wrap(
        spacing: 6,
        runSpacing: 6,
        children: [for (final i in items) ItemThumb(i, size: 40)],
      ),
    );
  }
}
