// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Uzbek (`uz`).
class AppLocalizationsUz extends AppLocalizations {
  AppLocalizationsUz([String locale = 'uz']) : super(locale);

  @override
  String get appName => 'PravaGO';

  @override
  String get appTagline => 'AI yordamida haydovchilik imtihoniga tayyorlaning';

  @override
  String get continueAction => 'Davom etish';

  @override
  String get nextAction => 'Keyingi';

  @override
  String get backAction => 'Orqaga';

  @override
  String get closeAction => 'Yopish';

  @override
  String get skipAction => 'Oʻtkazib yuborish';

  @override
  String get startAction => 'Boshlash';

  @override
  String get soonBadge => 'Tez kunda';

  @override
  String get syntheticBadge => 'SINTETIK';

  @override
  String featureSoonSemantics(String feature) {
    return '$feature. Tez kunda mavjud boʻladi';
  }

  @override
  String get languageTitle => 'Tilni tanlang';

  @override
  String get languageSubtitle =>
      'Ilova tilini keyinroq Profil boʻlimida oʻzgartirishingiz mumkin.';

  @override
  String get languageUzLatin => 'Oʻzbekcha (lotin)';

  @override
  String get languageUzCyrillic => 'Ўзбекча (кирилл)';

  @override
  String get languageRussian => 'Русский';

  @override
  String get onboardingTitle1 => 'Haydovchilik sari birinchi qadam!';

  @override
  String get onboardingBody1 =>
      'Yoʻl harakati qoidalarini oʻrganing, testlar ishlang va imtihonga ishonch bilan tayyorlaning.';

  @override
  String get onboardingTitle2 => 'Vaziyatni koʻrib tushuning';

  @override
  String get onboardingBody2 =>
      'Interaktiv chorrahalar murakkab qoidalarni chizma va harakat orqali tushuntiradi.';

  @override
  String get onboardingTitle3 => 'Sizga moslashgan reja';

  @override
  String get onboardingBody3 =>
      'Xatolaringiz tahlil qilinadi va mashgʻulotlar zaif mavzularingizga yoʻnaltiriladi.';

  @override
  String get onboardingSoonNote =>
      'Bu imkoniyat keyingi bosqichlarda qoʻshiladi.';

  @override
  String onboardingPageSemantics(int current, int total) {
    return '$current-sahifa, jami $total';
  }

  @override
  String get categoryTitle => 'Toifani tanlang';

  @override
  String get categorySubtitle =>
      'Tayyorgarlik rejasi tanlangan haydovchilik guvohnomasi toifasiga moslanadi.';

  @override
  String get categoryB => 'B toifasi';

  @override
  String get categoryBDesc => 'Yengil avtomobil';

  @override
  String get categoryA1 => 'A1 toifasi';

  @override
  String get categoryA1Desc => 'Yengil mototsikl';

  @override
  String get categoryMoreSoon =>
      'Boshqa toifalar imtihon parametrlari tasdiqlangach qoʻshiladi.';

  @override
  String get navHome => 'Bosh sahifa';

  @override
  String get navLearn => 'Oʻqish';

  @override
  String get navStats => 'Statistika';

  @override
  String get navProfile => 'Profil';

  @override
  String get homeGreeting => 'Xush kelibsiz!';

  @override
  String homeCategoryLine(String category) {
    return '$category toifasi boʻyicha tayyorgarlik';
  }

  @override
  String get homeNoCategory => 'Toifa tanlanmagan';

  @override
  String get readinessTitle => 'Imtihonga tayyorgarlik';

  @override
  String get readinessNotYet => 'Hali baholanmagan';

  @override
  String get readinessExplain =>
      'Bu oʻquv koʻrsatkichi testlarni ishlaganingizdan soʻng hisoblanadi. U rasmiy imtihon natijasini kafolatlamaydi.';

  @override
  String get featureTests => 'Testlar';

  @override
  String get featureTestsDesc => 'Mavzular boʻyicha';

  @override
  String get featureTickets => 'Biletlar';

  @override
  String get featureTicketsDesc => 'Bilet boʻyicha mashq';

  @override
  String get featureExam => 'Imtihon';

  @override
  String get featureExamDesc => 'Simulyator';

  @override
  String get featureMentor => 'AI instruktor';

  @override
  String get featureMentorDesc => 'Savol va tushuntirish';

  @override
  String get dailyTaskTitle => 'Bugungi vazifa';

  @override
  String get dailyTaskEmpty =>
      'Kunlik vazifalar oʻquv rejangiz tuzilgach shu yerda paydo boʻladi.';

  @override
  String get homeOverallProgress => 'Umumiy progress';

  @override
  String get learnTitle => 'Oʻqish';

  @override
  String get learnSubtitle => 'Mavzular, yoʻl belgilari va interaktiv mashqlar';

  @override
  String get learnTopics => 'Mavzular boʻyicha testlar';

  @override
  String get learnTopicsDesc => 'Har bir qoida boʻlimi alohida';

  @override
  String get learnSigns => 'Yoʻl belgilari';

  @override
  String get learnSignsDesc => 'Belgilar ensiklopediyasi';

  @override
  String get learnTrafficLab => 'Interaktiv chorrahalar';

  @override
  String get learnTrafficLabDesc => 'Traffic Lab: navbatni oʻzingiz aniqlang';

  @override
  String get learnJourney => 'Oʻquv yoʻli';

  @override
  String get learnJourneyDesc => 'Bosqichma-bosqich reja';

  @override
  String get learnMistakes => 'Xatolar ustida ishlash';

  @override
  String get learnMistakesDesc => 'Takrorlash aqlli jadval asosida';

  @override
  String get learnExam => 'Imtihon simulyatori';

  @override
  String get learnExamDesc => 'Imtihon formatidagi mashq';

  @override
  String get statsTitle => 'Mening natijalarim';

  @override
  String get statsEmptyTitle => 'Hali natijalar yoʻq';

  @override
  String get statsEmptyBody =>
      'Birinchi testni ishlaganingizdan soʻng statistikangiz shu yerda koʻrinadi.';

  @override
  String get statsAnswered => 'Jami savol';

  @override
  String get statsCorrect => 'Toʻgʻri';

  @override
  String get statsWrong => 'Xato';

  @override
  String get statsWeekly => 'Haftalik faollik';

  @override
  String get statsReadiness => 'Tayyorgarlik darajasi';

  @override
  String get dayMon => 'Du';

  @override
  String get dayTue => 'Se';

  @override
  String get dayWed => 'Ch';

  @override
  String get dayThu => 'Pa';

  @override
  String get dayFri => 'Ju';

  @override
  String get daySat => 'Sh';

  @override
  String get daySun => 'Ya';

  @override
  String get profileTitle => 'Profil';

  @override
  String get profileGuest => 'Mehmon';

  @override
  String get profileTelegramAccount => 'Telegram hisobi';

  @override
  String get profileGuestHint =>
      'Natijalaringiz hozircha faqat shu qurilmada. Hisobga kirsangiz, ular boshqa qurilmalarda ham saqlanadi.';

  @override
  String get settingsSection => 'Sozlamalar';

  @override
  String get settingsLanguage => 'Til';

  @override
  String get settingsTheme => 'Koʻrinish';

  @override
  String get themeSystem => 'Tizim boʻyicha';

  @override
  String get themeLight => 'Yorugʻ';

  @override
  String get themeDark => 'Qorongʻi';

  @override
  String get settingsReducedMotion => 'Animatsiyalarni kamaytirish';

  @override
  String get settingsReducedMotionHint =>
      'Kuchsiz qurilmalar va qulaylik uchun';

  @override
  String get settingsHaptics => 'Tebranish';

  @override
  String get settingsHapticsHint =>
      'Mashqda toʻgʻri javobdan keyin yengil tebranish';

  @override
  String get resetProgress => 'Progressni tozalash';

  @override
  String get resetProgressHint => 'Javoblar, imtihonlar va oʻquv rejasi';

  @override
  String get resetProgressTitle => 'Progress tozalansinmi?';

  @override
  String get resetProgressBody =>
      'Barcha javoblar, imtihon natijalari va oʻquv rejasi shu qurilmadan oʻchiriladi. Saqlangan savollar va sozlamalar qoladi. Buni ortga qaytarib boʻlmaydi.';

  @override
  String get resetProgressBodyAccount =>
      'Barcha javoblar, imtihon natijalari va oʻquv rejasi hisobingizdan va barcha qurilmalaringizdan oʻchiriladi. Saqlangan savollar va sozlamalar qoladi. Buni ortga qaytarib boʻlmaydi.';

  @override
  String get resetProgressConfirm => 'Tozalash';

  @override
  String get resetProgressDone => 'Progress tozalandi';

  @override
  String get settingsCategory => 'Toifa';

  @override
  String get premiumTitle => 'PravaGO Premium';

  @override
  String get premiumBody => 'Toʻliq imkoniyatlar keyingi bosqichlarda';

  @override
  String get aboutSection => 'Ilova haqida';

  @override
  String versionLabel(String version) {
    return 'Versiya $version';
  }

  @override
  String environmentLabel(String flavor) {
    return 'Muhit: $flavor';
  }

  @override
  String get devGalleryEntry => 'Komponentlar galereyasi';

  @override
  String get devGalleryEntryHint => 'Faqat ishlab chiquvchilar uchun';

  @override
  String get devGalleryBanner =>
      'Bu sahifadagi barcha maʼlumotlar sintetik va faqat dizaynni koʻrish uchun.';

  @override
  String get galleryQuestion => 'Savol kartasi';

  @override
  String get galleryReadiness => 'Tayyorgarlik indikatori';

  @override
  String get galleryDailyTask => 'Kunlik vazifa';

  @override
  String get galleryTopics => 'Mavzu kartalari';

  @override
  String get galleryChart => 'Progress grafigi';

  @override
  String get galleryPremium => 'Premium karta';

  @override
  String get galleryMentor => 'AI Mentor';

  @override
  String get galleryTrafficLab => 'Traffic Lab';

  @override
  String get galleryJourney => 'Oʻquv yoʻli (Journey)';

  @override
  String get checkAction => 'Tekshirish';

  @override
  String get answerCorrect => 'Toʻgʻri javob';

  @override
  String get answerWrong => 'Notoʻgʻri javob';

  @override
  String get premiumCta => 'Premiumga oʻtish';

  @override
  String get mentorInputHint => 'Savolingizni yozing…';

  @override
  String get learnTickets => 'Biletlar';

  @override
  String get learnTicketsDesc => 'Imtihon formatidagi 20 savollik toʻplamlar';

  @override
  String get topicsTitle => 'Mavzular';

  @override
  String topicQuestionCount(int count) {
    return '$count ta savol';
  }

  @override
  String topicProgressLabel(int correct, int total) {
    return '$correct / $total toʻgʻri';
  }

  @override
  String get ticketsTitle => 'Biletlar';

  @override
  String ticketBestScore(int score, int total) {
    return 'Eng yaxshi natija: $score / $total';
  }

  @override
  String get ticketNotStarted => 'Hali yechilmagan';

  @override
  String get mistakesTitle => 'Xatolar ustida ishlash';

  @override
  String get mistakesEmptyTitle => 'Hozircha xato yoʻq';

