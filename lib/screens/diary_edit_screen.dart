// 화면 — 일기 꾸미기: 전신 사진을 오려 붙이고, 그날 입은 옷 스티커를 옮기고, 종이에 바로 글을 쓴다.
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/photo_picker.dart';
import '../models/diary.dart';
import '../models/item.dart';
import '../models/plan.dart';
import '../viewmodels/diary_view_model.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/plan_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../viewmodels/weather_view_model.dart';
import '../widgets/app_style.dart';
import '../widgets/collage.dart';
import '../widgets/diary_page.dart';
import '../widgets/garment.dart';
import '../widgets/paper_bits.dart' show keepWords;
import '../widgets/state_views.dart';
import 'diary_screen.dart' show diaryMaxWidth;

/// 사진을 받을 때의 긴 변 — 전신은 쪽을 가득 채우니 옷 사진보다 크게 받는다
const _photoSide = 1200;

/// 저장하면 저장한 일기를 돌려주고 닫힌다.
/// StatefulWidget: 한 번 연 꾸미기는 뒤에서 다시 읽다 실패해도 닫지 않는다 (쓰던 글을 지킨다).
class DiaryEditScreen extends StatefulWidget {
  const DiaryEditScreen({super.key, required this.day});

  /// 이날의 일기가 있으면 고치고, 없으면 새로 쓴다
  final DateTime day;

  @override
  State<DiaryEditScreen> createState() => _DiaryEditScreenState();
}

class _DiaryEditScreenState extends State<DiaryEditScreen> {
  bool _opened = false;

  @override
  Widget build(BuildContext context) {
    final vm = context.read<DiaryViewModel>();
    // 이미 적은 날인지 알아야 하므로 일기를 다 읽은 뒤에 연다
    return ListenableBuilder(
      listenable: vm,
      builder: (context, _) => FutureBuilder<List<DiaryEntry>>(
        future: vm.entriesFuture,
        builder: (context, snapshot) {
          _opened = _opened || snapshot.hasData || vm.entries.isNotEmpty;
          if (_opened) return _DiaryEditor(widget.day);
          return Scaffold(
            appBar: AppBar(toolbarHeight: 52),
            body: snapshot.hasError
                ? ErrorView(message: '${snapshot.error}', onRetry: vm.load)
                : const LoadingView(label: '일기장을 펼치는 중…'),
          );
        },
      ),
    );
  }
}

/// StatefulWidget: 꾸미는 중인 한 장과 입력 칸은 이 화면이 만들고 치운다.
class _DiaryEditor extends StatefulWidget {
  const _DiaryEditor(this.day);

  final DateTime day;

  @override
  State<_DiaryEditor> createState() => _DiaryEditorState();
}

class _DiaryEditorState extends State<_DiaryEditor> {
  late final DiaryEditor _edit;
  late final _title = TextEditingController(text: _edit.entry.title);
  late final _text = TextEditingController(text: _edit.entry.text);
  final _canvas = GlobalKey();
  bool _papers = false; // 종이 색 고르기가 열려 있는지
  bool _picking = false; // 카메라 · 사진첩이 열려 있는 중

  // 새 일기에 저절로 채운 것 (날을 바꾸면 다시 채운다)
  bool _gotWeather = false, _gotPlan = false;

