// 코디 일기 ViewModel — DiaryViewModel은 일기 전체, DiaryEditor는 지금 꾸미는 한 장.
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../data/diary_repository.dart';
import '../data/item_repository.dart' show ServerException;
import '../data/photo_sticker.dart';
import '../models/diary.dart';
import '../models/item.dart';
import '../models/plan.dart';

/// 저장 · 삭제가 안 된 까닭. 서버가 알려 준 것이 있으면 그 말을, 없으면(연결 문제) [otherwise]
String diaryError(Object e, String otherwise) =>
    e is ServerException ? '$e' : otherwise;

class DiaryViewModel extends ChangeNotifier {
  DiaryViewModel(
    this._repo, {
    DateTime Function()? now,
    this.cutOut = makePersonSticker,
    this.ratioOf = photoRatioOf,
    this.shrink = smallPhoto,
  }) : _now = now ?? DateTime.now {
    load();
  }

  final DiaryRepository _repo;
  final DateTime Function() _now;

  /// 사진 → 나만 오린 스티커 (깔끔하게 못 오리면 null). 테스트에서는 가짜로 바꾼다
  final Future<String?> Function(String image) cutOut;
  final Future<double?> Function(String image) ratioOf;
  final Future<String> Function(String image) shrink;

  DateTime get today => dayOf(_now());

  late Future<List<DiaryEntry>> _entriesFuture;

  /// FutureBuilder용 (로딩 · 오류 · 빈 · 데이터)
  Future<List<DiaryEntry>> get entriesFuture => _entriesFuture;

  List<DiaryEntry> _entries = const [];

  /// 최근 날짜부터
  List<DiaryEntry> get entries => List.unmodifiable(_entries);

  int _loadNo = 0; // 늦게 온 옛 응답을 가려낸다

  void load() {
    _entriesFuture = _fetch(++_loadNo)..ignore(); // 오류는 화면이 보여 준다
    notifyListeners();
  }

  Future<List<DiaryEntry>> _fetch(int no) async {
    final list = await _repo.fetchAll();
    if (no != _loadNo) return _entriesFuture;
    _keep(list);
    return _entries;
  }

  void _keep(List<DiaryEntry> list) {
    _entries = [...list]..sort((a, b) => b.date.compareTo(a.date));
    notifyListeners();
  }

  DiaryEntry? entryOn(DateTime day) {
    for (final e in _entries) {
      if (dayKey(e.date) == dayKey(day)) return e;
    }
    return null;
  }

  /// 그달의 장 수
  int countIn(DateTime month) => _entries
      .where((e) => e.date.year == month.year && e.date.month == month.month)
      .length;

  /// 그날의 일기가 있으면 고치고 없으면 만든다.
  /// 사진이 커서 전체를 다시 읽지 않고, 돌려받은 한 장만 바꿔 끼운다.
  Future<DiaryEntry> save(DiaryEntry entry) async {
    final old = entryOn(entry.date);
    final clothes = [
      for (final c in entry.clothes) c.withImage(await shrink(c.image)),
    ];
    final draft = entry.copyWith(id: old?.id, clothes: clothes, slot: false);
    final saved = old == null
        ? await _create(draft)
        : await _update(draft, withPhoto: old.photo != draft.photo);
    _replace(saved, old?.id);
    return saved;
  }

  final _sent = <String, Set<String>>{}; // 날짜 → 답을 받지 못한 채 보낸 일기

  static String _bodyOf(DiaryEntry e) => jsonEncode(e.toJson());

