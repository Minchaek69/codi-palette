// 폼 검증 테스트 — 잘못 입력하면 안내가 뜨고, 바르게 입력하면 POST(가짜)가 불리고 목록이 갱신된다.
import 'dart:async';
import 'dart:convert';

import 'package:codi_palette/data/pin_repository.dart';
import 'package:codi_palette/data/profile_repository.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/screens/item_detail_screen.dart';
import 'package:codi_palette/screens/item_form_screen.dart';
import 'package:codi_palette/viewmodels/item_view_model.dart';
import 'package:codi_palette/viewmodels/settings_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

/// 폼이 길어 저장 버튼이 화면 밖에 있을 수 있으므로 스크롤해서 누른다
Future<void> tapSave(WidgetTester tester) async {
  // 포커스가 남아 있으면 입력 칸 쪽으로 되돌아가므로 먼저 푼다
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(find.byKey(const Key('btn-save')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('btn-save')));
  await tester.pumpAndSettle();
}

/// 폼만 띄운다. 링크는 가짜 상품 페이지로 열리고, 사진 색은 [readColor]가 돌려준다.
Future<FakeItemRepository> pumpForm(
  WidgetTester tester,
  ItemFormScreen form, {
  Future<String?> Function(String image)? readColor,
  bool failSave = false,
}) async {
  final repo = _Repo(failSave);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ItemViewModel(
            repo,
            readColor: readColor ?? (_) async => '#7A3B45',
            pins: PinRepository(
              client: MockClient(
                (request) async => http.Response.bytes(
                  utf8.encode(
                    '<meta property="og:image" content="/img${request.url.path}.jpg">'
                    '<meta property="og:title" content="상품${request.url.path}">',
                  ),
                  200,
                  headers: {'content-type': 'text/html'},
                ),
              ),
            ),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => SettingsViewModel(MemoryProfileRepository()),
        ),
      ],
      child: MaterialApp(home: form),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

class _Repo extends FakeItemRepository {
  _Repo(this.failSave) : super(seed: sampleItems);
  final bool failSave;

  @override
  Future<Item> create(Item draft) =>
      failSave ? Future.error(Exception('끊김')) : super.create(draft);
}

/// 저장에 400ms 걸리는 서버
class _SlowRepo extends FakeItemRepository {
  _SlowRepo() : super(seed: sampleItems);

  @override
  Future<Item> update(Item card) async {
    await Future<void>.delayed(const Duration(milliseconds: 400));
    return super.update(card);
  }
}

Future<void> pasteLink(WidgetTester tester, String path) async {
  await tester.ensureVisible(find.text('Pinterest · 링크'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('Pinterest · 링크'));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const Key('field-link')),
    'https://shop.example.com/$path',
  );
  await tester.tap(find.text('넣기'));
  await tester.pumpAndSettle();
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

String fieldText(WidgetTester tester, String key) =>
    tester.widget<TextFormField>(find.byKey(Key(key))).controller!.text;

