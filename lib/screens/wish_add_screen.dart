// 화면 — 소원 넣기: 캡처를 올리거나 상품 링크를 붙여 넣으면, 옷만 오려서 위시 항아리에 넣는다.
//   고르기 → (캡처면) 옷 칸 잡기 → 한 벌씩 확인. 단계와 결과는 WishViewModel이 들고 있다.
import 'dart:convert';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/catalog_items.dart';
import '../data/link_product.dart';
import '../data/photo_picker.dart';
import '../data/photo_pieces.dart';
import '../models/item.dart';
import '../viewmodels/item_view_model.dart';
import '../viewmodels/wish_view_model.dart';
import '../widgets/app_style.dart';
import '../widgets/collage.dart';
import '../widgets/garment.dart';
import '../widgets/motion.dart';
import '../widgets/paper_bits.dart';
import '../widgets/wish_jar.dart' show photoAspect;

/// 저장하면 마지막에 넣은 옷(Item)을 돌려주며 닫힌다 → WishJar.newId에 넘기면 위에서 떨어진다.
/// StatefulWidget: 넣는 흐름(ViewModel)을 이 화면이 만들고, 닫힐 때 치운다.
class WishAddScreen extends StatefulWidget {
  const WishAddScreen({super.key, this.model, this.pick = pickPhoto});

  final WishViewModel? model; // 테스트에서 가짜로 바꿀 때
  final Future<String?> Function({required bool camera}) pick;

  @override
  State<WishAddScreen> createState() => _WishAddScreenState();
}

class _WishAddScreenState extends State<WishAddScreen> {
  late final WishViewModel _vm = widget.model ?? _makeModel();
  final _scroll = ScrollController();
  WishStep _shown = WishStep.start;
  bool _picking = false; // 사진첩이 열려 있는 중

  WishViewModel _makeModel() {
    final items = context.read<ItemViewModel>();
    const whole = Rect.fromLTWH(0, 0, 1, 1);
    return WishViewModel(
      findLink: LinkProductRepository().find,
      findPieces: findPieces,
      crop: cropPhoto,
      shrink: (image) => cropPhoto(image, whole, maxSide: 500),
      cutOut: items.cutOut,
      readColor: items.readColor,
      save: (item) => items.save(item, isNew: true),
    );
  }

  @override
  void initState() {
    super.initState();
    _vm.addListener(_onStep);
  }

