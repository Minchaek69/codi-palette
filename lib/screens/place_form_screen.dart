// 화면 3 — 추가/수정 폼: Form + 입력 검증 → json-server POST(새로) / PATCH(수정) → 목록 갱신
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/place.dart';
import '../viewmodels/place_view_model.dart';
import '../viewmodels/settings_view_model.dart';
import '../widgets/dark_pattern_demo.dart';

/// StatefulWidget: 입력 중인 글자 · 저장 중 여부처럼 이 화면 안에서 바뀌는 값을 가진다.
class PlaceFormScreen extends StatefulWidget {
  const PlaceFormScreen({super.key, this.initial});

  /// null이면 새로 추가(POST), 있으면 수정(PATCH)
  final Place? initial;

  @override
  State<PlaceFormScreen> createState() => _PlaceFormScreenState();
}

class _PlaceFormScreenState extends State<PlaceFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.initial?.title);
  late final _memo = TextEditingController(text: widget.initial?.memo);
  late String? _category = widget.initial?.category;
  late int _rating = widget.initial?.rating ?? 3;
  bool _saving = false;
  bool _triedSubmit = false; // 한 번 저장을 눌러 본 뒤부터는 입력할 때마다 다시 검사

  bool get _isNew => widget.initial == null;

  @override
  void dispose() {
    _title.dispose();
    _memo.dispose();
    super.dispose();
  }

  // ── 입력 검증 규칙 (테스트: test/place_form_test.dart) ──
  static String? validateTitle(String? v) {
    final t = v?.trim() ?? '';
    if (t.isEmpty) return '이름을 입력하세요.';
    if (t.length < 2) return '이름은 2자 이상이어야 합니다.';
    if (t.length > 30) return '이름은 30자 이하로 줄여 주세요.';
    return null;
  }

  static String? validateMemo(String? v) =>
      (v ?? '').length > 100 ? '메모는 100자 이하로 적어 주세요.' : null;

  Future<void> _submit() async {
    // 검증 실패면 각 칸 아래에 빨간 안내가 뜨고 여기서 멈춘다
    setState(() => _triedSubmit = true);
    if (!_formKey.currentState!.validate()) return;

    final draft = Place(
      id: widget.initial?.id ?? '',
      title: _title.text.trim(),
      category: _category!,
      memo: _memo.text.trim(),
      rating: _rating,
    );

    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    try {
      // await: 서버가 저장을 끝낼 때까지 기다린다 (그동안 버튼은 '저장 중…')
      final saved = await context.read<PlaceViewModel>().save(
        draft,
        isNew: _isNew,
      );
      messenger.showSnackBar(
        SnackBar(content: Text(_isNew ? '추가했습니다.' : '수정했습니다.')),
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

    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? '장소 추가' : '장소 수정')),
      body: Form(
        key: _formKey,
        autovalidateMode: _triedSubmit
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('field-title'),
              controller: _title,
              decoration: const InputDecoration(
                labelText: '이름 *',
                hintText: '예: 중앙도서관 3층',
                border: OutlineInputBorder(),
              ),
              textInputAction: TextInputAction.next,
              validator: validateTitle,
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              key: const Key('field-category'),
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: '카테고리 *',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final c in placeCategories)
                  DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (v) => setState(() => _category = v),
              validator: (v) => v == null ? '카테고리를 고르세요.' : null,
            ),
            const SizedBox(height: 16),
            Text('별점: $_rating'),
            Slider(
              value: _rating.toDouble(),
              min: 0,
              max: 5,
              divisions: 5,
              label: '$_rating',
              onChanged: (v) => setState(() => _rating = v.round()),
            ),
            TextFormField(
              key: const Key('field-memo'),
              controller: _memo,
              decoration: const InputDecoration(
                labelText: '메모',
                border: OutlineInputBorder(),
              ),
              maxLines: 3,
              validator: validateMemo,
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
    );
  }
}
