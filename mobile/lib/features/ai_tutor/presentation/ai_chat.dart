import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../data/ai_tutor_repository.dart';
import '../domain/ai_models.dart';

/// One question in the chat and what came back. [text] is null for the
/// opening "explain this question" request.
class AiTurn {
  AiTurn._(this.id, this.text);

  /// Also the idempotency key, so a retry never pays or counts twice.
  final String id;
  final String? text;
  AiAnswer? answer;
  AiFailure? failure;
  bool reported = false;

  bool get pending => answer == null && failure == null;
}

/// Chat state for one visit. Messages live in memory only: nothing the
/// learner writes is stored on the device.
class AiChat extends ChangeNotifier {
  AiChat({
    required AiTutorRepository repository,
    required this.lang,
    this.about,
    this.onSignedOut,
    String Function()? newId,
  }) : _repo = repository,
       _newId = newId ?? const Uuid().v7;

  static const maxMessageLength = 500;

  final AiTutorRepository _repo;
  final String Function() _newId;
  final String lang;
  final AiQuestionContext? about;
  final VoidCallback? onSignedOut;

  final List<AiTurn> turns = [];
  AiQuota? quota;
  bool _disposed = false;

  bool get busy => turns.any((t) => t.pending);

  /// False once the server said that no AI is connected.
  bool get aiAvailable => quota?.aiAvailable ?? true;

  Future<void> loadQuota() async {
    try {
      _setQuota(await _repo.quota());
    } on AiException catch (e) {
      // The quota line just stays hidden; asking reports real problems.
      if (e.failure == AiFailure.signedOut) onSignedOut?.call();
    }
    _changed();
  }

  /// Opening turn for [about]. Guests get the reviewed text that is already
  /// on the device, with no request.
  Future<void> explain({required bool signedIn}) async {
    final turn = AiTurn._(_newId(), null);
    turns.add(turn);
    if (!signedIn) {
      turn.answer = localExplanation(about!);
      return _changed();
    }
    await _run(turn);
  }

  Future<void> send(String text) async {
    final message = text.trim();
    if (message.isEmpty || busy) return;
    final turn = AiTurn._(_newId(), message);
    turns.add(turn);
    await _run(turn);
  }

  Future<void> retry(AiTurn turn) async {
    if (busy) return;
    turn.failure = null;
    await _run(turn);
  }

  Future<void> report(AiTurn turn, AiFlagReason reason, String comment) async {
    await _repo.report(turn.answer!, reason, comment);
    turn.reported = true;
    _changed();
  }

  Future<void> _run(AiTurn turn) async {
    _changed();
    try {
      final text = turn.text;
      final (answer, quota) = text == null
          ? await _repo.explain(about!, lang: lang, idempotencyKey: turn.id)
          : await _repo.ask(
              text,
              lang: lang,
              idempotencyKey: turn.id,
              about: about,
            );
      turn.answer = answer;
      if (quota != null) _setQuota(quota);
    } on AiException catch (e) {
      turn.failure = e.failure;
      if (e.failure == AiFailure.signedOut) onSignedOut?.call();
    }
    _changed();
  }

  void _setQuota(AiQuota q) => quota = AiQuota(
    limit: q.limit,
    remaining: q.remaining,
    aiAvailable: q.aiAvailable ?? quota?.aiAvailable,
  );

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