void main() {
  testWidgets('빈 칸으로 저장하면 검증 안내가 뜨고 저장되지 않는다', (tester) async {
    final repo = FakeItemRepository(seed: sampleItems);
    await tester.pumpWidget(testApp(items: repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('옷 추가'));
    await tester.pumpAndSettle();
    await tapSave(tester);

    expect(find.text('이름을 입력하세요.'), findsOneWidget);
    expect(find.text('종류를 고르세요.'), findsOneWidget);
    expect(repo.created, isEmpty);

    // 1글자는 너무 짧다
    await tester.enterText(find.byKey(const Key('field-name')), '가');
    await tapSave(tester);
    expect(find.text('이름은 2자 이상이어야 합니다.'), findsOneWidget);
  });

  testWidgets('색상코드 형식이 틀리면 안내가 뜬다', (tester) async {
    final repo = FakeItemRepository(seed: sampleItems);
    await tester.pumpWidget(testApp(items: repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('옷 추가'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('field-name')), '라이트 베이지');
    await tester.enterText(find.byKey(const Key('field-hex')), '#XYZ');
    await tapSave(tester);
    expect(find.textContaining('#RRGGBB 형식입니다'), findsOneWidget);
    expect(repo.created, isEmpty);
  });

  testWidgets('바르게 입력하면 저장(POST) 후 목록에 새 색이 보인다', (tester) async {
    final repo = FakeItemRepository(seed: sampleItems);
    await tester.pumpWidget(testApp(items: repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('옷 추가'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('field-name')), '카키 셔츠');
    await tester.tap(find.byKey(const Key('field-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('포인트').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('field-hex')), '#9CAE8E');
    await tapSave(tester);

    expect(repo.created.single.name, '카키 셔츠');
    expect(repo.created.single.hex, '#9CAE8E');
    expect(find.text('카키 셔츠'), findsOneWidget); // 목록으로 돌아와 갱신됨
  });

  testWidgets('폼이 길어 위 칸이 화면 밖에 있어도 검증에서 빠지지 않는다', (tester) async {
    tester.view.physicalSize = const Size(390, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = FakeItemRepository(seed: sampleItems);
    await tester.pumpWidget(testApp(items: repo));
    await tester.pumpAndSettle();
    // 다크패턴 예시를 켜면 폼이 더 길어진다
    tester
        .element(find.text('옷 추가'))
        .read<SettingsViewModel>()
        .setShowDarkPattern(true);

    await tester.tap(find.text('옷 추가'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('field-hex')), '#9CAE8E');
    // 포커스가 남아 있으면 입력 칸 쪽으로 되돌아가므로 먼저 푼다
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    // 맨 아래까지 내린다 → 위 칸들은 화면 밖으로 나간다
    final position = tester
        .state<ScrollableState>(find.byType(Scrollable).first)
        .position;
    while (position.pixels < position.maxScrollExtent) {
      position.jumpTo(position.maxScrollExtent);
      await tester.pumpAndSettle();
    }
    expect(find.byKey(const Key('btn-save')).hitTestable(), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn-save')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('종류를 고르세요.'), findsOneWidget);
    expect(repo.created, isEmpty);
  });

  testWidgets('링크 사진을 넣으면 이름 · 색이 채워지고, 색 · 두께 · 분위기를 골라 저장한다', (tester) async {
    final repo = await pumpForm(tester, const ItemFormScreen());
    await pasteLink(tester, 'knit');
    expect(find.textContaining('사진에서 색을 읽었어요'), findsOneWidget);
    expect(fieldText(tester, 'field-name'), '상품/knit');
    expect(fieldText(tester, 'field-hex'), '#7A3B45');

    await tapVisible(tester, find.byTooltip('네이비'));
    expect(fieldText(tester, 'field-hex'), '#2B3A55');
    expect(find.textContaining('사진에서 읽은 색 쓰기'), findsOneWidget);
    await tapVisible(tester, find.text('두꺼움'));
    await tapVisible(tester, find.text('포멀'));
    await tapVisible(tester, find.byKey(const Key('field-category')));
    await tester.tap(find.text('상의').last);
    await tester.pumpAndSettle();
    await tapSave(tester);

    final saved = repo.created.single;
    expect(saved.image, 'https://shop.example.com/img/knit.jpg');
    expect((saved.hex, saved.warmth, saved.look), ('#2B3A55', 3, '포멀'));
    expect(saved.owned, isTrue);
  });

  testWidgets('직접 적은 이름 · 고른 색은 사진을 넣어도 바뀌지 않는다', (tester) async {
    await pumpForm(tester, const ItemFormScreen());
    await tester.enterText(find.byKey(const Key('field-name')), '내 니트');
    await tapVisible(tester, find.byTooltip('카멜'));
    await pasteLink(tester, 'knit');
    expect(fieldText(tester, 'field-name'), '내 니트');
    expect(fieldText(tester, 'field-hex'), clothColors['카멜']);

    // 원하면 눌러서 사진 색으로 바꾼다
    await tapVisible(tester, find.textContaining('사진에서 읽은 색 쓰기'));
    expect(fieldText(tester, 'field-hex'), '#7A3B45');
  });

  testWidgets('사진을 빨리 바꾸면 늦게 읽힌 앞 사진의 색은 버린다', (tester) async {
    final first = Completer<String?>();
    await pumpForm(
      tester,
      const ItemFormScreen(),
      readColor: (image) =>
          image.contains('old') ? first.future : Future.value('#2B3A55'),
    );
    await pasteLink(tester, 'old');
    expect(find.text('사진에서 색을 읽는 중…'), findsOneWidget);
    await pasteLink(tester, 'new');
    first.complete('#B0413E');
    await tester.pumpAndSettle();
    expect(fieldText(tester, 'field-hex'), '#2B3A55');
    expect(fieldText(tester, 'field-name'), '상품/new');
  });

  testWidgets('색을 못 읽으면 앞 사진의 색을 남기지 않고 고르게 한다', (tester) async {
    await pumpForm(
      tester,
      const ItemFormScreen(),
      readColor: (image) async => image.contains('ok') ? '#7A3B45' : null,
    );
    await pasteLink(tester, 'ok');
    await pasteLink(tester, 'blocked');
    expect(fieldText(tester, 'field-hex'), '#');
    expect(find.text('옷 색을 아래에서 골라 주세요.'), findsOneWidget);
  });

  testWidgets('쇼핑 후보: 미리 채운 값으로 열리고 owned == false로 저장된다', (tester) async {
    final repo = await pumpForm(
      tester,
      const ItemFormScreen(
        owned: false,
        prefill: Item(
          id: '',
          name: '차콜 코트',
          category: '아우터',
          hex: '#36393B',
          warmth: 3,
          look: '포멀',
        ),
      ),
    );
    expect(find.text('후보 추가'), findsOneWidget);
    await tapSave(tester);
    final saved = repo.created.single;
    expect(saved.owned, isFalse);
    expect(
      (saved.name, saved.category, saved.hex),
      ('차콜 코트', '아우터', '#36393B'),
    );
    expect((saved.warmth, saved.look), (3, '포멀'));
  });

  testWidgets('후보를 수정해도 옷장으로 옮겨지지 않는다', (tester) async {
    final wish = sampleItems.first.copyWith(owned: false, warmth: 3);
    final repo = await pumpForm(tester, ItemFormScreen(initial: wish));
    expect(find.text('후보 수정'), findsOneWidget);
    await tapSave(tester);
    expect(repo.colors.first.owned, isFalse);
    expect(repo.colors.first.warmth, 3);
  });

  testWidgets('저장에 실패하면 안내가 뜨고 입력이 남아 다시 누를 수 있다', (tester) async {
    await pumpForm(
      tester,
      ItemFormScreen(prefill: sampleItems.first),
      failSave: true,
    );
    await tapSave(tester);
    expect(find.textContaining('저장하지 못했습니다'), findsOneWidget);
    expect(fieldText(tester, 'field-name'), '베이지 니트');
    final button = tester.widget<FilledButton>(
      find.byKey(const Key('btn-save')),
    );
    expect(button.onPressed, isNotNull);
  });

  testWidgets('저장 중에 뒤로 가도 옷장까지 닫히지 않고, 저장이 끝나면 돌아온다', (tester) async {
    await tester.pumpWidget(testApp(items: _SlowRepo()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('베이지 니트'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('수정'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('btn-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn-save')));
    await tester.pump(const Duration(milliseconds: 300)); // 응답 100ms 전
    expect(find.text('저장 중…'), findsOneWidget);
    await tester.binding.handlePopRoute(); // 기기의 뒤로
    await tester.pumpAndSettle();
    expect(find.byType(ItemFormScreen), findsNothing);
    expect(find.byType(ItemDetailScreen), findsOneWidget); // 폼 하나만 닫혔다
  });

  testWidgets('저장 중에는 링크 창이 열리지 않는다 (응답이 창을 닫지 않게)', (tester) async {
    await tester.pumpWidget(testApp(items: _SlowRepo()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('베이지 니트'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('수정'));
    await tester.pumpAndSettle();
    final save = tester.widget<FilledButton>(find.byKey(const Key('btn-save')));
    save.onPressed!();
    await tester.pump();
    await tester.tap(find.text('Pinterest · 링크'), warnIfMissed: false);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('field-link')), findsNothing);
    await tester.pumpAndSettle();
    expect(find.byType(ItemDetailScreen), findsOneWidget);
  });

  testWidgets('자주 쓰는 색: 겹치지 않는 바른 색상코드이고, 고른 색을 화면 읽기로 알 수 있다', (tester) async {
    expect(clothColors.length, 18);
    expect(clothColors.values.toSet().length, 18);
    for (final hex in clothColors.values) {
      expect(hex, matches(RegExp(r'^#[0-9A-F]{6}$')));
    }
    final semantics = tester.ensureSemantics();
    await pumpForm(tester, const ItemFormScreen());
    await tapVisible(tester, find.byTooltip('세이지'));
    for (final (name, on) in [('세이지', true), ('네이비', false)]) {
      expect(
        tester.getSemantics(find.byTooltip(name)),
        isSemantics(
          tooltip: name,
          isButton: true,
          hasSelectedState: true,
          isSelected: on,
          hasTapAction: true,
        ),
      );
    }
    semantics.dispose();
  });

  testWidgets('다크패턴 비교: 정직한 버전은 같은 부탁을 제목과 같은 크기로 적는다', (tester) async {
    await pumpForm(tester, const ItemFormScreen());
    tester
        .element(find.byType(ItemFormScreen))
        .read<SettingsViewModel>()
        .setShowDarkPattern(true);
    await tester.pumpAndSettle();
    TextStyle styleOf(String text) =>
        tester.renderObject<RenderParagraph>(find.text(text)).text.style!;
    final title = styleOf('(선택) 혜택 및 제휴 브랜드 정보 받기');
    final detail = styleOf('주 1회 · 설정에서 언제든 끌 수 있어요');
    expect((detail.fontSize, detail.color), (title.fontSize, title.color));
  });

  testWidgets('좁은 화면 · 큰 글자에서도 넘치지 않는다', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await pumpForm(tester, const ItemFormScreen());
    await pasteLink(tester, 'knit');
    expect(tester.takeException(), isNull);
  });
}
