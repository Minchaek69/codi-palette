// 화면 2 — 상세: 목록과 같은 PlaceViewModel을 본다(즐겨찾기 공유) + Hero 전환
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/place.dart';
import '../viewmodels/place_view_model.dart';
import '../widgets/ai_suggestion_card.dart';
import '../widgets/motion.dart';
import 'place_form_screen.dart';

/// StatefulWidget: 수정 후 돌아오면 이 화면 안의 _place를 setState로 바꾼다.
/// (앱 전체가 같이 봐야 하는 즐겨찾기는 Provider, 이 화면만 쓰는 값은 setState)
class PlaceDetailScreen extends StatefulWidget {
  const PlaceDetailScreen({super.key, required this.place});

  final Place place;

  @override
  State<PlaceDetailScreen> createState() => _PlaceDetailScreenState();
}

class _PlaceDetailScreenState extends State<PlaceDetailScreen> {
  late Place _place = widget.place;

  Future<void> _edit() async {
    // await: 폼 화면이 닫히며 돌려준 값(저장된 Place)을 기다린다
    final saved = await Navigator.of(
      context,
    ).push<Place>(motionRoute(context, PlaceFormScreen(initial: _place)));
    if (saved != null && mounted) setState(() => _place = saved);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<PlaceViewModel>();
    final fav = vm.isFavorite(_place.id);
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_place.title),
        actions: [
          IconButton(
            tooltip: '수정',
            icon: const Icon(Icons.edit),
            onPressed: _edit,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Center(
            // 왜 움직이나: 목록에서 누른 그 항목이 이 화면이 됐다는 맥락을 잇는다.
            // (Reduce Motion이면 motionRoute의 전환 시간이 0이라 날아가지 않고 바로 바뀐다)
            child: Hero(
              tag: 'place-icon-${_place.id}',
              child: CircleAvatar(
                radius: 48,
                child: Icon(categoryIcon(_place.category), size: 48),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _place.title,
            style: text.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            '${_place.category} · ${'★' * _place.rating}${'☆' * (5 - _place.rating)}',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(_place.memo.isEmpty ? '(메모 없음)' : _place.memo),
          const SizedBox(height: 24),
          FilledButton.tonalIcon(
            // 여기서 누르면 목록의 하트와 상단 숫자도 같이 바뀐다
            onPressed: () => vm.toggleFavorite(_place.id),
            icon: Icon(fav ? Icons.favorite : Icons.favorite_border),
            label: Text(fav ? '즐겨찾기 해제' : '즐겨찾기에 추가'),
          ),
          const SizedBox(height: 24),
          AiSuggestionCard(place: _place),
        ],
      ),
    );
  }
}
