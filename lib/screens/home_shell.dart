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

  /// 오늘(날씨마다 다르다) · 일정(일기를 펼치면 그 쪽의 색) 화면의 종이색과 메뉴(☰)가 열렸는지 — 떠 있는 탭이 보고 맞춘다
  final todayPaper = ValueNotifier<Color>(Paper.mist);
  final planPaper = ValueNotifier<Color>(Paper.sage);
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
        // 내용이 떠 있는 탭 뒤로 지나간다. 가려지는 높이는 bottomOf(context)로 비운다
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
        bottomNavigationBar: _FloatingBar(
          tab: tab,
          child: NavigationBar(
            selectedIndex: tab.index,
            onDestinationSelected: tab.go,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.wb_sunny_outlined),
                selectedIcon: Icon(Icons.wb_sunny),
                label: '오늘',
              ),
              NavigationDestination(
                icon: Icon(Icons.checkroom_outlined),
                selectedIcon: Icon(Icons.checkroom),
                label: '옷장',
              ),
              NavigationDestination(
                icon: Icon(Icons.auto_awesome_mosaic_outlined),
                selectedIcon: Icon(Icons.auto_awesome_mosaic),
                label: '영감',
              ),
              NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(Icons.calendar_month),
                label: '일정',
              ),
              NavigationDestination(
                icon: Icon(Icons.shopping_bag_outlined),
                selectedIcon: Icon(Icons.shopping_bag),
                label: '쇼핑',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 종이색이 늘 같은 탭 (오늘 · 일정 탭의 색은 HomeTab이 들고 있다)
const _papers = {
  HomeTab.closet: Paper.lilac,
  HomeTab.inspire: Paper.night,
  HomeTab.shop: Paper.butter,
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

/// 화면 아래에 떠 있는 알약 모양 탭
class _FloatingBar extends StatelessWidget {
  const _FloatingBar({required this.child, required this.tab});

  final Widget child;
  final HomeTab tab;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([tab.todayPaper, tab.planPaper, tab.menuOpen]),
    child: _pill(context),
    builder: (context, pill) {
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
                // 알약 옆과 아래로 글자가 반쯤 잘려 보이지 않게 종이색으로 덮는다.
                // 알약 바로 위 10px에서 흐려진다 (그 위의 버튼은 건드리지 않는다)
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
                          stops: const [0, 0.09],
                          colors: [paper.withValues(alpha: 0), paper],
                        ),
                      ),
                    ),
                  ),
                ),
                pill!,
              ],
            ),
          ),
        ),
      );
    },
  );

  Widget _pill(BuildContext context) => SafeArea(
    top: false,
    minimum: const EdgeInsets.only(bottom: 12),
    child: Center(
      heightFactor: 1,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 420),
        margin: const EdgeInsets.symmetric(horizontal: 20),
        clipBehavior: Clip.antiAlias,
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
        // 둥근 모서리 안에서 다시 안전 영역만큼 벌어지지 않게 한다
        child: MediaQuery.removePadding(
          context: context,
          removeBottom: true,
          // 양 끝 탭의 먹색 표시가 알약 모서리에 붙지 않게 안쪽으로 들인다
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: MediaQuery.sizeOf(context).width < 360 ? 4 : 10,
            ),
            child: child,
          ),
        ),
      ),
    ),
  );
}