  @override
  String get mistakesEmptyBody =>
      'Testlarni yechishda davom eting. Xato qilgan savollaringiz shu yerda toʻplanadi.';

  @override
  String mistakesCount(int count) {
    return 'Takrorlash kerak: $count ta savol';
  }

  @override
  String get mistakesStart => 'Xatolarni takrorlash';

  @override
  String get mistakesHint =>
      'Toʻgʻri javob bergan savollaringiz roʻyxatdan avtomatik chiqadi.';

  @override
  String get signsTitle => 'Yoʻl belgilari';

  @override
  String get signGroupWarning => 'Ogohlantiruvchi belgilar';

  @override
  String get signGroupPriority => 'Imtiyoz belgilari';

  @override
  String get signGroupProhibitory => 'Taqiqlovchi belgilar';

  @override
  String get signGroupMandatory => 'Buyuruvchi belgilar';

  @override
  String get signGroupInformation => 'Axborot belgilari';

  @override
  String get signGroupService => 'Servis belgilari';

  @override
  String get signGroupOther => 'Boshqa belgilar';

  @override
  String get signGroupAdditional => 'Qoʻshimcha axborot belgilari';

  @override
  String get signsSearchHint => 'Belgi nomi yoki raqami';

  @override
  String get signsEmptyTitle => 'Belgilar hali yoʻq';

  @override
  String get signsEmptyBody =>
      'Ular yangi savollar toʻplami bilan yuklanadi: Profil → Yangilanishni tekshirish.';

  @override
  String quizProgress(int current, int total) {
    return '$current / $total';
  }

  @override
  String quizProgressSemantics(int current, int total) {
    return 'Savol $current, jami $total';
  }

  @override
  String get quizCorrect => 'Toʻgʻri!';

  @override
  String get quizIncorrect => 'Notoʻgʻri';

  @override
  String get quizExplanation => 'Izoh';

  @override
  String get quizWhyIncorrect => 'Nega bu javob notoʻgʻri';

  @override
  String get quizNext => 'Keyingi savol';

  @override
  String get quizFinish => 'Natijani koʻrish';

  @override
  String get quizClose => 'Testni yopish';

  @override
  String get quizLeaveTitle => 'Testdan chiqasizmi?';

  @override
  String get quizLeaveBody =>
      'Bergan javoblaringiz saqlanadi, lekin bu test oxiriga yetmaydi.';

  @override
  String get quizLeaveConfirm => 'Chiqish';

  @override
  String get quizEmpty => 'Bu toʻplamda hozircha savollar yoʻq.';

  @override
  String get resultTitle => 'Natija';

  @override
  String resultScore(int correct, int total) {
    return '$correct / $total';
  }

  @override
  String resultScoreSemantics(int correct, int total) {
    return '$total ta savoldan $correct tasi toʻgʻri';
  }

  @override
  String get resultGreat => 'Ajoyib natija!';

  @override
  String get resultKeepGoing => 'Yaxshi, mashqni davom ettiring';

  @override
  String get resultCorrect => 'Toʻgʻri';

  @override
  String get resultIncorrect => 'Xato';

  @override
  String get resultRetry => 'Qayta yechish';

  @override
  String get resultReviewMistakes => 'Xatolarni takrorlash';

  @override
  String get resultDone => 'Tugatish';

  @override
  String get contentLoading => 'Oʻquv materiallari yuklanmoqda…';

  @override
  String get contentUnavailableTitle => 'Oʻquv materiallari hali yoʻq';

  @override
  String get contentUnavailableBody =>
      'Tasdiqlangan kontent paketi topilmadi. Internetga ulanib, yuklab oling.';

  @override
  String get contentExpiredBanner =>
      'Oʻquv materiallari eskirgan boʻlishi mumkin. Internetga ulanganingizda yangilanadi.';

  @override
  String get syntheticContentNote =>
      'Sinov kontenti: bu haqiqiy imtihon savollari emas';

  @override
  String get unreviewedContentNote =>
      'Savollar yoʻl harakati qoidalari matni bilan solishtirilgan. Instruktor hali tekshirmagan';

  @override
  String get examIntroTitle => 'Imtihon simulyatori';

  @override
  String get examScreenTitle => 'Imtihon';

  @override
  String examRuleQuestions(int count) {
    return '$count ta savol';
  }

  @override
  String examRuleTime(int minutes) {
    return '$minutes daqiqa';
  }

  @override
  String examRulePass(int min) {
    return 'Oʻtish uchun kamida $min ta toʻgʻri javob';
  }

  @override
  String examRuleMistakeLimit(int count) {
    return '$count ta xatodan keyin imtihon avtomatik tugaydi';
  }

  @override
  String get examRuleFreeOrder =>
      'Savollarga istalgan tartibda javob berish mumkin';

  @override
  String get examRuleNoFeedback =>
      'Toʻgʻri javoblar imtihon tugagach koʻrsatiladi';

  @override
  String get examRuleUnanswered =>
      'Javob berilmagan savollar notoʻgʻri hisoblanadi';

  @override
  String get examConfirmToggle => 'Javobni tasdiqlash bilan';

  @override
  String get examConfirmToggleHint =>
      'Variant tanlangach, alohida tugma bilan tasdiqlanadi';

  @override
  String get examStart => 'Imtihonni boshlash';

  @override
  String get examNoConfigTitle =>
      'Bu toifa uchun imtihon parametrlari tasdiqlanmagan';

  @override
  String get examNoConfigBody =>
      'Simulyator faqat shu toifa uchun tasdiqlangan parametrlar bilan ishlaydi. Boshqa toifaning qoidalari ishlatilmaydi.';

  @override
  String get examNotEnoughQuestions => 'Imtihon uchun savollar yetarli emas';

  @override
  String examLegalSource(String source) {
    return 'Manba: $source';
  }

  @override
  String examTimeLeftSemantics(int minutes, int seconds) {
    return 'Qolgan vaqt: $minutes daqiqa $seconds soniya';
  }

  @override
  String get examConfirm => 'Javobni tasdiqlash';

  @override
  String get examNextUnanswered => 'Keyingi javobsiz savol';

  @override
  String get examFinish => 'Imtihonni yakunlash';

  @override
  String get examFinishTitle => 'Imtihonni yakunlaysizmi?';

  @override
  String examFinishBody(int count) {
    return 'Javob berilmagan savollar: $count. Ular notoʻgʻri hisoblanadi.';
  }

  @override
  String get examFinishConfirm => 'Yakunlash';

  @override
  String examQuestionNavSemantics(int number) {
    return '$number-savol';
  }

  @override
  String examQuestionNavAnswered(int number) {
    return '$number-savol, javob berilgan';
  }

  @override
  String get examPassed => 'Imtihondan oʻtdingiz';

  @override
  String get examFailed => 'Imtihondan oʻta olmadingiz';

  @override
  String examResultLine(int correct, int total, int min) {
    return '$correct / $total toʻgʻri · kerak: $min';
  }

  @override
  String get examTimeUp => 'Vaqt tugadi';

  @override
  String examStoppedByMistakes(int count) {
    return '$count ta xato: imtihon toʻxtatildi';
  }

  @override
  String get examUnanswered => 'Javobsiz';

  @override
  String examTimeUsed(String time) {
    return 'Sarflangan vaqt: $time';
  }

  @override
  String get examPerQuestion => 'Savollar boʻyicha natija';

  @override
  String get examWrongTitle => 'Xato savollar';

  @override
  String get examSimulationNote =>
      'Bu mashq natijasi, rasmiy imtihon natijasi emas.';

  @override
  String get examReviewAnswers => 'Javoblarni koʻrish';

  @override
  String get examHistoryTitle => 'Imtihonlar tarixi';

  @override
  String get examHistoryEmpty => 'Hali imtihon topshirilmagan';

  @override
  String get statsTabOverview => 'Umumiy';

  @override
  String get statsTabTopics => 'Mavzular';

  @override
  String get statsTabTrend => 'Dinamika';

  @override
  String get statsAccuracy => 'Aniqlik';

  @override
  String statsExamsPassed(int passed, int total) {
    return 'Imtihonlar: $passed / $total oʻtilgan';
  }

  @override
  String statsDistinct(int count) {
    return '$count ta turli savolga javob berilgan';
  }

  @override
  String get readinessEstimateLabel =>
      'Taxminiy oʻquv bahosi — imtihondan oʻtish kafolati emas';

  @override
  String get statsDailyAccuracy => 'Kunlik aniqlik';

  @override
  String get statsTopicNoData => 'Hali javob yoʻq';

  @override
  String get learnSmartSection => 'Aqlli oʻqish';

  @override
  String get learnPlan => 'Oʻquv rejasi';

  @override
  String get learnPlanDesc => '14 kunlik shaxsiy reja';

  @override
  String get learnReview => 'Kunlik takrorlash';

  @override
  String learnReviewDesc(int count) {
    return '$count ta savolni takrorlash vaqti keldi';
  }

  @override
  String get learnReviewNone => 'Bugun takrorlanadigan savol yoʻq';

  @override
  String get learnSmart => 'Aqlli mashq';

  @override
  String get learnSmartDesc =>
      'Zaif mavzularingizga moslab tanlangan 20 ta savol';

  @override
  String get learnQuick => '5 daqiqalik mashq';

  @override
  String get learnQuickDesc => '8 ta savol — qisqa tanaffus uchun';

  @override
  String get learnRepeated => 'Chalkash savollar';

  @override
  String learnRepeatedDesc(int count) {
    return '$count ta savolda qayta-qayta xato qilgansiz';
  }

  @override
  String get learnRepeatedNone => 'Hozircha chalkash savollar yoʻq';

  @override
  String get learnPlacement => 'Boshlangʻich test';

  @override
  String get learnPlacementDesc =>
      'Bilim darajangizni aniqlash uchun 10 ta tezkor savol';

  @override
  String get placementTime => '~ 5 daqiqa vaqt';

  @override
  String get placementCount => '10 ta savol';

  @override
  String get placementOutcome => 'Natijaga koʻra individual reja';

  @override
  String get placementStart => 'Testni boshlash';

  @override
  String get placementLater => 'Keyinroq';

  @override
  String get planTitle => 'Oʻquv rejasi';

  @override
  String get planSetupTitle => 'Shaxsiy reja tuzamiz';

  @override
  String get planSetupBody =>
      'Reja har kuni natijalaringizga qarab yangilanadi. Oʻtkazib yuborilgan kun jazolanmaydi — reja qayta tuziladi.';

  @override
  String get planExamDate => 'Imtihon sanasi (ixtiyoriy)';

  @override
  String get planExamDateNone => 'Belgilanmagan';

  @override
  String get planPickDate => 'Sanani tanlash';

  @override
  String get planClearDate => 'Olib tashlash';

  @override
  String get planDailyTime => 'Kuniga qancha vaqt ajratasiz?';

  @override
  String planMinutes(int minutes) {
    return '$minutes daqiqa';
  }

  @override
  String get planCreate => 'Rejani tuzish';

  @override
  String planDayOf(int day, int total) {
    return '$day-kun / $total';
  }

  @override
  String get planToday => 'Bugun';

  @override
  String get planUpcoming => 'Keyingi kunlar';

  @override
  String planDayLabel(int day) {
    return '$day-kun';
  }

