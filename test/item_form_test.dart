// 폼 검증 테스트 — 잘못 입력하면 안내가 뜨고, 바르게 입력하면 POST(가짜)가 불리고 목록이 갱신된다.
import 'package:codi_palette/main.dart';
import 'package:codi_palette/viewmodels/settings_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

void main() {
  testWidgets('빈 칸으로 저장하면 검증 안내가 뜨고 저장되지 않는다', (tester) async {
    final repo = FakeItemRepository(seed: sampleItems);
    await tester.pumpWidget(AppRoot(repository: repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('아이템 추가'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn-save')));
    await tester.pumpAndSettle();

    expect(find.text('아이템명을 입력하세요.'), findsOneWidget);
    expect(find.text('종류를 고르세요.'), findsOneWidget);
    expect(repo.created, isEmpty);

    // 1글자는 너무 짧다
    await tester.enterText(find.byKey(const Key('field-name')), '가');
    // 오류 안내로 폼이 길어져 버튼이 화면 밖으로 밀리므로 스크롤한다
    await tester.ensureVisible(find.byKey(const Key('btn-save')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn-save')));
    await tester.pumpAndSettle();
    expect(find.text('아이템명은 2자 이상이어야 합니다.'), findsOneWidget);
  });

  testWidgets('색상코드 형식이 틀리면 안내가 뜬다', (tester) async {
    final repo = FakeItemRepository(seed: sampleItems);
    await tester.pumpWidget(AppRoot(repository: repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('아이템 추가'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('field-name')), '라이트 베이지');
    await tester.enterText(find.byKey(const Key('field-hex')), '#XYZ');
    await tester.tap(find.byKey(const Key('btn-save')));
    await tester.pumpAndSettle();
    expect(find.textContaining('#RRGGBB 형식입니다'), findsOneWidget);
    expect(repo.created, isEmpty);
  });

  testWidgets('바르게 입력하면 저장(POST) 후 목록에 새 색이 보인다', (tester) async {
    final repo = FakeItemRepository(seed: sampleItems);
    await tester.pumpWidget(AppRoot(repository: repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('아이템 추가'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('field-name')), '카키 셔츠');
    await tester.tap(find.byKey(const Key('field-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('포인트').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('field-hex')), '#9CAE8E');
    await tester.tap(find.byKey(const Key('btn-save')));
    await tester.pumpAndSettle();

    expect(repo.created.single.name, '카키 셔츠');
    expect(repo.created.single.hex, '#9CAE8E');
    expect(find.text('카키 셔츠'), findsOneWidget); // 목록으로 돌아와 갱신됨
  });

  testWidgets('폼이 길어 위 칸이 화면 밖에 있어도 검증에서 빠지지 않는다', (tester) async {
    tester.view.physicalSize = const Size(390, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final repo = FakeItemRepository(seed: sampleItems);
    await tester.pumpWidget(AppRoot(repository: repo));
    await tester.pumpAndSettle();
    // 다크패턴 예시를 켜면 폼이 더 길어진다
    tester
        .element(find.text('아이템 추가'))
        .read<SettingsViewModel>()
        .setShowDarkPattern(true);

    await tester.tap(find.text('아이템 추가'));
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
}
