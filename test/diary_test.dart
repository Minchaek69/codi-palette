// 코디 일기 — 모델 · Repository · 꾸미기 상태 · 화면
import 'dart:async';
import 'dart:convert';

import 'package:codi_palette/data/diary_repository.dart';
import 'package:codi_palette/data/item_repository.dart' show ServerException;
import 'package:codi_palette/data/plan_repository.dart';
import 'package:codi_palette/data/profile_repository.dart';
import 'package:codi_palette/models/diary.dart';
import 'package:codi_palette/models/item.dart';
import 'package:codi_palette/models/plan.dart';
import 'package:codi_palette/models/weather.dart';
import 'package:codi_palette/screens/diary_edit_screen.dart';
import 'package:codi_palette/screens/diary_screen.dart';
import 'package:codi_palette/screens/home_shell.dart';
import 'package:codi_palette/viewmodels/diary_view_model.dart';
import 'package:codi_palette/viewmodels/item_view_model.dart';
import 'package:codi_palette/viewmodels/plan_view_model.dart';
import 'package:codi_palette/viewmodels/settings_view_model.dart';
import 'package:codi_palette/viewmodels/weather_view_model.dart';
import 'package:codi_palette/widgets/app_style.dart';
import 'package:codi_palette/widgets/diary_page.dart';
import 'package:codi_palette/widgets/paper_bits.dart' show keepWords;
import 'package:codi_palette/widgets/state_views.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

import 'fakes.dart';

const _dot =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';
const _photo = 'data:image/jpeg;base64,$_dot';
const _sticker = 'data:image/png;sticker=1;base64,$_dot';

final _day = DateTime(2026, 12, 23);

DiaryEntry _entry(int day, {String title = '', String photo = _sticker}) =>
    DiaryEntry(
      id: dayKey(DateTime(2026, 12, day)),
      date: DateTime(2026, 12, day),
      photo: photo,
      title: title,
      text: '글 $day',
      clothes: [for (final i in sampleItems) DiaryCloth.of(i)],
    );

/// 실패 · 느린 저장을 흉내 낸다
class _FakeDiaryRepository extends MemoryDiaryRepository {
  _FakeDiaryRepository({super.seed, this.failLoad = false});

  bool failLoad;
  bool failSave = false;
  int writes = 0;
  bool? sentPhoto;
  Object? error; // 저장할 때 던질 오류
  bool loseReply = false; // 저장은 되지만 답이 오지 않는다
  Completer<void>? gate; // 있으면 열릴 때까지 저장이 끝나지 않는다

  @override
  Future<List<DiaryEntry>> fetchAll() async {
    if (failLoad) throw Exception('가짜 서버 오류');
    return super.fetchAll();
  }

  @override
  Future<DiaryEntry> create(DiaryEntry draft) async {
    writes++;
    await gate?.future;
    if (failSave) throw error ?? Exception('가짜 저장 오류');
    final saved = await super.create(draft);
    if (loseReply) throw TimeoutException('답이 없다');
    return saved;
  }

  @override
  Future<DiaryEntry> update(DiaryEntry entry, {bool withPhoto = true}) async {
    writes++;
    sentPhoto = withPhoto;
    await gate?.future;
    if (failSave) throw error ?? Exception('가짜 저장 오류');
    return super.update(entry, withPhoto: withPhoto);
  }
}

/// 저장은 됐지만 답이 끊기고, 바로 다시 묻는 것도 안 되는 첫 번째 시도
class _OfflineOnce extends _FakeDiaryRepository {
  bool _first = true;

  @override
  Future<DiaryEntry> create(DiaryEntry draft) async {
    final saved = await super.create(draft);
    if (_first) throw Exception('연결 끊김');
    return saved;
  }

  @override
  Future<DiaryEntry?> fetchOne(String id) async {
    if (_first) {
      _first = false;
      throw Exception('연결 끊김');
    }
    return super.fetchOne(id);
  }
}

DiaryViewModel _vm(
  DiaryRepository repo, {
  Future<String?> Function(String)? cutOut,
}) => DiaryViewModel(
  repo,
  now: () => testNow,
  cutOut: cutOut ?? (_) async => _sticker,
  ratioOf: (_) async => 0.42,
  shrink: (s) async => s,
);

Widget _app(
  Widget home,
  DiaryViewModel vm, {
  List<Plan> plans = const [],
  double textScale = 1,
}) => MultiProvider(
  providers: [
    ChangeNotifierProvider(
      create: (_) => ItemViewModel(FakeItemRepository(seed: sampleItems)),
    ),
    ChangeNotifierProvider(
      create: (_) =>
          PlanViewModel(MemoryPlanRepository(seed: plans), now: () => testNow),
    ),
    ChangeNotifierProvider(
      create: (_) =>
          WeatherViewModel(FakeWeatherRepository(), now: () => testNow),
    ),
    ChangeNotifierProvider(
      create: (_) => SettingsViewModel(MemoryProfileRepository()),
    ),
    ChangeNotifierProvider.value(value: vm),
  ],
  child: MaterialApp(
    theme: buildAppTheme(),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(textScale)),
      child: child!,
    ),
    home: home,
  ),
);

void _size(WidgetTester t, double w, double h) {
  t.view.physicalSize = Size(w, h);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
}

/// 저장한 뒤 돌아갈 화면이 있어야 해서 한 겹 밑에 깐다
Future<void> _openEditor(
  WidgetTester t,
  DiaryViewModel vm, {
  List<Plan> plans = const [],
  DateTime? day,
}) async {
  _size(t, 390, 844);
  await t.pumpWidget(
    _app(
      Builder(
        builder: (context) => TextButton(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<DiaryEntry>(
              builder: (_) => DiaryEditScreen(day: day ?? _day),
            ),
          ),
          child: const Text('열기'),
        ),
      ),
      vm,
      plans: plans,
    ),
  );
  await t.tap(find.text('열기'));
  await t.pumpAndSettle();
}

/// 낱말을 묶어 그린 글을 찾는다
Finder _words(String s) => find.text(keepWords(s));

