import '../../../core/db/app_database.dart';
import 'canonical_json.dart';

/// Outbox event envelopes (`POST /sync/events`), built from local rows.
/// Field names and types must match backend/apps/learning/services/sync.py.
Map<String, Object?> _event(String id, String type, Map<String, Object?> p) => {
  'client_event_id': id,
  'type': type,
  'payload': p,
  'payload_sha256': payloadSha256(p),
};

String _iso(DateTime t) => t.toUtc().toIso8601String();

Map<String, Object?> attemptEvent(Attempt a) =>
    _event(a.clientEventId, 'attempt', {
      'session_id': a.sessionId,
      'mode': a.mode,
      'source_id': a.sourceId,
      'question_id': a.questionId,
      'revision_id': a.revisionId,
      'topic_id': a.topicId,
      'selected_option_id': a.selectedOptionId,
      'pack_version': a.packVersion,
      'response_ms': a.responseMs,
      'answered_at': _iso(a.answeredAt),
    });

Map<String, Object?> examEvent(ExamSession e) => _event(e.id, 'exam_session', {
  'id': e.id,
  'config_code': e.configCode,
  'config_version': e.configVersion,
  'license_category': e.licenseCategory,
  'pack_version': e.packVersion,
  'question_count': e.questionCount,
  'min_correct': e.minCorrect,
  'correct': e.correct,
  'incorrect': e.incorrect,
  'unanswered': e.unanswered,
  'end_reason': e.endReason,
  'elapsed_sec': e.elapsedSec,
  'started_at': _iso(e.startedAt),
  'finished_at': _iso(e.finishedAt),
});

Map<String, Object?> settingEvent(PendingSetting s) =>
    _event(s.clientEventId, 'setting', {
      'key': s.key,
      'value': s.value,
      'deleted': s.deleted,
      'updated_at': _iso(s.updatedAt),
    });