  @override
  void dispose() {
    _vm.removeListener(_onStep);
    if (widget.model == null) _vm.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// 단계가 바뀌면 자판을 내리고 새 단계의 맨 위부터 보인다
  void _onStep() {
    if (_vm.step == _shown) return;
    _shown = _vm.step;
    FocusManager.instance.primaryFocus?.unfocus();
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _pick({required bool camera}) async {
    // 웹은 예외 — 오래된 브라우저는 '취소'를 알려 주지 않아 버튼이 영영 잠길 수 있다
    if (_picking && !kIsWeb) return;
    _picking = true;
    try {
      final image = await widget.pick(camera: camera);
      if (image != null && mounted) await _vm.openPicture(image);
    } on PlatformException catch (e) {
      _vm.say(e.message ?? '사진을 가져오지 못했어요.');
    } catch (_) {
      _vm.say('사진을 가져오지 못했어요. 다시 시도해 주세요.');
    } finally {
      _picking = false;
    }
  }

  Future<void> _save() async {
    final messenger = ScaffoldMessenger.of(context);
    final done = await _vm.saveAll();
    if (!done || !mounted) return;
    final n = _vm.saved.length;
    messenger.showSnackBar(
      SnackBar(content: Text(n == 1 ? '항아리에 넣었어요.' : '$n벌을 항아리에 넣었어요.')),
    );
    Navigator.of(context).pop(_vm.saved.last);
  }

  /// 뒤로 — 한 단계씩. 고친 내용이 있으면 먼저 묻는다
  Future<void> _back(bool didPop) async {
    if (didPop || _vm.saving) return;
    if (_vm.step == WishStep.confirm &&
        (_vm.touched || _vm.saved.isNotEmpty) &&
        !await _sure()) {
      return;
    }
    if (!mounted) return;
    if (_vm.saved.isNotEmpty) return Navigator.of(context).pop(_vm.saved.last);
    if (!_vm.back()) Navigator.of(context).pop();
  }

  Future<bool> _sure() async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('넣지 않고 돌아갈까요?'),
          content: const Text('여기서 적은 내용은 사라져요.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('계속 쓰기'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('돌아가기'),
            ),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _vm,
    builder: (context, _) {
      final step = _vm.step;
      return PopScope(
        canPop: step == WishStep.start && _vm.saved.isEmpty,
        onPopInvokedWithResult: (didPop, _) => _back(didPop),
        child: Scaffold(
          backgroundColor: Paper.butter,
          appBar: AppBar(
            title: step == WishStep.confirm ? const Text('이렇게 넣을까요?') : null,
          ),
          bottomNavigationBar: switch (step) {
            WishStep.start => null,
            WishStep.frame => _BottomButton(
              busy: _vm.busy,
              icon: Icons.content_cut,
              label: _vm.chosen > 1 ? '${_vm.chosen}벌 오리기' : '오리기',
              onPressed: _vm.chosen == 0 ? null : _vm.cut,
            ),
            WishStep.confirm => _BottomButton(
              busy: _vm.busy,
              icon: Icons.check,
              label: !_vm.ready
                  ? '옷 종류를 골라 주세요'
                  : _vm.drafts.length > 1
                  ? '${_vm.drafts.length}벌 항아리에 넣기'
                  : '항아리에 넣기',
              onPressed: _vm.ready ? _save : null,
            ),
          },
          body: LayoutBuilder(
            builder: (context, box) => SingleChildScrollView(
              controller: _scroll,
              padding: EdgeInsets.fromLTRB(
                sideOf(context),
                0,
                sideOf(context),
                step == WishStep.start ? bottomOf(context) : 12,
              ),
              child: IgnorePointer(
                ignoring: _vm.saving,
                child: switch (step) {
                  WishStep.start => _Start(_vm, onPick: _pick),
                  WishStep.frame => _Framing(_vm, height: box.maxHeight),
                  WishStep.confirm => _Confirm(_vm),
                },
              ),
            ),
          ),
        ),
      );
    },
  );
}

/// 화면 아래에 늘 보이는 큰 버튼. 일하는 동안에는 무엇을 하는지 적는다
class _BottomButton extends StatelessWidget {
  const _BottomButton({
    required this.busy,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final String? busy;
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SafeArea(
    minimum: const EdgeInsets.only(bottom: 16),
    // 자판이 올라오면 버튼도 그 위로 올라온다
    child: Padding(
      padding: EdgeInsets.fromLTRB(
        sideOf(context),
        8,
        sideOf(context),
        MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Semantics(
        liveRegion: busy != null,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            minimumSize: const Size(double.infinity, 56),
            // 꺼져 있을 때의 글자가 다음 할 일을 알려 주므로 흐리게 두지 않는다
            disabledBackgroundColor: Colors.white,
            disabledForegroundColor: const Color(0xFF565B66),
          ),
          onPressed: busy == null ? onPressed : null,
          icon: busy == null
              ? Icon(icon)
              : const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                ),
          label: Text(busy ?? label),
        ),
      ),
    ),
  );
}

/// 놓치면 안 되는 안내 한 줄
class _Say extends StatelessWidget {
  const _Say(this.message, {this.trailing});

  final String message;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      constraints: const BoxConstraints(minHeight: 52),
      padding: const EdgeInsets.fromLTRB(18, 10, 8, 10),
      decoration: BoxDecoration(
        color: inkColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              message,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: Colors.white),
            ),
          ),
          trailing ?? const SizedBox(width: 10),
        ],
      ),
    ),
  );
}

// ── ① 고르기 ──

class _Start extends StatelessWidget {
  const _Start(this.vm, {required this.onPick});

