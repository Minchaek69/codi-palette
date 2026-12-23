// 가짜 Repository — 서버 없이 테스트하기 위해 메모리 목록으로 흉내 낸다.
import 'package:codi_palette/data/item_repository.dart';
import 'package:codi_palette/models/item.dart';

class FakeItemRepository implements ItemRepository {
  FakeItemRepository({List<Item>? seed, this.fail = false})
    : colors = [...?seed];

  final List<Item> colors;
  final bool fail; // true면 GET이 실패한다 (오류 상태 테스트)
  final List<Item> created = [];
  int _nextId = 100;

  @override
  Future<List<Item>> fetchAll() async {
    if (fail) throw Exception('가짜 서버 오류');
    return List.of(colors);
  }

  @override
  Future<Item> create(Item draft) async {
    final saved = Item(
      id: '${_nextId++}',
      name: draft.name,
      category: draft.category,
      code: draft.code,
      hex: draft.hex,
      note: draft.note,
      image: draft.image,
    );
    colors.add(saved);
    created.add(saved);
    return saved;
  }

  @override
  Future<Item> update(Item card) async {
    final i = colors.indexWhere((c) => c.id == card.id);
    colors[i] = card;
    return card;
  }
}

const sampleItems = [
  Item(
    id: '1',
    name: '베이지 니트',
    category: '상의',
    code: 'KNT-204',
    hex: '#E8DCC8',
  ),
  Item(
    id: '2',
    name: '카멜 코트',
    category: '아우터',
    code: 'OUT-318',
    hex: '#A9774B',
  ),
];
