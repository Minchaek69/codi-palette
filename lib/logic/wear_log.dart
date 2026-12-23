// 입은 기록과 빨래 — 일정에 정해 둔 옷과 일기의 옷을 날짜별로 센다. (추측이 아니라 기록)
import '../models/diary.dart';
import '../models/item.dart';
import '../models/plan.dart';

/// 빨래에 걸리는 날 — 맡긴 날부터 이틀 뒤까지는 추천하지 않는다.
/// 날짜로 끝나므로 '다 말랐어요'를 잊어도 옷이 영영 빠지지 않는다
const laundryDays = 3;

/// [day]에 이 옷이 세탁 중인지
bool inLaundry(Item i, DateTime day) {
  final since = parseDay(i.laundry);
  if (since == null) return false;
  final d = dayOf(day);
  return !d.isBefore(since) && d.isBefore(laundryEnd(since));
}

/// 다시 추천하는 첫날 (날짜로 더해 서머타임에도 하루가 밀리지 않는다)
DateTime laundryEnd(DateTime since) =>
    DateTime(since.year, since.month, since.day + laundryDays);

/// 그날 입을 수 있는 옷만
List<Item> wearableOn(Iterable<Item> closet, DateTime day) => [
  for (final i in closet)
    if (!inLaundry(i, day)) i,
];

class WearLog {
  /// [today]까지(그날 포함)만 센다. 같은 날은 일정과 일기에 다 있어도 한 번이다
  WearLog(List<Plan> plans, List<DiaryEntry> diary, {required DateTime today}) {
    void add(DateTime day, Iterable<String> ids) {
      if (dayOf(day).isAfter(dayOf(today))) return;
      for (final id in ids) {
        (_days[id] ??= {}).add(dayOf(day));
      }
    }

    for (final p in plans) {
      add(p.date, p.outfit);
    }
    for (final e in diary) {
      add(e.date, e.outfit);
    }
  }

  final _days = <String, Set<DateTime>>{};

  int timesOf(String id) => _days[id]?.length ?? 0;

  /// 마지막으로 입은 날 (기록이 없으면 null)
  DateTime? lastOf(String id) =>
      _days[id]?.reduce((a, b) => a.isAfter(b) ? a : b);

  /// 많이 입은 순. 횟수가 같으면 최근에 입은 옷이 먼저다
  List<Item> mostWorn(List<Item> closet) =>
      closet.where((i) => timesOf(i.id) > 0).toList()..sort((a, b) {
        final n = timesOf(b.id).compareTo(timesOf(a.id));
        return n != 0 ? n : lastOf(b.id)!.compareTo(lastOf(a.id)!);
      });

  /// 아직 입은 기록이 없는 옷
  List<Item> neverWorn(List<Item> closet) => [
    for (final i in closet)
      if (timesOf(i.id) == 0) i,
  ];

  /// '3번 입었어요 · 마지막 12/21' — 기록이 없으면 그렇다고 말한다
  String wordFor(String id) {
    final last = lastOf(id);
    return last == null
        ? '아직 입은 기록이 없어요'
        : '${timesOf(id)}번 입었어요 · 마지막 ${last.month}/${last.day}';
  }
}