  Future<DiaryEntry> _create(DiaryEntry draft) async {
    final id = dayKey(draft.date), body = _bodyOf(draft);
    try {
      return await _repo.create(draft);
    } catch (_) {
      // 서버는 저장했는데 답만 못 받았을 수 있다. 그대로 다시 만들면 같은 id라 늘 거절된다
      final sent = (_sent[id] ??= {})..add(body);
      DiaryEntry? there;
      try {
        there = await _repo.fetchOne(id);
      } catch (_) {
        // 연결이 끊겼다 → 처음 오류를 알린다
      }
      if (there == null) rethrow;
      final now = _bodyOf(there);
      if (now == body) return there; // 방금 것이 이미 들어가 있다
      _replace(there, null);
      if (sent.contains(now)) return _repo.update(draft.copyWith(id: there.id));
      throw const ServerException(
        409,
        '이날의 일기가 다른 기기에서 먼저 저장됐어요. 다시 저장하면 지금 쓴 것으로 바뀌어요.',
      );
    }
  }

  Future<DiaryEntry> _update(
    DiaryEntry draft, {
    required bool withPhoto,
  }) async {
    try {
      return await _repo.update(draft, withPhoto: withPhoto);
    } on ServerException catch (e) {
      if (e.statusCode != 404) rethrow;
      return _repo.create(draft); // 다른 기기에서 지운 날 → 사진까지 새로 적는다
    }
  }

  void _replace(DiaryEntry saved, String? oldId) {
    _loadNo++; // 저장 전에 떠난 읽기가 새 일기를 덮지 않게 한다
    _keep([
      for (final e in _entries)
        if (e.id != oldId && e.id != saved.id) e,
      saved,
    ]);
    _entriesFuture = SynchronousFuture(_entries);
  }

  Future<void> delete(String id) async {
    await _repo.delete(id);
    _loadNo++;
    _keep([
      for (final e in _entries)
        if (e.id != id) e,
    ]);
    _entriesFuture = SynchronousFuture(_entries);
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners(); // 화면이 닫힌 뒤 온 응답은 알리지 않는다
  }
}

/// 원본 사진과 오린 스티커 (못 오렸으면 스티커는 null)
typedef _Shot = ({
  String original,
  double? ratio,
  String? sticker,
  double? stickerRatio,
});

/// 되돌릴 한 걸음 — 쪽의 모습과 그때의 사진
typedef _Step = ({DiaryEntry entry, _Shot? shot});

/// 오리기를 기다리는 가장 긴 시간. 답이 없으면 사진을 그대로 쓴다
const _cutLimit = Duration(seconds: 20);

/// 꾸미는 중인 한 장 — 사진 오리기 · 스티커 옮기기 · 되돌리기 · 저장
class DiaryEditor extends ChangeNotifier {
  /// [slot]이면 사진이 들어올 자리를 비워 두고 시작한다
  DiaryEditor(
    this._vm,
    DiaryEntry start, {
    required this.isNew,
    bool slot = false,
  }) : _entry = start.copyWith(slot: slot),
       _saved = start;

  final DiaryViewModel _vm;
  final bool isNew;

  DiaryEntry _entry;
  DiaryEntry get entry => _entry;
  DiaryEntry _saved; // 마지막으로 저장된 모습 (바뀐 것이 있는지 견준다)

  String? _selected; // 고른 스티커 (figureKey 또는 옷의 id)
  String? get selected => _selected;

  String? _notice; // 못 오렸을 때 등 사진 밑에 적는 말
  String? get notice => _notice;

  bool _saving = false;
  bool get saving => _saving;

  bool _clothesTouched = false; // 직접 고른 옷은 일정의 옷으로 덮지 않는다

  bool get dirty => _signature(_entry) != _signature(_saved);
  static String _signature(DiaryEntry e) =>
      '${jsonEncode(e.toJson()..remove('photo'))}${e.photo.hashCode}';

  // ── 되돌리기 (글은 자판의 되돌리기에 맡긴다) ──
  final List<_Step> _past = [];
  bool get canUndo => _past.isNotEmpty;

  void _remember([DiaryEntry? before]) {
    _notice = null; // 다른 것을 꾸미기 시작했으니 지난 안내는 치운다
    _past.add((entry: before ?? _entry, shot: _shot));
    if (_past.length > 30) _past.removeAt(0);
  }

