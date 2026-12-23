// 화면 — 일정 추가/수정 폼: 무엇을 · 언제 · 어디서. 종류가 그날 추천할 옷의 분위기를 정한다.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/catalog.dart';
import '../logic/dress.dart';
import '../models/item.dart';
import '../models/plan.dart';
import '../models/weather.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/plan_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../viewmodels/weather_view_model.dart';
import '../widgets/app_style.dart';
import '../widgets/collage.dart';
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

/// 종류마다 보여 줄 예시 옷 — 도감에서 가장 닮은 사진을 찾는다: (이름, 종류, 색, 두께)
const _samples = {
  '일상': [
    ('카멜 후드티', '상의', '#A9774B', 2),
    ('와이드 데님', '하의', '#4A5B70', 2),
    ('화이트 스니커즈', '신발', '#EDEDEA', 2),
  ],
  '학교·출근': [
    ('아이보리 니트', '상의', '#E6DAC6', 2),
    ('하운드투스 슬랙스', '하의', '#5A5650', 2),
    ('화이트 스니커즈', '신발', '#EDEDEA', 2),
  ],
  '발표·면접': [
    ('네이비 블레이저 자켓', '아우터', '#2A3849', 2),
    ('다크브라운 슬랙스', '하의', '#3A322E', 2),
    ('다크브라운 구두', '신발', '#3A2A22', 2),
  ],
  '데이트': [
    ('민트 가디건', '상의', '#B9D2C8', 2),
    ('블루그레이 치마', '하의', '#7D8996', 2),
    ('레오파드 플랫슈즈', '신발', '#8A6A4A', 1),
  ],
  '모임': [
    ('버건디 케이블 니트', '상의', '#6B2B38', 3),
    ('진청 데님', '하의', '#33435A', 2),
    ('핑크 스니커즈', '신발', '#D9A9B0', 2),
  ],
  '경조사': [
    ('블랙 숏 피코트', '아우터', '#121315', 3),
    ('다크브라운 슬랙스', '하의', '#3A322E', 2),
    ('골드 힐', '신발', '#B79A6A', 2),
  ],
  '운동': [
    ('그레이 맨투맨', '상의', '#A6A7A9', 2),
    ('더스티핑크 스웨트 팬츠', '하의', '#B08A8C', 2),
    ('블랙 러닝화', '신발', '#2A2B2E', 1),
  ],
  '여행': [
    ('블루 바람막이', '아우터', '#4D6780', 1),
    ('베이지 조거 팬츠', '하의', '#B9A88C', 2),
    ('베이지 볼캡', '포인트', '#C7B79C', 1),
  ],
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
  late String _dress = widget.initial?.dress ?? ''; // ''이면 드레스코드 없음
  late String _mood = widget.initial?.mood ?? ''; // ''이면 종류를 따른다
  // 목록에 없는 도시 이름이면 기본 도시로 본다 (드롭다운이 멈추지 않게)
  late String _city = cities.any((c) => c.name == widget.initial?.city)
      ? widget.initial!.city
      : '';
  bool _keepOutfit = false; // 조건이 바뀌어도 정해 둔 코디를 그대로 둘지
  bool _busy = false; // 저장 · 삭제 중
  bool _triedSubmit = false;
  // 도시 · 메모 칸을 펼쳤는지. 이미 적어 둔 것이 있으면 처음부터 보여 준다
  late bool _more =
      _city.isNotEmpty || _note.text.isNotEmpty || _dress.isNotEmpty;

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
            p.dress != _dress ||
            p.look != lookFor(_type, _mood) ||
            settings.cityOf(p.city).name != settings.cityOf(_city).name);
  }

  Future<void> _pickDate() async {
    final picked = await showModalBottomSheet<DateTime>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Paper.plain,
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
    setState(() {
      _triedSubmit = true;
      if (_validateNote(_note.text) != null) _more = true; // 접힌 칸의 오류도 보이게
    });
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
      nights: widget.initial?.nights ?? 1,
      packed: widget.initial?.packed ?? const [],
      dress: _dress,
      mood: _type == '운동' ? '' : _mood,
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
    final closet = {
      for (final i in context.watch<ItemViewModel>().lastLoaded) i.id,
    };
    // 정해 둔 옷이 남아 있으면 예시 대신 그 옷을 보여 준다
    final outfit = [
      for (final id in widget.initial?.outfit ?? const <String>[])
        if (closet.contains(id)) id,
    ];
    final side = sideOf(context);

    return PopScope(
      canPop: !_busy, // 저장이 끝나기 전에 나가 결과를 놓치지 않게
      child: Scaffold(
        backgroundColor: Paper.plain,
        appBar: AppBar(
          toolbarHeight: 52,
          title: Text(
            _isNew ? '일정 추가' : '일정 수정',
            style: theme.textTheme.titleSmall,
          ),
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
        bottomNavigationBar: _saveBar(side),
        body: Form(
          key: _formKey,
          autovalidateMode: _triedSubmit
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(side, 0, side, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                MediaQuery.withClampedTextScaling(
                  maxScaleFactor: 1.2, // 좁은 폰에서 낱말 가운데가 끊기지 않게
                  child: Semantics(
                    header: true,
                    child: Text(
                      '무슨 날이에요?',
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontSize: 36,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                _titleField(theme),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final t in planTypes.keys)
                      ChoiceChip(
                        // 누르는 자리를 칩 안에 담아 위아래 틈도 옆 틈과 같게 한다
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 13,
                        ),
                        avatar: Icon(planIcon(t), size: 18, color: inkColor),
                        label: Text(t, style: const TextStyle(height: 1.4)),
                        showCheckmark: false,
                        selected: _type == t,
                        // 종류를 바꾸면 옷차림도 그 종류를 따른다
                        onSelected: (_) => setState(() {
                          if (_type != t) _mood = '';
                          _type = t;
                        }),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                if (outfit.isEmpty)
                  _Sample(_type, _mood)
                else ...[
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 14),
                        child: PlanOutfit(outfit, size: 96),
                      ),
                      const StickerTag('정해 둔 코디', tilt: -4, light: true),
                    ],
                  ),
                  if (_outfitMayNotSuit(settings)) ...[
                    const SizedBox(height: 8),
                    SwitchListTile(
                      key: const Key('plan-keep-outfit'),
                      tileColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(22),
                      ),
                      title: const Text('이 코디 그대로 두기'),
                      subtitle: const Text(
                        '날짜나 종류, 옷차림이 바뀌어 안 맞을 수 있어요. 끄면 저장할 때 비워요.',
                      ),
                      value: _keepOutfit,
                      onChanged: (v) => setState(() => _keepOutfit = v),
                    ),
                  ],
                ],
                const SizedBox(height: 4),
                if (_type == '운동')
                  Text('운동하기 편한 옷을 추천해요', style: small)
                else ...[
                  Text('옷차림', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final m in planMoods.keys)
                        ChoiceChip(
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 13,
                          ),
                          label: Text(m, style: const TextStyle(height: 1.4)),
                          showCheckmark: false,
                          // 고르기 전에는 종류에 맞는 옷차림이 켜져 있다
                          selected: planMoods[m] == lookFor(_type, _mood),
                          onSelected: (_) => setState(() => _mood = m),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                _when(theme),
                const SizedBox(height: 4),
                _moreButton(theme),
                Visibility(
                  visible: _more,
                  maintainState: true, // 접어도 적은 글과 입력 검증이 남는다
                  child: _moreFields(settings),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 제목 — 칸 대신 종이에 바로 크게 적는다. 밑줄 하나로 적는 곳임을 알린다
  Widget _titleField(ThemeData theme) {
    const line = UnderlineInputBorder(
      borderSide: BorderSide(color: inkColor, width: 2),
    );
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.4,
      child: TextFormField(
        key: const Key('plan-title'),
        controller: _title,
        focusNode: _titleFocus,
        style: theme.textTheme.headlineMedium?.copyWith(fontSize: 28),
        decoration: InputDecoration(
          hint: Text(
            '예: 기말 발표',
            semanticsLabel: '제목, 꼭 적어 주세요. 예: 기말 발표',
            maxLines: 1,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontSize: 28,
              fontWeight: FontWeight.w500,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          filled: false,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          border: line,
          enabledBorder: line,
          focusedBorder: line,
        ),
        validator: _validateTitle,
      ),
    );
  }

  /// 날짜와 시각은 한 가지 답이라 한 종이에 모은다
  Widget _when(ThemeData theme) => Material(
    color: Colors.white,
    borderRadius: BorderRadius.circular(22),
    clipBehavior: Clip.antiAlias,
    child: Column(
      children: [
        ListTile(
          key: const Key('plan-date'),
          contentPadding: const EdgeInsets.fromLTRB(18, 2, 16, 0),
          title: Text(
            '${_date.year}년 ${dayLabel(_date)}',
            style: theme.textTheme.titleMedium,
          ),
          trailing: const Icon(Icons.expand_more),
          onTap: _pickDate,
        ),
        if (_time.isNotEmpty)
          ListTile(
            key: const Key('plan-time'),
            contentPadding: const EdgeInsets.fromLTRB(18, 0, 16, 0),
            title: Text(_time, style: theme.textTheme.headlineMedium),
            trailing: const Icon(Icons.expand_more),
            onTap: _pickTime,
          ),
        SwitchListTile(
          key: const Key('plan-all-day'),
          contentPadding: const EdgeInsets.fromLTRB(18, 0, 12, 2),
          title: const Text('하루 종일'),
          value: _time.isEmpty,
          // 끄면 바로 시각을 묻는다. 취소하면 하루 종일로 남는다
          onChanged: (allDay) =>
              allDay ? setState(() => _time = '') : _pickTime(),
        ),
      ],
    ),
  );

  Widget _moreButton(ThemeData theme) => Semantics(
    button: true,
    expanded: _more,
    child: InkWell(
      key: const Key('plan-more'),
      borderRadius: BorderRadius.circular(12),
      onTap: () => setState(() => _more = !_more),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Row(
          children: [
            Text('더 적기', style: theme.textTheme.titleMedium),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '드레스코드 · 도시 · 메모',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            Icon(_more ? Icons.expand_less : Icons.expand_more),
          ],
        ),
      ),
    ),
  );

  Widget _moreFields(SettingsViewModel settings) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text('드레스코드', style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 8),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final d in dressCodes.keys)
            ChoiceChip(
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
              label: Text(d, style: const TextStyle(height: 1.4)),
              selected: _dress == d,
              // 다시 누르면 없던 일로
              onSelected: (on) => setState(() => _dress = on ? d : ''),
            ),
        ],
      ),
      const SizedBox(height: 16),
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
      const SizedBox(height: 10),
      TextFormField(
        key: const Key('plan-note'),
        controller: _note,
        decoration: const InputDecoration(
          labelText: '메모',
          alignLabelWithHint: true, // 라벨을 첫 줄에 맞춘다
          hintText: '예: 많이 걷는 날',
        ),
        maxLines: 3,
        validator: _validateNote,
      ),
    ],
  );

  /// 저장은 늘 화면 아래에 있고, 글자판이 올라오면 그 위로 따라온다
  Widget _saveBar(double side) => SafeArea(
    minimum: const EdgeInsets.only(bottom: 12),
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        side,
        8,
        side,
        MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: FilledButton.icon(
        key: const Key('plan-save'),
        style: FilledButton.styleFrom(minimumSize: const Size(64, 56)),
        onPressed: _busy ? null : _submit,
        icon: _busy
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.check),
        label: Text(_busy ? '처리 중…' : '저장'),
      ),
    ),
  );
}

