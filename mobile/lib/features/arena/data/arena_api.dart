import '../../account/data/account_api.dart';
import '../../account/domain/auth_models.dart';
import '../domain/duel.dart';

/// REST client for `/arena/*`.
class ArenaApi {
  ArenaApi(this._api);

  final AccountApi _api;

  Future<Json> _call(String method, String path, [Json? data]) async {
    final body = await _callOrEmpty(method, path, data);
    return body ?? (throw const DuelException(DuelFailure.server));
  }

  Future<Json?> _callOrEmpty(String method, String path, [Json? data]) async {
    final r = await _guard(
      () => _api.authed(method, 'arena/$path', data: data),
    );
    final body = r.data;
    if (r.statusCode == 204) return null;
    if (r.statusCode == 200 && body is Json) return body;
    final code = body is Map ? body['code'] : null;
    throw DuelException(switch ((r.statusCode, code)) {
      (404, _) => DuelFailure.gone,
      (403, _) => DuelFailure.signedOut,
      (409, 'too_many_open_duels') => DuelFailure.tooManyOpen,
      (409, 'content_not_supported') => DuelFailure.contentNotSupported,
      (429, _) => DuelFailure.rateLimited,
      _ => DuelFailure.server,
    });
  }

  static Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on AuthException catch (e) {
      throw DuelException(switch (e.failure) {
        AuthFailure.network => DuelFailure.network,
        AuthFailure.signedOut => DuelFailure.signedOut,
        AuthFailure.rateLimited => DuelFailure.rateLimited,
        _ => DuelFailure.server,
      });
    }
  }

  Future<Lobby> lobby() async => Lobby.fromJson(await _call('GET', 'me'));

  Future<Lobby> changeNickname() async =>
      Lobby.fromJson(await _call('POST', 'me/nickname'));

  Future<Leaderboard> leaderboard() async =>
      Leaderboard.fromJson(await _call('GET', 'leaderboard'));

  Future<List<DuelSummary>> history() async => [
    for (final d in (await _call('GET', 'duels'))['duels']! as List)
      DuelSummary.fromJson(d as Json),
  ];

  /// Starts a search, or returns the duel already in progress.
  Future<DuelState> search({
    required String channel,
    required int packVersion,
  }) async => DuelState.fromJson(
    await _call('POST', 'duels', {
      'channel': channel,
      'pack_version': packVersion,
    }),
  );

  Future<DuelState> poll(String id) async =>
      DuelState.fromJson(await _call('GET', 'duels/$id'));

  Future<DuelState> startAlone(String id) async =>
      DuelState.fromJson(await _call('POST', 'duels/$id/start'));

  /// Safe to repeat: the server ignores a second copy of the same answer.
  Future<DuelState> answer(String id, int position, String optionId) async =>
      DuelState.fromJson(
        await _call('POST', 'duels/$id/answers', {
          'position': position,
          'option_id': optionId,
        }),
      );

  /// Null when it was only a search and is now cancelled.
  Future<DuelState?> resign(String id) async {
    final body = await _callOrEmpty('POST', 'duels/$id/resign');
    return body == null ? null : DuelState.fromJson(body);
  }
}