  @override
  String get planTaskDone => 'Bajarildi';

  @override
  String get planTaskStart => 'Boshlash';

  @override
  String get planAllDoneToday =>
      'Bugungi vazifalar bajarildi! Ertaga davom etamiz.';

  @override
  String get planEnded => 'Reja yakunlandi. Yangi reja tuzishingiz mumkin.';

  @override
  String get planReset => 'Rejani qayta tuzish';

  @override
  String get planWhy => 'Nega?';

  @override
  String taskReview(int count) {
    return 'Takrorlash: $count ta savol';
  }

  @override
  String taskMistakes(int count) {
    return 'Chalkash savollar: $count ta';
  }

  @override
  String taskTopic(String topic, int count) {
    return '$topic: $count ta savol';
  }

  @override
  String get taskMock => 'Imtihon simulyatsiyasi';

  @override
  String taskMinutes(int minutes) {
    return '~$minutes daqiqa';
  }

  @override
  String reasonDueReview(int count) {
    return '$count ta savolni takrorlash vaqti keldi — shunda ular xotirada mustahkamlanadi.';
  }

  @override
  String reasonWeakTopic(String topic, int mastery, int wrong) {
    return '«$topic» mavzusida oʻzlashtirish $mastery%. Shu hafta $wrong marta xato qildingiz.';
  }

  @override
  String reasonWeakTopicNoWrong(String topic, int mastery) {
    return '«$topic» mavzusida oʻzlashtirish hozircha $mastery%.';
  }

  @override
  String reasonRepeatedMistake(int count) {
    return '$count ta savolda bir necha marta xato qilgansiz.';
  }

  @override
  String reasonNotStartedTopic(String topic) {
    return '«$topic» mavzusini hali boshlamagansiz.';
  }

  @override
  String reasonMaintainTopic(String topic, int mastery) {
    return '«$topic» yaxshi ($mastery%) — bilimni yangilab turamiz.';
  }

  @override
  String get reasonMockExamDue =>
      'Har 4 kunda imtihon sharoitida oʻzingizni sinab koʻring.';

  @override
  String reasonExamDateNear(int days) {
    return 'Imtihoningizgacha $days kun qoldi — yakuniy sinov.';
  }

  @override
  String get dailyTaskCreatePlan => 'Shaxsiy oʻquv rejangizni tuzing';

  @override
  String get dailyTaskCreatePlanDesc =>
      '14 kunlik reja · har kuni bir necha daqiqa';

  @override
  String dailyTaskStartSemantics(String task) {
    return 'Vazifani boshlash: $task';
  }

  @override
  String readinessNeedAnswers(int count, int current) {
    return 'Baholash uchun kamida $count ta javob kerak (hozir $current)';
  }

  @override
  String get readinessNeedExam =>
      'Baholash uchun kamida bitta imtihon simulyatsiyasini topshiring';

  @override
  String readinessRange(int low, int high) {
    return 'Ishonch oraligʻi: $low–$high%';
  }

  @override
  String get profilePlanEntry => 'Oʻquv rejasi';

  @override
  String get learningSection => 'Mavzular va materiallar';

  @override
  String get accountSection => 'Hisob';

  @override
  String get accountSignIn => 'Kirish';

  @override
  String get syncNow => 'Sinxronlash';

  @override
  String get syncNever => 'Hali sinxronlanmagan';

  @override
  String syncLastAt(String time) {
    return 'Oxirgi sinxronlash: $time';
  }

  @override
  String get syncRunning => 'Sinxronlanmoqda…';

  @override
  String get syncFailed => 'Sinxronlab boʻlmadi. Internetni tekshiring.';

  @override
  String get signOut => 'Hisobdan chiqish';

  @override
  String get signOutConfirmTitle => 'Hisobdan chiqasizmi?';

  @override
  String get signOutConfirmBody =>
      'Shu qurilmadagi natijalar oʻchirilmaydi. Qayta kirganingizda sinxronlash davom etadi.';

  @override
  String get cancelAction => 'Bekor qilish';

  @override
  String get deleteAccount => 'Hisobni oʻchirish';

  @override
  String get deleteAccountTitle => 'Hisob oʻchirilsinmi?';

  @override
  String get deleteAccountBody =>
      'Hisobingiz va serverdagi barcha natijalaringiz 7 kundan keyin butunlay oʻchiriladi. Shu muddat ichida qayta kirib, oʻchirishni bekor qilishingiz mumkin. Tasdiqlash uchun Telegram ochiladi.';

  @override
  String get deleteAccountConfirmTelegram => 'Telegram orqali tasdiqlash';

  @override
  String get deleteAccountConfirm => 'Oʻchirish';

  @override
  String deleteAccountDone(String date) {
    return 'Hisob $date kuni oʻchiriladi.';
  }

  @override
  String get signInTitle => 'Hisobga kirish';

  @override
  String get signInSubtitle =>
      'Telegram orqali bir bosishda kiring. Natijalaringiz barcha qurilmalaringizda saqlanadi.';

  @override
  String get signInWithTelegram => 'Telegram orqali kirish';

  @override
  String get signInTelegramNote =>
      'Telegram sizni tasdiqlaydi va raqamingizni ulashishni soʻraydi. SMS kod kerak emas.';

  @override
  String get signedInMessage => 'Hisobga kirdingiz';

  @override
  String get errRateLimited =>
      'Juda koʻp urinish. Birozdan keyin qayta urinib koʻring.';

  @override
  String get errLoginFailed =>
      'Telegram orqali kirish tasdiqlanmadi. Qayta urinib koʻring.';

  @override
  String get errLoginCancelled => 'Kirish bekor qilindi.';

  @override
  String get errTelegramUnavailable =>
      'Telegram orqali kirish hozircha ishlamayapti.';

  @override
  String get errNetwork => 'Serverga ulanib boʻlmadi. Internetni tekshiring.';

  @override
  String get errServer => 'Xatolik yuz berdi. Keyinroq urinib koʻring.';

  @override
  String get learnMarathon => 'Marafon';

  @override
  String get learnMarathonDesc => 'Barcha savollar ketma-ket';

  @override
  String get learnSaved => 'Saqlangan savollar';

  @override
  String get learnSavedDesc => 'Oʻzingiz belgilagan savollar';

  @override
  String get learnKeywords => 'Kalit soʻzlar';

  @override
  String get learnKeywordsDesc => 'Raqam va qoidalarni oson eslab qolish';

  @override
  String get keywordsTitle => 'Kalit soʻzlar';

  @override
  String get keywordsAll => 'Hammasi';

  @override
  String keywordsProgress(int known, int total) {
    return '$total tadan $known tasi yodlandi';
  }

  @override
  String get keywordsStart => 'Yodlashni boshlash';

  @override
  String get keywordsRepeatAll => 'Hammasini takrorlash';

  @override
  String get keywordsKnown => 'Yodlandi';

  @override
  String keywordsClause(String numbers) {
    return 'YHQ, $numbers-band';
  }

  @override
  String keywordsAnnex(String numbers) {
    return 'YHQ, $numbers-ilova';
  }

  @override
  String keywordsReviewNote(String date) {
    return 'Yoʻl harakati qoidalari matni ($date tahriri) bilan solishtirilgan. Instruktor hali tekshirmagan';
  }

  @override
  String get keywordsDrillTitle => 'Yodlash';

  @override
  String get keywordsRecallHint => 'Kalitini eslang, keyin javobni oching';

  @override
  String get keywordsReveal => 'Javobni koʻrsatish';

  @override
  String get keywordsAgain => 'Yana takrorlash';

  @override
  String get keywordsRemembered => 'Esladim';

  @override
  String get keywordsDoneTitle => 'Barakalla!';

  @override
  String keywordsDoneBody(int count) {
    return '$count ta kalit soʻzni esladingiz. Ertaga yana bir marta takrorlang.';
  }

  @override
  String get topicLengthTitle => 'Nechta savol yechasiz?';

  @override
  String topicLengthCount(int count) {
    return '$count ta savol';
  }

  @override
  String topicLengthAll(int count) {
    return 'Hammasi ($count ta)';
  }

  @override
  String get savedTitle => 'Saqlangan savollar';

  @override
  String get savedEmptyTitle => 'Saqlangan savol yoʻq';

  @override
  String get savedEmptyBody =>
      'Test paytida belgi tugmasini bossangiz, savol shu yerda saqlanadi.';

  @override
  String savedStart(int count) {
    return 'Mashqni boshlash ($count)';
  }

  @override
  String get savedAdd => 'Savolni saqlash';

  @override
  String get savedRemove => 'Saqlanganlardan olib tashlash';

  @override
  String get marathonTitle => 'Marafon';

  @override
  String marathonProgress(int done, int total) {
    return '$done / $total savol yechildi';
  }

  @override
  String marathonScore(int correct, int answered) {
    return 'Toʻgʻri javoblar: $correct / $answered';
  }

  @override
  String marathonHint(int count) {
    return 'Barcha savollar bir martadan beriladi, har bosqichda $count tagacha savol. Istagan payt toʻxtab, keyin davom ettirishingiz mumkin.';
  }

  @override
  String get marathonStart => 'Marafonni boshlash';

  @override
  String get marathonContinue => 'Davom ettirish';

  @override
  String get marathonFinished => 'Marafon yakunlandi!';

  @override
  String get marathonRestart => 'Boshidan boshlash';

  @override
  String get marathonRestartTitle => 'Marafon boshidan boshlansinmi?';

  @override
  String get marathonRestartBody =>
      'Marafon hisobi noldan boshlanadi. Javoblaringiz statistikada saqlanib qoladi.';

  @override
  String get searchTitle => 'Qidiruv';

  @override
  String get searchHint => 'Savol yoki belgi…';

  @override
  String get searchClear => 'Tozalash';

  @override
  String get searchIntro =>
      'Lotin, kirill yoki rus tilida yozing. Qidiruv internetsiz ishlaydi.';

  @override
  String get searchNothingTitle => 'Hech narsa topilmadi';

  @override
  String get searchNothingBody =>
      'Boshqa soʻz bilan yoki qisqaroq yozib koʻring.';

  @override
  String get searchQuestions => 'Savollar';

  @override
  String get quizOtherOptions => 'Boshqa variantlar nega notoʻgʻri';

  @override
  String get questionSourceAction => 'Manba va qoida';

  @override
  String get questionSourceTitle => 'Savol manbasi';

  @override
  String get questionSourceOrigin => 'Kelib chiqishi';

  @override
  String get questionSourceRules => 'Asos boʻlgan qoida';

  @override
  String questionSourceRule(String document, String version, String clause) {
    return '$document ($version), $clause-band';
  }

  @override
  String get questionSourceCode => 'Savol kodi';

  @override
  String get questionReviewTitle => 'Tekshiruv';

  @override
  String get questionReviewInstructor => 'Malakali instruktor tekshirgan';

  @override
  String get questionReviewRulesText =>
      'Yoʻl harakati qoidalari matni bilan solishtirilgan. Instruktor tekshirmagan';

  @override
  String get questionReviewNone => 'Hali tekshirilmagan';

  @override
  String get questionImageUndescribed => 'Savol rasmi, tavsifi hali yoʻq';

