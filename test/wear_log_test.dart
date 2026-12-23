// 입은 횟수 · 마지막 날 · 세탁 중인 기간을 확인한다
import 'package:codi_palette/logic/wear_log.dart';
import 'package:codi_palette/models/diary.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/plan.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:codi_palette/screens/item_detail_screen.dart';
import 'package:codi_palette/viewmodels/item_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

final _today = DateTime(2026, 12, 23);
Item _item(String id, {String laundry = ''}) =>
    Item(id: id, name: '니트 $id', category: '상의', laundry: laundry);
Plan _plan(int day, List<String> ids) =>
    Plan(id: '$day', title: '약속', date: DateTime(2026, 12, day), outfit: ids);

/// 읽기는 되지만 저장은 늘 실패하는 서버
class _ReadOnly extends FakeItemRepository {
  _ReadOnly() : super(seed: [_item('a')]);

  @override
  Future<Item> update(Item card) async => throw Exception('저장 실패');
}

void main() {
  test('일정과 일기에 같은 날이 있어도 한 번, 앞으로의 일정은 세지 않는다', () {
    final log = WearLog(
      [
        _plan(20, ['a', 'b']),
        _plan(22, ['a']),
        _plan(24, ['a', 'c']),
      ],
      [
        DiaryEntry(
          id: '2026-12-22',
          date: DateTime(2026, 12, 22),
          clothes: [DiaryCloth.of(_item('a'))],
        ),
      ],
      today: _today,
    );
    expect(log.timesOf('a'), 2);
    expect(log.wordFor('a'), '2번 입었어요 · 마지막 12/22');
    expect(log.wordFor('c'), '아직 입은 기록이 없어요');
    final closet = [_item('b'), _item('a'), _item('c')];
    expect(log.mostWorn(closet).map((i) => i.id), ['a', 'b']);
    expect(log.neverWorn(closet).map((i) => i.id), ['c']);
  });

  test('세탁 중인 옷은 사흘째까지 빠지고, 잊어도 저절로 돌아온다', () {
    final i = _item('a', laundry: '2026-12-23');
    expect(inLaundry(i, DateTime(2026, 12, 22)), isFalse);
    expect(inLaundry(i, DateTime(2026, 12, 23, 9)), isTrue);
    expect(inLaundry(i, DateTime(2026, 12, 25, 23)), isTrue);
    expect(inLaundry(i, DateTime(2026, 12, 26)), isFalse);
    expect(wearableOn([i, _item('b')], _today).map((x) => x.id), ['b']);
    expect(inLaundry(_item('x', laundry: '엉터리'), _today), isFalse);
  });

  test('빨래에 넣은 날은 저장되고, 실패하면 되돌아간다', () async {
    final repo = FakeItemRepository(seed: [_item('a')]);
    final vm = ItemViewModel(repo);
    await vm.itemsFuture;
    expect(await vm.setLaundry('a', _today), isTrue);
    expect(vm.itemOf('a')!.laundry, '2026-12-23');
    expect(
      Item.fromJson({...vm.itemOf('a')!.toJson(), 'id': 'a'})!.laundry,
      '2026-12-23',
    );
    expect(await vm.setLaundry('a', null), isTrue);
    expect(vm.itemOf('a')!.laundry, '');

    final broken = ItemViewModel(_ReadOnly());
    await broken.itemsFuture;
    expect(await broken.setLaundry('a', _today), isFalse);
    expect(broken.itemOf('a')!.laundry, '');
  });

  testWidgets('상세에서 빨래에 넣으면 오늘 추천에서 빠지고, 다 말랐다고 하면 돌아온다', (tester) async {
    await tester.pumpWidget(testApp(tab: HomeTab.today));
    await tester.pumpAndSettle();
    final home = tester.element(find.byType(HomeShell));
    final vm = home.read<ItemViewModel>();
    final item = vm.lastLoaded.firstWhere((i) => i.category == '상의');
    final nav = Navigator.of(home)
      ..push(
        MaterialPageRoute<void>(builder: (_) => ItemDetailScreen(card: item)),
      );
    await tester.pumpAndSettle();

    final button = find.byKey(const Key('btn-laundry'));
    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(find.text('세탁 중'), findsOneWidget);
    expect(vm.itemOf(item.id)!.laundry, isNotEmpty);

    nav.pop();
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp(item.name)), findsNothing);

    await vm.setLaundry(item.id, null);
    expect(vm.itemOf(item.id)!.laundry, '');
  });
}
