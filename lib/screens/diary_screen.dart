// 화면 — 코디 일기: 하루 한 장을 책처럼 넘겨 보고, 한 달 치를 작은 쪽으로 모아 본다.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/diary.dart';
import '../models/item.dart';
import '../models/plan.dart';
import '../viewmodels/diary_view_model.dart';
import '../viewmodels/item_view_model.dart';
import '../widgets/app_drawer.dart';
import '../widgets/app_style.dart';
import '../widgets/diary_page.dart';
import '../widgets/motion.dart';
import '../widgets/paper_bits.dart';
import '../widgets/state_views.dart';
import 'diary_edit_screen.dart';
import 'home_shell.dart';

/// 쪽의 가장 큰 너비 — 넓은 창에서 사람이 화면보다 커지지 않게
const diaryMaxWidth = 440.0;

/// StatefulWidget: 지금 펼친 쪽과 보기 방식은 이 화면만 쓴다.
class DiaryScreen extends StatefulWidget {
  const DiaryScreen({super.key, this.initialDay, this.title});

  /// 처음 펼칠 날 (없으면 오늘)
  final DateTime? initialDay;

  /// 앱바에 넣을 것. 일정 탭이 '일정 | 일기' 스위치를 넣는다 → 메뉴(☰)도 함께 보인다
  final Widget? title;

  @override
  State<DiaryScreen> createState() => _DiaryScreenState();
}

class _DiaryScreenState extends State<DiaryScreen> {
  late DateTime? _day = widget.initialDay; // 펼친 날. null이면 맨 앞 쪽
  bool _grid = false;
  PageController? _pages;

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  /// 책의 쪽 — 오늘 것이 아직 없으면 맨 앞에 빈 쪽을 끼운다
  static List<DateTime> _daysOf(DiaryViewModel vm) => [
    if (vm.entryOn(vm.today) == null) vm.today,
    for (final e in vm.entries) e.date,
  ];

  int _indexOf(List<DateTime> days) {
    if (_day == null) return 0;
    final i = days.indexWhere((d) => dayKey(d) == dayKey(_day!));
    if (i >= 0) return i;
    // 지운 날이면 그보다 오래된 가장 가까운 쪽
    final older = days.indexWhere((d) => d.isBefore(_day!));
    return older < 0 ? days.length - 1 : older;
  }

  Future<void> _edit(DateTime day) async {
    final saved = await Navigator.of(
      context,
    ).push(motionRoute<DiaryEntry>(context, DiaryEditScreen(day: day)));
    if (saved == null || !mounted) return;
    setState(() {
      _day = saved.date;
      _grid = false;
    });
  }

