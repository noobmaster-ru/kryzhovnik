import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme/tokens.dart';
import '../../app/theme/typography.dart';
import '../connectivity/connectivity_provider.dart';
import 'k_icons.dart';

/// Полоска «Нет соединения — показаны сохранённые данные» над контентом.
class OfflineBanner extends ConsumerWidget {
  const OfflineBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final online = ref.watch(isOnlineProvider).valueOrNull ?? true;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 250),
      child: online
          ? const SizedBox.shrink()
          : Container(
              key: const ValueKey('offline'),
              width: double.infinity,
              color: KColors.clay,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                children: [
                  const KIcon(KIcons.wifiOff, size: 16, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Нет соединения — показаны сохранённые данные',
                      style: KText.inter(12.5,
                          weight: FontWeight.w600, color: Colors.white, height: 1.2),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
