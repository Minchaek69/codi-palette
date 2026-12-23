// 화면 — 소원 한 벌 자세히: 큰 스티커 · 가격 · 상품 페이지, 그리고 내 옷장과 맞춰 본 의견을 모두 펼친다.
// 항아리의 옷(저장한 후보)과 도감의 옷(아직 담지 않은 추천)이 같이 쓴다.
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../data/catalog.dart';
import '../data/link_opener.dart' as opener;
import '../logic/shopping.dart';
import '../models/item.dart';
import '../models/plan.dart';
import '../viewmodels/item_view_model.dart';
import '../widgets/app_style.dart';
import '../widgets/collage.dart';
import '../widgets/garment.dart';
import '../widgets/motion.dart';
import '../widgets/paper_bits.dart';
import '../widgets/wish_jar.dart' show isPlainPhoto, photoAspect;
import 'home_shell.dart';
import 'item_detail_screen.dart';
import 'item_form_screen.dart';

/// StatefulWidget: 저장 중인지, 고친 뒤의 옷과 의견은 이 화면만 쓰는 값이다.
class WishDetailScreen extends StatefulWidget {
  const WishDetailScreen(
    this.item,
    this.advice,
    this.days, {
    super.key,
    this.openLink = opener.openLink,
  });

  final Item item;
  final ShoppingAdvice advice;
  final List<UpcomingDay> days;
  final Future<bool> Function(String https) openLink; // 테스트에서 가짜로 바꾼다

  @override
  State<WishDetailScreen> createState() => _WishDetailScreenState();
}

class _WishDetailScreenState extends State<WishDetailScreen> {
  late Item _item = widget.item;
  late ShoppingAdvice _advice = widget.advice;
  bool _busy = false;

