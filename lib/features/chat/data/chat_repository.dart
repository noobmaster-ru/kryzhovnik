import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';

class ChatRepository {
  ChatRepository(this._api);
  final ApiClient _api;

  Future<String> sessionKey() async {
    final j = await _api.get(Endpoints.chatSession);
    return '${j['session_key'] ?? ''}';
  }
}

final chatRepositoryProvider =
    Provider<ChatRepository>((ref) => ChatRepository(ref.watch(apiClientProvider)));