  @override
  String get sourceKindOfficial => 'Rasmiy manba';

  @override
  String get sourceKindPartner => 'Hamkor litsenziyasi asosida';

  @override
  String get sourceKindInHouse => 'PravaGO mualliflari tuzgan';

  @override
  String get sourceKindSynthetic => 'Faqat sinov uchun';

  @override
  String updateVersion(int version) {
    return 'Savollar bazasi: $version-versiya';
  }

  @override
  String get updateNoContent => 'Savollar bazasi yuklanmagan';

  @override
  String get updateCheck => 'Yangilanishni tekshirish';

  @override
  String get updateChecking => 'Tekshirilmoqda…';

  @override
  String get updateDownload => 'Yuklab olish';

  @override
  String get updateUpToDate => 'Sizda eng yangi savollar bazasi bor.';

  @override
  String get updateNothingYet => 'Hozircha yuklab olinadigan material yoʻq.';

  @override
  String get updateReady =>
      'Yangi savollar yuklandi. Ilovani qayta ochganingizda ishlaydi.';

  @override
  String get updateInstalled => 'Savollar bazasi yuklandi.';

  @override
  String get updateFailed => 'Yangilab boʻlmadi. Keyinroq urinib koʻring.';

  @override
  String get updateLargeTitle => 'Katta hajmli yangilanish';

  @override
  String updateLargeBody(int megabytes) {
    return 'Hajmi taxminan $megabytes MB. Wi-Fi orqali yuklab olish tavsiya etiladi.';
  }

  @override
  String get animationLabel => 'Harakat tartibi animatsiyasi';

  @override
  String get animationPlay => 'Davom ettirish';

  @override
  String get animationPause => 'Pauza';

  @override
  String get animationReplay => 'Qayta koʻrish';

  @override
  String get animationTimeline => 'Animatsiya vaqti';

  @override
  String get animationShowOriginal => 'Asl rasm';

  @override
  String get animationShow => 'Animatsiya';

  @override
  String animationStep(int step, int total, String who) {
    return '$step / $total · $who';
  }

  @override
  String get sceneActorSedan => 'Qizil avtomobil';

  @override
  String get sceneActorBlue => 'Koʻk avtomobil';

  @override
  String get sceneActorWhite => 'Oq avtomobil';

  @override
  String get sceneActorBlack => 'Qora avtomobil';

  @override
  String get sceneActorGreen => 'Yashil avtomobil';

  @override
  String get sceneActorYellow => 'Sariq avtomobil';

  @override
  String get sceneActorViolet => 'Binafsha avtomobil';

  @override
  String get sceneActorMoto => 'Mototsikl';

  @override
  String get sceneActorTruck => 'Yuk avtomobili';

  @override
  String get sceneActorBus => 'Avtobus';

  @override
  String get sceneActorTram => 'Tramvay';

  @override
  String get sceneActorAmbulance => 'Tez yordam';

  @override
  String get sceneActorPerson => 'Piyoda';

  @override
  String get sceneActorCycle => 'Velosipedchi';

  @override
  String get scenePhaseWhiteApproaches =>
      'Oq avtomobil toʻxtash chizigʻiga yaqinlashadi';

  @override
  String get scenePhaseWaitRedAmber => 'Qizil va sariq · Kutish';

  @override
  String get scenePhaseWaitRed => 'Qizil chiroq · Kutish';

  @override
  String get scenePhaseCheckBothSignals =>
      'Ikkala yoʻnalishdagi svetoforni tekshiring';

  @override
  String get scenePhasePedestrianWaits => 'Piyoda · Ajratuvchi chiziqda kutish';

  @override
  String get scenePhaseExitBlocked => 'Chiqish band · Kutish';

  @override
  String get sceneRouteStraight => 'Toʻgʻriga';

  @override
  String get sceneRouteLeft => 'Chapga';

  @override
  String get sceneRouteRight => 'Oʻngga';

  @override
  String get sceneRouteUturn => 'Qayrilish';

  @override
  String get sceneRouteRoad1 => '1-yoʻl';

  @override
  String get sceneRouteRoad2 => '2-yoʻl';

  @override
  String get sceneRouteLaneRight => 'Oʻng boʻlak';

  @override
  String get sceneRouteLaneMiddle => 'Oʻrta boʻlak';

  @override
  String get sceneRouteLaneLeft => 'Chap boʻlak';

  @override
  String get lockedTitle => 'Hisobga kiring';

  @override
  String lockedBody(int topics, int tickets) {
    return 'Hisobsiz dastlabki $topics ta mavzu va $tickets ta bilet ochiq. Qolgan barcha boʻlimlar Profil orqali hisobga kirganingizdan keyin ochiladi. Natijalaringiz saqlanib qoladi.';
  }

  @override
  String get lockedAction => 'Profilga oʻtish';

  @override
  String get lockedLabel => 'Hisobga kirish kerak';

  @override
  String lockedSemantics(String title) {
    return '$title, hisobga kirish kerak';
  }

  @override
  String profileGuestLimitedHint(int topics, int tickets) {
    return 'Hozir $topics ta mavzu va $tickets ta bilet ochiq. Hisobga kirsangiz, barcha boʻlimlar ochiladi va natijalaringiz boshqa qurilmalarda ham saqlanadi.';
  }

  @override
  String get duelTitle => 'Duel';

  @override
  String get duelEntryDesc =>
      'Boshqa oʻquvchi bilan bellashing, reytingingizni oshiring';

  @override
  String get duelSignInTitle => 'Reytingli duel uchun hisob kerak';

  @override
  String get duelSignInBody =>
      'Reyting hisobingizga bogʻlanadi. Boshqa oʻyinchilar ismingizni ham, raqamingizni ham koʻrmaydi, faqat taxallusingizni koʻradi.';

  @override
  String get duelRating => 'Reyting';

  @override
  String get duelProvisional =>
      'Dastlabki reyting: birinchi 10 ta duelda tezroq oʻzgaradi';

  @override
  String duelRank(int rank) {
    return '$rank-oʻrin';
  }

  @override
  String get duelWins => 'Gʻalaba';

  @override
  String get duelDraws => 'Durang';

  @override
  String get duelLosses => 'Magʻlubiyat';

  @override
  String get duelChangeNickname => 'Boshqa taxallus tanlash';

  @override
  String get duelStart => 'Raqib topish';

  @override
  String get duelContinue => 'Duelni davom ettirish';

  @override
  String get duelRules =>
      'Ikkalangizga bir xil 10 ta savol va 5 daqiqa beriladi. Koʻproq toʻgʻri javob bergan yutadi, teng boʻlsa tezroq tugatgan.';

  @override
  String get duelHistory => 'Oxirgi duellar';

  @override
  String get duelHistoryEmpty => 'Hali duel oʻynamagansiz.';

  @override
  String get duelLeaderboard => 'Reyting jadvali';

  @override
  String duelLeaderboardEmpty(int count) {
    return 'Jadvalga kirish uchun kamida $count ta reytingli duel oʻynash kerak. Hozircha hech kim yoʻq.';
  }

  @override
  String duelLeaderboardNotYet(int count) {
    return 'Jadvalga kirish uchun yana $count ta reytingli duel oʻynang.';
  }

  @override
  String duelGames(int count) {
    return '$count ta duel';
  }

  @override
  String get duelSearching => 'Raqib qidirilmoqda';

  @override
  String get duelSearchingBody =>
      'Reytingi sizga yaqin oʻyinchini qidiryapmiz.';

  @override
  String get duelNobody =>
      'Hozir bu yerda raqib yoʻq. Savollarga hoziroq javob bersangiz, 48 soat ichida raqib xuddi shu savollarni ishlaydi va natija oʻshanda chiqadi.';

  @override
  String get duelPlayNow => 'Hozir oʻynash';

  @override
  String get duelYou => 'Siz';

  @override
  String get duelOpponent => 'Raqib';

  @override
  String get duelOpponentUnknown => 'Raqib kutilmoqda';

  @override
  String get duelOpponentDeleted => 'Oʻchirilgan hisob';

  @override
  String duelStartsIn(int seconds) {
    return 'Boshlanishiga $seconds soniya';
  }

  @override
  String duelTimeLeft(String time) {
    return 'Qolgan vaqt: $time';
  }

  @override
  String duelScoreSemantics(String name, int answered, int correct) {
    return '$name: $answered ta javob, $correct tasi toʻgʻri';
  }

  @override
  String get duelReconnecting =>
      'Aloqa uzildi, qayta ulanmoqda. Vaqt ketmoqda.';

  @override
  String get duelWaitLive => 'Raqib hali oʻynayapti';

  @override
  String get duelWaitOpen => 'Javoblaringiz saqlandi';

  @override
  String get duelWaitOpenBody =>
      '48 soat ichida raqib topilsa, natija va reyting duellar roʻyxatida chiqadi. Topilmasa, reytingingiz oʻzgarmaydi.';

  @override
  String get duelWin => 'Gʻalaba!';

  @override
  String get duelDraw => 'Durang';

  @override
  String get duelLoss => 'Bu safar raqib yutdi';

  @override
  String get duelExpired => 'Raqib topilmadi, reyting oʻzgarmadi';

  @override
  String get duelNotRatedFast =>
      'Javoblar juda tez berilgani uchun bu duel reytingga hisoblanmadi.';

  @override
  String get duelNotRated => 'Bu duel reytingga hisoblanmadi.';

  @override
  String get duelOpponentResigned => 'Raqib taslim boʻldi';

  @override
  String duelRatingChange(int before, int after) {
    return 'Reyting: $before → $after';
  }

  @override
  String get duelReview => 'Savollar';

  @override
  String get duelAgain => 'Yana duel';

  @override
  String get duelLeaveTitle => 'Taslim boʻlasizmi?';

  @override
  String get duelLeaveBody =>
      'Hozir chiqsangiz, duelda yutqazgan boʻlasiz va reytingingiz kamayadi.';

  @override
  String get duelLeaveAloneBody =>
      'Hozir chiqsangiz, shu paytgacha bergan javoblaringiz yakuniy natija boʻlib qoladi.';

  @override
  String get duelLeaveConfirm => 'Chiqish';

  @override
  String get duelErrTooMany =>
      '5 ta duelingiz raqib kutmoqda. Avval ulardan biri tugashi kerak.';

  @override
  String get duelErrContent =>
      'Savollar toʻplamingiz server bilan mos emas. Profil boʻlimida yangilanishni tekshiring.';

  @override
  String get duelRetry => 'Qayta urinish';

  @override
  String get duelBotPlay => 'Bot bilan oʻynash';

  @override
  String get duelBotPick => 'Bot darajasini tanlang';

  @override
  String get duelBotNote =>
      'Bot — kompyuter raqib. Internet kerak emas, reyting oʻzgarmaydi.';

  @override
  String get duelBotEasy => 'Oson';

  @override
  String get duelBotMedium => 'Oʻrta';

  @override
  String get duelBotHard => 'Qiyin';

  @override
  String duelBotName(String level) {
    return 'Bot · $level';
  }

  @override
  String get duelLeaveBotBody =>
      'Hozir chiqsangiz, bot yutgan hisoblanadi. Reytingingiz oʻzgarmaydi.';

  @override
  String get duelNotRatedBot => 'Bot bilan duel reytingni oʻzgartirmaydi.';
}

