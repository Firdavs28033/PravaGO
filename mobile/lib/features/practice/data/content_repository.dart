import 'dart:typed_data';

import 'package:drift/drift.dart';

import '../../../core/content/content_database.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/content.dart';

/// Pack column suffix for a display language.
String contentLang(AppLanguage language) => switch (language) {
  AppLanguage.uzLatin => 'uz_latn',
  AppLanguage.uzCyrillic => 'uz_cyrl',
  AppLanguage.russian => 'ru',
};

/// Pack category slug for a licence category.
String categorySlug(LicenceCategory c) => switch (c) {
  LicenceCategory.b => 'b',
  LicenceCategory.a1 => 'a1',
};

/// Ticket category code (exam config) for a licence category.
String categoryCode(LicenceCategory c) => c.code;

/// Offline queries over the verified content pack.
///
/// Whole practice sessions are loaded up front, so moving to the next
/// question never touches the database (question transition budget:
/// ≤ 100 ms p95 on the reference device, docs/ROADMAP.md Phase 2).
class ContentRepository {
  ContentRepository(this._db, {required this.language});

  final ContentDatabase _db;
  final AppLanguage language;

  String get _l => contentLang(language);

  Future<List<TopicInfo>> topics(LicenceCategory category) async {
    final slug = categorySlug(category);
    // A1 learners also study the shared (B) theory topics.
    final rows = await _db.rows(
      '''
      SELECT t.id, t.slug, t.name_$_l AS name, c.slug AS category,
             (SELECT count(*) FROM questions q WHERE q.topic_id = t.id) AS n
      FROM topics t JOIN categories c ON c.id = t.category_id
      WHERE c.slug = ? OR c.slug = 'b'
      ORDER BY CASE WHEN c.slug = ? THEN 0 ELSE 1 END, t.sort_order, t.slug
      ''',
      [slug, slug],
    );
    return [
      for (final r in rows)
        if (r.read<int>('n') > 0)
          TopicInfo(
            id: r.read<String>('id'),
            slug: r.read<String>('slug'),
            name: r.read<String>('name'),
            categorySlug: r.read<String>('category'),
            questionCount: r.read<int>('n'),
          ),
    ];
  }

  Future<List<TicketInfo>> tickets(LicenceCategory category) async {
    final rows = await _db.rows(
      '''
      SELECT t.id, t.code, t.name_$_l AS name, t.category_code,
             (SELECT count(*) FROM ticket_items i WHERE i.ticket_id = t.id) AS n
      FROM tickets t WHERE t.category_code = ? ORDER BY t.code
      ''',
      [categoryCode(category)],
    );
    return [
      for (final r in rows)
        TicketInfo(
          id: r.read<String>('id'),
          code: r.read<String>('code'),
          name: r.read<String>('name'),
          categoryCode: r.read<String>('category_code'),
          questionCount: r.read<int>('n'),
        ),
    ];
  }

  Future<List<PracticeQuestion>> topicQuestions(String topicId) async {
    final ids = await _db.rows(
      'SELECT revision_id FROM questions WHERE topic_id = ? '
      'ORDER BY public_code',
      [topicId],
    );
    return _questions([for (final r in ids) r.read<String>('revision_id')]);
  }

  Future<List<PracticeQuestion>> ticketQuestions(String ticketId) async {
    final ids = await _db.rows(
      'SELECT revision_id FROM ticket_items WHERE ticket_id = ? '
      'ORDER BY position',
      [ticketId],
    );
    return _questions([for (final r in ids) r.read<String>('revision_id')]);
  }

  /// Current revisions for the given stable question ids (e.g. mistakes).
  /// Questions removed from the pack are skipped.
  Future<List<PracticeQuestion>> questionsByQuestionId(
    List<String> questionIds,
  ) async {
    if (questionIds.isEmpty) return const [];
    final rows = await _db.rows(
      'SELECT question_id, revision_id FROM questions '
      'WHERE question_id IN (${_marks(questionIds.length)})',
      questionIds,
    );
    final byQuestion = {
      for (final r in rows)
        r.read<String>('question_id'): r.read<String>('revision_id'),
    };
    return _questions([
      for (final id in questionIds)
        if (byQuestion[id] != null) byQuestion[id]!,
    ]);
  }

