import 'dart:convert';

import 'package:dio/dio.dart';

import '../../account/data/account_api.dart';
import '../../account/domain/auth_models.dart';
import '../domain/ai_models.dart';
import 'ai_cache.dart';

/// Client for `/ai/*`. Every AI call goes through the PravaGO backend; the
/// app knows no AI provider and holds no provider key (FR-AI-6).
class AiTutorRepository {
  AiTutorRepository(
    this._api,
    this._cache, {
    required this._clock,
    this.busyDelay = const Duration(seconds: 2),
  });

  final AccountApi _api;
  final AiCacheStore _cache;
  final DateTime Function() _clock;

  /// Pause before asking again while the server prepares the same answer.
  final Duration busyDelay;

  static const _busyRetries = 3;

  /// The server may wait up to 45 s for a model.
  static const _timeout = Duration(seconds: 50);

  Future<Map<String, Object?>> _call(
    String method,
    String path, {
    Map<String, Object?>? data,
    String? idempotencyKey,
  }) async {
    for (var attempt = 0; ; attempt++) {
      final Response<Object?> r;
      try {
        r = await _api.authed(
          method,
          path,
          data: data,
          headers: {'Idempotency-Key': ?idempotencyKey},
          receiveTimeout: _timeout,
        );
      } on AuthException catch (e) {
        throw AiException(switch (e.failure) {
          AuthFailure.network => AiFailure.network,
          AuthFailure.signedOut => AiFailure.signedOut,
          AuthFailure.rateLimited => AiFailure.rateLimited,
          _ => AiFailure.server,
        });
      }
      final body = r.data;
      final code = body is Map ? body['code'] : null;
      if (r.statusCode == 503 && code == 'ai_busy') {
        if (attempt >= _busyRetries) throw const AiException(AiFailure.busy);
        await Future<void>.delayed(busyDelay);
        continue;
      }
      if (r.statusCode == 204) return const {};
      if (r.statusCode == 200 && body is Map<String, Object?>) return body;
      throw AiException(switch (r.statusCode) {
        404 => AiFailure.notFound,
        429 => AiFailure.rateLimited,
        _ => AiFailure.server,
      });
    }
  }

  Future<AiQuota> quota() async => _parse(() async {
    final b = await _call('GET', 'ai/quota');
    return AiQuota(
      limit: b['limit']! as int,
      remaining: b['remaining']! as int,
      aiAvailable: b['ai_available']! as bool,
    );
  });

  /// Explains the question. Falls back to the last copy seen on this device,
  /// then to the reviewed text of the installed pack, when the server cannot
  /// be reached or does not know this revision yet.
  Future<(AiAnswer, AiQuota?)> explain(
    AiQuestionContext c, {
    required String lang,
    required String idempotencyKey,
  }) async {
    final wrong = c.wrongChoice;
    final cacheKey = '${c.question.revisionId}|${wrong?.id ?? ''}|$lang';
    try {
      return await _parse(() async {
        final b = await _call(
          'POST',
          'ai/explanations',
          idempotencyKey: idempotencyKey,
          data: {
            'question_revision_id': c.question.revisionId,
            'lang': lang,
            'selected_option_id': ?wrong?.id,
          },
        );
        final answer = _explanation(b);
        if (answer.fallback == null) {
          await _remember(cacheKey, b);
        }
        return (answer, _quota(b));
      });
    } on AiException catch (e) {
      if (e.failure == AiFailure.notFound) return (localExplanation(c), null);
      if (e.failure != AiFailure.network) rethrow;
      final kept = await _recall(cacheKey);
      return (
        kept?.withFallback(AiFallback.offline) ??
            localExplanation(c, fallback: AiFallback.offline),
        null,
      );
    }
  }

  Future<(AiAnswer, AiQuota?)> ask(
    String message, {
    required String lang,
    required String idempotencyKey,
    AiQuestionContext? about,
  }) => _parse(() async {
    final b = await _call(
      'POST',
      'ai/messages',
      idempotencyKey: idempotencyKey,
      data: {
        'message': message,
        'lang': lang,
        'question_revision_id': ?about?.question.revisionId,
        'selected_option_id': ?about?.selectedOptionId,
      },
    );
    return (
      AiAnswer(
        source: _source(b),
        id: b['message_id'] as String?,
        targetType: b['target_type'] as String?,
        fallback: _fallback(b),
        answer: b['answer'] as String? ?? '',
        explanation: b['explanation'] as String? ?? '',
        refs: _refs(b),
      ),
      _quota(b),
    );
  });

  Future<void> report(
    AiAnswer answer,
    AiFlagReason reason,
    String comment,
  ) async {
    await _call(
      'POST',
      'ai/explanations/${answer.id}/flags',
      data: {
        'target_type': answer.targetType,
        'reason': reason.name,
        if (comment.trim().isNotEmpty) 'comment': comment.trim(),
      },
    );
  }

  /// A response that breaks the contract is a server error, not a crash.
  static Future<T> _parse<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on TypeError {
      throw const AiException(AiFailure.server);
    }
  }

  Future<void> _remember(String key, Map<String, Object?> body) async {
    try {
      final shared = {...body}..remove('quota');
      await _cache.write(key, jsonEncode(shared), _clock());
    } on Object {
      // A full disk must not hide an answer that arrived.
    }
  }

  Future<AiAnswer?> _recall(String key) async {
    try {
      final raw = await _cache.read(key);
      if (raw == null) return null;
      return _explanation((jsonDecode(raw) as Map).cast<String, Object?>());
    } on Object {
      return null; // unreadable copy: use the pack's text
    }
  }

  static AiAnswer _explanation(Map<String, Object?> b) => AiAnswer(
    source: _source(b),
    id: b['explanation_id'] as String?,
    targetType: b['target_type'] as String?,
    fallback: _fallback(b),
    explanation: b['correct_reasoning']! as String,
    summary: b['simple_summary'] as String? ?? '',
    optionReasons: [
      for (final o in (b['per_option']! as List).cast<Map<String, Object?>>())
        // The correct option is what the explanation itself covers.
        if (o['is_correct'] != true)
          AiOptionReason(
            optionId: o['option_id']! as String,
            reason: o['reason']! as String,
          ),
    ],
    refs: _refs(b),
  );

  /// `static_fallback` carries reviewed text for a question (type
  /// `educational`) and only quoted rules for a free-text message. An
  /// unknown source is treated as unreviewed.
  static AiSource _source(Map<String, Object?> b) => switch (b['source']) {
    'reviewed' => AiSource.reviewed,
    'static_fallback' =>
      b['target_type'] == 'educational' ? AiSource.reviewed : AiSource.none,
    _ => AiSource.aiUnreviewed,
  };

  static AiFallback? _fallback(Map<String, Object?> b) =>
      switch (b['fallback_reason']) {
        'insufficient_evidence' => AiFallback.insufficientEvidence,
        'quota_exceeded' => AiFallback.quotaExceeded,
        null => null,
        _ => AiFallback.aiUnavailable,
      };

  static List<AiRuleRef> _refs(Map<String, Object?> b) => [
    for (final r in (b['rule_refs']! as List).cast<Map<String, Object?>>())
      AiRuleRef(
        document: r['document']! as String,
        clause: r['clause']! as String,
        version: r['version_label'] as String? ?? '',
        excerpt: r['excerpt'] as String? ?? '',
      ),
  ];

  static AiQuota? _quota(Map<String, Object?> b) {
    final q = b['quota'];
    if (q is! Map<String, Object?>) return null;
    return AiQuota(
      limit: q['limit']! as int,
      remaining: q['remaining']! as int,
    );
  }
}
