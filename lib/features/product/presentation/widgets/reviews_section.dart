import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/theme/typography.dart';
import '../../../../core/api/api_exception.dart';
import '../../../../core/widgets/k_button.dart';
import '../../../../core/widgets/k_icons.dart';
import '../../application/product_providers.dart';
import '../../data/product_models.dart';
import '../../data/product_repository.dart';

/// Отзывы: список + форма (только для авторизованных, как на сайте).
class ReviewsSection extends ConsumerWidget {
  const ReviewsSection({super.key, required this.productId});
  final int productId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(reviewsProvider(productId));
    return data.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (r) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Отзывы', style: KText.h3),
              const SizedBox(width: 10),
              if (r.count > 0) ...[
                Stars(value: r.avg, size: 15),
                const SizedBox(width: 6),
                Text('${r.avg.toStringAsFixed(1)} · ${r.count}', style: KText.small),
              ],
            ],
          ),
          const SizedBox(height: 12),
          if (r.reviews.isEmpty) Text('Пока нет отзывов. Будьте первым!', style: KText.muted),
          for (final rv in r.reviews)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: KColors.paper,
                borderRadius: BorderRadius.circular(KRadii.r),
                border: Border.all(color: KColors.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                          child: Text(rv.name, style: KText.inter(13.5, weight: FontWeight.w700))),
                      Stars(value: rv.rating.toDouble(), size: 14),
                    ],
                  ),
                  if (rv.date != null)
                    Text(rv.date!, style: KText.inter(11.5, color: KColors.muted)),
                  if (rv.text.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(rv.text, style: KText.inter(13.5, height: 1.45)),
                  ],
                ],
              ),
            ),
          const SizedBox(height: 6),
          if (r.authenticated)
            _ReviewForm(productId: productId, mine: r.mine)
          else
            Row(
              children: [
                Expanded(
                    child: Text('Оставлять отзывы могут только авторизованные пользователи.',
                        style: KText.small)),
                const SizedBox(width: 10),
                KButton(
                    label: 'Войти',
                    kind: KButtonKind.ghost,
                    height: 40,
                    onPressed: () => context.push('/login')),
              ],
            ),
        ],
      ),
    );
  }
}

class Stars extends StatelessWidget {
  const Stars({super.key, required this.value, this.size = 14, this.onChanged});
  final double value;
  final double size;
  final ValueChanged<int>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          GestureDetector(
            onTap: onChanged == null ? null : () => onChanged!(i),
            child: Padding(
              padding: EdgeInsets.all(onChanged == null ? 0 : 6),
              child: KIcon(KIcons.star,
                  size: size, color: i <= value.round() ? KColors.amber : KColors.line2),
            ),
          ),
      ],
    );
  }
}

class _ReviewForm extends ConsumerStatefulWidget {
  const _ReviewForm({required this.productId, this.mine});
  final int productId;
  final Review? mine;

  @override
  ConsumerState<_ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends ConsumerState<_ReviewForm> {
  late int _rating = widget.mine?.rating ?? 0;
  late final _text = TextEditingController(text: widget.mine?.text ?? '');
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_rating < 1) {
      setState(() => _error = 'Поставьте оценку от 1 до 5 звёзд.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(productRepositoryProvider)
          .postReview(widget.productId, rating: _rating, text: _text.text.trim());
      ref.invalidate(reviewsProvider(widget.productId));
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Спасибо за отзыв!')));
      }
    } on ApiException catch (e) {
      setState(() => _error =
          e.kind == ApiErrorKind.auth ? 'Нужно войти в аккаунт' : 'Не удалось отправить отзыв.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KColors.paper,
        borderRadius: BorderRadius.circular(KRadii.r),
        border: Border.all(color: KColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.mine == null ? 'Ваш отзыв' : 'Изменить отзыв',
              style: KText.inter(14, weight: FontWeight.w700)),
          const SizedBox(height: 4),
          Stars(value: _rating.toDouble(), size: 24, onChanged: (v) => setState(() => _rating = v)),
          const SizedBox(height: 8),
          TextField(
            controller: _text,
            minLines: 2,
            maxLines: 5,
            decoration: const InputDecoration(hintText: 'Поделитесь впечатлением…'),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: KText.inter(12.5, color: KColors.error)),
          ],
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: KButton(label: 'Отправить', height: 44, loading: _busy, onPressed: _submit),
          ),
        ],
      ),
    );
  }
}