  Future<int> questionCount() async =>
      (await _db.rows('SELECT count(*) AS n FROM questions')).first
          .read<int>('n');

  Future<List<SignEntry>> signs() async {
    final rows = await _db.rows('''
      SELECT s.code, s.sign_group, s.name_$_l AS name,
             s.description_$_l AS description, s.synthetic,
             m.id AS media_id, m.data, m.alt_$_l AS alt
      FROM signs s JOIN media m ON m.id = s.media_id
      ORDER BY s.sort_order, s.code
      ''');
    return [
      for (final r in rows)
        SignEntry(
          code: r.read<String>('code'),
          group: r.read<String>('sign_group'),
          name: r.read<String>('name'),
          description: r.read<String>('description'),
          synthetic: r.read<int>('synthetic') == 1,
          media: MediaItem(
            id: r.read<String>('media_id'),
            bytes: r.read<Uint8List>('data'),
            alt: r.read<String>('alt'),
          ),
        ),
    ];
  }

  static String _marks(int n) => List.filled(n, '?').join(',');

  Future<List<PracticeQuestion>> _questions(List<String> revisionIds) async {
    if (revisionIds.isEmpty) return const [];
    final marks = _marks(revisionIds.length);
    final qRows = await _db.rows(
      '''
      SELECT q.revision_id, q.question_id, q.public_code, q.topic_id,
             q.synthetic, t.stem, t.explanation
      FROM questions q
      JOIN question_texts t ON t.revision_id = q.revision_id AND t.lang = ?
      WHERE q.revision_id IN ($marks)
      ''',
      [_l, ...revisionIds],
    );
    final oRows = await _db.rows(
      '''
      SELECT o.id, o.revision_id, o.is_correct, ot.text, ot.why_incorrect
      FROM options o
      JOIN option_texts ot ON ot.option_id = o.id AND ot.lang = ?
      WHERE o.revision_id IN ($marks)
      ORDER BY o.revision_id, o.position
      ''',
      [_l, ...revisionIds],
    );
    final mRows = await _db.rows('''
      SELECT qm.revision_id, m.id, m.data, m.alt_$_l AS alt
      FROM question_media qm JOIN media m ON m.id = qm.media_id
      WHERE qm.revision_id IN ($marks) AND qm.role = 'stem'
      ''', revisionIds);
    final choices = <String, List<AnswerChoice>>{};
    for (final r in oRows) {
      choices
          .putIfAbsent(r.read<String>('revision_id'), () => [])
          .add(
            AnswerChoice(
              id: r.read<String>('id'),
              text: r.read<String>('text'),
              isCorrect: r.read<int>('is_correct') == 1,
              whyIncorrect: r.read<String>('why_incorrect'),
            ),
          );
    }
    final media = {
      for (final r in mRows)
        r.read<String>('revision_id'): MediaItem(
          id: r.read<String>('id'),
          bytes: r.read<Uint8List>('data'),
          alt: r.read<String>('alt'),
        ),
    };
    final byId = {
      for (final r in qRows)
        r.read<String>('revision_id'): PracticeQuestion(
          revisionId: r.read<String>('revision_id'),
          questionId: r.read<String>('question_id'),
          publicCode: r.read<String>('public_code'),
          topicId: r.read<String>('topic_id'),
          stem: r.read<String>('stem'),
          explanation: r.read<String>('explanation'),
          synthetic: r.read<int>('synthetic') == 1,
          choices: List.unmodifiable(
            choices[r.read<String>('revision_id')] ?? const [],
          ),
          media: media[r.read<String>('revision_id')],
        ),
    };
    // Keep the caller's order; drop anything malformed.
    return [
      for (final id in revisionIds)
        if (byId[id] case final q? when q.choices.any((c) => c.isCorrect)) q,
    ];
  }
}
