import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/tokens.dart';
import '../../../../app/theme/typography.dart';
import '../../../../core/widgets/k_icons.dart';
import '../../../auth/application/auth_providers.dart';

/// Шапка сайта (мобильная версия): светлый фон, логотип + «Крыжовник», «Войти» справа,
/// строка поиска и две кнопки — зелёная «☰ Каталог» и clay «Распродажа».
class SiteHeader extends ConsumerWidget {
  const SiteHeader({super.key, this.child, this.showNavButtons = true});

  /// Слот под логотипом (обычно поиск).
  final Widget? child;
  final bool showNavButtons;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final top = MediaQuery.paddingOf(context).top;
    final authed = ref.watch(isAuthenticatedProvider);
    return Container(
      padding: EdgeInsets.fromLTRB(KSpace.page, top + 8, KSpace.page, 12),
      decoration: const BoxDecoration(
        color: KColors.paper,
        border: Border(bottom: BorderSide(color: KColors.line)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              InkWell(
                onTap: () => context.go('/'),
                borderRadius: BorderRadius.circular(10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 40,
                      height: 40,
                      child: Image(
                        image: AssetImage('assets/images/logo_small.png'),
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('Крыжовник', style: KText.serif(20, weight: FontWeight.w700)),
                  ],
                ),
              ),
              const Spacer(),
              _HeaderAction(
                icon: KIcons.user,
                label: authed ? 'Профиль' : 'Войти',
                onTap: () => context.go('/account'),
              ),
            ],
          ),
          if (child != null) ...[const SizedBox(height: 10), child!],
          if (showNavButtons) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _NavButton(
                    label: 'Каталог',
                    color: KColors.forest,
                    icon: KIcons.menu,
                    onTap: () => context.go('/catalog'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _NavButton(
                    label: 'Распродажа',
                    color: KColors.clay,
                    onTap: () => context.go('/catalog?sale=1'),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Иконка с подписью как `.act` на сайте (60×58).
class _HeaderAction extends StatelessWidget {
  const _HeaderAction({required this.icon, required this.label, required this.onTap});
  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: SizedBox(
          width: 58,
          height: 50,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              KIcon(icon, size: 23, color: KColors.forest),
              const SizedBox(height: 3),
              Text(label, style: KText.inter(11, height: 1.1)),
            ],
          ),
        ),
      ),
    );
  }
}

/// `.cat-btn` / `.sale-btn` сайта: 47.5px, radius 11.4, bold 13.8.
class _NavButton extends StatelessWidget {
  const _NavButton({required this.label, required this.color, required this.onTap, this.icon});
  final String label;
  final Color color;
  final VoidCallback onTap;
  final String? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(11.4),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                KIcon(icon!, size: 18, color: Colors.white),
                const SizedBox(width: 10),
              ],
              Text(label,
                  style:
                      KText.inter(13.8, weight: FontWeight.w600, color: Colors.white, height: 1.2)),
            ],
          ),
        ),
      ),
    );
  }
}
