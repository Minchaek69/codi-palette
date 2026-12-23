// 영감 사진 하나 — server/db.json의 "looks" 한 항목.
// 마음에 든 코디 사진과, 거기서 읽은 윗옷 · 아래옷 · 신발 자리의 색을 함께 둔다.

class LookPhoto {
  const LookPhoto({
    required this.id,
    required this.image,
    this.title = '',
    this.top = '',
    this.bottom = '',
    this.shoes = '',
  });

  final String id;
  final String image; // https 주소 또는 data:image/…
  final String title;
  final String top; // '#RRGGBB' 또는 '' (색을 못 읽음)
  final String bottom;
  final String shoes;

  static LookPhoto? fromJson(Object? json) {
    if (json is! Map || json['id'] == null) return null;
    final image = json['image'];
    if (image is! String || image.isEmpty) return null;
    String text(String key) => json[key] is String ? json[key] as String : '';
    return LookPhoto(
      id: '${json['id']}',
      image: image,
      title: text('title'),
      top: text('top'),
      bottom: text('bottom'),
      shoes: text('shoes'),
    );
  }

  Map<String, Object?> toJson() => {
    'image': image,
    'title': title,
    'top': top,
    'bottom': bottom,
    'shoes': shoes,
  };

  LookPhoto withId(String id) => LookPhoto(
    id: id,
    image: image,
    title: title,
    top: top,
    bottom: bottom,
    shoes: shoes,
  );
}
