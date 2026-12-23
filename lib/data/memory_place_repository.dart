// 메모리 Repository — 서버 없이 도는 데모 사이트(GitHub Pages)용.
// test/fakes.dart의 가짜와 같은 방식: List 하나에 넣고 빼며 GET · POST · PATCH를 흉내 낸다.
// 수업 과제의 "json-server에서 읽고 쓰기"는 HttpPlaceRepository로 한다. 이 파일은 데모 전용이다.
import '../models/place.dart';
import 'place_repository.dart';

class MemoryPlaceRepository implements PlaceRepository {
  MemoryPlaceRepository({List<Place>? seed}) : _places = [...(seed ?? demoPlaces)];

  final List<Place> _places;
  int _nextId = 100;

  // 진짜 서버처럼 조금 기다린다 → 로딩 상태가 잠깐 보인다
  static const _latency = Duration(milliseconds: 400);

  @override
  Future<List<Place>> fetchAll() async {
    await Future<void>.delayed(_latency);
    return List.of(_places); // 복사본을 준다 (화면이 원본을 직접 못 바꾸게)
  }

  @override
  Future<Place> create(Place draft) async {
    await Future<void>.delayed(_latency);
    // 서버가 id를 붙여 주는 것처럼 여기서 붙인다
    final saved = Place(
      id: '${_nextId++}',
      title: draft.title,
      category: draft.category,
      memo: draft.memo,
      rating: draft.rating,
    );
    _places.add(saved);
    return saved;
  }

  @override
  Future<Place> update(Place place) async {
    await Future<void>.delayed(_latency);
    final i = _places.indexWhere((p) => p.id == place.id);
    if (i < 0) throw Exception('id ${place.id}인 항목이 없습니다');
    _places[i] = place;
    return place;
  }
}

/// 데모 사이트의 처음 데이터 (server/db.seed.json과 같은 내용)
const demoPlaces = [
  Place(
    id: '1',
    title: '중앙도서관 3층 창가',
    category: '공부',
    memo: '콘센트 많음. 시험 기간엔 아침 일찍.',
    rating: 5,
  ),
  Place(
    id: '2',
    title: '정문 앞 작은 카페',
    category: '카페',
    memo: '라테가 맛있다.',
    rating: 4,
  ),
  Place(
    id: '3',
    title: '학생회관 지하 식당',
    category: '식당',
    memo: '점심 12시 전에 가기.',
    rating: 3,
  ),
  Place(id: '4', title: '청송대 산책로', category: '산책', rating: 5),
];
