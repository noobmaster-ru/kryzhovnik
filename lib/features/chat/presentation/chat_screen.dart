import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/theme/typography.dart';
import '../../../core/widgets/k_icons.dart';
import '../application/chat_notifier.dart';

/// Чат с консультантом (сайт `.fchat`): зелёная шапка со статусом, пузыри, поле + «→».
class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    final t = _input.text;
    if (t.trim().isEmpty) return;
    ref.read(chatProvider.notifier).send(t);
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final st = ref.watch(chatProvider);
    ref.listen(chatProvider.select((s) => s.messages.length), (_, __) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scroll.hasClients) _scroll.jumpTo(0);
      });
    });
    final statusText = switch (st.status) {
      ChatStatus.online => 'на связи',
      ChatStatus.connecting => 'подключение…',
      ChatStatus.offline => 'не в сети',
    };
    return Scaffold(
      backgroundColor: KColors.bg,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Консультант'),
            Text(statusText, style: KText.inter(11.5, color: KColors.muted, height: 1.2)),
          ],
        ),
        actions: [
          if (st.status == ChatStatus.offline)
            IconButton(
              tooltip: 'Переподключиться',
              onPressed: () => ref.read(chatProvider.notifier).reconnect(),
              icon: const KIcon(KIcons.refresh, size: 22, color: KColors.forest),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              reverse: true,
              padding: const EdgeInsets.all(KSpace.page),
              itemCount: st.messages.length,
              itemBuilder: (_, i) {
                final m = st.messages[st.messages.length - 1 - i];
                return _Bubble(message: m);
              },
            ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(12, 10, 12, 10 + MediaQuery.paddingOf(context).bottom),
            decoration: const BoxDecoration(
                color: KColors.paper, border: Border(top: BorderSide(color: KColors.line))),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _send(),
                    minLines: 1,
                    maxLines: 4,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: const InputDecoration(hintText: 'Задайте вопрос…'),
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: KSpace.touch,
                  height: KSpace.touch,
                  child: Material(
                    color: KColors.forest,
                    borderRadius: BorderRadius.circular(KRadii.btn),
                    child: InkWell(
                      onTap: _send,
                      borderRadius: BorderRadius.circular(KRadii.btn),
                      child: const Center(
                          child: KIcon(KIcons.send,
                              size: 20, color: Colors.white, semanticLabel: 'Отправить')),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final user = message.isUser;
    return Align(
      alignment: user ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.85),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
        decoration: BoxDecoration(
          color: user ? KColors.forest.withValues(alpha: message.pending ? 0.7 : 1) : KColors.paper,
          border: user ? null : Border.all(color: KColors.line),
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(13),
            topRight: const Radius.circular(13),
            bottomLeft: Radius.circular(user ? 13 : 4),
            bottomRight: Radius.circular(user ? 4 : 13),
          ),
        ),
        child: Text(message.text,
            style: KText.inter(13.5, height: 1.45, color: user ? Colors.white : KColors.ink)),
      ),
    );
  }
}
