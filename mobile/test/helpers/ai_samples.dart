import 'package:pravago/features/account/domain/auth_models.dart';
import 'package:pravago/features/ai_tutor/domain/ai_models.dart';
import 'package:pravago/features/practice/domain/content.dart';

import 'fake_api.dart';

/// [SYNTHETIC] texts: written for tests, not from the law or an exam bank.
const sampleQuestion = PracticeQuestion(
  revisionId: 'rev-1',
  questionId: 'q-1',
  publicCode: 'SYN-1',
  topicId: 't-1',
  stem: '[SYNTHETIC] Teng chorrahada kim birinchi oʻtadi?',
  explanation: '[SYNTHETIC] Oʻngdagi transportga yoʻl beriladi.',
  choices: [
    AnswerChoice(
      id: 'o-1',
      text: 'Oʻngdagi avtomobil',
      isCorrect: true,
      whyIncorrect: '',
    ),
    AnswerChoice(
      id: 'o-2',
      text: 'Chapdagi avtomobil',
      isCorrect: false,
      whyIncorrect: '[SYNTHETIC] Chapdagi avtomobil yoʻl berishi kerak.',
    ),
  ],
  synthetic: true,
);

const sampleWrong = AiQuestionContext(
  question: sampleQuestion,
  selectedOptionId: 'o-2',
);

const _refs = [
  {
    'document': 'SYN-QOIDA',
    'clause': '3',
    'version_label': 'sinov-1',
    'excerpt':
        '[SYNTHETIC] Teng ahamiyatli chorrahada haydovchi oʻngdan '
        'yaqinlashayotgan transportga yoʻl beradi.',
  },
];

Map<String, Object?> explanationJson({
  String source = 'ai_unreviewed',
  String? fallback,
}) => {
  'explanation_id': 'exp-1',
  'target_type': source == 'ai_unreviewed' ? 'ai_option' : 'educational',
  'source': source,
  'cache': 'miss',
  'insufficient_evidence': fallback == 'insufficient_evidence',
  'fallback_reason': fallback,
  'correct_reasoning':
      '[SYNTHETIC] Yoʻllar teng, shuning uchun oʻngdagi avtomobil oʻtadi.',
  'per_option': [
    {
      'option_id': 'o-2',
      'is_correct': false,
      'reason': 'uning oʻng tomonida boshqa avtomobil bor.',
    },
  ],
  'simple_summary': source == 'ai_unreviewed' ? 'Avval oʻngga qarang.' : '',
  'rule_refs': _refs,
};

Map<String, Object?> messageJson({String? fallback, bool refs = true}) => {
  'message_id': fallback == null ? 'msg-1' : null,
  'target_type': 'ai_user',
  'source': fallback == null ? 'ai_unreviewed' : 'static_fallback',
  'cache': 'miss',
  'insufficient_evidence': fallback == 'insufficient_evidence',
  'fallback_reason': fallback,
  'answer': fallback == null ? 'Ha, yoʻl berasiz.' : '',
  'explanation': fallback == null ? '[SYNTHETIC] Bu 3-bandda yozilgan.' : '',
  'rule_refs': refs ? _refs : <Object>[],
};

AuthSession signIn(FakeApi server) {
  final t = server.issueSession('+998901234567');
  return AuthSession(
    accessToken: t['access_token']! as String,
    refreshToken: t['refresh_token']! as String,
    phone: '+998901234567',
  );
}