  /// 서버에 쓰고 성공하면 앞 화면으로 돌아간다
  Future<void> _finish(
    Future<void> Function() write, {
    required String done,
    required String failed,
  }) async {
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await write();
      messenger.showSnackBar(SnackBar(content: Text(done)));
      if (mounted) Navigator.of(context).pop();
    } catch (_) {
      messenger.showSnackBar(
        SnackBar(content: Text('$failed 연결을 확인하고 다시 시도해 주세요.')),
      );
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _keep() {
    final vm = context.read<ItemViewModel>();
    return _finish(
      // id는 서버가 새로 붙인다
      () => vm.save(_item.copyWith(id: '', owned: false), isNew: true),
      done: '항아리에 넣었어요.',
      failed: '넣지 못했어요.',
    );
  }

  Future<void> _bought() {
    final vm = context.read<ItemViewModel>();
    return _finish(
      () => vm.save(_item.copyWith(owned: true), isNew: false),
      done: '내 옷장에 넣었어요.',
      failed: '옷장에 넣지 못했어요.',
    );
  }

  Future<void> _drop() async {
    final vm = context.read<ItemViewModel>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('항아리에서 꺼낼까요?'),
        content: Text('${_item.name}\n지우면 되돌릴 수 없어요.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('취소'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('지우기'),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    await _finish(
      () => vm.delete(_item.id),
      done: '항아리에서 지웠어요.',
      failed: '지우지 못했어요.',
    );
  }

  Future<void> _edit() async {
    final vm = context.read<ItemViewModel>();
    final saved = await Navigator.of(
      context,
    ).push<Item>(motionRoute(context, ItemFormScreen(initial: _item)));
    if (saved == null || !mounted) return;
    if (saved.owned) return Navigator.of(context).pop(); // 폼에서 옷장으로 옮겼다
    setState(() {
      _item = saved;
      _advice = adviseOn(saved, vm.lastLoaded, widget.days);
    });
  }

  void _tryOn() {
    context.read<HomeTab>().go(HomeTab.inspire, tryOn: _item);
    // '모두 보기'에서 왔어도 영감 탭이 바로 보이게 탭 화면까지 닫는다
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  Future<void> _visit() async {
    var opened = false;
    try {
      opened = await widget.openLink(_item.link);
    } catch (_) {
      // 아래에서 주소를 복사해 준다
    }
    if (opened || !mounted) return;
    await _copy(_item.link, done: '페이지를 열지 못해 링크를 복사했어요. 브라우저에 붙여 넣어 주세요.');
  }

  Future<void> _copy(String words, {required String done}) async {
    final messenger = ScaffoldMessenger.of(context);
    var said = done;
    try {
      await Clipboard.setData(ClipboardData(text: words));
    } catch (_) {
      said = '복사하지 못했어요: $words';
    }
    messenger.showSnackBar(SnackBar(content: Text(said)));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final a = _advice;
    final idea = isCatalog(_item); // 아직 담지 않은 도감의 옷
    final side = sideOf(context);
    final screen = MediaQuery.sizeOf(context);
    final tall = (screen.width - side * 2).clamp(0.0, screen.height * 0.5);
    final shop = _shopOf(_item.link);
    return PopScope(
      canPop: !_busy, // 저장 중에 나가면 뒤 화면까지 닫힌다
      child: Scaffold(
        backgroundColor: tintPaper(_item.swatch), // 그 옷의 색으로 색지도 물든다
        appBar: AppBar(
          actions: [
            if (!idea) ...[
              IconButton(
                tooltip: '수정',
                icon: const Icon(Icons.edit_outlined),
                onPressed: _busy ? null : _edit,
              ),
              IconButton(
                tooltip: '삭제',
                icon: const Icon(Icons.delete_outline),
                onPressed: _busy ? null : _drop,
              ),
            ],
            const SizedBox(width: 8),
          ],
        ),
        body: ListView(
          padding: EdgeInsets.fromLTRB(side, 0, side, bottomOf(context)),
          children: [
            SizedBox(
              height: tall,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    // 왜 움직이나: 항아리에서 누른 그 스티커가 커져, 같은 옷을 보는 중임을 안다
                    child: Hero(
                      tag: 'shop-${_item.id}',
                      child: SizedBox.expand(
                        child: Tilted(-5, child: _picture),
                      ),
                    ),
                  ),
                  Align(
                    alignment: const Alignment(-0.85, 0.86),
                    child: StickerTag(idea ? '아직 없어요' : '위시 항아리', tilt: 4),
                  ),
                  if (shop.isNotEmpty)
                    Align(
                      alignment: const Alignment(0.9, 0.72),
                      child: StickerTag(
                        shop,
                        icon: Icons.storefront_outlined,
                        tilt: -5,
                        light: true,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            BigTitle(_item.name, maxLines: 3),
            if (_item.price.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(_item.price, style: text.titleLarge),
            ],
            const SizedBox(height: 8),
            Text(
              '${_item.category} · ${warmthLabels[_item.warmth]} · ${_item.look}',
              style: text.bodyMedium,
            ),
            if (_item.note.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(_item.note, style: text.bodyLarge),
            ],
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (_item.link.isNotEmpty) ...[
                  _PaperButton(
                    '상품 페이지 열기',
                    icon: Icons.open_in_new,
                    onPressed: _visit,
                  ),
                  _PaperButton(
                    '링크 복사',
                    icon: Icons.link,
                    onPressed: () => _copy(_item.link, done: '링크를 복사했어요.'),
                  ),
                ],
                if (!idea && _item.category != '포인트') // 가방 · 목도리는 놓을 블록이 없다
                  _PaperButton(
                    '블록에서 입어 보기',
                    icon: Icons.auto_awesome_mosaic_outlined,
                    onPressed: _busy ? null : _tryOn,
                  ),
              ],
            ),
            const SizedBox(height: 32),
            _Opinion(advice: a, idea: idea),
            if (a.similar.isNotEmpty) ...[
              const _Heading('비슷한 내 옷과 나란히'),
              _Strip([
                _Compared(_item, label: '이 옷', tilt: -5),
                for (final (n, i) in a.similar.take(5).indexed)
                  _Compared(i, label: '내 옷', tilt: n.isEven ? 4 : -3),
              ]),
            ],
            if (a.outfits.isNotEmpty) ...[
              const _Heading('이 옷으로 만드는 코디'),
              _Strip([for (final o in a.outfits) _outfit(o.items)]),
            ],
            if (a.usefulDays.isNotEmpty) ...[
              const _Heading('입을 수 있는 날'),
              for (final d in a.usefulDays) _DayRow(d),
            ],
            const SizedBox(height: 36),
            FilledButton.icon(
              onPressed: _busy
                  ? null
                  : idea
                  ? _keep
                  : _bought,
              icon: Icon(idea ? Icons.add : Icons.check),
              label: Text(
                _busy
                    ? '저장 중…'
                    : idea
                    ? '항아리에 넣기'
                    : '샀어요',
              ),
            ),
            const SizedBox(height: 4),
            if (idea)
              TextButton(
                onPressed: () =>
                    _copy(_item.name, done: '검색어를 복사했어요: ${_item.name}'),
                child: const Text('검색어 복사'),
              )
            else
              TextButton(
                onPressed: _busy ? null : _drop,
                child: const Text('안 살래요'),
              ),
          ],
        ),
      ),
    );
  }

  /// 오린 옷은 크게, 오리지 못한 사진은 제 비율 그대로
  Widget get _picture {
    final picture = ItemPicture(_item, radius: 24);
    return isPlainPhoto(_item.image)
        ? Center(
            child: AspectRatio(
              aspectRatio: photoAspect(_item.image),
              child: picture,
            ),
          )
        : picture;
  }

  Widget _outfit(List<Item> items) => SizedBox(
    width: 250,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        OutfitCollage(
          items,
          // 이 옷은 지금 보는 화면이 상세라, 가진 옷만 연다
          onTap: (i) {
            if (!i.owned) return;
            Navigator.of(
              context,
            ).push(motionRoute(context, ItemDetailScreen(card: i)));
          },
        ),
        const SizedBox(height: 8),
        Text(
          items.map((i) => i.name).join(' · '),
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    ),
  );
}

/// 링크의 가게 이름 (예: www.musinsa.com → musinsa.com)
String _shopOf(String link) =>
    (Uri.tryParse(link)?.host ?? '').replaceFirst(RegExp(r'^(www|m)\.'), '');

/// 의견의 그림 — 색만으로 구분하지 않게 글과 같이 쓴다
IconData _verdictIcon(Verdict v) => switch (v) {
  Verdict.buy => Icons.check,
  Verdict.think => Icons.hourglass_empty,
  Verdict.skip => Icons.layers_outlined,
};

/// 내 옷장과 맞춰 본 결론과 까닭 — 이 화면에서 여기만 흰 종이를 깐다
class _Opinion extends StatelessWidget {
  const _Opinion({required this.advice, required this.idea});

  final ShoppingAdvice advice;
  final bool idea;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final a = advice;
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: inkColor,
                child: Icon(
                  idea ? Icons.style_outlined : _verdictIcon(a.verdict),
                  size: 20,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  idea ? '하나 있으면 코디 ${a.outfitCount}벌' : a.verdict.label,
                  style: text.titleLarge,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final r in a.reasons)
            // 제목에 적은 코디 수를 한 번 더 말하지 않는다
            if (!idea || !r.contains('코디 ${a.outfitCount}벌'))
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(r, style: text.bodyLarge),
              ),
          if (idea) Text('사진은 예시일 뿐, 파는 상품이 아니에요.', style: text.bodyMedium),
        ],
      ),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 44, bottom: 12),
    child: Semantics(
      header: true,
      child: Text(title, style: Theme.of(context).textTheme.titleLarge),
    ),
  );
}