  @override
  void initState() {
    super.initState();
    final vm = context.read<DiaryViewModel>();
    final old = vm.entryOn(widget.day);
    _edit = DiaryEditor(
      vm,
      old ?? DiaryEntry(id: '', date: dayOf(widget.day)),
      isNew: old == null,
      slot: old == null && canChoosePhoto,
    )..addListener(_changed);
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_edit.isNew) return;
    // 날씨 · 일정 · 옷장이 늦게 도착해도 그때 채운다
    context.watch<WeatherViewModel>();
    context.watch<PlanViewModel>();
    context.watch<ItemViewModel>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _fill();
    });
  }

  /// 그날의 일정 · 입기로 한 옷 · 예보를 붙인다. 평년 기온은 진짜 날씨가 아니라 적지 않는다
  void _fill() {
    if (_gotWeather && _gotPlan) return;
    final day = _edit.entry.date;
    final plans = context.read<PlanViewModel>().plansOn(day);
    final plan =
        plans.where((p) => p.outfit.isNotEmpty).firstOrNull ??
        plans.firstOrNull;
    final settings = context.read<SettingsViewModel>();
    final closet = {
      for (final i in context.read<ItemViewModel>().lastLoaded) i.id: i,
    };
    // 입기로 한 옷이 있는데 옷장이 아직이면 옷장을 기다린다
    if (!_gotPlan &&
        plan != null &&
        (plan.outfit.isEmpty || closet.isNotEmpty)) {
      _gotPlan = true;
      if (plan.city.isNotEmpty) _gotWeather = false; // 그 도시의 날씨로 다시 적는다
      _edit.prefill(
        plan: plan.title == '일상' ? '' : plan.title, // 저절로 만든 일정의 이름
        clothes: [for (final id in plan.outfit) ?closet[id]],
      );
    }
    if (!_gotWeather) {
      final city = settings.cityOf(plan?.city ?? '');
      final w = DiaryWeather.of(
        context.read<WeatherViewModel>().day(city, day),
        city.name,
      );
      if (w != null) {
        _gotWeather = true;
        _edit.prefill(weather: w);
      }
    }
  }

  @override
  void dispose() {
    _edit.dispose();
    _title.dispose();
    _text.dispose();
    super.dispose();
  }

  void _say(String s) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(s)));
  }

  Future<void> _pick({required bool camera}) async {
    if (_picking) return;
    _picking = true;
    try {
      final photo = await pickPhoto(camera: camera, maxSide: _photoSide);
      if (photo != null && mounted) unawaited(_edit.usePhoto(photo));
    } on PlatformException catch (e) {
      if (mounted) _say(e.message ?? '사진을 가져오지 못했어요.');
    } catch (_) {
      if (mounted) _say('사진을 가져오지 못했어요. 다시 시도해 주세요.');
    } finally {
      _picking = false;
    }
  }

  Future<void> _pickDate() async {
    final vm = context.read<DiaryViewModel>();
    final day = await showDatePicker(
      context: context,
      initialDate: _edit.entry.date,
      firstDate: DateTime(vm.today.year - 5),
      lastDate: vm.today.isAfter(_edit.entry.date)
          ? vm.today
          : _edit.entry.date,
      selectableDayPredicate: (d) => vm.entryOn(d) == null,
      helpText: '언제 입은 옷인가요?',
      cancelText: '취소',
      confirmText: '고르기',
    );
    if (day == null || !mounted || dayKey(day) == dayKey(_edit.entry.date)) {
      return;
    }
    _gotWeather = _gotPlan = false;
    _edit.setDate(day);
    _fill();
  }

  Future<void> _save() async {
    if (_edit.shown.isBlank) {
      return _say('사진이나 글, 옷 중 하나는 붙여 주세요.');
    }
    FocusScope.of(context).unfocus();
    final navigator = Navigator.of(context), mine = ModalRoute.of(context);
    try {
      final saved = await _edit.save();
      if (saved == null || !mounted) return;
      // 그사이 위에 열린 창이 있으면 그것부터 닫는다
      navigator
        ..popUntil((r) => r == mine)
        ..pop(saved);
    } catch (e) {
      if (!mounted) return;
      _say(diaryError(e, '저장하지 못했어요. 쓴 내용은 그대로 있으니 다시 눌러 주세요.'));
    }
  }

  Future<void> _leave(bool didPop, Object? _) async {
    if (didPop || _edit.saving) return;
    final navigator = Navigator.of(context);
    const ask = '저장하지 않고 나갈까요?';
    final go = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          keepWords(ask),
          semanticsLabel: ask,
          style: const TextStyle(letterSpacing: 0),
        ),
        content: const Text('방금 꾸민 내용은 남지 않아요.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('나가기'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('계속 꾸미기'),
          ),
        ],
      ),
    );
    if (go == true && mounted) navigator.pop();
  }

  @override
  Widget build(BuildContext context) {
    final entry = _edit.shown;
    final paper = paperOf(entry);
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    return PopScope<DiaryEntry>(
      canPop: !_edit.saving && !_edit.dirty && !_edit.cutting,
      onPopInvokedWithResult: _leave,
      child: Scaffold(
        backgroundColor: paper.color,
        appBar: AppBar(
          toolbarHeight: 56,
          foregroundColor: paper.ink,
          systemOverlayStyle: paper.statusBar,
          leading: IconButton(
            tooltip: '닫기',
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          actions: [
            IconButton(
              key: const Key('diary-undo'),
              tooltip: '되돌리기',
              color: paper.ink,
              disabledColor: paper.ink.withValues(alpha: 0.32),
              icon: const Icon(Icons.undo),
              onPressed: _edit.canUndo && !_edit.saving ? _edit.undo : null,
            ),
            const SizedBox(width: 4),
            _saveButton(paper),
            const SizedBox(width: 12),
          ],
        ),
        // 저장하는 동안에는 종이도 도구도 건드리지 못하게 한다 (화면 읽기의 동작도 막힌다)
        body: AbsorbPointer(
          absorbing: _edit.saving,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: diaryMaxWidth,
                      ),
                      child: DiarySheet(paper, child: _page(entry, paper)),
                    ),
                  ),
                ),
              ),
              // 글을 쓰는 동안에는 종이를 넓게 쓴다
              if (!typing) _panel(entry, paper),
            ],
          ),
        ),
      ),
    );
  }

  Widget _saveButton(DiaryPaper paper) => FilledButton(
    key: const Key('diary-save'),
    style: FilledButton.styleFrom(
      minimumSize: const Size(72, 44),
      backgroundColor: paper.ink,
      foregroundColor: paper.isDark ? inkColor : Colors.white,
    ),
    onPressed: _edit.saving || _edit.cutting ? null : _save,
    child: _edit.saving
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              semanticsLabel: '저장하는 중',
            ),
          )
        : const Text('저장'),
  );

  // ── 종이 ──

  Widget _page(DiaryEntry entry, DiaryPaper paper) {
    final closet = {
      for (final i in context.read<ItemViewModel>().lastLoaded) i.id: i,
    };
    InputDecoration bare(String hint) => InputDecoration.collapsed(
      hintText: hint,
      filled: false,
      hintStyle: TextStyle(color: paper.soft),
    );
    return RawGestureDetector(
      key: _canvas,
      behavior: HitTestBehavior.translucent,
      gestures: {
        _GrabRecognizer: GestureRecognizerFactoryWithHandlers<_GrabRecognizer>(
          _GrabRecognizer.new,
          (g) => g
            ..grabs = _grabs
            ..dragStartBehavior = DragStartBehavior.down
            ..onStart = _grab
            ..onUpdate = _drag
            ..onAllUp = _release,
        ),
      },
      child: GestureDetector(
        // 빈 종이를 누르면 고르기를 푼다
        behavior: HitTestBehavior.translucent,
        excludeFromSemantics: true,
        onTap: () {
          FocusScope.of(context).unfocus();
          _edit.select(null);
        },
        child: Stack(
          children: [
            DiaryPage(
              entry,
              closet: closet,
              year: context.read<DiaryViewModel>().today.year,
              busy: _edit.cutting,
              pop: true,
              selected: _edit.selected,
              wordsFrom: _edit.dragFrom,
              titleHint: '한 줄 제목',
              bodyHint: '오늘 이 옷, 어땠나요?',
              onDate: _edit.isNew && !_edit.cutting ? _pickDate : null,
              stickerSemantics: _semantics,
              titleField: (style) => _named(
                // 비어 있을 때는 안내 글이 같은 말을 하므로 두 번 읽지 않게 한다
                _edit.entry.title.isEmpty ? null : '한 줄 제목',
                TextField(
                  key: const Key('diary-title'),
                  readOnly: _edit.saving,
                  controller: _title,
                  style: style,
                  cursorColor: paper.ink,
                  maxLines: null,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    LengthLimitingTextInputFormatter(40),
                    FilteringTextInputFormatter.singleLineFormatter,
                  ],
                  decoration: bare('한 줄 제목'),
                  onChanged: _edit.setTitle,
                ),
              ),
              bodyField: (style) => _named(
                '일기',
                TextField(
                  key: const Key('diary-text'),
                  readOnly: _edit.saving,
                  controller: _text,
                  style: style,
                  cursorColor: paper.ink,
                  maxLines: null,
                  keyboardType: TextInputType.multiline,
                  decoration: bare('오늘 이 옷, 어땠나요?'),
                  onChanged: _edit.setText,
                ),
              ),
            ),
            if (_edit.cutting)
              Positioned.fill(
                child: Align(
                  alignment: const Alignment(0.62, 0),
                  child: _CuttingTag(onStop: _edit.cancelCut),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// 글을 쓰면 안내 글(hint)이 사라진다 → 화면 읽기가 어느 칸인지 계속 말해 주게 이름을 붙인다
  Widget _named(String? name, Widget field) => MergeSemantics(
    child: Semantics(label: name, child: field),
  );

  Widget _semantics(String key, String label, Widget child) {
    if (key == figureKey && _edit.shown.photo.isEmpty) {
      // 빈 사진 자리 — 끌지 않고, 누르면 사진을 고른다
      void pick() => _pick(camera: canTakePhoto);
      return Semantics(
        button: true,
        label: label,
        hint: canTakePhoto ? '전신 사진 찍기' : '사진 선택',
        excludeSemantics: true,
        onTap: pick,
        child: GestureDetector(
          key: const Key('diary-slot'),
          behavior: HitTestBehavior.opaque,
          onTap: pick,
          child: child,
        ),
      );
    }
    CustomSemanticsAction to(String way) =>
        CustomSemanticsAction(label: '$way으로 옮기기');
    return Semantics(
      key: ValueKey('sticker-$key'),
      button: true,
      selected: key == _edit.selected,
      label: '$label 스티커',
      hint: '고르면 아래에서 크기와 각도를 바꿀 수 있어요',
      excludeSemantics: true,
      onTap: () => _edit.select(key == _edit.selected ? null : key),
      customSemanticsActions: {
        to('왼쪽'): () => _edit.nudge(key: key, dx: -0.05),
        to('오른쪽'): () => _edit.nudge(key: key, dx: 0.05),
        const CustomSemanticsAction(label: '위로 옮기기'): () =>
            _edit.nudge(key: key, dy: -0.04),
        const CustomSemanticsAction(label: '아래로 옮기기'): () =>
            _edit.nudge(key: key, dy: 0.04),
      },
      child: child,
    );
  }

  // ── 스티커 끌기 · 두 손가락으로 크기와 각도 ──

  double get _pageWidth => (_canvas.currentContext!.size!).width;

  /// 그 자리에 있는 스티커들, 맨 위부터. 기울기를 거꾸로 돌려 상자 안인지 본다
  List<String> _keysAt(Offset global) {
    if (_edit.saving || _edit.cutting) return const [];
    final box = _canvas.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return const [];
    final at = box.globalToLocal(global), w = box.size.width;
    final entry = _edit.entry;
    final places = entry.allPlaces.entries.toList()
      ..sort((a, b) => b.value.z.compareTo(a.value.z));
    bool hit(String key, DiaryPlace p) {
      if (key == figureKey && entry.photo.isEmpty) return false; // 빈 사진 자리
      final (sw, sh) = p.sizeOf(entry.ratioOf(key));
      final d = Offset(at.dx - p.x * w, at.dy - p.y * w * diaryRatio);
      final r = -p.rotation * math.pi / 180;
      final (c, s) = (math.cos(r), math.sin(r));
      final x = d.dx * c - d.dy * s, y = d.dx * s + d.dy * c;
      // 작은 스티커도 44px은 잡히게
      return x.abs() <= math.max(22, sw * w * 0.45) &&
          y.abs() <= math.max(22, sh * w * 0.47);
    }

    return [
      for (final MapEntry(:key, :value) in places)
        if (hit(key, value)) key,
    ];
  }

  String? _key; // 끌면 움직일 스티커
  String? _top; // 떼기만 하면 고를 스티커
  bool _moved = false;
  DiaryPlace? _from; // 잡았을 때의 자리
  Offset _grabbed = Offset.zero;

  /// 고른 스티커는 다른 것 밑에 있어도 먼저 끌리고, 누르기만 하면 맨 위의 것을 고른다
  bool _grabs(Offset at) {
    final keys = _keysAt(at);
    _top = keys.firstOrNull;
    _key = keys.contains(_edit.selected) ? _edit.selected : _top;
    return _key != null;
  }

  void _grab(ScaleStartDetails d) {
    // 둘째 손가락이 닿거나 떨어질 때마다 다시 불린다 → 처음 잡은 스티커를 이어 간다
    final key = _key;
    if (key == null) return;
    FocusScope.of(context).unfocus();
    if (_edit.dragFrom == null) {
      _moved = false;
      _edit.startDrag(key);
    }
    _from = _edit.entry.allPlaces[key];
    _grabbed = d.focalPoint;
  }

  void _drag(ScaleUpdateDetails d) {
    final from = _from;
    if (from == null) return;
    final moved = d.focalPoint - _grabbed;
    // 누를 때의 작은 손떨림은 옮긴 것으로 치지 않는다
    if (!_moved &&
        moved.distance < 4 &&
        (d.scale - 1).abs() < 0.02 &&
        d.rotation.abs() < 0.02) {
      return;
    }
    _moved = true;
    final w = _pageWidth;
    _edit.dragTo(
      from.copyWith(
        x: from.x + moved.dx / w,
        y: from.y + moved.dy / (w * diaryRatio),
        scale: from.scale * d.scale,
        rotation: from.rotation + d.rotation * 180 / math.pi,
      ),
    );
  }

  /// 마지막 손가락까지 떨어졌다
  void _release() {
    if (_edit.dragFrom == null) return;
    if (!_moved) _edit.select(_top);
    _from = null;
    _edit.endDrag();
  }

  // ── 아래 도구 ──

  Widget _panel(DiaryEntry entry, DiaryPaper paper) {
    final small = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: paper.soft);
    final noPhoto = entry.photo.isEmpty; // 오리는 중이면 이미 사진이 있다
    final picked = _edit.selected != null;
    final privacy = canChoosePhoto
        ? '사진은 내 기기와 내 서버에만 저장하고, 다른 곳에 보내지 않아요.'
        : '사진은 폰이나 웹에서 붙일 수 있어요. 글과 옷은 여기서도 적을 수 있어요.';
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 12),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: diaryMaxWidth),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_edit.notice != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        keepWords(_edit.notice!),
                        semanticsLabel: _edit.notice,
                        textAlign: TextAlign.center,
                        style: small,
                      ),
                    ),
                  ),
                // 종이 색을 고르는 동안에는 사진 단추 자리를 색이 대신 쓴다
                if (noPhoto && !picked && !_papers) ...[
                  _photoButtons(),
                  const SizedBox(height: 6),
                  Text(
                    keepWords(privacy),
                    semanticsLabel: privacy,
                    textAlign: TextAlign.center,
                    style: small,
                  ),
                  const SizedBox(height: 8),
                ],
                if (_papers && !picked) ...[
                  _PaperRow(entry.paper, onPick: _edit.setPaper),
                  const SizedBox(height: 8),
                ],
                _Bar(picked ? _stickerTools() : _pageTools(entry)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _photoButtons() {
    final dark = paperOf(_edit.shown).isDark;
    final (ink, paper) = dark
        ? (Colors.white, inkColor)
        : (inkColor, Colors.white);
    Widget button(
      String key,
      IconData icon,
      String label, {
      required bool camera,
      required bool main,
    }) => FilledButton.icon(
      key: Key(key),
      style: FilledButton.styleFrom(
        backgroundColor: main ? ink : Colors.white,
        foregroundColor: main ? paper : inkColor,
        padding: const EdgeInsets.symmetric(horizontal: 14),
      ),
      onPressed: () => _pick(camera: camera),
      icon: Icon(icon),
      // 글자를 키운 좁은 폰에서도 한 줄에 둘 다 들어가게 줄인다
      label: FittedBox(fit: BoxFit.scaleDown, child: Text(label)),
    );
    return Row(
      children: [
        if (canTakePhoto) ...[
          Expanded(
            flex: 3,
            child: button(
              'diary-camera',
              Icons.photo_camera_outlined,
              '전신 사진 찍기',
              camera: true,
              main: true,
            ),
          ),
          const SizedBox(width: 8),
        ],
        if (canChoosePhoto)
          Expanded(
            flex: 2,
            child: button(
              'diary-gallery',
              Icons.photo_library_outlined,
              '사진 선택',
              camera: false,
              main: !canTakePhoto,
            ),
          ),
      ],
    );
  }

  List<Widget> _pageTools(DiaryEntry entry) => [
    if (entry.photo.isNotEmpty)
      _Tool(Icons.person_outline, '내 사진', _edit.cutting ? null : _photoSheet),
    if (_edit.entry.slot && !_edit.cutting)
      _Tool(Icons.person_off_outlined, '사진 없이', _edit.dropSlot),
    _Tool(Icons.checkroom_outlined, '입은 옷', _clothesSheet),
    _Tool(
      Icons.auto_awesome_mosaic_outlined,
      '배치 바꾸기',
      _edit.canShuffle && !_edit.cutting ? _edit.nextLayout : null,
    ),
    _Tool(
      Icons.palette_outlined,
      '종이 색',
      () => setState(() => _papers = !_papers),
      on: _papers,
    ),
  ];

  List<Widget> _stickerTools() => [
    _Tool(Icons.remove, '작게', () => _edit.nudge(grow: 1 / 1.12)),
    _Tool(Icons.add, '크게', () => _edit.nudge(grow: 1.12)),
    _Tool(
      Icons.rotate_left,
      '돌리기',
      () => _edit.nudge(turn: -7),
      say: '왼쪽으로 돌리기',
    ),
    _Tool(
      Icons.rotate_right,
      '돌리기',
      () => _edit.nudge(turn: 7),
      say: '오른쪽으로 돌리기',
    ),
    _Tool(Icons.flip_to_front, '맨 앞으로', _edit.toFront),
    _Tool(Icons.close, '빼기', _edit.removeSelected),
  ];

  Future<void> _photoSheet() async {
    void go(VoidCallback f) {
      Navigator.of(context).pop();
      f();
    }

    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_edit.canToggle)
              ListTile(
                key: const Key('diary-toggle'),
                leading: Icon(
                  _edit.showsSticker ? Icons.crop_portrait : Icons.content_cut,
                ),
                title: Text(_edit.showsSticker ? '원본 사진으로 붙이기' : '나만 오려서 붙이기'),
                onTap: () => go(_edit.toggleSticker),
              ),
            if (canTakePhoto)
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('다시 찍기'),
                onTap: () => go(() => _pick(camera: true)),
              ),
            if (canChoosePhoto)
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('다른 사진 선택'),
                onTap: () => go(() => _pick(camera: false)),
              ),
            ListTile(
              leading: const Icon(Icons.close),
              title: const Text('사진 빼기'),
              onTap: () => go(_edit.removePhoto),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _clothesSheet() async {
    final picked = await showModalBottomSheet<List<Item>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ClothesSheet(_edit.entry.clothes),
    );
    if (picked != null && mounted) _edit.setClothes(picked);
  }
}

