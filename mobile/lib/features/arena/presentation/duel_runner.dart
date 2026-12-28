import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../practice/domain/content.dart';
import '../data/arena_api.dart';
import '../domain/duel.dart';

/// Drives one duel screen: search, polling, answers and reconnecting. The
/// server owns the duel; this only follows its state.
class DuelRunner extends ChangeNotifier {
  DuelRunner({
    required this._api,
    required this.channel,
    required this.packVersion,
    required this._loadQuestions,
    required this._clock,
  });

  final ArenaApi _api;
  final String channel;
  final int packVersion;
  final Future<List<PracticeQuestion>> Function(List<String>) _loadQuestions;
  final DateTime Function() _clock;

  static const pollEvery = Duration(milliseconds: 1500);

  /// How long an answer's colour stays before the next question.
  static const feedback = Duration(milliseconds: 700);

  DuelState? state;
  DuelFailure? error;

  /// The connection dropped mid-duel; it is being retried.
  bool reconnecting = false;

  /// The question on screen, from the phone's own content pack.
  PracticeQuestion? question;

  /// The option just tapped; the next question clears it.
  String? selectedId;

  /// Finished questions by revision, for the review.
  Map<String, PracticeQuestion> reviewed = const {};

  DateTime? _startsAt;
  DateTime? _deadline;
  Timer? _pollTimer;
  bool _busy = false;

  /// Raised by everything the learner does, so that the answer to a poll sent
  /// before it is dropped instead of undoing it on screen.
  int _epoch = 0;
  bool _closed = false;

  Duration get startsIn => _until(_startsAt);
  Duration get remaining => _until(_deadline);

  Duration _until(DateTime? t) {
    if (t == null) return Duration.zero;
    final d = t.difference(_clock());
    return d.isNegative ? Duration.zero : d;
  }

  Future<void> open(String? id) => _run(
    () => id == null
        ? _api.search(channel: channel, packVersion: packVersion)
        : _api.poll(id),
  );

  Future<void> startAlone() => _run(() => _api.startAlone(state!.id));

  /// One call at a time; every answer from the server goes through [_apply].
  Future<void> _run(Future<DuelState> Function() call) async {
    if (_busy) return;
    _busy = true;
    _epoch++;
    _pollTimer?.cancel();
    error = null;
    try {
      await _apply(await call());
    } on DuelException catch (e) {
      error = e.failure;
    } finally {
      _busy = false;
      _notify();
      _schedule();
    }
  }

  Future<void> answer(String optionId) async {
    final s = state;
    if (_busy || selectedId != null || s?.position == null) return;
    if (startsIn > Duration.zero) return;
    _busy = true;
    _epoch++;
    _pollTimer?.cancel();
    selectedId = optionId;
    _notify();
    final shown = Future<void>.delayed(feedback);
    try {
      while (!_closed) {
        try {
          final next = await _api.answer(s!.id, s.position!, optionId);
          reconnecting = false;
          await shown;
          await _apply(next);
          break;
        } on DuelException catch (e) {
          if (e.failure != DuelFailure.network &&
              e.failure != DuelFailure.rateLimited) {
            error = e.failure;
            break;
          }
          reconnecting = true;
          _notify();
          await Future<void>.delayed(pollEvery);
        }
      }
    } finally {
      _busy = false;
      _notify();
      _schedule();
    }
  }

  /// Leaves the duel; returns whether there is something left to show.
  Future<bool> resign() async {
    final s = state;
    if (s == null) return false;
    _epoch++;
    _pollTimer?.cancel();
    try {
      final next = await _api.resign(s.id);
      if (next == null || next.status == DuelStatus.expired) return false;
      await _apply(next);
      _notify();
      _schedule();
      return true;
    } on DuelException {
      // Unreachable: the clock runs out on the server with the same effect.
      return false;
    }
  }

  /// Asks for the current state now (retry button, app back on screen).
  Future<void> refresh() {
    error = null;
    return _poll();
  }

  Future<void> _poll() async {
    final s = state;
    if (_busy || _closed || s == null) return;
    _pollTimer?.cancel();
    final epoch = ++_epoch;
    DuelState? next;
    DuelFailure? failure;
    try {
      next = await _pollOrFindAgain(s);
    } on DuelException catch (e) {
      failure = e.failure;
    }
    if (_closed || epoch != _epoch) return;
    reconnecting =
        failure == DuelFailure.network || failure == DuelFailure.rateLimited;
    if (next != null) {
      await _apply(next);
    } else if (!reconnecting) {
      error = failure;
    }
    _notify();
    _schedule();
  }

  Future<DuelState> _pollOrFindAgain(DuelState s) async {
    try {
      return await _api.poll(s.id);
    } on DuelException catch (e) {
      if (e.failure != DuelFailure.gone || s.status != DuelStatus.waiting) {
        rethrow;
      }
      // Matched into another duel, but that response got lost: searching
      // again returns the duel in progress.
      return _api.search(channel: channel, packVersion: packVersion);
    }
  }

  Future<void> _apply(DuelState next) async {
    final id = next.revisionId;
    PracticeQuestion? q = question;
    if (id != null && q?.revisionId != id) {
      q = (await _loadQuestions([id])).firstOrNull;
      if (q == null) {
        error = DuelFailure.contentNotSupported;
        return;
      }
    }
    if (next.review.isNotEmpty && reviewed.isEmpty) {
      reviewed = {
        for (final q in await _loadQuestions([
          for (final r in next.review) r.revisionId,
        ]))
          q.revisionId: q,
      };
    }
    if (next.position != state?.position || next.id != state?.id) {
      selectedId = null;
    }
    final now = _clock();
    _startsAt = next.startsIn == null ? null : now.add(next.startsIn!);
    _deadline = next.remaining == null
        ? null
        : now.add(next.startsIn! + next.remaining!);
    question = id == null ? null : q;
    state = next;
  }

  /// Polls only while the server can have news for this screen.
  void _schedule() {
    _pollTimer?.cancel();
    final s = state;
    if (_closed || error != null || s == null) return;
    final done = switch (s.status) {
      DuelStatus.finished || DuelStatus.expired => true,
      DuelStatus.open => s.me.finished,
      DuelStatus.waiting || DuelStatus.active => false,
    };
    if (!done) _pollTimer = Timer(pollEvery, _poll);
  }

  void _notify() {
    if (!_closed) notifyListeners();
  }

  @override
  void dispose() {
    _closed = true;
    _pollTimer?.cancel();
    super.dispose();
  }
}
