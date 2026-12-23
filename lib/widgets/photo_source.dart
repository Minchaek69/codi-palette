// 사진 넣기 버튼 줄 — 촬영 · 사진 선택 · 링크(Pinterest · 상품 페이지 · 이미지). 옷 폼과 영감 화면이 같이 쓴다.
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/photo_picker.dart';
import '../data/pin_repository.dart';
import '../viewmodels/item_view_model.dart';
import 'app_style.dart';

/// StatefulWidget: 링크를 여는 중인지 · 몇 번째 시도인지는 이 버튼 줄만 쓴다.
class PhotoSourceBar extends StatefulWidget {
  const PhotoSourceBar({
    super.key,
    required this.onPhoto,
    this.onLink,
    this.hasPhoto = false,
    this.onClear,
    this.onBusy,
    this.big = false,
    this.quiet = false,
    this.extra = const [],
  });

  /// 고른 사진 (https 주소 또는 data:image/…)
  final ValueChanged<String> onPhoto;

  /// 링크로 넣은 사진의 이름 · 색까지 받고 싶을 때. 없으면 링크 사진도 onPhoto로 온다
  final ValueChanged<LinkPhoto>? onLink;
  final bool hasPhoto;
  final VoidCallback? onClear;

  /// 링크를 여는 동안 true — 사진이 오기 전에 저장하지 않게 폼이 듣는다
  final ValueChanged<bool>? onBusy;

  /// 아직 사진이 없을 때 첫 버튼을 크게 보여 준다 (폰은 '찍어서 넣기')
  final bool big;

  /// 큰 버튼을 흰색으로 — 저장이 먹색 주인공이 되었을 때
  final bool quiet;

  /// 같은 줄에 덧붙일 버튼 (예: 원본 사진 쓰기)
  final List<Widget> extra;

  @override
  State<PhotoSourceBar> createState() => _PhotoSourceBarState();
}

class _PhotoSourceBarState extends State<PhotoSourceBar> {
  int _turn = 0; // 몇 번째 시도인지 — 늦게 끝난 옛 시도는 버린다
  bool _opening = false; // 링크를 여는 중
  bool _picking = false; // 카메라 · 사진첩이 열려 있는 중

  Future<void> _load<T>(
    Future<T?> Function() load,
    ValueChanged<T> onDone,
  ) async {
    final turn = ++_turn;
    final messenger = ScaffoldMessenger.of(context);
    String? problem;
    try {
      final photo = await load();
      if (photo != null && mounted && turn == _turn) onDone(photo);
    } on FormatException catch (e) {
      problem = e.message;
    } on PlatformException catch (e) {
      problem = e.message;
    } catch (_) {
      problem = '사진을 가져오지 못했습니다. 다시 시도해 주세요.';
    }
    if (problem != null && mounted && turn == _turn) {
      messenger.showSnackBar(SnackBar(content: Text(problem)));
    }
  }

  Future<void> _pick({required bool camera}) async {
    // 창이 뜨기 전에 두 번 누르면 두 번째 시도가 첫 사진을 버리므로 한 번만 받는다.
    // 웹은 예외 — 오래된 브라우저는 '취소'를 알려 주지 않아 버튼이 영영 잠길 수 있다
    if (_picking && !kIsWeb) return;
    _picking = true;
    await _load(() => pickPhoto(camera: camera), widget.onPhoto);
    _picking = false;
  }

  void _setOpening(bool v) {
    setState(() => _opening = v);
    widget.onBusy?.call(v);
  }

  Future<void> _pasteLink() async {
    if (_picking && !kIsWeb) return;
    final vm = context.read<ItemViewModel>();
    final link = await showDialog<String>(
      context: context,
      builder: (_) => const _LinkDialog(),
    );
    if (link == null || !mounted) return;
    _setOpening(true);
    await _load(() => vm.resolveLink(link), (LinkPhoto photo) {
      final onLink = widget.onLink;
      onLink == null ? widget.onPhoto(photo.image) : onLink(photo);
    });
    if (mounted) _setOpening(false);
  }

  void _clear() {
    _turn++;
    widget.onClear!();
  }

  @override
  Widget build(BuildContext context) {
    final big = widget.big && !widget.hasPhoto;
    final take = canTakePhoto
        ? (
            Icons.photo_camera_outlined,
            widget.big ? (big ? '찍어서 넣기' : '다시 찍기') : '촬영',
            () => _pick(camera: true),
          )
        : null;
    final choose = canChoosePhoto
        ? (Icons.photo_library_outlined, '사진 선택', () => _pick(camera: false))
        : null;
    final first = big ? take ?? choose : null; // 크게 보여 줄 버튼
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (first case (final icon, final label, final go)?) ...[
          FilledButton.icon(
            style: widget.quiet
                ? FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: inkColor,
                  )
                : null,
            onPressed: _opening ? null : go,
            icon: Icon(icon),
            label: Text(label),
          ),
          const SizedBox(height: 8),
        ],
        Wrap(
          alignment: widget.big ? WrapAlignment.center : WrapAlignment.start,
          spacing: 8,
          runSpacing: 4,
          children: [
            ...widget.extra,
            for (final b in [take, choose])
              if (b case (final icon, final label, final go)? when b != first)
                ActionChip(
                  avatar: Icon(icon),
                  label: Text(label),
                  onPressed: _opening ? null : go,
                ),
            ActionChip(
              avatar: const Icon(Icons.link),
              label: Text(_opening ? '링크 여는 중…' : 'Pinterest · 링크'),
              onPressed: _opening ? null : _pasteLink,
            ),
            if (widget.hasPhoto && widget.onClear != null)
              ActionChip(
                avatar: const Icon(Icons.close),
                label: const Text('사진 빼기'),
                onPressed: _opening ? null : _clear,
              ),
          ],
        ),
      ],
    );
  }
}

/// Pinterest 핀 · 상품 페이지 · 이미지 주소를 붙여 넣는 창
class _LinkDialog extends StatefulWidget {
  const _LinkDialog();

  @override
  State<_LinkDialog> createState() => _LinkDialogState();
}

class _LinkDialogState extends State<_LinkDialog> {
  final _link = TextEditingController();

  @override
  void dispose() {
    _link.dispose();
    super.dispose();
  }

  void _done() => Navigator.of(context).pop(_link.text);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('링크로 사진 넣기'),
      content: TextField(
        key: const Key('field-link'),
        controller: _link,
        autofocus: true,
        keyboardType: TextInputType.url,
        decoration: const InputDecoration(
          hintText: 'https://www.pinterest.com/pin/…',
          helperText: 'Pinterest 핀 · 상품 페이지 · 이미지 주소',
          helperMaxLines: 2,
        ),
        onSubmitted: (_) => _done(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('취소'),
        ),
        FilledButton(onPressed: _done, child: const Text('넣기')),
      ],
    );
  }
}
