import '../../../core/storage/secure_store.dart';
import '../domain/auth_models.dart';

/// Where the session lives: Android Keystore / iOS Keychain in the app,
/// memory in tests. Tokens never go to the Drift database or logs.
abstract interface class TokenStore {
  Future<AuthSession?> read();
  Future<void> write(AuthSession session);
  Future<void> clear();
}

class SecureTokenStore implements TokenStore {
  SecureTokenStore(this._store);

  final SecureStore _store;

  static const _access = 'auth.access_token';
  static const _refresh = SecureStore.refreshTokenKey;
  static const _phone = 'auth.phone';

  @override
  Future<AuthSession?> read() async {
    final refresh = await _store.read(_refresh);
    final phone = await _store.read(_phone);
    if (refresh == null) return null;
    return AuthSession(
      accessToken: await _store.read(_access) ?? '',
      refreshToken: refresh,
      phone: (phone == null || phone.isEmpty) ? null : phone,
    );
  }

  @override
  Future<void> write(AuthSession s) async {
    await _store.write(_access, s.accessToken);
    await _store.write(_refresh, s.refreshToken);
    final phone = s.phone;
    if (phone == null) {
      await _store.delete(_phone);
    } else {
      await _store.write(_phone, phone);
    }
  }

  @override
  Future<void> clear() async {
    await _store.delete(_access);
    await _store.delete(_refresh);
    await _store.delete(_phone);
  }
}

class MemoryTokenStore implements TokenStore {
  MemoryTokenStore([this.session]);

  AuthSession? session;

  @override
  Future<AuthSession?> read() async => session;

  @override
  Future<void> write(AuthSession s) async => session = s;

  @override
  Future<void> clear() async => session = null;
}
