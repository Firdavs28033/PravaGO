import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ru.dart';
import 'app_localizations_uz.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ru'),
    Locale('uz'),
    Locale.fromSubtags(languageCode: 'uz', scriptCode: 'Cyrl'),
  ];

  /// No description provided for @appName.
  ///
  /// In uz, this message translates to:
  /// **'PravaGO'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In uz, this message translates to:
  /// **'AI yordamida haydovchilik imtihoniga tayyorlaning'**
  String get appTagline;

  /// No description provided for @continueAction.
  ///
  /// In uz, this message translates to:
  /// **'Davom etish'**
  String get continueAction;

  /// No description provided for @nextAction.
  ///
  /// In uz, this message translates to:
  /// **'Keyingi'**
  String get nextAction;

  /// No description provided for @backAction.
  ///
  /// In uz, this message translates to:
  /// **'Orqaga'**
  String get backAction;

  /// No description provided for @closeAction.
  ///
  /// In uz, this message translates to:
  /// **'Yopish'**
  String get closeAction;

  /// No description provided for @skipAction.
  ///
  /// In uz, this message translates to:
  /// **'Oʻtkazib yuborish'**
  String get skipAction;

  /// No description provided for @startAction.
  ///
  /// In uz, this message translates to:
  /// **'Boshlash'**
  String get startAction;

  /// No description provided for @soonBadge.
  ///
  /// In uz, this message translates to:
  /// **'Tez kunda'**
  String get soonBadge;

  /// No description provided for @syntheticBadge.
  ///
  /// In uz, this message translates to:
  /// **'SINTETIK'**
  String get syntheticBadge;

  /// No description provided for @featureSoonSemantics.
  ///
  /// In uz, this message translates to:
  /// **'{feature}. Tez kunda mavjud boʻladi'**
  String featureSoonSemantics(String feature);

  /// No description provided for @languageTitle.
  ///
  /// In uz, this message translates to:
  /// **'Tilni tanlang'**
  String get languageTitle;

  /// No description provided for @languageSubtitle.
  ///
  /// In uz, this message translates to:
  /// **'Ilova tilini keyinroq Profil boʻlimida oʻzgartirishingiz mumkin.'**
  String get languageSubtitle;

  /// No description provided for @languageUzLatin.
  ///
  /// In uz, this message translates to:
  /// **'Oʻzbekcha (lotin)'**
  String get languageUzLatin;

  /// No description provided for @languageUzCyrillic.
  ///
  /// In uz, this message translates to:
  /// **'Ўзбекча (кирилл)'**
  String get languageUzCyrillic;

  /// No description provided for @languageRussian.
  ///
  /// In uz, this message translates to:
  /// **'Русский'**
  String get languageRussian;

  /// No description provided for @onboardingTitle1.
  ///
  /// In uz, this message translates to:
  /// **'Haydovchilik sari birinchi qadam!'**
  String get onboardingTitle1;

  /// No description provided for @onboardingBody1.
  ///
  /// In uz, this message translates to:
  /// **'Yoʻl harakati qoidalarini oʻrganing, testlar ishlang va imtihonga ishonch bilan tayyorlaning.'**
  String get onboardingBody1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In uz, this message translates to:
  /// **'Vaziyatni koʻrib tushuning'**
  String get onboardingTitle2;

  /// No description provided for @onboardingBody2.
  ///
  /// In uz, this message translates to:
  /// **'Interaktiv chorrahalar murakkab qoidalarni chizma va harakat orqali tushuntiradi.'**
  String get onboardingBody2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In uz, this message translates to:
  /// **'Sizga moslashgan reja'**
  String get onboardingTitle3;

  /// No description provided for @onboardingBody3.
  ///
  /// In uz, this message translates to:
  /// **'Xatolaringiz tahlil qilinadi va mashgʻulotlar zaif mavzularingizga yoʻnaltiriladi.'**
  String get onboardingBody3;

  /// No description provided for @onboardingSoonNote.
  ///
  /// In uz, this message translates to:
  /// **'Bu imkoniyat keyingi bosqichlarda qoʻshiladi.'**
  String get onboardingSoonNote;

  /// No description provided for @onboardingPageSemantics.
  ///
  /// In uz, this message translates to:
  /// **'{current}-sahifa, jami {total}'**
  String onboardingPageSemantics(int current, int total);

  /// No description provided for @categoryTitle.
  ///
  /// In uz, this message translates to:
  /// **'Toifani tanlang'**
  String get categoryTitle;

  /// No description provided for @categorySubtitle.
  ///
  /// In uz, this message translates to:
  /// **'Tayyorgarlik rejasi tanlangan haydovchilik guvohnomasi toifasiga moslanadi.'**
  String get categorySubtitle;

  /// No description provided for @categoryB.
  ///
  /// In uz, this message translates to:
  /// **'B toifasi'**
  String get categoryB;

  /// No description provided for @categoryBDesc.
  ///
  /// In uz, this message translates to:
  /// **'Yengil avtomobil'**
  String get categoryBDesc;

  /// No description provided for @categoryA1.
  ///
  /// In uz, this message translates to:
  /// **'A1 toifasi'**
  String get categoryA1;

  /// No description provided for @categoryA1Desc.
  ///
  /// In uz, this message translates to:
  /// **'Yengil mototsikl'**
  String get categoryA1Desc;

  /// No description provided for @categoryMoreSoon.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa toifalar imtihon parametrlari tasdiqlangach qoʻshiladi.'**
  String get categoryMoreSoon;

  /// No description provided for @navHome.
  ///
  /// In uz, this message translates to:
  /// **'Bosh sahifa'**
  String get navHome;

  /// No description provided for @navLearn.
  ///
  /// In uz, this message translates to:
  /// **'Oʻqish'**
  String get navLearn;

  /// No description provided for @navStats.
  ///
  /// In uz, this message translates to:
  /// **'Statistika'**
  String get navStats;

  /// No description provided for @navProfile.
  ///
  /// In uz, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @homeGreeting.
  ///
  /// In uz, this message translates to:
  /// **'Xush kelibsiz!'**
  String get homeGreeting;

  /// No description provided for @homeCategoryLine.
  ///
  /// In uz, this message translates to:
  /// **'{category} toifasi boʻyicha tayyorgarlik'**
  String homeCategoryLine(String category);

  /// No description provided for @homeNoCategory.
  ///
  /// In uz, this message translates to:
  /// **'Toifa tanlanmagan'**
  String get homeNoCategory;

  /// No description provided for @readinessTitle.
  ///
  /// In uz, this message translates to:
  /// **'Imtihonga tayyorgarlik'**
  String get readinessTitle;

  /// No description provided for @readinessNotYet.
  ///
  /// In uz, this message translates to:
  /// **'Hali baholanmagan'**
  String get readinessNotYet;

  /// No description provided for @readinessExplain.
  ///
  /// In uz, this message translates to:
  /// **'Bu oʻquv koʻrsatkichi testlarni ishlaganingizdan soʻng hisoblanadi. U rasmiy imtihon natijasini kafolatlamaydi.'**
  String get readinessExplain;

  /// No description provided for @featureTests.
  ///
  /// In uz, this message translates to:
  /// **'Testlar'**
  String get featureTests;

  /// No description provided for @featureTestsDesc.
  ///
  /// In uz, this message translates to:
  /// **'Mavzular boʻyicha'**
  String get featureTestsDesc;

  /// No description provided for @featureTickets.
  ///
  /// In uz, this message translates to:
  /// **'Biletlar'**
  String get featureTickets;

  /// No description provided for @featureTicketsDesc.
  ///
  /// In uz, this message translates to:
  /// **'Bilet boʻyicha mashq'**
  String get featureTicketsDesc;

  /// No description provided for @featureExam.
  ///
  /// In uz, this message translates to:
  /// **'Imtihon'**
  String get featureExam;

  /// No description provided for @featureExamDesc.
  ///
  /// In uz, this message translates to:
  /// **'Simulyator'**
  String get featureExamDesc;

  /// No description provided for @featureMentor.
  ///
  /// In uz, this message translates to:
  /// **'AI instruktor'**
  String get featureMentor;

  /// No description provided for @featureMentorDesc.
  ///
  /// In uz, this message translates to:
  /// **'Savol va tushuntirish'**
  String get featureMentorDesc;

  /// No description provided for @dailyTaskTitle.
  ///
  /// In uz, this message translates to:
  /// **'Bugungi vazifa'**
  String get dailyTaskTitle;

  /// No description provided for @dailyTaskEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Kunlik vazifalar oʻquv rejangiz tuzilgach shu yerda paydo boʻladi.'**
  String get dailyTaskEmpty;

  /// No description provided for @foundationNoticeTitle.
  ///
  /// In uz, this message translates to:
  /// **'Ilova ishlab chiqilmoqda'**
  String get foundationNoticeTitle;

  /// No description provided for @foundationNoticeBody.
  ///
  /// In uz, this message translates to:
  /// **'Testlar, biletlar va imtihon simulyatori tekshirilgan kontent ulangandan soʻng ochiladi.'**
  String get foundationNoticeBody;

  /// No description provided for @learnTitle.
  ///
  /// In uz, this message translates to:
  /// **'Oʻqish'**
  String get learnTitle;

  /// No description provided for @learnSubtitle.
  ///
  /// In uz, this message translates to:
  /// **'Mavzular, yoʻl belgilari va interaktiv mashqlar'**
  String get learnSubtitle;

  /// No description provided for @learnTopics.
  ///
  /// In uz, this message translates to:
  /// **'Mavzular boʻyicha testlar'**
  String get learnTopics;

  /// No description provided for @learnTopicsDesc.
  ///
  /// In uz, this message translates to:
  /// **'Har bir qoida boʻlimi alohida'**
  String get learnTopicsDesc;

  /// No description provided for @learnSigns.
  ///
  /// In uz, this message translates to:
  /// **'Yoʻl belgilari'**
  String get learnSigns;

  /// No description provided for @learnSignsDesc.
  ///
  /// In uz, this message translates to:
  /// **'Belgilar ensiklopediyasi'**
  String get learnSignsDesc;

  /// No description provided for @learnTrafficLab.
  ///
  /// In uz, this message translates to:
  /// **'Interaktiv chorrahalar'**
  String get learnTrafficLab;

  /// No description provided for @learnTrafficLabDesc.
  ///
  /// In uz, this message translates to:
  /// **'Traffic Lab: navbatni oʻzingiz aniqlang'**
  String get learnTrafficLabDesc;

  /// No description provided for @learnJourney.
  ///
  /// In uz, this message translates to:
  /// **'Oʻquv yoʻli'**
  String get learnJourney;

  /// No description provided for @learnJourneyDesc.
  ///
  /// In uz, this message translates to:
  /// **'Bosqichma-bosqich reja'**
  String get learnJourneyDesc;

  /// No description provided for @learnMistakes.
  ///
  /// In uz, this message translates to:
  /// **'Xatolar ustida ishlash'**
  String get learnMistakes;

  /// No description provided for @learnMistakesDesc.
  ///
  /// In uz, this message translates to:
  /// **'Takrorlash aqlli jadval asosida'**
  String get learnMistakesDesc;

  /// No description provided for @learnExam.
  ///
  /// In uz, this message translates to:
  /// **'Imtihon simulyatori'**
  String get learnExam;

  /// No description provided for @learnExamDesc.
  ///
  /// In uz, this message translates to:
  /// **'Imtihon formatidagi mashq'**
  String get learnExamDesc;

  /// No description provided for @statsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Mening natijalarim'**
  String get statsTitle;

  /// No description provided for @statsEmptyTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hali natijalar yoʻq'**
  String get statsEmptyTitle;

  /// No description provided for @statsEmptyBody.
  ///
  /// In uz, this message translates to:
  /// **'Birinchi testni ishlaganingizdan soʻng statistikangiz shu yerda koʻrinadi.'**
  String get statsEmptyBody;

  /// No description provided for @statsAnswered.
  ///
  /// In uz, this message translates to:
  /// **'Jami savol'**
  String get statsAnswered;

  /// No description provided for @statsCorrect.
  ///
  /// In uz, this message translates to:
  /// **'Toʻgʻri'**
  String get statsCorrect;

  /// No description provided for @statsWrong.
  ///
  /// In uz, this message translates to:
  /// **'Xato'**
  String get statsWrong;

  /// No description provided for @statsWeekly.
  ///
  /// In uz, this message translates to:
  /// **'Haftalik faollik'**
  String get statsWeekly;

  /// No description provided for @statsReadiness.
  ///
  /// In uz, this message translates to:
  /// **'Tayyorgarlik darajasi'**
  String get statsReadiness;

  /// No description provided for @dayMon.
  ///
  /// In uz, this message translates to:
  /// **'Du'**
  String get dayMon;

  /// No description provided for @dayTue.
  ///
  /// In uz, this message translates to:
  /// **'Se'**
  String get dayTue;

  /// No description provided for @dayWed.
  ///
  /// In uz, this message translates to:
  /// **'Ch'**
  String get dayWed;

  /// No description provided for @dayThu.
  ///
  /// In uz, this message translates to:
  /// **'Pa'**
  String get dayThu;

  /// No description provided for @dayFri.
  ///
  /// In uz, this message translates to:
  /// **'Ju'**
  String get dayFri;

  /// No description provided for @daySat.
  ///
  /// In uz, this message translates to:
  /// **'Sh'**
  String get daySat;

  /// No description provided for @daySun.
  ///
  /// In uz, this message translates to:
  /// **'Ya'**
  String get daySun;

  /// No description provided for @profileTitle.
  ///
  /// In uz, this message translates to:
  /// **'Profil'**
  String get profileTitle;

  /// No description provided for @profileGuest.
  ///
  /// In uz, this message translates to:
  /// **'Mehmon'**
  String get profileGuest;

  /// No description provided for @profileTelegramAccount.
  ///
  /// In uz, this message translates to:
  /// **'Telegram hisobi'**
  String get profileTelegramAccount;

  /// No description provided for @profileGuestHint.
  ///
  /// In uz, this message translates to:
  /// **'Natijalaringiz hozircha faqat shu qurilmada. Hisobga kirsangiz, ular boshqa qurilmalarda ham saqlanadi.'**
  String get profileGuestHint;

  /// No description provided for @settingsSection.
  ///
  /// In uz, this message translates to:
  /// **'Sozlamalar'**
  String get settingsSection;

  /// No description provided for @settingsLanguage.
  ///
  /// In uz, this message translates to:
  /// **'Til'**
  String get settingsLanguage;

  /// No description provided for @settingsTheme.
  ///
  /// In uz, this message translates to:
  /// **'Koʻrinish'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In uz, this message translates to:
  /// **'Tizim boʻyicha'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In uz, this message translates to:
  /// **'Yorugʻ'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In uz, this message translates to:
  /// **'Qorongʻi'**
  String get themeDark;

  /// No description provided for @settingsReducedMotion.
  ///
  /// In uz, this message translates to:
  /// **'Animatsiyalarni kamaytirish'**
  String get settingsReducedMotion;

  /// No description provided for @settingsReducedMotionHint.
  ///
  /// In uz, this message translates to:
  /// **'Kuchsiz qurilmalar va qulaylik uchun'**
  String get settingsReducedMotionHint;

  /// No description provided for @settingsCategory.
  ///
  /// In uz, this message translates to:
  /// **'Toifa'**
  String get settingsCategory;

  /// No description provided for @premiumTitle.
  ///
  /// In uz, this message translates to:
  /// **'PravaGO Premium'**
  String get premiumTitle;

  /// No description provided for @premiumBody.
  ///
  /// In uz, this message translates to:
  /// **'Toʻliq imkoniyatlar keyingi bosqichlarda'**
  String get premiumBody;

  /// No description provided for @aboutSection.
  ///
  /// In uz, this message translates to:
  /// **'Ilova haqida'**
  String get aboutSection;

  /// No description provided for @versionLabel.
  ///
  /// In uz, this message translates to:
  /// **'Versiya {version}'**
  String versionLabel(String version);

  /// No description provided for @environmentLabel.
  ///
  /// In uz, this message translates to:
  /// **'Muhit: {flavor}'**
  String environmentLabel(String flavor);

  /// No description provided for @devGalleryEntry.
  ///
  /// In uz, this message translates to:
  /// **'Komponentlar galereyasi'**
  String get devGalleryEntry;

  /// No description provided for @devGalleryEntryHint.
  ///
  /// In uz, this message translates to:
  /// **'Faqat ishlab chiquvchilar uchun'**
  String get devGalleryEntryHint;

  /// No description provided for @devGalleryBanner.
  ///
  /// In uz, this message translates to:
  /// **'Bu sahifadagi barcha maʼlumotlar sintetik va faqat dizaynni koʻrish uchun.'**
  String get devGalleryBanner;

  /// No description provided for @galleryQuestion.
  ///
  /// In uz, this message translates to:
  /// **'Savol kartasi'**
  String get galleryQuestion;

  /// No description provided for @galleryReadiness.
  ///
  /// In uz, this message translates to:
  /// **'Tayyorgarlik indikatori'**
  String get galleryReadiness;

  /// No description provided for @galleryDailyTask.
  ///
  /// In uz, this message translates to:
  /// **'Kunlik vazifa'**
  String get galleryDailyTask;

  /// No description provided for @galleryTopics.
  ///
  /// In uz, this message translates to:
  /// **'Mavzu kartalari'**
  String get galleryTopics;

  /// No description provided for @galleryChart.
  ///
  /// In uz, this message translates to:
  /// **'Progress grafigi'**
  String get galleryChart;

  /// No description provided for @galleryPremium.
  ///
  /// In uz, this message translates to:
  /// **'Premium karta'**
  String get galleryPremium;

  /// No description provided for @galleryMentor.
  ///
  /// In uz, this message translates to:
  /// **'AI Mentor'**
  String get galleryMentor;

  /// No description provided for @galleryTrafficLab.
  ///
  /// In uz, this message translates to:
  /// **'Traffic Lab'**
  String get galleryTrafficLab;

  /// No description provided for @galleryJourney.
  ///
  /// In uz, this message translates to:
  /// **'Oʻquv yoʻli (Journey)'**
  String get galleryJourney;

  /// No description provided for @checkAction.
  ///
  /// In uz, this message translates to:
  /// **'Tekshirish'**
  String get checkAction;

  /// No description provided for @answerCorrect.
  ///
  /// In uz, this message translates to:
  /// **'Toʻgʻri javob'**
  String get answerCorrect;

  /// No description provided for @answerWrong.
  ///
  /// In uz, this message translates to:
  /// **'Notoʻgʻri javob'**
  String get answerWrong;

  /// No description provided for @premiumCta.
  ///
  /// In uz, this message translates to:
  /// **'Premiumga oʻtish'**
  String get premiumCta;

  /// No description provided for @mentorInputHint.
  ///
  /// In uz, this message translates to:
  /// **'Savolingizni yozing…'**
  String get mentorInputHint;

  /// No description provided for @learnTickets.
  ///
  /// In uz, this message translates to:
  /// **'Biletlar'**
  String get learnTickets;

  /// No description provided for @learnTicketsDesc.
  ///
  /// In uz, this message translates to:
  /// **'Imtihon formatidagi 20 savollik toʻplamlar'**
  String get learnTicketsDesc;

  /// No description provided for @topicsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Mavzular'**
  String get topicsTitle;

  /// No description provided for @topicQuestionCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta savol'**
  String topicQuestionCount(int count);

  /// No description provided for @topicProgressLabel.
  ///
  /// In uz, this message translates to:
  /// **'{correct} / {total} toʻgʻri'**
  String topicProgressLabel(int correct, int total);

  /// No description provided for @ticketsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Biletlar'**
  String get ticketsTitle;

  /// No description provided for @ticketBestScore.
  ///
  /// In uz, this message translates to:
  /// **'Eng yaxshi natija: {score} / {total}'**
  String ticketBestScore(int score, int total);

  /// No description provided for @ticketNotStarted.
  ///
  /// In uz, this message translates to:
  /// **'Hali yechilmagan'**
  String get ticketNotStarted;

  /// No description provided for @mistakesTitle.
  ///
  /// In uz, this message translates to:
  /// **'Xatolar ustida ishlash'**
  String get mistakesTitle;

  /// No description provided for @mistakesEmptyTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha xato yoʻq'**
  String get mistakesEmptyTitle;

  /// No description provided for @mistakesEmptyBody.
  ///
  /// In uz, this message translates to:
  /// **'Testlarni yechishda davom eting. Xato qilgan savollaringiz shu yerda toʻplanadi.'**
  String get mistakesEmptyBody;

  /// No description provided for @mistakesCount.
  ///
  /// In uz, this message translates to:
  /// **'Takrorlash kerak: {count} ta savol'**
  String mistakesCount(int count);

  /// No description provided for @mistakesStart.
  ///
  /// In uz, this message translates to:
  /// **'Xatolarni takrorlash'**
  String get mistakesStart;

  /// No description provided for @mistakesHint.
  ///
  /// In uz, this message translates to:
  /// **'Toʻgʻri javob bergan savollaringiz roʻyxatdan avtomatik chiqadi.'**
  String get mistakesHint;

  /// No description provided for @signsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Yoʻl belgilari'**
  String get signsTitle;

  /// No description provided for @signGroupWarning.
  ///
  /// In uz, this message translates to:
  /// **'Ogohlantiruvchi belgilar'**
  String get signGroupWarning;

  /// No description provided for @signGroupPriority.
  ///
  /// In uz, this message translates to:
  /// **'Imtiyoz belgilari'**
  String get signGroupPriority;

  /// No description provided for @signGroupProhibitory.
  ///
  /// In uz, this message translates to:
  /// **'Taqiqlovchi belgilar'**
  String get signGroupProhibitory;

  /// No description provided for @signGroupMandatory.
  ///
  /// In uz, this message translates to:
  /// **'Buyuruvchi belgilar'**
  String get signGroupMandatory;

  /// No description provided for @signGroupInformation.
  ///
  /// In uz, this message translates to:
  /// **'Axborot belgilari'**
  String get signGroupInformation;

  /// No description provided for @signGroupService.
  ///
  /// In uz, this message translates to:
  /// **'Servis belgilari'**
  String get signGroupService;

  /// No description provided for @signGroupOther.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa belgilar'**
  String get signGroupOther;

  /// No description provided for @quizProgress.
  ///
  /// In uz, this message translates to:
  /// **'{current} / {total}'**
  String quizProgress(int current, int total);

  /// No description provided for @quizProgressSemantics.
  ///
  /// In uz, this message translates to:
  /// **'Savol {current}, jami {total}'**
  String quizProgressSemantics(int current, int total);

  /// No description provided for @quizCorrect.
  ///
  /// In uz, this message translates to:
  /// **'Toʻgʻri!'**
  String get quizCorrect;

  /// No description provided for @quizIncorrect.
  ///
  /// In uz, this message translates to:
  /// **'Notoʻgʻri'**
  String get quizIncorrect;

  /// No description provided for @quizExplanation.
  ///
  /// In uz, this message translates to:
  /// **'Izoh'**
  String get quizExplanation;

  /// No description provided for @quizWhyIncorrect.
  ///
  /// In uz, this message translates to:
  /// **'Nega bu javob notoʻgʻri'**
  String get quizWhyIncorrect;

  /// No description provided for @quizNext.
  ///
  /// In uz, this message translates to:
  /// **'Keyingi savol'**
  String get quizNext;

  /// No description provided for @quizFinish.
  ///
  /// In uz, this message translates to:
  /// **'Natijani koʻrish'**
  String get quizFinish;

  /// No description provided for @quizClose.
  ///
  /// In uz, this message translates to:
  /// **'Testni yopish'**
  String get quizClose;

  /// No description provided for @quizLeaveTitle.
  ///
  /// In uz, this message translates to:
  /// **'Testdan chiqasizmi?'**
  String get quizLeaveTitle;

  /// No description provided for @quizLeaveBody.
  ///
  /// In uz, this message translates to:
  /// **'Bergan javoblaringiz saqlanadi, lekin bu test oxiriga yetmaydi.'**
  String get quizLeaveBody;

  /// No description provided for @quizLeaveConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Chiqish'**
  String get quizLeaveConfirm;

  /// No description provided for @quizEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Bu toʻplamda hozircha savollar yoʻq.'**
  String get quizEmpty;

  /// No description provided for @resultTitle.
  ///
  /// In uz, this message translates to:
  /// **'Natija'**
  String get resultTitle;

  /// No description provided for @resultScore.
  ///
  /// In uz, this message translates to:
  /// **'{correct} / {total}'**
  String resultScore(int correct, int total);

  /// No description provided for @resultScoreSemantics.
  ///
  /// In uz, this message translates to:
  /// **'{total} ta savoldan {correct} tasi toʻgʻri'**
  String resultScoreSemantics(int correct, int total);

  /// No description provided for @resultGreat.
  ///
  /// In uz, this message translates to:
  /// **'Ajoyib natija!'**
  String get resultGreat;

  /// No description provided for @resultKeepGoing.
  ///
  /// In uz, this message translates to:
  /// **'Yaxshi, mashqni davom ettiring'**
  String get resultKeepGoing;

  /// No description provided for @resultCorrect.
  ///
  /// In uz, this message translates to:
  /// **'Toʻgʻri'**
  String get resultCorrect;

  /// No description provided for @resultIncorrect.
  ///
  /// In uz, this message translates to:
  /// **'Xato'**
  String get resultIncorrect;

  /// No description provided for @resultRetry.
  ///
  /// In uz, this message translates to:
  /// **'Qayta yechish'**
  String get resultRetry;

  /// No description provided for @resultReviewMistakes.
  ///
  /// In uz, this message translates to:
  /// **'Xatolarni takrorlash'**
  String get resultReviewMistakes;

  /// No description provided for @resultDone.
  ///
  /// In uz, this message translates to:
  /// **'Tugatish'**
  String get resultDone;

  /// No description provided for @contentLoading.
  ///
  /// In uz, this message translates to:
  /// **'Oʻquv materiallari yuklanmoqda…'**
  String get contentLoading;

  /// No description provided for @contentUnavailableTitle.
  ///
  /// In uz, this message translates to:
  /// **'Oʻquv materiallari hali yoʻq'**
  String get contentUnavailableTitle;

  /// No description provided for @contentUnavailableBody.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlangan kontent paketi topilmadi. U ilovaning keyingi yangilanishida qoʻshiladi.'**
  String get contentUnavailableBody;

  /// No description provided for @contentExpiredBanner.
  ///
  /// In uz, this message translates to:
  /// **'Oʻquv materiallari eskirgan boʻlishi mumkin. Internetga ulanganingizda yangilanadi.'**
  String get contentExpiredBanner;

  /// No description provided for @syntheticContentNote.
  ///
  /// In uz, this message translates to:
  /// **'Sinov kontenti: bu haqiqiy imtihon savollari emas'**
  String get syntheticContentNote;

  /// No description provided for @examIntroTitle.
  ///
  /// In uz, this message translates to:
  /// **'Imtihon simulyatori'**
  String get examIntroTitle;

  /// No description provided for @examScreenTitle.
  ///
  /// In uz, this message translates to:
  /// **'Imtihon'**
  String get examScreenTitle;

  /// No description provided for @examRuleQuestions.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta savol'**
  String examRuleQuestions(int count);

  /// No description provided for @examRuleTime.
  ///
  /// In uz, this message translates to:
  /// **'{minutes} daqiqa'**
  String examRuleTime(int minutes);

  /// No description provided for @examRulePass.
  ///
  /// In uz, this message translates to:
  /// **'Oʻtish uchun kamida {min} ta toʻgʻri javob'**
  String examRulePass(int min);

  /// No description provided for @examRuleFreeOrder.
  ///
  /// In uz, this message translates to:
  /// **'Savollarga istalgan tartibda javob berish mumkin'**
  String get examRuleFreeOrder;

  /// No description provided for @examRuleNoFeedback.
  ///
  /// In uz, this message translates to:
  /// **'Toʻgʻri javoblar imtihon tugagach koʻrsatiladi'**
  String get examRuleNoFeedback;

  /// No description provided for @examRuleUnanswered.
  ///
  /// In uz, this message translates to:
  /// **'Javob berilmagan savollar notoʻgʻri hisoblanadi'**
  String get examRuleUnanswered;

  /// No description provided for @examConfirmToggle.
  ///
  /// In uz, this message translates to:
  /// **'Javobni tasdiqlash bilan'**
  String get examConfirmToggle;

  /// No description provided for @examConfirmToggleHint.
  ///
  /// In uz, this message translates to:
  /// **'Variant tanlangach, alohida tugma bilan tasdiqlanadi'**
  String get examConfirmToggleHint;

  /// No description provided for @examStart.
  ///
  /// In uz, this message translates to:
  /// **'Imtihonni boshlash'**
  String get examStart;

  /// No description provided for @examNoConfigTitle.
  ///
  /// In uz, this message translates to:
  /// **'Bu toifa uchun imtihon parametrlari tasdiqlanmagan'**
  String get examNoConfigTitle;

  /// No description provided for @examNoConfigBody.
  ///
  /// In uz, this message translates to:
  /// **'Simulyator faqat shu toifa uchun tasdiqlangan parametrlar bilan ishlaydi. Boshqa toifaning qoidalari ishlatilmaydi.'**
  String get examNoConfigBody;

  /// No description provided for @examNotEnoughQuestions.
  ///
  /// In uz, this message translates to:
  /// **'Imtihon uchun savollar yetarli emas'**
  String get examNotEnoughQuestions;

  /// No description provided for @examLegalSource.
  ///
  /// In uz, this message translates to:
  /// **'Manba: {source}'**
  String examLegalSource(String source);

  /// No description provided for @examTimeLeftSemantics.
  ///
  /// In uz, this message translates to:
  /// **'Qolgan vaqt: {minutes} daqiqa {seconds} soniya'**
  String examTimeLeftSemantics(int minutes, int seconds);

  /// No description provided for @examConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Javobni tasdiqlash'**
  String get examConfirm;

  /// No description provided for @examNextUnanswered.
  ///
  /// In uz, this message translates to:
  /// **'Keyingi javobsiz savol'**
  String get examNextUnanswered;

  /// No description provided for @examFinish.
  ///
  /// In uz, this message translates to:
  /// **'Imtihonni yakunlash'**
  String get examFinish;

  /// No description provided for @examFinishTitle.
  ///
  /// In uz, this message translates to:
  /// **'Imtihonni yakunlaysizmi?'**
  String get examFinishTitle;

  /// No description provided for @examFinishBody.
  ///
  /// In uz, this message translates to:
  /// **'Javob berilmagan savollar: {count}. Ular notoʻgʻri hisoblanadi.'**
  String examFinishBody(int count);

  /// No description provided for @examFinishConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Yakunlash'**
  String get examFinishConfirm;

  /// No description provided for @examQuestionNavSemantics.
  ///
  /// In uz, this message translates to:
  /// **'{number}-savol'**
  String examQuestionNavSemantics(int number);

  /// No description provided for @examQuestionNavAnswered.
  ///
  /// In uz, this message translates to:
  /// **'{number}-savol, javob berilgan'**
  String examQuestionNavAnswered(int number);

  /// No description provided for @examPassed.
  ///
  /// In uz, this message translates to:
  /// **'Imtihondan oʻtdingiz'**
  String get examPassed;

  /// No description provided for @examFailed.
  ///
  /// In uz, this message translates to:
  /// **'Imtihondan oʻta olmadingiz'**
  String get examFailed;

  /// No description provided for @examResultLine.
  ///
  /// In uz, this message translates to:
  /// **'{correct} / {total} toʻgʻri · kerak: {min}'**
  String examResultLine(int correct, int total, int min);

  /// No description provided for @examTimeUp.
  ///
  /// In uz, this message translates to:
  /// **'Vaqt tugadi'**
  String get examTimeUp;

  /// No description provided for @examUnanswered.
  ///
  /// In uz, this message translates to:
  /// **'Javobsiz'**
  String get examUnanswered;

  /// No description provided for @examTimeUsed.
  ///
  /// In uz, this message translates to:
  /// **'Sarflangan vaqt: {time}'**
  String examTimeUsed(String time);

  /// No description provided for @examPerQuestion.
  ///
  /// In uz, this message translates to:
  /// **'Savollar boʻyicha natija'**
  String get examPerQuestion;

  /// No description provided for @examSimulationNote.
  ///
  /// In uz, this message translates to:
  /// **'Bu mashq natijasi, rasmiy imtihon natijasi emas.'**
  String get examSimulationNote;

  /// No description provided for @examReviewAnswers.
  ///
  /// In uz, this message translates to:
  /// **'Javoblarni koʻrish'**
  String get examReviewAnswers;

  /// No description provided for @examHistoryTitle.
  ///
  /// In uz, this message translates to:
  /// **'Imtihonlar tarixi'**
  String get examHistoryTitle;

  /// No description provided for @examHistoryEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hali imtihon topshirilmagan'**
  String get examHistoryEmpty;

  /// No description provided for @statsTabOverview.
  ///
  /// In uz, this message translates to:
  /// **'Umumiy'**
  String get statsTabOverview;

  /// No description provided for @statsTabTopics.
  ///
  /// In uz, this message translates to:
  /// **'Mavzular'**
  String get statsTabTopics;

  /// No description provided for @statsTabTrend.
  ///
  /// In uz, this message translates to:
  /// **'Dinamika'**
  String get statsTabTrend;

  /// No description provided for @statsAccuracy.
  ///
  /// In uz, this message translates to:
  /// **'Aniqlik'**
  String get statsAccuracy;

  /// No description provided for @statsExamsPassed.
  ///
  /// In uz, this message translates to:
  /// **'Imtihonlar: {passed} / {total} oʻtilgan'**
  String statsExamsPassed(int passed, int total);

  /// No description provided for @statsDistinct.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta turli savolga javob berilgan'**
  String statsDistinct(int count);

  /// No description provided for @readinessEstimateLabel.
  ///
  /// In uz, this message translates to:
  /// **'Taxminiy oʻquv bahosi — imtihondan oʻtish kafolati emas'**
  String get readinessEstimateLabel;

  /// No description provided for @statsDailyAccuracy.
  ///
  /// In uz, this message translates to:
  /// **'Kunlik aniqlik'**
  String get statsDailyAccuracy;

  /// No description provided for @statsTopicNoData.
  ///
  /// In uz, this message translates to:
  /// **'Hali javob yoʻq'**
  String get statsTopicNoData;

  /// No description provided for @learnSmartSection.
  ///
  /// In uz, this message translates to:
  /// **'Aqlli oʻqish'**
  String get learnSmartSection;

  /// No description provided for @learnPlan.
  ///
  /// In uz, this message translates to:
  /// **'Oʻquv rejasi'**
  String get learnPlan;

  /// No description provided for @learnPlanDesc.
  ///
  /// In uz, this message translates to:
  /// **'14 kunlik shaxsiy reja'**
  String get learnPlanDesc;

  /// No description provided for @learnReview.
  ///
  /// In uz, this message translates to:
  /// **'Kunlik takrorlash'**
  String get learnReview;

  /// No description provided for @learnReviewDesc.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta savolni takrorlash vaqti keldi'**
  String learnReviewDesc(int count);

  /// No description provided for @learnReviewNone.
  ///
  /// In uz, this message translates to:
  /// **'Bugun takrorlanadigan savol yoʻq'**
  String get learnReviewNone;

  /// No description provided for @learnSmart.
  ///
  /// In uz, this message translates to:
  /// **'Aqlli mashq'**
  String get learnSmart;

  /// No description provided for @learnSmartDesc.
  ///
  /// In uz, this message translates to:
  /// **'Zaif mavzularingizga moslab tanlangan 20 ta savol'**
  String get learnSmartDesc;

  /// No description provided for @learnQuick.
  ///
  /// In uz, this message translates to:
  /// **'5 daqiqalik mashq'**
  String get learnQuick;

  /// No description provided for @learnQuickDesc.
  ///
  /// In uz, this message translates to:
  /// **'8 ta savol — qisqa tanaffus uchun'**
  String get learnQuickDesc;

  /// No description provided for @learnRepeated.
  ///
  /// In uz, this message translates to:
  /// **'Chalkash savollar'**
  String get learnRepeated;

  /// No description provided for @learnRepeatedDesc.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta savolda qayta-qayta xato qilgansiz'**
  String learnRepeatedDesc(int count);

  /// No description provided for @learnRepeatedNone.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha chalkash savollar yoʻq'**
  String get learnRepeatedNone;

  /// No description provided for @learnPlacement.
  ///
  /// In uz, this message translates to:
  /// **'Boshlangʻich test'**
  String get learnPlacement;

  /// No description provided for @learnPlacementDesc.
  ///
  /// In uz, this message translates to:
  /// **'Bilim darajangizni aniqlash uchun 10 ta tezkor savol'**
  String get learnPlacementDesc;

  /// No description provided for @placementTime.
  ///
  /// In uz, this message translates to:
  /// **'~ 5 daqiqa vaqt'**
  String get placementTime;

  /// No description provided for @placementCount.
  ///
  /// In uz, this message translates to:
  /// **'10 ta savol'**
  String get placementCount;

  /// No description provided for @placementOutcome.
  ///
  /// In uz, this message translates to:
  /// **'Natijaga koʻra individual reja'**
  String get placementOutcome;

  /// No description provided for @placementStart.
  ///
  /// In uz, this message translates to:
  /// **'Testni boshlash'**
  String get placementStart;

  /// No description provided for @placementLater.
  ///
  /// In uz, this message translates to:
  /// **'Keyinroq'**
  String get placementLater;

  /// No description provided for @planTitle.
  ///
  /// In uz, this message translates to:
  /// **'Oʻquv rejasi'**
  String get planTitle;

  /// No description provided for @planSetupTitle.
  ///
  /// In uz, this message translates to:
  /// **'Shaxsiy reja tuzamiz'**
  String get planSetupTitle;

  /// No description provided for @planSetupBody.
  ///
  /// In uz, this message translates to:
  /// **'Reja har kuni natijalaringizga qarab yangilanadi. Oʻtkazib yuborilgan kun jazolanmaydi — reja qayta tuziladi.'**
  String get planSetupBody;

  /// No description provided for @planExamDate.
  ///
  /// In uz, this message translates to:
  /// **'Imtihon sanasi (ixtiyoriy)'**
  String get planExamDate;

  /// No description provided for @planExamDateNone.
  ///
  /// In uz, this message translates to:
  /// **'Belgilanmagan'**
  String get planExamDateNone;

  /// No description provided for @planPickDate.
  ///
  /// In uz, this message translates to:
  /// **'Sanani tanlash'**
  String get planPickDate;

  /// No description provided for @planClearDate.
  ///
  /// In uz, this message translates to:
  /// **'Olib tashlash'**
  String get planClearDate;

  /// No description provided for @planDailyTime.
  ///
  /// In uz, this message translates to:
  /// **'Kuniga qancha vaqt ajratasiz?'**
  String get planDailyTime;

  /// No description provided for @planMinutes.
  ///
  /// In uz, this message translates to:
  /// **'{minutes} daqiqa'**
  String planMinutes(int minutes);

  /// No description provided for @planCreate.
  ///
  /// In uz, this message translates to:
  /// **'Rejani tuzish'**
  String get planCreate;

  /// No description provided for @planDayOf.
  ///
  /// In uz, this message translates to:
  /// **'{day}-kun / {total}'**
  String planDayOf(int day, int total);

  /// No description provided for @planToday.
  ///
  /// In uz, this message translates to:
  /// **'Bugun'**
  String get planToday;

  /// No description provided for @planUpcoming.
  ///
  /// In uz, this message translates to:
  /// **'Keyingi kunlar'**
  String get planUpcoming;

  /// No description provided for @planDayLabel.
  ///
  /// In uz, this message translates to:
  /// **'{day}-kun'**
  String planDayLabel(int day);

  /// No description provided for @planTaskDone.
  ///
  /// In uz, this message translates to:
  /// **'Bajarildi'**
  String get planTaskDone;

  /// No description provided for @planTaskStart.
  ///
  /// In uz, this message translates to:
  /// **'Boshlash'**
  String get planTaskStart;

  /// No description provided for @planAllDoneToday.
  ///
  /// In uz, this message translates to:
  /// **'Bugungi vazifalar bajarildi! Ertaga davom etamiz.'**
  String get planAllDoneToday;

  /// No description provided for @planEnded.
  ///
  /// In uz, this message translates to:
  /// **'Reja yakunlandi. Yangi reja tuzishingiz mumkin.'**
  String get planEnded;

  /// No description provided for @planReset.
  ///
  /// In uz, this message translates to:
  /// **'Rejani qayta tuzish'**
  String get planReset;

  /// No description provided for @planWhy.
  ///
  /// In uz, this message translates to:
  /// **'Nega?'**
  String get planWhy;

  /// No description provided for @taskReview.
  ///
  /// In uz, this message translates to:
  /// **'Takrorlash: {count} ta savol'**
  String taskReview(int count);

  /// No description provided for @taskMistakes.
  ///
  /// In uz, this message translates to:
  /// **'Chalkash savollar: {count} ta'**
  String taskMistakes(int count);

  /// No description provided for @taskTopic.
  ///
  /// In uz, this message translates to:
  /// **'{topic}: {count} ta savol'**
  String taskTopic(String topic, int count);

  /// No description provided for @taskMock.
  ///
  /// In uz, this message translates to:
  /// **'Imtihon simulyatsiyasi'**
  String get taskMock;

  /// No description provided for @taskMinutes.
  ///
  /// In uz, this message translates to:
  /// **'~{minutes} daqiqa'**
  String taskMinutes(int minutes);

  /// No description provided for @reasonDueReview.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta savolni takrorlash vaqti keldi — shunda ular xotirada mustahkamlanadi.'**
  String reasonDueReview(int count);

  /// No description provided for @reasonWeakTopic.
  ///
  /// In uz, this message translates to:
  /// **'«{topic}» mavzusida oʻzlashtirish {mastery}%. Shu hafta {wrong} marta xato qildingiz.'**
  String reasonWeakTopic(String topic, int mastery, int wrong);

  /// No description provided for @reasonWeakTopicNoWrong.
  ///
  /// In uz, this message translates to:
  /// **'«{topic}» mavzusida oʻzlashtirish hozircha {mastery}%.'**
  String reasonWeakTopicNoWrong(String topic, int mastery);

  /// No description provided for @reasonRepeatedMistake.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta savolda bir necha marta xato qilgansiz.'**
  String reasonRepeatedMistake(int count);

  /// No description provided for @reasonNotStartedTopic.
  ///
  /// In uz, this message translates to:
  /// **'«{topic}» mavzusini hali boshlamagansiz.'**
  String reasonNotStartedTopic(String topic);

  /// No description provided for @reasonMaintainTopic.
  ///
  /// In uz, this message translates to:
  /// **'«{topic}» yaxshi ({mastery}%) — bilimni yangilab turamiz.'**
  String reasonMaintainTopic(String topic, int mastery);

  /// No description provided for @reasonMockExamDue.
  ///
  /// In uz, this message translates to:
  /// **'Har 4 kunda imtihon sharoitida oʻzingizni sinab koʻring.'**
  String get reasonMockExamDue;

  /// No description provided for @reasonExamDateNear.
  ///
  /// In uz, this message translates to:
  /// **'Imtihoningizgacha {days} kun qoldi — yakuniy sinov.'**
  String reasonExamDateNear(int days);

  /// No description provided for @dailyTaskCreatePlan.
  ///
  /// In uz, this message translates to:
  /// **'Shaxsiy oʻquv rejangizni tuzing'**
  String get dailyTaskCreatePlan;

  /// No description provided for @dailyTaskCreatePlanDesc.
  ///
  /// In uz, this message translates to:
  /// **'14 kunlik reja · har kuni bir necha daqiqa'**
  String get dailyTaskCreatePlanDesc;

  /// No description provided for @dailyTaskStartSemantics.
  ///
  /// In uz, this message translates to:
  /// **'Vazifani boshlash: {task}'**
  String dailyTaskStartSemantics(String task);

  /// No description provided for @readinessNeedAnswers.
  ///
  /// In uz, this message translates to:
  /// **'Baholash uchun kamida {count} ta javob kerak (hozir {current})'**
  String readinessNeedAnswers(int count, int current);

  /// No description provided for @readinessNeedExam.
  ///
  /// In uz, this message translates to:
  /// **'Baholash uchun kamida bitta imtihon simulyatsiyasini topshiring'**
  String get readinessNeedExam;

  /// No description provided for @readinessRange.
  ///
  /// In uz, this message translates to:
  /// **'Ishonch oraligʻi: {low}–{high}%'**
  String readinessRange(int low, int high);

  /// No description provided for @profilePlanEntry.
  ///
  /// In uz, this message translates to:
  /// **'Oʻquv rejasi'**
  String get profilePlanEntry;

  /// No description provided for @learningSection.
  ///
  /// In uz, this message translates to:
  /// **'Mavzular va materiallar'**
  String get learningSection;

  /// No description provided for @accountSection.
  ///
  /// In uz, this message translates to:
  /// **'Hisob'**
  String get accountSection;

  /// No description provided for @accountSignIn.
  ///
  /// In uz, this message translates to:
  /// **'Kirish'**
  String get accountSignIn;

  /// No description provided for @syncNow.
  ///
  /// In uz, this message translates to:
  /// **'Sinxronlash'**
  String get syncNow;

  /// No description provided for @syncNever.
  ///
  /// In uz, this message translates to:
  /// **'Hali sinxronlanmagan'**
  String get syncNever;

  /// No description provided for @syncLastAt.
  ///
  /// In uz, this message translates to:
  /// **'Oxirgi sinxronlash: {time}'**
  String syncLastAt(String time);

  /// No description provided for @syncRunning.
  ///
  /// In uz, this message translates to:
  /// **'Sinxronlanmoqda…'**
  String get syncRunning;

  /// No description provided for @syncFailed.
  ///
  /// In uz, this message translates to:
  /// **'Sinxronlab boʻlmadi. Internetni tekshiring.'**
  String get syncFailed;

  /// No description provided for @signOut.
  ///
  /// In uz, this message translates to:
  /// **'Hisobdan chiqish'**
  String get signOut;

  /// No description provided for @signOutConfirmTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hisobdan chiqasizmi?'**
  String get signOutConfirmTitle;

  /// No description provided for @signOutConfirmBody.
  ///
  /// In uz, this message translates to:
  /// **'Shu qurilmadagi natijalar oʻchirilmaydi. Qayta kirganingizda sinxronlash davom etadi.'**
  String get signOutConfirmBody;

  /// No description provided for @cancelAction.
  ///
  /// In uz, this message translates to:
  /// **'Bekor qilish'**
  String get cancelAction;

  /// No description provided for @deleteAccount.
  ///
  /// In uz, this message translates to:
  /// **'Hisobni oʻchirish'**
  String get deleteAccount;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hisob oʻchirilsinmi?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In uz, this message translates to:
  /// **'Hisobingiz va serverdagi barcha natijalaringiz 7 kundan keyin butunlay oʻchiriladi. Shu muddat ichida qayta kirib, oʻchirishni bekor qilishingiz mumkin. Tasdiqlash uchun Telegram ochiladi.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountConfirmTelegram.
  ///
  /// In uz, this message translates to:
  /// **'Telegram orqali tasdiqlash'**
  String get deleteAccountConfirmTelegram;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Oʻchirish'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountDone.
  ///
  /// In uz, this message translates to:
  /// **'Hisob {date} kuni oʻchiriladi.'**
  String deleteAccountDone(String date);

  /// No description provided for @signInTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hisobga kirish'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In uz, this message translates to:
  /// **'Telegram orqali bir bosishda kiring. Natijalaringiz barcha qurilmalaringizda saqlanadi.'**
  String get signInSubtitle;

  /// No description provided for @signInWithTelegram.
  ///
  /// In uz, this message translates to:
  /// **'Telegram orqali kirish'**
  String get signInWithTelegram;

  /// No description provided for @signInTelegramNote.
  ///
  /// In uz, this message translates to:
  /// **'Telegram sizni tasdiqlaydi va raqamingizni ulashishni soʻraydi. SMS kod kerak emas.'**
  String get signInTelegramNote;

  /// No description provided for @signedInMessage.
  ///
  /// In uz, this message translates to:
  /// **'Hisobga kirdingiz'**
  String get signedInMessage;

  /// No description provided for @errRateLimited.
  ///
  /// In uz, this message translates to:
  /// **'Juda koʻp urinish. Birozdan keyin qayta urinib koʻring.'**
  String get errRateLimited;

  /// No description provided for @errLoginFailed.
  ///
  /// In uz, this message translates to:
  /// **'Telegram orqali kirish tasdiqlanmadi. Qayta urinib koʻring.'**
  String get errLoginFailed;

  /// No description provided for @errLoginCancelled.
  ///
  /// In uz, this message translates to:
  /// **'Kirish bekor qilindi.'**
  String get errLoginCancelled;

  /// No description provided for @errTelegramUnavailable.
  ///
  /// In uz, this message translates to:
  /// **'Telegram orqali kirish hozircha ishlamayapti.'**
  String get errTelegramUnavailable;

  /// No description provided for @errNetwork.
  ///
  /// In uz, this message translates to:
  /// **'Serverga ulanib boʻlmadi. Internetni tekshiring.'**
  String get errNetwork;

  /// No description provided for @errServer.
  ///
  /// In uz, this message translates to:
  /// **'Xatolik yuz berdi. Keyinroq urinib koʻring.'**
  String get errServer;

  /// No description provided for @aiAskButton.
  ///
  /// In uz, this message translates to:
  /// **'AI instruktordan soʻrash'**
  String get aiAskButton;

  /// No description provided for @aiBadgeReviewed.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlangan izoh'**
  String get aiBadgeReviewed;

  /// No description provided for @aiBadgeUnreviewed.
  ///
  /// In uz, this message translates to:
  /// **'AI izohi — tekshirilmagan'**
  String get aiBadgeUnreviewed;

  /// No description provided for @aiIntroTitle.
  ///
  /// In uz, this message translates to:
  /// **'Yoʻl harakati qoidalari boʻyicha savol bering'**
  String get aiIntroTitle;

  /// No description provided for @aiIntroBody.
  ///
  /// In uz, this message translates to:
  /// **'Javoblar faqat tasdiqlangan qoidalar matniga tayanadi. Asos topilmasa, AI buni ochiq aytadi.'**
  String get aiIntroBody;

  /// No description provided for @aiPrivacyNote.
  ///
  /// In uz, this message translates to:
  /// **'Xabaringizda ism, telefon raqami kabi shaxsiy maʼlumotlarni yozmang.'**
  String get aiPrivacyNote;

  /// No description provided for @aiSignInBody.
  ///
  /// In uz, this message translates to:
  /// **'AI instruktorga savol berish uchun hisobingizga kiring.'**
  String get aiSignInBody;

  /// No description provided for @aiAboutQuestion.
  ///
  /// In uz, this message translates to:
  /// **'Savol'**
  String get aiAboutQuestion;

  /// No description provided for @aiAskWhyWrong.
  ///
  /// In uz, this message translates to:
  /// **'Nega mening javobim notoʻgʻri?'**
  String get aiAskWhyWrong;

  /// No description provided for @aiAskWhyCorrect.
  ///
  /// In uz, this message translates to:
  /// **'Nega bu javob toʻgʻri?'**
  String get aiAskWhyCorrect;

  /// No description provided for @aiInputHint.
  ///
  /// In uz, this message translates to:
  /// **'Savolingizni yozing…'**
  String get aiInputHint;

  /// No description provided for @aiSend.
  ///
  /// In uz, this message translates to:
  /// **'Yuborish'**
  String get aiSend;

  /// No description provided for @aiThinking.
  ///
  /// In uz, this message translates to:
  /// **'Javob tayyorlanmoqda…'**
  String get aiThinking;

  /// No description provided for @aiSectionAnswer.
  ///
  /// In uz, this message translates to:
  /// **'Javob'**
  String get aiSectionAnswer;

  /// No description provided for @aiSectionExplanation.
  ///
  /// In uz, this message translates to:
  /// **'Tushuntirish'**
  String get aiSectionExplanation;

  /// No description provided for @aiSectionSummary.
  ///
  /// In uz, this message translates to:
  /// **'Qisqasi'**
  String get aiSectionSummary;

  /// No description provided for @aiSectionOptions.
  ///
  /// In uz, this message translates to:
  /// **'Nega boshqa javoblar notoʻgʻri'**
  String get aiSectionOptions;

  /// No description provided for @aiSectionBasis.
  ///
  /// In uz, this message translates to:
  /// **'Asos'**
  String get aiSectionBasis;

  /// No description provided for @aiRuleRef.
  ///
  /// In uz, this message translates to:
  /// **'{document}, {clause}-band'**
  String aiRuleRef(String document, String clause);

  /// No description provided for @aiFallbackInsufficient.
  ///
  /// In uz, this message translates to:
  /// **'Tasdiqlangan qoidalar bazasida bu savolga ishonchli asos topilmadi, shuning uchun AI javob bermadi.'**
  String get aiFallbackInsufficient;

  /// No description provided for @aiFallbackUnavailable.
  ///
  /// In uz, this message translates to:
  /// **'AI hozircha javob bera olmayapti.'**
  String get aiFallbackUnavailable;

  /// No description provided for @aiFallbackQuota.
  ///
  /// In uz, this message translates to:
  /// **'Bugungi AI savollar limiti tugadi. Limit ertaga yangilanadi.'**
  String get aiFallbackQuota;

  /// No description provided for @aiFallbackOffline.
  ///
  /// In uz, this message translates to:
  /// **'Internet yoʻq. Qurilmada saqlangan izoh koʻrsatilmoqda.'**
  String get aiFallbackOffline;

  /// No description provided for @aiMatchingRules.
  ///
  /// In uz, this message translates to:
  /// **'Savolingizga yaqin qoidalar:'**
  String get aiMatchingRules;

  /// No description provided for @aiNotConnected.
  ///
  /// In uz, this message translates to:
  /// **'AI hozircha ulanmagan. Savolingizga mos qoidalar va tasdiqlangan izohlar koʻrsatiladi.'**
  String get aiNotConnected;

  /// No description provided for @aiQuota.
  ///
  /// In uz, this message translates to:
  /// **'Bugun qolgan AI savollar: {remaining}/{limit}'**
  String aiQuota(int remaining, int limit);

  /// No description provided for @aiBusy.
  ///
  /// In uz, this message translates to:
  /// **'Javob hali tayyor emas. Birozdan keyin qayta urinib koʻring.'**
  String get aiBusy;

  /// No description provided for @aiRetry.
  ///
  /// In uz, this message translates to:
  /// **'Qayta urinish'**
  String get aiRetry;

  /// No description provided for @aiReport.
  ///
  /// In uz, this message translates to:
  /// **'Xato haqida xabar berish'**
  String get aiReport;

  /// No description provided for @aiReportTitle.
  ///
  /// In uz, this message translates to:
  /// **'Bu javobda nima notoʻgʻri?'**
  String get aiReportTitle;

  /// No description provided for @aiReportWrong.
  ///
  /// In uz, this message translates to:
  /// **'Maʼlumot notoʻgʻri'**
  String get aiReportWrong;

  /// No description provided for @aiReportUnclear.
  ///
  /// In uz, this message translates to:
  /// **'Tushunarsiz yozilgan'**
  String get aiReportUnclear;

  /// No description provided for @aiReportOutdated.
  ///
  /// In uz, this message translates to:
  /// **'Qoida eskirgan'**
  String get aiReportOutdated;

  /// No description provided for @aiReportOther.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa sabab'**
  String get aiReportOther;

  /// No description provided for @aiReportComment.
  ///
  /// In uz, this message translates to:
  /// **'Izoh (ixtiyoriy)'**
  String get aiReportComment;

  /// No description provided for @aiReportSend.
  ///
  /// In uz, this message translates to:
  /// **'Yuborish'**
  String get aiReportSend;

  /// No description provided for @aiReportDone.
  ///
  /// In uz, this message translates to:
  /// **'Rahmat! Xabaringiz tekshiruvga yuborildi.'**
  String get aiReportDone;

  /// No description provided for @aiReported.
  ///
  /// In uz, this message translates to:
  /// **'Xabar yuborildi'**
  String get aiReported;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ru', 'uz'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'uz':
      {
        switch (locale.scriptCode) {
          case 'Cyrl':
            return AppLocalizationsUzCyrl();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ru':
      return AppLocalizationsRu();
    case 'uz':
      return AppLocalizationsUz();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
