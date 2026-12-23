// 데모 모드(서버 없음) Repository 테스트 — GitHub Pages 데모 사이트가 쓰는 메모리 목록이
// GET · POST · PATCH를 json-server처럼 흉내 내는지 확인한다.
import 'package:final_starter/data/memory_place_repository.dart';
import 'package:final_starter/main.dart';
import 'package:final_starter/models/place.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('메모리 Repository: 읽기 → 추가(POST) → 수정(PATCH)', () async {
    final repo = MemoryPlaceRepository();

    // GET: 처음 데이터 4개 (server/db.seed.json과 같음)
    final first = await repo.fetchAll();
    expect(first.length, 4);

    // POST: 새 id가 붙어서 돌아오고, 다시 읽으면 5개
    final created = await repo.create(
      const Place(id: '', title: '신촌 산책길', category: '산책', rating: 4),
    );
    expect(created.id, isNotEmpty);
    expect((await repo.fetchAll()).length, 5);

    // PATCH: 같은 id의 값이 바뀐다
    await repo.update(created.copyWith(rating: 2));
    final after = await repo.fetchAll();
    expect(after.firstWhere((p) => p.id == created.id).rating, 2);
  });

  testWidgets('데모 모드 앱: 서버 없이 목록이 보인다', (tester) async {
    await tester.pumpWidget(AppRoot(repository: MemoryPlaceRepository()));
    await tester.pumpAndSettle();

    expect(find.text('중앙도서관 3층 창가'), findsOneWidget);
    expect(find.text('청송대 산책로'), findsOneWidget);
  });
}