/// The translations for Uzbek, using the Cyrillic script (`uz_Cyrl`).
class AppLocalizationsUzCyrl extends AppLocalizationsUz {
  AppLocalizationsUzCyrl() : super('uz_Cyrl');

  @override
  String get appName => 'PravaGO';

  @override
  String get appTagline => 'AI ёрдамида ҳайдовчилик имтиҳонига тайёрланинг';

  @override
  String get continueAction => 'Давом этиш';

  @override
  String get nextAction => 'Кейинги';

  @override
  String get backAction => 'Орқага';

  @override
  String get closeAction => 'Ёпиш';

  @override
  String get skipAction => 'Ўтказиб юбориш';

  @override
  String get startAction => 'Бошлаш';

  @override
  String get soonBadge => 'Тез кунда';

  @override
  String get syntheticBadge => 'СИНТЕТИК';

  @override
  String featureSoonSemantics(String feature) {
    return '$feature. Тез кунда мавжуд бўлади';
  }

  @override
  String get languageTitle => 'Тилни танланг';

  @override
  String get languageSubtitle =>
      'Илова тилини кейинроқ Профил бўлимида ўзгартиришингиз мумкин.';

  @override
  String get languageUzLatin => 'Oʻzbekcha (lotin)';

  @override
  String get languageUzCyrillic => 'Ўзбекча (кирилл)';

  @override
  String get languageRussian => 'Русский';

  @override
  String get onboardingTitle1 => 'Ҳайдовчилик сари биринчи қадам!';

  @override
  String get onboardingBody1 =>
      'Йўл ҳаракати қоидаларини ўрганинг, тестлар ишланг ва имтиҳонга ишонч билан тайёрланинг.';

  @override
  String get onboardingTitle2 => 'Вазиятни кўриб тушунинг';

  @override
  String get onboardingBody2 =>
      'Интерактив чорраҳалар мураккаб қоидаларни чизма ва ҳаракат орқали тушунтиради.';

  @override
  String get onboardingTitle3 => 'Сизга мослашган режа';

  @override
  String get onboardingBody3 =>
      'Хатоларингиз таҳлил қилинади ва машғулотлар заиф мавзуларингизга йўналтирилади.';

  @override
  String get onboardingSoonNote => 'Бу имконият кейинги босқичларда қўшилади.';

  @override
  String onboardingPageSemantics(int current, int total) {
    return '$current-саҳифа, жами $total';
  }

  @override
  String get categoryTitle => 'Тоифани танланг';

  @override
  String get categorySubtitle =>
      'Тайёргарлик режаси танланган ҳайдовчилик гувоҳномаси тоифасига мосланади.';

  @override
  String get categoryB => 'B тоифаси';

  @override
  String get categoryBDesc => 'Енгил автомобиль';

  @override
  String get categoryA1 => 'A1 тоифаси';

  @override
  String get categoryA1Desc => 'Енгил мотоцикл';

  @override
  String get categoryMoreSoon =>
      'Бошқа тоифалар имтиҳон параметрлари тасдиқлангач қўшилади.';

  @override
  String get navHome => 'Бош саҳифа';

  @override
  String get navLearn => 'Ўқиш';

  @override
  String get navStats => 'Статистика';

  @override
  String get navProfile => 'Профил';

  @override
  String get homeGreeting => 'Хуш келибсиз!';

  @override
  String homeCategoryLine(String category) {
    return '$category тоифаси бўйича тайёргарлик';
  }

  @override
  String get homeNoCategory => 'Тоифа танланмаган';

  @override
  String get readinessTitle => 'Имтиҳонга тайёргарлик';

  @override
  String get readinessNotYet => 'Ҳали баҳоланмаган';

  @override
  String get readinessExplain =>
      'Бу ўқув кўрсаткичи тестларни ишлаганингиздан сўнг ҳисобланади. У расмий имтиҳон натижасини кафолатламайди.';

  @override
  String get featureTests => 'Тестлар';

  @override
  String get featureTestsDesc => 'Мавзулар бўйича';

  @override
  String get featureTickets => 'Билетлар';

  @override
  String get featureTicketsDesc => 'Билет бўйича машқ';

  @override
  String get featureExam => 'Имтиҳон';

  @override
  String get featureExamDesc => 'Симулятор';

  @override
  String get featureMentor => 'AI инструктор';

  @override
  String get featureMentorDesc => 'Савол ва тушунтириш';

  @override
  String get dailyTaskTitle => 'Бугунги вазифа';

  @override
  String get dailyTaskEmpty =>
      'Кунлик вазифалар ўқув режангиз тузилгач шу ерда пайдо бўлади.';

  @override
  String get homeOverallProgress => 'Умумий прогресс';

  @override
  String get learnTitle => 'Ўқиш';

  @override
  String get learnSubtitle => 'Мавзулар, йўл белгилари ва интерактив машқлар';

  @override
  String get learnTopics => 'Мавзулар бўйича тестлар';

  @override
  String get learnTopicsDesc => 'Ҳар бир қоида бўлими алоҳида';

  @override
  String get learnSigns => 'Йўл белгилари';

  @override
  String get learnSignsDesc => 'Белгилар энциклопедияси';

  @override
  String get learnTrafficLab => 'Интерактив чорраҳалар';

  @override
  String get learnTrafficLabDesc => 'Traffic Lab: навбатни ўзингиз аниқланг';

  @override
  String get learnJourney => 'Ўқув йўли';

  @override
  String get learnJourneyDesc => 'Босқичма-босқич режа';

  @override
  String get learnMistakes => 'Хатолар устида ишлаш';

  @override
  String get learnMistakesDesc => 'Такрорлаш ақлли жадвал асосида';

  @override
  String get learnExam => 'Имтиҳон симулятори';

  @override
  String get learnExamDesc => 'Имтиҳон форматидаги машқ';

  @override
  String get statsTitle => 'Менинг натижаларим';

  @override
  String get statsEmptyTitle => 'Ҳали натижалар йўқ';

  @override
  String get statsEmptyBody =>
      'Биринчи тестни ишлаганингиздан сўнг статистикангиз шу ерда кўринади.';

  @override
  String get statsAnswered => 'Жами савол';

  @override
  String get statsCorrect => 'Тўғри';

  @override
  String get statsWrong => 'Хато';

  @override
  String get statsWeekly => 'Ҳафталик фаоллик';

  @override
  String get statsReadiness => 'Тайёргарлик даражаси';

  @override
  String get dayMon => 'Ду';

  @override
  String get dayTue => 'Се';

  @override
  String get dayWed => 'Чо';

  @override
  String get dayThu => 'Па';

  @override
  String get dayFri => 'Жу';

  @override
  String get daySat => 'Ша';

  @override
  String get daySun => 'Як';

  @override
  String get profileTitle => 'Профил';

  @override
  String get profileGuest => 'Меҳмон';

  @override
  String get profileTelegramAccount => 'Telegram ҳисоби';

  @override
  String get profileGuestHint =>
      'Натижаларингиз ҳозирча фақат шу қурилмада. Ҳисобга кирсангиз, улар бошқа қурилмаларда ҳам сақланади.';

  @override
  String get settingsSection => 'Созламалар';

  @override
  String get settingsLanguage => 'Тил';

  @override
  String get settingsTheme => 'Кўриниш';

  @override
  String get themeSystem => 'Тизим бўйича';

  @override
  String get themeLight => 'Ёруғ';

  @override
  String get themeDark => 'Қоронғи';

  @override
  String get settingsReducedMotion => 'Анимацияларни камайтириш';

  @override
  String get settingsReducedMotionHint => 'Кучсиз қурилмалар ва қулайлик учун';

  @override
  String get settingsHaptics => 'Тебраниш';

  @override
  String get settingsHapticsHint =>
      'Машқда тўғри жавобдан кейин енгил тебраниш';

  @override
  String get resetProgress => 'Прогрессни тозалаш';

  @override
  String get resetProgressHint => 'Жавоблар, имтиҳонлар ва ўқув режаси';

  @override
  String get resetProgressTitle => 'Прогресс тозалансинми?';

  @override
  String get resetProgressBody =>
      'Барча жавоблар, имтиҳон натижалари ва ўқув режаси шу қурилмадан ўчирилади. Сақланган саволлар ва созламалар қолади. Буни ортга қайтариб бўлмайди.';

  @override
  String get resetProgressBodyAccount =>
      'Барча жавоблар, имтиҳон натижалари ва ўқув режаси ҳисобингиздан ва барча қурилмаларингиздан ўчирилади. Сақланган саволлар ва созламалар қолади. Буни ортга қайтариб бўлмайди.';

  @override
  String get resetProgressConfirm => 'Тозалаш';

  @override
  String get resetProgressDone => 'Прогресс тозаланди';

  @override
  String get settingsCategory => 'Тоифа';

  @override
  String get premiumTitle => 'PravaGO Premium';

  @override
  String get premiumBody => 'Тўлиқ имкониятлар кейинги босқичларда';

  @override
  String get aboutSection => 'Илова ҳақида';

  @override
  String versionLabel(String version) {
    return 'Версия $version';
  }

  @override
  String environmentLabel(String flavor) {
    return 'Муҳит: $flavor';
  }

  @override
  String get devGalleryEntry => 'Компонентлар галереяси';

  @override
  String get devGalleryEntryHint => 'Фақат ишлаб чиқувчилар учун';

  @override
  String get devGalleryBanner =>
      'Бу саҳифадаги барча маълумотлар синтетик ва фақат дизайнни кўриш учун.';

  @override
  String get galleryQuestion => 'Савол картаси';

  @override
  String get galleryReadiness => 'Тайёргарлик индикатори';

  @override
  String get galleryDailyTask => 'Кунлик вазифа';

  @override
  String get galleryTopics => 'Мавзу карталари';

  @override
  String get galleryChart => 'Прогресс графиги';

  @override
  String get galleryPremium => 'Премиум карта';

  @override
  String get galleryMentor => 'AI Mentor';

  @override
  String get galleryTrafficLab => 'Traffic Lab';

  @override
  String get galleryJourney => 'Ўқув йўли (Journey)';

  @override
  String get checkAction => 'Текшириш';

  @override
  String get answerCorrect => 'Тўғри жавоб';

  @override
  String get answerWrong => 'Нотўғри жавоб';

  @override
  String get premiumCta => 'Премиумга ўтиш';

  @override
  String get mentorInputHint => 'Саволингизни ёзинг…';

  @override
  String get learnTickets => 'Билетлар';

  @override
  String get learnTicketsDesc => 'Имтиҳон форматидаги 20 саволлик тўпламлар';

  @override
  String get topicsTitle => 'Мавзулар';

  @override
  String topicQuestionCount(int count) {
    return '$count та савол';
  }

  @override
  String topicProgressLabel(int correct, int total) {
    return '$correct / $total тўғри';
  }

  @override
  String get ticketsTitle => 'Билетлар';

  @override
  String ticketBestScore(int score, int total) {
    return 'Энг яхши натижа: $score / $total';
  }

  @override
  String get ticketNotStarted => 'Ҳали ечилмаган';

  @override
  String get mistakesTitle => 'Хатолар устида ишлаш';

