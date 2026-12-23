// 추가/수정 폼 — 사진에서 옷만 오려 스티커로 만들고 색을 읽어 채운다. 나머지는 눌러서 고른다. Form + 입력 검증 → json-server POST(새로) / PATCH(수정) → 목록 갱신
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/catalog_items.dart';
import '../data/photo_cutout.dart' show isSticker;
import '../data/pin_repository.dart' show LinkPhoto;
import '../models/item.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../widgets/app_style.dart';
import '../widgets/collage.dart';
import '../widgets/dark_pattern_demo.dart';
import '../widgets/garment.dart';
import '../widgets/motion.dart';
import '../widgets/paper_bits.dart';
import '../widgets/photo_source.dart';

/// 옷에 흔한 색 — 색상코드를 몰라도 눌러서 고른다 (무채색 → 푸른색 → 채도 낮은 색 → 짙은 색)
const clothColors = {
  '화이트': '#F7F7F5',
  '아이보리': '#F2EEE3',
  '오트밀': '#DDD5C7',
  '라이트그레이': '#C9CBCF',
  '차콜': '#45484D',
  '블랙': '#1C1D1F',
  '네이비': '#2B3A55',
  '데님블루': '#6D87A8',
  '스카이': '#B4C8DA',
  '세이지': '#A5AF9B',
  '카키': '#77755C',
  '라일락': '#C4BAD6',
  '핑크': '#E3C3C4',
  '버터': '#EFE3B0',
  '버건디': '#7A3B45',
  '레드': '#B0413E',
  '브라운': '#6B5648',
  '카멜': '#B08E68',
};

