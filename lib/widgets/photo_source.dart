// 사진 넣기 버튼 줄 — 촬영 · 사진 선택 · 링크(Pinterest · 상품 페이지 · 이미지). 옷 폼과 영감 화면이 같이 쓴다.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/photo_picker.dart';
import '../data/pin_repository.dart';
import '../viewmodels/item_view_model.dart';

/// StatefulWidget: 링크를 여는 중인지 · 몇 번째 시도인지는 이 버튼 줄만 쓴다.
class PhotoSourceBar extends StatefulWidget {
  const PhotoSourceBar({
    super.key,
    required this.onPhoto,
    this.onLink,
    this.hasPhoto = false,
    this.onClear,
  });

  /// 고른 사진 (https 주소 또는 data:image/…)
  final ValueChanged<String> onPhoto;

  /// 링크로 넣은 사진의 이름 · 색까지 받고 싶을 때. 없으면 링크 사진도 onPhoto로 온다
  final ValueChanged<LinkPhoto>? onLink;
  final bool hasPhoto;
  final VoidCallback? onClear;

  @override
  State<PhotoSourceBar> createState() => _PhotoSourceBarState();
}

class _PhotoSourceBarState extends State<PhotoSourceBar> {
  int _turn = 0; // 몇 번째 시도인지 — 늦게 끝난 옛 시도는 버린다
  bool _opening = false; // 링크를 여는 중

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

  Future<void> _pick({required bool camera}) =>
      _load(() => pickPhoto(camera: camera), widget.onPhoto);

  Future<void> _pasteLink() async {
    final vm = context.read<ItemViewModel>();
    final link = await showDialog<String>(
      context: context,
      builder: (_) => const _LinkDialog(),
    );
    if (link == null || !mounted) return;
    setState(() => _opening = true);
    await _load(() => vm.resolveLink(link), (LinkPhoto photo) {
      final onLink = widget.onLink;
      onLink == null ? widget.onPhoto(photo.image) : onLink(photo);
    });
    if (mounted) setState(() => _opening = false);
  }

  void _clear() {
    _turn++;
    widget.onClear!();
  }

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 4,
    children: [
      if (canTakePhoto)
        ActionChip(
          avatar: const Icon(Icons.photo_camera_outlined),
          label: const Text('촬영'),
          onPressed: _opening ? null : () => _pick(camera: true),
        ),
      if (canChoosePhoto)
        ActionChip(
          avatar: const Icon(Icons.photo_library_outlined),
          label: const Text('사진 선택'),
          onPressed: _opening ? null : () => _pick(camera: false),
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
  );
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