  @override
  String get mistakesEmptyTitle => 'Ҳозирча хато йўқ';

  @override
  String get mistakesEmptyBody =>
      'Тестларни ечишда давом этинг. Хато қилган саволларингиз шу ерда тўпланади.';

  @override
  String mistakesCount(int count) {
    return 'Такрорлаш керак: $count та савол';
  }

  @override
  String get mistakesStart => 'Хатоларни такрорлаш';

  @override
  String get mistakesHint =>
      'Тўғри жавоб берган саволларингиз рўйхатдан автоматик чиқади.';

  @override
  String get signsTitle => 'Йўл белгилари';

  @override
  String get signGroupWarning => 'Огоҳлантирувчи белгилар';

  @override
  String get signGroupPriority => 'Имтиёз белгилари';

  @override
  String get signGroupProhibitory => 'Тақиқловчи белгилар';

  @override
  String get signGroupMandatory => 'Буюрувчи белгилар';

  @override
  String get signGroupInformation => 'Ахборот белгилари';

  @override
  String get signGroupService => 'Сервис белгилари';

  @override
  String get signGroupOther => 'Бошқа белгилар';

  @override
  String get signGroupAdditional => 'Қўшимча ахборот белгилари';

  @override
  String get signsSearchHint => 'Белги номи ёки рақами';

  @override
  String get signsEmptyTitle => 'Белгилар ҳали йўқ';

  @override
  String get signsEmptyBody =>
      'Улар янги саволлар тўплами билан юкланади: Профил → Янгиланишни текшириш.';

  @override
  String quizProgress(int current, int total) {
    return '$current / $total';
  }

  @override
  String quizProgressSemantics(int current, int total) {
    return 'Савол $current, жами $total';
  }

  @override
  String get quizCorrect => 'Тўғри!';

  @override
  String get quizIncorrect => 'Нотўғри';

  @override
  String get quizExplanation => 'Изоҳ';

  @override
  String get quizWhyIncorrect => 'Нега бу жавоб нотўғри';

  @override
  String get quizNext => 'Кейинги савол';

  @override
  String get quizFinish => 'Натижани кўриш';

  @override
  String get quizClose => 'Тестни ёпиш';

  @override
  String get quizLeaveTitle => 'Тестдан чиқасизми?';

  @override
  String get quizLeaveBody =>
      'Берган жавобларингиз сақланади, лекин бу тест охирига етмайди.';

  @override
  String get quizLeaveConfirm => 'Чиқиш';

  @override
  String get quizEmpty => 'Бу тўпламда ҳозирча саволлар йўқ.';

  @override
  String get resultTitle => 'Натижа';

  @override
  String resultScore(int correct, int total) {
    return '$correct / $total';
  }

  @override
  String resultScoreSemantics(int correct, int total) {
    return '$total та саволдан $correct таси тўғри';
  }

  @override
  String get resultGreat => 'Ажойиб натижа!';

  @override
  String get resultKeepGoing => 'Яхши, машқни давом эттиринг';

  @override
  String get resultCorrect => 'Тўғри';

  @override
  String get resultIncorrect => 'Хато';

  @override
  String get resultRetry => 'Қайта ечиш';

  @override
  String get resultReviewMistakes => 'Хатоларни такрорлаш';

  @override
  String get resultDone => 'Тугатиш';

  @override
  String get contentLoading => 'Ўқув материаллари юкланмоқда…';

  @override
  String get contentUnavailableTitle => 'Ўқув материаллари ҳали йўқ';

  @override
  String get contentUnavailableBody =>
      'Тасдиқланган контент пакети топилмади. Интернетга уланиб, юклаб олинг.';

  @override
  String get contentExpiredBanner =>
      'Ўқув материаллари эскирган бўлиши мумкин. Интернетга уланганингизда янгиланади.';

  @override
  String get syntheticContentNote =>
      'Синов контенти: бу ҳақиқий имтиҳон саволлари эмас';

  @override
  String get unreviewedContentNote =>
      'Саволлар йўл ҳаракати қоидалари матни билан солиштирилган. Инструктор ҳали текширмаган';

  @override
  String get examIntroTitle => 'Имтиҳон симулятори';

  @override
  String get examScreenTitle => 'Имтиҳон';

  @override
  String examRuleQuestions(int count) {
    return '$count та савол';
  }

  @override
  String examRuleTime(int minutes) {
    return '$minutes дақиқа';
  }

  @override
  String examRulePass(int min) {
    return 'Ўтиш учун камида $min та тўғри жавоб';
  }

  @override
  String examRuleMistakeLimit(int count) {
    return '$count та хатодан кейин имтиҳон автоматик тугайди';
  }

  @override
  String get examRuleFreeOrder =>
      'Саволларга исталган тартибда жавоб бериш мумкин';

  @override
  String get examRuleNoFeedback => 'Тўғри жавоблар имтиҳон тугагач кўрсатилади';

  @override
  String get examRuleUnanswered =>
      'Жавоб берилмаган саволлар нотўғри ҳисобланади';

  @override
  String get examConfirmToggle => 'Жавобни тасдиқлаш билан';

  @override
  String get examConfirmToggleHint =>
      'Вариант танлангач, алоҳида тугма билан тасдиқланади';

  @override
  String get examStart => 'Имтиҳонни бошлаш';

  @override
  String get examNoConfigTitle =>
      'Бу тоифа учун имтиҳон параметрлари тасдиқланмаган';

  @override
  String get examNoConfigBody =>
      'Симулятор фақат шу тоифа учун тасдиқланган параметрлар билан ишлайди. Бошқа тоифанинг қоидалари ишлатилмайди.';

  @override
  String get examNotEnoughQuestions => 'Имтиҳон учун саволлар етарли эмас';

  @override
  String examLegalSource(String source) {
    return 'Манба: $source';
  }

  @override
  String examTimeLeftSemantics(int minutes, int seconds) {
    return 'Қолган вақт: $minutes дақиқа $seconds сония';
  }

  @override
  String get examConfirm => 'Жавобни тасдиқлаш';

  @override
  String get examNextUnanswered => 'Кейинги жавобсиз савол';

  @override
  String get examFinish => 'Имтиҳонни якунлаш';

  @override
  String get examFinishTitle => 'Имтиҳонни якунлайсизми?';

  @override
  String examFinishBody(int count) {
    return 'Жавоб берилмаган саволлар: $count. Улар нотўғри ҳисобланади.';
  }

  @override
  String get examFinishConfirm => 'Якунлаш';

  @override
  String examQuestionNavSemantics(int number) {
    return '$number-савол';
  }

  @override
  String examQuestionNavAnswered(int number) {
    return '$number-савол, жавоб берилган';
  }

  @override
  String get examPassed => 'Имтиҳондан ўтдингиз';

  @override
  String get examFailed => 'Имтиҳондан ўта олмадингиз';

  @override
  String examResultLine(int correct, int total, int min) {
    return '$correct / $total тўғри · керак: $min';
  }

  @override
  String get examTimeUp => 'Вақт тугади';

  @override
  String examStoppedByMistakes(int count) {
    return '$count та хато: имтиҳон тўхтатилди';
  }

  @override
  String get examUnanswered => 'Жавобсиз';

  @override
  String examTimeUsed(String time) {
    return 'Сарфланган вақт: $time';
  }

  @override
  String get examPerQuestion => 'Саволлар бўйича натижа';

  @override
  String get examWrongTitle => 'Хато саволлар';

  @override
  String get examSimulationNote =>
      'Бу машқ натижаси, расмий имтиҳон натижаси эмас.';

  @override
  String get examReviewAnswers => 'Жавобларни кўриш';

  @override
  String get examHistoryTitle => 'Имтиҳонлар тарихи';

  @override
  String get examHistoryEmpty => 'Ҳали имтиҳон топширилмаган';

  @override
  String get statsTabOverview => 'Умумий';

  @override
  String get statsTabTopics => 'Мавзулар';

  @override
  String get statsTabTrend => 'Динамика';

  @override
  String get statsAccuracy => 'Аниқлик';

  @override
  String statsExamsPassed(int passed, int total) {
    return 'Имтиҳонлар: $passed / $total ўтилган';
  }

  @override
  String statsDistinct(int count) {
    return '$count та турли саволга жавоб берилган';
  }

  @override
  String get readinessEstimateLabel =>
      'Тахминий ўқув баҳоси — имтиҳондан ўтиш кафолати эмас';

  @override
  String get statsDailyAccuracy => 'Кунлик аниқлик';

  @override
  String get statsTopicNoData => 'Ҳали жавоб йўқ';

  @override
  String get learnSmartSection => 'Ақлли ўқиш';

  @override
  String get learnPlan => 'Ўқув режаси';

  @override
  String get learnPlanDesc => '14 кунлик шахсий режа';

  @override
  String get learnReview => 'Кунлик такрорлаш';

  @override
  String learnReviewDesc(int count) {
    return '$count та саволни такрорлаш вақти келди';
  }

  @override
  String get learnReviewNone => 'Бугун такрорланадиган савол йўқ';

  @override
  String get learnSmart => 'Ақлли машқ';

  @override
  String get learnSmartDesc =>
      'Заиф мавзуларингизга мослаб танланган 20 та савол';

  @override
  String get learnQuick => '5 дақиқалик машқ';

  @override
  String get learnQuickDesc => '8 та савол — қисқа танаффус учун';

  @override
  String get learnRepeated => 'Чалкаш саволлар';

  @override
  String learnRepeatedDesc(int count) {
    return '$count та саволда қайта-қайта хато қилгансиз';
  }

  @override
  String get learnRepeatedNone => 'Ҳозирча чалкаш саволлар йўқ';

  @override
  String get learnPlacement => 'Бошланғич тест';

  @override
  String get learnPlacementDesc =>
      'Билим даражангизни аниқлаш учун 10 та тезкор савол';

  @override
  String get placementTime => '~ 5 дақиқа вақт';

  @override
  String get placementCount => '10 та савол';

  @override
  String get placementOutcome => 'Натижага кўра индивидуал режа';

  @override
  String get placementStart => 'Тестни бошлаш';

  @override
  String get placementLater => 'Кейинроқ';

  @override
  String get planTitle => 'Ўқув режаси';

  @override
  String get planSetupTitle => 'Шахсий режа тузамиз';

  @override
  String get planSetupBody =>
      'Режа ҳар куни натижаларингизга қараб янгиланади. Ўтказиб юборилган кун жазоланмайди — режа қайта тузилади.';

  @override
  String get planExamDate => 'Имтиҳон санаси (ихтиёрий)';

  @override
  String get planExamDateNone => 'Белгиланмаган';

  @override
  String get planPickDate => 'Санани танлаш';

  @override
  String get planClearDate => 'Олиб ташлаш';

  @override
  String get planDailyTime => 'Кунига қанча вақт ажратасиз?';

  @override
  String planMinutes(int minutes) {
    return '$minutes дақиқа';
  }

  @override
  String get planCreate => 'Режани тузиш';

  @override
  String planDayOf(int day, int total) {
    return '$day-кун / $total';
  }

  @override
  String get planToday => 'Бугун';

  @override
  String get planUpcoming => 'Кейинги кунлар';

  @override
  String planDayLabel(int day) {
    return '$day-кун';
  }

