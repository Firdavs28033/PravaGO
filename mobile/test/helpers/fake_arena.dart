/// The learner's view of the duel server, driven by the test: the opponent
/// does what the test says. The real rules are tested in
/// backend/apps/arena/tests against PostgreSQL.
class FakeArena {
  /// The revisions to play, with the right option of each.
  FakeArena(this.questions);

  final List<({String revision, String correct})> questions;

  final List<String> calls = [];
  String? id;
  String status = 'waiting';
  bool live = false;
  int waitedMs = 0;
  int startsInMs = 0;
  int remainingMs = 261000;
  final List<String> answers = [];
  bool resigned = false;
  int? opponentAnswered;
  int opponentCorrect = 0;
  bool opponentFinished = false;
  Map<String, Object?>? result;
  String nickname = 'Chaqqon Lochin 4821';
  int rating = 1000;
  int? rank;
  List<Map<String, Object?>> history = [];
  List<Map<String, Object?>> top = [];
  int myGames = 3;

  /// Problem code for the next search, if it should fail.
  String? searchProblem;

  int get correct => [
    for (final (i, a) in answers.indexed)
      if (a == questions[i].correct) a,
  ].length;

  bool get _finished =>
      resigned || answers.length == questions.length || result != null;

  void opponentJoins({bool live = true}) {
    status = 'active';
    this.live = live;
    opponentAnswered = 0;
  }

  void finish(String outcome, {int? after, String reason = ''}) {
    status = 'finished';
    opponentFinished = true;
    result = {
      'outcome': outcome,
      'rated': after != null,
      'unrated_reason': reason,
      'rating_before': after == null ? null : rating,
      'rating_after': after,
    };
  }

  Map<String, Object?> state() => {
    'id': id,
    'status': status,
    'live': live,
    'question_count': questions.length,
    'clock_ms': 300000,
    'waited_ms': waitedMs,
    'me': {
      'nickname': nickname,
      'rating': rating,
      'answered': answers.length,
      'correct': correct,
      'time_ms': 73000,
      'finished': _finished,
      'resigned': resigned,
    },
    'opponent': opponentAnswered == null
        ? null
        : {
            'nickname': 'Ziyrak Burgut 1377',
            'rating': 1042,
            'answered': live || result != null ? opponentAnswered : null,
            'correct': live || result != null ? opponentCorrect : null,
            'time_ms': result == null ? null : 88000,
            'finished': opponentFinished,
            'resigned': false,
          },
    'question': status == 'waiting' || _finished
        ? null
        : {
            'position': answers.length,
            'revision_id': questions[answers.length].revision,
          },
    if (status != 'waiting' && !_finished) ...{
      'starts_in_ms': startsInMs,
      'remaining_ms': remainingMs,
    },
    'result': result,
    'review': [
      if (_finished)
        for (final (i, q) in questions.indexed)
          {
            'revision_id': q.revision,
            'option_id': i < answers.length ? answers[i] : null,
            'is_correct': i < answers.length && answers[i] == q.correct,
          },
    ],
  };

  Map<String, Object?> _lobby() => {
    'nickname': nickname,
    'rating': rating,
    'peak_rating': rating,
    'provisional': rank == null,
    'games': 21,
    'wins': 12,
    'draws': 2,
    'losses': 7,
    'rank': rank,
    'current_duel': status == 'waiting' || _finished ? null : id,
  };

  (int, Object?) handle(String call, Map<String, Object?>? body) {
    calls.add(call);
    switch (call) {
      case 'GET me':
        return (200, _lobby());
      case 'POST me/nickname':
        nickname = 'Oqil Tulpor 9090';
        return (200, _lobby());
      case 'GET leaderboard':
        return (
          200,
          {
            'players': top,
            'me': {'rank': rank, 'rating': rating, 'games': myGames},
            'min_games': 5,
          },
        );
      case 'GET duels':
        return (200, {'duels': history});
      case 'POST duels':
        if (searchProblem != null) return (409, {'code': searchProblem});
        id ??= 'duel-1';
        return (200, state());
    }
    if (id == null || !call.contains('duels/$id')) {
      return (404, {'code': 'not_found'});
    }
    if (call.endsWith('/start')) {
      status = 'open';
    } else if (call.endsWith('/resign')) {
      if (status == 'waiting') return (204, null);
      resigned = true;
      if (opponentAnswered != null) finish('loss', after: rating - 20);
    } else if (call.endsWith('/answers')) {
      final position = body!['position']! as int;
      if (position == answers.length) {
        answers.add(body['option_id']! as String);
      }
    }
    return (200, state());
  }
}
