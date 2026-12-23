// 가짜 Repository — 서버 없이 테스트하기 위해 메모리 목록으로 흉내 낸다.
import 'package:final_starter/data/place_repository.dart';
import 'package:final_starter/models/place.dart';

class FakePlaceRepository implements PlaceRepository {
  FakePlaceRepository({List<Place>? seed, this.fail = false})
    : places = [...?seed];

  final List<Place> places;
  final bool fail; // true면 GET이 실패한다 (오류 상태 테스트)
  final List<Place> created = [];
  int _nextId = 100;

  @override
  Future<List<Place>> fetchAll() async {
    if (fail) throw Exception('가짜 서버 오류');
    return List.of(places);
  }

  @override
  Future<Place> create(Place draft) async {
    final saved = Place(
      id: '${_nextId++}',
      title: draft.title,
      category: draft.category,
      memo: draft.memo,
      rating: draft.rating,
    );
    places.add(saved);
    created.add(saved);
    return saved;
  }

  @override
  Future<Place> update(Place place) async {
    final i = places.indexWhere((p) => p.id == place.id);
    places[i] = place;
    return place;
  }
}

const samplePlaces = [
  Place(id: '1', title: '중앙도서관 3층', category: '공부', rating: 5),
  Place(id: '2', title: '정문 앞 카페', category: '카페', rating: 4),
];
