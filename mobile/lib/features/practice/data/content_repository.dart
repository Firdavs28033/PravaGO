import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:drift/drift.dart';

import '../../../core/content/content_database.dart';
import '../../exam/domain/exam_config.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/content.dart';
import '../domain/scene.dart';
import '../domain/search.dart';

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

  /// Engine metadata for the category (same scope as [topics]): topics with
  /// their exam weight and questions keyed by the stable question id.
  Future<LearningContent> learningContent(LicenceCategory category) async {
    final topics = await this.topics(category);
    if (topics.isEmpty) return const LearningContent(topics: [], questions: []);
    final ids = [for (final t in topics) t.id];
    final weights = await _db.rows(
      'SELECT id, exam_weight FROM topics WHERE id IN (${_marks(ids.length)})',
      ids,
    );
    final weight = {
      for (final r in weights)
        r.read<String>('id'): r.read<double>('exam_weight'),
    };
    final rows = await _db.rows(
      'SELECT question_id, topic_id, difficulty FROM questions '
      'WHERE topic_id IN (${_marks(ids.length)}) ORDER BY question_id',
      ids,
    );
    return LearningContent(
      topics: [
        for (final t in topics)
          LearningTopic(info: t, weight: weight[t.id] ?? 1.0),
      ],
      questions: [
        for (final r in rows)
          LearningQuestion(
            questionId: r.read<String>('question_id'),
            topicId: r.read<String>('topic_id'),
            difficulty: r.read<int>('difficulty'),
          ),
      ],
    );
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

  /// Stable question ids of a topic, in the editors' order.
  Future<List<String>> topicQuestionIds(String topicId) async => [
    for (final r in await _db.rows(
      'SELECT question_id FROM questions WHERE topic_id = ? '
      'ORDER BY public_code',
      [topicId],
    ))
      r.read<String>('question_id'),
  ];

  /// Stable ids of every question the category studies (scope of [topics]).
  Future<List<String>> categoryQuestionIds(LicenceCategory category) async => [
    for (final r in await _db.rows(
      '''
      SELECT q.question_id FROM questions q
      JOIN topics t ON t.id = q.topic_id
      JOIN categories c ON c.id = t.category_id
      WHERE c.slug = ? OR c.slug = 'b' ORDER BY q.question_id
      ''',
      [categorySlug(category)],
    ))
      r.read<String>('question_id'),
  ];

  /// Offline full-text search over questions and signs. The query may be in
  /// Uzbek Latin, Uzbek Cyrillic or Russian whatever the display language;
  /// every word must match the start of a word. Best matches first.
  Future<SearchResults> search(
    String query,
    LicenceCategory category, {
    int limit = 50,
  }) async {
    final match = ftsMatch(query);
    if (match == null) return SearchResults.empty;
    // Titles (question text, sign name) weigh more than answers and
    // explanations.
    const rank = 'ORDER BY bm25(search, 0, 0, 5.0, 1.0), ref LIMIT ?';
    final questions = await _db.rows(
      '''
      SELECT q.question_id, x.stem, t.name_$_l AS topic
      FROM search
      JOIN questions q ON q.revision_id = search.ref
      JOIN question_texts x ON x.revision_id = q.revision_id AND x.lang = ?
      JOIN topics t ON t.id = q.topic_id
      JOIN categories c ON c.id = t.category_id
      WHERE search MATCH ? AND search.kind = 'question'
        AND (c.slug = ? OR c.slug = 'b')
      $rank
      ''',
      [_l, match, categorySlug(category), limit],
    );
    final signs = await _db.rows(
      '''
      SELECT ref FROM search
      WHERE search MATCH ? AND kind = 'sign' $rank
      ''',
      [match, limit],
    );
    return SearchResults(
      questions: [
        for (final r in questions)
          QuestionHit(
            questionId: r.read<String>('question_id'),
            stem: r.read<String>('stem'),
            topic: r.read<String>('topic'),
          ),
      ],
      signCodes: [for (final r in signs) r.read<String>('ref')],
    );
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

  /// Exactly the given revisions (a duel's questions), in that order.
  /// Revisions this pack does not have are skipped.
  Future<List<PracticeQuestion>> questionsByRevisionId(
    List<String> revisionIds,
  ) => _questions(revisionIds);

  /// Encoded pictures of the given animation sprites, by name.
  Future<Map<String, Uint8List>> animationSprites(
    Iterable<String> names,
  ) async {
    final wanted = names.toList();
    final rows = await _db.rows(
      'SELECT name, data FROM animation_sprites '
      'WHERE name IN (${_marks(wanted.length)})',
      wanted,
    );
    return {
      for (final r in rows) r.read<String>('name'): r.read<Uint8List>('data'),
    };
  }

  Future<Map<String, QuestionAnimation>> _animations(
    List<String> revisionIds,
  ) async {
    if (!_db.hasAnimations) return const {};
    final rows = await _db.rows(
      'SELECT revision_id, scene, note_$_l AS note FROM animations '
      'WHERE revision_id IN (${_marks(revisionIds.length)})',
      revisionIds,
    );
    final out = <String, QuestionAnimation>{};
    for (final r in rows) {
      try {
        out[r.read<String>('revision_id')] = QuestionAnimation(
          scene: Scene.parse(r.read<String>('scene')),
          note: r.read<String>('note'),
        );
      } on FormatException {
        // Made for a newer app: the question keeps its picture.
      }
    }
    return out;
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

  /// The category's own exam config, or null (then no simulation).
  Future<ExamConfig?> examConfig(LicenceCategory category) async {
    final rows = await _db.rows(
      'SELECT * FROM exam_configs WHERE license_category = ?',
      [categoryCode(category)],
    );
    if (rows.isEmpty) return null;
    final r = rows.single;
    return ExamConfig(
      code: r.read<String>('code'),
      version: r.read<int>('version'),
      licenseCategory: r.read<String>('license_category'),
      questionCount: r.read<int>('question_count'),
      timeLimit: Duration(seconds: r.read<int>('time_limit_sec')),
      minCorrect: r.read<int>('min_correct'),
      maxIncorrect: r.read<int>('max_incorrect'),
      unansweredCountsAsIncorrect:
          r.read<int>('unanswered_counts_as_incorrect') == 1,
      freeAnswerOrder: r.read<int>('free_answer_order') == 1,
      legalReference: r.read<String>('legal_reference'),
      blueprint: decodeBlueprint(r.readNullable<String>('blueprint')),
    );
  }

  /// Draws an exam: by the config's topic blueprint when it has one,
  /// otherwise spread evenly across the category's topics (round-robin over
  /// shuffled topics). Returns fewer than [count] if the pack is too small.
  Future<List<PracticeQuestion>> examQuestions(
    LicenceCategory category,
    int count, {
    Random? random,
    Map<String, int>? blueprint,
  }) async {
    final rng = random ?? Random();
    final topics = await this.topics(category);
    final pools = <String, List<String>>{};
    for (final t in topics) {
      final ids = await _db.rows(
        'SELECT revision_id FROM questions WHERE topic_id = ? '
        'ORDER BY revision_id',
        [t.id],
      );
      pools[t.slug] = [for (final r in ids) r.read<String>('revision_id')]
        ..shuffle(rng);
    }
    final picked = <String>[];
    if (blueprint != null) {
      blueprint.forEach(
        (slug, n) => picked.addAll((pools[slug] ?? []).take(n)),
      );
    } else {
      final order = pools.keys.toList()..shuffle(rng);
      while (picked.length < count && pools.values.any((p) => p.isNotEmpty)) {
        for (final slug in order) {
          if (picked.length == count) break;
          final pool = pools[slug]!;
          if (pool.isNotEmpty) picked.add(pool.removeLast());
        }
      }
    }
    return _questions(picked.take(count).toList());
  }

  /// Decodes a stored blueprint (JSON object topic slug -> count).
  static Map<String, int>? decodeBlueprint(String? json) => json == null
      ? null
      : (jsonDecode(json) as Map<String, Object?>).map(
          (k, v) => MapEntry(k, v! as int),
        );

  static String _marks(int n) => List.filled(n, '?').join(',');

  Future<List<PracticeQuestion>> _questions(List<String> revisionIds) async {
    if (revisionIds.isEmpty) return const [];
    final marks = _marks(revisionIds.length);
    final qRows = await _db.rows(
      '''
      SELECT q.revision_id, q.question_id, q.public_code, q.topic_id,
             q.synthetic, q.review, t.stem, t.explanation,
             s.kind AS source_kind, s.name AS source_name
      FROM questions q
      JOIN sources s ON s.id = q.source_id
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
    // The rules text is stored per language; one reference is enough.
    final rRows = await _db.rows('''
      SELECT DISTINCT revision_id, document_title, version_label, clause_ref
      FROM rule_refs WHERE revision_id IN ($marks)
      ORDER BY document_title, clause_ref
      ''', revisionIds);
    final refs = <String, List<RuleRef>>{};
    for (final r in rRows) {
      refs
          .putIfAbsent(r.read<String>('revision_id'), () => [])
          .add(
            RuleRef(
              document: r.read<String>('document_title'),
              version: r.read<String>('version_label'),
              clause: r.read<String>('clause_ref'),
            ),
          );
    }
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
    final animations = await _animations(revisionIds);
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
          source: ContentSource(
            kind: r.read<String>('source_kind'),
            name: r.read<String>('source_name'),
          ),
          review: QuestionReview.parse(r.read<String>('review')),
          ruleRefs: List.unmodifiable(
            refs[r.read<String>('revision_id')] ?? const [],
          ),
          animation: animations[r.read<String>('revision_id')],
        ),
    };
    // Keep the caller's order; drop anything malformed.
    return [
      for (final id in revisionIds)
        if (byId[id] case final q? when q.choices.any((c) => c.isCorrect)) q,
    ];
  }
}
