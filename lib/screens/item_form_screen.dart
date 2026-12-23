// 화면 3 — 추가/수정 폼: Form + 입력 검증 → json-server POST(새로) / PATCH(수정) → 목록 갱신
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/item.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../widgets/dark_pattern_demo.dart';
import '../widgets/motion.dart';

/// StatefulWidget: 입력 중인 글자 · 저장 중 여부처럼 이 화면 안에서 바뀌는 값을 가진다.
class ItemFormScreen extends StatefulWidget {
  const ItemFormScreen({super.key, this.initial});

  /// null이면 새로 추가(POST), 있으면 수정(PATCH)
  final Item? initial;

  @override
  State<ItemFormScreen> createState() => _ItemFormScreenState();
}

class _ItemFormScreenState extends State<ItemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.initial?.name);
  late final _code = TextEditingController(text: widget.initial?.code);
  late final _hex = TextEditingController(text: widget.initial?.hex ?? '#');
  late final _note = TextEditingController(text: widget.initial?.note);
  late String? _series = widget.initial?.category;
  bool _saving = false;
  bool _triedSubmit = false; // 한 번 저장을 눌러 본 뒤부터는 입력할 때마다 다시 검사

  bool get _isNew => widget.initial == null;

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
    if (t.isEmpty) return '아이템명을 입력하세요.';
    if (t.length < 2) return '아이템명은 2자 이상이어야 합니다.';
    if (t.length > 30) return '아이템명은 30자 이하로 줄여 주세요.';
    return null;
  }

  /// #RRGGBB 형식만 받는다 (잘못된 색상코드가 서버에 들어가지 않게)
  static String? validateHex(String? v) {
    final t = (v ?? '').trim();
    final ok = RegExp(r'^#?[0-9a-fA-F]{6}$').hasMatch(t);
    if (!ok) return '색상코드는 #RRGGBB 형식입니다. 예: #E8DCC8';
    return null;
  }

  static String? validateNote(String? v) =>
      (v ?? '').length > 100 ? '메모는 100자 이하로 적어 주세요.' : null;

  String _normalizeHex(String v) {
    final t = v.trim().replaceAll('#', '');
    return '#${t.toUpperCase()}';
  }

  Future<void> _submit() async {
    // 검증 실패면 각 칸 아래에 빨간 안내가 뜨고 여기서 멈춘다
    setState(() => _triedSubmit = true);
    if (!_formKey.currentState!.validate()) return;

    final draft = Item(
      id: widget.initial?.id ?? '',
      name: _name.text.trim(),
      category: _series!,
      code: _code.text.trim(),
      hex: _normalizeHex(_hex.text),
      note: _note.text.trim(),
    );

    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    try {
      // await: 서버가 저장을 끝낼 때까지 기다린다 (그동안 버튼은 '저장 중…')
      final saved = await context.read<ItemViewModel>().save(
        draft,
        isNew: _isNew,
      );
      messenger.showSnackBar(
        SnackBar(content: Text(_isNew ? '색을 추가했습니다.' : '수정했습니다.')),
      );
      nav.pop(saved);
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('저장하지 못했습니다: $e')));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final showDark = context.watch<SettingsViewModel>().showDarkPattern;
    // 입력한 색상코드를 바로 미리보기 (틀리면 회색)
    final preview = Item(
      id: '',
      name: '',
      category: _series ?? '뉴트럴',
      hex: _normalizeHex(_hex.text),
    ).swatch;

    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? '아이템 추가' : '아이템 수정')),
      body: Form(
        key: _formKey,
        autovalidateMode: _triedSubmit
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        // ListView는 화면 밖 칸을 없애 검증에서 빠뜨릴 수 있다 → 모든 칸을 항상 만들어 둔다
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: preview,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.black12),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(child: Text('색상코드를 입력하면 왼쪽에 바로 미리보기됩니다.')),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('field-name'),
                controller: _name,
                decoration: const InputDecoration(
                  labelText: '아이템명 *',
                  hintText: '예: 베이지 니트',
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next,
                validator: validateName,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: const Key('field-category'),
                initialValue: _series,
                decoration: const InputDecoration(
                  labelText: '종류 *',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final s in itemCategories)
                    DropdownMenuItem(
                      value: s,
                      child: Row(
                        children: [
                          Icon(categoryIcon(s), size: 18),
                          const SizedBox(width: 8),
                          Text(s),
                        ],
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => _series = v),
                validator: (v) => v == null ? '종류를 고르세요.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('field-code'),
                controller: _code,
                decoration: const InputDecoration(
                  labelText: '품번 (선택)',
                  hintText: '예: KNT-204',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('field-hex'),
                controller: _hex,
                decoration: const InputDecoration(
                  labelText: '색상코드 * (#RRGGBB)',
                  hintText: '예: #E8DCC8',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}), // 미리보기 갱신
                validator: validateHex,
              ),
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('field-note'),
                controller: _note,
                decoration: const InputDecoration(
                  labelText: '메모',
                  hintText: '예: 데일리 기본. 코디 1순위.',
                  border: OutlineInputBorder(),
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
    );
  }
}