/// 스티커를 누른 손가락은 바로 붙잡고(스크롤보다 먼저), 빈 종이는 스크롤에 맡긴다.
/// 한 손가락이 스티커를 잡은 뒤에는 둘째 손가락이 종이 어디에 닿아도 크기 · 각도를 바꾼다
class _GrabRecognizer extends ScaleGestureRecognizer {
  bool Function(Offset global)? grabs;

  /// 손가락이 모두 떨어졌을 때. onEnd는 손가락 하나가 남아 있을 때만 불리기도 해서 믿지 않는다
  VoidCallback? onAllUp;
  int _held = 0;

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      super.isPointerAllowed(event) &&
      (_held > 0 || (grabs?.call(event.position) ?? false));

  @override
  void addAllowedPointer(PointerDownEvent event) {
    _held++;
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }

  @override
  void didStopTrackingLastPointer(int pointer) {
    _held = 0;
    super.didStopTrackingLastPointer(pointer);
    onAllUp?.call();
  }
}

/// '나만 오리는 중…' — 기다리기 싫으면 그만둘 수 있다
class _CuttingTag extends StatelessWidget {
  const _CuttingTag({required this.onStop});

  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const SizedBox.square(
        dimension: 26,
        child: CircularProgressIndicator(strokeWidth: 3),
      ),
      const SizedBox(height: 10),
      Semantics(
        liveRegion: true,
        child: const StickerTag('나만 오리는 중…', icon: Icons.content_cut, tilt: -3),
      ),
      const SizedBox(height: 6),
      FilledButton(
        key: const Key('diary-stop'),
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 44),
          backgroundColor: Colors.white,
          foregroundColor: inkColor,
        ),
        onPressed: onStop,
        child: const Text('그만두기'),
      ),
    ],
  );
}