  void undo() {
    if (_past.isEmpty || _saving) return;
    _dropCut(); // 오리는 중이었으면 그 결과는 버린다
    _notice = null;
    final now = _entry, back = _past.removeLast();
    _entry = back.entry.copyWith(title: now.title, text: now.text);
    _shot = back.shot;
    if (!_entry.allPlaces.containsKey(_selected)) _selected = null;
    notifyListeners();
  }

  // ── 처음 채우기: 그날의 날씨 · 일정 · 입기로 한 옷 ──
  void prefill({DiaryWeather? weather, String? plan, List<Item>? clothes}) {
    DiaryEntry fill(DiaryEntry e) => e.copyWith(
      weather: weather == null ? null : () => weather,
      plan: plan,
      clothes: clothes == null || _clothesTouched
          ? null
          : [for (final i in clothes) DiaryCloth.of(i)],
    );
    _entry = fill(_entry);
    // 되돌려도 늦게 도착한 날씨와 옷이 사라지지 않게 지난 모습에도 채운다
    for (final (i, p) in _past.indexed) {
      _past[i] = (entry: fill(p.entry), shot: p.shot);
    }
    _saved = fill(_saved); // 저절로 들어온 것은 '바꾼 것'으로 치지 않는다
    notifyListeners();
  }

  /// 다른 날로 옮긴다 (새 일기만). 날씨와 일정은 그날 것으로 다시 채운다
  void setDate(DateTime day) {
    if (_saving) return;
    _entry = _entry.copyWith(
      date: day,
      weather: () => null,
      plan: '',
      clothes: _clothesTouched ? null : const [],
    );
    _past.clear();
    _selected = null;
    notifyListeners();
  }

  void setTitle(String v) => _write(_entry.copyWith(title: v));
  void setText(String v) => _write(_entry.copyWith(text: v));
  void _write(DiaryEntry e) {
    _entry = e;
    notifyListeners();
  }

  // ── 사진 ──
  int _turn = 0; // 몇 번째 사진인지 — 늦게 끝난 옛 사진은 버린다
  _Shot? _shot; // 지금 붙은 사진의 원본과 스티커 (둘 사이를 오갈 때 쓴다)

  ({String photo, double? ratio, bool fresh})? _pending; // 오리는 중인 사진
  bool get cutting => _pending != null;

  /// 화면에 그릴 모습 — 오리는 동안에도 종이 색과 글은 바로 바뀌어 보인다
  DiaryEntry get shown => switch (_pending) {
    null => _entry,
    final p => _withPhoto(p.photo, p.ratio, fresh: p.fresh),
  };

  /// 오려 본 사진만 원본 ↔ 스티커를 오갈 수 있다 (못 오린 사진은 또 해도 같다)
  bool get canToggle =>
      !cutting && _shot?.sticker != null && _entry.photo.isNotEmpty;
  bool get showsSticker => canToggle && _entry.photo == _shot!.sticker;

  DiaryEntry _withPhoto(String photo, double? ratio, {bool fresh = false}) {
    // 사진이 처음 들어오면 옷도 사람 곁으로 다시 자리를 잡는다
    if (fresh) {
      return _entry.copyWith(
        photo: photo,
        photoRatio: ratio,
        layout: 0,
        places: const {},
        slot: false,
      );
    }
    final next = _entry.copyWith(photo: photo, photoRatio: ratio);
    final at = next.places[figureKey];
    if (at == null || next.photoRatio == _entry.photoRatio) return next;
    // 손으로 옮긴 자리는 지키고, 모양이 다른 사진이면 키를 맞춘 뒤 종이 안에 들어오게 줄인다
    final (_, tall) = at.sizeOf(_entry.photoRatio);
    final scale = math.max(tall, math.min(tall * next.photoRatio, 0.94));
    return next.copyWith(
      places: {
        ...next.places,
        figureKey: at.copyWith(scale: scale).inside(next.photoRatio),
      },
    );
  }

  void _dropCut() {
    _turn++;
    _pending = null;
  }