/// StatefulWidget: 입력 중인 글자 · 저장 중 여부처럼 이 화면 안에서 바뀌는 값을 가진다.
class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({
    super.key,
    this.initial,
    this.prefill,
    this.owned = true,
  });

  /// null이면 새로 추가(POST), 있으면 수정(PATCH)
  final Item? initial;

  /// 새로 추가할 때 미리 채워 둘 값 (쇼핑 추천 · 영감에서 넘어올 때)
  final Item? prefill;

  /// 새로 추가하는 옷을 내 옷장(true)에 넣을지 위시(false)로 둘지
  final bool owned;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _start = widget.initial ?? widget.prefill;
  late final _name = TextEditingController(text: _start?.name);
  late final _code = TextEditingController(text: _start?.code);
  late final _hex = TextEditingController(text: _start?.hex ?? '#');
  late final _note = TextEditingController(text: _start?.note);
  late final _link = TextEditingController(text: _start?.link);
  late final _price = TextEditingController(text: _start?.price);
  late String? _series = itemCategories.contains(_start?.category)
      ? _start!.category
      : null;
  late String _photo = _start?.image ?? ''; // 고른 사진 그대로
  String? _sticker; // 그 사진에서 옷만 오린 것 (아직 · 못 오렸으면 null)
  bool _asSticker = false; // 둘 중 스티커를 쓸지
  bool _cutting = false; // 옷만 오리는 중
  bool _cutFailed = false; // 배경이 복잡해 못 오렸다
  bool _opening = false; // 붙여 넣은 링크를 여는 중
  late int _warmth = _start?.warmth ?? 2;
  late String _look = _start?.look ?? '단정';
  // 고르지 않으면 ''로 두고 이름을 보고 정한다
  late String _wearer = _start?.wearer ?? '';
  late final bool _owned = widget.initial?.owned ?? widget.owned;

  // 사용자가 직접 정한 이름 · 색은 사진을 넣어도 바꾸지 않는다
  late bool _nameByUser = !_isNew;
  late bool _hexByUser = !_isNew;

  int _photoTurn = 0; // 몇 번째 사진인지 — 늦게 끝난 옛 사진의 스티커 · 색은 버린다
  bool _reading = false; // 사진에서 색을 읽는 중
  String? _photoHex; // 지금 사진에서 읽은 색 (없거나 못 읽으면 null)
  bool _showHex = false; // 색상코드 칸을 폈는지
  // 위시의 '더 적기'(상품 링크 · 가격)를 폈는지. 적어 둔 것이 있으면 펴서 보여 준다
  late bool _more = _link.text.isNotEmpty || _price.text.isNotEmpty;
  bool _saving = false;
  bool _triedSubmit = false; // 한 번 저장을 눌러 본 뒤부터는 입력할 때마다 다시 검사

  bool get _isNew => widget.initial == null;

  /// 지금 고른 쪽의 그림 — 미리보기에 보이는 것이 그대로 저장된다
  String get _image => _asSticker ? _sticker ?? _photo : _photo;

  /// 오릴 수 있는 사진인지 (이미 오린 것 · 앱에 든 도감 스티커는 빼고)
  bool get _canCut =>
      _photo.isNotEmpty && !isSticker(_photo) && !_photo.startsWith(assetMark);

  bool get _busy => _saving || _cutting || _opening;
  String get _title => '${_owned ? '옷' : '위시'} ${_isNew ? '추가' : '수정'}';

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _hex.dispose();
    _note.dispose();
    _link.dispose();
    _price.dispose();
    super.dispose();
  }

  // ── 입력 검증 규칙 (테스트: test/item_form_test.dart) ──
  static String? validateName(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return '이름을 입력하세요.';
    if (t.length < 2) return '이름은 2자 이상이어야 합니다.';
    if (t.length > 30) return '이름은 30자 이하로 줄여 주세요.';
    return null;
  }

  /// #RRGGBB 형식만 받는다 (잘못된 색상코드가 서버에 들어가지 않게)
  static String? validateHex(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty || t == '#') return '색을 고르세요.';
    final ok = RegExp(r'^#?[0-9a-fA-F]{6}$').hasMatch(t);
    return ok ? null : '색상코드는 #RRGGBB 형식입니다. 예: #E8DCC8';
  }

  static String? validateNote(String? v) =>
      (v ?? '').length > 100 ? '메모는 100자 이하로 적어 주세요.' : null;

  /// 상품 링크 — 비워도 되지만, 적었으면 열 수 있는 https 주소여야 한다
  static String? validateLink(String? v) {
    final t = (v ?? '').trim();
    if (t.isEmpty) return null;
    final uri = Uri.tryParse(t);
    return uri != null && uri.isScheme('https') && uri.host.contains('.')
        ? null
        : 'https://로 시작하는 주소를 넣어 주세요.';
  }

  String _normalizeHex(String v) {
    final t = v.trim().replaceAll('#', '');
    return '#${t.toUpperCase()}';
  }

  // ── 사진 → 스티커 → 이름 · 색 자동 채우기 ──
  Future<void> _setPhoto(LinkPhoto photo) async {
    final vm = context.read<ItemViewModel>();
    final turn = ++_photoTurn;
    setState(() {
      _clearAuto();
      _photo = photo.image;
      _dropSticker();
      if (!_nameByUser && photo.title.isNotEmpty) {
        // 상품 제목은 길 수 있어 이름 칸의 한도(30자)에 맞춘다
        _name.text = photo.title.characters.take(30).string.trim();
      }
    });
    final sticker = await _cut();
    if (!mounted || turn != _photoTurn) return;
    // 바탕이 없는 스티커에서 읽어야 옷 색이 정확하다
    setState(() => _reading = true);
    final read =
        (sticker == null ? null : await vm.readColor(sticker)) ??
        await vm.readColor(photo.image);
    if (!mounted || turn != _photoTurn) return;
    final hex = read ?? (photo.color.isEmpty ? null : photo.color);
    setState(() {
      _reading = false;
      _photoHex = hex;
      if (hex != null && !_hexByUser) _hex.text = hex;
    });
  }

  /// 지금 사진에서 옷만 오린다. 그사이 사진이 바뀌었으면 결과를 버린다
  Future<String?> _cut() async {
    final vm = context.read<ItemViewModel>();
    final turn = _photoTurn;
    setState(() => _cutting = true);
    String? sticker;
    try {
      sticker = await vm.cutOut(_photo);
    } catch (_) {
      // 못 오려도 사진 그대로 넣을 수 있다
    }
    if (!mounted || turn != _photoTurn) return null;
    setState(() {
      _cutting = false;
      _sticker = sticker;
      _asSticker = sticker != null;
      _cutFailed = sticker == null;
    });
    return sticker;
  }

  /// 원본 사진 ↔ 스티커. 예전에 넣은 사진이면 이때 처음 오린다
  void _toggleSticker() {
    if (_sticker == null) {
      _cut();
    } else {
      setState(() => _asSticker = !_asSticker);
    }
  }

  void _dropSticker() {
    _sticker = null;
    _asSticker = _cutting = _cutFailed = _reading = false;
  }

  void _removePhoto() {
    _photoTurn++;
    setState(() {
      _clearAuto();
      _photo = '';
      _dropSticker();
    });
  }

  /// 앞 사진에서 자동으로 채운 이름 · 색을 되돌린다 (새 사진에 남지 않게)
  void _clearAuto() {
    _photoHex = null;
    if (!_nameByUser) _name.text = widget.prefill?.name ?? '';
    if (!_hexByUser) _hex.text = widget.prefill?.hex ?? '#';
  }

  void _pickHex(String hex) => setState(() {
    _hexByUser = true;
    _hex.text = hex;
  });

  Item get _draft => Item(
    id: widget.initial?.id ?? '',
    name: _name.text.trim(),
    category: _series ?? '',
    code: _code.text.trim(),
    hex: _normalizeHex(_hex.text),
    note: _note.text.trim(),
    image: _image,
    warmth: _warmth,
    look: _look,
    wearer: _wearer,
    owned: _owned,
    link: _link.text.trim(),
    price: _price.text.trim(),
    // 이 화면에서 고치지 않는 값도 그대로 돌려보낸다 (빠뜨리면 저장할 때 지워진다)
    favorite: widget.initial?.favorite ?? false,
    wearOn: widget.initial?.wearOn ?? const [],
    laundry: widget.initial?.laundry ?? '',
  );

  Future<void> _submit() async {
    // 검증 실패면 각 칸 아래에 빨간 안내가 뜨고 여기서 멈춘다
    if (_busy) return; // 사진이 다 준비된 뒤에 저장한다
    setState(() => _triedSubmit = true);
    if (!_more && validateLink(_link.text) != null) {
      setState(() => _more = true); // 고칠 칸이 접혀 있으면 먼저 편다
      await WidgetsBinding.instance.endOfFrame;
      if (!mounted) return;
    }
    final wrong = _formKey.currentState!.validateGranularly();
    if (wrong.isNotEmpty) return _showFirst(wrong);

    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    void say(String text) =>
        messenger.showSnackBar(SnackBar(content: Text(text)));
    try {
      // await: 서버가 저장을 끝낼 때까지 기다린다 (그동안 버튼은 '저장 중…')
      final saved = await context.read<ItemViewModel>().save(
        _draft,
        isNew: _isNew,
      );
      say(switch ((_isNew, _owned)) {
        (false, _) => '수정했습니다.',
        (_, true) => '옷장에 추가했습니다.',
        (_, false) => '위시 항아리에 담았습니다.',
      });
      if (mounted) Navigator.of(context).pop(saved);
    } catch (_) {
      say('저장하지 못했습니다. 연결을 확인하고 다시 시도해 주세요.');
      if (mounted) setState(() => _saving = false);
    }
  }

  /// 저장 버튼은 늘 아래에 있으므로, 고칠 칸이 화면 밖이면 그리로 데려간다
  void _showFirst(Set<FormFieldState<Object?>> wrong) {
    double top(FormFieldState<Object?> f) =>
        (f.context.findRenderObject()! as RenderBox)
            .localToGlobal(Offset.zero)
            .dy;
    final first = wrong.reduce((a, b) => top(b) < top(a) ? b : a);
    // 왜 움직이나: 저장되지 않은 까닭(맨 위의 빠진 칸)이 어디인지 보여 준다.
    Scrollable.ensureVisible(
      first.context,
      alignment: 0.3,
      duration: reduceMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final showDark = context.watch<SettingsViewModel>().showDarkPattern;
    final draft = _draft;
    final text = Theme.of(context).textTheme;
    final hasColor = validateHex(_hex.text) == null;
    const gap = SizedBox(height: 16);
    // 아직 아무것도 하지 않았으면 빈 도안 대신 완성된 예시를 보여 준다
    final untouched =
        _photo.isEmpty && _series == null && !hasColor && _name.text.isEmpty;
    // 꼭 필요한 셋이 찼을 때만 저장이 먹색 — 그 전에도 누르면 빠진 칸을 알려 준다
    final ready = _name.text.trim().length > 1 && _series != null && hasColor;

    // 저장 중에 뒤로 가면 응답이 온 뒤 다른 화면까지 닫히므로, 끝날 때까지 막는다
    return PopScope(
      canPop: !_saving,
      child: IgnorePointer(
        ignoring: _saving,
        child: Scaffold(
          // 고른 옷 색으로 색지도 물든다
          backgroundColor: hasColor ? tintPaper(draft.swatch) : Paper.plain,
          appBar: AppBar(title: Text(_title)),
          bottomNavigationBar: _saveBar(context, ready: ready),
          body: Form(
            key: _formKey,
            autovalidateMode: _triedSubmit
                ? AutovalidateMode.onUserInteraction
                : AutovalidateMode.disabled,
            // ListView는 화면 밖 칸을 없애 검증에서 빠뜨릴 수 있다 → 모든 칸을 항상 만들어 둔다
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                sideOf(context),
                4,
                sideOf(context),
                bottomOf(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (untouched)
                    const _Examples()
                  else
                    _Preview(draft, dim: _cutting, hasColor: hasColor),
                  const SizedBox(height: 14),
                  _Status(
                    busy: _cutting || _reading,
                    message: _cutting
                        ? '옷만 오리는 중…'
                        : _reading
                        ? '사진에서 색을 읽는 중…'
                        : _photoHex != null && _photoHex == draft.hex
                        ? '사진에서 색을 읽었어요. 아래에서 바꿀 수 있어요.'
                        : hasColor
                        ? '이 색으로 저장해요. 아래에서 바꿀 수 있어요.'
                        : _photo.isNotEmpty
                        ? '옷 색을 아래에서 골라 주세요.'
                        : '사진을 넣으면 옷만 오려 붙이고 색도 읽어 드려요.',
                    // 링크 사진은 주소가 막혀 못 읽은 것일 수도 있어 다르게 적는다
                    problem: !_cutFailed
                        ? null
                        : _photo.startsWith('data:')
                        ? '배경이 복잡해 오리지 못했어요. 사진 그대로 넣을게요. '
                              '밝은 바닥이나 벽에 옷만 두고 찍으면 잘 오려져요.'
                        : '이 링크 사진은 오리지 못했어요. 사진 그대로 넣을게요.',
                  ),
                  const SizedBox(height: 16),
                  PhotoSourceBar(
                    big: true,
                    quiet: ready,
                    hasPhoto: _photo.isNotEmpty,
                    onPhoto: (image) =>
                        _setPhoto((image: image, title: '', color: '')),
                    onLink: _setPhoto,
                    onClear: _removePhoto,
                    onBusy: (v) => setState(() => _opening = v),
                    extra: [
                      if (_canCut && !_cutting && !_cutFailed)
                        ActionChip(
                          avatar: Icon(
                            _asSticker ? Icons.image_outlined : Icons.cut,
                          ),
                          label: Text(_asSticker ? '원본 사진 쓰기' : '스티커로 쓰기'),
                          onPressed: _toggleSticker,
                        ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  if (_isNew) ...[
                    const Text('이름, 종류, 색만 있으면 돼요.'),
                    const SizedBox(height: 10),
                  ],
                  TextFormField(
                    key: const Key('field-name'),
                    controller: _name,
                    style: text.titleLarge,
                    decoration: const InputDecoration(
                      labelText: '이름',
                      hintText: '예: 베이지 니트',
                    ),
                    textInputAction: TextInputAction.next,
                    // 사진이 없으면 이름에 맞는 도안이 미리보기에 바로 나온다
                    onChanged: (v) =>
                        setState(() => _nameByUser = v.isNotEmpty),
                    validator: validateName,
                  ),
                  const SizedBox(height: 24),
                  Text('종류', style: text.titleMedium),
                  const SizedBox(height: 4),
                  _CategoryPicker(
                    key: const Key('field-category'),
                    initialValue: _series,
                    onPick: (v) => setState(() => _series = v),
                  ),
                  const SizedBox(height: 28),
                  Text('색', style: text.titleMedium),
                  const SizedBox(height: 10),
                  _ColorBlocks(selected: draft.hex, onPick: _pickHex),
                  // 직접 고른 색이 있어도 사진에서 읽은 색으로 바꿀 수 있게 한다
                  if (_photoHex case final hex? when hex != draft.hex)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => _pickHex(hex),
                        icon: const Icon(Icons.colorize),
                        label: Text('사진에서 읽은 색 쓰기 ($hex)'),
                      ),
                    ),
                  // 색상코드 칸이 접혀 있을 때는 안내를 색 블록 밑에 적는다
                  if (_triedSubmit && !_showHex)
                    if (validateHex(_hex.text) case final problem?)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                        child: Text(
                          problem,
                          style: text.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                  const SizedBox(height: 4),
                  FoldButton(
                    '색상코드로 입력',
                    open: _showHex,
                    onTap: () => setState(() => _showHex = !_showHex),
                  ),
                  // 접어도 칸은 살아 있어 값과 검증이 그대로다
                  Visibility(
                    visible: _showHex,
                    maintainState: true,
                    child: TextFormField(
                      key: const Key('field-hex'),
                      controller: _hex,
                      decoration: const InputDecoration(
                        labelText: '색상코드 (#RRGGBB)',
                        hintText: '예: #E8DCC8',
                        errorMaxLines: 2,
                      ),
                      // 미리보기 갱신
                      onChanged: (v) => setState(
                        () => _hexByUser = v
                            .replaceAll('#', '')
                            .trim()
                            .isNotEmpty,
                      ),
                      validator: validateHex,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _Choices(
                    title: '두께',
                    options: warmthLabels,
                    selected: _warmth,
                    onPick: (v) => setState(() => _warmth = v),
                  ),
                  const SizedBox(height: 8),
                  _Choices(
                    title: '분위기',
                    options: {for (final l in itemLooks) l: l},
                    selected: _look,
                    onPick: (v) => setState(() => _look = v),
                  ),
                  const SizedBox(height: 8),
                  _Choices(
                    title: '대상',
                    options: {'': '자동', for (final w in wearers) w: w},
                    selected: _wearer,
                    onPick: (v) => setState(() => _wearer = v),
                  ),
                  const SizedBox(height: 24),
                  TextFormField(
                    key: const Key('field-code'),
                    controller: _code,
                    decoration: const InputDecoration(
                      labelText: '품번 (선택)',
                      hintText: '예: KNT-204',
                    ),
                  ),
                  gap,
                  TextFormField(
                    key: const Key('field-note'),
                    controller: _note,
                    decoration: InputDecoration(
                      labelText: '메모 (선택)',
                      hintText: _owned ? '예: 소매가 조금 길어요.' : '예: 할인하면 사기.',
                    ),
                    maxLines: 3,
                    validator: validateNote,
                  ),
                  if (!_owned) ...[
                    const SizedBox(height: 8),
                    FoldButton(
                      '더 적기',
                      open: _more,
                      onTap: () => setState(() => _more = !_more),
                    ),
                    Visibility(
                      visible: _more,
                      maintainState: true,
                      child: Column(
                        children: [
                          TextFormField(
                            key: const Key('field-product-link'),
                            controller: _link,
                            decoration: const InputDecoration(
                              labelText: '상품 링크 (선택)',
                              hintText: '예: https://…',
                            ),
                            keyboardType: TextInputType.url,
                            autocorrect: false,
                            validator: validateLink,
                          ),
                          gap,
                          TextFormField(
                            key: const Key('field-price'),
                            controller: _price,
                            decoration: const InputDecoration(
                              labelText: '가격 (선택)',
                              hintText: '예: 39,000원',
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  if (_isNew && showDark) ...[
                    const SizedBox(height: 24),
                    const DarkPatternDemo(),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 늘 화면 아래에 있는 저장 버튼
  Widget _saveBar(BuildContext context, {required bool ready}) => SafeArea(
    top: false,
    child: Padding(
      padding: EdgeInsets.fromLTRB(sideOf(context), 8, sideOf(context), 12),
      child: FilledButton.icon(
        key: const Key('btn-save'),
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 56),
          backgroundColor: ready ? inkColor : Colors.white,
          foregroundColor: ready ? Colors.white : inkColor,
          disabledBackgroundColor: Colors.white,
          disabledForegroundColor: const Color(0xFF565B66),
        ),
        onPressed: _busy ? null : _submit,
        icon: _busy
            ? const SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.check),
        label: Text(
          _saving
              ? '저장 중…'
              : _cutting
              ? '오리는 중…'
              : _opening
              ? '사진을 가져오는 중…'
              : '저장',
        ),
      ),
    ),
  );
}

/// 처음 화면 — 사진을 넣으면 이런 스티커가 된다는 예시 세 장
class _Examples extends StatelessWidget {
  const _Examples();

  @override
  Widget build(BuildContext context) {
    Item? of(String category) =>
        catalogItems.where((i) => i.category == category).lastOrNull;
    final examples = [
      for (final c in const ['상의', '하의', '신발']) ?of(c),
    ];
    return ExcludeSemantics(
      child: SizedBox(
        height: 176,
        // 좁은 화면에서는 통째로 줄인다
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: 320,
            height: 176,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                for (final (n, item) in examples.indexed)
                  Positioned(
                    left: const [0.0, 116.0, 204.0][n],
                    top: const [6.0, 0.0, 52.0][n],
                    width: const [148.0, 108.0, 116.0][n],
                    height: const [148.0, 168.0, 100.0][n],
                    child: Tilted(
                      const [-8.0, 5.0, -6.0][n],
                      child: ItemPicture(item),
                    ),
                  ),
                const Positioned(
                  right: 0,
                  top: 10,
                  child: StickerTag('예시 · 이렇게 붙어요', tilt: 5, light: true),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 저장될 모습 그대로 크게 — 사진은 모서리만 둥글게, 오리면 옷만, 사진이 없으면 도안으로
class _Preview extends StatelessWidget {
  const _Preview(this.draft, {required this.dim, required this.hasColor});

  final Item draft;
  final bool dim; // 오리는 동안 사진을 흐리게
  final bool hasColor; // 바른 색을 골랐는지

  @override
  Widget build(BuildContext context) {
    final plain =
        draft.image.isNotEmpty &&
        !isSticker(draft.image) &&
        !draft.image.startsWith(assetMark);
    // 왜 움직이나: 사진에서 옷만 떼어져 스티커가 된 순간을 보여 주어, 저장될 그림이 바뀐 것을 알린다.
    return AnimatedSwitcher(
      duration: reduceMotion(context)
          ? Duration.zero
          : const Duration(milliseconds: 420),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: RotationTransition(
          turns: animation.drive(
            Tween(
              begin: 0.04,
              end: 0.0,
            ).chain(CurveTween(curve: Curves.easeOutBack)),
          ),
          child: ScaleTransition(
            scale: animation.drive(
              Tween(
                begin: 0.72,
                end: 1.0,
              ).chain(CurveTween(curve: Curves.easeOutBack)),
            ),
            child: child,
          ),
        ),
      ),
      child: SizedBox(
        key: ValueKey(draft.image),
        // 사진이 없을 때의 도안은 자리만 보여 주면 되므로 작게
        height: draft.image.isEmpty ? 160 : 280,
        child: Center(
          child: Opacity(
            opacity: dim ? 0.55 : 1,
            child: Tilted(
              plain ? 3 : -5,
              child: plain
                  ? AspectRatio(
                      aspectRatio: 0.8,
                      child: ItemPicture(draft, radius: 18),
                    )
                  : ItemPicture(
                      // 종류를 고르기 전에는 티셔츠 도안, 색을 고르기 전에는 흰색으로 자리를 보여 준다
                      draft.copyWith(
                        category: draft.category.isEmpty ? '상의' : null,
                        name: draft.category.isEmpty ? '${draft.name}티' : null,
                        hex: hasColor ? null : '#F6F5F8',
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 사진을 어떻게 했는지 한 줄 — 화면 읽기도 바뀔 때마다 읽어 준다
class _Status extends StatelessWidget {
  const _Status({required this.message, required this.busy, this.problem});

  final String message;
  final String? problem;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      liveRegion: true,
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (busy) ...[
                const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                ),
                const SizedBox(width: 10),
              ],
              Flexible(
                child: Text(
                  message,
                  textAlign: TextAlign.center,
                  style: text.titleSmall,
                ),
              ),
            ],
          ),
          if (problem case final p?) ...[
            const SizedBox(height: 6),
            Text(p, textAlign: TextAlign.center, style: text.bodySmall),
          ],
        ],
      ),
    );
  }
}

/// 종류 고르기 — 도안 여섯 장. 고른 것만 이름이 먹색 이름표가 된다
class _CategoryPicker extends FormField<String> {
  _CategoryPicker({
    super.key,
    super.initialValue,
    required ValueChanged<String> onPick,
  }) : super(
         validator: (v) => v == null ? '종류를 고르세요.' : null,
         builder: (field) {
           final theme = Theme.of(field.context);
           return Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               LayoutBuilder(
                 builder: (context, box) => Wrap(
                   children: [
                     for (final c in itemCategories)
                       SizedBox(
                         width: box.maxWidth / (box.maxWidth > 500 ? 6 : 3),
                         child: _CategoryTile(
                           c,
                           dim: field.value != null && field.value != c,
                           selected: field.value == c,
                           onTap: () {
                             field.didChange(c);
                             onPick(c);
                           },
                         ),
                       ),
                   ],
                 ),
               ),
               if (field.errorText case final e?)
                 Padding(
                   padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                   child: Text(
                     e,
                     style: theme.textTheme.bodySmall?.copyWith(
                       color: theme.colorScheme.error,
                     ),
                   ),
                 ),
             ],
           );
         },
       );
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile(
    this.category, {
    required this.dim,
    required this.selected,
    required this.onTap,
  });

  final String category;
  final bool dim; // 다른 종류를 골랐으면 흐리게
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            children: [
              SizedBox.fromSize(
                size: const Size(76, 64),
                child: Opacity(
                  opacity: dim ? 0.4 : 1,
                  child: ItemPicture(
                    catalogItems.firstWhere((i) => i.category == category),
                  ),
                ),
              ),
              const SizedBox(height: 6),
              if (selected)
                StickerTag(category)
              else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    category,
                    style: Theme.of(context).textTheme.labelMedium,
                  ),
                ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// 자주 쓰는 색 18가지 — 틈 없이 붙인 색 블록. 색 이름과 '선택됨'을 한 번에 읽어 준다
class _ColorBlocks extends StatelessWidget {
  const _ColorBlocks({required this.selected, required this.onPick});

  final String selected;
  final ValueChanged<String> onPick;

  static const _columns = 6;

  @override
  Widget build(BuildContext context) {
    final colors = clothColors.entries.toList();
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Material(
        child: Column(
          children: [
            for (var r = 0; r < colors.length; r += _columns)
              Row(
                children: [
                  for (final MapEntry(key: name, value: hex)
                      in colors.skip(r).take(_columns))
                    Expanded(
                      child: _ColorBlock(
                        name: name,
                        color: _swatch(hex),
                        selected: selected == hex,
                        onTap: () => onPick(hex),
                      ),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  static Color _swatch(String hex) =>
      Item(id: '', name: '', category: '', hex: hex).swatch;
}

class _ColorBlock extends StatelessWidget {
  const _ColorBlock({
    required this.name,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      selected: selected,
      child: Tooltip(
        message: name,
        child: Ink(
          height: 52,
          color: color,
          child: InkWell(
            onTap: onTap,
            child: selected ? Icon(Icons.check, color: onSwatch(color)) : null,
          ),
        ),
      ),
    ),
  );
}

/// 하나만 고르는 알약 줄 (두께 · 분위기)
class _Choices<T> extends StatelessWidget {
  const _Choices({
    required this.title,
    required this.options,
    required this.selected,
    required this.onPick,
  });

  final String title;
  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onPick;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: MediaQuery.textScalerOf(context).scale(50),
        child: Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Text(title, style: Theme.of(context).textTheme.titleSmall),
        ),
      ),
      Expanded(
        child: Wrap(
          spacing: 6,
          children: [
            for (final MapEntry(:key, :value) in options.entries)
              ChoiceChip(
                label: Text(value),
                selected: selected == key,
                onSelected: (_) => onPick(key),
              ),
          ],
        ),
      ),
    ],
  );
}
