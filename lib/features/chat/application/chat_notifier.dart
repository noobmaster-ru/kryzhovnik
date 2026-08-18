import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../core/api/endpoints.dart';
import '../data/chat_repository.dart';

enum ChatStatus { connecting, online, offline }

@immutable
class ChatMessage {
  const ChatMessage({required this.sender, required this.text, this.pending = false});
  final String sender; // 'user' | 'bot' | 'operator' …
  final String text;
  final bool pending;
  bool get isUser => sender == 'user';

  factory ChatMessage.fromJson(Map<String, dynamic> j) =>
      ChatMessage(sender: '${j['sender'] ?? 'bot'}', text: '${j['message'] ?? j['text'] ?? ''}');
}

@immutable
class ChatState {
  const ChatState({required this.messages, required this.status});
  final List<ChatMessage> messages;
  final ChatStatus status;

  ChatState copyWith({List<ChatMessage>? messages, ChatStatus? status}) =>
      ChatState(messages: messages ?? this.messages, status: status ?? this.status);
}

/// Чат-консультант: `/fapi/chat/session/` → WebSocket `/ws/chat/<key>/`, реконнект до 5 раз (как на сайте).
class ChatNotifier extends AutoDisposeNotifier<ChatState> {
  WebSocketChannel? _ch;
  StreamSubscription<dynamic>? _sub;
  String _key = '';
  int _attempts = 0;
  Timer? _retry;
  bool _disposed = false;

  static const _greeting = ChatMessage(
    sender: 'bot',
    text:
        'Здравствуйте! Я консультант «Крыжовник». Подберу товары, подскажу по доставке. Напишите «оператор», если нужен живой человек.',
  );

  @override
  ChatState build() {
    ref.onDispose(() {
      _disposed = true;
      _retry?.cancel();
      _sub?.cancel();
      _ch?.sink.close();
    });
    Future.microtask(_start);
    return const ChatState(messages: [_greeting], status: ChatStatus.connecting);
  }

  Future<void> _start() async {
    try {
      _key = await ref.read(chatRepositoryProvider).sessionKey();
      if (_key.isEmpty) throw StateError('no session');
      _connect();
    } catch (_) {
      if (!_disposed) state = state.copyWith(status: ChatStatus.offline);
    }
  }

  void _connect() {
    if (_disposed) return;
    _sub?.cancel();
    _ch?.sink.close();
    state = state.copyWith(status: ChatStatus.connecting);
    try {
      final ch = WebSocketChannel.connect(Uri.parse(Endpoints.chatWs(_key)));
      _ch = ch;
      _sub = ch.stream.listen(
        (raw) {
          if (state.status != ChatStatus.online) {
            _attempts = 0;
            state = state.copyWith(status: ChatStatus.online);
          }
          _onMessage(raw);
        },
        onError: (_) => _onClosed(),
        onDone: _onClosed,
        cancelOnError: true,
      );
      // Соединение считаем открытым, когда пришёл initial_state; на всякий случай — по ready.
      ch.ready.then((_) {
        if (!_disposed && state.status == ChatStatus.connecting) {
          _attempts = 0;
          state = state.copyWith(status: ChatStatus.online);
        }
      }).catchError((_) => _onClosed());
    } catch (_) {
      _onClosed();
    }
  }

  void _onMessage(dynamic raw) {
    try {
      final j = jsonDecode(raw as String) as Map<String, dynamic>;
      final type = j['type'];
      final data = j['data'];
      if (type == 'chat.initial_state' && data is Map) {
        final msgs = (data['messages'] as List? ?? const [])
            .map((e) => ChatMessage.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
        state = state.copyWith(messages: [...state.messages.where((m) => !m.pending), ...msgs]);
      } else if (type == 'chat.new_message' && data is Map) {
        final m = ChatMessage.fromJson(Map<String, dynamic>.from(data));
        // Убираем локальный pending-дубликат своего сообщения.
        final list = [...state.messages];
        if (m.isUser) {
          final i = list.lastIndexWhere((e) => e.pending && e.text == m.text);
          if (i >= 0) list.removeAt(i);
        }
        state = state.copyWith(messages: [...list, m]);
      }
    } catch (_) {}
  }

  void _onClosed() {
    if (_disposed) return;
    state = state.copyWith(status: ChatStatus.offline);
    if (_attempts < 5) {
      _attempts++;
      _retry?.cancel();
      _retry = Timer(Duration(milliseconds: 1500 * _attempts), _connect);
    }
  }

  void reconnect() {
    _attempts = 0;
    if (_key.isEmpty) {
      _start();
    } else {
      _connect();
    }
  }

  void send(String text) {
    final t = text.trim();
    if (t.isEmpty) return;
    final ch = _ch;
    if (ch != null && state.status == ChatStatus.online) {
      state = state.copyWith(
          messages: [...state.messages, ChatMessage(sender: 'user', text: t, pending: true)]);
      ch.sink.add(jsonEncode({'type': 'chat.send_message', 'message': t}));
    } else {
      state = state.copyWith(
        messages: [
          ...state.messages,
          ChatMessage(sender: 'user', text: t),
          const ChatMessage(
              sender: 'bot',
              text: 'Соединение восстанавливается, отправьте ещё раз через секунду…'),
        ],
      );
      reconnect();
    }
  }
}

final chatProvider = NotifierProvider.autoDispose<ChatNotifier, ChatState>(ChatNotifier.new);