Future<void> _more(WidgetTester t, String item) async {
  await t.tap(find.byKey(const Key('diary-more')));
  await t.pumpAndSettle();
  await t.tap(find.text(item));
  await t.pumpAndSettle();
}

void main() {
  group('모델', () {
    test('JSON으로 갔다 와도 그대로다', () {
      final e = _entry(23, title: '제목').copyWith(
        paper: 'night',
        layout: 2,
        plan: '발표',
        weather: () =>
            const DiaryWeather(code: 71, high: 1, low: -6, city: '서울'),
        places: const {
          figureKey: DiaryPlace(0.3, 0.4, 1.1, rotation: 12, z: 5),
        },
      );
      final back = DiaryEntry.fromJson(
        jsonDecode(jsonEncode({...e.toJson(), 'id': e.id})),
      )!;
      expect(back.toJson(), e.toJson());
      expect(back.outfit, ['1', '2']);
    });

    test('틀린 칸은 기본값, 날짜가 없으면 버린다', () {
      expect(DiaryEntry.fromJson({'id': 1, 'date': '2026-02-31'}), isNull);
      expect(DiaryEntry.fromJson('x'), isNull);
      final e = DiaryEntry.fromJson({
        'id': 7,
        'date': '2026-12-01',
        'photo': 'file:///etc',
        'photoRatio': 'x',
        'weather': {'code': 'x'},
        'clothes': [
          null,
          {'id': 3},
          {'id': 4, 'name': '니트', 'category': '상의'},
          {'id': 4, 'name': '니트', 'category': '상의'},
        ],
        'paper': 'gold',
        'layout': -3,
        'places': {
          'figure': {'x': 9, 'y': -1, 'scale': 0.5},
          '4': 'x',
        },
      })!;
      expect(e.id, '7');
      expect(e.photo, '');
      expect(e.weather, isNull);
      expect(e.outfit, ['4']);
      expect(e.paper, 'mist');
      expect(e.layout, 0);
      expect(e.places.keys, ['figure']);
      expect(e.places['figure']!.x, 1);
    });

    test('평년 기온은 날씨로 적지 않는다', () {
      expect(DiaryWeather.of(DayWeather.typical(_day), '서울'), isNull);
    });

    test('자동 배치는 스티커를 종이 안에 두고, 글 칸은 사람과 겹치지 않는다', () {
      for (final photo in ['', _sticker, _photo]) {
        for (final ratio in [0.3, 0.42, 0.6, 0.75, 1.4]) {
          for (var n = 0; n <= 8; n++) {
            for (var layout = 0; layout < 4; layout++) {
              final e = DiaryEntry(
                id: '',
                date: _day,
                photo: photo,
                photoRatio: ratio,
                layout: layout,
                clothes: [
                  for (var i = 0; i < n; i++)
                    DiaryCloth(
                      id: '$i',
                      name: '옷',
                      category: ['아우터', '하의', '상의', '신발', '포인트'][i % 5],
                    ),
                ],
              );
              final page = layoutOf(e), figure = page.figure;
              final half = figure.sizeOf(ratio).$1 / 2;
              if (photo.isNotEmpty && page.words == null && !page.below) {
                expect(
                  page.head.right <= figure.x - half + 0.001 ||
                      page.head.left >= figure.x + half - 0.001,
                  isTrue,
                );
              }
              for (final MapEntry(:key, value: p) in e.allPlaces.entries) {
                final (w, h) = p.boundsOf(e.ratioOf(key));
                expect(p.x - w / 2, greaterThan(-0.001));
                expect(p.x + w / 2, lessThan(1.001));
                expect(p.y - h / diaryRatio / 2, greaterThan(-0.001));
                expect(p.y + h / diaryRatio / 2, lessThan(1.001));
              }
            }
          }
        }
      }
    });
  });

  test('종이와 색종이 위의 글자는 모두 4.5:1을 넘는다', () {
    double ratio(Color a, Color b) {
      final (x, y) = (a.computeLuminance() + 0.05, b.computeLuminance() + 0.05);
      return x > y ? x / y : y / x;
    }

    expect(diaryPapers.keys, diaryPaperNames);
    for (final p in diaryPapers.values) {
      for (final back in [p.color, p.piece, p.pale]) {
        expect(ratio(p.ink, back), greaterThan(4.5), reason: p.label);
        expect(ratio(p.soft, back), greaterThan(4.5), reason: p.label);
      }
    }
  });

  group('Repository', () {
    test('새 일기의 id는 날짜, 고칠 때 사진이 그대로면 보내지 않는다', () async {
      final sent = <(String, String, Map<String, Object?>)>[];
      final repo = HttpDiaryRepository(
        client: MockClient((req) async {
          final body = jsonDecode(req.body) as Map<String, Object?>;
          sent.add((req.method, req.url.path, body));
          return http.Response.bytes(
            utf8.encode(jsonEncode({...body, 'id': '2026-12-23'})),
            201,
          );
        }),
      );
      final e = _entry(23);
      await repo.create(e);
      await repo.update(e, withPhoto: false);
      await repo.update(e);
      expect(sent[0].$3['id'], '2026-12-23');
      expect((sent[1].$1, sent[1].$2), ('PATCH', '/diary/2026-12-23'));
      expect(sent[1].$3.containsKey('photo'), isFalse);
      expect(sent[2].$3['photo'], _sticker);
    });

    test('diary 칸이 없는 서버면 무엇을 할지 알려 준다', () {
      final repo = HttpDiaryRepository(
        client: MockClient((_) async => http.Response('{}', 404)),
      );
      expect(
        repo.fetchAll(),
        throwsA(predicate((e) => '$e'.contains('diary'))),
      );
    });

    testWidgets('일기에 넣는 옷 그림은 작게 줄이고 스티커 표시를 지킨다', (t) async {
      await t.runAsync(() async {
        expect(await photoRatioOf(_sticker), 1);
        expect(await photoRatioOf('data:image/png;base64,xx'), isNull);
        expect(await smallPhoto('asset:bz056'), 'asset:bz056');
        // 뒤에 빈 바이트를 붙여 큰 파일인 척한다
        final big = base64Encode([...base64Decode(_dot), ...Uint8List(60000)]);
        final small = await smallPhoto('data:image/png;sticker=1;base64,$big');
        expect(small, startsWith('data:image/png;sticker=1;base64,'));
        expect(small.length, lessThan(2000));
      });
    });
  });

  group('ViewModel', () {
    test('같은 날을 저장하면 한 장을 고친다', () async {
      final repo = _FakeDiaryRepository(seed: [_entry(20)]);
      final vm = _vm(repo);
      await vm.entriesFuture;
      await vm.save(_entry(23, title: '하나'));
      await vm.save(_entry(23, title: '둘'));
      expect(repo.sentPhoto, isFalse);
      expect([for (final e in vm.entries) e.title], ['둘', '']);
      expect(vm.countIn(_day), 2);
      await vm.save(_entry(23, photo: _photo));
      expect(repo.sentPhoto, isTrue);
      await vm.delete('2026-12-23');
      expect(vm.entryOn(_day), isNull);
    });

    test('못 오리면 사진을 그대로 붙이고 알려 준다. 늦게 끝난 옛 사진은 버린다', () async {
      final slow = Completer<String?>();
      var n = 0;
      final vm = _vm(
        _FakeDiaryRepository(),
        cutOut: (_) => n++ == 0 ? slow.future : Future.value(),
      );
      final edit = DiaryEditor(vm, DiaryEntry(id: '', date: _day), isNew: true);
      final first = edit.usePhoto('data:image/jpeg;base64,AAAA');
      expect(edit.cutting, isTrue);
      expect(await edit.save(), isNull); // 오리는 중에는 저장하지 않는다
      await edit.usePhoto(_photo);
      slow.complete(_sticker);
      await first;
      expect(edit.entry.photo, _photo);
      expect(edit.notice, contains('빈 벽 앞에서'));
      expect(edit.canToggle, isFalse); // 방금 못 오린 사진을 또 오리라고 하지 않는다
      edit.setPaper('sage');
      expect(edit.notice, isNull);
    });

    test('원본 ↔ 스티커, 배치 바꾸기, 되돌리기', () async {
      final edit = DiaryEditor(
        _vm(_FakeDiaryRepository()),
        _entry(23, photo: ''),
        isNew: false,
      );
      expect(edit.dirty, isFalse);
      await edit.usePhoto(_photo);
      expect(edit.showsSticker, isTrue);
      edit.toggleSticker();
      expect(edit.entry.photo, _photo);
      edit
        ..undo()
        ..select('1')
        ..nudge(dx: 0.1, grow: 1.1);
      expect(edit.entry.places.keys, containsAll([figureKey, '1', '2']));
      edit.nextLayout();
      expect(edit.entry.places, isEmpty);
      edit.undo();
      expect(edit.entry.places, isNotEmpty);
      edit
        ..select('1')
        ..setText('쓰던 글')
        ..removeSelected();
      expect(edit.entry.outfit, ['2']);
      edit.undo(); // 글은 지우지 않는다
      expect(edit.entry.outfit, ['1', '2']);
      expect(edit.entry.text, '쓰던 글');
      while (edit.canUndo) {
        edit.undo();
      }
      expect(edit.entry.photo, '');
    });

    test('아무리 키우고 밀어도 종이 안에 남는다', () {
      final edit = DiaryEditor(
        _vm(_FakeDiaryRepository()),
        _entry(23),
        isNew: false,
      );
      for (final key in [figureKey, '1']) {
        for (var i = 0; i < 40; i++) {
          edit.nudge(key: key, dx: 0.3, dy: 0.3, grow: 1.2, turn: 50);
        }
        final p = edit.entry.allPlaces[key]!;
        final (w, h) = p.boundsOf(edit.entry.ratioOf(key));
        expect(w, lessThan(1.001));
        expect(p.x - w / 2, greaterThan(-0.001));
        expect(p.x + w / 2, lessThan(1.001));
        expect(p.y + h / diaryRatio / 2, lessThan(1.001));
        expect(p.rotation, inInclusiveRange(-180, 180));
      }
    });
  });

  group('일기 화면', () {
    testWidgets('로딩 → 오류 → 다시 시도 → 빈 쪽', (t) async {
      final repo = _FakeDiaryRepository(failLoad: true);
      final vm = _vm(repo);
      await t.pumpWidget(_app(const DiaryScreen(), vm));
      expect(find.text('일기장을 펼치는 중…'), findsOneWidget);
      await t.pumpAndSettle();
      expect(find.text('다시 시도'), findsOneWidget);
      repo.failLoad = false;
      await t.tap(find.text('다시 시도'));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('diary-start')), findsOneWidget);
      expect(find.byKey(const Key('diary-grid')), findsNothing);
    });

    testWidgets('넘겨 보고, 모아 보고, 지운다', (t) async {
      _size(t, 390, 844);
      final vm = _vm(
        _FakeDiaryRepository(
          seed: [
            _entry(11, title: '열하루'),
            _entry(23, title: '스물사흘'),
          ],
        ),
      );
      await t.pumpWidget(_app(const DiaryScreen(), vm));
      await t.pumpAndSettle();
      expect(_words('스물사흘'), findsOneWidget);
      // 달력처럼 지난 날은 왼쪽에 있다
      await t.fling(find.byType(PageView), const Offset(300, 0), 1200);
      await t.pumpAndSettle();
      expect(_words('열하루'), findsOneWidget);
      await _more(t, '다음 일기');
      expect(_words('스물사흘'), findsOneWidget);
      await _more(t, '이전 일기');
      expect(_words('열하루'), findsOneWidget);

      await t.tap(find.byKey(const Key('diary-grid')));
      await t.pumpAndSettle();
      expect(find.text('2026 · 2장'), findsOneWidget);
      await t.tap(find.bySemanticsLabel(RegExp('12월 23일.*스물사흘')));
      await t.pumpAndSettle();
      expect(_words('스물사흘'), findsOneWidget);

      await _more(t, '이 일기 지우기');
      await t.tap(find.text('그대로 두기'));
      await t.pumpAndSettle();
      expect(vm.entries, hasLength(2));
      await _more(t, '이 일기 지우기');
      await t.tap(find.text('지우기'));
      await t.pumpAndSettle();
      expect(vm.entries, hasLength(1));
      // 오늘 것을 지웠으니 맨 앞은 다시 빈 쪽
      expect(find.byKey(const Key('diary-start')), findsOneWidget);
    });

    for (final (w, h, scale) in [
      (320.0, 568.0, 1.6),
      (390.0, 844.0, 1.0),
      (1280.0, 800.0, 1.0),
    ]) {
      testWidgets('$w px · 글자 $scale배에서 넘치지 않는다', (t) async {
        _size(t, w, h);
        final vm = _vm(
          _FakeDiaryRepository(
            seed: [
              for (final (n, p) in diaryPaperNames.indexed)
                _entry(n + 1, title: '아주 긴 제목을 적어 두면 어떻게 되는지').copyWith(
                  paper: p,
                  layout: n,
                  text: '긴 글 ' * 60,
                  photo: n == 5 ? '' : null,
                ),
            ],
          ),
        );
        await t.pumpWidget(_app(const DiaryScreen(), vm, textScale: scale));
        await t.pumpAndSettle();
        for (var i = 0; i < 6; i++) {
          await t.fling(find.byType(PageView), const Offset(280, 0), 1200);
          await t.pumpAndSettle();
        }
        if (w < 380) {
          await _more(t, '한 달 모아 보기');
        } else {
          await t.tap(find.byKey(const Key('diary-grid')));
          await t.pumpAndSettle();
        }
        await t.pumpWidget(
          _app(
            DiaryEditScreen(day: DateTime(2026, 12, 3)),
            vm,
            textScale: scale,
          ),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull);
      });
    }

    testWidgets('작은 그림은 사진, 없으면 옷, 옷장에서 지운 옷도 그린다', (t) async {
      await t.pumpWidget(
        MaterialApp(
          home: Row(
            children: [
              DiaryFigure(_entry(23), size: 40),
              DiaryFigure(_entry(22, photo: ''), size: 40),
              DiaryFigure(DiaryEntry(id: '', date: _day), size: 40),
            ],
          ),
        ),
      );
      expect(find.bySemanticsLabel('12월 23일 (수) 일기'), findsNWidgets(2));
      expect(t.takeException(), isNull);
    });
  });

  group('꾸미기 화면', () {
    final plan = Plan(id: '1', title: '기말 발표', date: _day, outfit: const ['2']);

    testWidgets('그날의 날씨 · 일정 · 옷이 저절로 들어오고, 찍은 사진을 오려 저장한다', (t) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      Object? asked;
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('codi_palette/photo'),
        (call) async {
          asked = (call.method, call.arguments);
          return base64Decode(_dot);
        },
      );
      final repo = _FakeDiaryRepository();
      final vm = _vm(repo);
      await _openEditor(t, vm, plans: [plan]);
      expect(find.text('기말 발표'), findsOneWidget);
      expect(find.text('맑음 5°/-3°'), findsOneWidget);
      expect(find.bySemanticsLabel('아우터 카멜 코트 스티커'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('다른 곳에 보내지 않아요')), findsOneWidget);
      // 사진이 들어올 자리가 옷에 가려지지 않고 보인다
      expect(find.text(photoSlotLabel), findsOneWidget);

      await t.tap(find.byKey(const Key('diary-camera')));
      await t.pumpAndSettle();
      expect(asked, ('camera', 1200));
      expect(find.bySemanticsLabel('내 전신 사진 스티커'), findsOneWidget);

      await t.enterText(find.byKey(const Key('diary-title')), '첫눈');
      await t.enterText(find.byKey(const Key('diary-text')), '코트가 따뜻했다');
      await t.pump();
      await t.tap(find.byKey(const Key('diary-save')));
      await t.pumpAndSettle();
      final saved = vm.entryOn(_day)!;
      expect((saved.title, saved.text), ('첫눈', '코트가 따뜻했다'));
      expect(saved.photo, _sticker);
      expect(saved.outfit, ['2']);
      expect(saved.weather!.city, '서울');
      expect(find.text('열기'), findsOneWidget); // 닫혔다
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('스티커를 끌고, 두 손가락으로 키우고, 한 번에 되돌린다', (t) async {
      final vm = _vm(_FakeDiaryRepository(seed: [_entry(23)]));
      await _openEditor(t, vm);
      final coat = find.byKey(const ValueKey('sticker-2'));
      final before = t.getCenter(coat);

      // 손가락 하나: 종이가 스크롤되지 않고 스티커가 따라온다
      await t.dragFrom(before, const Offset(20, -60));
      await t.pumpAndSettle();
      expect(t.getCenter(coat).dy, closeTo(before.dy - 60, 1));

      // 둘째 손가락은 스티커 밖에 있어도 된다
      final size = t.getSize(coat);
      final at = t.getCenter(coat);
      final a = await t.startGesture(at);
      final b = await t.startGesture(at + const Offset(-60, -60), pointer: 9);
      await b.moveBy(const Offset(-60, -60));
      await t.pump();
      await b.up();
      await a.up();
      await t.pumpAndSettle();
      expect(t.getSize(coat).width, greaterThan(size.width * 1.2));
      // 두 손가락이 움직임 없이 떨어져도 끝난 것으로 안다
      expect(t.widget<DiaryPage>(find.byType(DiaryPage)).wordsFrom, isNull);

      final undo = find.byKey(const Key('diary-undo'));
      await t.tap(undo);
      await t.pumpAndSettle();
      expect(t.getSize(coat).width, closeTo(size.width, 0.5));
      expect(t.getCenter(coat), within(distance: 1, from: at));
      await t.tap(undo);
      await t.pumpAndSettle();
      expect(t.getCenter(coat), within(distance: 1, from: before));
    });

    testWidgets('고른 스티커를 단추로 바꾸고 뺀다. 단추는 44px보다 크다', (t) async {
      final vm = _vm(_FakeDiaryRepository(seed: [_entry(23)]));
      await _openEditor(t, vm);
      final coat = find.byKey(const ValueKey('sticker-2'));
      await t.tap(coat, warnIfMissed: false);
      await t.pumpAndSettle();
      final width = t.getSize(coat).width;
      await t.tap(find.text('크게'));
      await t.pumpAndSettle();
      expect(t.getSize(coat).width, greaterThan(width));
      for (final label in ['작게', '왼쪽으로 돌리기', '맨 앞으로', '빼기']) {
        final size = t.getSize(find.bySemanticsLabel(label));
        expect(size.shortestSide, greaterThanOrEqualTo(44), reason: label);
      }
      await t.tap(find.text('빼기'));
      await t.pumpAndSettle();
      expect(coat, findsNothing);
      expect(find.text('배치 바꾸기'), findsOneWidget);
    });

    testWidgets('글 위로 스티커를 끌면 글이 그림 아래로 비켜난다', (t) async {
      final vm = _vm(_FakeDiaryRepository(seed: [_entry(23)]));
      await _openEditor(t, vm);
      final text = find.byKey(const Key('diary-text'));
      final before = t.getTopLeft(text);
      final coat = find.byKey(const ValueKey('sticker-2'));
      await t.dragFrom(t.getCenter(coat), before - t.getCenter(coat));
      await t.pumpAndSettle();
      expect(t.getTopLeft(text).dy, greaterThan(before.dy + 200));
    });

    testWidgets('저장에 실패하면 쓴 것이 남고, 두 번 눌러도 한 번만 보낸다', (t) async {
      final repo = _FakeDiaryRepository()..failSave = true;
      final vm = _vm(repo);
      await _openEditor(t, vm);
      await t.enterText(find.byKey(const Key('diary-text')), '남아야 하는 글');
      await t.pump();
      await t.tap(find.byKey(const Key('diary-save')));
      await t.pumpAndSettle();
      expect(find.textContaining('저장하지 못했어요'), findsOneWidget);
      expect(find.text('남아야 하는 글'), findsOneWidget);

      repo
        ..failSave = false
        ..writes = 0
        ..gate = Completer();
      final save = find.byKey(const Key('diary-save'));
      await t.tap(save);
      await t.tap(save, warnIfMissed: false);
      await t.pump();
      await t.tap(save, warnIfMissed: false);
      repo.gate!.complete();
      await t.pumpAndSettle();
      expect(repo.writes, 1);
      expect(vm.entryOn(_day)!.text, '남아야 하는 글');
    });

    testWidgets('바뀐 것이 있을 때만 나가기 전에 묻는다', (t) async {
      final vm = _vm(_FakeDiaryRepository());
      await _openEditor(t, vm, plans: [plan]);
      await t.tap(find.byTooltip('닫기')); // 저절로 채운 것은 바뀐 것이 아니다
      await t.pumpAndSettle();
      expect(find.text('열기'), findsOneWidget);

      await t.tap(find.text('열기'));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const Key('diary-title')), '제목');
      await t.pump();
      await t.tap(find.byTooltip('닫기'));
      await t.pumpAndSettle();
      await t.tap(find.text('계속 꾸미기'));
      await t.pumpAndSettle();
      expect(find.text('제목'), findsOneWidget);
      await t.tap(find.byTooltip('닫기'));
      await t.pumpAndSettle();
      await t.tap(find.text('나가기'));
      await t.pumpAndSettle();
      expect(find.text('열기'), findsOneWidget);
      expect(vm.entries, isEmpty);
    });

    testWidgets('옷장에서 입은 옷을 고르고, 종이 색을 바꾼다', (t) async {
      final vm = _vm(_FakeDiaryRepository());
      await _openEditor(t, vm);
      await t.tap(find.text('입은 옷'));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('cloth-1')));
      await t.pump();
      await t.tap(find.byKey(const Key('clothes-done')));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('sticker-1')), findsOneWidget);
      await t.tap(find.text('종이 색'));
      await t.pump();
      await t.tap(find.byKey(const Key('paper-night')));
      await t.pump();
      final page = t.widget<Scaffold>(find.byType(Scaffold).last);
      expect(page.backgroundColor, Paper.night);
    });
  });

  test('색종이는 바탕과 같은 색상이다 (앱의 색지가 바뀌어도 일기의 색은 그대로)', () {
    for (final p in diaryPapers.values.where((p) => !p.isDark)) {
      final (a, b) = (HSVColor.fromColor(p.color), HSVColor.fromColor(p.piece));
      expect((a.hue - b.hue).abs(), lessThan(4), reason: p.label);
      expect(b.value, lessThan(a.value), reason: p.label);
    }
  });

  group('자동 배치', () {
    DiaryEntry page(List<String> kinds, {int layout = 0, String text = ''}) =>
        DiaryEntry(
          id: '',
          date: _day,
          photo: _sticker,
          layout: layout,
          text: text,
          clothes: [
            for (final (i, k) in kinds.indexed)
              DiaryCloth(id: '$i', name: k, category: k),
          ],
        );

    test('운동화는 코트보다 작고, 대표 옷은 다섯 벌이어도 작아지지 않는다', () {
      for (var layout = 0; layout < 4; layout++) {
        final at = page([
          '아우터',
          '상의',
          '하의',
          '신발',
          '포인트',
        ], layout: layout).allPlaces;
        expect(at['3']!.scale, lessThan(at['0']!.scale * 0.8));
        expect(at['0']!.scale * 390, greaterThan(90)); // 390px 폰에서 90px
      }
    });

    test('한 벌은 칸의 한가운데, 옷이 한 벌뿐이면 큰 옷 배치는 고르지 않는다', () {
      final one = page(['아우터']);
      expect(layoutOf(one).clothes.single.x, closeTo((0.03 + 0.475) / 2, 0.01));
      expect(layoutCount(one), 3);
      expect(layoutCount(page(['아우터', '하의'])), 4);
    });

    test('글이 길면 처음부터 아래로 내리고 옷을 크게 붙인다', () {
      final short = page(['아우터', '상의'], text: '짧은 글');
      final long = page(['아우터', '상의'], text: '긴 글이에요 ' * 20);
      expect(layoutOf(short).below, isFalse);
      expect(layoutOf(long).below, isTrue);
      expect(
        layoutOf(long).clothes.first.scale,
        greaterThan(layoutOf(short).clothes.first.scale),
      );
    });

    test('글만 있는 날에도 고를 배치가 있고, 빈 색종이가 쪽을 덮지 않는다', () {
      final e = DiaryEntry(id: '', date: _day, text: '글');
      expect(layoutCount(e), greaterThan(1));
      for (var i = 0; i < layoutCount(e); i++) {
        final box = layoutOf(e.copyWith(layout: i)).pieces.single.box;
        expect(box.width * box.height, lessThan(0.12));
      }
    });
  });

  group('기울인 스티커', () {
    test('돌려도 종이 안에 남는다', () {
      final edit = DiaryEditor(
        _vm(_FakeDiaryRepository()),
        _entry(23),
        isNew: false,
      );
      for (var i = 0; i < 13; i++) {
        edit.nudge(key: figureKey, turn: 7);
      }
      final p = edit.entry.allPlaces[figureKey]!;
      final (w, h) = p.boundsOf(edit.entry.photoRatio);
      expect(w, lessThan(1.001));
      expect(p.x + w / 2, lessThan(1.001));
      expect(p.y + h / diaryRatio / 2, lessThan(1.001));
    });

    test('가리는지는 돌린 모습으로 본다', () {
      const upright = DiaryPlace(0.5, 0.5, 1.2); // 너비 0.5 · 높이 1.2
      const side = Rect.fromLTRB(0.05, 0.7, 0.2, 0.8);
      expect(upright.covers(side, 0.42), isFalse);
      expect(upright.copyWith(rotation: 90).covers(side, 0.42), isTrue);
      // 비스듬할 때 감싸는 네모의 빈 귀퉁이는 가리지 않은 것이다
      const corner = Rect.fromLTRB(0.02, 0.2, 0.1, 0.3);
      expect(upright.copyWith(rotation: 40).covers(corner, 0.42), isFalse);
    });
  });

  group('서버와 어긋날 때', () {
    test('저장은 됐는데 답을 못 받았으면 저장된 것으로 안다', () async {
      final repo = _FakeDiaryRepository()..loseReply = true;
      final vm = _vm(repo);
      await vm.entriesFuture;
      final saved = await vm.save(_entry(23, title: '하나'));
      expect((saved.title, vm.entries.length), ('하나', 1));
    });

    test('답을 못 받고 연결까지 끊겼다가 고쳐 저장해도 한 장으로 남는다', () async {
      final repo = _OfflineOnce();
      final vm = _vm(repo);
      await vm.entriesFuture;
      await expectLater(vm.save(_entry(23, title: '하나')), throwsException);
      final saved = await vm.save(_entry(23, title: '고친 제목'));
      expect(saved.title, '고친 제목');
      expect(repo.sentPhoto, isTrue);
      expect((await repo.fetchAll()).single.title, '고친 제목');
    });

    test('다른 기기에서 먼저 적은 날은 말없이 덮지 않고, 다시 저장하면 바꾼다', () async {
      final repo = _FakeDiaryRepository();
      final vm = _vm(repo);
      await vm.entriesFuture;
      await repo.create(_entry(23, title: '다른 기기'));
      await expectLater(
        vm.save(_entry(23, title: '이 기기')),
        throwsA(predicate((e) => '$e'.contains('다른 기기'))),
      );
      expect(vm.entryOn(_day)!.title, '다른 기기');
      expect((await vm.save(_entry(23, title: '이 기기'))).title, '이 기기');
    });

    test('다른 기기에서 지운 날: 저장하면 사진까지 새로 적는다', () async {
      final repo = _FakeDiaryRepository(seed: [_entry(23)]);
      final vm = _vm(repo);
      await vm.entriesFuture;
      await repo.delete('2026-12-23');
      await vm.save(_entry(23, title: '다시'));
      final there = (await repo.fetchAll()).single;
      expect((there.title, there.photo), ('다시', _sticker));
    });

    test('지울 것이 이미 없으면 지운 것으로, 너무 큰 사진은 까닭을 말한다', () async {
      final repo = HttpDiaryRepository(
        client: MockClient(
          (q) async => http.Response('{}', q.method == 'DELETE' ? 404 : 413),
        ),
      );
      await repo.delete('2026-12-23');
      await expectLater(
        repo.create(_entry(23)),
        throwsA(predicate((e) => '$e'.contains('너무 커서'))),
      );
    });
  });

  group('사진과 되돌리기', () {
    DiaryEditor editor(
      DiaryEntry e, {
      Future<String?> Function(String)? cutOut,
      Future<double?> Function(String)? ratioOf,
    }) => DiaryEditor(
      DiaryViewModel(
        _FakeDiaryRepository(),
        now: () => testNow,
        cutOut: cutOut ?? (_) async => _sticker,
        ratioOf: ratioOf ?? (_) async => 0.42,
        shrink: (s) async => s,
      ),
      e,
      isNew: false,
    );
    const a = 'data:image/jpeg;base64,AAAA', b = 'data:image/jpeg;base64,BBBB';

    test('새 사진을 되돌린 뒤 원본으로 바꾸면 지금 사진의 원본이 붙는다', () async {
      final edit = editor(
        _entry(23, photo: ''),
        cutOut: (s) async => '$_sticker${s == a ? '' : 'BBBB'}',
      );
      await edit.usePhoto(a);
      await edit.usePhoto(b);
      edit.undo();
      expect(edit.showsSticker, isTrue);
      edit.toggleSticker();
      expect(edit.entry.photo, a);
    });

    test('손으로 옮긴 뒤 모양이 다른 사진을 붙여도 종이 안에 들어온다', () async {
      final edit = editor(
        _entry(23),
        cutOut: (_) async => null,
        ratioOf: (_) async => 16 / 9,
      )..nudge(key: '1', dx: 0.01);
      await edit.usePhoto(b);
      final p = edit.entry.places[figureKey]!;
      final (w, _) = p.boundsOf(16 / 9);
      expect(w, lessThan(1.001));
      expect(p.x + w / 2, lessThan(1.001));
    });

    test('늦게 온 날씨 · 일정 · 옷은 되돌려도 남는다', () {
      final edit = editor(DiaryEntry(id: '', date: _day))
        ..setPaper('night')
        ..prefill(
          weather: const DiaryWeather(code: 0, high: 5, low: -3),
          plan: '발표',
          clothes: sampleItems,
        )
        ..undo();
      final e = edit.entry;
      expect((e.paper, e.plan), ('mist', '발표'));
      expect(e.outfit, ['1', '2']);
      expect(e.weather, isNotNull);
    });

    test('오리는 동안 바꾼 종이 색과 글이 바로 보이고, 그만둘 수 있다', () async {
      final never = Completer<String?>();
      final edit = editor(_entry(23, photo: ''), cutOut: (_) => never.future);
      unawaited(edit.usePhoto(a));
      await Future<void>.delayed(Duration.zero);
      edit
        ..setPaper('night')
        ..setText('쓰는 중');
      expect((edit.shown.paper, edit.shown.text), ('night', '쓰는 중'));
      expect(edit.shown.photo, a);
      edit.cancelCut();
      expect((edit.cutting, edit.shown.photo), (false, ''));
    });

    testWidgets('오리기가 끝나지 않으면 기다리다 사진을 그대로 쓴다', (t) async {
      final edit = editor(
        _entry(23, photo: ''),
        cutOut: (_) => Completer<String?>().future,
      );
      unawaited(edit.usePhoto(a));
      await t.pump();
      await t.pump(const Duration(seconds: 21));
      expect((edit.cutting, edit.entry.photo), (false, a));
      expect(edit.notice, contains('오래'));
    });

    test('손으로 꾸민 쪽에 더한 옷은 이미 붙은 옷을 덮지 않는다', () {
      final one = _entry(23).copyWith(
        clothes: [
          const DiaryCloth(id: '1', name: '니트', category: '상의'),
          const DiaryCloth(id: '2', name: '바지', category: '하의'),
        ],
      );
      final edit = editor(one)..nudge(key: figureKey, dx: 0.01);
      edit.setClothes([
        for (final c in one.clothes) c.item,
        const Item(id: '3', name: '코트', category: '아우터'),
      ]);
      final at = edit.entry.places;
      for (final k in ['1', '2']) {
        final gap = Offset(
          at['3']!.x - at[k]!.x,
          (at['3']!.y - at[k]!.y) * diaryRatio,
        ).distance;
        expect(gap, greaterThan(at['3']!.scale * 0.6));
      }
      expect(at['3']!.z, greaterThan(at['2']!.z));
    });

    test('저장하는 동안에는 아무것도 바뀌지 않는다', () async {
      final repo = _FakeDiaryRepository()..gate = Completer();
      final edit = DiaryEditor(_vm(repo), _entry(23), isNew: true);
      final saving = edit.save();
      edit
        ..setPaper('night')
        ..nextLayout()
        ..setClothes(const [])
        ..nudge(key: '1', grow: 2);
      expect(edit.dirty, isFalse);
      repo.gate!.complete();
      expect((await saving)!.paper, 'mist');
    });

    test('사진 자리를 비운 채 저장하면 옷과 글만의 쪽이 된다', () async {
      final repo = _FakeDiaryRepository();
      final edit = DiaryEditor(
        _vm(repo),
        _entry(23, photo: ''),
        isNew: true,
        slot: true,
      )..nudge(key: '1', dx: 0.1);
      expect(edit.entry.allPlaces.keys, contains(figureKey));
      final saved = (await edit.save())!;
      expect(saved.slot, isFalse);
      expect(saved.places, isEmpty);
      expect(saved.allPlaces.keys, isNot(contains(figureKey)));
    });
  });

  group('화면에서 다시 생기면 안 되는 일', () {
    testWidgets('뒤에서 다시 읽다 실패해도 쓰던 글이 남는다', (t) async {
      final repo = _FakeDiaryRepository();
      final vm = _vm(repo);
      await _openEditor(t, vm);
      await t.enterText(find.byKey(const Key('diary-text')), '자정 전에 쓴 글');
      repo.failLoad = true;
      vm.load();
      await t.pumpAndSettle();
      expect(find.text('자정 전에 쓴 글'), findsOneWidget);
      expect(find.byType(ErrorView), findsNothing);
    });

    testWidgets('저장하는 동안 도구가 눌리지 않고, 끝나면 닫힌다', (t) async {
      final repo = _FakeDiaryRepository()..gate = Completer();
      final vm = _vm(repo);
      await _openEditor(t, vm);
      await t.enterText(find.byKey(const Key('diary-text')), '글');
      await t.pump();
      await t.tap(find.byKey(const Key('diary-save')));
      await t.pump();
      await t.tap(find.text('입은 옷'), warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('이날 입은 옷'), findsNothing);
      repo.gate!.complete();
      await t.pumpAndSettle();
      expect(find.text('열기'), findsOneWidget);
      expect(find.textContaining('저장하지 못했어요'), findsNothing);
    });

    testWidgets('서버가 알려 준 까닭을 그대로 보여 준다', (t) async {
      final repo = _FakeDiaryRepository()
        ..failSave = true
        ..error = const ServerException(413, '사진이 너무 커서 저장하지 못했어요.');
      await _openEditor(t, _vm(repo));
      await t.enterText(find.byKey(const Key('diary-text')), '글');
      await t.pump();
      await t.tap(find.byKey(const Key('diary-save')));
      await t.pumpAndSettle();
      expect(find.textContaining('너무 커서'), findsOneWidget);
    });

    testWidgets('사람을 고른 뒤에도 그 위의 옷을 눌러 고르고 옮길 수 있다', (t) async {
      final e = _entry(23).copyWith(
        places: const {
          figureKey: DiaryPlace(0.6, 0.5, 1.2, z: 10),
          '1': DiaryPlace(0.15, 0.85, 0.2, z: 11),
          '2': DiaryPlace(0.6, 0.5, 0.25, z: 20),
        },
      );
      final vm = _vm(_FakeDiaryRepository(seed: [e]));
      await _openEditor(t, vm);
      String? selected() =>
          t.widget<DiaryPage>(find.byType(DiaryPage)).selected;
      final coat = t.getCenter(find.byKey(const ValueKey('sticker-2')));
      await t.tapAt(coat + const Offset(0, -140));
      await t.pumpAndSettle();
      expect(selected(), figureKey);
      await t.tapAt(coat);
      await t.pumpAndSettle();
      expect(selected(), '2');
      await t.dragFrom(coat, const Offset(-60, 0));
      await t.pumpAndSettle();
      final now = t.getCenter(find.byKey(const ValueKey('sticker-2')));
      expect(now.dx, closeTo(coat.dx - 60, 2));
    });

    testWidgets('돌린 사람이 글을 덮지 않는다', (t) async {
      final vm = _vm(_FakeDiaryRepository(seed: [_entry(23)]));
      await _openEditor(t, vm);
      final figure = find.byKey(const ValueKey('sticker-figure'));
      await t.tapAt(t.getCenter(figure));
      await t.pumpAndSettle();
      for (var i = 0; i < 12; i++) {
        await t.tap(find.bySemanticsLabel('왼쪽으로 돌리기'));
        await t.pump();
      }
      final page = t.widget<DiaryPage>(find.byType(DiaryPage)).entry;
      final width = t.getSize(find.byType(DiaryPage)).width;
      final origin = t.getTopLeft(find.byType(DiaryPage));
      final text = t.getRect(find.byKey(const Key('diary-text')));
      final box = text.shift(-origin);
      expect(
        page.allPlaces[figureKey]!.covers(
          Rect.fromLTRB(
            box.left / width,
            box.top / width,
            box.right / width,
            box.bottom / width,
          ),
          page.photoRatio,
          trim: 0.84,
        ),
        isFalse,
      );
    });

    testWidgets('제목과 글은 한 덩어리로 내려간다', (t) async {
      _size(t, 390, 844);
      final e = _entry(23, title: '제목').copyWith(
        text: '조금 긴 글이에요 ' * 12,
        places: _entry(23).allPlaces, // 손으로 꾸민 쪽이라 옷은 그대로다
      );
      await t.pumpWidget(
        MaterialApp(
          home: SingleChildScrollView(child: DiaryPage(e, year: 2026)),
        ),
      );
      final title = t.getRect(_words('제목'));
      final body = t.getRect(find.bySemanticsLabel(e.text));
      expect(title.top, greaterThan(390 * diaryRatio));
      expect(body.top - title.bottom, lessThan(20));
    });

    testWidgets('날짜는 달 · 날 · 요일 순서로, 다른 해면 해도 적는다', (t) async {
      _size(t, 390, 844);
      Future<void> show(int year) => t.pumpWidget(
        MaterialApp(
          home: SingleChildScrollView(child: DiaryPage(_entry(23), year: year)),
        ),
      );
      await show(2026);
      double y(String s) => t.getCenter(find.text(s)).dy;
      expect(y('12월'), lessThan(y('23')));
      expect(y('23'), lessThan(y('수요일')));
      await show(2027);
      expect(find.text('2026. 12'), findsOneWidget);
    });

    testWidgets('글을 쓴 뒤에도 두 칸의 이름이 들린다', (t) async {
      final handle = t.ensureSemantics();
      await _openEditor(t, _vm(_FakeDiaryRepository()));
      String label(String key) =>
          t.getSemantics(find.byKey(Key(key))).getSemanticsData().label;
      expect('제목'.allMatches(label('diary-title')), hasLength(1));
      await t.enterText(find.byKey(const Key('diary-title')), '가');
      await t.enterText(find.byKey(const Key('diary-text')), '나');
      await t.pumpAndSettle();
      expect(label('diary-title'), contains('제목'));
      expect(label('diary-text'), contains('일기'));
      handle.dispose();
    });

    testWidgets('모아 보는 사이 마지막 장이 사라지면 빈 쪽으로 돌아온다', (t) async {
      _size(t, 390, 844);
      final vm = _vm(_FakeDiaryRepository(seed: [_entry(11)]));
      await t.pumpWidget(_app(const DiaryScreen(), vm));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('diary-grid')));
      await t.pumpAndSettle();
      await vm.delete('2026-12-11');
      await t.pumpAndSettle();
      expect(find.byKey(const Key('diary-start')), findsOneWidget);
    });

    testWidgets('빈 쪽: 사람 모양과 단추 모두 꾸미기를 연다', (t) async {
      _size(t, 320, 568);
      await t.pumpWidget(
        _app(const DiaryScreen(), _vm(_FakeDiaryRepository())),
      );
      await t.pumpAndSettle();
      expect(find.text('전신 사진 붙이기').hitTestable(), findsOneWidget);
      await t.tap(find.text(photoSlotLabel));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('diary-save')), findsOneWidget);
    });

    testWidgets('일정 탭 안에서는 아래 탭의 뒷면도 쪽의 색이고, 고치기가 가려지지 않는다', (t) async {
      _size(t, 390, 844);
      final night = _entry(
        23,
      ).copyWith(paper: 'night', layout: 2, text: '긴 글 ' * 60);
      await t.pumpWidget(
        testApp(
          tab: HomeTab.plan,
          diary: MemoryDiaryRepository(seed: [night]),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.text('일기').last);
      await t.pumpAndSettle();
      final tab = t.element(find.byType(DiaryScreen)).read<HomeTab>();
      expect(tab.planPaper.value, diaryPapers['night']!.color);
      await t.tap(find.byKey(const Key('diary-grid')));
      await t.pumpAndSettle();
      expect(tab.planPaper.value, const Color(0xFFECEBE7));
      await t.tap(find.byKey(const Key('diary-grid')));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const Key('diary-edit')));
      await t.pumpAndSettle();
      expect(find.byKey(const Key('diary-save')), findsOneWidget);
    });
  });
}