  @override
  String get planTaskDone => 'Бажарилди';

  @override
  String get planTaskStart => 'Бошлаш';

  @override
  String get planAllDoneToday =>
      'Бугунги вазифалар бажарилди! Эртага давом этамиз.';

  @override
  String get planEnded => 'Режа якунланди. Янги режа тузишингиз мумкин.';

  @override
  String get planReset => 'Режани қайта тузиш';

  @override
  String get planWhy => 'Нега?';

  @override
  String taskReview(int count) {
    return 'Такрорлаш: $count та савол';
  }

  @override
  String taskMistakes(int count) {
    return 'Чалкаш саволлар: $count та';
  }

  @override
  String taskTopic(String topic, int count) {
    return '$topic: $count та савол';
  }

  @override
  String get taskMock => 'Имтиҳон симуляцияси';

  @override
  String taskMinutes(int minutes) {
    return '~$minutes дақиқа';
  }

  @override
  String reasonDueReview(int count) {
    return '$count та саволни такрорлаш вақти келди — шунда улар хотирада мустаҳкамланади.';
  }

  @override
  String reasonWeakTopic(String topic, int mastery, int wrong) {
    return '«$topic» мавзусида ўзлаштириш $mastery%. Шу ҳафта $wrong марта хато қилдингиз.';
  }

  @override
  String reasonWeakTopicNoWrong(String topic, int mastery) {
    return '«$topic» мавзусида ўзлаштириш ҳозирча $mastery%.';
  }

  @override
  String reasonRepeatedMistake(int count) {
    return '$count та саволда бир неча марта хато қилгансиз.';
  }

  @override
  String reasonNotStartedTopic(String topic) {
    return '«$topic» мавзусини ҳали бошламагансиз.';
  }

  @override
  String reasonMaintainTopic(String topic, int mastery) {
    return '«$topic» яхши ($mastery%) — билимни янгилаб турамиз.';
  }

  @override
  String get reasonMockExamDue =>
      'Ҳар 4 кунда имтиҳон шароитида ўзингизни синаб кўринг.';

  @override
  String reasonExamDateNear(int days) {
    return 'Имтиҳонингизгача $days кун қолди — якуний синов.';
  }

  @override
  String get dailyTaskCreatePlan => 'Шахсий ўқув режангизни тузинг';

  @override
  String get dailyTaskCreatePlanDesc =>
      '14 кунлик режа · ҳар куни бир неча дақиқа';

  @override
  String dailyTaskStartSemantics(String task) {
    return 'Вазифани бошлаш: $task';
  }

  @override
  String readinessNeedAnswers(int count, int current) {
    return 'Баҳолаш учун камида $count та жавоб керак (ҳозир $current)';
  }

  @override
  String get readinessNeedExam =>
      'Баҳолаш учун камида битта имтиҳон симуляциясини топширинг';

  @override
  String readinessRange(int low, int high) {
    return 'Ишонч оралиғи: $low–$high%';
  }

  @override
  String get profilePlanEntry => 'Ўқув режаси';

  @override
  String get learningSection => 'Мавзулар ва материаллар';

  @override
  String get accountSection => 'Ҳисоб';

  @override
  String get accountSignIn => 'Кириш';

  @override
  String get syncNow => 'Синхронлаш';

  @override
  String get syncNever => 'Ҳали синхронланмаган';

  @override
  String syncLastAt(String time) {
    return 'Охирги синхронлаш: $time';
  }

  @override
  String get syncRunning => 'Синхронланмоқда…';

  @override
  String get syncFailed => 'Синхронлаб бўлмади. Интернетни текширинг.';

  @override
  String get signOut => 'Ҳисобдан чиқиш';

  @override
  String get signOutConfirmTitle => 'Ҳисобдан чиқасизми?';

  @override
  String get signOutConfirmBody =>
      'Шу қурилмадаги натижалар ўчирилмайди. Қайта кирганингизда синхронлаш давом этади.';

  @override
  String get cancelAction => 'Бекор қилиш';

  @override
  String get deleteAccount => 'Ҳисобни ўчириш';

  @override
  String get deleteAccountTitle => 'Ҳисоб ўчирилсинми?';

  @override
  String get deleteAccountBody =>
      'Ҳисобингиз ва сервердаги барча натижаларингиз 7 кундан кейин бутунлай ўчирилади. Шу муддат ичида қайта кириб, ўчиришни бекор қилишингиз мумкин. Тасдиқлаш учун Telegram очилади.';

  @override
  String get deleteAccountConfirmTelegram => 'Telegram орқали тасдиқлаш';

  @override
  String get deleteAccountConfirm => 'Ўчириш';

  @override
  String deleteAccountDone(String date) {
    return 'Ҳисоб $date куни ўчирилади.';
  }

  @override
  String get signInTitle => 'Ҳисобга кириш';

  @override
  String get signInSubtitle =>
      'Telegram орқали бир босишда киринг. Натижаларингиз барча қурилмаларингизда сақланади.';

  @override
  String get signInWithTelegram => 'Telegram орқали кириш';

  @override
  String get signInTelegramNote =>
      'Telegram сизни тасдиқлайди ва рақамингизни улашишни сўрайди. SMS код керак эмас.';

  @override
  String get signedInMessage => 'Ҳисобга кирдингиз';

  @override
  String get errRateLimited =>
      'Жуда кўп уриниш. Бироздан кейин қайта уриниб кўринг.';

  @override
  String get errLoginFailed =>
      'Telegram орқали кириш тасдиқланмади. Қайта уриниб кўринг.';

  @override
  String get errLoginCancelled => 'Кириш бекор қилинди.';

  @override
  String get errTelegramUnavailable =>
      'Telegram орқали кириш ҳозирча ишламаяпти.';

  @override
  String get errNetwork => 'Серверга уланиб бўлмади. Интернетни текширинг.';

  @override
  String get errServer => 'Хатолик юз берди. Кейинроқ уриниб кўринг.';

  @override
  String get learnMarathon => 'Марафон';

  @override
  String get learnMarathonDesc => 'Барча саволлар кетма-кет';

  @override
  String get learnSaved => 'Сақланган саволлар';

  @override
  String get learnSavedDesc => 'Ўзингиз белгилаган саволлар';

  @override
  String get learnKeywords => 'Калит сўзлар';

  @override
  String get learnKeywordsDesc => 'Рақам ва қоидаларни осон эслаб қолиш';

  @override
  String get keywordsTitle => 'Калит сўзлар';

  @override
  String get keywordsAll => 'Ҳаммаси';

  @override
  String keywordsProgress(int known, int total) {
    return '$total тадан $known таси ёдланди';
  }

  @override
  String get keywordsStart => 'Ёдлашни бошлаш';

  @override
  String get keywordsRepeatAll => 'Ҳаммасини такрорлаш';

  @override
  String get keywordsKnown => 'Ёдланди';

  @override
  String keywordsClause(String numbers) {
    return 'ЙҲҚ, $numbers-банд';
  }

  @override
  String keywordsAnnex(String numbers) {
    return 'ЙҲҚ, $numbers-илова';
  }

  @override
  String keywordsReviewNote(String date) {
    return 'Йўл ҳаракати қоидалари матни ($date таҳрири) билан солиштирилган. Инструктор ҳали текширмаган';
  }

  @override
  String get keywordsDrillTitle => 'Ёдлаш';

  @override
  String get keywordsRecallHint => 'Калитини эсланг, кейин жавобни очинг';

  @override
  String get keywordsReveal => 'Жавобни кўрсатиш';

  @override
  String get keywordsAgain => 'Яна такрорлаш';

  @override
  String get keywordsRemembered => 'Эсладим';

  @override
  String get keywordsDoneTitle => 'Баракалла!';

  @override
  String keywordsDoneBody(int count) {
    return '$count та калит сўзни эсладингиз. Эртага яна бир марта такрорланг.';
  }

  @override
  String get topicLengthTitle => 'Нечта савол ечасиз?';

  @override
  String topicLengthCount(int count) {
    return '$count та савол';
  }

  @override
  String topicLengthAll(int count) {
    return 'Ҳаммаси ($count та)';
  }

  @override
  String get savedTitle => 'Сақланган саволлар';

  @override
  String get savedEmptyTitle => 'Сақланган савол йўқ';

  @override
  String get savedEmptyBody =>
      'Тест пайтида белги тугмасини боссангиз, савол шу ерда сақланади.';

  @override
  String savedStart(int count) {
    return 'Машқни бошлаш ($count)';
  }

  @override
  String get savedAdd => 'Саволни сақлаш';

  @override
  String get savedRemove => 'Сақланганлардан олиб ташлаш';

  @override
  String get marathonTitle => 'Марафон';

  @override
  String marathonProgress(int done, int total) {
    return '$done / $total савол ечилди';
  }

  @override
  String marathonScore(int correct, int answered) {
    return 'Тўғри жавоблар: $correct / $answered';
  }

  @override
  String marathonHint(int count) {
    return 'Барча саволлар бир мартадан берилади, ҳар босқичда $count тагача савол. Истаган пайт тўхтаб, кейин давом эттиришингиз мумкин.';
  }

  @override
  String get marathonStart => 'Марафонни бошлаш';

  @override
  String get marathonContinue => 'Давом эттириш';

  @override
  String get marathonFinished => 'Марафон якунланди!';

  @override
  String get marathonRestart => 'Бошидан бошлаш';

  @override
  String get marathonRestartTitle => 'Марафон бошидан бошлансинми?';

  @override
  String get marathonRestartBody =>
      'Марафон ҳисоби нолдан бошланади. Жавобларингиз статистикада сақланиб қолади.';

  @override
  String get searchTitle => 'Қидирув';

  @override
  String get searchHint => 'Савол ёки белги…';

  @override
  String get searchClear => 'Тозалаш';

  @override
  String get searchIntro =>
      'Лотин, кирилл ёки рус тилида ёзинг. Қидирув интернетсиз ишлайди.';

  @override
  String get searchNothingTitle => 'Ҳеч нарса топилмади';

  @override
  String get searchNothingBody => 'Бошқа сўз билан ёки қисқароқ ёзиб кўринг.';

  @override
  String get searchQuestions => 'Саволлар';

  @override
  String get quizOtherOptions => 'Бошқа вариантлар нега нотўғри';

  @override
  String get questionSourceAction => 'Манба ва қоида';

  @override
  String get questionSourceTitle => 'Савол манбаси';

  @override
  String get questionSourceOrigin => 'Келиб чиқиши';

  @override
  String get questionSourceRules => 'Асос бўлган қоида';

  @override
  String questionSourceRule(String document, String version, String clause) {
    return '$document ($version), $clause-банд';
  }

  @override
  String get questionSourceCode => 'Савол коди';

  @override
  String get questionReviewTitle => 'Текширув';

  @override
  String get questionReviewInstructor => 'Малакали инструктор текширган';

  @override
  String get questionReviewRulesText =>
      'Йўл ҳаракати қоидалари матни билан солиштирилган. Инструктор текширмаган';

  @override
  String get questionReviewNone => 'Ҳали текширилмаган';

  @override
  String get questionImageUndescribed => 'Савол расми, тавсифи ҳали йўқ';

  @override
  String get sourceKindOfficial => 'Расмий манба';

