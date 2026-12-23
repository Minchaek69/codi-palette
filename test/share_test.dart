// 공유 테스트 — 글로 바꾸고 다시 읽기, 망가진 글 거르기, 드레스코드, 받은 글을 여는 화면
import 'dart:convert';

import 'package:codi_palette/data/plan_repository.dart';
import 'package:codi_palette/logic/dress.dart';
import 'package:codi_palette/logic/share.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/plan.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:codi_palette/screens/share_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

const _closet = [
  Item(id: '1', name: '블랙 니트', category: '상의', hex: '#121315'),
  Item(id: '2', name: '카키 니트', category: '상의', hex: '#6A6448'),
  Item(id: '3', name: '화이트 데님', category: '하의', hex: '#F2F2F0'),
  Item(id: '4', name: '레드 머플러', category: '포인트', hex: '#A3202A'),
  Item(id: '5', name: '브라운 부츠', category: '신발', hex: '#5A3A28'),
];

Shared _of(
  ShareKind kind, {
  List<Item> items = _closet,
  String dress = '',
  String mood = '',
}) => Shared(
  kind,
  title: '크리스마스 저녁',
  day: DateTime(2026, 12, 25),
  time: '18:30',
  type: '데이트',
  dress: dress,
  mood: mood,
  items: items,
);

/// 메신저에서 복사해 온 글을 붙여 넣는다
Future<void> _receive(WidgetTester tester, Shared s) async {
  await tester.enterText(
    find.byKey(const Key('share-input')),
    '받은 말 앞에 다른 글이 있어도 돼요\n${encodeShare(s)}',
  );
  await tester.pumpAndSettle();
}

