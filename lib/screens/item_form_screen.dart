// 추가/수정 폼 — 사진에서 색을 읽어 채우고, 나머지는 눌러서 고른다. Form + 입력 검증 → json-server POST(새로) / PATCH(수정) → 목록 갱신
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/pin_repository.dart' show LinkPhoto;
import '../models/item.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../widgets/app_style.dart';
import '../widgets/dark_pattern_demo.dart';
import '../widgets/garment.dart';
import '../widgets/motion.dart';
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

  /// 새로 추가하는 옷을 내 옷장(true)에 넣을지 쇼핑 후보(false)로 둘지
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
  late String? _series = itemCategories.contains(_start?.category)
      ? _start!.category
      : null;
  late String _image = _start?.image ?? '';
  late int _warmth = _start?.warmth ?? 2;
  late String _look = _start?.look ?? '단정';
  late final bool _owned = widget.initial?.owned ?? widget.owned;

  // 사용자가 직접 정한 이름 · 색은 사진을 넣어도 바꾸지 않는다
  late bool _nameByUser = !_isNew;
  late bool _hexByUser = !_isNew;

  int _photoTurn = 0; // 몇 번째 사진인지 — 늦게 읽힌 옛 사진의 색은 버린다
  bool _reading = false; // 사진에서 색을 읽는 중
  String? _photoHex; // 지금 사진에서 읽은 색 (없거나 못 읽으면 null)
  bool _saving = false;
  bool _triedSubmit = false; // 한 번 저장을 눌러 본 뒤부터는 입력할 때마다 다시 검사

  bool get _isNew => widget.initial == null;
  String get _title => '${_owned ? '옷' : '후보'} ${_isNew ? '추가' : '수정'}';

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _hex.dispose();
    _note.dispose();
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
    final ok = RegExp(r'^#?[0-9a-fA-F]{6}$').hasMatch(t);
    if (!ok) return '색을 고르세요. 색상코드는 #RRGGBB 형식입니다. 예: #E8DCC8';
    return null;
  }

  static String? validateNote(String? v) =>
      (v ?? '').length > 100 ? '메모는 100자 이하로 적어 주세요.' : null;

  String _normalizeHex(String v) {
    final t = v.trim().replaceAll('#', '');
    return '#${t.toUpperCase()}';
  }

  // ── 사진 → 이름 · 색 자동 채우기 ──
  Future<void> _setPhoto(LinkPhoto photo) async {
    final turn = ++_photoTurn;
    setState(() {
      _clearAuto();
      _image = photo.image;
      _reading = true;
      if (!_nameByUser && photo.title.isNotEmpty) {
        // 상품 제목은 길 수 있어 이름 칸의 한도(30자)에 맞춘다
        _name.text = photo.title.characters.take(30).string.trim();
      }
    });
    final read = await context.read<ItemViewModel>().readColor(photo.image);
    if (!mounted || turn != _photoTurn) return;
    final hex = read ?? (photo.color.isEmpty ? null : photo.color);
    setState(() {
      _reading = false;
      _photoHex = hex;
      if (hex != null && !_hexByUser) _hex.text = hex;
    });
  }

  void _removePhoto() {
    _photoTurn++;
    setState(() {
      _clearAuto();
      _image = '';
      _reading = false;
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
    owned: _owned,
  );

  Future<void> _submit() async {
    // 검증 실패면 각 칸 아래에 빨간 안내가 뜨고 여기서 멈춘다
    setState(() => _triedSubmit = true);
    if (!_formKey.currentState!.validate()) return;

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
        (_, false) => '쇼핑 후보에 추가했습니다.',
      });
      if (mounted) Navigator.of(context).pop(saved);
    } catch (_) {
      say('저장하지 못했습니다. 연결을 확인하고 다시 시도해 주세요.');
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final showDark = context.watch<SettingsViewModel>().showDarkPattern;
    final draft = _draft;
    final text = Theme.of(context).textTheme;
    const gap = SizedBox(height: 16);

    // 저장 중에 뒤로 가면 응답이 온 뒤 다른 화면까지 닫히므로, 끝날 때까지 막는다
    return PopScope(
      canPop: !_saving,
      child: IgnorePointer(
        ignoring: _saving,
        child: Scaffold(
          appBar: AppBar(title: Text(_title)),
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
                32,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Preview(
                    draft,
                    message: _reading
                        ? '사진에서 색을 읽는 중…'
                        : _photoHex != null && _photoHex == draft.hex
                        ? '사진에서 색을 읽었어요. 아래에서 바꿀 수 있어요.'
                        : validateHex(_hex.text) == null
                        ? '이 색으로 저장해요. 아래에서 바꿀 수 있어요.'
                        : _image.isNotEmpty
                        ? '옷 색을 아래에서 골라 주세요.'
                        : '사진을 넣으면 색을 읽어 채워 드려요.',
                  ),
                  const SizedBox(height: 12),
                  PhotoSourceBar(
                    hasPhoto: _image.isNotEmpty,
                    onPhoto: (image) =>
                        _setPhoto((image: image, title: '', color: '')),
                    onLink: _setPhoto,
                    onClear: _removePhoto,
                  ),
                  gap,
                  TextFormField(
                    key: const Key('field-name'),
                    controller: _name,
                    decoration: const InputDecoration(
                      labelText: '이름 *',
                      hintText: '예: 베이지 니트',
                    ),
                    textInputAction: TextInputAction.next,
                    onChanged: (v) => _nameByUser = v.isNotEmpty,
                    validator: validateName,
                  ),
                  gap,
                  DropdownButtonFormField<String>(
                    key: const Key('field-category'),
                    initialValue: _series,
                    decoration: const InputDecoration(labelText: '종류 *'),
                    items: [
                      for (final s in itemCategories)
                        DropdownMenuItem(
                          value: s,
                          child: Row(
                            children: [
                              SizedBox.square(
                                dimension: 22,
                                child: Garment(
                                  category: s,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(s),
                            ],
                          ),
                        ),
                    ],
                    onChanged: (v) => setState(() => _series = v),
                    validator: (v) => v == null ? '종류를 고르세요.' : null,
                  ),
                  const SizedBox(height: 24),
                  Text('색 *', style: text.titleSmall),
                  const SizedBox(height: 4),
                  Wrap(
                    children: [
                      for (final MapEntry(key: name, value: hex)
                          in clothColors.entries)
                        _ColorDot(
                          name: name,
                          color: Item(
                            id: '',
                            name: '',
                            category: '',
                            hex: hex,
                          ).swatch,
                          selected: draft.hex == hex,
                          onTap: () => _pickHex(hex),
                        ),
                    ],
                  ),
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
                  const SizedBox(height: 8),
                  TextFormField(
                    key: const Key('field-hex'),
                    controller: _hex,
                    decoration: const InputDecoration(
                      labelText: '색상코드 (#RRGGBB)',
                      hintText: '예: #E8DCC8',
                      errorMaxLines: 2,
                    ),
                    // 미리보기 갱신
                    onChanged: (v) => setState(
                      () =>
                          _hexByUser = v.replaceAll('#', '').trim().isNotEmpty,
                    ),
                    validator: validateHex,
                  ),
                  const SizedBox(height: 24),
                  Text('두께', style: text.titleSmall),
                  const SizedBox(height: 8),
                  SegmentedButton<int>(
                    expandedInsets: EdgeInsets.zero,
                    showSelectedIcon: false,
                    segments: [
                      for (final MapEntry(:key, :value) in warmthLabels.entries)
                        ButtonSegment(value: key, label: Text(value)),
                    ],
                    selected: {_warmth},
                    onSelectionChanged: (s) =>
                        setState(() => _warmth = s.first),
                  ),
                  gap,
                  Text('분위기', style: text.titleSmall),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final l in itemLooks)
                        ChoiceChip(
                          label: Text(l),
                          selected: _look == l,
                          onSelected: (_) => setState(() => _look = l),
                        ),
                    ],
                  ),
                  gap,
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
                  if (_isNew && showDark) ...[
                    const SizedBox(height: 24),
                    const DarkPatternDemo(),
                  ],
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    key: const Key('btn-save'),
                    onPressed: _saving ? null : _submit,
                    icon: _saving
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.save),
                    label: Text(_saving ? '저장 중…' : '저장'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 지금 고른 색을 넓게, 사진(없으면 옷 모양)을 그 위에 보여 준다
class _Preview extends StatelessWidget {
  const _Preview(this.draft, {required this.message});

  final Item draft;
  final String message;

  @override
  Widget build(BuildContext context) {
    final color = draft.swatch;
    return Container(
      constraints: const BoxConstraints(minHeight: 128),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(28),
        border: swatchBorder,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Semantics(
              liveRegion: true,
              child: Text(message, style: TextStyle(color: onSwatch(color))),
            ),
          ),
          if (draft.image.isNotEmpty) ...[
            const SizedBox(width: 12),
            SizedBox.square(
              dimension: 92,
              child: ItemPicture(draft, radius: 18),
            ),
          ],
        ],
      ),
    );
  }
}

/// 색 하나 — 보이는 원은 32, 누르는 자리는 48. 색 이름과 '선택됨'을 한 번에 읽어 준다
class _ColorDot extends StatelessWidget {
  const _ColorDot({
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
      selected: selected,
      child: IconButton(
        tooltip: name,
        onPressed: onTap,
        icon: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: swatchBorder,
          ),
          child: selected ? Icon(Icons.check, color: onSwatch(color)) : null,
        ),
      ),
    ),
  );
}
