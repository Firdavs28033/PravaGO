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
}