  final WishViewModel vm;
  final void Function({required bool camera}) onPick;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final shot = canChoosePhoto || canTakePhoto;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BigTitle(vm.needsShot ? '링크는 챙겼어요.\n이제 캡처 한 장만' : '갖고 싶은 옷,\n어디서 봤어요?'),
        const SizedBox(height: 20),
        if (vm.problem != null || vm.needsShot) ...[
          _Say(
            vm.problem ?? '사진을 가져올 수 없는 쇼핑몰이에요. 상품 화면을 캡처해서 올려 주세요.',
            trailing: vm.needsShot
                ? IconButton(
                    tooltip: '이 링크 버리기',
                    color: Colors.white,
                    onPressed: vm.forgetLink,
                    icon: const Icon(Icons.close),
                  )
                : null,
          ),
          const SizedBox(height: 14),
        ],
        if (shot) ...[
          _ShotCard(onTap: () => onPick(camera: !canChoosePhoto)),
          const SizedBox(height: 14),
        ],
        if (!vm.needsShot || !shot) _LinkCard(vm),
        if (canTakePhoto) ...[
          const SizedBox(height: 8),
          Center(
            child: TextButton.icon(
              onPressed: () => onPick(camera: true),
              icon: const Icon(Icons.photo_camera_outlined),
              label: const Text('매장에서 봤다면 바로 찍기'),
            ),
          ),
        ],
        if (!shot)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text(
              '이 기기에서는 사진을 고를 수 없어요. 폰이나 웹에서 열면 캡처도 올릴 수 있어요.',
              style: text.bodySmall,
            ),
          ),
      ],
    );
  }
}

