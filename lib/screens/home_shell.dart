// 아래 탭 5개를 담는 틀. 탭을 옮겨도 각 화면의 스크롤 · 선택이 남아 있게 IndexedStack을 쓴다.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/item.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/plan_view_model.dart';
import '../viewmodels/settings_view_model.dart';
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
        body: IndexedStack(
          index: tab.index,
          children: [
            for (final (i, s) in _screens.indexed)
              // 안 보이는 탭의 Hero가 화면 전환에 끼어들지 않게 한다
              HeroMode(enabled: i == tab.index, child: s),
          ],
        ),
        bottomNavigationBar: NavigationBar(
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
    );
  }
}