  Future<void> usePhoto(String image) async {
    if (_saving) return;
    final turn = ++_turn;
    _notice = null;
    _selected = null;
    final fresh = _entry.photo.isEmpty;
    void show(double? ratio) {
      _pending = (photo: image, ratio: ratio, fresh: fresh);
      notifyListeners();
    }

    show(null);
    final ratio = await _vm.ratioOf(image);
    if (turn != _turn || _disposed) return;
    show(ratio);

    String? cut;
    var why = '배경이 복잡해서 사진 그대로 붙였어요. 빈 벽 앞에서 찍으면 나만 오릴 수 있어요.';
    try {
      cut = await _vm.cutOut(image).timeout(_cutLimit);
    } on TimeoutException {
      why = '오리는 데 너무 오래 걸려서 사진 그대로 붙였어요.';
    } catch (_) {
      // 못 오린 것과 같다
    }
    final cutRatio = cut == null ? null : await _vm.ratioOf(cut);
    if (turn != _turn || _disposed) return;
    _remember();
    _pending = null;
    _shot = (
      original: image,
      ratio: ratio,
      sticker: cut,
      stickerRatio: cutRatio,
    );
    _entry = _withPhoto(
      cut ?? image,
      cut == null ? ratio : cutRatio,
      fresh: fresh,
    );
    if (cut == null) _notice = why;
    notifyListeners();
  }

  /// 오리기를 그만두고 사진을 고르기 전으로
  void cancelCut() {
    _dropCut();
    notifyListeners();
  }

  /// 원본 사진 ↔ 오린 스티커
  void toggleSticker() {
    if (!canToggle || _saving) return;
    final shot = _shot!;
    _remember();
    _entry = showsSticker
        ? _withPhoto(shot.original, shot.ratio)
        : _withPhoto(shot.sticker!, shot.stickerRatio);
    _notice = null;
    notifyListeners();
  }

  void removePhoto() {
    if (_saving) return;
    _dropCut();
    if (_entry.photo.isNotEmpty) {
      _remember();
      _entry = _alone(_entry);
      _shot = null;
    }
    _notice = null;
    _selected = null;
    notifyListeners();
  }

  /// 사진도 사진 자리도 없는 쪽 — 옷과 글이 다시 자리를 잡는다
  static DiaryEntry _alone(DiaryEntry e) => e.copyWith(
    photo: '',
    photoRatio: 0.42,
    layout: 0,
    places: const {},
    slot: false,
  );

  /// 사진 없이 적기로 한다
  void dropSlot() {
    if (_saving || !_entry.slot) return;
    _remember();
    _selected = null;
    _write(_alone(_entry));
  }

  // ── 꾸미기 ──
  void setPaper(String name) {
    if (name == _entry.paper || _saving) return;
    _remember();
    _write(_entry.copyWith(paper: name));
  }

  bool get canShuffle => layoutCount(_entry) > 1 || _entry.places.isNotEmpty;

  /// 다음 자동 배치로. 손으로 옮긴 자리는 버린다 (되돌리기로 살릴 수 있다)
  void nextLayout() {
    if (_saving) return;
    _remember();
    _selected = null;
    _write(
      _entry.copyWith(
        layout: (_entry.layout + 1) % layoutCount(_entry),
        places: const {},
      ),
    );
  }

  void setClothes(List<Item> items) {
    if (_saving) return;
    _clothesTouched = true;
    final had = {for (final c in _entry.clothes) c.id: c};
    final next = [for (final i in items) had[i.id] ?? DiaryCloth.of(i)];
    if (listEquals([for (final c in next) c.id], _entry.outfit)) return;
    _remember();
    if (_selected != figureKey) _selected = null;
    var e = _entry.copyWith(clothes: next);
    // 손으로 꾸민 쪽이면 새 옷이 이미 붙은 것을 덮지 않는 자리를 찾는다
    if (e.places.isNotEmpty) {
      for (final c in next) {
        if (e.places.containsKey(c.id)) continue;
        e = e.copyWith(places: {...e.places, c.id: freeSpot(e, c.id)});
      }
      e = e.copyWith(
        places: {
          for (final MapEntry(:key, :value) in e.places.entries)
            if (key == figureKey || e.outfit.contains(key)) key: value,
        },
      );
    }
    _write(e);
  }

