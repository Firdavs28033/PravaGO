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
  String get foundationNoticeTitle => 'Приложение в разработке';

  @override
  String get foundationNoticeBody =>
      'Тесты, билеты и симулятор экзамена откроются после подключения проверенного контента.';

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
  String get profileGuestHint =>
      'Создание аккаунта появится на следующем этапе. Сейчас данные хранятся только на этом устройстве.';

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
      'Проверенный пакет материалов не найден. Он появится в одном из следующих обновлений.';

  @override
  String get contentExpiredBanner =>
      'Материалы могли устареть. Они обновятся, когда появится интернет.';

  @override
  String get syntheticContentNote =>
      'Тестовые материалы: это не настоящие экзаменационные вопросы';

  @override
  String get examIntroTitle => 'Симулятор экзамена';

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
  String get examUnanswered => 'Без ответа';

  @override
  String examTimeUsed(String time) {
    return 'Затрачено: $time';
  }

  @override
  String get examPerQuestion => 'Результат по вопросам';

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
  String readinessNeedMore(int count) {
    return 'Для оценки ответьте хотя бы на $count разных вопросов';
  }

  @override
  String get statsDailyAccuracy => 'Точность по дням';

  @override
  String get statsTopicNoData => 'Пока нет ответов';
}
