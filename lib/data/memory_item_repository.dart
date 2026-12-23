// 메모리 Repository — 서버 없이 도는 데모 사이트(GitHub Pages)용.
// test/fakes.dart의 가짜와 같은 방식: List 하나에 넣고 빼며 GET · POST · PATCH를 흉내 낸다.
// 수업 과제의 "json-server에서 읽고 쓰기"는 HttpItemRepository로 한다. 이 파일은 데모 전용이다.
import '../models/item.dart';
import 'item_repository.dart';

class MemoryItemRepository implements ItemRepository {
  MemoryItemRepository({List<Item>? seed}) : _cards = [...(seed ?? demoItems)];

  final List<Item> _cards;
  int _nextId = 100;

  // 진짜 서버처럼 조금 기다린다 → 로딩 상태가 잠깐 보인다
  static const _latency = Duration(milliseconds: 400);

  @override
  Future<List<Item>> fetchAll() async {
    await Future<void>.delayed(_latency);
    return List.of(_cards); // 복사본을 준다 (화면이 원본을 직접 못 바꾸게)
  }

  @override
  Future<Item> create(Item draft) async {
    await Future<void>.delayed(_latency);
    // 서버가 id를 붙여 주는 것처럼 여기서 붙인다
    final saved = Item(
      id: '${_nextId++}',
      name: draft.name,
      category: draft.category,
      code: draft.code,
      hex: draft.hex,
      note: draft.note,
      image: draft.image,
    );
    _cards.add(saved);
    return saved;
  }

  @override
  Future<Item> update(Item card) async {
    await Future<void>.delayed(_latency);
    final i = _cards.indexWhere((c) => c.id == card.id);
    if (i < 0) throw Exception('id ${card.id}인 항목이 없습니다');
    _cards[i] = card;
    return card;
  }
}

/// 데모 사이트의 처음 데이터 (server/db.seed.json과 같은 내용)
const demoItems = [
  Item(
    id: '1',
    name: '베이지 니트',
    category: '상의',
    code: 'KNT-204',
    hex: '#E8DCC8',
    note: '데일리 기본. 코디 1순위.',
  ),
  Item(
    id: '2',
    name: '카멜 코트',
    category: '아우터',
    code: 'OUT-318',
    hex: '#A9774B',
    note: '겨울 메인 아우터.',
  ),
  Item(
    id: '3',
    name: '차콜 슬랙스',
    category: '하의',
    code: 'PNT-900',
    hex: '#36393B',
    note: '어디든 무난.',
  ),
  Item(
    id: '4',
    name: '아이보리 셔츠',
    category: '상의',
    code: 'SHT-101',
    hex: '#F5F1E6',
    note: '',
  ),
];
