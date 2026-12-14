import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_aeb.dart';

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
  static const List<Locale> supportedLocales = <Locale>[Locale('aeb')];

  /// No description provided for @appTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Souk Live'**
  String get appTitle;

  /// No description provided for @discoveryTitle.
  ///
  /// In aeb, this message translates to:
  /// **'El lives'**
  String get discoveryTitle;

  /// No description provided for @discoverySearchHint.
  ///
  /// In aeb, this message translates to:
  /// **'Lawej 3la 7aja...'**
  String get discoverySearchHint;

  /// No description provided for @discoveryEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Mafamma 7atta live taw'**
  String get discoveryEmpty;

  /// No description provided for @liveNowBadge.
  ///
  /// In aeb, this message translates to:
  /// **'Live taw'**
  String get liveNowBadge;

  /// No description provided for @upcomingBadge.
  ///
  /// In aeb, this message translates to:
  /// **'Ba3d chwaya'**
  String get upcomingBadge;

  /// No description provided for @sellerStudioTitle.
  ///
  /// In aeb, this message translates to:
  /// **'El studio mte3i'**
  String get sellerStudioTitle;

  /// No description provided for @prepareLiveTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Thabbet fel 7wayej 9bal el live'**
  String get prepareLiveTitle;

  /// No description provided for @goLiveButton.
  ///
  /// In aeb, this message translates to:
  /// **'Ebda el live'**
  String get goLiveButton;

  /// No description provided for @goLiveBlocked.
  ///
  /// In aeb, this message translates to:
  /// **'Lazem tthabbet 3al a9al 7aja wa7da 9bal ma tebda'**
  String get goLiveBlocked;

  /// No description provided for @liveConnecting.
  ///
  /// In aeb, this message translates to:
  /// **'9a3ed yconnecti...'**
  String get liveConnecting;

  /// No description provided for @liveReconnecting.
  ///
  /// In aeb, this message translates to:
  /// **'El connexion ta7et, 9a3ed nraj3ouha...'**
  String get liveReconnecting;

  /// No description provided for @liveEnded.
  ///
  /// In aeb, this message translates to:
  /// **'El live wfa'**
  String get liveEnded;

  /// No description provided for @liveFailed.
  ///
  /// In aeb, this message translates to:
  /// **'Famma mochkla, 3awed jarreb'**
  String get liveFailed;

  /// No description provided for @requestBuy.
  ///
  /// In aeb, this message translates to:
  /// **'N7eb nechri'**
  String get requestBuy;

  /// No description provided for @requestAccept.
  ///
  /// In aeb, this message translates to:
  /// **'Mriguel'**
  String get requestAccept;

  /// No description provided for @requestHold.
  ///
  /// In aeb, this message translates to:
  /// **'Khalliha ba3d'**
  String get requestHold;

  /// No description provided for @requestReject.
  ///
  /// In aeb, this message translates to:
  /// **'Le'**
  String get requestReject;

  /// No description provided for @heldRequestsTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Talabet testanna fik'**
  String get heldRequestsTitle;

  /// No description provided for @viewerCount.
  ///
  /// In aeb, this message translates to:
  /// **'{count} ytfarrjou'**
  String viewerCount(int count);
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
      <String>['aeb'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'aeb':
      return AppLocalizationsAeb();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
