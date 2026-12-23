// 아래 탭 5개를 담는 틀. 탭을 옮겨도 각 화면의 스크롤 · 선택이 남아 있게 IndexedStack을 쓴다.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/item.dart';
import '../viewmodels/diary_view_model.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/plan_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../widgets/app_style.dart';
import '../widgets/motion.dart';
import 'inspire_screen.dart';
import 'item_list_screen.dart';
import 'plan_screen.dart';
import 'shop_screen.dart';
import 'today_screen.dart';

/// 지금 보는 탭 — 다른 화면에서 `context.read<HomeTab>().go(HomeTab.closet)`처럼 옮긴다
class HomeTab extends ChangeNotifier {
  HomeTab([this._index = today]);

  static const today = 0, closet = 1, inspire = 2, plan = 3, shop = 4;

  int _index;
  int get index => _index;

  /// 오늘(날씨마다 다르다) · 일정(일기를 펼치면 그 쪽의 색) 화면의 종이색과 메뉴(☰)가 열렸는지 — 아래 탭이 보고 맞춘다
  final todayPaper = ValueNotifier<Color>(Paper.mist);
  final planPaper = ValueNotifier<Color>(Paper.plain);
  final menuOpen = ValueNotifier<bool>(false);

  bool alive = true; // 앱이 닫힌 뒤에 온 알림을 버린다

  @override
  void dispose() {
    alive = false;
    todayPaper.dispose();
    planPaper.dispose();
    menuOpen.dispose();
    super.dispose();
  }

  DateTime? _day;
  Item? _tryOn;

  /// 탭을 옮긴다. [day]는 오늘 탭이 보여 줄 날, [tryOn]은 영감 블록에 끼울 옷
  void go(int i, {DateTime? day, Item? tryOn}) {
    _index = i;
    _day = day;
    _tryOn = tryOn;
    notifyListeners();
  }

  /// 넘겨받은 값은 받는 화면이 한 번만 꺼내 쓴다
  DateTime? takeDay() {
    final d = _day;
    _day = null;
    return d;
  }

  Item? takeTryOn() {
    final i = _tryOn;
    _tryOn = null;
    return i;
  }
}

/// 서버에서 다시 읽는다 (다시 시도 · 새로고침). 켤 때 못 읽은 설정도 이때 되살린다.
void reloadAll(BuildContext context) {
  context.read<ItemViewModel>().load();
  context.read<PlanViewModel>().load();
  context.read<DiaryViewModel>().load();
  context.read<SettingsViewModel>().restoreIfNeeded();
}

/// StatefulWidget: 앱이 다시 앞으로 나올 때를 듣고, 화면이 닫히면 그만 듣는다.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late DateTime _day; // 화면이 오늘로 알고 있는 날
  late final AppLifecycleListener _life;

  @override
  void initState() {
    super.initState();
    _day = context.read<PlanViewModel>().today;
    _life = AppLifecycleListener(onResume: _onResume);
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  /// 어제 켜 둔 앱을 아침에 다시 열면 모든 탭을 새 날짜로 그린다
  void _onResume() {
    final today = context.read<PlanViewModel>().today;
    if (today == _day) return;
    _day = today;
    reloadAll(context);
  }

  /// 뒤로 가기: 열린 메뉴(☰)를 먼저 닫고, 다른 탭이면 앱을 끄는 대신 오늘로 돌아간다
  void _onBack(bool didPop, Object? _) {
    if (didPop) return;
    if (ModalRoute.of(context)!.willHandlePopInternally) {
      Navigator.of(context).pop();
    } else {
      context.read<HomeTab>().go(HomeTab.today);
    }
  }

  static const _screens = [
    TodayScreen(),
    ItemListScreen(),
    InspireScreen(),
    PlanScreen(),
    ShopScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final tab = context.watch<HomeTab>();
    return PopScope(
      canPop: tab.index == HomeTab.today,
      onPopInvokedWithResult: _onBack,
      child: Scaffold(
        // 내용이 아래 탭 뒤로 지나간다. 가려지는 높이는 bottomOf(context)로 비운다
        extendBody: true,
        body: _WithBarInset(
          child: IndexedStack(
            index: tab.index,
            children: [
              for (final (i, s) in _screens.indexed)
                // 안 보이는 탭의 Hero가 화면 전환에 끼어들지 않게 한다
                HeroMode(enabled: i == tab.index, child: s),
            ],
          ),
        ),
        bottomNavigationBar: _WordBar(
          tab: tab,
          destinations: const ['오늘', '옷장', '영감', '일정', '쇼핑'],
        ),
      ),
    );
  }
}