/// 옆으로 넘겨 보는 줄
class _Strip extends StatelessWidget {
  const _Strip(this.children);

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => ScrollConfiguration(
    // 데스크톱에서도 마우스로 끌어 넘긴다
    behavior: ScrollConfiguration.of(
      context,
    ).copyWith(dragDevices: PointerDeviceKind.values.toSet()),
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 18,
        children: children,
      ),
    ),
  );
}

/// 종이 위에 놓는 흰 알약 버튼
class _PaperButton extends StatelessWidget {
  const _PaperButton(this.label, {required this.icon, required this.onPressed});

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(
      backgroundColor: Colors.white,
      side: BorderSide.none,
      minimumSize: const Size(48, 48),
      padding: const EdgeInsets.symmetric(horizontal: 16),
    ),
    onPressed: onPressed,
    icon: Icon(icon, size: 18),
    label: Text(label),
  );
}

class _Compared extends StatelessWidget {
  const _Compared(this.item, {required this.label, required this.tilt});

  final Item item;
  final String label;
  final double tilt;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 148,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 170,
          child: Stack(
            children: [
              Positioned.fill(child: Tilted(tilt, child: ItemPicture(item))),
              Align(
                alignment: Alignment(tilt < 0 ? -0.9 : 0.9, 0.9),
                child: StickerTag(label, tilt: -tilt, light: item.owned),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Text(
          item.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleSmall,
        ),
      ],
    ),
  );
}

class _DayRow extends StatelessWidget {
  const _DayRow(this.day);

  final UpcomingDay day;

  @override
  Widget build(BuildContext context) {
    final w = day.weather;
    final text = Theme.of(context).textTheme;
    final temp = '${w.high.round()}° / ${w.low.round()}°';
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          // 예보가 없는 날에는 날씨 그림 대신 달력을 둔다
          Icon(w.isForecast ? w.icon : Icons.event_outlined, size: 26),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(day.title, style: text.titleMedium),
                Text(
                  '${dayLabel(w.date)} · '
                  '${w.isForecast ? temp : '서울 평년 기온 $temp (예보 없음)'}',
                  style: text.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