/// 아래에 떠 있는 흰 알약 (앱의 아래 탭과 같은 모양)
class _Bar extends StatelessWidget {
  const _Bar(this.tools);

  final List<Widget> tools;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(32),
      boxShadow: const [
        BoxShadow(
          color: Color(0x2422252C),
          blurRadius: 20,
          offset: Offset(0, 6),
        ),
      ],
    ),
    child: Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(children: [for (final t in tools) Expanded(child: t)]),
      ),
    ),
  );
}

class _Tool extends StatelessWidget {
  const _Tool(this.icon, this.label, this.onTap, {this.on, this.say});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool? on; // 켜고 끄는 단추면 지금 상태
  final String? say; // 화면 읽기에 들려줄 이름 (보이는 이름이 짧을 때)

  @override
  Widget build(BuildContext context) {
    final color = onTap == null
        ? Theme.of(context).colorScheme.outline
        : inkColor;
    return Semantics(
      button: true,
      enabled: onTap != null,
      toggled: on,
      label: say ?? label,
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 52, minWidth: 44),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 22, color: color),
              const SizedBox(height: 3),
              // 칸이 좁으니 넘치면 줄인다 (이름은 화면 읽기에도 그대로 들린다)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  maxLines: 1,
                  textScaler: MediaQuery.textScalerOf(
                    context,
                  ).clamp(maxScaleFactor: 1.4),
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 종이 색 여섯 가지
class _PaperRow extends StatelessWidget {
  const _PaperRow(this.now, {required this.onPick});