/// 그 종류에 어울리는 옷 세 벌 — 도감의 사진이라 '예시'라고 적는다
class _Sample extends StatelessWidget {
  const _Sample(this.type, this.mood);

  final String type;
  final String mood;

  /// 옷차림을 종류와 다르게 골랐으면 그 옷차림을 대표하는 종류의 옷을 보여 준다
  String get _shown => lookFor(type, mood) == planTypes[type]
      ? type
      : switch (planMoods[mood]) {
          '포멀' => '발표·면접',
          '단정' => '데이트',
          _ => '모임',
        };

  @override
  Widget build(BuildContext context) {
    final items = [
      for (final (name, category, hex, warmth)
          in _samples[_shown] ?? _samples['일상']!)
        ?catalogMatch(
          Item(
            id: '',
            name: name,
            category: category,
            hex: hex,
            warmth: warmth,
            look: planTypes[_shown]!,
          ),
        ),
    ];
    return ExcludeSemantics(
      child: SizedBox(
        height: 132,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (final (n, i) in items.indexed)
              Positioned(
                left: const [0.0, 96.0, 196.0][n],
                top: const [6.0, 0.0, 40.0][n],
                width: const [124.0, 118.0, 92.0][n],
                height: const [120.0, 130.0, 88.0][n],
                child: Tilted(
                  const [-6.0, 4.0, -8.0][n],
                  child: ItemPicture(i),
                ),
              ),
            const Positioned(
              left: 236,
              top: 8,
              child: StickerTag('예시', tilt: 5, light: true),
            ),
          ],
        ),
      ),
    );
  }
}

/// 일정에 정해 둔 옷 그림. 옷장에서 지운 옷은 건너뛴다. (일정 화면과 같이 쓴다)
class PlanOutfit extends StatelessWidget {
  const PlanOutfit(this.ids, {super.key, this.size = 60});

  final List<String> ids;
  final double size;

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
      // 한 줄에 다 들어오게, 자리가 모자라면 모두 같은 만큼 줄인다
      child: LayoutBuilder(
        builder: (context, box) {
          const gap = 6.0;
          final all = items.fold(0.0, (n, i) => n + bodyScale(i)) * size;
          final room = box.maxWidth - gap * (items.length - 1);
          final fit = math.min(1.0, room / all);
          return SizedBox(
            height: size,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final (n, i) in items.indexed) ...[
                  if (n > 0) const SizedBox(width: gap),
                  Tilted(
                    n.isEven ? -5 : 5,
                    child: ItemThumb(i, size: bodyScale(i) * size * fit),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}
