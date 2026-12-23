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
    final saved = draft.copyWith(id: '${_nextId++}');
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

  @override
  Future<void> delete(String id) async {
    await Future<void>.delayed(_latency);
    _cards.removeWhere((c) => c.id == id);
  }
}

/// 데모 사이트의 처음 데이터 (server/db.seed.json과 같은 내용)
const demoItems = [
  Item(
    id: '1',
    name: '오트밀 니트',
    category: '상의',
    code: 'KNT-204',
    hex: '#E4DED4',
    note: '데일리 기본.',
    warmth: 3,
    look: '단정',
  ),
  Item(
    id: '2',
    name: '블랙 롱코트',
    category: '아우터',
    code: 'OUT-318',
    hex: '#26272B',
    note: '겨울 메인 아우터.',
    warmth: 3,
    look: '단정',
  ),
  Item(
    id: '3',
    name: '차콜 와이드 슬랙스',
    category: '하의',
    code: 'PNT-900',
    hex: '#4A4D54',
    note: '어디든 무난.',
    warmth: 2,
    look: '포멀',
  ),
  Item(
    id: '4',
    name: '화이트 셔츠',
    category: '상의',
    code: 'SHT-101',
    hex: '#F4F4F1',
    note: '',
    warmth: 1,
    look: '포멀',
  ),
  Item(
    id: '5',
    name: '버터 니트',
    category: '상의',
    code: 'KNT-507',
    hex: '#ECE2B4',
    note: '은은한 포인트.',
    warmth: 3,
    look: '단정',
  ),
  Item(
    id: '6',
    name: '워싱 데님',
    category: '하의',
    code: 'DNM-221',
    hex: '#9FB1C7',
    note: '봄·가을.',
    warmth: 2,
    look: '캐주얼',
  ),
  Item(
    id: '7',
    name: '블랙 로퍼',
    category: '신발',
    code: 'SHO-330',
    hex: '#2D2D30',
    note: '어디든 깔끔하게.',
    warmth: 2,
    look: '단정',
  ),
  Item(
    id: '8',
    name: '라일락 가디건',
    category: '상의',
    code: 'KNT-414',
    hex: '#CBC3DB',
    note: '포인트 상의.',
    warmth: 2,
    look: '단정',
  ),
  Item(
    id: '9',
    name: '세이지 카고 팬츠',
    category: '하의',
    code: 'PNT-620',
    hex: '#A9B2A1',
    note: '편하고 넉넉한 핏.',
    warmth: 2,
    look: '캐주얼',
  ),
  Item(
    id: '10',
    name: '라이트그레이 코트',
    category: '아우터',
    code: 'OUT-511',
    hex: '#C5C8CD',
    note: '격식 있는 날.',
    warmth: 2,
    look: '포멀',
  ),
  Item(
    id: '11',
    name: '멜란지 맨투맨',
    category: '상의',
    code: 'SWT-115',
    hex: '#B7BABF',
    note: '편한 날.',
    warmth: 2,
    look: '캐주얼',
  ),
  Item(
    id: '12',
    name: '실버 스니커즈',
    category: '신발',
    code: 'SHO-102',
    hex: '#DADDE1',
    note: '',
    warmth: 2,
    look: '캐주얼',
  ),
  Item(
    id: '13',
    name: '스카이 숏패딩',
    category: '아우터',
    code: 'OUT-720',
    hex: '#B7CADA',
    note: '한파용.',
    warmth: 3,
    look: '캐주얼',
  ),
  Item(
    id: '14',
    name: '네이비 머플러',
    category: '포인트',
    code: 'ACC-041',
    hex: '#3B4660',
    note: '목이 추운 날.',
    warmth: 3,
    look: '단정',
  ),
  Item(
    id: '15',
    name: '버건디 니트',
    category: '상의',
    code: '',
    hex: '#7A3B45',
    note: '살까 고민 중.',
    warmth: 3,
    look: '단정',
    owned: false,
  ),
];