  final String now;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) => _Bar([
    for (final MapEntry(key: name, value: p) in diaryPapers.entries)
      Semantics(
        button: true,
        selected: name == now,
        label: '${p.label} 종이',
        excludeSemantics: true,
        onTap: () => onPick(name),
        child: InkWell(
          key: Key('paper-$name'),
          customBorder: const CircleBorder(),
          onTap: () => onPick(name),
          child: SizedBox(
            height: 46,
            child: Center(
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: p.color,
                  shape: BoxShape.circle,
                  border: swatchBorder,
                ),
                child: name == now
                    ? Icon(Icons.check, size: 18, color: p.ink)
                    : null,
              ),
            ),
          ),
        ),
      ),
  ]);
}

/// 옷장에서 입은 옷 고르기. StatefulWidget: 고르는 동안의 체크는 이 창만 쓴다.
class _ClothesSheet extends StatefulWidget {
  const _ClothesSheet(this.now);

  final List<DiaryCloth> now;

  @override
  State<_ClothesSheet> createState() => _ClothesSheetState();
}

class _ClothesSheetState extends State<_ClothesSheet> {
  // 옷장에서 지운 옷도 일기에는 남아 있을 수 있어 함께 들고 있는다
  late final _picked = {for (final c in widget.now) c.id: c.item};