  Future<void> _delete(DiaryEntry e) async {
    final vm = context.read<DiaryViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: _title('${dayLabel(e.date)} 일기를 지울까요?'),
        content: const Text('사진과 글이 함께 지워지고, 되돌릴 수 없어요.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('그대로 두기'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('지우기'),
          ),
        ],
      ),
    );
    if (yes != true) return;
    try {
      await vm.delete(e.id);
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(diaryError(e, '지우지 못했어요. 잠시 뒤 다시 해 주세요.'))),
      );
    }
  }

  /// 낱말 가운데서 줄이 바뀌지 않는 창 제목
  static Widget _title(String s) => Text(
    keepWords(s),
    semanticsLabel: s,
    style: const TextStyle(letterSpacing: 0),
  );

  /// 지난 날을 골라 적는다. 이미 적은 날은 고를 수 없다
  Future<void> _pickPast() async {
    final vm = context.read<DiaryViewModel>();
    var last = vm.today;
    while (vm.entryOn(last) != null) {
      last = DateTime(last.year, last.month, last.day - 1);
    }
    final day = await showDatePicker(
      context: context,
      initialDate: last,
      firstDate: DateTime(vm.today.year - 5),
      lastDate: vm.today,
      selectableDayPredicate: (d) => vm.entryOn(d) == null,
      helpText: '언제 입은 옷인가요?',
      cancelText: '취소',
      confirmText: '적기',
    );
    if (day != null && mounted) await _edit(day);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DiaryViewModel>();
    return FutureBuilder<List<DiaryEntry>>(
      future: vm.entriesFuture,
      builder: (context, snapshot) {
        final waiting =
            snapshot.connectionState != ConnectionState.done &&
            vm.entries.isEmpty;
        final failed = snapshot.hasError && vm.entries.isEmpty;
        final days = _daysOf(vm);
        final open = waiting || failed
            ? null
            : vm.entryOn(days[_indexOf(days)]);
        // 모아 보는 사이 마지막 장이 사라지면 빈 쪽으로 돌아온다
        final grid = _grid && vm.entries.isNotEmpty;
        final book = !waiting && !failed && !grid;
        final paper = open == null || !book
            ? diaryPapers['mist']!
            : paperOf(open);
        // 모아 보기는 어느 색 쪽도 묻히지 않게 회색 종이에 늘어놓는다
        final back = grid && !waiting && !failed
            ? const Color(0xFFECEBE7)
            : paper.color;
        // 일정 탭 안에서는 떠 있는 탭의 뒷면도 이 쪽의 색이 된다
        if (widget.title != null) {
          final home = context.read<HomeTab>();
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (home.alive && mounted) home.planPaper.value = back;
          });
        }

        return Scaffold(
          backgroundColor: back,
          appBar: AppBar(
            toolbarHeight: 52,
            foregroundColor: paper.ink,
            systemOverlayStyle: paper.statusBar,
            title: widget.title,
            actions: _actions(
              vm,
              days,
              open,
              grid: grid,
              ready: !waiting && !failed,
            ),
          ),
          drawer: widget.title == null ? null : const AppDrawer(),
          body: waiting
              // ① 로딩
              ? const LoadingView(label: '일기장을 펼치는 중…')
              : failed
              // ② 오류
              ? ErrorView(message: '${snapshot.error}', onRetry: vm.load)
              : grid
              ? _MonthGrid(
                  vm.entries,
                  onPast: _pickPast,
                  onOpen: (d) => setState(() {
                    _day = d;
                    _grid = false;
                  }),
                )
              // ③ 빈 — 오늘의 빈 쪽 · ④ 데이터 — 쪽마다 하루
              : _book(vm, days),
        );
      },
    );
  }

  List<Widget> _actions(
    DiaryViewModel vm,
    List<DateTime> days,
    DiaryEntry? open, {
    required bool grid,
    required bool ready,
  }) {
    if (!ready) return const [];
    // 좁은 폰에서는 단추를 줄이고 나머지를 ⋯ 안에 넣는다
    final roomy = MediaQuery.sizeOf(context).width >= 380;
    final some = vm.entries.isNotEmpty;
    final at = _indexOf(days);
    void toGrid() => setState(() => _grid = !grid);
    return [
      if (some && (grid || roomy))
        IconButton(
          key: const Key('diary-grid'),
          tooltip: grid ? '한 장씩 보기' : '한 달 모아 보기',
          icon: Icon(grid ? Icons.crop_portrait : Icons.grid_view),
          onPressed: toGrid,
        ),
      if (!grid) ...[
        if (open != null)
          IconButton(
            key: const Key('diary-edit'),
            tooltip: '이 일기 고치기',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => _edit(open.date),
          ),
        PopupMenuButton<VoidCallback>(
          key: const Key('diary-more'),
          tooltip: '더 보기',
          onSelected: (go) => go(),
          itemBuilder: (_) => [
            if (some && !roomy)
              PopupMenuItem(value: toGrid, child: const Text('한 달 모아 보기')),
            // 밀어서 넘기기 어려운 사람도 여기서 넘긴다
            if (at < days.length - 1)
              PopupMenuItem(
                value: () => _turn(at + 1),
                child: const Text('이전 일기'),
              ),
            if (at > 0)
              PopupMenuItem(
                value: () => _turn(at - 1),
                child: const Text('다음 일기'),
              ),
            PopupMenuItem(value: _pickPast, child: const Text('지난 날 적기')),
            if (open != null)
              PopupMenuItem(
                value: () => _delete(open),
                child: const Text('이 일기 지우기'),
              ),
          ],
        ),
      ],
      const SizedBox(width: 4),
    ];
  }

  void _turn(int to) {
    final pages = _pages;
    if (pages == null || !pages.hasClients) return;
    if (reduceMotion(context)) return pages.jumpToPage(to);
    // 왜 움직이나: 책장처럼 옆으로 넘겨 앞날 · 뒷날 어느 쪽인지 보인다.
    pages.animateToPage(
      to,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Widget _book(DiaryViewModel vm, List<DateTime> days) {
    final index = _indexOf(days);
    final pages = _pages ??= PageController(initialPage: index);
    // 저장 · 삭제 · 모아 보기에서 고른 뒤에는 그날이 있는 쪽으로 맞춘다
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !pages.hasClients) return;
      final still = !pages.position.isScrollingNotifier.value;
      if (still && pages.page?.round() != index) pages.jumpToPage(index);
    });
    final wide = MediaQuery.sizeOf(context).width >= 700;
    final book = PageView.builder(
      controller: pages,
      reverse: true, // 달력처럼 왼쪽이 지난 날, 오른쪽이 요즘
      itemCount: days.length,
      onPageChanged: (i) => setState(() => _day = days[i]),
      itemBuilder: (context, i) {
        final day = days[i];
        return _BookPage(
          key: ValueKey(dayKey(day)),
          day: day,
          entry: vm.entryOn(day),
          year: vm.today.year,
          onEdit: () => _edit(day),
        );
      },
    );
    if (!wide || days.length < 2) return book;
    // 넓은 창: 마우스로는 밀 수 없으니 쪽 양옆에 화살표를 둔다
    Widget arrow(IconData icon, String tip, int to) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: RoundButton(
        icon: icon,
        tooltip: tip,
        onPressed: to < 0 || to >= days.length ? null : () => _turn(to),
      ),
    );
    return Stack(
      alignment: Alignment.center,
      children: [
        book,
        SizedBox(
          width: diaryMaxWidth + 180,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              arrow(Icons.chevron_left, '이전 일기', index + 1),
              arrow(Icons.chevron_right, '다음 일기', index - 1),
            ],
          ),
        ),
      ],
    );
  }
}

