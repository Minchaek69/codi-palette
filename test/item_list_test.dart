// 목록 화면 4상태 테스트 — 가짜 Repository를 넣어 서버 없이 돈다.
import 'package:codi_palette/main.dart';
import 'package:codi_palette/viewmodels/item_view_model.dart';
import 'package:codi_palette/widgets/garment.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  testWidgets('데이터 상태: 목록이 보이고, 상세에서 담은 팔레트가 목록에도 반영된다', (tester) async {
    await tester.pumpWidget(
      AppRoot(repository: FakeItemRepository(seed: sampleItems)),
    );
    await tester.pumpAndSettle();

    expect(find.text('베이지 니트'), findsOneWidget);
    expect(find.text('카멜 코트'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsNWidgets(2));

    // 상세로 이동 → 코디에 담기
    await tester.tap(find.text('베이지 니트'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('코디에 담기'));
    await tester.pumpAndSettle();
    expect(find.text('코디에서 빼기'), findsOneWidget);

    // 뒤로 → 목록의 하트도 채워져 있다 (Provider로 같은 상태 공유)
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsWidgets);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });

  testWidgets('빈 상태: 서버가 빈 배열을 주면 안내가 보인다', (tester) async {
    await tester.pumpWidget(AppRoot(repository: FakeItemRepository()));
    await tester.pumpAndSettle();

    expect(find.text('아직 저장한 아이템이 없습니다.'), findsOneWidget);
  });

  testWidgets('오류 상태: 실패하면 다시 시도 버튼이 보인다', (tester) async {
    await tester.pumpWidget(
      AppRoot(repository: FakeItemRepository(fail: true)),
    );
    await tester.pumpAndSettle();

    expect(find.text('정보를 불러오지 못했습니다.'), findsOneWidget);
    expect(find.text('다시 시도'), findsOneWidget);
  });

  testWidgets('데모 스위치 empty: 데이터가 있어도 빈 상태를 일부러 볼 수 있다', (tester) async {
    await tester.pumpWidget(
      AppRoot(
        repository: FakeItemRepository(seed: sampleItems),
        demoState: DemoState.empty,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('아직 저장한 아이템이 없습니다.'), findsOneWidget);
  });

  testWidgets('스타일 전환: 옷장으로 바꿔도 같은 아이템과 담은 코디가 유지된다', (tester) async {
    await tester.pumpWidget(
      AppRoot(repository: FakeItemRepository(seed: sampleItems)),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Garment), findsNothing); // 처음은 색 띠
    await tester.tap(find.byIcon(Icons.favorite_border).first);
    await tester.pumpAndSettle();

    await tester.tap(find.text('옷장'));
    await tester.pumpAndSettle();

    expect(find.byType(Garment), findsNWidgets(2));
    expect(find.text('베이지 니트'), findsOneWidget);
    expect(find.byIcon(Icons.favorite), findsOneWidget);
  });
}
