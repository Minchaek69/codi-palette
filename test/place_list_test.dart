// 목록 화면 4상태 테스트 — 가짜 Repository를 넣어 서버 없이 돈다.
import 'package:final_starter/main.dart';
import 'package:final_starter/viewmodels/place_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'fakes.dart';

void main() {
  testWidgets('데이터 상태: 목록이 보이고, 상세에서 누른 즐겨찾기가 목록에도 반영된다', (tester) async {
    await tester.pumpWidget(
      AppRoot(repository: FakePlaceRepository(seed: samplePlaces)),
    );
    await tester.pumpAndSettle();

    expect(find.text('중앙도서관 3층'), findsOneWidget);
    expect(find.text('정문 앞 카페'), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsNWidgets(2));

    // 상세로 이동 → 즐겨찾기 추가
    await tester.tap(find.text('중앙도서관 3층'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('즐겨찾기에 추가'));
    await tester.pumpAndSettle();
    expect(find.text('즐겨찾기 해제'), findsOneWidget);

    // 뒤로 → 목록의 하트도 채워져 있다 (Provider로 같은 상태 공유)
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byIcon(Icons.favorite), findsWidgets);
    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });

  testWidgets('빈 상태: 서버가 빈 배열을 주면 안내가 보인다', (tester) async {
    await tester.pumpWidget(AppRoot(repository: FakePlaceRepository()));
    await tester.pumpAndSettle();

    expect(find.text('아직 저장한 장소가 없습니다.'), findsOneWidget);
  });

  testWidgets('오류 상태: 실패하면 다시 시도 버튼이 보인다', (tester) async {
    await tester.pumpWidget(
      AppRoot(repository: FakePlaceRepository(fail: true)),
    );
    await tester.pumpAndSettle();

    expect(find.text('정보를 불러오지 못했습니다.'), findsOneWidget);
    expect(find.text('다시 시도'), findsOneWidget);
  });

  testWidgets('데모 스위치 empty: 데이터가 있어도 빈 상태를 일부러 볼 수 있다', (tester) async {
    await tester.pumpWidget(
      AppRoot(
        repository: FakePlaceRepository(seed: samplePlaces),
        demoState: DemoState.empty,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('아직 저장한 장소가 없습니다.'), findsOneWidget);
  });
}