/// 책의 한 쪽. 오늘 것이 아직 없으면 사진 자리를 비워 둔 쪽
class _BookPage extends StatelessWidget {
  const _BookPage({
    super.key,
    required this.day,
    required this.entry,
    required this.year,
    required this.onEdit,
  });

  final DateTime day;
  final DiaryEntry? entry; // null이면 오늘의 빈 쪽
  final int year; // 올해
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final blank = entry == null;
    final page =
        entry ??
        DiaryEntry(
          id: '',
          date: day,
          title: '오늘의 한 장',
          text: '나가기 전에 한 장. 나만 오려서 여기 붙여요.',
          slot: true,
        );
    final paper = paperOf(page);
    final closet = {
      for (final i in context.watch<ItemViewModel>().lastLoaded) i.id: i,
    };
    final bottom = bottomOf(context);
    return ColoredBox(
      color: paper.color,
      child: Stack(
        children: [
          Positioned.fill(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(bottom: bottom + (blank ? 64 : 0)),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: diaryMaxWidth),
                  child: DiarySheet(
                    paper,
                    child: DiaryPage(
                      page,
                      closet: closet,
                      year: year,
                      // 빈 사람 모양을 눌러도 붙이기가 열린다 (이름은 아래 단추가 읽어 준다)
                      stickerSemantics: blank
                          ? (_, _, child) => ExcludeSemantics(
                              child: GestureDetector(
                                key: const Key('diary-slot'),
                                behavior: HitTestBehavior.opaque,
                                onTap: onEdit,
                                child: child,
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
              ),
            ),
          ),
          // 작은 폰에서도 떠 있는 탭 바로 위에 늘 보인다
          if (blank)
            Positioned(
              left: 20,
              right: 20,
              bottom: bottom - 12,
              child: Center(
                child: FilledButton.icon(
                  key: const Key('diary-start'),
                  onPressed: onEdit,
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('전신 사진 붙이기'),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 한 달 모아 보기 — 달마다 작은 쪽들을 사진 묶음처럼 늘어놓는다
class _MonthGrid extends StatelessWidget {
  const _MonthGrid(this.entries, {required this.onOpen, required this.onPast});

  final List<DiaryEntry> entries;
  final ValueChanged<DateTime> onOpen;
  final VoidCallback onPast;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final soft = Theme.of(context).colorScheme.onSurfaceVariant;
    final closet = {
      for (final i in context.watch<ItemViewModel>().lastLoaded) i.id: i,
    };
    final months = <(int, int), List<DiaryEntry>>{};
    for (final e in entries) {
      (months[(e.date.year, e.date.month)] ??= []).add(e);
    }
    final side = sideOf(context);
    return CustomScrollView(
      slivers: [
        for (final MapEntry(key: (year, month), value: list)
            in months.entries) ...[
          SliverPadding(
            padding: EdgeInsets.fromLTRB(side, 4, side, 12),
            sliver: SliverToBoxAdapter(
              child: Semantics(
                header: true,
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.end,
                  spacing: 8,
                  children: [
                    Text(
                      '$month월',
                      style: text.displaySmall?.copyWith(height: 1.1),
                    ),
                    Text(
                      '$year · ${list.length}장',
                      style: text.titleMedium?.copyWith(
                        color: soft,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(side, 0, side, 24),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 150,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 1 / diaryRatio,
              ),
              itemCount: list.length,
              itemBuilder: (context, i) =>
                  _MiniPage(list[i], closet, onTap: () => onOpen(list[i].date)),
            ),
          ),
        ],
        SliverPadding(
          padding: EdgeInsets.fromLTRB(side, 0, side, bottomOf(context)),
          sliver: SliverToBoxAdapter(
            child: Align(
              alignment: Alignment.centerLeft,
              child: FilledButton.icon(
                onPressed: onPast,
                icon: const Icon(Icons.add),
                label: const Text('지난 날 적기'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MiniPage extends StatelessWidget {
  const _MiniPage(this.entry, this.closet, {required this.onTap});

  final DiaryEntry entry;
  final Map<String, Item> closet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label:
        '${dayLabel(entry.date)} 일기'
        '${entry.title.isEmpty ? '' : ', ${entry.title}'}',
    excludeSemantics: true,
    onTap: onTap,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Material(
        color: paperOf(entry).color,
        child: InkWell(
          onTap: onTap,
          // 큰 쪽을 그대로 줄여, 펼쳤을 때와 똑같은 모습이 된다
          child: IgnorePointer(
            child: FittedBox(
              child: SizedBox(
                width: 360,
                height: 360 * diaryRatio,
                child: ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.topCenter,
                    maxHeight: double.infinity,
                    child: DiaryPage(entry, closet: closet, mini: true),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
