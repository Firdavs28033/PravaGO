// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appName => 'PravaGO';

  @override
  String get appTagline => 'Готовьтесь к экзамену на права с помощью ИИ';

  @override
  String get continueAction => 'Продолжить';

  @override
  String get nextAction => 'Далее';

  @override
  String get backAction => 'Назад';

  @override
  String get closeAction => 'Закрыть';

  @override
  String get skipAction => 'Пропустить';

  @override
  String get startAction => 'Начать';

  @override
  String get soonBadge => 'Скоро';

  @override
  String get syntheticBadge => 'СИНТЕТИКА';

  @override
  String featureSoonSemantics(String feature) {
    return '$feature. Скоро будет доступно';
  }

  @override
  String get languageTitle => 'Выберите язык';

  @override
  String get languageSubtitle =>
      'Язык можно изменить позже в разделе «Профиль».';

  @override
  String get languageUzLatin => 'Oʻzbekcha (lotin)';

  @override
  String get languageUzCyrillic => 'Ўзбекча (кирилл)';

  @override
  String get languageRussian => 'Русский';

  @override
  String get onboardingTitle1 => 'Первый шаг к водительским правам!';

  @override
  String get onboardingBody1 =>
      'Изучайте правила дорожного движения, решайте тесты и уверенно готовьтесь к экзамену.';

  @override
  String get onboardingTitle2 => 'Понимайте ситуацию наглядно';

  @override
  String get onboardingBody2 =>
      'Интерактивные перекрёстки объясняют сложные правила с помощью схем и движения.';

  @override
  String get onboardingTitle3 => 'План, который подстраивается под вас';

  @override
  String get onboardingBody3 =>
      'Ваши ошибки анализируются, а занятия направляются на слабые темы.';

  @override
  String get onboardingSoonNote =>
      'Эта возможность появится на следующих этапах.';

  @override
  String onboardingPageSemantics(int current, int total) {
    return 'Страница $current из $total';
  }

  @override
  String get categoryTitle => 'Выберите категорию';

  @override
  String get categorySubtitle =>
      'План подготовки подстраивается под выбранную категорию прав.';

  @override
  String get categoryB => 'Категория B';

  @override
  String get categoryBDesc => 'Легковой автомобиль';

  @override
  String get categoryA1 => 'Категория A1';

  @override
  String get categoryA1Desc => 'Лёгкий мотоцикл';

  @override
  String get categoryMoreSoon =>
      'Другие категории появятся после утверждения параметров экзамена.';

  @override
  String get navHome => 'Главная';

  @override
  String get navLearn => 'Учёба';

  @override
  String get navStats => 'Статистика';

  @override
  String get navProfile => 'Профиль';

  @override
  String get homeGreeting => 'Добро пожаловать!';

  @override
  String homeCategoryLine(String category) {
    return 'Подготовка по категории $category';
  }

  @override
  String get homeNoCategory => 'Категория не выбрана';

  @override
  String get readinessTitle => 'Готовность к экзамену';

  @override
  String get readinessNotYet => 'Пока не оценено';

  @override
  String get readinessExplain =>
      'Это учебный показатель: он рассчитывается после тестов и не гарантирует результат официального экзамена.';

  @override
  String get featureTests => 'Тесты';

  @override
  String get featureTestsDesc => 'По темам';

  @override
  String get featureTickets => 'Билеты';

  @override
  String get featureTicketsDesc => 'Тренировка по билетам';

  @override
  String get featureExam => 'Экзамен';

  @override
  String get featureExamDesc => 'Симулятор';

  @override
  String get featureMentor => 'ИИ-инструктор';

  @override
  String get featureMentorDesc => 'Вопросы и объяснения';

  @override
  String get dailyTaskTitle => 'Задание на сегодня';

  @override
  String get dailyTaskEmpty =>
      'Ежедневные задания появятся здесь, когда будет составлен ваш учебный план.';

  @override
  String get homeOverallProgress => 'Общий прогресс';

  @override
  String get learnTitle => 'Учёба';

  @override
  String get learnSubtitle => 'Темы, дорожные знаки и интерактивные упражнения';

  @override
  String get learnTopics => 'Тесты по темам';

  @override
  String get learnTopicsDesc => 'Каждый раздел правил отдельно';

  @override
  String get learnSigns => 'Дорожные знаки';

  @override
  String get learnSignsDesc => 'Энциклопедия знаков';

  @override
  String get learnTrafficLab => 'Интерактивные перекрёстки';

  @override
  String get learnTrafficLabDesc => 'Traffic Lab: определите очерёдность сами';

  @override
  String get learnJourney => 'Учебный путь';

  @override
  String get learnJourneyDesc => 'Пошаговый план';

  @override
  String get learnMistakes => 'Работа над ошибками';

  @override
  String get learnMistakesDesc => 'Повторение по умному расписанию';

  @override
  String get learnExam => 'Симулятор экзамена';

  @override
  String get learnExamDesc => 'Тренировка в формате экзамена';

  @override
  String get statsTitle => 'Мои результаты';

  @override
  String get statsEmptyTitle => 'Пока нет результатов';

  @override
  String get statsEmptyBody => 'Статистика появится здесь после первого теста.';

  @override
  String get statsAnswered => 'Всего вопросов';

  @override
  String get statsCorrect => 'Верно';

  @override
  String get statsWrong => 'Ошибки';

  @override
  String get statsWeekly => 'Активность за неделю';

  @override
  String get statsReadiness => 'Уровень готовности';

  @override
  String get dayMon => 'Пн';

  @override
  String get dayTue => 'Вт';

  @override
  String get dayWed => 'Ср';

  @override
  String get dayThu => 'Чт';

  @override
  String get dayFri => 'Пт';

  @override
  String get daySat => 'Сб';

  @override
  String get daySun => 'Вс';

  @override
  String get profileTitle => 'Профиль';

  @override
  String get profileGuest => 'Гость';

  @override
  String get profileTelegramAccount => 'Аккаунт Telegram';

  @override
  String get profileGuestHint =>
      'Пока результаты хранятся только на этом устройстве. Войдите в аккаунт, чтобы они сохранялись и на других устройствах.';

  @override
  String get settingsSection => 'Настройки';

  @override
  String get settingsLanguage => 'Язык';

  @override
  String get settingsTheme => 'Оформление';

  @override
  String get themeSystem => 'Как в системе';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get settingsReducedMotion => 'Меньше анимации';

  @override
  String get settingsReducedMotionHint => 'Для слабых устройств и удобства';

  @override
  String get settingsHaptics => 'Вибрация';

  @override
  String get settingsHapticsHint =>
      'Лёгкая вибрация после верного ответа в тренировке';

  @override
  String get resetProgress => 'Сбросить прогресс';

  @override
  String get resetProgressHint => 'Ответы, экзамены и план обучения';

  @override
  String get resetProgressTitle => 'Сбросить прогресс?';

  @override
  String get resetProgressBody =>
      'Все ответы, результаты экзаменов и план обучения будут удалены с этого устройства. Сохранённые вопросы и настройки останутся. Отменить это нельзя.';

  @override
  String get resetProgressBodyAccount =>
      'Все ответы, результаты экзаменов и план обучения будут удалены из аккаунта и со всех ваших устройств. Сохранённые вопросы и настройки останутся. Отменить это нельзя.';

  @override
  String get resetProgressConfirm => 'Сбросить';

  @override
  String get resetProgressDone => 'Прогресс сброшен';

  @override
  String get settingsCategory => 'Категория';

  @override
  String get premiumTitle => 'PravaGO Premium';

  @override
  String get premiumBody => 'Полные возможности — на следующих этапах';

  @override
  String get aboutSection => 'О приложении';

  @override
  String versionLabel(String version) {
    return 'Версия $version';
  }

  @override
  String environmentLabel(String flavor) {
    return 'Среда: $flavor';
  }

  @override
  String get devGalleryEntry => 'Галерея компонентов';

  @override
  String get devGalleryEntryHint => 'Только для разработчиков';

  @override
  String get devGalleryBanner =>
      'Все данные на этой странице синтетические и служат только для просмотра дизайна.';

  @override
  String get galleryQuestion => 'Карточка вопроса';

  @override
  String get galleryReadiness => 'Индикатор готовности';

  @override
  String get galleryDailyTask => 'Ежедневное задание';

  @override
  String get galleryTopics => 'Карточки тем';

  @override
  String get galleryChart => 'График прогресса';

  @override
  String get galleryPremium => 'Премиум-карточка';

  @override
  String get galleryMentor => 'AI Mentor';

  @override
  String get galleryTrafficLab => 'Traffic Lab';

  @override
  String get galleryJourney => 'Учебный путь (Journey)';

  @override
  String get checkAction => 'Проверить';

  @override
  String get answerCorrect => 'Правильный ответ';

  @override
  String get answerWrong => 'Неправильный ответ';

  @override
  String get premiumCta => 'Перейти на Premium';

  @override
  String get mentorInputHint => 'Напишите вопрос…';

  @override
  String get learnTickets => 'Билеты';

  @override
  String get learnTicketsDesc => 'Наборы по 20 вопросов в формате экзамена';

  @override
  String get topicsTitle => 'Темы';

  @override
  String topicQuestionCount(int count) {
    return 'Вопросов: $count';
  }

  @override
  String topicProgressLabel(int correct, int total) {
    return 'Верно: $correct из $total';
  }

  @override
  String get ticketsTitle => 'Билеты';

  @override
  String ticketBestScore(int score, int total) {
    return 'Лучший результат: $score из $total';
  }

  @override
  String get ticketNotStarted => 'Ещё не решён';

  @override
  String get mistakesTitle => 'Работа над ошибками';

  @override
  String get mistakesEmptyTitle => 'Пока ошибок нет';

  @override
  String get mistakesEmptyBody =>
      'Продолжайте решать тесты. Вопросы с ошибками будут собираться здесь.';

  @override
  String mistakesCount(int count) {
    return 'Нужно повторить: $count';
  }

  @override
  String get mistakesStart => 'Повторить ошибки';

  @override
  String get mistakesHint =>
      'Вопросы, на которые вы ответили верно, уходят из списка автоматически.';

  @override
  String get signsTitle => 'Дорожные знаки';

  @override
  String get signGroupWarning => 'Предупреждающие знаки';

  @override
  String get signGroupPriority => 'Знаки приоритета';

  @override
  String get signGroupProhibitory => 'Запрещающие знаки';

  @override
  String get signGroupMandatory => 'Предписывающие знаки';

  @override
  String get signGroupInformation => 'Информационные знаки';

  @override
  String get signGroupService => 'Знаки сервиса';

  @override
  String get signGroupOther => 'Другие знаки';

  @override
  String get signGroupAdditional => 'Знаки дополнительной информации';

  @override
  String get signsSearchHint => 'Название или номер знака';

  @override
  String get signsEmptyTitle => 'Знаков пока нет';

  @override
  String get signsEmptyBody =>
      'Они загрузятся с новым набором вопросов: Профиль → Проверить обновления.';

  @override
  String quizProgress(int current, int total) {
    return '$current / $total';
  }

  @override
  String quizProgressSemantics(int current, int total) {
    return 'Вопрос $current из $total';
  }

  @override
  String get quizCorrect => 'Верно!';

  @override
  String get quizIncorrect => 'Неверно';

  @override
  String get quizExplanation => 'Пояснение';

  @override
  String get quizWhyIncorrect => 'Почему этот ответ неверный';

  @override
  String get quizNext => 'Следующий вопрос';

  @override
  String get quizFinish => 'Посмотреть результат';

  @override
  String get quizClose => 'Закрыть тест';

  @override
  String get quizLeaveTitle => 'Выйти из теста?';

  @override
  String get quizLeaveBody =>
      'Ваши ответы сохранятся, но этот тест останется незавершённым.';

  @override
  String get quizLeaveConfirm => 'Выйти';

  @override
  String get quizEmpty => 'В этом наборе пока нет вопросов.';

  @override
  String get resultTitle => 'Результат';

  @override
  String resultScore(int correct, int total) {
    return '$correct / $total';
  }

  @override
  String resultScoreSemantics(int correct, int total) {
    return 'Верно $correct из $total';
  }

  @override
  String get resultGreat => 'Отличный результат!';

  @override
  String get resultKeepGoing => 'Хорошо, продолжайте тренироваться';

  @override
  String get resultCorrect => 'Верно';

  @override
  String get resultIncorrect => 'Ошибки';

  @override
  String get resultRetry => 'Решить заново';

  @override
  String get resultReviewMistakes => 'Повторить ошибки';

  @override
  String get resultDone => 'Завершить';

  @override
  String get contentLoading => 'Загружаем учебные материалы…';

  @override
  String get contentUnavailableTitle => 'Учебных материалов пока нет';

  @override
  String get contentUnavailableBody =>
      'Проверенный пакет материалов не найден. Подключитесь к интернету и загрузите его.';

  @override
  String get contentExpiredBanner =>
      'Материалы могли устареть. Они обновятся, когда появится интернет.';

  @override
  String get syntheticContentNote =>
      'Тестовые материалы: это не настоящие экзаменационные вопросы';

  @override
  String get unreviewedContentNote =>
      'Вопросы сверены с текстом правил дорожного движения. Инструктор их ещё не проверял';

  @override
  String get examIntroTitle => 'Симулятор экзамена';

  @override
  String get examScreenTitle => 'Экзамен';

  @override
  String examRuleQuestions(int count) {
    return 'Вопросов: $count';
  }

  @override
  String examRuleTime(int minutes) {
    return '$minutes минут';
  }

  @override
  String examRulePass(int min) {
    return 'Для сдачи нужно не меньше $min верных ответов';
  }

  @override
  String examRuleMistakeLimit(int count) {
    return 'Экзамен прекращается, когда ошибок становится $count';
  }

  @override
  String get examRuleFreeOrder => 'Отвечать можно в любом порядке';

  @override
  String get examRuleNoFeedback =>
      'Правильные ответы показываются после экзамена';

  @override
  String get examRuleUnanswered => 'Вопросы без ответа считаются неверными';

  @override
  String get examConfirmToggle => 'С подтверждением ответа';

  @override
  String get examConfirmToggleHint =>
      'После выбора ответ подтверждается отдельной кнопкой';

  @override
  String get examStart => 'Начать экзамен';

  @override
  String get examNoConfigTitle =>
      'Параметры экзамена для этой категории не утверждены';

  @override
  String get examNoConfigBody =>
      'Симулятор работает только с параметрами, утверждёнными для этой категории. Правила другой категории не используются.';

  @override
  String get examNotEnoughQuestions => 'Недостаточно вопросов для экзамена';

  @override
  String examLegalSource(String source) {
    return 'Источник: $source';
  }

  @override
  String examTimeLeftSemantics(int minutes, int seconds) {
    return 'Осталось: $minutes мин $seconds с';
  }

  @override
  String get examConfirm => 'Подтвердить ответ';

  @override
  String get examNextUnanswered => 'Следующий без ответа';

  @override
  String get examFinish => 'Завершить экзамен';

  @override
  String get examFinishTitle => 'Завершить экзамен?';

  @override
  String examFinishBody(int count) {
    return 'Вопросов без ответа: $count. Они будут засчитаны как неверные.';
  }

  @override
  String get examFinishConfirm => 'Завершить';

  @override
  String examQuestionNavSemantics(int number) {
    return 'Вопрос $number';
  }

  @override
  String examQuestionNavAnswered(int number) {
    return 'Вопрос $number, есть ответ';
  }

  @override
  String get examPassed => 'Экзамен сдан';

  @override
  String get examFailed => 'Экзамен не сдан';

  @override
  String examResultLine(int correct, int total, int min) {
    return 'Верно $correct из $total · нужно: $min';
  }

  @override
  String get examTimeUp => 'Время вышло';

  @override
  String examStoppedByMistakes(int count) {
    return 'Экзамен остановлен, ошибок: $count';
  }

  @override
  String get examUnanswered => 'Без ответа';

  @override
  String examTimeUsed(String time) {
    return 'Затрачено: $time';
  }

  @override
  String get examPerQuestion => 'Результат по вопросам';

  @override
  String get examWrongTitle => 'Вопросы с ошибками';

  @override
  String get examSimulationNote =>
      'Это тренировочный результат, а не результат официального экзамена.';

  @override
  String get examReviewAnswers => 'Посмотреть ответы';

  @override
  String get examHistoryTitle => 'История экзаменов';

  @override
  String get examHistoryEmpty => 'Экзаменов пока не было';

  @override
  String get statsTabOverview => 'Общее';

  @override
  String get statsTabTopics => 'Темы';

  @override
  String get statsTabTrend => 'Динамика';

  @override
  String get statsAccuracy => 'Точность';

  @override
  String statsExamsPassed(int passed, int total) {
    return 'Экзамены: сдано $passed из $total';
  }

  @override
  String statsDistinct(int count) {
    return 'Отвечено на разные вопросы: $count';
  }

  @override
  String get readinessEstimateLabel =>
      'Учебная оценка — не гарантия сдачи экзамена';

  @override
  String get statsDailyAccuracy => 'Точность по дням';

  @override
  String get statsTopicNoData => 'Пока нет ответов';

  @override
  String get learnSmartSection => 'Умное обучение';

  @override
  String get learnPlan => 'Учебный план';

  @override
  String get learnPlanDesc => 'Личный план на 14 дней';

  @override
  String get learnReview => 'Ежедневное повторение';

  @override
  String learnReviewDesc(int count) {
    return 'Пора повторить вопросов: $count';
  }

  @override
  String get learnReviewNone => 'Сегодня нечего повторять';

  @override
  String get learnSmart => 'Умная тренировка';

  @override
  String get learnSmartDesc => '20 вопросов с упором на слабые темы';

  @override
  String get learnQuick => 'Тренировка на 5 минут';

  @override
  String get learnQuickDesc => '8 вопросов — для короткого перерыва';

  @override
  String get learnRepeated => 'Сложные вопросы';

  @override
  String learnRepeatedDesc(int count) {
    return 'Повторные ошибки в вопросах: $count';
  }

  @override
  String get learnRepeatedNone => 'Пока нет вопросов с повторными ошибками';

  @override
  String get learnPlacement => 'Стартовый тест';

  @override
  String get learnPlacementDesc =>
      '10 быстрых вопросов, чтобы определить ваш уровень';

  @override
  String get placementTime => '~ 5 минут';

  @override
  String get placementCount => '10 вопросов';

  @override
  String get placementOutcome => 'Личный план по результатам';

  @override
  String get placementStart => 'Начать тест';

  @override
  String get placementLater => 'Позже';

  @override
  String get planTitle => 'Учебный план';

  @override
  String get planSetupTitle => 'Составим личный план';

  @override
  String get planSetupBody =>
      'План обновляется каждый день по вашим результатам. Пропущенный день не наказывается — план просто перестраивается.';

  @override
  String get planExamDate => 'Дата экзамена (необязательно)';

  @override
  String get planExamDateNone => 'Не указана';

  @override
  String get planPickDate => 'Выбрать дату';

  @override
  String get planClearDate => 'Убрать';

  @override
  String get planDailyTime => 'Сколько времени в день?';

  @override
  String planMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String get planCreate => 'Составить план';

  @override
  String planDayOf(int day, int total) {
    return 'День $day из $total';
  }

  @override
  String get planToday => 'Сегодня';

  @override
  String get planUpcoming => 'Следующие дни';

  @override
  String planDayLabel(int day) {
    return 'День $day';
  }

  @override
  String get planTaskDone => 'Выполнено';

  @override
  String get planTaskStart => 'Начать';

  @override
  String get planAllDoneToday =>
      'Задания на сегодня выполнены! Продолжим завтра.';

  @override
  String get planEnded => 'План завершён. Можно составить новый.';

  @override
  String get planReset => 'Составить план заново';

  @override
  String get planWhy => 'Почему?';

  @override
  String taskReview(int count) {
    return 'Повторение: $count вопр.';
  }

  @override
  String taskMistakes(int count) {
    return 'Сложные вопросы: $count';
  }

  @override
  String taskTopic(String topic, int count) {
    return '$topic: $count вопр.';
  }

  @override
  String get taskMock => 'Симуляция экзамена';

  @override
  String taskMinutes(int minutes) {
    return '~$minutes мин';
  }

  @override
  String reasonDueReview(int count) {
    return 'Пора повторить вопросов: $count — так они закрепятся в памяти.';
  }

  @override
  String reasonWeakTopic(String topic, int mastery, int wrong) {
    return 'Освоение темы «$topic» — $mastery%. На этой неделе ошибок: $wrong.';
  }

  @override
  String reasonWeakTopicNoWrong(String topic, int mastery) {
    return 'Освоение темы «$topic» пока $mastery%.';
  }

  @override
  String reasonRepeatedMistake(int count) {
    return 'Вопросов с повторными ошибками: $count.';
  }

  @override
  String reasonNotStartedTopic(String topic) {
    return 'Тему «$topic» вы ещё не начинали.';
  }

  @override
  String reasonMaintainTopic(String topic, int mastery) {
    return 'Тема «$topic» хорошо освоена ($mastery%) — поддерживаем знания.';
  }

  @override
  String get reasonMockExamDue =>
      'Раз в 4 дня проверяйте себя в условиях экзамена.';

  @override
  String reasonExamDateNear(int days) {
    return 'До экзамена $days дн. — итоговая проверка.';
  }

  @override
  String get dailyTaskCreatePlan => 'Составьте личный учебный план';

  @override
  String get dailyTaskCreatePlanDesc =>
      'План на 14 дней · несколько минут в день';

  @override
  String dailyTaskStartSemantics(String task) {
    return 'Начать задание: $task';
  }

  @override
  String readinessNeedAnswers(int count, int current) {
    return 'Для оценки нужно не меньше $count ответов (сейчас $current)';
  }

  @override
  String get readinessNeedExam =>
      'Для оценки пройдите хотя бы одну симуляцию экзамена';

  @override
  String readinessRange(int low, int high) {
    return 'Диапазон оценки: $low–$high%';
  }

  @override
  String get profilePlanEntry => 'Учебный план';

  @override
  String get learningSection => 'Темы и материалы';

  @override
  String get accountSection => 'Аккаунт';

  @override
  String get accountSignIn => 'Войти';

  @override
  String get syncNow => 'Синхронизировать';

  @override
  String get syncNever => 'Ещё не синхронизировано';

  @override
  String syncLastAt(String time) {
    return 'Последняя синхронизация: $time';
  }

  @override
  String get syncRunning => 'Синхронизация…';

  @override
  String get syncFailed => 'Не удалось синхронизировать. Проверьте интернет.';

  @override
  String get signOut => 'Выйти из аккаунта';

  @override
  String get signOutConfirmTitle => 'Выйти из аккаунта?';

  @override
  String get signOutConfirmBody =>
      'Результаты на этом устройстве не удалятся. После повторного входа синхронизация продолжится.';

  @override
  String get cancelAction => 'Отмена';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountTitle => 'Удалить аккаунт?';

  @override
  String get deleteAccountBody =>
      'Аккаунт и все результаты на сервере будут полностью удалены через 7 дней. В течение этого срока можно войти снова и отменить удаление. Для подтверждения откроется Telegram.';

  @override
  String get deleteAccountConfirmTelegram => 'Подтвердить в Telegram';

  @override
  String get deleteAccountConfirm => 'Удалить';

  @override
  String deleteAccountDone(String date) {
    return 'Аккаунт будет удалён $date.';
  }

  @override
  String get signInTitle => 'Вход в аккаунт';

  @override
  String get signInSubtitle =>
      'Войдите через Telegram в одно касание. Результаты будут сохраняться на всех ваших устройствах.';

  @override
  String get signInWithTelegram => 'Войти через Telegram';

  @override
  String get signInTelegramNote =>
      'Telegram подтвердит вход и предложит поделиться номером. SMS-код не нужен.';

  @override
  String get signedInMessage => 'Вы вошли в аккаунт';

  @override
  String get errRateLimited => 'Слишком много попыток. Повторите чуть позже.';

  @override
  String get errLoginFailed =>
      'Вход через Telegram не подтверждён. Попробуйте ещё раз.';

  @override
  String get errLoginCancelled => 'Вход отменён.';

  @override
  String get errTelegramUnavailable => 'Вход через Telegram сейчас недоступен.';

  @override
  String get errNetwork =>
      'Не удалось подключиться к серверу. Проверьте интернет.';

  @override
  String get errServer => 'Произошла ошибка. Попробуйте позже.';

  @override
  String get learnMarathon => 'Марафон';

  @override
  String get learnMarathonDesc => 'Все вопросы подряд';

  @override
  String get learnSaved => 'Сохранённые вопросы';

  @override
  String get learnSavedDesc => 'Вопросы, которые вы отметили';

  @override
  String get learnKeywords => 'Ключевые слова';

  @override
  String get learnKeywordsDesc => 'Легко запомнить числа и правила';

  @override
  String get keywordsTitle => 'Ключевые слова';

  @override
  String get keywordsAll => 'Все';

  @override
  String keywordsProgress(int known, int total) {
    return 'Выучено: $known из $total';
  }

  @override
  String get keywordsStart => 'Начать запоминание';

  @override
  String get keywordsRepeatAll => 'Повторить все';

  @override
  String get keywordsKnown => 'Выучено';

  @override
  String keywordsClause(String numbers) {
    return 'ПДД, п. $numbers';
  }

  @override
  String keywordsAnnex(String numbers) {
    return 'ПДД, прил. $numbers';
  }

  @override
  String keywordsReviewNote(String date) {
    return 'Сверено с текстом правил дорожного движения (редакция $date). Инструктор ещё не проверял';
  }

  @override
  String get keywordsDrillTitle => 'Запоминание';

  @override
  String get keywordsRecallHint => 'Вспомните ключ, потом откройте ответ';

  @override
  String get keywordsReveal => 'Показать ответ';

  @override
  String get keywordsAgain => 'Повторить ещё';

  @override
  String get keywordsRemembered => 'Вспомнил(а)';

  @override
  String get keywordsDoneTitle => 'Отлично!';

  @override
  String keywordsDoneBody(int count) {
    return 'Вы вспомнили ключевые слова: $count. Повторите их завтра ещё раз.';
  }

  @override
  String get topicLengthTitle => 'Сколько вопросов решать?';

  @override
  String topicLengthCount(int count) {
    return 'Вопросов: $count';
  }

  @override
  String topicLengthAll(int count) {
    return 'Все ($count)';
  }

  @override
  String get savedTitle => 'Сохранённые вопросы';

  @override
  String get savedEmptyTitle => 'Нет сохранённых вопросов';

  @override
  String get savedEmptyBody =>
      'Нажмите значок закладки во время теста, и вопрос появится здесь.';

  @override
  String savedStart(int count) {
    return 'Начать тренировку ($count)';
  }

  @override
  String get savedAdd => 'Сохранить вопрос';

  @override
  String get savedRemove => 'Убрать из сохранённых';

  @override
  String get marathonTitle => 'Марафон';

  @override
  String marathonProgress(int done, int total) {
    return 'Решено $done из $total';
  }

  @override
  String marathonScore(int correct, int answered) {
    return 'Верных ответов: $correct из $answered';
  }

  @override
  String marathonHint(int count) {
    return 'Каждый вопрос встретится один раз, до $count вопросов за этап. Можно остановиться в любой момент и продолжить позже.';
  }

  @override
  String get marathonStart => 'Начать марафон';

  @override
  String get marathonContinue => 'Продолжить';

  @override
  String get marathonFinished => 'Марафон завершён!';

  @override
  String get marathonRestart => 'Начать заново';

  @override
  String get marathonRestartTitle => 'Начать марафон заново?';

  @override
  String get marathonRestartBody =>
      'Счёт марафона начнётся с нуля. Ваши ответы останутся в статистике.';

  @override
  String get searchTitle => 'Поиск';

  @override
  String get searchHint => 'Вопрос или знак…';

  @override
  String get searchClear => 'Очистить';

  @override
  String get searchIntro =>
      'Пишите на узбекском (латиница или кириллица) или русском. Поиск работает без интернета.';

  @override
  String get searchNothingTitle => 'Ничего не найдено';

  @override
  String get searchNothingBody =>
      'Попробуйте другое слово или запрос покороче.';

  @override
  String get searchQuestions => 'Вопросы';

  @override
  String get quizOtherOptions => 'Почему другие варианты неверны';

  @override
  String get questionSourceAction => 'Источник и правило';

  @override
  String get questionSourceTitle => 'Источник вопроса';

  @override
  String get questionSourceOrigin => 'Происхождение';

  @override
  String get questionSourceRules => 'Правило';

  @override
  String questionSourceRule(String document, String version, String clause) {
    return '$document ($version), п. $clause';
  }

  @override
  String get questionSourceCode => 'Код вопроса';

  @override
  String get questionReviewTitle => 'Проверка';

  @override
  String get questionReviewInstructor =>
      'Проверен квалифицированным инструктором';

  @override
  String get questionReviewRulesText =>
      'Сверен с текстом правил дорожного движения. Инструктор не проверял';

  @override
  String get questionReviewNone => 'Ещё не проверен';

  @override
  String get questionImageUndescribed => 'Рисунок к вопросу, описания пока нет';

  @override
  String get sourceKindOfficial => 'Официальный источник';

  @override
  String get sourceKindPartner => 'По лицензии партнёра';

  @override
  String get sourceKindInHouse => 'Составлено авторами PravaGO';

  @override
  String get sourceKindSynthetic => 'Только для тестирования';

  @override
  String updateVersion(int version) {
    return 'База вопросов: версия $version';
  }

  @override
  String get updateNoContent => 'База вопросов не загружена';

  @override
  String get updateCheck => 'Проверить обновления';

  @override
  String get updateChecking => 'Проверяем…';

  @override
  String get updateDownload => 'Загрузить';

  @override
  String get updateUpToDate => 'У вас последняя версия базы вопросов.';

  @override
  String get updateNothingYet => 'Пока нет материалов для загрузки.';

  @override
  String get updateReady =>
      'Новые вопросы загружены и появятся после перезапуска приложения.';

  @override
  String get updateInstalled => 'База вопросов загружена.';

  @override
  String get updateFailed => 'Не удалось обновить. Попробуйте позже.';

  @override
  String get updateLargeTitle => 'Большое обновление';

  @override
  String updateLargeBody(int megabytes) {
    return 'Размер около $megabytes МБ. Лучше загружать через Wi-Fi.';
  }

  @override
  String get animationLabel => 'Анимация порядка движения';

  @override
  String get animationPlay => 'Продолжить';

  @override
  String get animationPause => 'Пауза';

  @override
  String get animationReplay => 'Посмотреть ещё раз';

  @override
  String get animationTimeline => 'Время анимации';

  @override
  String get animationShowOriginal => 'Исходный рисунок';

  @override
  String get animationShow => 'Анимация';

  @override
  String animationStep(int step, int total, String who) {
    return '$step / $total · $who';
  }

  @override
  String get sceneActorSedan => 'Красный автомобиль';

  @override
  String get sceneActorBlue => 'Синий автомобиль';

  @override
  String get sceneActorWhite => 'Белый автомобиль';

  @override
  String get sceneActorBlack => 'Чёрный автомобиль';

  @override
  String get sceneActorGreen => 'Зелёный автомобиль';

  @override
  String get sceneActorYellow => 'Жёлтый автомобиль';

  @override
  String get sceneActorViolet => 'Фиолетовый автомобиль';

  @override
  String get sceneActorMoto => 'Мотоцикл';

  @override
  String get sceneActorTruck => 'Грузовик';

  @override
  String get sceneActorBus => 'Автобус';

  @override
  String get sceneActorTram => 'Трамвай';

  @override
  String get sceneActorAmbulance => 'Скорая помощь';

  @override
  String get sceneActorPerson => 'Пешеход';

  @override
  String get sceneActorCycle => 'Велосипедист';

  @override
  String get scenePhaseWhiteApproaches =>
      'Белый автомобиль подъезжает к стоп-линии';

  @override
  String get scenePhaseWaitRedAmber => 'Красный и жёлтый · Ждём';

  @override
  String get scenePhaseWaitRed => 'Красный сигнал · Ждём';

  @override
  String get scenePhaseCheckBothSignals =>
      'Проверьте светофоры обоих направлений';

  @override
  String get scenePhasePedestrianWaits =>
      'Пешеход · Ждёт на разделительной линии';

  @override
  String get scenePhaseExitBlocked => 'Выезд занят · Ждём';

  @override
  String get sceneRouteStraight => 'Прямо';

  @override
  String get sceneRouteLeft => 'Налево';

  @override
  String get sceneRouteRight => 'Направо';

  @override
  String get sceneRouteUturn => 'Разворот';

  @override
  String get sceneRouteRoad1 => '1-я дорога';

  @override
  String get sceneRouteRoad2 => '2-я дорога';

  @override
  String get sceneRouteLaneRight => 'Правая полоса';

  @override
  String get sceneRouteLaneMiddle => 'Средняя полоса';

  @override
  String get sceneRouteLaneLeft => 'Левая полоса';

  @override
  String get lockedTitle => 'Войдите в аккаунт';

  @override
  String lockedBody(int topics, int tickets) {
    return 'Без аккаунта открыты первые темы ($topics) и билеты ($tickets). Остальные разделы откроются после входа через Профиль. Ваши результаты сохранятся.';
  }

  @override
  String get lockedAction => 'Перейти в Профиль';

  @override
  String get lockedLabel => 'Нужен вход в аккаунт';

  @override
  String lockedSemantics(String title) {
    return '$title, нужен вход в аккаунт';
  }

  @override
  String profileGuestLimitedHint(int topics, int tickets) {
    return 'Сейчас открыты темы ($topics) и билеты ($tickets). Войдите в аккаунт, чтобы открыть все разделы и сохранять результаты на других устройствах.';
  }

  @override
  String get duelTitle => 'Дуэль';

  @override
  String get duelEntryDesc => 'Сразитесь с другим учеником и поднимите рейтинг';

  @override
  String get duelSignInTitle => 'Для рейтинговой дуэли нужен аккаунт';

  @override
  String get duelSignInBody =>
      'Рейтинг привязан к аккаунту. Другие игроки не видят ни имени, ни номера, только псевдоним.';

  @override
  String get duelRating => 'Рейтинг';

  @override
  String get duelProvisional =>
      'Предварительный рейтинг: первые 10 дуэлей меняется быстрее';

  @override
  String duelRank(int rank) {
    return '$rank-е место';
  }

  @override
  String get duelWins => 'Победы';

  @override
  String get duelDraws => 'Ничьи';

  @override
  String get duelLosses => 'Поражения';

  @override
  String get duelChangeNickname => 'Выбрать другой псевдоним';

  @override
  String get duelStart => 'Найти соперника';

  @override
  String get duelContinue => 'Продолжить дуэль';

  @override
  String get duelRules =>
      'Вам обоим даются одинаковые 10 вопросов и 5 минут. Побеждает тот, у кого больше верных ответов, при равенстве тот, кто быстрее.';

  @override
  String get duelHistory => 'Последние дуэли';

  @override
  String get duelHistoryEmpty => 'Вы ещё не играли.';

  @override
  String get duelLeaderboard => 'Таблица рейтинга';

  @override
  String duelLeaderboardEmpty(int count) {
    return 'Чтобы попасть в таблицу, нужно сыграть не менее $count рейтинговых дуэлей. Пока здесь никого нет.';
  }

  @override
  String duelLeaderboardNotYet(int count) {
    return 'Осталось сыграть рейтинговых дуэлей, чтобы попасть в таблицу: $count.';
  }

  @override
  String duelGames(int count) {
    return 'Дуэлей: $count';
  }

  @override
  String get duelSearching => 'Ищем соперника';

  @override
  String get duelSearchingBody => 'Подбираем игрока с близким рейтингом.';

  @override
  String get duelNobody =>
      'Сейчас соперника нет. Ответьте на вопросы сразу: в течение 48 часов соперник получит те же вопросы, и тогда появится результат.';

  @override
  String get duelPlayNow => 'Играть сейчас';

  @override
  String get duelYou => 'Вы';

  @override
  String get duelOpponent => 'Соперник';

  @override
  String get duelOpponentUnknown => 'Ждём соперника';

  @override
  String get duelOpponentDeleted => 'Удалённый аккаунт';

  @override
  String duelStartsIn(int seconds) {
    return 'Начало через $seconds с';
  }

  @override
  String duelTimeLeft(String time) {
    return 'Осталось времени: $time';
  }

  @override
  String duelScoreSemantics(String name, int answered, int correct) {
    return '$name: ответов $answered, верных $correct';
  }

  @override
  String get duelReconnecting =>
      'Связь прервалась, подключаемся снова. Время идёт.';

  @override
  String get duelWaitLive => 'Соперник ещё отвечает';

  @override
  String get duelWaitOpen => 'Ваши ответы сохранены';

  @override
  String get duelWaitOpenBody =>
      'Если соперник найдётся в течение 48 часов, результат появится в списке дуэлей. Если нет, рейтинг не изменится.';

  @override
  String get duelWin => 'Победа!';

  @override
  String get duelDraw => 'Ничья';

  @override
  String get duelLoss => 'На этот раз победил соперник';

  @override
  String get duelExpired => 'Соперник не нашёлся, рейтинг не изменился';

  @override
  String get duelNotRatedFast =>
      'Ответы были слишком быстрыми, поэтому дуэль не учтена в рейтинге.';

  @override
  String get duelNotRated => 'Эта дуэль не учтена в рейтинге.';

  @override
  String get duelOpponentResigned => 'Соперник сдался';

  @override
  String duelRatingChange(int before, int after) {
    return 'Рейтинг: $before → $after';
  }

  @override
  String get duelReview => 'Вопросы';

  @override
  String get duelAgain => 'Ещё дуэль';

  @override
  String get duelLeaveTitle => 'Сдаться?';

  @override
  String get duelLeaveBody =>
      'Если выйти сейчас, дуэль будет проиграна и рейтинг снизится.';

  @override
  String get duelLeaveAloneBody =>
      'Если выйти сейчас, уже данные ответы станут окончательным результатом.';

  @override
  String get duelLeaveConfirm => 'Выйти';

  @override
  String get duelErrTooMany =>
      '5 ваших дуэлей уже ждут соперника. Сначала должна завершиться одна из них.';

  @override
  String get duelErrContent =>
      'Ваш набор вопросов не подходит серверу. Проверьте обновление в разделе «Профиль».';

  @override
  String get duelRetry => 'Повторить';

  @override
  String get duelBotPlay => 'Играть с ботом';

  @override
  String get duelBotPick => 'Выберите уровень бота';

  @override
  String get duelBotNote =>
      'Бот — компьютерный соперник. Интернет не нужен, рейтинг не меняется.';

  @override
  String get duelBotEasy => 'Лёгкий';

  @override
  String get duelBotMedium => 'Средний';

  @override
  String get duelBotHard => 'Сложный';

  @override
  String duelBotName(String level) {
    return 'Бот · $level';
  }

  @override
  String get duelLeaveBotBody =>
      'Если выйти сейчас, победа достанется боту. Рейтинг не изменится.';

  @override
  String get duelNotRatedBot => 'Дуэль с ботом не меняет рейтинг.';
}
