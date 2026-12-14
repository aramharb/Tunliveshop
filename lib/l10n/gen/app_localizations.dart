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

  /// No description provided for @loginTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Marhbe bik fi Souk Live'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In aeb, this message translates to:
  /// **'Chri w bi3 fel live, b soum mezyen'**
  String get loginSubtitle;

  /// No description provided for @loginGoogle.
  ///
  /// In aeb, this message translates to:
  /// **'Odkhol b Google'**
  String get loginGoogle;

  /// No description provided for @loginGoogleSoon.
  ///
  /// In aeb, this message translates to:
  /// **'Google yemchi ki nzidou el mfeti7'**
  String get loginGoogleSoon;

  /// No description provided for @loginDevBuyer.
  ///
  /// In aeb, this message translates to:
  /// **'Odkhol ka chari (test)'**
  String get loginDevBuyer;

  /// No description provided for @loginDevSeller.
  ///
  /// In aeb, this message translates to:
  /// **'Odkhol ka bayya3 (test)'**
  String get loginDevSeller;

  /// No description provided for @navLives.
  ///
  /// In aeb, this message translates to:
  /// **'Lives'**
  String get navLives;

  /// No description provided for @navStudio.
  ///
  /// In aeb, this message translates to:
  /// **'Studio'**
  String get navStudio;

  /// No description provided for @navProfile.
  ///
  /// In aeb, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @categoryAll.
  ///
  /// In aeb, this message translates to:
  /// **'Kol chay'**
  String get categoryAll;

  /// No description provided for @categoryClothes.
  ///
  /// In aeb, this message translates to:
  /// **'7wayej'**
  String get categoryClothes;

  /// No description provided for @categoryShoes.
  ///
  /// In aeb, this message translates to:
  /// **'Sbabet'**
  String get categoryShoes;

  /// No description provided for @categoryBeauty.
  ///
  /// In aeb, this message translates to:
  /// **'Maquillage'**
  String get categoryBeauty;

  /// No description provided for @categoryTech.
  ///
  /// In aeb, this message translates to:
  /// **'Electronique'**
  String get categoryTech;

  /// No description provided for @categoryHome.
  ///
  /// In aeb, this message translates to:
  /// **'Dar'**
  String get categoryHome;

  /// No description provided for @retry.
  ///
  /// In aeb, this message translates to:
  /// **'3awed'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In aeb, this message translates to:
  /// **'Batel'**
  String get cancel;

  /// No description provided for @pinnedItemTitle.
  ///
  /// In aeb, this message translates to:
  /// **'El 7aja elli tetbe3 taw'**
  String get pinnedItemTitle;

  /// No description provided for @requestNoPinned.
  ///
  /// In aeb, this message translates to:
  /// **'Estanna el bayya3 ywarri 7aja'**
  String get requestNoPinned;

  /// No description provided for @requestSent.
  ///
  /// In aeb, this message translates to:
  /// **'Talabek wsel lel bayya3'**
  String get requestSent;

  /// No description provided for @simulatedLive.
  ///
  /// In aeb, this message translates to:
  /// **'Live test (mafamech video 7a9i9i)'**
  String get simulatedLive;

  /// No description provided for @cameraUnavailable.
  ///
  /// In aeb, this message translates to:
  /// **'El camera ma 5dmetch'**
  String get cameraUnavailable;

  /// No description provided for @studioNewLive.
  ///
  /// In aeb, this message translates to:
  /// **'Live jdid'**
  String get studioNewLive;

  /// No description provided for @studioMyLives.
  ///
  /// In aeb, this message translates to:
  /// **'Lives mte3i'**
  String get studioMyLives;

  /// No description provided for @studioNoLives.
  ///
  /// In aeb, this message translates to:
  /// **'Mazelt ma 3maltech live'**
  String get studioNoLives;

  /// No description provided for @studioOpenLive.
  ///
  /// In aeb, this message translates to:
  /// **'Kammel'**
  String get studioOpenLive;

  /// No description provided for @newLiveTitleLabel.
  ///
  /// In aeb, this message translates to:
  /// **'3onwen el live'**
  String get newLiveTitleLabel;

  /// No description provided for @newLiveCategoryLabel.
  ///
  /// In aeb, this message translates to:
  /// **'Categorie'**
  String get newLiveCategoryLabel;

  /// No description provided for @newLiveCreate.
  ///
  /// In aeb, this message translates to:
  /// **'A3mel'**
  String get newLiveCreate;

  /// No description provided for @heldEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Mafamma 7atta talab yestanna'**
  String get heldEmpty;

  /// No description provided for @heldConfirm.
  ///
  /// In aeb, this message translates to:
  /// **'Akked'**
  String get heldConfirm;

  /// No description provided for @noItems.
  ///
  /// In aeb, this message translates to:
  /// **'Ma3andekch 7wayej'**
  String get noItems;

  /// No description provided for @checkPhoto.
  ///
  /// In aeb, this message translates to:
  /// **'Taswira mriguela'**
  String get checkPhoto;

  /// No description provided for @checkPrice.
  ///
  /// In aeb, this message translates to:
  /// **'Essoum s7i7'**
  String get checkPrice;

  /// No description provided for @checkSize.
  ///
  /// In aeb, this message translates to:
  /// **'El 9ays s7i7'**
  String get checkSize;

  /// No description provided for @checkCondition.
  ///
  /// In aeb, this message translates to:
  /// **'El 7ala mriguela'**
  String get checkCondition;

  /// No description provided for @checkStock.
  ///
  /// In aeb, this message translates to:
  /// **'Mawjouda fel stock'**
  String get checkStock;

  /// No description provided for @checkComplete.
  ///
  /// In aeb, this message translates to:
  /// **'Mthabta'**
  String get checkComplete;

  /// No description provided for @checkedCount.
  ///
  /// In aeb, this message translates to:
  /// **'{checked} mthabtin men {total}'**
  String checkedCount(int checked, int total);

  /// No description provided for @endLiveButton.
  ///
  /// In aeb, this message translates to:
  /// **'Wa99ef el live'**
  String get endLiveButton;

  /// No description provided for @requestQueueTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Talabet'**
  String get requestQueueTitle;

  /// No description provided for @requestQueueEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Mazelt ma jet 7atta talab'**
  String get requestQueueEmpty;

  /// No description provided for @pinButton.
  ///
  /// In aeb, this message translates to:
  /// **'Warri'**
  String get pinButton;

  /// No description provided for @pinnedLabel.
  ///
  /// In aeb, this message translates to:
  /// **'9a3da tetwarra'**
  String get pinnedLabel;

  /// No description provided for @requestStatusPending.
  ///
  /// In aeb, this message translates to:
  /// **'Jdid'**
  String get requestStatusPending;

  /// No description provided for @requestStatusHeld.
  ///
  /// In aeb, this message translates to:
  /// **'Testanna'**
  String get requestStatusHeld;

  /// No description provided for @requestStatusAccepted.
  ///
  /// In aeb, this message translates to:
  /// **'Mriguel'**
  String get requestStatusAccepted;

  /// No description provided for @requestStatusRejected.
  ///
  /// In aeb, this message translates to:
  /// **'Mrfoudh'**
  String get requestStatusRejected;

  /// No description provided for @orderCreated.
  ///
  /// In aeb, this message translates to:
  /// **'Commande t3amlet, el 5lass ki tousel'**
  String get orderCreated;

  /// No description provided for @ruleItemNotChecked.
  ///
  /// In aeb, this message translates to:
  /// **'El 7aja hedhi mazelt ma tthabtetch'**
  String get ruleItemNotChecked;

  /// No description provided for @ruleNotOwner.
  ///
  /// In aeb, this message translates to:
  /// **'Ma3andekch el 7a9 ta3mel hedhi'**
  String get ruleNotOwner;

  /// No description provided for @ruleNotFound.
  ///
  /// In aeb, this message translates to:
  /// **'Ma l9inech'**
  String get ruleNotFound;

  /// No description provided for @ruleLiveNotOn.
  ///
  /// In aeb, this message translates to:
  /// **'El live mouch ye5dem taw'**
  String get ruleLiveNotOn;

  /// No description provided for @networkError.
  ///
  /// In aeb, this message translates to:
  /// **'Famma mochkla fel internet'**
  String get networkError;

  /// No description provided for @profileRoleSeller.
  ///
  /// In aeb, this message translates to:
  /// **'Bayya3'**
  String get profileRoleSeller;

  /// No description provided for @profileRoleBuyer.
  ///
  /// In aeb, this message translates to:
  /// **'Chari'**
  String get profileRoleBuyer;

  /// No description provided for @signOut.
  ///
  /// In aeb, this message translates to:
  /// **'O5rej'**
  String get signOut;

  /// No description provided for @mockModeNote.
  ///
  /// In aeb, this message translates to:
  /// **'Mode test: data mta3 test, mafamech flous wala video 7a9i9i'**
  String get mockModeNote;

  /// No description provided for @sellerBy.
  ///
  /// In aeb, this message translates to:
  /// **'3and {name}'**
  String sellerBy(String name);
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
