import 'package:flutter/material.dart';

import '../../app/theme/tokens.dart';
import '../../app/theme/typography.dart';
import 'k_icons.dart';

/// Поисковая строка сайта `.search`: белое поле, radius 12, зелёная кнопка «Найти».
class KSearchBar extends StatelessWidget {
  const KSearchBar({
    super.key,
    this.controller,
    this.onSubmitted,
    this.onTap,
    this.autofocus = false,
    this.readOnly = false,
    this.hint = 'Поиск по каталогу',
    this.onClear,
    this.showButton = true,
    this.focusNode,
  });

  final TextEditingController? controller;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final bool autofocus;
  final bool readOnly;
  final String hint;
  final VoidCallback? onClear;
  final bool showButton;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 50,
      padding: const EdgeInsets.only(left: 14, right: 6),
      decoration: BoxDecoration(
        color: KColors.paper,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: KColors.line2, width: 1.5),
      ),
      child: Row(
        children: [
          const KIcon(KIcons.search, size: 20, color: KColors.muted),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              autofocus: autofocus,
              readOnly: readOnly,
              onTap: onTap,
              onSubmitted: onSubmitted,
              textInputAction: TextInputAction.search,
              style: KText.inter(14.5, height: 1.2),
              decoration: InputDecoration(
                hintText: hint,
                hintStyle: KText.inter(14.5, color: KColors.placeholder, height: 1.2),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                filled: false,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),
          if (onClear != null && controller != null)
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller!,
              builder: (_, v, __) => v.text.isEmpty
                  ? const SizedBox.shrink()
                  : IconButton(
                      onPressed: onClear,
                      tooltip: 'Очистить',
                      icon: const KIcon(KIcons.close, size: 16, color: KColors.muted),
                      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                    ),
            ),
          if (showButton)
            SizedBox(
              height: 38,
              child: FilledButton(
                onPressed: () => onSubmitted?.call(controller?.text ?? ''),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  minimumSize: const Size(0, 38),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9)),
                  textStyle: KText.inter(14, weight: FontWeight.w600, height: 1.2),
                ),
                child: const Text('Найти'),
              ),
            ),
        ],
      ),
    );
  }
}
