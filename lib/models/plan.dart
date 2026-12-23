// 일정 하나 — server/db.json의 "plans" 한 항목. 일정 종류가 옷의 분위기(look)를 정한다.

class Plan {
  const Plan({
    required this.id,
    required this.title,
    required this.date,
    this.time = '',
    this.type = '일상',
    this.city = '',
    this.note = '',
    this.outfit = const [],
    this.nights = 1,
    this.packed = const [],
    this.dress = '',
    this.mood = '',
  });

  final String id;
  final String title;
  final DateTime date; // 날짜만 쓴다 (시각은 time)
  final String time; // 'HH:mm' 또는 '' (하루 종일)
  final String type; // planTypes의 키
  final String city; // cities의 이름, ''이면 내 기본 도시
  final String note;
  final List<String> outfit; // 입기로 정한 옷의 id (비어 있으면 아직 안 정함)
  final int nights; // 여행이면 몇 밤 자는지 (0 = 당일)
  final List<String> packed; // 가방에 넣었다고 표시한 옷의 id · 챙길 것의 이름
  final String dress; // 드레스코드 (lib/logic/dress.dart의 이름, 없으면 '')
  final String mood; // 직접 고른 옷차림 (planMoods의 키, 없으면 '' — 종류를 따른다)

  /// 이 일정에 어울리는 옷 분위기
  String get look => lookFor(type, mood);

  /// 형식이 틀린 항목은 null (앱이 멈추지 않게)
  static Plan? fromJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final title = json['title'];
    final date = parseDay(json['date']);
    if (id == null || title is! String || date == null) return null;
    final time = json['time'];
    final type = json['type'];
    final city = json['city'];
    final note = json['note'];
    final outfit = json['outfit'];
    final nights = json['nights'];
    final packed = json['packed'];
    final dress = json['dress'];
    final mood = json['mood'];
    return Plan(
      id: '$id',
      title: title,
      date: date,
      time:
          time is String && RegExp(r'^([01]\d|2[0-3]):[0-5]\d$').hasMatch(time)
          ? time
          : '',
      type: planTypes.containsKey(type) ? type as String : '일상',
      city: city is String ? city : '',
      note: note is String ? note : '',
      outfit: outfit is List
          ? [
              for (final o in outfit)
                if (o != null) '$o',
            ]
          : const [],
      nights: nights is int ? nights.clamp(0, maxNights) : 1,
      packed: packed is List
          ? [
              for (final p in packed)
                if (p != null) '$p',
            ]
          : const [],
      dress: dress is String ? dress : '',
      mood: planMoods.containsKey(mood) ? mood as String : '',
    );
  }

  Map<String, Object?> toJson() => {
    'title': title,
    'date': dayKey(date),
    'time': time,
    'type': type,
    'city': city,
    'note': note,
    'outfit': outfit,
    'nights': nights,
    'packed': packed,
    'dress': dress,
    'mood': mood,
  };

  Plan copyWith({
    String? id,
    String? title,
    DateTime? date,
    String? time,
    String? type,
    String? city,
    String? note,
    List<String>? outfit,
    int? nights,
    List<String>? packed,
    String? dress,
    String? mood,
  }) => Plan(
    id: id ?? this.id,
    title: title ?? this.title,
    date: date ?? this.date,
    time: time ?? this.time,
    type: type ?? this.type,
    city: city ?? this.city,
    note: note ?? this.note,
    outfit: outfit ?? this.outfit,
    nights: nights ?? this.nights,
    packed: packed ?? this.packed,
    dress: dress ?? this.dress,
    mood: mood ?? this.mood,
  );
}

/// 가방 싸기에서 고를 수 있는 가장 긴 여행 (3박 4일)
const maxNights = 3;

/// 일정 종류 → 어울리는 옷 분위기 (itemLooks)
const planTypes = {
  '일상': '캐주얼',
  '학교·출근': '단정',
  '발표·면접': '포멀',
  '데이트': '단정',
  '모임': '캐주얼',
  '경조사': '포멀',
  '운동': '운동',
  '여행': '캐주얼',
};

/// 같은 모임이라도 격식이 다르다 — 직접 고르면 종류보다 먼저 따른다
const planMoods = {'격식 있게': '포멀', '단정하게': '단정', '편하게': '캐주얼'};

/// 종류와 옷차림 → 옷 분위기. 운동하는 날은 늘 운동복이다
String lookFor(String type, [String mood = '']) => type == '운동'
    ? planTypes[type]!
    : planMoods[mood] ?? planTypes[type] ?? '캐주얼';

/// 시각을 뗀 날짜
DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

/// 날짜 → 'yyyy-MM-dd' (서버 저장 · 비교용)
String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// 'yyyy-MM-dd' → 날짜. 없는 날짜(02-31)나 틀린 형식은 null
DateTime? parseDay(Object? v) {
  if (v is! String || !RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(v)) return null;
  final p = v.split('-').map(int.parse).toList();
  final d = DateTime(p[0], p[1], p[2]);
  return dayKey(d) == v ? d : null;
}

const _weekdays = ['월', '화', '수', '목', '금', '토', '일'];
String weekdayLabel(DateTime d) => _weekdays[d.weekday - 1];

/// '12월 24일 (목)'
String dayLabel(DateTime d) => '${d.month}월 ${d.day}일 (${weekdayLabel(d)})';
