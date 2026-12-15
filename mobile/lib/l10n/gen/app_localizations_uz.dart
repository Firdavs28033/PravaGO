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
  String get foundationNoticeTitle => 'Ilova ishlab chiqilmoqda';

  @override
  String get foundationNoticeBody =>
      'Testlar, biletlar va imtihon simulyatori tekshirilgan kontent ulangandan soʻng ochiladi.';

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
  String get profileGuestHint =>
      'Hisob yaratish keyingi bosqichda qoʻshiladi. Hozir maʼlumotlar faqat shu qurilmada saqlanadi.';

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
      'Tasdiqlangan kontent paketi topilmadi. U ilovaning keyingi yangilanishida qoʻshiladi.';

  @override
  String get contentExpiredBanner =>
      'Oʻquv materiallari eskirgan boʻlishi mumkin. Internetga ulanganingizda yangilanadi.';

  @override
  String get syntheticContentNote =>
      'Sinov kontenti: bu haqiqiy imtihon savollari emas';

  @override
  String get examIntroTitle => 'Imtihon simulyatori';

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
  String get examUnanswered => 'Javobsiz';

  @override
  String examTimeUsed(String time) {
    return 'Sarflangan vaqt: $time';
  }

  @override
  String get examPerQuestion => 'Savollar boʻyicha natija';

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
  String readinessNeedMore(int count) {
    return 'Baholash uchun kamida $count ta turli savolga javob bering';
  }

  @override
  String get statsDailyAccuracy => 'Kunlik aniqlik';

  @override
  String get statsTopicNoData => 'Hali javob yoʻq';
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
  String get foundationNoticeTitle => 'Илова ишлаб чиқилмоқда';

  @override
  String get foundationNoticeBody =>
      'Тестлар, билетлар ва имтиҳон симулятори текширилган контент улангандан сўнг очилади.';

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
  String get profileGuestHint =>
      'Ҳисоб яратиш кейинги босқичда қўшилади. Ҳозир маълумотлар фақат шу қурилмада сақланади.';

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
      'Тасдиқланган контент пакети топилмади. У илованинг кейинги янгиланишида қўшилади.';

  @override
  String get contentExpiredBanner =>
      'Ўқув материаллари эскирган бўлиши мумкин. Интернетга уланганингизда янгиланади.';

  @override
  String get syntheticContentNote =>
      'Синов контенти: бу ҳақиқий имтиҳон саволлари эмас';

  @override
  String get examIntroTitle => 'Имтиҳон симулятори';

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
  String get examUnanswered => 'Жавобсиз';

  @override
  String examTimeUsed(String time) {
    return 'Сарфланган вақт: $time';
  }

  @override
  String get examPerQuestion => 'Саволлар бўйича натижа';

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
  String readinessNeedMore(int count) {
    return 'Баҳолаш учун камида $count та турли саволга жавоб беринг';
  }

  @override
  String get statsDailyAccuracy => 'Кунлик аниқлик';

  @override
  String get statsTopicNoData => 'Ҳали жавоб йўқ';
}