  void select(String? key) {
    if (key == _selected || _saving) return;
    _selected = key;
    _notice = null;
    notifyListeners();
  }

  // ── 스티커 옮기기 ──
  DiaryEntry? _dragFrom; // 끄는 동안 글자 자리는 이 모습을 따른다
  DiaryEntry? get dragFrom => _dragFrom;

  void startDrag(String key) {
    if (_saving) return;
    _dragFrom = _entry;
    _selected = key;
    _notice = null;
    notifyListeners();
  }

  void dragTo(DiaryPlace place) {
    if (_dragFrom == null || _selected == null) return;
    _put(_selected!, place);
  }

  void endDrag() {
    final from = _dragFrom;
    if (from == null) return;
    _dragFrom = null;
    // 누르기만 했으면 되돌릴 것이 없다
    if (!identical(from, _entry)) {
      _remember(from);
    }
    notifyListeners();
  }

  void _put(String key, DiaryPlace place) {
    final ratio = _entry.ratioOf(key);
    // 사람은 쪽 높이까지, 옷은 쪽 너비의 80%까지
    final full = ratio > 1 ? 1.0 : math.min(diaryRatio, 1 / ratio);
    final max = key == figureKey ? full : 0.8;
    // 하나를 옮기면 나머지도 지금 자리에 못 박는다 (글을 고쳐도 흩어지지 않게)
    _write(
      _entry.copyWith(
        places: {
          ..._entry.allPlaces,
          key: place
              .copyWith(
                scale: place.scale.clamp(0.14, max),
                rotation: _turnOf(place.rotation),
              )
              .inside(ratio),
        },
      ),
    );
  }

  /// -180° ~ 180°
  static double _turnOf(double deg) => (deg + 180) % 360 - 180;

  /// 고른 스티커를 단추로 조금씩 바꾼다
  void nudge({
    double grow = 1,
    double turn = 0,
    double dx = 0,
    double dy = 0,
    String? key,
  }) {
    final k = key ?? _selected;
    final p = _entry.allPlaces[k];
    if (k == null || p == null || _saving) return;
    _remember();
    _put(
      k,
      p.copyWith(
        x: p.x + dx,
        y: p.y + dy,
        scale: p.scale * grow,
        rotation: p.rotation + turn,
      ),
    );
  }

  void toFront() {
    final all = _entry.allPlaces, p = all[_selected];
    if (p == null || _saving) return;
    final top = all.values.map((v) => v.z).reduce((a, b) => a > b ? a : b);
    _remember();
    _put(_selected!, p.copyWith(z: top + 1));
  }

  void removeSelected() {
    final key = _selected;
    if (key == null || _saving) return;
    if (key == figureKey) return removePhoto();
    _remember();
    _clothesTouched = true;
    _selected = null;
    _write(
      _entry.copyWith(
        clothes: [
          for (final c in _entry.clothes)
            if (c.id != key) c,
        ],
        places: {..._entry.places}..remove(key),
      ),
    );
  }

  /// 저장한 일기. 두 번 누르거나 오리는 중이면 null, 실패하면 던진다(쓴 것은 그대로 남는다)
  /// 사진 자리를 비워 둔 채 저장하면 옷과 글만의 쪽으로 다시 짠다
  Future<DiaryEntry?> save() async {
    if (_saving || cutting) return null;
    _saving = true;
    _selected = null;
    notifyListeners();
    try {
      final page = _entry.slot ? _alone(_entry) : _entry;
      final done = await _vm.save(
        page.copyWith(title: page.title.trim(), text: page.text.trim()),
      );
      _entry = _saved = done;
      return done;
    } finally {
      _saving = false;
      notifyListeners();
    }
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }
}
