// 4상태 중 로딩 · 오류 · 빈 화면 조각 (중간고사 예제와 같은 이름)
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/catalog_items.dart';
import '../models/item.dart';
import '../viewmodels/item_view_model.dart';
import 'app_style.dart';
import 'collage.dart';
import 'paper_bits.dart';

/// 로딩 상태 (닐슨 #1 시스템 상태의 가시성)
class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.label = '불러오는 중…'});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox.square(
            dimension: 28,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          const SizedBox(height: 14),
          Text(label, style: Theme.of(context).textTheme.titleSmall),
        ],
      ),
    );
  }
}

/// 오류 상태: 무엇이 잘못됐는지 + 다시 시도 (닐슨 #9)
/// StatefulWidget: '자세히 보기'를 펼쳤는지는 이 조각만 쓴다.
class ErrorView extends StatefulWidget {
  const ErrorView({super.key, this.message = '', required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  State<ErrorView> createState() => _ErrorViewState();
}

class _ErrorViewState extends State<ErrorView> {
  bool _open = false;

  // 채도를 뺀다 — 옷은 그대로 있지만 지금은 못 보여 준다는 뜻
  static const _gray = ColorFilter.matrix([
    ...[0.21, 0.72, 0.07, 0, 30],
    ...[0.21, 0.72, 0.07, 0, 30],
    ...[0.21, 0.72, 0.07, 0, 30],
    ...[0, 0, 0, 0.55, 0],
  ]);

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final small = text.bodySmall;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ExcludeSemantics(
                child: SizedBox(
                  width: 230,
                  height: 134,
                  child: ColorFiltered(
                    colorFilter: _gray,
                    child: StickerPile([
                      for (final c in const ['상의', '아우터', '하의'])
                        ?catalogItems.where((i) => i.category == c).firstOrNull,
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                '지금은 못 불러왔어요',
                textAlign: TextAlign.center,
                style: text.headlineMedium?.copyWith(fontSize: 26),
              ),
              const SizedBox(height: 6),
              Text(
                '연결을 확인하고 다시 시도해 주세요.',
                textAlign: TextAlign.center,
                style: text.bodyMedium,
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: widget.onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('다시 시도'),
              ),
              const SizedBox(height: 4),
              TextButton(
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.onSurface,
                  minimumSize: const Size(48, 48),
                ),
                onPressed: () => setState(() => _open = !_open),
                child: Text(_open ? '접기' : '자세히 보기'),
              ),
              if (_open) ...[
                if (widget.message.isNotEmpty)
                  Text(
                    widget.message,
                    textAlign: TextAlign.center,
                    style: small,
                  ),
                const SizedBox(height: 4),
                Text(
                  'json-server가 켜져 있는지 확인하세요: cd server && npm run mock',
                  textAlign: TextAlign.center,
                  style: small,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// 옷장을 읽는 화면(하트한 옷 · 색 매칭 · 종류 통계)의 로딩 · 오류. 다 읽으면 [builder]를 그린다
class ItemsLoader extends StatelessWidget {
  const ItemsLoader({super.key, required this.builder});

  final Widget Function(List<Item> items) builder;

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ItemViewModel>();
    return FutureBuilder<List<Item>>(
      future: vm.itemsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LoadingView();
        }
        if (snapshot.hasError) {
          return ErrorView(message: '${snapshot.error}', onRetry: vm.load);
        }
        return builder(snapshot.data ?? const []);
      },
    );
  }
}

/// 빈 상태: 비었다는 사실 + 바로 할 수 있는 다음 행동. 스티커 세 장이 완성된 모습을 미리 보여 준다
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.title,
    required this.message,
    required this.hint,
    required this.button,
    required this.onPressed,
    this.icon,
    this.stickers = const [],
  });

  final String title;
  final String message;
  final String hint;
  final String button;
  final IconData? icon;
  final VoidCallback onPressed;

  /// 붙여 둘 내 옷. 없으면 도감의 옷을 '예시'라고 적어 붙인다
  final List<Item> stickers;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final mine = stickers.isNotEmpty;
    final shown = mine
        ? stickers.take(3).toList()
        : [
            for (final c in const ['상의', '아우터', '하의'])
              ?catalogItems.where((i) => i.category == c).firstOrNull,
          ];
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        sideOf(context) + 4,
        0,
        sideOf(context),
        bottomOf(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BigTitle(title),
          const SizedBox(height: 20),
          ExcludeSemantics(
            child: Center(
              child: ConstrainedBox(
                // 낮은 화면에서도 아래 버튼까지 첫 화면에 들어오게
                constraints: BoxConstraints(
                  maxWidth: math.min(
                    420,
                    MediaQuery.sizeOf(context).height * 0.42,
                  ),
                ),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    StickerPile(shown),
                    if (!mine)
                      const Positioned(
                        right: 0,
                        bottom: 0,
                        child: StickerTag('예시 사진이에요', tilt: 4, light: true),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 26),
          NameText(message, style: text.titleLarge),
          const SizedBox(height: 4),
          NameText(hint, maxLines: 5),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(minimumSize: const Size(64, 56)),
              onPressed: onPressed,
              icon: icon == null ? null : Icon(icon),
              label: Text(button),
            ),
          ),
        ],
      ),
    );
  }
}

/// 설정을 서버에 저장하지 못했으면 알려 준다 (화면에는 이미 적용됐다)
Future<void> warnIfNotSaved(BuildContext context, Future<bool> saving) async {
  final messenger = ScaffoldMessenger.of(context);
  if (await saving) return;
  messenger.showSnackBar(
    const SnackBar(content: Text('서버에 저장하지 못했어요. 이번에만 적용돼요.')),
  );
}