/// 종이색이 늘 같은 탭 (오늘 · 일정 탭의 색은 HomeTab이 들고 있다)
const _papers = {
  HomeTab.closet: Paper.plain,
  HomeTab.inspire: Paper.night,
  HomeTab.shop: Paper.plain,
};

/// 떠 있는 버튼(FAB)도 탭 위에 놓이도록 탭 높이를 안전 영역으로 알린다
class _WithBarInset extends StatelessWidget {
  const _WithBarInset({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return MediaQuery(
      data: media.copyWith(
        viewPadding: media.viewPadding.copyWith(bottom: media.padding.bottom),
      ),
      child: child,
    );
  }
}

/// 화면 맨 아래에 글자만 놓는 얇은 탭 — 상자와 그림을 빼서 그만큼 옷에 자리를 준다
class _WordBar extends StatelessWidget {
  const _WordBar({required this.tab, required this.destinations});

  final HomeTab tab;
  final List<String> destinations;

  static const _height = 44.0; // 손가락으로 누르기에 가장 작은 높이

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([tab.todayPaper, tab.planPaper, tab.menuOpen]),
    builder: (context, _) {
      final paper =
          _papers[tab.index] ??
          (tab.index == HomeTab.plan ? tab.planPaper : tab.todayPaper).value;
      return ExcludeFocus(
        excluding: tab.menuOpen.value,
        child: ExcludeSemantics(
          excluding: tab.menuOpen.value,
          // 왜 움직이나: 메뉴가 열리면 탭이 아래로 비켜, 지금은 메뉴를 쓰는 중임을 안다
          child: AnimatedSlide(
            offset: Offset(0, tab.menuOpen.value ? 1.2 : 0),
            duration: reduceMotion(context)
                ? Duration.zero
                : const Duration(milliseconds: 200),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // 지나가는 글자가 탭 글자와 겹쳐 보이지 않게 종이색으로 덮고, 위쪽 10px에서 흐려진다
                Positioned(
                  left: 0,
                  right: 0,
                  top: -10,
                  bottom: 0,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: const [0, 0.14],
                          colors: [paper.withValues(alpha: 0), paper],
                        ),
                      ),
                    ),
                  ),
                ),
                _words(context, onDark: paper.computeLuminance() < 0.3),
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _words(BuildContext context, {required bool onDark}) {
    final ink = onDark ? Colors.white : inkColor;
    // 홈 표시줄 위의 빈자리는 조금 겹쳐 쓴다. 표시줄 자체는 가리지 않는다
    final safe = MediaQuery.paddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: safe > 14 ? safe - 14 : safe + 4),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: MediaQuery.removePadding(
            context: context,
            removeBottom: true,
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.35,
              child: NavigationBar(
                height: _height,
                backgroundColor: Colors.transparent,
                labelBehavior: NavigationDestinationLabelBehavior.alwaysHide,
                selectedIndex: tab.index,
                onDestinationSelected: (i) {
                  // 앞 화면의 안내가 다음 화면의 단추를 가리지 않게 거둔다
                  if (i != tab.index) {
                    ScaffoldMessenger.of(context).removeCurrentSnackBar();
                  }
                  tab.go(i);
                },
                destinations: [
                  for (final (n, word) in destinations.indexed)
                    NavigationDestination(
                      icon: _Word(word, ink, selected: n == tab.index),
                      label: '', // 글자는 icon 자리에 한 번만 둔다
                      tooltip: '', // 글자가 이미 보여 말풍선은 필요 없다
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 탭 글자 하나 — 보는 탭은 굵은 글자와 아래 점으로 알린다 (색만으로 알리지 않는다)
class _Word extends StatelessWidget {
  const _Word(this.word, this.ink, {required this.selected});

  final String word;
  final Color ink;
  final bool selected;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 7),
        Text(
          word,
          style: TextStyle(
            fontSize: 15,
            height: 1.2,
            fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            color: selected ? ink : ink.withValues(alpha: 0.62),
          ),
        ),
        const SizedBox(height: 3),
        Container(
          width: 4,
          height: 4,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: selected ? ink : Colors.transparent,
          ),
        ),
      ],
    ),
  );
}
