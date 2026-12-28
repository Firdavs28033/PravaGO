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

  /// No description provided for @homeOverallProgress.
  ///
  /// In uz, this message translates to:
  /// **'Umumiy progress'**
  String get homeOverallProgress;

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

  /// No description provided for @settingsHaptics.
  ///
  /// In uz, this message translates to:
  /// **'Tebranish'**
  String get settingsHaptics;

  /// No description provided for @settingsHapticsHint.
  ///
  /// In uz, this message translates to:
  /// **'Mashqda toʻgʻri javobdan keyin yengil tebranish'**
  String get settingsHapticsHint;

  /// No description provided for @resetProgress.
  ///
  /// In uz, this message translates to:
  /// **'Progressni tozalash'**
  String get resetProgress;

  /// No description provided for @resetProgressHint.
  ///
  /// In uz, this message translates to:
  /// **'Javoblar, imtihonlar va oʻquv rejasi'**
  String get resetProgressHint;

  /// No description provided for @resetProgressTitle.
  ///
  /// In uz, this message translates to:
  /// **'Progress tozalansinmi?'**
  String get resetProgressTitle;

  /// No description provided for @resetProgressBody.
  ///
  /// In uz, this message translates to:
  /// **'Barcha javoblar, imtihon natijalari va oʻquv rejasi shu qurilmadan oʻchiriladi. Saqlangan savollar va sozlamalar qoladi. Buni ortga qaytarib boʻlmaydi.'**
  String get resetProgressBody;

  /// No description provided for @resetProgressBodyAccount.
  ///
  /// In uz, this message translates to:
  /// **'Barcha javoblar, imtihon natijalari va oʻquv rejasi hisobingizdan va barcha qurilmalaringizdan oʻchiriladi. Saqlangan savollar va sozlamalar qoladi. Buni ortga qaytarib boʻlmaydi.'**
  String get resetProgressBodyAccount;

  /// No description provided for @resetProgressConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Tozalash'**
  String get resetProgressConfirm;

  /// No description provided for @resetProgressDone.
  ///
  /// In uz, this message translates to:
  /// **'Progress tozalandi'**
  String get resetProgressDone;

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

  /// No description provided for @signGroupAdditional.
  ///
  /// In uz, this message translates to:
  /// **'Qoʻshimcha axborot belgilari'**
  String get signGroupAdditional;

  /// No description provided for @signsSearchHint.
  ///
  /// In uz, this message translates to:
  /// **'Belgi nomi yoki raqami'**
  String get signsSearchHint;

  /// No description provided for @signsEmptyTitle.
  ///
  /// In uz, this message translates to:
  /// **'Belgilar hali yoʻq'**
  String get signsEmptyTitle;

  /// No description provided for @signsEmptyBody.
  ///
  /// In uz, this message translates to:
  /// **'Ular yangi savollar toʻplami bilan yuklanadi: Profil → Yangilanishni tekshirish.'**
  String get signsEmptyBody;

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
  /// **'Tasdiqlangan kontent paketi topilmadi. Internetga ulanib, yuklab oling.'**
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

  /// No description provided for @unreviewedContentNote.
  ///
  /// In uz, this message translates to:
  /// **'Savollar yoʻl harakati qoidalari matni bilan solishtirilgan. Instruktor hali tekshirmagan'**
  String get unreviewedContentNote;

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

  /// No description provided for @examRuleMistakeLimit.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta xatodan keyin imtihon avtomatik tugaydi'**
  String examRuleMistakeLimit(int count);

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

  /// No description provided for @examStoppedByMistakes.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta xato: imtihon toʻxtatildi'**
  String examStoppedByMistakes(int count);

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

  /// No description provided for @examWrongTitle.
  ///
  /// In uz, this message translates to:
  /// **'Xato savollar'**
  String get examWrongTitle;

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

  /// No description provided for @learnMarathon.
  ///
  /// In uz, this message translates to:
  /// **'Marafon'**
  String get learnMarathon;

  /// No description provided for @learnMarathonDesc.
  ///
  /// In uz, this message translates to:
  /// **'Barcha savollar ketma-ket'**
  String get learnMarathonDesc;

  /// No description provided for @learnSaved.
  ///
  /// In uz, this message translates to:
  /// **'Saqlangan savollar'**
  String get learnSaved;

  /// No description provided for @learnSavedDesc.
  ///
  /// In uz, this message translates to:
  /// **'Oʻzingiz belgilagan savollar'**
  String get learnSavedDesc;

  /// No description provided for @learnKeywords.
  ///
  /// In uz, this message translates to:
  /// **'Kalit soʻzlar'**
  String get learnKeywords;

  /// No description provided for @learnKeywordsDesc.
  ///
  /// In uz, this message translates to:
  /// **'Raqam va qoidalarni oson eslab qolish'**
  String get learnKeywordsDesc;

  /// No description provided for @keywordsTitle.
  ///
  /// In uz, this message translates to:
  /// **'Kalit soʻzlar'**
  String get keywordsTitle;

  /// No description provided for @keywordsAll.
  ///
  /// In uz, this message translates to:
  /// **'Hammasi'**
  String get keywordsAll;

  /// No description provided for @keywordsProgress.
  ///
  /// In uz, this message translates to:
  /// **'{total} tadan {known} tasi yodlandi'**
  String keywordsProgress(int known, int total);

  /// No description provided for @keywordsStart.
  ///
  /// In uz, this message translates to:
  /// **'Yodlashni boshlash'**
  String get keywordsStart;

  /// No description provided for @keywordsRepeatAll.
  ///
  /// In uz, this message translates to:
  /// **'Hammasini takrorlash'**
  String get keywordsRepeatAll;

  /// No description provided for @keywordsKnown.
  ///
  /// In uz, this message translates to:
  /// **'Yodlandi'**
  String get keywordsKnown;

  /// No description provided for @keywordsClause.
  ///
  /// In uz, this message translates to:
  /// **'YHQ, {numbers}-band'**
  String keywordsClause(String numbers);

  /// No description provided for @keywordsAnnex.
  ///
  /// In uz, this message translates to:
  /// **'YHQ, {numbers}-ilova'**
  String keywordsAnnex(String numbers);

  /// No description provided for @keywordsReviewNote.
  ///
  /// In uz, this message translates to:
  /// **'Yoʻl harakati qoidalari matni ({date} tahriri) bilan solishtirilgan. Instruktor hali tekshirmagan'**
  String keywordsReviewNote(String date);

  /// No description provided for @keywordsDrillTitle.
  ///
  /// In uz, this message translates to:
  /// **'Yodlash'**
  String get keywordsDrillTitle;

  /// No description provided for @keywordsRecallHint.
  ///
  /// In uz, this message translates to:
  /// **'Kalitini eslang, keyin javobni oching'**
  String get keywordsRecallHint;

  /// No description provided for @keywordsReveal.
  ///
  /// In uz, this message translates to:
  /// **'Javobni koʻrsatish'**
  String get keywordsReveal;

  /// No description provided for @keywordsAgain.
  ///
  /// In uz, this message translates to:
  /// **'Yana takrorlash'**
  String get keywordsAgain;

  /// No description provided for @keywordsRemembered.
  ///
  /// In uz, this message translates to:
  /// **'Esladim'**
  String get keywordsRemembered;

  /// No description provided for @keywordsDoneTitle.
  ///
  /// In uz, this message translates to:
  /// **'Barakalla!'**
  String get keywordsDoneTitle;

  /// No description provided for @keywordsDoneBody.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta kalit soʻzni esladingiz. Ertaga yana bir marta takrorlang.'**
  String keywordsDoneBody(int count);

  /// No description provided for @topicLengthTitle.
  ///
  /// In uz, this message translates to:
  /// **'Nechta savol yechasiz?'**
  String get topicLengthTitle;

  /// No description provided for @topicLengthCount.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta savol'**
  String topicLengthCount(int count);

  /// No description provided for @topicLengthAll.
  ///
  /// In uz, this message translates to:
  /// **'Hammasi ({count} ta)'**
  String topicLengthAll(int count);

  /// No description provided for @savedTitle.
  ///
  /// In uz, this message translates to:
  /// **'Saqlangan savollar'**
  String get savedTitle;

  /// No description provided for @savedEmptyTitle.
  ///
  /// In uz, this message translates to:
  /// **'Saqlangan savol yoʻq'**
  String get savedEmptyTitle;

  /// No description provided for @savedEmptyBody.
  ///
  /// In uz, this message translates to:
  /// **'Test paytida belgi tugmasini bossangiz, savol shu yerda saqlanadi.'**
  String get savedEmptyBody;

  /// No description provided for @savedStart.
  ///
  /// In uz, this message translates to:
  /// **'Mashqni boshlash ({count})'**
  String savedStart(int count);

  /// No description provided for @savedAdd.
  ///
  /// In uz, this message translates to:
  /// **'Savolni saqlash'**
  String get savedAdd;

  /// No description provided for @savedRemove.
  ///
  /// In uz, this message translates to:
  /// **'Saqlanganlardan olib tashlash'**
  String get savedRemove;

  /// No description provided for @marathonTitle.
  ///
  /// In uz, this message translates to:
  /// **'Marafon'**
  String get marathonTitle;

  /// No description provided for @marathonProgress.
  ///
  /// In uz, this message translates to:
  /// **'{done} / {total} savol yechildi'**
  String marathonProgress(int done, int total);

  /// No description provided for @marathonScore.
  ///
  /// In uz, this message translates to:
  /// **'Toʻgʻri javoblar: {correct} / {answered}'**
  String marathonScore(int correct, int answered);

  /// No description provided for @marathonHint.
  ///
  /// In uz, this message translates to:
  /// **'Barcha savollar bir martadan beriladi, har bosqichda {count} tagacha savol. Istagan payt toʻxtab, keyin davom ettirishingiz mumkin.'**
  String marathonHint(int count);

  /// No description provided for @marathonStart.
  ///
  /// In uz, this message translates to:
  /// **'Marafonni boshlash'**
  String get marathonStart;

  /// No description provided for @marathonContinue.
  ///
  /// In uz, this message translates to:
  /// **'Davom ettirish'**
  String get marathonContinue;

  /// No description provided for @marathonFinished.
  ///
  /// In uz, this message translates to:
  /// **'Marafon yakunlandi!'**
  String get marathonFinished;

  /// No description provided for @marathonRestart.
  ///
  /// In uz, this message translates to:
  /// **'Boshidan boshlash'**
  String get marathonRestart;

  /// No description provided for @marathonRestartTitle.
  ///
  /// In uz, this message translates to:
  /// **'Marafon boshidan boshlansinmi?'**
  String get marathonRestartTitle;

  /// No description provided for @marathonRestartBody.
  ///
  /// In uz, this message translates to:
  /// **'Marafon hisobi noldan boshlanadi. Javoblaringiz statistikada saqlanib qoladi.'**
  String get marathonRestartBody;

  /// No description provided for @searchTitle.
  ///
  /// In uz, this message translates to:
  /// **'Qidiruv'**
  String get searchTitle;

  /// No description provided for @searchHint.
  ///
  /// In uz, this message translates to:
  /// **'Savol yoki belgi…'**
  String get searchHint;

  /// No description provided for @searchClear.
  ///
  /// In uz, this message translates to:
  /// **'Tozalash'**
  String get searchClear;

  /// No description provided for @searchIntro.
  ///
  /// In uz, this message translates to:
  /// **'Lotin, kirill yoki rus tilida yozing. Qidiruv internetsiz ishlaydi.'**
  String get searchIntro;

  /// No description provided for @searchNothingTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hech narsa topilmadi'**
  String get searchNothingTitle;

  /// No description provided for @searchNothingBody.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa soʻz bilan yoki qisqaroq yozib koʻring.'**
  String get searchNothingBody;

  /// No description provided for @searchQuestions.
  ///
  /// In uz, this message translates to:
  /// **'Savollar'**
  String get searchQuestions;

  /// No description provided for @quizOtherOptions.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa variantlar nega notoʻgʻri'**
  String get quizOtherOptions;

  /// No description provided for @questionSourceAction.
  ///
  /// In uz, this message translates to:
  /// **'Manba va qoida'**
  String get questionSourceAction;

  /// No description provided for @questionSourceTitle.
  ///
  /// In uz, this message translates to:
  /// **'Savol manbasi'**
  String get questionSourceTitle;

  /// No description provided for @questionSourceOrigin.
  ///
  /// In uz, this message translates to:
  /// **'Kelib chiqishi'**
  String get questionSourceOrigin;

  /// No description provided for @questionSourceRules.
  ///
  /// In uz, this message translates to:
  /// **'Asos boʻlgan qoida'**
  String get questionSourceRules;

  /// No description provided for @questionSourceRule.
  ///
  /// In uz, this message translates to:
  /// **'{document} ({version}), {clause}-band'**
  String questionSourceRule(String document, String version, String clause);

  /// No description provided for @questionSourceCode.
  ///
  /// In uz, this message translates to:
  /// **'Savol kodi'**
  String get questionSourceCode;

  /// No description provided for @questionReviewTitle.
  ///
  /// In uz, this message translates to:
  /// **'Tekshiruv'**
  String get questionReviewTitle;

  /// No description provided for @questionReviewInstructor.
  ///
  /// In uz, this message translates to:
  /// **'Malakali instruktor tekshirgan'**
  String get questionReviewInstructor;

  /// No description provided for @questionReviewRulesText.
  ///
  /// In uz, this message translates to:
  /// **'Yoʻl harakati qoidalari matni bilan solishtirilgan. Instruktor tekshirmagan'**
  String get questionReviewRulesText;

  /// No description provided for @questionReviewNone.
  ///
  /// In uz, this message translates to:
  /// **'Hali tekshirilmagan'**
  String get questionReviewNone;

  /// No description provided for @questionImageUndescribed.
  ///
  /// In uz, this message translates to:
  /// **'Savol rasmi, tavsifi hali yoʻq'**
  String get questionImageUndescribed;

  /// No description provided for @sourceKindOfficial.
  ///
  /// In uz, this message translates to:
  /// **'Rasmiy manba'**
  String get sourceKindOfficial;

  /// No description provided for @sourceKindPartner.
  ///
  /// In uz, this message translates to:
  /// **'Hamkor litsenziyasi asosida'**
  String get sourceKindPartner;

  /// No description provided for @sourceKindInHouse.
  ///
  /// In uz, this message translates to:
  /// **'PravaGO mualliflari tuzgan'**
  String get sourceKindInHouse;

  /// No description provided for @sourceKindSynthetic.
  ///
  /// In uz, this message translates to:
  /// **'Faqat sinov uchun'**
  String get sourceKindSynthetic;

  /// No description provided for @updateVersion.
  ///
  /// In uz, this message translates to:
  /// **'Savollar bazasi: {version}-versiya'**
  String updateVersion(int version);

  /// No description provided for @updateNoContent.
  ///
  /// In uz, this message translates to:
  /// **'Savollar bazasi yuklanmagan'**
  String get updateNoContent;

  /// No description provided for @updateCheck.
  ///
  /// In uz, this message translates to:
  /// **'Yangilanishni tekshirish'**
  String get updateCheck;

  /// No description provided for @updateChecking.
  ///
  /// In uz, this message translates to:
  /// **'Tekshirilmoqda…'**
  String get updateChecking;

  /// No description provided for @updateDownload.
  ///
  /// In uz, this message translates to:
  /// **'Yuklab olish'**
  String get updateDownload;

  /// No description provided for @updateUpToDate.
  ///
  /// In uz, this message translates to:
  /// **'Sizda eng yangi savollar bazasi bor.'**
  String get updateUpToDate;

  /// No description provided for @updateNothingYet.
  ///
  /// In uz, this message translates to:
  /// **'Hozircha yuklab olinadigan material yoʻq.'**
  String get updateNothingYet;

  /// No description provided for @updateReady.
  ///
  /// In uz, this message translates to:
  /// **'Yangi savollar yuklandi. Ilovani qayta ochganingizda ishlaydi.'**
  String get updateReady;

  /// No description provided for @updateInstalled.
  ///
  /// In uz, this message translates to:
  /// **'Savollar bazasi yuklandi.'**
  String get updateInstalled;

  /// No description provided for @updateFailed.
  ///
  /// In uz, this message translates to:
  /// **'Yangilab boʻlmadi. Keyinroq urinib koʻring.'**
  String get updateFailed;

  /// No description provided for @updateLargeTitle.
  ///
  /// In uz, this message translates to:
  /// **'Katta hajmli yangilanish'**
  String get updateLargeTitle;

  /// No description provided for @updateLargeBody.
  ///
  /// In uz, this message translates to:
  /// **'Hajmi taxminan {megabytes} MB. Wi-Fi orqali yuklab olish tavsiya etiladi.'**
  String updateLargeBody(int megabytes);

  /// No description provided for @animationLabel.
  ///
  /// In uz, this message translates to:
  /// **'Harakat tartibi animatsiyasi'**
  String get animationLabel;

  /// No description provided for @animationPlay.
  ///
  /// In uz, this message translates to:
  /// **'Davom ettirish'**
  String get animationPlay;

  /// No description provided for @animationPause.
  ///
  /// In uz, this message translates to:
  /// **'Pauza'**
  String get animationPause;

  /// No description provided for @animationReplay.
  ///
  /// In uz, this message translates to:
  /// **'Qayta koʻrish'**
  String get animationReplay;

  /// No description provided for @animationTimeline.
  ///
  /// In uz, this message translates to:
  /// **'Animatsiya vaqti'**
  String get animationTimeline;

  /// No description provided for @animationShowOriginal.
  ///
  /// In uz, this message translates to:
  /// **'Asl rasm'**
  String get animationShowOriginal;

  /// No description provided for @animationShow.
  ///
  /// In uz, this message translates to:
  /// **'Animatsiya'**
  String get animationShow;

  /// No description provided for @animationStep.
  ///
  /// In uz, this message translates to:
  /// **'{step} / {total} · {who}'**
  String animationStep(int step, int total, String who);

  /// No description provided for @sceneActorSedan.
  ///
  /// In uz, this message translates to:
  /// **'Qizil avtomobil'**
  String get sceneActorSedan;

  /// No description provided for @sceneActorBlue.
  ///
  /// In uz, this message translates to:
  /// **'Koʻk avtomobil'**
  String get sceneActorBlue;

  /// No description provided for @sceneActorWhite.
  ///
  /// In uz, this message translates to:
  /// **'Oq avtomobil'**
  String get sceneActorWhite;

  /// No description provided for @sceneActorBlack.
  ///
  /// In uz, this message translates to:
  /// **'Qora avtomobil'**
  String get sceneActorBlack;

  /// No description provided for @sceneActorGreen.
  ///
  /// In uz, this message translates to:
  /// **'Yashil avtomobil'**
  String get sceneActorGreen;

  /// No description provided for @sceneActorYellow.
  ///
  /// In uz, this message translates to:
  /// **'Sariq avtomobil'**
  String get sceneActorYellow;

  /// No description provided for @sceneActorViolet.
  ///
  /// In uz, this message translates to:
  /// **'Binafsha avtomobil'**
  String get sceneActorViolet;

  /// No description provided for @sceneActorMoto.
  ///
  /// In uz, this message translates to:
  /// **'Mototsikl'**
  String get sceneActorMoto;

  /// No description provided for @sceneActorTruck.
  ///
  /// In uz, this message translates to:
  /// **'Yuk avtomobili'**
  String get sceneActorTruck;

  /// No description provided for @sceneActorBus.
  ///
  /// In uz, this message translates to:
  /// **'Avtobus'**
  String get sceneActorBus;

  /// No description provided for @sceneActorTram.
  ///
  /// In uz, this message translates to:
  /// **'Tramvay'**
  String get sceneActorTram;

  /// No description provided for @sceneActorAmbulance.
  ///
  /// In uz, this message translates to:
  /// **'Tez yordam'**
  String get sceneActorAmbulance;

  /// No description provided for @sceneActorPerson.
  ///
  /// In uz, this message translates to:
  /// **'Piyoda'**
  String get sceneActorPerson;

  /// No description provided for @sceneActorCycle.
  ///
  /// In uz, this message translates to:
  /// **'Velosipedchi'**
  String get sceneActorCycle;

  /// No description provided for @scenePhaseWhiteApproaches.
  ///
  /// In uz, this message translates to:
  /// **'Oq avtomobil toʻxtash chizigʻiga yaqinlashadi'**
  String get scenePhaseWhiteApproaches;

  /// No description provided for @scenePhaseWaitRedAmber.
  ///
  /// In uz, this message translates to:
  /// **'Qizil va sariq · Kutish'**
  String get scenePhaseWaitRedAmber;

  /// No description provided for @scenePhaseWaitRed.
  ///
  /// In uz, this message translates to:
  /// **'Qizil chiroq · Kutish'**
  String get scenePhaseWaitRed;

  /// No description provided for @scenePhaseCheckBothSignals.
  ///
  /// In uz, this message translates to:
  /// **'Ikkala yoʻnalishdagi svetoforni tekshiring'**
  String get scenePhaseCheckBothSignals;

  /// No description provided for @scenePhasePedestrianWaits.
  ///
  /// In uz, this message translates to:
  /// **'Piyoda · Ajratuvchi chiziqda kutish'**
  String get scenePhasePedestrianWaits;

  /// No description provided for @scenePhaseExitBlocked.
  ///
  /// In uz, this message translates to:
  /// **'Chiqish band · Kutish'**
  String get scenePhaseExitBlocked;

  /// No description provided for @sceneRouteStraight.
  ///
  /// In uz, this message translates to:
  /// **'Toʻgʻriga'**
  String get sceneRouteStraight;

  /// No description provided for @sceneRouteLeft.
  ///
  /// In uz, this message translates to:
  /// **'Chapga'**
  String get sceneRouteLeft;

  /// No description provided for @sceneRouteRight.
  ///
  /// In uz, this message translates to:
  /// **'Oʻngga'**
  String get sceneRouteRight;

  /// No description provided for @sceneRouteUturn.
  ///
  /// In uz, this message translates to:
  /// **'Qayrilish'**
  String get sceneRouteUturn;

  /// No description provided for @sceneRouteRoad1.
  ///
  /// In uz, this message translates to:
  /// **'1-yoʻl'**
  String get sceneRouteRoad1;

  /// No description provided for @sceneRouteRoad2.
  ///
  /// In uz, this message translates to:
  /// **'2-yoʻl'**
  String get sceneRouteRoad2;

  /// No description provided for @sceneRouteLaneRight.
  ///
  /// In uz, this message translates to:
  /// **'Oʻng boʻlak'**
  String get sceneRouteLaneRight;

  /// No description provided for @sceneRouteLaneMiddle.
  ///
  /// In uz, this message translates to:
  /// **'Oʻrta boʻlak'**
  String get sceneRouteLaneMiddle;

  /// No description provided for @sceneRouteLaneLeft.
  ///
  /// In uz, this message translates to:
  /// **'Chap boʻlak'**
  String get sceneRouteLaneLeft;

  /// No description provided for @lockedTitle.
  ///
  /// In uz, this message translates to:
  /// **'Hisobga kiring'**
  String get lockedTitle;

  /// No description provided for @lockedBody.
  ///
  /// In uz, this message translates to:
  /// **'Hisobsiz dastlabki {topics} ta mavzu va {tickets} ta bilet ochiq. Qolgan barcha boʻlimlar Profil orqali hisobga kirganingizdan keyin ochiladi. Natijalaringiz saqlanib qoladi.'**
  String lockedBody(int topics, int tickets);

  /// No description provided for @lockedAction.
  ///
  /// In uz, this message translates to:
  /// **'Profilga oʻtish'**
  String get lockedAction;

  /// No description provided for @lockedLabel.
  ///
  /// In uz, this message translates to:
  /// **'Hisobga kirish kerak'**
  String get lockedLabel;

  /// No description provided for @lockedSemantics.
  ///
  /// In uz, this message translates to:
  /// **'{title}, hisobga kirish kerak'**
  String lockedSemantics(String title);

  /// No description provided for @profileGuestLimitedHint.
  ///
  /// In uz, this message translates to:
  /// **'Hozir {topics} ta mavzu va {tickets} ta bilet ochiq. Hisobga kirsangiz, barcha boʻlimlar ochiladi va natijalaringiz boshqa qurilmalarda ham saqlanadi.'**
  String profileGuestLimitedHint(int topics, int tickets);

  /// No description provided for @duelTitle.
  ///
  /// In uz, this message translates to:
  /// **'Duel'**
  String get duelTitle;

  /// No description provided for @duelEntryDesc.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa oʻquvchi bilan bellashing, reytingingizni oshiring'**
  String get duelEntryDesc;

  /// No description provided for @duelSignInTitle.
  ///
  /// In uz, this message translates to:
  /// **'Reytingli duel uchun hisob kerak'**
  String get duelSignInTitle;

  /// No description provided for @duelSignInBody.
  ///
  /// In uz, this message translates to:
  /// **'Reyting hisobingizga bogʻlanadi. Boshqa oʻyinchilar ismingizni ham, raqamingizni ham koʻrmaydi, faqat taxallusingizni koʻradi.'**
  String get duelSignInBody;

  /// No description provided for @duelRating.
  ///
  /// In uz, this message translates to:
  /// **'Reyting'**
  String get duelRating;

  /// No description provided for @duelProvisional.
  ///
  /// In uz, this message translates to:
  /// **'Dastlabki reyting: birinchi 10 ta duelda tezroq oʻzgaradi'**
  String get duelProvisional;

  /// No description provided for @duelRank.
  ///
  /// In uz, this message translates to:
  /// **'{rank}-oʻrin'**
  String duelRank(int rank);

  /// No description provided for @duelWins.
  ///
  /// In uz, this message translates to:
  /// **'Gʻalaba'**
  String get duelWins;

  /// No description provided for @duelDraws.
  ///
  /// In uz, this message translates to:
  /// **'Durang'**
  String get duelDraws;

  /// No description provided for @duelLosses.
  ///
  /// In uz, this message translates to:
  /// **'Magʻlubiyat'**
  String get duelLosses;

  /// No description provided for @duelChangeNickname.
  ///
  /// In uz, this message translates to:
  /// **'Boshqa taxallus tanlash'**
  String get duelChangeNickname;

  /// No description provided for @duelStart.
  ///
  /// In uz, this message translates to:
  /// **'Raqib topish'**
  String get duelStart;

  /// No description provided for @duelContinue.
  ///
  /// In uz, this message translates to:
  /// **'Duelni davom ettirish'**
  String get duelContinue;

  /// No description provided for @duelRules.
  ///
  /// In uz, this message translates to:
  /// **'Ikkalangizga bir xil 10 ta savol va 5 daqiqa beriladi. Koʻproq toʻgʻri javob bergan yutadi, teng boʻlsa tezroq tugatgan.'**
  String get duelRules;

  /// No description provided for @duelHistory.
  ///
  /// In uz, this message translates to:
  /// **'Oxirgi duellar'**
  String get duelHistory;

  /// No description provided for @duelHistoryEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Hali duel oʻynamagansiz.'**
  String get duelHistoryEmpty;

  /// No description provided for @duelLeaderboard.
  ///
  /// In uz, this message translates to:
  /// **'Reyting jadvali'**
  String get duelLeaderboard;

  /// No description provided for @duelLeaderboardEmpty.
  ///
  /// In uz, this message translates to:
  /// **'Jadvalga kirish uchun kamida {count} ta reytingli duel oʻynash kerak. Hozircha hech kim yoʻq.'**
  String duelLeaderboardEmpty(int count);

  /// No description provided for @duelLeaderboardNotYet.
  ///
  /// In uz, this message translates to:
  /// **'Jadvalga kirish uchun yana {count} ta reytingli duel oʻynang.'**
  String duelLeaderboardNotYet(int count);

  /// No description provided for @duelGames.
  ///
  /// In uz, this message translates to:
  /// **'{count} ta duel'**
  String duelGames(int count);

  /// No description provided for @duelSearching.
  ///
  /// In uz, this message translates to:
  /// **'Raqib qidirilmoqda'**
  String get duelSearching;

  /// No description provided for @duelSearchingBody.
  ///
  /// In uz, this message translates to:
  /// **'Reytingi sizga yaqin oʻyinchini qidiryapmiz.'**
  String get duelSearchingBody;

  /// No description provided for @duelNobody.
  ///
  /// In uz, this message translates to:
  /// **'Hozir bu yerda raqib yoʻq. Savollarga hoziroq javob bersangiz, 48 soat ichida raqib xuddi shu savollarni ishlaydi va natija oʻshanda chiqadi.'**
  String get duelNobody;

  /// No description provided for @duelPlayNow.
  ///
  /// In uz, this message translates to:
  /// **'Hozir oʻynash'**
  String get duelPlayNow;

  /// No description provided for @duelYou.
  ///
  /// In uz, this message translates to:
  /// **'Siz'**
  String get duelYou;

  /// No description provided for @duelOpponent.
  ///
  /// In uz, this message translates to:
  /// **'Raqib'**
  String get duelOpponent;

  /// No description provided for @duelOpponentUnknown.
  ///
  /// In uz, this message translates to:
  /// **'Raqib kutilmoqda'**
  String get duelOpponentUnknown;

  /// No description provided for @duelOpponentDeleted.
  ///
  /// In uz, this message translates to:
  /// **'Oʻchirilgan hisob'**
  String get duelOpponentDeleted;

  /// No description provided for @duelStartsIn.
  ///
  /// In uz, this message translates to:
  /// **'Boshlanishiga {seconds} soniya'**
  String duelStartsIn(int seconds);

  /// No description provided for @duelTimeLeft.
  ///
  /// In uz, this message translates to:
  /// **'Qolgan vaqt: {time}'**
  String duelTimeLeft(String time);

  /// No description provided for @duelScoreSemantics.
  ///
  /// In uz, this message translates to:
  /// **'{name}: {answered} ta javob, {correct} tasi toʻgʻri'**
  String duelScoreSemantics(String name, int answered, int correct);

  /// No description provided for @duelReconnecting.
  ///
  /// In uz, this message translates to:
  /// **'Aloqa uzildi, qayta ulanmoqda. Vaqt ketmoqda.'**
  String get duelReconnecting;

  /// No description provided for @duelWaitLive.
  ///
  /// In uz, this message translates to:
  /// **'Raqib hali oʻynayapti'**
  String get duelWaitLive;

  /// No description provided for @duelWaitOpen.
  ///
  /// In uz, this message translates to:
  /// **'Javoblaringiz saqlandi'**
  String get duelWaitOpen;

  /// No description provided for @duelWaitOpenBody.
  ///
  /// In uz, this message translates to:
  /// **'48 soat ichida raqib topilsa, natija va reyting duellar roʻyxatida chiqadi. Topilmasa, reytingingiz oʻzgarmaydi.'**
  String get duelWaitOpenBody;

  /// No description provided for @duelWin.
  ///
  /// In uz, this message translates to:
  /// **'Gʻalaba!'**
  String get duelWin;

  /// No description provided for @duelDraw.
  ///
  /// In uz, this message translates to:
  /// **'Durang'**
  String get duelDraw;

  /// No description provided for @duelLoss.
  ///
  /// In uz, this message translates to:
  /// **'Bu safar raqib yutdi'**
  String get duelLoss;

  /// No description provided for @duelExpired.
  ///
  /// In uz, this message translates to:
  /// **'Raqib topilmadi, reyting oʻzgarmadi'**
  String get duelExpired;

  /// No description provided for @duelNotRatedFast.
  ///
  /// In uz, this message translates to:
  /// **'Javoblar juda tez berilgani uchun bu duel reytingga hisoblanmadi.'**
  String get duelNotRatedFast;

  /// No description provided for @duelNotRated.
  ///
  /// In uz, this message translates to:
  /// **'Bu duel reytingga hisoblanmadi.'**
  String get duelNotRated;

  /// No description provided for @duelOpponentResigned.
  ///
  /// In uz, this message translates to:
  /// **'Raqib taslim boʻldi'**
  String get duelOpponentResigned;

  /// No description provided for @duelRatingChange.
  ///
  /// In uz, this message translates to:
  /// **'Reyting: {before} → {after}'**
  String duelRatingChange(int before, int after);

  /// No description provided for @duelReview.
  ///
  /// In uz, this message translates to:
  /// **'Savollar'**
  String get duelReview;

  /// No description provided for @duelAgain.
  ///
  /// In uz, this message translates to:
  /// **'Yana duel'**
  String get duelAgain;

  /// No description provided for @duelLeaveTitle.
  ///
  /// In uz, this message translates to:
  /// **'Taslim boʻlasizmi?'**
  String get duelLeaveTitle;

  /// No description provided for @duelLeaveBody.
  ///
  /// In uz, this message translates to:
  /// **'Hozir chiqsangiz, duelda yutqazgan boʻlasiz va reytingingiz kamayadi.'**
  String get duelLeaveBody;

  /// No description provided for @duelLeaveAloneBody.
  ///
  /// In uz, this message translates to:
  /// **'Hozir chiqsangiz, shu paytgacha bergan javoblaringiz yakuniy natija boʻlib qoladi.'**
  String get duelLeaveAloneBody;

  /// No description provided for @duelLeaveConfirm.
  ///
  /// In uz, this message translates to:
  /// **'Chiqish'**
  String get duelLeaveConfirm;

  /// No description provided for @duelErrTooMany.
  ///
  /// In uz, this message translates to:
  /// **'5 ta duelingiz raqib kutmoqda. Avval ulardan biri tugashi kerak.'**
  String get duelErrTooMany;

  /// No description provided for @duelErrContent.
  ///
  /// In uz, this message translates to:
  /// **'Savollar toʻplamingiz server bilan mos emas. Profil boʻlimida yangilanishni tekshiring.'**
  String get duelErrContent;

  /// No description provided for @duelRetry.
  ///
  /// In uz, this message translates to:
  /// **'Qayta urinish'**
  String get duelRetry;

  /// No description provided for @duelBotPlay.
  ///
  /// In uz, this message translates to:
  /// **'Bot bilan oʻynash'**
  String get duelBotPlay;

  /// No description provided for @duelBotPick.
  ///
  /// In uz, this message translates to:
  /// **'Bot darajasini tanlang'**
  String get duelBotPick;

  /// No description provided for @duelBotNote.
  ///
  /// In uz, this message translates to:
  /// **'Bot — kompyuter raqib. Internet kerak emas, reyting oʻzgarmaydi.'**
  String get duelBotNote;

  /// No description provided for @duelBotEasy.
  ///
  /// In uz, this message translates to:
  /// **'Oson'**
  String get duelBotEasy;

  /// No description provided for @duelBotMedium.
  ///
  /// In uz, this message translates to:
  /// **'Oʻrta'**
  String get duelBotMedium;

  /// No description provided for @duelBotHard.
  ///
  /// In uz, this message translates to:
  /// **'Qiyin'**
  String get duelBotHard;

  /// No description provided for @duelBotName.
  ///
  /// In uz, this message translates to:
  /// **'Bot · {level}'**
  String duelBotName(String level);

  /// No description provided for @duelLeaveBotBody.
  ///
  /// In uz, this message translates to:
  /// **'Hozir chiqsangiz, bot yutgan hisoblanadi. Reytingingiz oʻzgarmaydi.'**
  String get duelLeaveBotBody;

  /// No description provided for @duelNotRatedBot.
  ///
  /// In uz, this message translates to:
  /// **'Bot bilan duel reytingni oʻzgartirmaydi.'**
  String get duelNotRatedBot;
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
