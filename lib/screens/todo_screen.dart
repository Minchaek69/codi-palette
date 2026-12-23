// 화면 4 · 5 자리표시 — 라우트만 있다. 내 앱의 화면으로 바꾼다.
import 'package:flutter/material.dart';

/// StatelessWidget: 받은 값(number, hint)만 그리고, 스스로 바뀌는 상태가 없다.
class TodoScreen extends StatelessWidget {
  const TodoScreen({super.key, required this.number, required this.hint});

  final int number;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('TODO 화면 $number')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.construction, size: 48),
              const SizedBox(height: 12),
              Text(
                'TODO 화면 $number',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(hint, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              const Text(
                'lib/screens/todo_screen.dart를 복사해 새 화면을 만들고,\n'
                'lib/main.dart의 routes에서 바꿔 끼우세요.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
