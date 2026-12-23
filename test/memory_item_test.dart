// 데모 모드(서버 없음) Repository 테스트 — GitHub Pages 데모 사이트가 쓰는 메모리 목록이
// GET · POST · PATCH를 json-server처럼 흉내 내는지 확인한다.
import 'package:codi_palette/data/memory_item_repository.dart';
import 'package:codi_palette/main.dart';
import 'package:codi_palette/models/item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('메모리 Repository: 읽기 → 추가(POST) → 수정(PATCH)', () async {
    final repo = MemoryItemRepository();

    // GET: 처음 데이터 4개 (server/db.seed.json과 같은 색들)
    final first = await repo.fetchAll();
    expect(first.length, 4);

    // POST: 새 id가 붙어서 돌아오고, 다시 읽으면 5개
    final created = await repo.create(
      const Item(id: '', name: '카키 셔츠', category: '포인트', hex: '#9CAE8E'),
    );
    expect(created.id, isNotEmpty);
    expect((await repo.fetchAll()).length, 5);

    // PATCH: 같은 id의 값이 바뀐다
    await repo.update(created.copyWith(note: '봄 포인트'));
    final after = await repo.fetchAll();
    expect(after.firstWhere((c) => c.id == created.id).note, '봄 포인트');
  });

  testWidgets('데모 모드 앱: 서버 없이 목록이 보인다', (tester) async {
    await tester.pumpWidget(AppRoot(repository: MemoryItemRepository()));
    await tester.pumpAndSettle();

    expect(find.text('베이지 니트'), findsOneWidget);
    expect(find.text('아이보리 셔츠'), findsOneWidget);
  });
}
