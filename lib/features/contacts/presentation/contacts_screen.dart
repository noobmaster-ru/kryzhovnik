import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/theme/typography.dart';
import '../../../core/widgets/k_button.dart';
import '../../../core/widgets/k_icons.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});

  static const _email = 'info@fermer-mrkt.ru';

  Future<void> _open(String url) async {
    final u = Uri.parse(url);
    if (!await launchUrl(u, mode: LaunchMode.externalApplication)) {
      await launchUrl(u);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KColors.bg,
      appBar: AppBar(title: const Text('Контакты')),
      body: ListView(
        padding: const EdgeInsets.all(KSpace.page),
        children: [
          _card(
            title: 'Написать нам',
            children: [
              Text('Чат-бот работает 24/7, живой оператор — с 9:00 до 20:00.',
                  style: KText.bodyText),
              const SizedBox(height: 14),
              KButton(
                label: 'Открыть чат',
                icon: const KIcon(KIcons.chat, size: 18, color: Colors.white),
                expanded: true,
                onPressed: () => context.push('/chat'),
              ),
              const SizedBox(height: 10),
              _row(KIcons.mail, _email, onTap: () => _open('mailto:$_email')),
            ],
          ),
          const SizedBox(height: 12),
          _card(
            title: 'Адрес и доставка',
            children: [
              _row(KIcons.pin, 'Москва · доставка СДЭК по всей России'),
              const SizedBox(height: 6),
              _row(KIcons.truck,
                  'СДЭК: пункт выдачи от 250 ₽ (2–5 дней), курьер от 390 ₽ (2–6 дней)'),
              const SizedBox(height: 6),
              _row(KIcons.card, 'Оплата: картой онлайн, СБП, при получении'),
            ],
          ),
          const SizedBox(height: 12),
          _card(
            title: 'Соцсети',
            children: [
              _row(KIcons.telegram, 'Telegram', onTap: () => _open('https://t.me/')),
            ],
          ),
          const SizedBox(height: 12),
          _card(
            title: 'Документы',
            children: [
              _row(KIcons.doc, 'Политика конфиденциальности',
                  onTap: () => context.push('/privacy')),
              const SizedBox(height: 6),
              _row(KIcons.doc, 'Публичная оферта', onTap: () => context.push('/offer')),
            ],
          ),
          const SizedBox(height: 20),
          Center(
              child: Text('© 2026 «Крыжовник» — товары для сада и огорода',
                  style: KText.inter(11.5, color: KColors.muted))),
        ],
      ),
    );
  }

  Widget _card({required String title, required List<Widget> children}) => Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: KColors.paper,
          borderRadius: BorderRadius.circular(KRadii.rl),
          border: Border.all(color: KColors.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [Text(title, style: KText.h3), const SizedBox(height: 12), ...children],
        ),
      );

  Widget _row(String icon, String text, {VoidCallback? onTap}) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              KIcon(icon, size: 20, color: KColors.forest),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  text,
                  style: KText.inter(14,
                      weight: onTap != null ? FontWeight.w600 : FontWeight.w400,
                      color: onTap != null ? KColors.forest : KColors.ink,
                      height: 1.4),
                ),
              ),
              if (onTap != null) const KIcon(KIcons.chevronRight, size: 16, color: KColors.muted),
            ],
          ),
        ),
      );
}
