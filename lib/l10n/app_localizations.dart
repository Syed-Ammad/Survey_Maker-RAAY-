import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ur'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'RAAY'**
  String get appTitle;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navSurveys.
  ///
  /// In en, this message translates to:
  /// **'Surveys'**
  String get navSurveys;

  /// No description provided for @navCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get navCreate;

  /// No description provided for @navFlagged.
  ///
  /// In en, this message translates to:
  /// **'Flagged'**
  String get navFlagged;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @backLabel.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get backLabel;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Showing saved data.'**
  String get offlineBanner;

  /// No description provided for @demoBanner.
  ///
  /// In en, this message translates to:
  /// **'Demo account · Sign up to get Rs 100 demo credit'**
  String get demoBanner;

  /// No description provided for @tagLive.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get tagLive;

  /// No description provided for @tagFlagged.
  ///
  /// In en, this message translates to:
  /// **'Flagged'**
  String get tagFlagged;

  /// No description provided for @tagRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get tagRejected;

  /// No description provided for @tagAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get tagAccepted;

  /// No description provided for @tagPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get tagPending;

  /// No description provided for @tagExchange.
  ///
  /// In en, this message translates to:
  /// **'Exchange'**
  String get tagExchange;

  /// No description provided for @tagPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get tagPaid;

  /// No description provided for @emptyDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get emptyDefaultTitle;

  /// No description provided for @emptyDefaultBody.
  ///
  /// In en, this message translates to:
  /// **'When items are available, they will appear here.'**
  String get emptyDefaultBody;

  /// No description provided for @errorDefaultTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorDefaultTitle;

  /// No description provided for @errorDefaultBody.
  ///
  /// In en, this message translates to:
  /// **'We could not load this content. Check your connection and try again.'**
  String get errorDefaultBody;

  /// No description provided for @milestonePlaceholderTitle.
  ///
  /// In en, this message translates to:
  /// **'RAAY Setup Ready'**
  String get milestonePlaceholderTitle;

  /// No description provided for @milestonePlaceholderSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Milestone 0 & 1 foundation is active in mock mode.'**
  String get milestonePlaceholderSubtitle;

  /// No description provided for @openDesignGallery.
  ///
  /// In en, this message translates to:
  /// **'Open Design System Gallery'**
  String get openDesignGallery;

  /// No description provided for @galleryTitle.
  ///
  /// In en, this message translates to:
  /// **'Design System Gallery'**
  String get galleryTitle;

  /// No description provided for @gallerySwitchLocale.
  ///
  /// In en, this message translates to:
  /// **'Switch language'**
  String get gallerySwitchLocale;

  /// No description provided for @galleryButtons.
  ///
  /// In en, this message translates to:
  /// **'Buttons'**
  String get galleryButtons;

  /// No description provided for @galleryPrimaryButton.
  ///
  /// In en, this message translates to:
  /// **'Primary action'**
  String get galleryPrimaryButton;

  /// No description provided for @gallerySecondaryButton.
  ///
  /// In en, this message translates to:
  /// **'Secondary action'**
  String get gallerySecondaryButton;

  /// No description provided for @galleryTextLink.
  ///
  /// In en, this message translates to:
  /// **'Text link'**
  String get galleryTextLink;

  /// No description provided for @galleryDisabledButton.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get galleryDisabledButton;

  /// No description provided for @galleryLoadingButton.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get galleryLoadingButton;

  /// No description provided for @galleryDestructiveButton.
  ///
  /// In en, this message translates to:
  /// **'Delete item'**
  String get galleryDestructiveButton;

  /// No description provided for @galleryCards.
  ///
  /// In en, this message translates to:
  /// **'Cards & Hero'**
  String get galleryCards;

  /// No description provided for @galleryHeroLabel.
  ///
  /// In en, this message translates to:
  /// **'Your credits'**
  String get galleryHeroLabel;

  /// No description provided for @galleryHeroCaption.
  ///
  /// In en, this message translates to:
  /// **'Earn by answering'**
  String get galleryHeroCaption;

  /// No description provided for @galleryCardTitle.
  ///
  /// In en, this message translates to:
  /// **'Online learning survey'**
  String get galleryCardTitle;

  /// No description provided for @galleryCardSubtitle.
  ///
  /// In en, this message translates to:
  /// **'87 / 150 responses · 6 flagged'**
  String get galleryCardSubtitle;

  /// No description provided for @galleryTagsChips.
  ///
  /// In en, this message translates to:
  /// **'Tags & Chips'**
  String get galleryTagsChips;

  /// No description provided for @galleryInputsControls.
  ///
  /// In en, this message translates to:
  /// **'Inputs & Controls'**
  String get galleryInputsControls;

  /// No description provided for @galleryTextFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Survey title'**
  String get galleryTextFieldLabel;

  /// No description provided for @galleryTextFieldHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Campus dining feedback'**
  String get galleryTextFieldHint;

  /// No description provided for @galleryTextFieldHelper.
  ///
  /// In en, this message translates to:
  /// **'3 to 120 characters'**
  String get galleryTextFieldHelper;

  /// No description provided for @galleryTextFieldError.
  ///
  /// In en, this message translates to:
  /// **'Title must be at least 3 characters'**
  String get galleryTextFieldError;

  /// No description provided for @galleryToggleLabel.
  ///
  /// In en, this message translates to:
  /// **'Anonymous responses'**
  String get galleryToggleLabel;

  /// No description provided for @galleryToggleSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Answers are not linked to respondent profiles'**
  String get galleryToggleSubtitle;

  /// No description provided for @galleryStepperLabel.
  ///
  /// In en, this message translates to:
  /// **'Responses needed'**
  String get galleryStepperLabel;

  /// No description provided for @galleryProgressLabel.
  ///
  /// In en, this message translates to:
  /// **'Question 3 of 10'**
  String get galleryProgressLabel;

  /// No description provided for @galleryRadioExchangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Exchange (earn credits)'**
  String get galleryRadioExchangeTitle;

  /// No description provided for @galleryRadioExchangeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Cost: 150 credits · You have: 120 credits'**
  String get galleryRadioExchangeSubtitle;

  /// No description provided for @galleryRadioPaidTitle.
  ///
  /// In en, this message translates to:
  /// **'Paid (simulated)'**
  String get galleryRadioPaidTitle;

  /// No description provided for @galleryRadioPaidSubtitle.
  ///
  /// In en, this message translates to:
  /// **'PKR 2,400 · Demo wallet'**
  String get galleryRadioPaidSubtitle;

  /// No description provided for @galleryStatesOverlays.
  ///
  /// In en, this message translates to:
  /// **'States & Overlays'**
  String get galleryStatesOverlays;

  /// No description provided for @galleryShowToast.
  ///
  /// In en, this message translates to:
  /// **'Show toast'**
  String get galleryShowToast;

  /// No description provided for @galleryShowSheet.
  ///
  /// In en, this message translates to:
  /// **'Show bottom sheet'**
  String get galleryShowSheet;

  /// No description provided for @galleryShowDialog.
  ///
  /// In en, this message translates to:
  /// **'Show confirm dialog'**
  String get galleryShowDialog;

  /// No description provided for @galleryToastMessage.
  ///
  /// In en, this message translates to:
  /// **'Question removed'**
  String get galleryToastMessage;

  /// No description provided for @gallerySheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Preview bottom sheet'**
  String get gallerySheetTitle;

  /// No description provided for @gallerySheetBody.
  ///
  /// In en, this message translates to:
  /// **'Bottom sheets follow the Indigo Calm spacing and rounded surface style.'**
  String get gallerySheetBody;

  /// No description provided for @galleryDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Publish survey?'**
  String get galleryDialogTitle;

  /// No description provided for @galleryDialogBody.
  ///
  /// In en, this message translates to:
  /// **'Once published, your survey becomes visible to eligible respondents.'**
  String get galleryDialogBody;

  /// No description provided for @gallerySkeletonLabel.
  ///
  /// In en, this message translates to:
  /// **'Loading skeleton'**
  String get gallerySkeletonLabel;

  /// No description provided for @stepperDecrease.
  ///
  /// In en, this message translates to:
  /// **'Decrease'**
  String get stepperDecrease;

  /// No description provided for @stepperIncrease.
  ///
  /// In en, this message translates to:
  /// **'Increase'**
  String get stepperIncrease;

  /// No description provided for @passwordShow.
  ///
  /// In en, this message translates to:
  /// **'Show text'**
  String get passwordShow;

  /// No description provided for @passwordHide.
  ///
  /// In en, this message translates to:
  /// **'Hide text'**
  String get passwordHide;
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
      <String>['en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