  @override
  String get sourceKindPartner => 'Ҳамкор лицензияси асосида';

  @override
  String get sourceKindInHouse => 'PravaGO муаллифлари тузган';

  @override
  String get sourceKindSynthetic => 'Фақат синов учун';

  @override
  String updateVersion(int version) {
    return 'Саволлар базаси: $version-версия';
  }

  @override
  String get updateNoContent => 'Саволлар базаси юкланмаган';

  @override
  String get updateCheck => 'Янгиланишни текшириш';

  @override
  String get updateChecking => 'Текширилмоқда…';

  @override
  String get updateDownload => 'Юклаб олиш';

  @override
  String get updateUpToDate => 'Сизда энг янги саволлар базаси бор.';

  @override
  String get updateNothingYet => 'Ҳозирча юклаб олинадиган материал йўқ.';

  @override
  String get updateReady =>
      'Янги саволлар юкланди. Иловани қайта очганингизда ишлайди.';

  @override
  String get updateInstalled => 'Саволлар базаси юкланди.';

  @override
  String get updateFailed => 'Янгилаб бўлмади. Кейинроқ уриниб кўринг.';

  @override
  String get updateLargeTitle => 'Катта ҳажмли янгиланиш';

  @override
  String updateLargeBody(int megabytes) {
    return 'Ҳажми тахминан $megabytes МБ. Wi-Fi орқали юклаб олиш тавсия этилади.';
  }

  @override
  String get animationLabel => 'Ҳаракат тартиби анимацияси';

  @override
  String get animationPlay => 'Давом эттириш';

  @override
  String get animationPause => 'Пауза';

  @override
  String get animationReplay => 'Қайта кўриш';

  @override
  String get animationTimeline => 'Анимация вақти';

  @override
  String get animationShowOriginal => 'Асл расм';

  @override
  String get animationShow => 'Анимация';

  @override
  String animationStep(int step, int total, String who) {
    return '$step / $total · $who';
  }

  @override
  String get sceneActorSedan => 'Қизил автомобиль';

  @override
  String get sceneActorBlue => 'Кўк автомобиль';

  @override
  String get sceneActorWhite => 'Оқ автомобиль';

  @override
  String get sceneActorBlack => 'Қора автомобиль';

  @override
  String get sceneActorGreen => 'Яшил автомобиль';

  @override
  String get sceneActorYellow => 'Сариқ автомобиль';

  @override
  String get sceneActorViolet => 'Бинафша автомобиль';

  @override
  String get sceneActorMoto => 'Мотоцикл';

  @override
  String get sceneActorTruck => 'Юк автомобили';

  @override
  String get sceneActorBus => 'Автобус';

  @override
  String get sceneActorTram => 'Трамвай';

  @override
  String get sceneActorAmbulance => 'Тез ёрдам';

  @override
  String get sceneActorPerson => 'Пиёда';

  @override
  String get sceneActorCycle => 'Велосипедчи';

  @override
  String get scenePhaseWhiteApproaches =>
      'Оқ автомобиль тўхташ чизиғига яқинлашади';

  @override
  String get scenePhaseWaitRedAmber => 'Қизил ва сариқ · Кутиш';

  @override
  String get scenePhaseWaitRed => 'Қизил чироқ · Кутиш';

  @override
  String get scenePhaseCheckBothSignals =>
      'Иккала йўналишдаги светофорни текширинг';

  @override
  String get scenePhasePedestrianWaits => 'Пиёда · Ажратувчи чизиқда кутиш';

  @override
  String get scenePhaseExitBlocked => 'Чиқиш банд · Кутиш';

  @override
  String get sceneRouteStraight => 'Тўғрига';

  @override
  String get sceneRouteLeft => 'Чапга';

  @override
  String get sceneRouteRight => 'Ўнгга';

  @override
  String get sceneRouteUturn => 'Қайрилиш';

  @override
  String get sceneRouteRoad1 => '1-йўл';

  @override
  String get sceneRouteRoad2 => '2-йўл';

  @override
  String get sceneRouteLaneRight => 'Ўнг бўлак';

  @override
  String get sceneRouteLaneMiddle => 'Ўрта бўлак';

  @override
  String get sceneRouteLaneLeft => 'Чап бўлак';

  @override
  String get lockedTitle => 'Ҳисобга киринг';

  @override
  String lockedBody(int topics, int tickets) {
    return 'Ҳисобсиз дастлабки $topics та мавзу ва $tickets та билет очиқ. Қолган барча бўлимлар Профил орқали ҳисобга кирганингиздан кейин очилади. Натижаларингиз сақланиб қолади.';
  }

  @override
  String get lockedAction => 'Профилга ўтиш';

  @override
  String get lockedLabel => 'Ҳисобга кириш керак';

  @override
  String lockedSemantics(String title) {
    return '$title, ҳисобга кириш керак';
  }

  @override
  String profileGuestLimitedHint(int topics, int tickets) {
    return 'Ҳозир $topics та мавзу ва $tickets та билет очиқ. Ҳисобга кирсангиз, барча бўлимлар очилади ва натижаларингиз бошқа қурилмаларда ҳам сақланади.';
  }

  @override
  String get duelTitle => 'Дуэл';

  @override
  String get duelEntryDesc =>
      'Бошқа ўқувчи билан беллашинг, рейтингингизни оширинг';

  @override
  String get duelSignInTitle => 'Рейтингли дуэл учун ҳисоб керак';

  @override
  String get duelSignInBody =>
      'Рейтинг ҳисобингизга боғланади. Бошқа ўйинчилар исмингизни ҳам, рақамингизни ҳам кўрмайди, фақат тахаллусингизни кўради.';

  @override
  String get duelRating => 'Рейтинг';

  @override
  String get duelProvisional =>
      'Дастлабки рейтинг: биринчи 10 та дуэлда тезроқ ўзгаради';

  @override
  String duelRank(int rank) {
    return '$rank-ўрин';
  }

  @override
  String get duelWins => 'Ғалаба';

  @override
  String get duelDraws => 'Дуранг';

  @override
  String get duelLosses => 'Мағлубият';

  @override
  String get duelChangeNickname => 'Бошқа тахаллус танлаш';

  @override
  String get duelStart => 'Рақиб топиш';

  @override
  String get duelContinue => 'Дуэлни давом эттириш';

  @override
  String get duelRules =>
      'Иккалангизга бир хил 10 та савол ва 5 дақиқа берилади. Кўпроқ тўғри жавоб берган ютади, тенг бўлса тезроқ тугатган.';

  @override
  String get duelHistory => 'Охирги дуэллар';

  @override
  String get duelHistoryEmpty => 'Ҳали дуэл ўйнамагансиз.';

  @override
  String get duelLeaderboard => 'Рейтинг жадвали';

  @override
  String duelLeaderboardEmpty(int count) {
    return 'Жадвалга кириш учун камида $count та рейтингли дуэл ўйнаш керак. Ҳозирча ҳеч ким йўқ.';
  }

  @override
  String duelLeaderboardNotYet(int count) {
    return 'Жадвалга кириш учун яна $count та рейтингли дуэл ўйнанг.';
  }

  @override
  String duelGames(int count) {
    return '$count та дуэл';
  }

  @override
  String get duelSearching => 'Рақиб қидирилмоқда';

  @override
  String get duelSearchingBody => 'Рейтинги сизга яқин ўйинчини қидиряпмиз.';

  @override
  String get duelNobody =>
      'Ҳозир бу ерда рақиб йўқ. Саволларга ҳозироқ жавоб берсангиз, 48 соат ичида рақиб худди шу саволларни ишлайди ва натижа ўшанда чиқади.';

  @override
  String get duelPlayNow => 'Ҳозир ўйнаш';

  @override
  String get duelYou => 'Сиз';

  @override
  String get duelOpponent => 'Рақиб';

  @override
  String get duelOpponentUnknown => 'Рақиб кутилмоқда';

  @override
  String get duelOpponentDeleted => 'Ўчирилган ҳисоб';

  @override
  String duelStartsIn(int seconds) {
    return 'Бошланишига $seconds сония';
  }

  @override
  String duelTimeLeft(String time) {
    return 'Қолган вақт: $time';
  }

  @override
  String duelScoreSemantics(String name, int answered, int correct) {
    return '$name: $answered та жавоб, $correct таси тўғри';
  }

  @override
  String get duelReconnecting =>
      'Алоқа узилди, қайта уланмоқда. Вақт кетмоқда.';

  @override
  String get duelWaitLive => 'Рақиб ҳали ўйнаяпти';

  @override
  String get duelWaitOpen => 'Жавобларингиз сақланди';

  @override
  String get duelWaitOpenBody =>
      '48 соат ичида рақиб топилса, натижа ва рейтинг дуэллар рўйхатида чиқади. Топилмаса, рейтингингиз ўзгармайди.';

  @override
  String get duelWin => 'Ғалаба!';

  @override
  String get duelDraw => 'Дуранг';

  @override
  String get duelLoss => 'Бу сафар рақиб ютди';

  @override
  String get duelExpired => 'Рақиб топилмади, рейтинг ўзгармади';

  @override
  String get duelNotRatedFast =>
      'Жавоблар жуда тез берилгани учун бу дуэл рейтингга ҳисобланмади.';

  @override
  String get duelNotRated => 'Бу дуэл рейтингга ҳисобланмади.';

  @override
  String get duelOpponentResigned => 'Рақиб таслим бўлди';

  @override
  String duelRatingChange(int before, int after) {
    return 'Рейтинг: $before → $after';
  }

  @override
  String get duelReview => 'Саволлар';

  @override
  String get duelAgain => 'Яна дуэл';

  @override
  String get duelLeaveTitle => 'Таслим бўласизми?';

  @override
  String get duelLeaveBody =>
      'Ҳозир чиқсангиз, дуэлда ютқазган бўласиз ва рейтингингиз камаяди.';

  @override
  String get duelLeaveAloneBody =>
      'Ҳозир чиқсангиз, шу пайтгача берган жавобларингиз якуний натижа бўлиб қолади.';

  @override
  String get duelLeaveConfirm => 'Чиқиш';

  @override
  String get duelErrTooMany =>
      '5 та дуэлингиз рақиб кутмоқда. Аввал улардан бири тугаши керак.';

  @override
  String get duelErrContent =>
      'Саволлар тўпламингиз сервер билан мос эмас. Профил бўлимида янгиланишни текширинг.';

  @override
  String get duelRetry => 'Қайта уриниш';

  @override
  String get duelBotPlay => 'Бот билан ўйнаш';

  @override
  String get duelBotPick => 'Бот даражасини танланг';

  @override
  String get duelBotNote =>
      'Бот — компьютер рақиб. Интернет керак эмас, рейтинг ўзгармайди.';

  @override
  String get duelBotEasy => 'Осон';

  @override
  String get duelBotMedium => 'Ўрта';

  @override
  String get duelBotHard => 'Қийин';

  @override
  String duelBotName(String level) {
    return 'Бот · $level';
  }

  @override
  String get duelLeaveBotBody =>
      'Ҳозир чиқсангиз, бот ютган ҳисобланади. Рейтингингиз ўзгармайди.';

  @override
  String get duelNotRatedBot => 'Бот билан дуэл рейтингни ўзгартирмайди.';
}
