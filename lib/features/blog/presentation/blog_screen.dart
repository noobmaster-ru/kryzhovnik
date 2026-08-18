import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/theme/typography.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/k_icons.dart';

/// «Советы агронома»: на сайте пока заглушка «Статьи скоро появятся» + консультант.
class BlogScreen extends StatelessWidget {
  const BlogScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KColors.bg,
      appBar: AppBar(title: const Text('Советы агронома')),
      body: ListView(
        padding: const EdgeInsets.all(KSpace.page),
        children: [
          Text(
            'Статьи, рекомендации по уходу и умный помощник, который подберёт сорт за вас',
            style: KText.inter(14.5, color: KColors.muted, height: 1.45),
          ),
          const SizedBox(height: 24),
          EmptyView(
            title: 'Статьи скоро появятся',
            subtitle: 'А пока консультант ответит на вопросы о посадке, уходе и подборе сортов',
            icon: KIcons.leaf,
            actionLabel: 'Спросить консультанта',
            onAction: () => context.push('/chat'),
          ),
        ],
      ),
    );
  }
}
