// 내 스타일 — /profile의 "myStyle" 칸. 좋아하는 스타일 · 나이대 · 자주 가는 곳을 추천이 읽는다.
import 'package:flutter/foundation.dart' show listEquals;

/// 고를 수 있는 스타일 (최대 [maxStyles]개)
const styleNames = ['미니멀', '캐주얼', '클래식', '스트리트', '스포티', '러블리', '빈티지'];
const maxStyles = 3;

/// 나이대. 말하지 않으면 ''이다
const ageGroups = ['10대', '20대', '30대', '40대 이상'];

/// 자주 가는 곳
const placeNames = ['학교', '회사', '집 근처', '카페', '모임', '운동하는 곳', '야외'];

class MyStyle {
  const MyStyle({this.looks = const [], this.age = '', this.places = const []});

  final List<String> looks; // styleNames 중에서 (고른 순서)
  final String age; // ageGroups 중 하나 또는 ''
  final List<String> places; // placeNames 중에서

  /// 아무것도 고르지 않았으면 추천은 예전 그대로다
  bool get isEmpty => looks.isEmpty && age.isEmpty && places.isEmpty;

  /// 모르는 값은 버린다. 형식이 틀려도 앱이 멈추지 않는다
  static MyStyle fromJson(Object? json) {
    if (json is! Map) return const MyStyle();
    List<String> known(Object? v, List<String> all) => v is! List
        ? const []
        : [
            for (final s in v.whereType<String>().toSet())
              if (all.contains(s)) s,
          ];
    final age = json['age'];
    return MyStyle(
      looks: known(json['looks'], styleNames).take(maxStyles).toList(),
      age: ageGroups.contains(age) ? age as String : '',
      places: known(json['places'], placeNames),
    );
  }

  Map<String, Object?> toJson() => {
    'looks': looks,
    'age': age,
    'places': places,
  };

  MyStyle copyWith({List<String>? looks, String? age, List<String>? places}) =>
      MyStyle(
        looks: looks ?? this.looks,
        age: age ?? this.age,
        places: places ?? this.places,
      );

  @override
  bool operator ==(Object other) =>
      other is MyStyle &&
      listEquals(other.looks, looks) &&
      other.age == age &&
      listEquals(other.places, places);

  @override
  int get hashCode =>
      Object.hash(Object.hashAll(looks), age, Object.hashAll(places));
}
