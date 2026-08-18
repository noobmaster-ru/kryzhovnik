import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/tokens.dart';
import '../../app/theme/typography.dart';
import '../api/api_exception.dart';
import 'k_button.dart';
import 'k_icons.dart';

/// Обёртка над AsyncValue: loading / error (с «Повторить») / data.
/// Если есть предыдущие данные (offline-кэш, refresh) — показываем их.
class AsyncView<T> extends StatelessWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.data,
    required this.onRetry,
    this.loading,
    this.errorTitle,
    this.keepPreviousData = true,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback onRetry;
  final Widget? loading;
  final String? errorTitle;
  final bool keepPreviousData;

  @override
  Widget build(BuildContext context) {
    if (keepPreviousData && value.hasValue && !value.hasError) {
      return data(value.requireValue);
    }
    return value.when(
      skipLoadingOnRefresh: keepPreviousData,
      skipLoadingOnReload: keepPreviousData,
      data: data,
      loading: () =>
          loading ??
          const Center(
              child: Padding(padding: EdgeInsets.all(40), child: CircularProgressIndicator())),
      error: (e, _) {
        if (keepPreviousData && value.hasValue) return data(value.requireValue);
        return ErrorView(error: e, onRetry: onRetry, title: errorTitle);
      },
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry, this.title});

  final Object error;
  final VoidCallback onRetry;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final api = error is ApiException ? error as ApiException : null;
    final offline = api?.isOffline ?? false;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: const BoxDecoration(color: KColors.skeleton, shape: BoxShape.circle),
              child: Center(
                child: KIcon(offline ? KIcons.wifiOff : KIcons.refresh,
                    size: 30, color: KColors.forest),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title ?? (offline ? 'Нет соединения' : 'Не удалось загрузить'),
              style: KText.serif(18, weight: FontWeight.w600),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              api?.userMessage ?? 'Проверьте подключение и попробуйте ещё раз',
              style: KText.muted,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            KButton(label: 'Повторить', onPressed: onRetry, kind: KButtonKind.ghost),
          ],
        ),
      ),
    );
  }
}

/// Пустое состояние (сайт `.empty`).
class EmptyView extends StatelessWidget {
  const EmptyView({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.icon = KIcons.cart,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final String icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 48),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: const BoxDecoration(color: KColors.skeleton, shape: BoxShape.circle),
              child: Center(child: KIcon(icon, size: 34, color: KColors.forest)),
            ),
            const SizedBox(height: 16),
            Text(title,
                style: KText.serif(18, weight: FontWeight.w600), textAlign: TextAlign.center),
            if (subtitle != null) ...[
              const SizedBox(height: 6),
              Text(subtitle!, style: KText.muted, textAlign: TextAlign.center),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              KButton(label: actionLabel!, onPressed: onAction),
            ],
          ],
        ),
      ),
    );
  }
}