/// '스크린샷 올리기' — 캡처에서 옷만 떨어져 나온 그림이 하는 일을 보여 준다
class _ShotCard extends StatelessWidget {
  const _ShotCard({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Semantics(
      button: true,
      child: Material(
        color: const Color(0xFFC9D3DE),
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const ExcludeSemantics(child: ClipRect(child: _ShotArt())),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 4, 22, 22),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('스크린샷 올리기', style: text.titleLarge),
                          const SizedBox(height: 4),
                          Text(
                            '캡처에서 옷만 오려 드려요.\n여러 벌도 한 번에 돼요.',
                            style: text.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: inkColor,
                      child: Icon(Icons.arrow_upward, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ShotArt extends StatelessWidget {
  const _ShotArt();

  static final _knit = catalogItems.firstWhere(
    (i) => i.image == 'asset:ls463',
    orElse: () => catalogItems.first,
  );

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 200,
    child: Center(
      child: SizedBox(
        width: 290,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // 캡처한 쇼핑 화면
            Positioned(
              left: 8,
              top: 26,
              child: Tilted(
                -7,
                child: Container(
                  width: 122,
                  height: 200,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 100,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE4E8EE),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: SizedBox.square(
                            dimension: 72,
                            child: Opacity(
                              opacity: 0.28,
                              child: ItemPicture(_knit),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final w in [76.0, 50.0])
                        Container(
                          width: w,
                          height: 8,
                          margin: const EdgeInsets.only(bottom: 7),
                          decoration: BoxDecoration(
                            color: const Color(0xFFD5DAE2),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            // 오려 낸 스티커
            Positioned(
              right: 0,
              top: 22,
              width: 190,
              height: 150,
              child: Tilted(8, child: ItemPicture(_knit)),
            ),
            const Positioned(
              right: 6,
              top: 158,
              child: StickerTag('싹둑', icon: Icons.content_cut, tilt: -6),
            ),
          ],
        ),
      ),
    ),
  );
}

/// '링크 붙여넣기' — 붙여 넣는 순간 바로 찾는다.
/// StatefulWidget: 입력 중인 글자는 이 칸만 쓴다.
class _LinkCard extends StatefulWidget {
  const _LinkCard(this.vm);

  final WishViewModel vm;

  @override
  State<_LinkCard> createState() => _LinkCardState();
}

class _LinkCardState extends State<_LinkCard> {
  final _text = TextEditingController();
  String _last = '';

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _find() => widget.vm.openLink(_text.text);

  void _onChanged(String now) {
    // 한 번에 여러 글자가 늘고 그 안에 링크가 있으면 붙여 넣은 것이다
    final pasted =
        now.length - _last.length > 8 &&
        LinkProductRepository.linkIn(now) != null;
    _last = now;
    if (pasted) _find();
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    if (!mounted) return;
    final words = data?.text?.trim() ?? '';
    if (words.isEmpty) return widget.vm.say('복사한 링크가 없어요.');
    _text.text = _last = words;
    _find();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final busy = widget.vm.busy;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('링크 붙여넣기', style: text.titleLarge),
          const SizedBox(height: 4),
          Text('상품 페이지에서 사진 · 이름 · 가격을 찾아와요.', style: text.bodyMedium),
          const SizedBox(height: 14),
          TextField(
            key: const Key('wish-link'),
            controller: _text,
            enabled: busy == null,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.search,
            onChanged: _onChanged,
            onSubmitted: (_) => _find(),
            decoration: InputDecoration(
              fillColor: const Color(0xFFF1F2F4),
              hintText: 'https://…',
              suffixIcon: IconButton(
                tooltip: '복사한 링크 붙여넣기',
                icon: const Icon(Icons.content_paste),
                onPressed: busy == null ? _paste : null,
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (busy == null)
            FilledButton(onPressed: _find, child: const Text('찾기'))
          else
            Semantics(
              liveRegion: true,
              child: Row(
                children: [
                  const SizedBox.square(
                    dimension: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.4),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: Text(busy, style: text.titleSmall)),
                  TextButton(
                    onPressed: widget.vm.cancel,
                    child: const Text('그만두기'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

// ── ② 옷 칸 잡기 ──

class _Framing extends StatelessWidget {
  const _Framing(this.vm, {required this.height});

  final WishViewModel vm;
  final double height; // 스크롤 없이 보이는 높이

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scale = MediaQuery.textScalerOf(context).scale(10) / 10;
    // 제목 · 버튼 자리를 뺀 나머지를 사진이 쓴다 → 칸을 끌 때 화면이 같이 움직이지 않는다
    final room = height - 176 * scale - (vm.problem == null ? 0 : 76 * scale);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          header: true,
          child: Text('갖고 싶은 옷을 눌러 주세요', style: text.titleLarge),
        ),
        const SizedBox(height: 4),
        Text(
          '옷만 나온 사진이 가장 잘 오려져요.\n입고 있는 사진은 사람도 같이 오려져요.',
          style: text.bodyMedium,
        ),
        if (vm.problem case final p?) ...[const SizedBox(height: 10), _Say(p)],
        _Board(vm, height: room < 300 ? 300 : room),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            ActionChip(
              avatar: const Icon(Icons.add),
              label: const Text('칸 추가'),
              onPressed: vm.busy == null ? vm.addFrame : null,
            ),
            FilterChip(
              avatar: Icon(
                Icons.fullscreen,
                color: vm.isWhole ? Colors.white : inkColor,
              ),
              label: const Text('사진 전체'),
              selected: vm.isWhole,
              onSelected: vm.busy == null ? (_) => vm.useWhole() : null,
            ),
          ],
        ),
      ],
    );
  }
}

/// 캡처 + 그 위의 칸들.
/// StatefulWidget: 사진의 비율은 사진이 열린 뒤에야 알고, 칸을 그리기 시작한 점을 기억한다.
class _Board extends StatefulWidget {
  const _Board(this.vm, {required this.height});

  final WishViewModel vm;
  final double height;

  @override
  State<_Board> createState() => _BoardState();
}

class _BoardState extends State<_Board> {
  late final ImageProvider _image = _provider(widget.vm.picture);
  ImageStream? _stream;
  late final _listener = ImageStreamListener((info, _) {
    final a = info.image.width / info.image.height;
    info.dispose();
    if (mounted) setState(() => _aspect = a);
  }, onError: (_, _) {});
  double _aspect = 0.5; // 폰 화면 비율로 시작한다
  Offset? _start;

  static const _pad = 32.0; // 모서리 손잡이가 사진 밖으로 나오는 만큼

  static ImageProvider _provider(String src) => src.startsWith('data:')
      ? MemoryImage(base64Decode(src.substring(src.indexOf(',') + 1)))
      : NetworkImage(
          src,
          webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
        );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_stream != null) return;
    _stream = _image.resolve(createLocalImageConfiguration(context))
      ..addListener(_listener);
  }

  @override
  void dispose() {
    _stream?.removeListener(_listener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final vm = widget.vm;
    return LayoutBuilder(
      builder: (context, box) {
        final fit = applyBoxFit(
          BoxFit.contain,
          Size(_aspect, 1),
          Size(box.maxWidth - _pad * 2, widget.height - _pad * 2),
        ).destination;
        Offset part(Offset px) => Offset(px.dx / fit.width, px.dy / fit.height);
        Rect onScreen(Rect r) => Rect.fromLTRB(
          _pad + r.left * fit.width,
          _pad + r.top * fit.height,
          _pad + r.right * fit.width,
          _pad + r.bottom * fit.height,
        );
        final frames = vm.frames;
        return Center(
          child: SizedBox(
            width: fit.width + _pad * 2,
            height: fit.height + _pad * 2,
            child: IgnorePointer(
              ignoring: vm.busy != null,
              child: Stack(
                children: [
                  Positioned.fromRect(
                    rect: onScreen(const Rect.fromLTWH(0, 0, 1, 1)),
                    child: _Grab(
                      // 빈 곳에서 끌면 새 칸이 그려진다
                      onStart: (at) {
                        _start = part(at);
                        vm.addFrame(Rect.fromPoints(_start!, _start!));
                      },
                      onMove: (at, _) =>
                          vm.drawFrame(Rect.fromPoints(_start!, part(at))),
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image(
                          image: _image,
                          fit: BoxFit.fill,
                          semanticLabel: '올린 캡처',
                          errorBuilder: (_, _, _) =>
                              const Center(child: Text('사진을 열 수 없어요')),
                        ),
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _Shade(
                          area: onScreen(const Rect.fromLTWH(0, 0, 1, 1)),
                          holes: [
                            for (final f in frames)
                              if (f.on) onScreen(f.rect),
                          ],
                          ghosts: [
                            for (final f in frames)
                              if (!f.on) onScreen(f.rect),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (vm.busy != null)
                    Center(
                      child: StickerTag(vm.busy!, icon: Icons.content_cut),
                    ),
                  // 큰 칸이 작은 칸을 가리지 않게 큰 것부터 놓고, 잡고 있는 칸은 맨 위에
                  for (final n in _stacked(frames, vm.active))
                    Positioned.fromRect(
                      rect: onScreen(frames[n].rect),
                      child: _Frame(
                        vm,
                        n,
                        part: part,
                        order: [
                          for (final (i, f) in frames.indexed)
                            if (f.on) i,
                        ].indexOf(n),
                      ),
                    ),
                  if (vm.active >= 0)
                    for (final corner in const [
                      (left: true, top: true),
                      (left: false, top: true),
                      (left: true, top: false),
                      (left: false, top: false),
                    ])
                      _handle(
                        vm,
                        onScreen(frames[vm.active].rect),
                        corner,
                        part,
                      ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  static List<int> _stacked(List<WishFrame> frames, int active) {
    double area(int n) => frames[n].rect.width * frames[n].rect.height;
    return [
        for (var n = 0; n < frames.length; n++)
          if (n != active) n,
      ]
      ..sort((a, b) => area(b).compareTo(area(a)))
      ..addAll([if (active >= 0) active]);
  }

  Widget _handle(
    WishViewModel vm,
    Rect rect,
    ({bool left, bool top}) corner,
    Offset Function(Offset) part,
  ) {
    const size = 48.0, out = 8.0; // 손가락이 옷을 가리지 않게 바깥으로 조금 뺀다
    final x = corner.left ? rect.left - out : rect.right + out;
    final y = corner.top ? rect.top - out : rect.bottom + out;
    return Positioned(
      left: x - size / 2,
      top: y - size / 2,
      width: size,
      height: size,
      child: ExcludeSemantics(
        child: _Grab(
          key: ValueKey(corner),
          eager: true,
          onMove: (_, by) => vm.resizeFrame(vm.active, corner, part(by)),
          child: Align(
            alignment: Alignment(
              corner.left ? out / 20 : -out / 20,
              corner.top ? out / 20 : -out / 20,
            ),
            child: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: inkColor, width: 3),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 끌기. 화면 스크롤보다 먼저 받아서, 칸을 끄는 동안 화면이 움직이지 않는다
class _Grab extends StatelessWidget {
  const _Grab({
    super.key,
    this.onStart,
    required this.onMove,
    this.eager = false,
    required this.child,
  });

  final ValueChanged<Offset>? onStart;
  final void Function(Offset at, Offset by) onMove;
  final bool eager; // 닿자마자 잡는다 (손잡이)
  final Widget child;

  @override
  Widget build(BuildContext context) => RawGestureDetector(
    behavior: HitTestBehavior.opaque,
    gestures: {
      _QuickPan: GestureRecognizerFactoryWithHandlers<_QuickPan>(
        () => _QuickPan(eager: eager),
        (pan) => pan
          ..dragStartBehavior = DragStartBehavior.down
          ..onStart = ((d) => onStart?.call(d.localPosition))
          ..onUpdate = ((d) => onMove(d.localPosition, d.delta)),
      ),
    },
    child: child,
  );
}

class _QuickPan extends PanGestureRecognizer {
  _QuickPan({required this.eager});

  final bool eager;

  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    if (eager) resolve(GestureDisposition.accepted);
  }

  @override
  bool hasSufficientGlobalDistanceToAccept(
    PointerDeviceKind kind,
    double? slop,
  ) => globalDistanceMoved.abs() > 8;
}

/// 옷 칸 하나 — 누르면 고르고, 끌면 옮긴다. 자판: Enter 고르기 · 화살표 옮기기 · Shift+화살표 크기
class _Frame extends StatelessWidget {
  const _Frame(this.vm, this.n, {required this.part, required this.order});

  final WishViewModel vm;
  final int n;
  final int order; // 고른 순서 (안 골랐으면 -1)
  final Offset Function(Offset) part;

  static final _arrows = {
    LogicalKeyboardKey.arrowLeft: const Offset(-0.02, 0),
    LogicalKeyboardKey.arrowRight: const Offset(0.02, 0),
    LogicalKeyboardKey.arrowUp: const Offset(0, -0.02),
    LogicalKeyboardKey.arrowDown: const Offset(0, 0.02),
  };

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    if (e is KeyUpEvent) return KeyEventResult.ignored;
    if (_arrows[e.logicalKey] case final by?) {
      HardwareKeyboard.instance.isShiftPressed
          ? vm.resizeFrame(n, (left: false, top: false), by)
          : vm.moveFrame(n, by);
      return KeyEventResult.handled;
    }
    if (e.logicalKey == LogicalKeyboardKey.enter ||
        e.logicalKey == LogicalKeyboardKey.space) {
      vm.tapFrame(n);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final f = vm.frames[n];
    return Focus(
      onKeyEvent: _onKey,
      child: Builder(
        builder: (context) {
          final focused = Focus.of(context).hasFocus;
          final box = Semantics(
            button: true,
            selected: f.on,
            label: '옷 칸 ${n + 1}',
            onTap: () => vm.tapFrame(n),
            excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => vm.tapFrame(n),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: focused
                      ? Border.all(color: const Color(0xFF5E7FA8), width: 5)
                      : null,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: f.on
                      ? null
                      : const CircleAvatar(
                          radius: 15,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.add, size: 20, color: inkColor),
                        ),
                ),
              ),
            ),
          );
          // 고르지 않은 칸은 누르기만 된다 → 그 위에서도 새 칸을 그릴 수 있다
          return f.on
              ? _Grab(onMove: (_, by) => vm.moveFrame(n, part(by)), child: box)
              : box;
        },
      ),
    );
  }
}

/// 고르지 않은 곳은 어둡게, 고른 옷은 흰 테두리로
class _Shade extends CustomPainter {
  const _Shade({required this.area, required this.holes, required this.ghosts});

  final Rect area;
  final List<Rect> holes;
  final List<Rect> ghosts;

  static const _round = Radius.circular(14);

  @override
  void paint(Canvas canvas, Size size) {
    var shade = Path()
      ..addRRect(RRect.fromRectAndRadius(area, const Radius.circular(16)));
    for (final h in holes) {
      shade = Path.combine(
        PathOperation.difference,
        shade,
        Path()..addRRect(RRect.fromRectAndRadius(h, _round)),
      );
    }
    canvas.drawPath(shade, Paint()..color = const Color(0x6622252C));
    final line = Paint()..style = PaintingStyle.stroke;
    for (final g in ghosts) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(g.deflate(1), _round),
        line
          ..strokeWidth = 2
          ..color = const Color(0xE6FFFFFF),
      );
    }
    for (final h in holes) {
      final r = RRect.fromRectAndRadius(h, _round);
      canvas
        ..drawRRect(
          r.inflate(2.5),
          line
            ..strokeWidth = 2
            ..color = inkColor,
        )
        ..drawRRect(
          r,
          line
            ..strokeWidth = 4
            ..color = Colors.white,
        );
    }
  }

  @override
  bool shouldRepaint(_Shade old) => true; // 끄는 동안 계속 바뀐다
}

// ── ③ 확인 ──

class _Confirm extends StatelessWidget {
  const _Confirm(this.vm);

  final WishViewModel vm;

  @override
  Widget build(BuildContext context) {
    final many = vm.drafts.length > 1;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (vm.problem case final p?) _Say(p),
        const SizedBox(height: 12),
        for (final (n, d) in vm.drafts.indexed)
          Padding(
            key: ValueKey(d.id),
            padding: EdgeInsets.only(bottom: n < vm.drafts.length - 1 ? 44 : 8),
            child: _DraftCard(
              d,
              vm: vm,
              tilt: n.isEven ? -5 : 4,
              onRemove: many ? () => vm.remove(d.id) : null,
            ),
          ),
      ],
    );
  }
}

/// 넣을 옷 한 벌.
/// StatefulWidget: 입력 칸의 글자와 '더 고르기'를 펼쳤는지는 이 칸만 쓴다.
class _DraftCard extends StatefulWidget {
  const _DraftCard(
    this.draft, {
    required this.vm,
    required this.tilt,
    required this.onRemove,
  });

  final WishDraft draft;
  final WishViewModel vm;
  final double tilt;
  final VoidCallback? onRemove;

  @override
  State<_DraftCard> createState() => _DraftCardState();
}

class _DraftCardState extends State<_DraftCard> {
  late final _name = TextEditingController(text: widget.draft.name);
  late final _price = TextEditingController(text: widget.draft.price);
  late final _link = TextEditingController(text: widget.draft.link);
  late bool _more = widget.draft.hex.isEmpty; // 색을 못 읽었으면 펼쳐 둔다

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _link.dispose();
    super.dispose();
  }

  void _edit(WishDraft d) => widget.vm.edit(d);

  @override
  Widget build(BuildContext context) {
    final d = widget.draft;
    final vm = widget.vm;
    final text = Theme.of(context).textTheme;
    final shop = LinkProductRepository.linkIn(d.link);
    final cut = d.sticker != null && d.asSticker;
    const gap = SizedBox(height: 12);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 왜 움직이나: 사진에서 옷만 떨어져 나와 스티커가 된 순간을 보여 준다
        AnimatedSwitcher(
          duration: reduceMotion(context)
              ? Duration.zero
              : const Duration(milliseconds: 420),
          transitionBuilder: (child, a) => FadeTransition(
            opacity: a,
            child: ScaleTransition(
              scale: a.drive(
                Tween(
                  begin: 0.8,
                  end: 1.0,
                ).chain(CurveTween(curve: Curves.easeOutBack)),
              ),
              child: child,
            ),
          ),
          child: SizedBox(
            key: ValueKey(d.asSticker),
            height: widget.onRemove == null ? 280 : 220,
            child: Center(
              child: Tilted(
                widget.tilt,
                child: cut
                    ? ItemPicture(d.toItem())
                    : AspectRatio(
                        aspectRatio: photoAspect(d.shown),
                        child: ItemPicture(d.toItem(), radius: 18),
                      ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (d.sticker == null)
          Text(
            '배경이 복잡하거나 막힌 사진이라 옷만 오리지 못했어요.\n흰 테두리를 두른 사진으로 넣을게요.',
            textAlign: TextAlign.center,
            style: text.bodyMedium,
          ),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            if (d.sticker != null)
              ActionChip(
                avatar: Icon(
                  d.asSticker ? Icons.image_outlined : Icons.content_cut,
                ),
                label: Text(d.asSticker ? '원본 사진 쓰기' : '스티커로 쓰기'),
                onPressed: () => _edit(d.copyWith(asSticker: !d.asSticker)),
              ),
            if (vm.drafts.length == 1 && vm.saved.isEmpty)
              ActionChip(
                avatar: const Icon(Icons.crop),
                label: const Text('칸 다시 잡기'),
                onPressed: () => vm.picture.isEmpty ? vm.reframe(d) : vm.back(),
              ),
            if (widget.onRemove != null)
              ActionChip(
                avatar: const Icon(Icons.close),
                label: const Text('빼기'),
                onPressed: widget.onRemove,
              ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          key: Key('wish-name-${d.id}'),
          controller: _name,
          maxLength: 30,
          style: text.titleLarge,
          decoration: InputDecoration(
            labelText: '이름',
            // 비워 두면 이 이름으로 저장된다
            hintText: d.autoName,
            floatingLabelBehavior: FloatingLabelBehavior.always,
            counterText: '',
          ),
          onChanged: (v) => _edit(widget.draft.copyWith(name: v)),
        ),
        gap,
        Text(d.category.isEmpty ? '종류를 골라 주세요' : '종류', style: text.titleSmall),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          children: [
            for (final c in itemCategories)
              ChoiceChip(
                label: Text(c),
                selected: d.category == c,
                onSelected: (_) =>
                    _edit(d.copyWith(category: c, categoryByUser: true)),
              ),
          ],
        ),
        gap,
        TextField(
          key: Key('wish-price-${d.id}'),
          controller: _price,
          decoration: const InputDecoration(
            labelText: '가격 (선택)',
            hintText: '예: 39,000원',
          ),
          onChanged: (v) => _edit(widget.draft.copyWith(price: v)),
        ),
        gap,
        TextField(
          key: Key('wish-link-${d.id}'),
          controller: _link,
          keyboardType: TextInputType.url,
          decoration: InputDecoration(
            labelText: '상품 링크 (선택)',
            hintText: 'https://…',
            helperText: shop?.host,
            errorText: d.link.trim().isNotEmpty && shop == null
                ? '링크로 읽을 수 없어 저장되지 않아요.'
                : null,
          ),
          onChanged: (v) => _edit(widget.draft.copyWith(link: v)),
        ),
        const SizedBox(height: 4),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => setState(() => _more = !_more),
            icon: Icon(_more ? Icons.expand_less : Icons.expand_more),
            label: Text(
              [
                d.hex.isEmpty ? '색을 골라 주세요' : colorNameOf(d.hex),
                warmthLabels[d.warmth]!,
                d.look,
              ].join(' · '),
            ),
          ),
        ),
        if (_more) ...[
          Wrap(
            children: [
              for (final MapEntry(key: name, value: hex) in wishColors.entries)
                _ColorDot(
                  name,
                  swatchOf(hex),
                  selected: d.hex.isNotEmpty && colorNameOf(d.hex) == name,
                  onTap: () => _edit(d.copyWith(hex: hex)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            children: [
              for (final MapEntry(:key, :value) in warmthLabels.entries)
                ChoiceChip(
                  label: Text(value),
                  selected: d.warmth == key,
                  onSelected: (_) => _edit(d.copyWith(warmth: key)),
                ),
            ],
          ),
          Wrap(
            spacing: 6,
            children: [
              for (final l in itemLooks)
                ChoiceChip(
                  label: Text(l),
                  selected: d.look == l,
                  onSelected: (_) => _edit(d.copyWith(look: l)),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot(
    this.name,
    this.color, {
    required this.selected,
    required this.onTap,
  });

  final String name;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: IconButton(
      tooltip: name,
      onPressed: onTap,
      icon: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 3),
        ),
        child: selected
            ? Icon(Icons.check, size: 18, color: onSwatch(color))
            : null,
      ),
    ),
  );
}