Future<MemoryPlanRepository> _open(
  WidgetTester tester, {
  Size size = const Size(390, 2400),
  double scale = 1,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  final plans = MemoryPlanRepository(seed: []);
  await tester.pumpWidget(
    testApp(
      items: FakeItemRepository(seed: [..._closet]),
      planRepository: plans,
      tab: HomeTab.plan,
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Open navigation menu'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('같이 고르기'));
  await tester.pumpAndSettle();
  expect(find.byType(ShareScreen), findsOneWidget);
  return plans;
}

void main() {
  test('네 가지 모두 글로 바꿨다가 그대로 읽는다', () {
    for (final kind in ShareKind.values) {
      final back = decodeShare(encodeShare(_of(kind, dress: '올 블랙')))!;
      expect(back.kind, kind);
      expect(back.day, DateTime(2026, 12, 25));
      expect(back.items.map((i) => (i.name, i.category, i.hex)), [
        for (final i in _closet) (i.name, i.category, i.hex),
      ]);
      if (kind == ShareKind.plan) {
        expect((back.time, back.type, back.dress), ('18:30', '데이트', '올 블랙'));
      }
    }
  });

  test('내가 찍은 사진과 메모는 보내지 않는다', () {
    final s = _of(
      ShareKind.look,
      items: const [
        Item(
          id: '1',
          name: '내 셔츠',
          category: '상의',
          note: '비밀 메모',
          image: 'data:image/png;base64,AAAA',
        ),
        Item(id: '2', name: '코트', category: '아우터', image: 'asset:ow117'),
      ],
    );
    expect(leavesPhotos(s), isTrue);
    final code = encodeShare(s).split('mycloset1:').last;
    final sent = utf8.decode(base64Url.decode(code));
    expect(sent, isNot(contains('AAAA')));
    expect(sent, isNot(contains('비밀')));
    expect(decodeShare(encodeShare(s))!.items.map((i) => i.image), [
      '',
      'asset:ow117',
    ]);
  });

  test('다른 글 · 망가진 글 · 이상한 값은 거른다', () {
    String wrap(Object? v) =>
        'mycloset1:${base64Url.encode(utf8.encode(jsonEncode(v)))}';
    for (final bad in [
      '',
      '안녕',
      'mycloset1:!!!',
      'mycloset1:AAAA',
      wrap([1]),
      wrap({'k': 'look', 'd': '2026-02-31', 'i': []}),
      wrap({'k': 'look', 'd': '2026-12-25', 'i': []}),
      wrap({'k': 'plan', 'd': '2026-12-25', 't': '  '}),
      'x' * 60001,
    ]) {
      expect(decodeShare(bad), isNull);
    }
    final odd = decodeShare(
      wrap({
        'k': 'look',
        'd': '2026-12-25',
        'i': [
          ['코트', 3, 'red', 'https://evil.example/a.png', 99, -1, 9],
          ['모르는 종류', 42, '#000000', '', 2, 0, 0],
          '글자',
        ],
      }),
    )!;
    final only = odd.items.single;
    expect((only.hex, only.image, only.warmth), ('#CCCCCC', '', 3));
  });

  test('드레스코드: 맞는 옷만 남기되, 맞는 옷이 없는 종류는 비우지 않는다', () {
    List<String> names(String code) => [
      for (final i in dressCloset(_closet, code)) i.name,
    ];
    expect(names('블랙 & 화이트'), ['블랙 니트', '화이트 데님', '레드 머플러', '브라운 부츠']);
    expect(names('레드 포인트'), hasLength(5));
    expect(names(''), hasLength(5));
    expect(outfitFitsDress([_closet[0], _closet[3]], '레드 포인트'), isTrue);
    expect(outfitFitsDress([_closet[0], _closet[3]], '올 블랙'), isFalse);
    expect(
      Plan.fromJson({'id': 1, 'title': 'a', 'date': '2026-12-25'})!.dress,
      '',
    );
  });

  testWidgets('초대를 열면 드레스코드에 맞춘 코디가 나오고 일정에 들어간다', (tester) async {
    final plans = await _open(tester);
    await _receive(
      tester,
      _of(ShareKind.plan, items: const [], dress: '블랙 & 화이트'),
    );
    expect(find.text('크리스마스 저녁'), findsOneWidget);
    expect(find.text('블랙 & 화이트'), findsOneWidget);
    await tester.tap(find.text('이 코디로 일정에 넣기'));
    await tester.pumpAndSettle();
    final p = (await plans.fetchAll()).single;
    expect((p.title, p.time, p.dress), ('크리스마스 저녁', '18:30', '블랙 & 화이트'));
    expect(p.outfit, contains('1'));
    expect(p.outfit, isNot(contains('2')));
    expect(find.byType(ShareScreen), findsNothing);
  });

  test('옷차림: 고르면 종류보다 먼저 따르고, 초대에 함께 간다', () {
    expect((lookFor('모임'), lookFor('모임', '격식 있게')), ('캐주얼', '포멀'));
    expect(lookFor('운동', '격식 있게'), '운동');
    final sent = encodeShare(
      _of(ShareKind.plan, mood: '격식 있게', dress: '레드 포인트'),
    );
    expect(sent, contains('옷차림: 격식 있게\n드레스코드: 레드 포인트'));
    final back = decodeShare(sent)!;
    expect((back.mood, back.dress), ('격식 있게', '레드 포인트'));
    final p = Plan.fromJson({
      'id': 1,
      'title': 'a',
      'date': '2026-12-25',
      'type': '모임',
      'mood': '격식 있게',
    })!;
    expect(p.look, '포멀');
    expect(Plan.fromJson({'id': 1, ...p.toJson()})!.mood, '격식 있게');
    expect(Plan.fromJson({...p.toJson(), 'id': 1, 'mood': '?'})!.look, '캐주얼');
  });

  testWidgets('받은 초대의 옷차림이 추천과 내 일정에 남는다', (tester) async {
    final plans = await _open(tester);
    await _receive(tester, _of(ShareKind.plan, items: const [], mood: '격식 있게'));
    expect(find.text('옷차림'), findsOneWidget);
    expect(find.text('격식 있게'), findsOneWidget);
    await tester.tap(find.text('이 코디로 일정에 넣기'));
    await tester.pumpAndSettle();
    expect((await plans.fetchAll()).single.mood, '격식 있게');
  });

  testWidgets('상대의 옷장에서 골라 글로 보내면, 받은 쪽이 바로 입기로 정한다', (tester) async {
    String copied = '';
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    final plans = await _open(tester);
    await _receive(tester, _of(ShareKind.closet));
    expect(find.text('어떤 옷이 어울릴까요?'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('카키 니트').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('이 코디 보내기'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('메시지 복사'));
    await tester.pumpAndSettle();
    final back = decodeShare(copied)!;
    expect(back.kind, ShareKind.pick);
    expect(back.items.map((i) => i.name), contains('카키 니트'));

    Navigator.of(tester.element(find.text('메시지 복사'))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await _receive(tester, back);
    await tester.tap(find.text('이 코디로 정하기'));
    await tester.pumpAndSettle();
    expect((await plans.fetchAll()).single.outfit, contains('2'));
  });

  testWidgets('다른 글을 넣으면 까닭을 알려 주고 멈추지 않는다', (tester) async {
    await _open(tester);
    await tester.enterText(
      find.byKey(const Key('share-input')),
      '이건 그냥 메신저에서 복사한 긴 글이에요. 옷장과 상관없어요.',
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('보낸 메시지가 아니에요'), findsOneWidget);
  });

  for (final kind in ShareKind.values) {
    testWidgets('작은 화면 · 큰 글자에서도 넘치지 않는다: ${kind.name}', (tester) async {
      await _open(tester, size: const Size(320, 640), scale: 1.6);
      await _receive(tester, _of(kind, dress: '블랙 & 화이트'));
      for (var i = 0; i < 6; i++) {
        await tester.drag(find.byType(ListView).first, const Offset(0, -400));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    });
  }
}