  @override
  Widget build(BuildContext context) => SafeArea(
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.78,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 16, 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '이날 입은 옷',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                FilledButton(
                  key: const Key('clothes-done'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(64, 46),
                  ),
                  onPressed: () =>
                      Navigator.of(context).pop([..._picked.values]),
                  child: Text(
                    _picked.isEmpty ? '완료' : '${_picked.length}벌 붙이기',
                  ),
                ),
              ],
            ),
          ),
          Flexible(child: ItemsLoader(builder: _grid)),
        ],
      ),
    ),
  );

  Widget _grid(List<Item> closet) {
    if (closet.isEmpty) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(24, 16, 24, 40),
        child: Text(
          '아직 옷장에 옷이 없어요.\n옷장 탭에서 옷을 넣으면 여기서 붙일 수 있어요.',
          textAlign: TextAlign.center,
        ),
      );
    }
    final order = itemCategories.indexOf;
    final items = [...closet]
      ..sort((a, b) => order(a.category).compareTo(order(b.category)));
    return GridView.builder(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 104,
        mainAxisSpacing: 8,
        crossAxisSpacing: 8,
      ),
      itemCount: items.length,
      itemBuilder: (context, n) {
        final i = items[n];
        final on = _picked.containsKey(i.id);
        void toggle() =>
            setState(() => on ? _picked.remove(i.id) : _picked[i.id] = i);
        return Semantics(
          button: true,
          selected: on,
          label: '${i.category} ${i.name}',
          excludeSemantics: true,
          onTap: toggle,
          child: InkWell(
            key: Key('cloth-${i.id}'),
            borderRadius: BorderRadius.circular(18),
            onTap: toggle,
            child: Ink(
              decoration: BoxDecoration(
                color: Paper.mist,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: on ? inkColor : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: ItemPicture(i, radius: 10),
                  ),
                  if (on)
                    const Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: EdgeInsets.all(5),
                        child: CircleAvatar(
                          radius: 10,
                          backgroundColor: inkColor,
                          child: Icon(
                            Icons.check,
                            size: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
