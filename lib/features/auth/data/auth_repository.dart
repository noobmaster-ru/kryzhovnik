import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/api/endpoints.dart';

@immutable
class Me {
  const Me({required this.authenticated, this.fio = '', this.email = '', this.phone = ''});
  final bool authenticated;
  final String fio;
  final String email;
  final String phone;

  static const guest = Me(authenticated: false);

  String get initials {
    final parts = fio.trim().split(RegExp(r'\s+')).where((s) => s.isNotEmpty).toList();
    if (parts.isEmpty) return email.isNotEmpty ? email[0].toUpperCase() : '?';
    return parts.take(2).map((p) => p[0].toUpperCase()).join();
  }

  factory Me.fromJson(Map<String, dynamic> j) => Me(
        authenticated: j['authenticated'] == true,
        fio: '${j['fio'] ?? j['name'] ?? ''}',
        email: '${j['email'] ?? ''}',
        phone: '${j['phone'] ?? ''}',
      );
}

class AuthRepository {
  AuthRepository(this._api);
  final ApiClient _api;

  Future<Me> me() async => Me.fromJson(await _api.get(Endpoints.me));

  Future<void> login({required String email, required String password}) =>
      _api.post(Endpoints.login, {'email': email, 'password': password});

  Future<void> register({required String fio, required String email, required String password}) =>
      _api.post(Endpoints.register, {
        'fio': fio,
        'email': email,
        'password': password,
        'personal_data_consent': true,
      });

  Future<bool> registrationConfirmed(String email) async {
    final j = await _api.get(Endpoints.registrationStatus, query: {'email': email});
    return j['confirmed'] == true;
  }

  Future<void> logout() => _api.post(Endpoints.logout);
}

final authRepositoryProvider =
    Provider<AuthRepository>((ref) => AuthRepository(ref.watch(apiClientProvider)));
