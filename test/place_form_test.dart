// 폼 검증 테스트 — 잘못 입력하면 안내가 뜨고, 바르게 입력하면 POST(가짜)가 불리고 목록이 갱신된다.
import 'package:final_starter/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  testWidgets('빈 칸으로 저장하면 검증 안내가 뜨고 저장되지 않는다', (tester) async {
    final repo = FakePlaceRepository(seed: samplePlaces);
    await tester.pumpWidget(AppRoot(repository: repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('추가'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn-save')));
    await tester.pumpAndSettle();

    expect(find.text('이름을 입력하세요.'), findsOneWidget);
    expect(find.text('카테고리를 고르세요.'), findsOneWidget);
    expect(repo.created, isEmpty);

    // 1글자는 너무 짧다
    await tester.enterText(find.byKey(const Key('field-title')), '가');
    await tester.tap(find.byKey(const Key('btn-save')));
    await tester.pumpAndSettle();
    expect(find.text('이름은 2자 이상이어야 합니다.'), findsOneWidget);
  });

  testWidgets('바르게 입력하면 저장(POST) 후 목록에 새 항목이 보인다', (tester) async {
    final repo = FakePlaceRepository(seed: samplePlaces);
    await tester.pumpWidget(AppRoot(repository: repo));
    await tester.pumpAndSettle();

    await tester.tap(find.text('추가'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('field-title')), '신촌 산책길');
    await tester.tap(find.byKey(const Key('field-category')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('산책').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('btn-save')));
    await tester.pumpAndSettle();

    expect(repo.created.single.title, '신촌 산책길');
    expect(find.text('신촌 산책길'), findsOneWidget); // 목록으로 돌아와 갱신됨
  });
}
