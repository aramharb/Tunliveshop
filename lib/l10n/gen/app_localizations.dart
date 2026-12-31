import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_aeb.dart';
import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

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
    Locale('aeb'),
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In aeb, this message translates to:
  /// **'FripiLive'**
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
  /// **'7adher el produits 9bal el live'**
  String get prepareLiveTitle;

  /// No description provided for @goLiveButton.
  ///
  /// In aeb, this message translates to:
  /// **'Ebda el live'**
  String get goLiveButton;

  /// No description provided for @liveConnecting.
  ///
  /// In aeb, this message translates to:
  /// **'9a3ed yconnecti...'**
  String get liveConnecting;

  /// No description provided for @liveReconnecting.
  ///
  /// In aeb, this message translates to:
  /// **'El connexion ta7et, 9a3din nraj3ou faha...'**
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

  /// No description provided for @viewerCount.
  ///
  /// In aeb, this message translates to:
  /// **'{count} ytfarrjou'**
  String viewerCount(int count);

  /// No description provided for @loginTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Marhbe bik fi FripiLive'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In aeb, this message translates to:
  /// **'echhri w bi3 fel live, b soum sem7'**
  String get loginSubtitle;

  /// No description provided for @loginGoogle.
  ///
  /// In aeb, this message translates to:
  /// **'Odkhol b Google'**
  String get loginGoogle;

  /// No description provided for @loginGoogleSoon.
  ///
  /// In aeb, this message translates to:
  /// **'Google yemchi ki nzidouh el key'**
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

  /// No description provided for @appLanguage.
  ///
  /// In aeb, this message translates to:
  /// **'El lougha'**
  String get appLanguage;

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

  /// No description provided for @categoryName.
  ///
  /// In aeb, this message translates to:
  /// **'{category, select, hwayej{7wayej} hwayej_robe{Robe} hwayej_mrawel{Mrawel} hwayej_jean{Jean} hwayej_jupe{Jupe} hwayej_tricou{Tricou} hwayej_chemise{Chemise} hwayej_vestoett{Vestoett} hwayej_kabbout{Kabbout} hwayej_pull{Pull} hwayej_costume{Costume} hwayej_jebba{Jebba w lebsa ta9lidia} hwayej_sport{7wayej sport} hwayej_pyjama{Pyjama} hwayej_dakhili{7wayej dakhlania} hwayej_hijab{7ijab} sbabet{Sbabet} sbabet_sbadri{Sbadri} sbabet_sandale{Sandale} sbabet_botte{Botte} sbabet_talon{Talon} sbabet_claquette{Claquette} sbabet_mocassin{Mocassin} accessoires{Accessoires} accessoires_sac{Sac} accessoires_montre{Mongela} accessoires_bijoux{Bijoux} accessoires_lunettes{Nadharat} accessoires_foulard{Foulard} accessoires_ceinture{Sebta} accessoires_casquette{Casquette w bonnet} accessoires_portefeuille{Portefeuille} sghar{Sghar} sghar_bebe{Bebe} sghar_bnet{Bnet} sghar_wled{Wled} sghar_sbabet{Sbabet sghar} sghar_jouets{L3ab} sghar_poussette{Poussette} maquillage{Maquillage} maquillage_wejh{Wejh} maquillage_yeux{3inin} maquillage_levres{Chwereb} maquillage_ongles{Dhwefer} maquillage_parfum{Parfum} maquillage_peau{Creme w bachra} maquillage_cheveux{Ch3ar} electronique{Electronique} electronique_telephone{Telifoun} electronique_casque{Casque w kit} electronique_chargeur{Chargeur w cable} electronique_montre{Montre connectée} electronique_pc{PC w tablette} electronique_tv{TV} electronique_jeuxvideo{Jeux vidéo} electronique_photo{Appareil photo} electromenager{Electromenager} electromenager_frigo{Frigidaire} electromenager_machine{Machine ghsil} electromenager_four{Four w gaz} electromenager_climatiseur{Climatiseur} electromenager_petit{Petit electro} dar{Dar} dar_tapis{Zrabi} dar_rideaux{Rideaux} dar_lampe{Lampe} dar_decoration{Decoration} dar_mraya{Mraya} dar_jardin{Jnina} bitnoum{Bit noum} bitnoum_lit{Farch} bitnoum_matelas{Matelas} bitnoum_armoire{Khzena} bitnoum_draps{Drapet} bitnoum_couverture{Couverture w ghta} bitnoum_oreiller{Mkhadda} sala{Sala} sala_canape{Canapé} sala_table{Tawla} sala_meubletv{Meuble TV} sala_chaise{Kirsi} sala_coussin{Coussin} koujina{Koujina} koujina_fnajel{Fnajel w kisen} koujina_plats{S7oun} koujina_casseroles{Tnajer} koujina_nappe{Nappe} koujina_rangement{Rangement} sport{Sport} sport_equipement{Materiel sport} sport_velo{Bisklet} sport_foot{Koura} sport_camping{Camping} ktob{Ktob w 9raya} ktob_livres{Ktob} ktob_fournitures{Adawet 9raya} ktob_cartable{Cartable} ktob_jeux{Jeux w puzzle} artisanat{Artisanat} artisanat_fokhar{Fokhar} artisanat_margoum{Margoum} artisanat_cuivre{N7as} artisanat_bois{Khchab} other{}}'**
  String categoryName(String category);

  /// No description provided for @retry.
  ///
  /// In aeb, this message translates to:
  /// **'3awed'**
  String get retry;

  /// No description provided for @cancel.
  ///
  /// In aeb, this message translates to:
  /// **'cancel'**
  String get cancel;

  /// No description provided for @pinnedItemTitle.
  ///
  /// In aeb, this message translates to:
  /// **'El 7aja elli tetbe3 taw'**
  String get pinnedItemTitle;

  /// No description provided for @requestNoPinned.
  ///
  /// In aeb, this message translates to:
  /// **'Estanna el bayya3 ywarri produit'**
  String get requestNoPinned;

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

  /// No description provided for @noItems.
  ///
  /// In aeb, this message translates to:
  /// **'Ma3andekch 7wayej'**
  String get noItems;

  /// No description provided for @endLiveButton.
  ///
  /// In aeb, this message translates to:
  /// **'Wa99ef el live'**
  String get endLiveButton;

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

  /// No description provided for @ruleNotOwner.
  ///
  /// In aeb, this message translates to:
  /// **'Ma3andekch el 7a9 ta3mel hedhi'**
  String get ruleNotOwner;

  /// No description provided for @ruleNotFound.
  ///
  /// In aeb, this message translates to:
  /// **'mch mawjoud'**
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
  /// **'baya3'**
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

  /// No description provided for @buyNow.
  ///
  /// In aeb, this message translates to:
  /// **'Echri taw'**
  String get buyNow;

  /// No description provided for @buyReserved.
  ///
  /// In aeb, this message translates to:
  /// **'Mabrouk! El produit mahjouzlek, el bayya3 bech ykallmek bech yconfirmi'**
  String get buyReserved;

  /// No description provided for @buyBackup.
  ///
  /// In aeb, this message translates to:
  /// **'seb9ouk fel offre. Enti n°{position} fil liste: ken el lowel ma akkedch, el bayya3 ykallmek'**
  String buyBackup(int position);

  /// No description provided for @buyStatusReserved.
  ///
  /// In aeb, this message translates to:
  /// **'Mahjouzlek'**
  String get buyStatusReserved;

  /// No description provided for @buyStatusBackup.
  ///
  /// In aeb, this message translates to:
  /// **'N°{position} fil liste'**
  String buyStatusBackup(int position);

  /// No description provided for @ruleSoldOut.
  ///
  /// In aeb, this message translates to:
  /// **'Tbe3 kol chay, sbe9ouk elli jaw bekry'**
  String get ruleSoldOut;

  /// No description provided for @ruleNotForSale.
  ///
  /// In aeb, this message translates to:
  /// **'El produit hedha ma yetbe3ch b boutton Echri taw'**
  String get ruleNotForSale;

  /// No description provided for @ruleNotPinnable.
  ///
  /// In aeb, this message translates to:
  /// **'Lazem code, soum w quantité 9bal ma twarri el produit'**
  String get ruleNotPinnable;

  /// No description provided for @buyersPanelTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Chkoun chra'**
  String get buyersPanelTitle;

  /// No description provided for @buyersPanelEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'mazel machra had '**
  String get buyersPanelEmpty;

  /// No description provided for @purchaseStatusReserved.
  ///
  /// In aeb, this message translates to:
  /// **'Mahjouz'**
  String get purchaseStatusReserved;

  /// No description provided for @purchaseStatusBackup.
  ///
  /// In aeb, this message translates to:
  /// **'asbar'**
  String get purchaseStatusBackup;

  /// No description provided for @passToNext.
  ///
  /// In aeb, this message translates to:
  /// **'t3ada leli ba3dou'**
  String get passToNext;

  /// No description provided for @passToNextTooltip.
  ///
  /// In aeb, this message translates to:
  /// **'ma confirmach : a3ti lproduit leli ba3dou fel lista '**
  String get passToNextTooltip;

  /// No description provided for @passedToNext.
  ///
  /// In aeb, this message translates to:
  /// **'T3adda lel li ba3dou'**
  String get passedToNext;

  /// No description provided for @buyerPosition.
  ///
  /// In aeb, this message translates to:
  /// **'{position}. {name}'**
  String buyerPosition(int position, String name);

  /// No description provided for @studioOpenPurchasesTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Chkoun chra w mazel yestanna'**
  String get studioOpenPurchasesTitle;

  /// No description provided for @studioOpenPurchasesEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Mafamma 7atta chy mechry'**
  String get studioOpenPurchasesEmpty;

  /// No description provided for @productReady.
  ///
  /// In aeb, this message translates to:
  /// **'7adher'**
  String get productReady;

  /// No description provided for @productMissing.
  ///
  /// In aeb, this message translates to:
  /// **'Ynaqsou: {missing}'**
  String productMissing(String missing);

  /// No description provided for @pinMissingCode.
  ///
  /// In aeb, this message translates to:
  /// **'code'**
  String get pinMissingCode;

  /// No description provided for @pinMissingPrice.
  ///
  /// In aeb, this message translates to:
  /// **'soum'**
  String get pinMissingPrice;

  /// No description provided for @pinMissingStock.
  ///
  /// In aeb, this message translates to:
  /// **'quantité'**
  String get pinMissingStock;

  /// No description provided for @itemStock.
  ///
  /// In aeb, this message translates to:
  /// **'{count} fel stock'**
  String itemStock(int count);

  /// No description provided for @sellingMethodFixed.
  ///
  /// In aeb, this message translates to:
  /// **'soum fixe'**
  String get sellingMethodFixed;

  /// No description provided for @sellingMethodAuction.
  ///
  /// In aeb, this message translates to:
  /// **'chkoun zad'**
  String get sellingMethodAuction;

  /// No description provided for @save.
  ///
  /// In aeb, this message translates to:
  /// **'Sajjel'**
  String get save;

  /// No description provided for @saved.
  ///
  /// In aeb, this message translates to:
  /// **'tsajalt mabrouk'**
  String get saved;

  /// No description provided for @delete.
  ///
  /// In aeb, this message translates to:
  /// **'Fasakh'**
  String get delete;

  /// No description provided for @deleted.
  ///
  /// In aeb, this message translates to:
  /// **'Tfasakh'**
  String get deleted;

  /// No description provided for @fieldRequired.
  ///
  /// In aeb, this message translates to:
  /// **'Lazem t3abbi hedhi'**
  String get fieldRequired;

  /// No description provided for @profileEdit.
  ///
  /// In aeb, this message translates to:
  /// **'Badel el profil'**
  String get profileEdit;

  /// No description provided for @profileName.
  ///
  /// In aeb, this message translates to:
  /// **'Esmek'**
  String get profileName;

  /// No description provided for @profileUsername.
  ///
  /// In aeb, this message translates to:
  /// **'Username'**
  String get profileUsername;

  /// No description provided for @profileUsernameHelp.
  ///
  /// In aeb, this message translates to:
  /// **'Men 3 l 20 7arf: a-z, 0-9, _ w .'**
  String get profileUsernameHelp;

  /// No description provided for @profilePhone.
  ///
  /// In aeb, this message translates to:
  /// **'Noumrou el telifoun'**
  String get profilePhone;

  /// No description provided for @profilePhoneHint.
  ///
  /// In aeb, this message translates to:
  /// **'22 123 456'**
  String get profilePhoneHint;

  /// No description provided for @profilePhotoGallery.
  ///
  /// In aeb, this message translates to:
  /// **'5ou taswira mel galerie'**
  String get profilePhotoGallery;

  /// No description provided for @profilePhotoCamera.
  ///
  /// In aeb, this message translates to:
  /// **'Sawwer b el camera'**
  String get profilePhotoCamera;

  /// No description provided for @addressesTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Adresset el livraison'**
  String get addressesTitle;

  /// No description provided for @addressesEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Mazelt ma zedt 7atta adresse'**
  String get addressesEmpty;

  /// No description provided for @addressAdd.
  ///
  /// In aeb, this message translates to:
  /// **'Zid adresse'**
  String get addressAdd;

  /// No description provided for @addressEdit.
  ///
  /// In aeb, this message translates to:
  /// **'Badel el adresse'**
  String get addressEdit;

  /// No description provided for @addressLabel.
  ///
  /// In aeb, this message translates to:
  /// **'Esm el adresse (dar, khedma...)'**
  String get addressLabel;

  /// No description provided for @addressRecipient.
  ///
  /// In aeb, this message translates to:
  /// **'chkoun chya5ou commande'**
  String get addressRecipient;

  /// No description provided for @addressPhone.
  ///
  /// In aeb, this message translates to:
  /// **'Noumrou el telifoun'**
  String get addressPhone;

  /// No description provided for @addressSecondPhone.
  ///
  /// In aeb, this message translates to:
  /// **'Noumrou e5er (ki t7eb)'**
  String get addressSecondPhone;

  /// No description provided for @addressGovernorate.
  ///
  /// In aeb, this message translates to:
  /// **'El wilaya'**
  String get addressGovernorate;

  /// No description provided for @addressDelegation.
  ///
  /// In aeb, this message translates to:
  /// **'El mo3tamdiya'**
  String get addressDelegation;

  /// No description provided for @addressStreet.
  ///
  /// In aeb, this message translates to:
  /// **'El adresse (nahj, noumrou, 3imara...)'**
  String get addressStreet;

  /// No description provided for @addressInstructions.
  ///
  /// In aeb, this message translates to:
  /// **'Kelma lel livreur (ki t7eb)'**
  String get addressInstructions;

  /// No description provided for @addressDefault.
  ///
  /// In aeb, this message translates to:
  /// **'adresse principale'**
  String get addressDefault;

  /// No description provided for @addressMakeDefault.
  ///
  /// In aeb, this message translates to:
  /// **'rodha principale'**
  String get addressMakeDefault;

  /// No description provided for @ruleInvalidPhone.
  ///
  /// In aeb, this message translates to:
  /// **'Noumrou tounsi ghalet: lazem 8 ar9am'**
  String get ruleInvalidPhone;

  /// No description provided for @ruleInvalidUsername.
  ///
  /// In aeb, this message translates to:
  /// **'Username ghalet: men 3 l 20 7arf, a-z 0-9 _ .'**
  String get ruleInvalidUsername;

  /// No description provided for @ruleUsernameTaken.
  ///
  /// In aeb, this message translates to:
  /// **'El ism hedha 5dhah 7ad e5er'**
  String get ruleUsernameTaken;

  /// No description provided for @ruleInvalidName.
  ///
  /// In aeb, this message translates to:
  /// **'Ekteb esm s7i7'**
  String get ruleInvalidName;

  /// No description provided for @ruleMissingAddressField.
  ///
  /// In aeb, this message translates to:
  /// **'Kammel el adresse: chkoun yestlem, el mo3tamdiya w el adresse'**
  String get ruleMissingAddressField;

  /// No description provided for @shopEditTitle.
  ///
  /// In aeb, this message translates to:
  /// **'El boutique mte3i'**
  String get shopEditTitle;

  /// No description provided for @shopMyShop.
  ///
  /// In aeb, this message translates to:
  /// **'El boutique mte3i'**
  String get shopMyShop;

  /// No description provided for @shopSetUp.
  ///
  /// In aeb, this message translates to:
  /// **'7adher el boutique mte3ek'**
  String get shopSetUp;

  /// No description provided for @shopName.
  ///
  /// In aeb, this message translates to:
  /// **'Esm el boutique'**
  String get shopName;

  /// No description provided for @shopDescription.
  ///
  /// In aeb, this message translates to:
  /// **'3la el boutique'**
  String get shopDescription;

  /// No description provided for @shopCategories.
  ///
  /// In aeb, this message translates to:
  /// **'Chnowa tbi3'**
  String get shopCategories;

  /// No description provided for @shopConditions.
  ///
  /// In aeb, this message translates to:
  /// **'Jdid oula mesta3mal'**
  String get shopConditions;

  /// No description provided for @shopPhone.
  ///
  /// In aeb, this message translates to:
  /// **'Noumrouk'**
  String get shopPhone;

  /// No description provided for @shopCity.
  ///
  /// In aeb, this message translates to:
  /// **'El blasa (mdina)'**
  String get shopCity;

  /// No description provided for @shopDefaultFee.
  ///
  /// In aeb, this message translates to:
  /// **'Soum el livraison el 3adi'**
  String get shopDefaultFee;

  /// No description provided for @shopFeesPerGovernorate.
  ///
  /// In aeb, this message translates to:
  /// **'Soum el livraison 7asb el wilaya'**
  String get shopFeesPerGovernorate;

  /// No description provided for @shopFeesPerGovernorateHelp.
  ///
  /// In aeb, this message translates to:
  /// **'Fergha = el soum el 3adi'**
  String get shopFeesPerGovernorateHelp;

  /// No description provided for @shopPickLogo.
  ///
  /// In aeb, this message translates to:
  /// **'Logo'**
  String get shopPickLogo;

  /// No description provided for @shopPickCover.
  ///
  /// In aeb, this message translates to:
  /// **'taswiret l\'ambalage'**
  String get shopPickCover;

  /// No description provided for @shopDeliveryPolicy.
  ///
  /// In aeb, this message translates to:
  /// **'El livraison'**
  String get shopDeliveryPolicy;

  /// No description provided for @shopReturnPolicy.
  ///
  /// In aeb, this message translates to:
  /// **'El retour'**
  String get shopReturnPolicy;

  /// No description provided for @shopExchangePolicy.
  ///
  /// In aeb, this message translates to:
  /// **'El tabdil'**
  String get shopExchangePolicy;

  /// No description provided for @shopLives.
  ///
  /// In aeb, this message translates to:
  /// **'El lives'**
  String get shopLives;

  /// No description provided for @shopAboutTab.
  ///
  /// In aeb, this message translates to:
  /// **'3al boutique'**
  String get shopAboutTab;

  /// No description provided for @shopEditOpen.
  ///
  /// In aeb, this message translates to:
  /// **'Baddel el boutique'**
  String get shopEditOpen;

  /// No description provided for @shopProducts.
  ///
  /// In aeb, this message translates to:
  /// **'El produits'**
  String get shopProducts;

  /// No description provided for @shopNoProducts.
  ///
  /// In aeb, this message translates to:
  /// **'Mafamma 7atta produit'**
  String get shopNoProducts;

  /// No description provided for @shopDeliveryFrom.
  ///
  /// In aeb, this message translates to:
  /// **'Livraison men {fee}'**
  String shopDeliveryFrom(String fee);

  /// No description provided for @shopOpen.
  ///
  /// In aeb, this message translates to:
  /// **'Chouf el boutique'**
  String get shopOpen;

  /// No description provided for @ruleInvalidFee.
  ///
  /// In aeb, this message translates to:
  /// **'Soum el livraison ghalet (men 0 l 100 DT)'**
  String get ruleInvalidFee;

  /// No description provided for @inventoryTitle.
  ///
  /// In aeb, this message translates to:
  /// **'El stock'**
  String get inventoryTitle;

  /// No description provided for @inventoryNewItem.
  ///
  /// In aeb, this message translates to:
  /// **'Produit jdid'**
  String get inventoryNewItem;

  /// No description provided for @inventoryEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Mafamma 7atta produit hna'**
  String get inventoryEmpty;

  /// No description provided for @inventorySearchHint.
  ///
  /// In aeb, this message translates to:
  /// **'Lawej b el esm wala el code (#012)'**
  String get inventorySearchHint;

  /// No description provided for @inventoryCounts.
  ///
  /// In aeb, this message translates to:
  /// **'{available} mawjoud · {reserved} m7joz · {sold} mabi3'**
  String inventoryCounts(int available, int reserved, int sold);

  /// No description provided for @inventorySoldOut.
  ///
  /// In aeb, this message translates to:
  /// **'Wfa'**
  String get inventorySoldOut;

  /// No description provided for @inventoryLowStock.
  ///
  /// In aeb, this message translates to:
  /// **'9rib youfa'**
  String get inventoryLowStock;

  /// No description provided for @inventoryAvailable.
  ///
  /// In aeb, this message translates to:
  /// **'Mawjoud'**
  String get inventoryAvailable;

  /// No description provided for @inventoryReserved.
  ///
  /// In aeb, this message translates to:
  /// **'M7joz'**
  String get inventoryReserved;

  /// No description provided for @inventorySold.
  ///
  /// In aeb, this message translates to:
  /// **'Mabi3'**
  String get inventorySold;

  /// No description provided for @itemDeleteTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Nfasakh {code}?'**
  String itemDeleteTitle(String code);

  /// No description provided for @itemDeleteBody.
  ///
  /// In aeb, this message translates to:
  /// **'El produit yetna77a men el stock w men el boutique. Ma tnajjemch traja3ou.'**
  String get itemDeleteBody;

  /// No description provided for @stockFilterInStock.
  ///
  /// In aeb, this message translates to:
  /// **'Mawjoud'**
  String get stockFilterInStock;

  /// No description provided for @itemStatusDraft.
  ///
  /// In aeb, this message translates to:
  /// **'Brouillon'**
  String get itemStatusDraft;

  /// No description provided for @itemStatusActive.
  ///
  /// In aeb, this message translates to:
  /// **'Ma7loul'**
  String get itemStatusActive;

  /// No description provided for @itemStatusInactive.
  ///
  /// In aeb, this message translates to:
  /// **'Msaker'**
  String get itemStatusInactive;

  /// No description provided for @itemActivate.
  ///
  /// In aeb, this message translates to:
  /// **'7ell el produit'**
  String get itemActivate;

  /// No description provided for @itemDeactivate.
  ///
  /// In aeb, this message translates to:
  /// **'Saker el produit'**
  String get itemDeactivate;

  /// No description provided for @itemDuplicate.
  ///
  /// In aeb, this message translates to:
  /// **'A3mel nos5a'**
  String get itemDuplicate;

  /// No description provided for @itemEdit.
  ///
  /// In aeb, this message translates to:
  /// **'Badel'**
  String get itemEdit;

  /// No description provided for @itemTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Esm el produit'**
  String get itemTitle;

  /// No description provided for @itemPrice.
  ///
  /// In aeb, this message translates to:
  /// **'El soum'**
  String get itemPrice;

  /// No description provided for @itemStartPrice.
  ///
  /// In aeb, this message translates to:
  /// **'Soum el loul'**
  String get itemStartPrice;

  /// No description provided for @itemQuantity.
  ///
  /// In aeb, this message translates to:
  /// **'9addech fama'**
  String get itemQuantity;

  /// No description provided for @itemCategory.
  ///
  /// In aeb, this message translates to:
  /// **'El categorie'**
  String get itemCategory;

  /// No description provided for @categoryPickerTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Khtar el categorie'**
  String get categoryPickerTitle;

  /// No description provided for @categoryPickerSearch.
  ///
  /// In aeb, this message translates to:
  /// **'Lawej 3la categorie...'**
  String get categoryPickerSearch;

  /// No description provided for @categoryPickerEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Mal9ina 7atta categorie'**
  String get categoryPickerEmpty;

  /// No description provided for @categoryWholeGroup.
  ///
  /// In aeb, this message translates to:
  /// **'Kol {group}'**
  String categoryWholeGroup(String group);

  /// No description provided for @tagsTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Khtar les tags'**
  String get tagsTitle;

  /// No description provided for @tagsCount.
  ///
  /// In aeb, this message translates to:
  /// **'{count}/10'**
  String tagsCount(int count);

  /// No description provided for @tagGroupForWhom.
  ///
  /// In aeb, this message translates to:
  /// **'L chkoun'**
  String get tagGroupForWhom;

  /// No description provided for @tagGroupMaterial.
  ///
  /// In aeb, this message translates to:
  /// **'El matiere'**
  String get tagGroupMaterial;

  /// No description provided for @tagGroupStyle.
  ///
  /// In aeb, this message translates to:
  /// **'El style'**
  String get tagGroupStyle;

  /// No description provided for @tagGroupOccasion.
  ///
  /// In aeb, this message translates to:
  /// **'El mounesba'**
  String get tagGroupOccasion;

  /// No description provided for @tagGroupSeason.
  ///
  /// In aeb, this message translates to:
  /// **'El mousem'**
  String get tagGroupSeason;

  /// No description provided for @tagGroupExtras.
  ///
  /// In aeb, this message translates to:
  /// **'Zeda'**
  String get tagGroupExtras;

  /// No description provided for @tagName.
  ///
  /// In aeb, this message translates to:
  /// **'{tag, select, nsa{Nsa} rjel{Rjel} sghar{Sghar} bebe{Bebe} unisex{Unisex} coton{Coton} souf{Souf} jeld{Jeld} hrir{7rir} lin{Lin} denim{Jean} velours{Velours} khchab{Khchab} metal{7did} casual{Casual} chic{Chic} classique{Classique} sportif{Sportif} vintage{Vintage} moderne{Moderne} traditionnel{Ta9lidi} oversize{Oversize} ers{3ers} aid{3id} khedma{Khedma} sahra{Sahra} rentree{Rentrée} cadeau{Hdiya} sif{Sif} chta{Chta} rabi{Rbi3} khrif{Khrif} fripe{Fripe} promo{Promo} marque{Marque} faitmain{Khedmet yed} original{Original} tounsi{Tounsi} limite{Kemmia 9lila} other{}}'**
  String tagName(String tag);

  /// No description provided for @itemSize.
  ///
  /// In aeb, this message translates to:
  /// **'El 9yes'**
  String get itemSize;

  /// No description provided for @itemColor.
  ///
  /// In aeb, this message translates to:
  /// **'El lon'**
  String get itemColor;

  /// No description provided for @itemDescription.
  ///
  /// In aeb, this message translates to:
  /// **'a3tini rayek'**
  String get itemDescription;

  /// No description provided for @itemLiveOnly.
  ///
  /// In aeb, this message translates to:
  /// **'Ken fel live'**
  String get itemLiveOnly;

  /// No description provided for @itemLiveOnlyHelp.
  ///
  /// In aeb, this message translates to:
  /// **'Ma yetba3ch men el boutique, ken fel live'**
  String get itemLiveOnlyHelp;

  /// No description provided for @itemLiveOnlyBadge.
  ///
  /// In aeb, this message translates to:
  /// **'Ken fel live'**
  String get itemLiveOnlyBadge;

  /// No description provided for @itemSaveDraft.
  ///
  /// In aeb, this message translates to:
  /// **'Sajjel brouillon'**
  String get itemSaveDraft;

  /// No description provided for @itemSaved.
  ///
  /// In aeb, this message translates to:
  /// **'Tsajjel {code}'**
  String itemSaved(String code);

  /// No description provided for @conditionNew.
  ///
  /// In aeb, this message translates to:
  /// **'Jdid'**
  String get conditionNew;

  /// No description provided for @conditionSecondHand.
  ///
  /// In aeb, this message translates to:
  /// **'Mesta3mal'**
  String get conditionSecondHand;

  /// No description provided for @pinMissingActive.
  ///
  /// In aeb, this message translates to:
  /// **'produit mouch ma7loul'**
  String get pinMissingActive;

  /// No description provided for @ruleItemHasSales.
  ///
  /// In aeb, this message translates to:
  /// **'Ma tnajjemch tfasakh produit chrah 7ad, sakkru 5ir'**
  String get ruleItemHasSales;

  /// No description provided for @ruleInvalidItem.
  ///
  /// In aeb, this message translates to:
  /// **'Kammel el produit: esm, categorie, soum akther men 0 w 9addech mawjoud'**
  String get ruleInvalidItem;

  /// No description provided for @studioInventory.
  ///
  /// In aeb, this message translates to:
  /// **'El stock mte3i'**
  String get studioInventory;

  /// No description provided for @liveEdit.
  ///
  /// In aeb, this message translates to:
  /// **'Badel el live'**
  String get liveEdit;

  /// No description provided for @liveDescription.
  ///
  /// In aeb, this message translates to:
  /// **'3la el live'**
  String get liveDescription;

  /// No description provided for @liveCover.
  ///
  /// In aeb, this message translates to:
  /// **'Taswira wala video lel live'**
  String get liveCover;

  /// No description provided for @liveNow.
  ///
  /// In aeb, this message translates to:
  /// **'Taw'**
  String get liveNow;

  /// No description provided for @liveLater.
  ///
  /// In aeb, this message translates to:
  /// **'Ba3d (7added wa9t)'**
  String get liveLater;

  /// No description provided for @liveReschedule.
  ///
  /// In aeb, this message translates to:
  /// **'Badel el wa9t'**
  String get liveReschedule;

  /// No description provided for @liveSchedule.
  ///
  /// In aeb, this message translates to:
  /// **'Na7ji el live'**
  String get liveSchedule;

  /// No description provided for @liveProducts.
  ///
  /// In aeb, this message translates to:
  /// **'El produits ({count})'**
  String liveProducts(int count);

  /// No description provided for @liveChooseProducts.
  ///
  /// In aeb, this message translates to:
  /// **'A5tar'**
  String get liveChooseProducts;

  /// No description provided for @liveMoveUp.
  ///
  /// In aeb, this message translates to:
  /// **'Tla3 l fou9'**
  String get liveMoveUp;

  /// No description provided for @liveProductsDone.
  ///
  /// In aeb, this message translates to:
  /// **'Sajjel ({count})'**
  String liveProductsDone(int count);

  /// No description provided for @liveCancel.
  ///
  /// In aeb, this message translates to:
  /// **'Batel el live'**
  String get liveCancel;

  /// No description provided for @liveCancelled.
  ///
  /// In aeb, this message translates to:
  /// **'live tlgha'**
  String get liveCancelled;

  /// No description provided for @liveCancelConfirm.
  ///
  /// In aeb, this message translates to:
  /// **'Tbatel el live hedha?'**
  String get liveCancelConfirm;

  /// No description provided for @prepareNoProducts.
  ///
  /// In aeb, this message translates to:
  /// **'Ma 5tartech produits lel live. Tnajjem twarinni ay produit ma7loul.'**
  String get prepareNoProducts;

  /// No description provided for @ruleInvalidLive.
  ///
  /// In aeb, this message translates to:
  /// **'Kammel el live: 3onwen w categorie, w ma t5tarech brouillon'**
  String get ruleInvalidLive;

  /// No description provided for @ruleScheduleInPast.
  ///
  /// In aeb, this message translates to:
  /// **'El wa9t fet, a5tar wa9t jey'**
  String get ruleScheduleInPast;

  /// No description provided for @ruleLiveNotEditable.
  ///
  /// In aeb, this message translates to:
  /// **'El live bda wala wfa, ma tnajjemch tbadlou'**
  String get ruleLiveNotEditable;

  /// No description provided for @endLiveConfirm.
  ///
  /// In aeb, this message translates to:
  /// **'Twa99ef el live tawa?'**
  String get endLiveConfirm;

  /// No description provided for @endLiveConfirmBody.
  ///
  /// In aeb, this message translates to:
  /// **'El viewers ykhorjou w ma tnajjemch tkammel nafs el live.'**
  String get endLiveConfirmBody;

  /// No description provided for @endLiveYes.
  ///
  /// In aeb, this message translates to:
  /// **'Ey, wa99ef'**
  String get endLiveYes;

  /// No description provided for @micOff.
  ///
  /// In aeb, this message translates to:
  /// **'Sakker el micro'**
  String get micOff;

  /// No description provided for @micOn.
  ///
  /// In aeb, this message translates to:
  /// **'Khadem el micro'**
  String get micOn;

  /// No description provided for @cameraOff.
  ///
  /// In aeb, this message translates to:
  /// **'Tafi el camera'**
  String get cameraOff;

  /// No description provided for @cameraOn.
  ///
  /// In aeb, this message translates to:
  /// **'khadem el camera'**
  String get cameraOn;

  /// No description provided for @switchCamera.
  ///
  /// In aeb, this message translates to:
  /// **'Baddel el camera'**
  String get switchCamera;

  /// No description provided for @cameraOffNotice.
  ///
  /// In aeb, this message translates to:
  /// **'El camera tafya'**
  String get cameraOffNotice;

  /// No description provided for @faceMaskOn.
  ///
  /// In aeb, this message translates to:
  /// **'Khabbi wejhi'**
  String get faceMaskOn;

  /// No description provided for @faceMaskOff.
  ///
  /// In aeb, this message translates to:
  /// **'Warri wejhi'**
  String get faceMaskOff;

  /// No description provided for @faceMaskActive.
  ///
  /// In aeb, this message translates to:
  /// **'Wejhek m5obbi'**
  String get faceMaskActive;

  /// No description provided for @faceMaskOffConfirm.
  ///
  /// In aeb, this message translates to:
  /// **'El nes el kol bech ychoufou wejhek. Met2aked?'**
  String get faceMaskOffConfirm;

  /// No description provided for @faceMaskNoFace.
  ///
  /// In aeb, this message translates to:
  /// **'Ma nchoufech wejhek, ynajjem yodhher'**
  String get faceMaskNoFace;

  /// No description provided for @faceMaskFailed.
  ///
  /// In aeb, this message translates to:
  /// **'El masque wa9ef, w9efna el taswira bech wejhek ma yodhherch'**
  String get faceMaskFailed;

  /// No description provided for @linkExcellent.
  ///
  /// In aeb, this message translates to:
  /// **'Connexion behya barcha'**
  String get linkExcellent;

  /// No description provided for @linkGood.
  ///
  /// In aeb, this message translates to:
  /// **'Connexion behya'**
  String get linkGood;

  /// No description provided for @linkPoor.
  ///
  /// In aeb, this message translates to:
  /// **'Connexion dh3ifa'**
  String get linkPoor;

  /// No description provided for @linkLost.
  ///
  /// In aeb, this message translates to:
  /// **'Connexion ma9sousa'**
  String get linkLost;

  /// No description provided for @linkUnknown.
  ///
  /// In aeb, this message translates to:
  /// **'Connexion: 9a3ed nchoufou'**
  String get linkUnknown;

  /// No description provided for @elapsedLabel.
  ///
  /// In aeb, this message translates to:
  /// **'Wa9t el live {time}'**
  String elapsedLabel(String time);

  /// No description provided for @liveShop.
  ///
  /// In aeb, this message translates to:
  /// **'El boutique'**
  String get liveShop;

  /// No description provided for @liveShopBuyNow.
  ///
  /// In aeb, this message translates to:
  /// **'Echri taw'**
  String get liveShopBuyNow;

  /// No description provided for @liveShopAuction.
  ///
  /// In aeb, this message translates to:
  /// **'el mazadet'**
  String get liveShopAuction;

  /// No description provided for @liveShopSold.
  ///
  /// In aeb, this message translates to:
  /// **'tba3o'**
  String get liveShopSold;

  /// No description provided for @liveShopEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Ma famma 7atta produit houni'**
  String get liveShopEmpty;

  /// No description provided for @liveShopAvailable.
  ///
  /// In aeb, this message translates to:
  /// **'{count} mawjoudin'**
  String liveShopAvailable(int count);

  /// No description provided for @liveShopAuctionSoon.
  ///
  /// In aeb, this message translates to:
  /// **'El mazed yebda ki baya3 ywarri el produit'**
  String get liveShopAuctionSoon;

  /// No description provided for @liveShopImport.
  ///
  /// In aeb, this message translates to:
  /// **'Zid men el stock'**
  String get liveShopImport;

  /// No description provided for @liveShopNewProduct.
  ///
  /// In aeb, this message translates to:
  /// **'Produit jdid'**
  String get liveShopNewProduct;

  /// No description provided for @liveShopAdded.
  ///
  /// In aeb, this message translates to:
  /// **'Tzed lel live'**
  String get liveShopAdded;

  /// No description provided for @unpinButton.
  ///
  /// In aeb, this message translates to:
  /// **'Na77i'**
  String get unpinButton;

  /// No description provided for @nextProduct.
  ///
  /// In aeb, this message translates to:
  /// **'produit Elli ba3dou'**
  String get nextProduct;

  /// No description provided for @noNextProduct.
  ///
  /// In aeb, this message translates to:
  /// **'Ma famma 7atta produit akher yetwarra'**
  String get noNextProduct;

  /// No description provided for @editProduct.
  ///
  /// In aeb, this message translates to:
  /// **'Baddel'**
  String get editProduct;

  /// No description provided for @ruleInvalidAuction.
  ///
  /// In aeb, this message translates to:
  /// **'lezem ykoun soum loul w zyade w el w9t kol shah'**
  String get ruleInvalidAuction;

  /// No description provided for @ruleAuctionRunning.
  ///
  /// In aeb, this message translates to:
  /// **'Famma mazed deja fel live hedha'**
  String get ruleAuctionRunning;

  /// No description provided for @ruleAuctionOver.
  ///
  /// In aeb, this message translates to:
  /// **'El mazad wfe'**
  String get ruleAuctionOver;

  /// No description provided for @ruleAuctionNotOver.
  ///
  /// In aeb, this message translates to:
  /// **'El mazad mazele ma wfech'**
  String get ruleAuctionNotOver;

  /// No description provided for @ruleBidTooLow.
  ///
  /// In aeb, this message translates to:
  /// **'El soum tayah barcha'**
  String get ruleBidTooLow;

  /// No description provided for @ruleAlreadyHighest.
  ///
  /// In aeb, this message translates to:
  /// **'soumk déjà a3la soum'**
  String get ruleAlreadyHighest;

  /// No description provided for @auctionStart.
  ///
  /// In aeb, this message translates to:
  /// **'Ebda lmazad'**
  String get auctionStart;

  /// No description provided for @auctionStartPrice.
  ///
  /// In aeb, this message translates to:
  /// **'Soum el bidaya (DT)'**
  String get auctionStartPrice;

  /// No description provided for @auctionIncrement.
  ///
  /// In aeb, this message translates to:
  /// **'A9al zyeda (DT)'**
  String get auctionIncrement;

  /// No description provided for @auctionDuration.
  ///
  /// In aeb, this message translates to:
  /// **'El wa9t'**
  String get auctionDuration;

  /// No description provided for @auctionSeconds.
  ///
  /// In aeb, this message translates to:
  /// **'{count} s'**
  String auctionSeconds(int count);

  /// No description provided for @auctionStandard.
  ///
  /// In aeb, this message translates to:
  /// **'3adi'**
  String get auctionStandard;

  /// No description provided for @auctionSuddenDeath.
  ///
  /// In aeb, this message translates to:
  /// **'wa9t fixe'**
  String get auctionSuddenDeath;

  /// No description provided for @auctionModeHelp.
  ///
  /// In aeb, this message translates to:
  /// **'3adi: mise fel 10 sec lekhrin tzid 10 sec. Wa9t fixe: ma tzidch.'**
  String get auctionModeHelp;

  /// No description provided for @auctionCurrentBid.
  ///
  /// In aeb, this message translates to:
  /// **'A3la mise: {price}'**
  String auctionCurrentBid(String price);

  /// No description provided for @auctionNoBid.
  ///
  /// In aeb, this message translates to:
  /// **'Mazel thamach hata mise, el bidaya b {price}'**
  String auctionNoBid(String price);

  /// No description provided for @auctionBidders.
  ///
  /// In aeb, this message translates to:
  /// **'{count} ymisiw'**
  String auctionBidders(int count);

  /// No description provided for @auctionLeader.
  ///
  /// In aeb, this message translates to:
  /// **'El a3la: {name}'**
  String auctionLeader(String name);

  /// No description provided for @auctionYouLead.
  ///
  /// In aeb, this message translates to:
  /// **'Enti akther wahed!'**
  String get auctionYouLead;

  /// No description provided for @auctionBidButton.
  ///
  /// In aeb, this message translates to:
  /// **'Mise {price}'**
  String auctionBidButton(String price);

  /// No description provided for @auctionCustomBid.
  ///
  /// In aeb, this message translates to:
  /// **'Mise e5er (DT)'**
  String get auctionCustomBid;

  /// No description provided for @auctionSend.
  ///
  /// In aeb, this message translates to:
  /// **'Ab3ath'**
  String get auctionSend;

  /// No description provided for @auctionBidPlaced.
  ///
  /// In aeb, this message translates to:
  /// **'Mise mte3ek t9ayyed'**
  String get auctionBidPlaced;

  /// No description provided for @auctionWon.
  ///
  /// In aeb, this message translates to:
  /// **'{name} rba7 b {price}'**
  String auctionWon(String name, String price);

  /// No description provided for @auctionYouWon.
  ///
  /// In aeb, this message translates to:
  /// **'Mabrouk! Rba7t b {price}, el produit mahjouzlek'**
  String auctionYouWon(String price);

  /// No description provided for @auctionUnsold.
  ///
  /// In aeb, this message translates to:
  /// **'Ma tba3ech, rja3 lel stock'**
  String get auctionUnsold;

  /// No description provided for @auctionRestart.
  ///
  /// In aeb, this message translates to:
  /// **'3awed el mozayda'**
  String get auctionRestart;

  /// No description provided for @auctionExtended.
  ///
  /// In aeb, this message translates to:
  /// **'zedna fel wa9t !'**
  String get auctionExtended;

  /// No description provided for @auctionStartButton.
  ///
  /// In aeb, this message translates to:
  /// **'mazad'**
  String get auctionStartButton;

  /// No description provided for @ruleInvalidComment.
  ///
  /// In aeb, this message translates to:
  /// **'El commentaire lazem ykoun men 1 l 200 7arf'**
  String get ruleInvalidComment;

  /// No description provided for @ruleNotPinnableMessage.
  ///
  /// In aeb, this message translates to:
  /// **'Tnajjem tthabbet ken commentaire'**
  String get ruleNotPinnableMessage;

  /// No description provided for @chatHint.
  ///
  /// In aeb, this message translates to:
  /// **'Ekteb commentaire…'**
  String get chatHint;

  /// No description provided for @chatSend.
  ///
  /// In aeb, this message translates to:
  /// **'Ab3eth'**
  String get chatSend;

  /// No description provided for @chatEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Mafamma 7atta commentaire, ebda enti'**
  String get chatEmpty;

  /// No description provided for @chatSellerBadge.
  ///
  /// In aeb, this message translates to:
  /// **'Bayya3'**
  String get chatSellerBadge;

  /// No description provided for @chatEventPurchase.
  ///
  /// In aeb, this message translates to:
  /// **'🛒 {name} · Echri taw {code}'**
  String chatEventPurchase(String name, String code);

  /// No description provided for @chatEventBid.
  ///
  /// In aeb, this message translates to:
  /// **'🔨 {name} · mise {price}'**
  String chatEventBid(String name, String price);

  /// No description provided for @chatEventWon.
  ///
  /// In aeb, this message translates to:
  /// **'🏆 {code} mcha l {name} b {price}'**
  String chatEventWon(String name, String code, String price);

  /// No description provided for @chatPinned.
  ///
  /// In aeb, this message translates to:
  /// **'commentaire fixe'**
  String get chatPinned;

  /// No description provided for @pinMessage.
  ///
  /// In aeb, this message translates to:
  /// **'rod el commentaire fixe'**
  String get pinMessage;

  /// No description provided for @unpinMessage.
  ///
  /// In aeb, this message translates to:
  /// **'na7i el commentaire'**
  String get unpinMessage;

  /// No description provided for @reactionTotal.
  ///
  /// In aeb, this message translates to:
  /// **'{count} réaction'**
  String reactionTotal(int count);

  /// No description provided for @moreReactions.
  ///
  /// In aeb, this message translates to:
  /// **'Réactions o5rin'**
  String get moreReactions;

  /// No description provided for @react.
  ///
  /// In aeb, this message translates to:
  /// **'Réagi'**
  String get react;

  /// No description provided for @tabChat.
  ///
  /// In aeb, this message translates to:
  /// **'Chat'**
  String get tabChat;

  /// No description provided for @orderRunning.
  ///
  /// In aeb, this message translates to:
  /// **'{count, plural, =1{1 produit} other{{count} produits}} · {total}'**
  String orderRunning(int count, String total);

  /// No description provided for @orderTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Commande {number}'**
  String orderTitle(String number);

  /// No description provided for @orderOneParcel.
  ///
  /// In aeb, this message translates to:
  /// **'Kol chay fi colis wa7ed'**
  String get orderOneParcel;

  /// No description provided for @orderLineBuyNow.
  ///
  /// In aeb, this message translates to:
  /// **'Echri taw'**
  String get orderLineBuyNow;

  /// No description provided for @orderLineAuction.
  ///
  /// In aeb, this message translates to:
  /// **'rbe7tou fel mazad'**
  String get orderLineAuction;

  /// No description provided for @orderSubtotal.
  ///
  /// In aeb, this message translates to:
  /// **'Sous-total'**
  String get orderSubtotal;

  /// No description provided for @ordersTitle.
  ///
  /// In aeb, this message translates to:
  /// **'El commandes'**
  String get ordersTitle;

  /// No description provided for @ordersByLive.
  ///
  /// In aeb, this message translates to:
  /// **'7asb el live'**
  String get ordersByLive;

  /// No description provided for @ordersByBuyer.
  ///
  /// In aeb, this message translates to:
  /// **'7asb el client'**
  String get ordersByBuyer;

  /// No description provided for @ordersEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Mazelt ma famma 7atta commande'**
  String get ordersEmpty;

  /// No description provided for @ordersGroupTotal.
  ///
  /// In aeb, this message translates to:
  /// **'{count, plural, =1{1 commande} other{{count} commandes}} · {total}'**
  String ordersGroupTotal(int count, String total);

  /// No description provided for @studioOrders.
  ///
  /// In aeb, this message translates to:
  /// **'El commandes'**
  String get studioOrders;

  /// No description provided for @ruleOrderNotOpen.
  ///
  /// In aeb, this message translates to:
  /// **'El commande hedhi tba3thet walla tsakret'**
  String get ruleOrderNotOpen;

  /// No description provided for @ruleEmptyOrder.
  ///
  /// In aeb, this message translates to:
  /// **'Ma fama 7atta produit fel commande'**
  String get ruleEmptyOrder;

  /// No description provided for @checkoutTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Ta2kid el commande'**
  String get checkoutTitle;

  /// No description provided for @checkoutAddress.
  ///
  /// In aeb, this message translates to:
  /// **'Win tousllek?'**
  String get checkoutAddress;

  /// No description provided for @checkoutAddAddress.
  ///
  /// In aeb, this message translates to:
  /// **'Zid adresse'**
  String get checkoutAddAddress;

  /// No description provided for @checkoutDeliveryOption.
  ///
  /// In aeb, this message translates to:
  /// **'Livraison m3a el boutique'**
  String get checkoutDeliveryOption;

  /// No description provided for @checkoutCashTotal.
  ///
  /// In aeb, this message translates to:
  /// **'Tkhallas cash ki tousllek'**
  String get checkoutCashTotal;

  /// No description provided for @checkoutCashNote.
  ///
  /// In aeb, this message translates to:
  /// **'Ma fama la carte la paiement en ligne: tkhallas el livreur cash ki tousllek el colis.'**
  String get checkoutCashNote;

  /// No description provided for @checkoutConfirm.
  ///
  /// In aeb, this message translates to:
  /// **'Akked el commande'**
  String get checkoutConfirm;

  /// No description provided for @checkoutSent.
  ///
  /// In aeb, this message translates to:
  /// **'El commande tba3thet lel boutique, testanna ta2kidha'**
  String get checkoutSent;

  /// No description provided for @orderGoCheckout.
  ///
  /// In aeb, this message translates to:
  /// **'Akked el commande'**
  String get orderGoCheckout;

  /// No description provided for @orderStatusOpen.
  ///
  /// In aeb, this message translates to:
  /// **'Mazelt ma akkedtech'**
  String get orderStatusOpen;

  /// No description provided for @orderStatusAwaitingSeller.
  ///
  /// In aeb, this message translates to:
  /// **'Testanna ta2kid el boutique'**
  String get orderStatusAwaitingSeller;

  /// No description provided for @orderStatusConfirmed.
  ///
  /// In aeb, this message translates to:
  /// **'commande mrgla confirmé'**
  String get orderStatusConfirmed;

  /// No description provided for @orderStatusExpired.
  ///
  /// In aeb, this message translates to:
  /// **'wfe lwa9t'**
  String get orderStatusExpired;

  /// No description provided for @orderStatusCancelled.
  ///
  /// In aeb, this message translates to:
  /// **'Tna77at'**
  String get orderStatusCancelled;

  /// No description provided for @orderDelivery.
  ///
  /// In aeb, this message translates to:
  /// **'Livraison'**
  String get orderDelivery;

  /// No description provided for @orderCashTotal.
  ///
  /// In aeb, this message translates to:
  /// **'paiment ki youselk lcolis'**
  String get orderCashTotal;

  /// No description provided for @ruleWrongOrderStatus.
  ///
  /// In aeb, this message translates to:
  /// **'Ma tnajjemch ta3mel hedha fi 7alet el commande tawa'**
  String get ruleWrongOrderStatus;

  /// No description provided for @ruleInvalidReason.
  ///
  /// In aeb, this message translates to:
  /// **'Ekteb el sbab (3 7rouf 3al a9al)'**
  String get ruleInvalidReason;

  /// No description provided for @myOrdersTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Commandeti'**
  String get myOrdersTitle;

  /// No description provided for @myOrdersActive.
  ///
  /// In aeb, this message translates to:
  /// **'Jeyin'**
  String get myOrdersActive;

  /// No description provided for @myOrdersPast.
  ///
  /// In aeb, this message translates to:
  /// **'9dom'**
  String get myOrdersPast;

  /// No description provided for @myOrdersEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Ma 3andek 7atta commande houni'**
  String get myOrdersEmpty;

  /// No description provided for @orderConfirmBy.
  ///
  /// In aeb, this message translates to:
  /// **'Akked 9bal {time}, wela el produits yemchiw l ghirek'**
  String orderConfirmBy(String time);

  /// No description provided for @orderSeller.
  ///
  /// In aeb, this message translates to:
  /// **'Boutique: {name}'**
  String orderSeller(String name);

  /// No description provided for @orderBuyer.
  ///
  /// In aeb, this message translates to:
  /// **'Client: {name}'**
  String orderBuyer(String name);

  /// No description provided for @orderFromLive.
  ///
  /// In aeb, this message translates to:
  /// **'Live: {title}'**
  String orderFromLive(String title);

  /// No description provided for @orderCancelReason.
  ///
  /// In aeb, this message translates to:
  /// **'Sbab el annulation: {reason}'**
  String orderCancelReason(String reason);

  /// No description provided for @sellerConfirmOrder.
  ///
  /// In aeb, this message translates to:
  /// **'Akked el commande'**
  String get sellerConfirmOrder;

  /// No description provided for @sellerCancelOrder.
  ///
  /// In aeb, this message translates to:
  /// **'Annuler'**
  String get sellerCancelOrder;

  /// No description provided for @sellerCancelTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Annuler el commande?'**
  String get sellerCancelTitle;

  /// No description provided for @sellerCancelHint.
  ///
  /// In aeb, this message translates to:
  /// **'Sbab el annulation'**
  String get sellerCancelHint;

  /// No description provided for @sellerCancelNote.
  ///
  /// In aeb, this message translates to:
  /// **'El produits yemchiw lel client elli ba3dou fel saf, wela yarj3ou lel stock.'**
  String get sellerCancelNote;

  /// No description provided for @sellerCancelSubmit.
  ///
  /// In aeb, this message translates to:
  /// **'Annuler el commande'**
  String get sellerCancelSubmit;

  /// No description provided for @orderConfirmedDone.
  ///
  /// In aeb, this message translates to:
  /// **'El commande t2akdet'**
  String get orderConfirmedDone;

  /// No description provided for @orderCancelledDone.
  ///
  /// In aeb, this message translates to:
  /// **'El commande tna77at'**
  String get orderCancelledDone;

  /// No description provided for @orderCallBuyer.
  ///
  /// In aeb, this message translates to:
  /// **'Kallem el client: {phone}'**
  String orderCallBuyer(String phone);

  /// No description provided for @profileMyOrders.
  ///
  /// In aeb, this message translates to:
  /// **'Commandeti'**
  String get profileMyOrders;

  /// No description provided for @navHome.
  ///
  /// In aeb, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @navDiscover.
  ///
  /// In aeb, this message translates to:
  /// **'Lawwej'**
  String get navDiscover;

  /// No description provided for @navOrders.
  ///
  /// In aeb, this message translates to:
  /// **'Commandes'**
  String get navOrders;

  /// No description provided for @navHub.
  ///
  /// In aeb, this message translates to:
  /// **'Hub'**
  String get navHub;

  /// No description provided for @navStock.
  ///
  /// In aeb, this message translates to:
  /// **'Stock'**
  String get navStock;

  /// No description provided for @navGoLive.
  ///
  /// In aeb, this message translates to:
  /// **'Go Live'**
  String get navGoLive;

  /// No description provided for @homeLiveNow.
  ///
  /// In aeb, this message translates to:
  /// **'Live taw'**
  String get homeLiveNow;

  /// No description provided for @homeUpcoming.
  ///
  /// In aeb, this message translates to:
  /// **'Jeyin'**
  String get homeUpcoming;

  /// Live tab: button and sheet with the upcoming lives and the seller lists
  ///
  /// In aeb, this message translates to:
  /// **'Jeyin w el bayya3a'**
  String get feedMore;

  /// Live tab: last page after the last live of the swipe feed
  ///
  /// In aeb, this message translates to:
  /// **'Ma 3adech lives okhrin taw'**
  String get feedEnd;

  /// No description provided for @followingEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Mazelt ma tab3t 7atta boutique. Lawwej 3la boutiquet t7ebha.'**
  String get followingEmpty;

  /// No description provided for @switchToBuying.
  ///
  /// In aeb, this message translates to:
  /// **'Echri'**
  String get switchToBuying;

  /// No description provided for @switchToSelling.
  ///
  /// In aeb, this message translates to:
  /// **'Arja3 lel Seller Hub'**
  String get switchToSelling;

  /// No description provided for @orderStatusPreparing.
  ///
  /// In aeb, this message translates to:
  /// **'9a3da ta7dher'**
  String get orderStatusPreparing;

  /// No description provided for @orderStatusReady.
  ///
  /// In aeb, this message translates to:
  /// **'7adhra lel livreur'**
  String get orderStatusReady;

  /// No description provided for @orderStatusShipped.
  ///
  /// In aeb, this message translates to:
  /// **'Kharjet'**
  String get orderStatusShipped;

  /// No description provided for @orderStatusOutForDelivery.
  ///
  /// In aeb, this message translates to:
  /// **'M3a el livreur'**
  String get orderStatusOutForDelivery;

  /// No description provided for @orderStatusDelivered.
  ///
  /// In aeb, this message translates to:
  /// **'Woslet'**
  String get orderStatusDelivered;

  /// No description provided for @orderStatusCompleted.
  ///
  /// In aeb, this message translates to:
  /// **'Kemla'**
  String get orderStatusCompleted;

  /// No description provided for @orderStatusDeliveryFailed.
  ///
  /// In aeb, this message translates to:
  /// **'El livraison ma t3addetch'**
  String get orderStatusDeliveryFailed;

  /// No description provided for @orderStatusRefused.
  ///
  /// In aeb, this message translates to:
  /// **'El client rfadh el colis'**
  String get orderStatusRefused;

  /// No description provided for @orderStatusReturning.
  ///
  /// In aeb, this message translates to:
  /// **'Raj3a lel boutique'**
  String get orderStatusReturning;

  /// No description provided for @orderStatusReturned.
  ///
  /// In aeb, this message translates to:
  /// **'Raj3et lel boutique'**
  String get orderStatusReturned;

  /// No description provided for @stepPreparing.
  ///
  /// In aeb, this message translates to:
  /// **'Bdat ta7dher'**
  String get stepPreparing;

  /// No description provided for @stepReady.
  ///
  /// In aeb, this message translates to:
  /// **'7adhra lel livreur'**
  String get stepReady;

  /// No description provided for @stepShipped.
  ///
  /// In aeb, this message translates to:
  /// **'Kharjet m3a el livreur'**
  String get stepShipped;

  /// No description provided for @stepOutForDelivery.
  ///
  /// In aeb, this message translates to:
  /// **'Fi tri9ha lel client'**
  String get stepOutForDelivery;

  /// No description provided for @stepDelivered.
  ///
  /// In aeb, this message translates to:
  /// **'Woslet w tkhalset'**
  String get stepDelivered;

  /// No description provided for @stepDeliveryFailed.
  ///
  /// In aeb, this message translates to:
  /// **'Ma t3addetch'**
  String get stepDeliveryFailed;

  /// No description provided for @stepRefused.
  ///
  /// In aeb, this message translates to:
  /// **'El client rfadh'**
  String get stepRefused;

  /// No description provided for @stepReturning.
  ///
  /// In aeb, this message translates to:
  /// **'Raj3a lel boutique'**
  String get stepReturning;

  /// No description provided for @stepReturned.
  ///
  /// In aeb, this message translates to:
  /// **'Woslet lel boutique'**
  String get stepReturned;

  /// No description provided for @stepNoteTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Chnowa sar?'**
  String get stepNoteTitle;

  /// No description provided for @stepNoteHint.
  ///
  /// In aeb, this message translates to:
  /// **'El sbab (mathalan: ma jawebch)'**
  String get stepNoteHint;

  /// No description provided for @stepSubmit.
  ///
  /// In aeb, this message translates to:
  /// **'Sajjel'**
  String get stepSubmit;

  /// No description provided for @stepDone.
  ///
  /// In aeb, this message translates to:
  /// **'Tsajjel'**
  String get stepDone;

  /// No description provided for @deliverTitle.
  ///
  /// In aeb, this message translates to:
  /// **'El cash elli tkhalles'**
  String get deliverTitle;

  /// No description provided for @deliverAmount.
  ///
  /// In aeb, this message translates to:
  /// **'9addeh tkhalles (DT)'**
  String get deliverAmount;

  /// No description provided for @collectedBySeller.
  ///
  /// In aeb, this message translates to:
  /// **'Ena 9badht el flous'**
  String get collectedBySeller;

  /// No description provided for @collectedByCourier.
  ///
  /// In aeb, this message translates to:
  /// **'El livreur 9badhom'**
  String get collectedByCourier;

  /// No description provided for @returnTitle.
  ///
  /// In aeb, this message translates to:
  /// **'El colis rja3 lel boutique'**
  String get returnTitle;

  /// No description provided for @returnRestock.
  ///
  /// In aeb, this message translates to:
  /// **'Rajja3 el produits lel stock'**
  String get returnRestock;

  /// No description provided for @cashExpected.
  ///
  /// In aeb, this message translates to:
  /// **'Cash yetkhallas: {amount}'**
  String cashExpected(String amount);

  /// No description provided for @cashCollectedBySeller.
  ///
  /// In aeb, this message translates to:
  /// **'Cash: {amount}, 9badhtou enti'**
  String cashCollectedBySeller(String amount);

  /// No description provided for @cashCollectedByCourier.
  ///
  /// In aeb, this message translates to:
  /// **'Cash: {amount}, 9abdhou el livreur'**
  String cashCollectedByCourier(String amount);

  /// No description provided for @cashNotCollected.
  ///
  /// In aeb, this message translates to:
  /// **'Ma tkhalles chay'**
  String get cashNotCollected;

  /// No description provided for @settlementAwaiting.
  ///
  /// In aeb, this message translates to:
  /// **'Testanna el flous mel livreur'**
  String get settlementAwaiting;

  /// No description provided for @settlementSettled.
  ///
  /// In aeb, this message translates to:
  /// **'El flous wosloulek'**
  String get settlementSettled;

  /// No description provided for @settleOrder.
  ///
  /// In aeb, this message translates to:
  /// **'Wosslouni el flous'**
  String get settleOrder;

  /// No description provided for @settleDone.
  ///
  /// In aeb, this message translates to:
  /// **'Tsajjel: el flous wosloulek'**
  String get settleDone;

  /// No description provided for @confirmReceipt.
  ///
  /// In aeb, this message translates to:
  /// **'Wsolni el colis'**
  String get confirmReceipt;

  /// No description provided for @receiptDone.
  ///
  /// In aeb, this message translates to:
  /// **'Ya3tik essa7a! El commande kmlet'**
  String get receiptDone;

  /// No description provided for @orderHistory.
  ///
  /// In aeb, this message translates to:
  /// **'El 7araka mta3 el commande'**
  String get orderHistory;

  /// No description provided for @orderStatusNote.
  ///
  /// In aeb, this message translates to:
  /// **'Mola7dha: {note}'**
  String orderStatusNote(String note);

  /// No description provided for @ruleInvalidCash.
  ///
  /// In aeb, this message translates to:
  /// **'Ekteb 9addeh tkhalles w chkoun 9bedh el flous'**
  String get ruleInvalidCash;

  /// No description provided for @ordersSearchHint.
  ///
  /// In aeb, this message translates to:
  /// **'Lawwej: esm, telifoun, FRP-…, #code'**
  String get ordersSearchHint;

  /// No description provided for @stageAll.
  ///
  /// In aeb, this message translates to:
  /// **'Lkol'**
  String get stageAll;

  /// No description provided for @stageToConfirm.
  ///
  /// In aeb, this message translates to:
  /// **'Lel ta2kid'**
  String get stageToConfirm;

  /// No description provided for @stageToPrepare.
  ///
  /// In aeb, this message translates to:
  /// **'Lel ta7dhir'**
  String get stageToPrepare;

  /// No description provided for @stageOnTheWay.
  ///
  /// In aeb, this message translates to:
  /// **'Fi thnia'**
  String get stageOnTheWay;

  /// No description provided for @stageDelivered.
  ///
  /// In aeb, this message translates to:
  /// **'Woslet'**
  String get stageDelivered;

  /// No description provided for @stageClosed.
  ///
  /// In aeb, this message translates to:
  /// **'Msakra'**
  String get stageClosed;

  /// No description provided for @periodAll.
  ///
  /// In aeb, this message translates to:
  /// **'Ay wa9t'**
  String get periodAll;

  /// No description provided for @periodToday.
  ///
  /// In aeb, this message translates to:
  /// **'Lyoum'**
  String get periodToday;

  /// No description provided for @periodWeek.
  ///
  /// In aeb, this message translates to:
  /// **'7 ayyem'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In aeb, this message translates to:
  /// **'30 yom'**
  String get periodMonth;

  /// No description provided for @exportCsv.
  ///
  /// In aeb, this message translates to:
  /// **'Export CSV'**
  String get exportCsv;

  /// No description provided for @packingList.
  ///
  /// In aeb, this message translates to:
  /// **'Liste mta3 el ta7dhir'**
  String get packingList;

  /// No description provided for @packingListTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Liste ta7dhir · {date} · {count, plural, =1{1 commande} other{{count} commandes}}'**
  String packingListTitle(String date, int count);

  /// No description provided for @packingCash.
  ///
  /// In aeb, this message translates to:
  /// **'Cash: {amount}'**
  String packingCash(String amount);

  /// No description provided for @packingNote.
  ///
  /// In aeb, this message translates to:
  /// **'Note: {note}'**
  String packingNote(String note);

  /// No description provided for @ordersNoMatch.
  ///
  /// In aeb, this message translates to:
  /// **'Ma famma 7atta commande b hal filtre'**
  String get ordersNoMatch;

  /// No description provided for @sellerNote.
  ///
  /// In aeb, this message translates to:
  /// **'Note interne (ma yraha kan enti)'**
  String get sellerNote;

  /// No description provided for @sellerNoteAdd.
  ///
  /// In aeb, this message translates to:
  /// **'Zid note interne'**
  String get sellerNoteAdd;

  /// No description provided for @sellerNoteSave.
  ///
  /// In aeb, this message translates to:
  /// **'Sajjel'**
  String get sellerNoteSave;

  /// No description provided for @sellerNoteSaved.
  ///
  /// In aeb, this message translates to:
  /// **'El note tsajlet'**
  String get sellerNoteSaved;

  /// No description provided for @cancelLine.
  ///
  /// In aeb, this message translates to:
  /// **'Na77i el produit'**
  String get cancelLine;

  /// No description provided for @cancelLineTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Na77i el produit mel commande?'**
  String get cancelLineTitle;

  /// No description provided for @cancelLineNote.
  ///
  /// In aeb, this message translates to:
  /// **'El produit yemchi lel client elli ba3dou fel saf, wela yarja3 lel stock.'**
  String get cancelLineNote;

  /// No description provided for @cancelLineDone.
  ///
  /// In aeb, this message translates to:
  /// **'El produit tna77a'**
  String get cancelLineDone;

  /// No description provided for @ruleLastLine.
  ///
  /// In aeb, this message translates to:
  /// **'Hedha e5er produit: annuler el commande kamla'**
  String get ruleLastLine;

  /// No description provided for @shopFreeDeliveryFrom.
  ///
  /// In aeb, this message translates to:
  /// **'Livraison blech a partir men'**
  String get shopFreeDeliveryFrom;

  /// No description provided for @shopFreeDeliveryFromHelp.
  ///
  /// In aeb, this message translates to:
  /// **'Ken el commande wosslet l hal soum, el livraison bilech. Fergha = jamais.'**
  String get shopFreeDeliveryFromHelp;

  /// No description provided for @shopFreeDeliveryInvalid.
  ///
  /// In aeb, this message translates to:
  /// **'Soum mech s7i7 (men 1 l 10000 DT)'**
  String get shopFreeDeliveryInvalid;

  /// No description provided for @ruleInvalidShipment.
  ///
  /// In aeb, this message translates to:
  /// **'Esm el société wela numéro el suivi twil, wela 3adad el colis mech men 1 l 10'**
  String get ruleInvalidShipment;

  /// No description provided for @shipmentTitle.
  ///
  /// In aeb, this message translates to:
  /// **'El expédition'**
  String get shipmentTitle;

  /// No description provided for @shipmentNone.
  ///
  /// In aeb, this message translates to:
  /// **'Zid el société w numéro el suivi'**
  String get shipmentNone;

  /// No description provided for @shipmentCarrier.
  ///
  /// In aeb, this message translates to:
  /// **'Société mta3 el livraison'**
  String get shipmentCarrier;

  /// No description provided for @shipmentTracking.
  ///
  /// In aeb, this message translates to:
  /// **'Numéro el suivi'**
  String get shipmentTracking;

  /// No description provided for @shipmentPackages.
  ///
  /// In aeb, this message translates to:
  /// **'9addeh men colis'**
  String get shipmentPackages;

  /// No description provided for @shipmentSave.
  ///
  /// In aeb, this message translates to:
  /// **'Sajjel'**
  String get shipmentSave;

  /// No description provided for @shipmentSaved.
  ///
  /// In aeb, this message translates to:
  /// **'El expédition tsajlet'**
  String get shipmentSaved;

  /// No description provided for @shipmentLine.
  ///
  /// In aeb, this message translates to:
  /// **'{carrier} · {tracking} · {packages, plural, =1{1 colis} other{{packages} colis}}'**
  String shipmentLine(String carrier, String tracking, int packages);

  /// No description provided for @printLabel.
  ///
  /// In aeb, this message translates to:
  /// **'Étiquette PDF'**
  String get printLabel;

  /// No description provided for @labelFrom.
  ///
  /// In aeb, this message translates to:
  /// **'Min: {shop}'**
  String labelFrom(String shop);

  /// No description provided for @labelTo.
  ///
  /// In aeb, this message translates to:
  /// **'Ila :'**
  String get labelTo;

  /// No description provided for @labelCod.
  ///
  /// In aeb, this message translates to:
  /// **'Cash ki tousel: {amount}'**
  String labelCod(String amount);

  /// No description provided for @labelPackage.
  ///
  /// In aeb, this message translates to:
  /// **'Colis {index}/{count}'**
  String labelPackage(int index, int count);

  /// No description provided for @cashTitle.
  ///
  /// In aeb, this message translates to:
  /// **'El flous'**
  String get cashTitle;

  /// No description provided for @cashExpectedTotal.
  ///
  /// In aeb, this message translates to:
  /// **'Mazel yetkhallas'**
  String get cashExpectedTotal;

  /// No description provided for @cashAwaitingTotal.
  ///
  /// In aeb, this message translates to:
  /// **'3and el livreur'**
  String get cashAwaitingTotal;

  /// No description provided for @cashSettledTotal.
  ///
  /// In aeb, this message translates to:
  /// **'Wosloulek'**
  String get cashSettledTotal;

  /// No description provided for @cashAwaitingList.
  ///
  /// In aeb, this message translates to:
  /// **'Commandes testanna el flous mel livreur'**
  String get cashAwaitingList;

  /// No description provided for @cashAwaitingEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Ma famma 7atta flous 3and el livreur'**
  String get cashAwaitingEmpty;

  /// No description provided for @recordSettlement.
  ///
  /// In aeb, this message translates to:
  /// **'Sajjel el flous elli woslou'**
  String get recordSettlement;

  /// No description provided for @recordSettlementCount.
  ///
  /// In aeb, this message translates to:
  /// **'Sajjel {count, plural, =1{1 commande} other{{count} commandes}} · {amount}'**
  String recordSettlementCount(int count, String amount);

  /// No description provided for @settlementReference.
  ///
  /// In aeb, this message translates to:
  /// **'Référence (virement, bon…)'**
  String get settlementReference;

  /// No description provided for @settlementRecorded.
  ///
  /// In aeb, this message translates to:
  /// **'Tsajjel: {amount} woslouk'**
  String settlementRecorded(String amount);

  /// No description provided for @settlementsPast.
  ///
  /// In aeb, this message translates to:
  /// **'El flous elli woslet'**
  String get settlementsPast;

  /// No description provided for @settlementLine.
  ///
  /// In aeb, this message translates to:
  /// **'{count, plural, =1{1 commande} other{{count} commandes}} · {date}'**
  String settlementLine(int count, String date);

  /// No description provided for @orderUpdated.
  ///
  /// In aeb, this message translates to:
  /// **'Tbaddel'**
  String get orderUpdated;

  /// No description provided for @ordersUnseen.
  ///
  /// In aeb, this message translates to:
  /// **'{count, plural, =1{1 commande tbaddlet} other{{count} commandes tbaddlou}}'**
  String ordersUnseen(int count);

  /// No description provided for @orderTracking.
  ///
  /// In aeb, this message translates to:
  /// **'Win wosslet'**
  String get orderTracking;

  /// No description provided for @ruleRequestOpen.
  ///
  /// In aeb, this message translates to:
  /// **'Famma talab fi west el khedma 3al commande hedhi'**
  String get ruleRequestOpen;

  /// No description provided for @ruleReturnWindowClosed.
  ///
  /// In aeb, this message translates to:
  /// **'Wfa el w9t eli tnajem tbalegh fih 3la mochkla'**
  String get ruleReturnWindowClosed;

  /// No description provided for @ruleInvalidRequest.
  ///
  /// In aeb, this message translates to:
  /// **'Barcha tsawer (5 akther 7aja) wela soum ghalet'**
  String get ruleInvalidRequest;

  /// No description provided for @requestCancelOrder.
  ///
  /// In aeb, this message translates to:
  /// **'Nheb nelghi el commande'**
  String get requestCancelOrder;

  /// No description provided for @requestCancelLine.
  ///
  /// In aeb, this message translates to:
  /// **'Nheb na77i produit'**
  String get requestCancelLine;

  /// No description provided for @requestReport.
  ///
  /// In aeb, this message translates to:
  /// **'Famma mochkla'**
  String get requestReport;

  /// No description provided for @requestTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Talab'**
  String get requestTitle;

  /// No description provided for @requestKindCancelOrder.
  ///
  /// In aeb, this message translates to:
  /// **'Ilgha2 el commande'**
  String get requestKindCancelOrder;

  /// No description provided for @requestKindCancelLine.
  ///
  /// In aeb, this message translates to:
  /// **'Ilgha2 el produit'**
  String get requestKindCancelLine;

  /// No description provided for @requestKindReport.
  ///
  /// In aeb, this message translates to:
  /// **'Mochkla fel commande'**
  String get requestKindReport;

  /// No description provided for @reasonChangedMind.
  ///
  /// In aeb, this message translates to:
  /// **'Baddalt rayi'**
  String get reasonChangedMind;

  /// No description provided for @reasonMistake.
  ///
  /// In aeb, this message translates to:
  /// **'Ghlot fi charyen'**
  String get reasonMistake;

  /// No description provided for @reasonTooSlow.
  ///
  /// In aeb, this message translates to:
  /// **'Btat barcha'**
  String get reasonTooSlow;

  /// No description provided for @reasonDamaged.
  ///
  /// In aeb, this message translates to:
  /// **'Mkasser wela mfassed'**
  String get reasonDamaged;

  /// No description provided for @reasonMissing.
  ///
  /// In aeb, this message translates to:
  /// **'Na9es produit'**
  String get reasonMissing;

  /// No description provided for @reasonIncorrect.
  ///
  /// In aeb, this message translates to:
  /// **'Mouch el produit elli chrito'**
  String get reasonIncorrect;

  /// No description provided for @reasonNotAsDescribed.
  ///
  /// In aeb, this message translates to:
  /// **'Mouch kima fel live'**
  String get reasonNotAsDescribed;

  /// No description provided for @reasonOther.
  ///
  /// In aeb, this message translates to:
  /// **'7aja okhra'**
  String get reasonOther;

  /// No description provided for @requestReason.
  ///
  /// In aeb, this message translates to:
  /// **'3lech?'**
  String get requestReason;

  /// No description provided for @requestDetails.
  ///
  /// In aeb, this message translates to:
  /// **'Fasser chnowa sar'**
  String get requestDetails;

  /// No description provided for @requestWhichProduct.
  ///
  /// In aeb, this message translates to:
  /// **'Ama produit?'**
  String get requestWhichProduct;

  /// No description provided for @requestAllProducts.
  ///
  /// In aeb, this message translates to:
  /// **'El commande lkol'**
  String get requestAllProducts;

  /// No description provided for @requestWantsReturn.
  ///
  /// In aeb, this message translates to:
  /// **'Nheb nraja3 el colis'**
  String get requestWantsReturn;

  /// No description provided for @requestAddPhoto.
  ///
  /// In aeb, this message translates to:
  /// **'Zid taswira'**
  String get requestAddPhoto;

  /// No description provided for @requestPhotos.
  ///
  /// In aeb, this message translates to:
  /// **'{count, plural, =0{Ma famma 7atta taswira} =1{1 taswira} other{{count} tsawer}}'**
  String requestPhotos(int count);

  /// No description provided for @requestSend.
  ///
  /// In aeb, this message translates to:
  /// **'Ab3ath'**
  String get requestSend;

  /// No description provided for @requestSent.
  ///
  /// In aeb, this message translates to:
  /// **'El talab wsel lel boutique'**
  String get requestSent;

  /// No description provided for @requestStatusPending.
  ///
  /// In aeb, this message translates to:
  /// **'Testanna jaweb el boutique'**
  String get requestStatusPending;

  /// No description provided for @requestStatusAccepted.
  ///
  /// In aeb, this message translates to:
  /// **'El boutique 9blet'**
  String get requestStatusAccepted;

  /// No description provided for @requestStatusRefused.
  ///
  /// In aeb, this message translates to:
  /// **'El boutique rafdhet'**
  String get requestStatusRefused;

  /// No description provided for @requestStatusDisputed.
  ///
  /// In aeb, this message translates to:
  /// **'3and FripiLive bech ychouf'**
  String get requestStatusDisputed;

  /// No description provided for @requestStatusResolved.
  ///
  /// In aeb, this message translates to:
  /// **'Tsakker'**
  String get requestStatusResolved;

  /// No description provided for @requestStatusWithdrawn.
  ///
  /// In aeb, this message translates to:
  /// **'Tna77a'**
  String get requestStatusWithdrawn;

  /// No description provided for @requestSellerNote.
  ///
  /// In aeb, this message translates to:
  /// **'Jweb el boutique: {note}'**
  String requestSellerNote(String note);

  /// No description provided for @requestRefund.
  ///
  /// In aeb, this message translates to:
  /// **'Flous rajja3hom: {amount}'**
  String requestRefund(String amount);

  /// No description provided for @requestReportUntil.
  ///
  /// In aeb, this message translates to:
  /// **'Tnajem tbalagh 3la mochkla 7atta {date}'**
  String requestReportUntil(String date);

  /// No description provided for @requestWithdraw.
  ///
  /// In aeb, this message translates to:
  /// **'Na77i el talab'**
  String get requestWithdraw;

  /// No description provided for @requestEscalate.
  ///
  /// In aeb, this message translates to:
  /// **'Nheb FripiLive ychouf'**
  String get requestEscalate;

  /// No description provided for @requestEscalated.
  ///
  /// In aeb, this message translates to:
  /// **'El talab teb3ath lel FripiLive'**
  String get requestEscalated;

  /// No description provided for @requestAccept.
  ///
  /// In aeb, this message translates to:
  /// **'E9bel'**
  String get requestAccept;

  /// No description provided for @requestRefuse.
  ///
  /// In aeb, this message translates to:
  /// **'Orfodh'**
  String get requestRefuse;

  /// No description provided for @requestRefuseHint.
  ///
  /// In aeb, this message translates to:
  /// **'3lech rfadht? (3 7rouf 3al a9al)'**
  String get requestRefuseHint;

  /// No description provided for @requestAcceptNote.
  ///
  /// In aeb, this message translates to:
  /// **'Kelma lel client (ikhtiyari)'**
  String get requestAcceptNote;

  /// No description provided for @requestAnswered.
  ///
  /// In aeb, this message translates to:
  /// **'El jaweb tb3ath'**
  String get requestAnswered;

  /// No description provided for @requestResolve.
  ///
  /// In aeb, this message translates to:
  /// **'Sajjel el flous elli rajja3thom'**
  String get requestResolve;

  /// No description provided for @requestRefundAmount.
  ///
  /// In aeb, this message translates to:
  /// **'9addeh rajja3t (DT, 0 ken ma famma)'**
  String get requestRefundAmount;

  /// No description provided for @requestResolved.
  ///
  /// In aeb, this message translates to:
  /// **'Tsajjel'**
  String get requestResolved;

  /// No description provided for @requestMessages.
  ///
  /// In aeb, this message translates to:
  /// **'Messages'**
  String get requestMessages;

  /// No description provided for @requestMessageHint.
  ///
  /// In aeb, this message translates to:
  /// **'Ekteb message…'**
  String get requestMessageHint;

  /// No description provided for @requestNoMessages.
  ///
  /// In aeb, this message translates to:
  /// **'Ma famma 7atta message'**
  String get requestNoMessages;

  /// No description provided for @requestBadge.
  ///
  /// In aeb, this message translates to:
  /// **'Talab'**
  String get requestBadge;

  /// No description provided for @stageRequests.
  ///
  /// In aeb, this message translates to:
  /// **'Talabat'**
  String get stageRequests;

  /// No description provided for @shopReturnWindow.
  ///
  /// In aeb, this message translates to:
  /// **'9adeh yab9a client periode bech yrajja3 '**
  String get shopReturnWindow;

  /// No description provided for @shopReturnWindowHelp.
  ///
  /// In aeb, this message translates to:
  /// **'9addeh men nhar ba3d el livraison ynajem yballegh 3la mochkla. 0 = ma famech tarji3.'**
  String get shopReturnWindowHelp;

  /// No description provided for @financeOpen.
  ///
  /// In aeb, this message translates to:
  /// **'El 7sebet mte3i'**
  String get financeOpen;

  /// No description provided for @financeTitle.
  ///
  /// In aeb, this message translates to:
  /// **'El 7sebet'**
  String get financeTitle;

  /// No description provided for @financeRangeToday.
  ///
  /// In aeb, this message translates to:
  /// **'El yom'**
  String get financeRangeToday;

  /// No description provided for @financeRangeWeek.
  ///
  /// In aeb, this message translates to:
  /// **'Ekher 7 eyyem'**
  String get financeRangeWeek;

  /// No description provided for @financeRangeMonth.
  ///
  /// In aeb, this message translates to:
  /// **'El chhar hedha'**
  String get financeRangeMonth;

  /// No description provided for @financeRangeYear.
  ///
  /// In aeb, this message translates to:
  /// **'El 3am hedha'**
  String get financeRangeYear;

  /// No description provided for @financeRangeAll.
  ///
  /// In aeb, this message translates to:
  /// **'Mel lowel'**
  String get financeRangeAll;

  /// No description provided for @financeAllLives.
  ///
  /// In aeb, this message translates to:
  /// **'El lives lkol'**
  String get financeAllLives;

  /// No description provided for @financeLiveHint.
  ///
  /// In aeb, this message translates to:
  /// **'Ki tekhtar live wa7ed, el masarif ma yetel3ouch fel 7seb.'**
  String get financeLiveHint;

  /// No description provided for @financeOrderCount.
  ///
  /// In aeb, this message translates to:
  /// **'{count} commande'**
  String financeOrderCount(int count);

  /// No description provided for @financeTotalValue.
  ///
  /// In aeb, this message translates to:
  /// **'9imet el commandes lkol'**
  String get financeTotalValue;

  /// No description provided for @financeConfirmed.
  ///
  /// In aeb, this message translates to:
  /// **'Commandes confirmé'**
  String get financeConfirmed;

  /// No description provided for @financeActive.
  ///
  /// In aeb, this message translates to:
  /// **'Mazelet fi thniya (taqdir)'**
  String get financeActive;

  /// No description provided for @financeDelivered.
  ///
  /// In aeb, this message translates to:
  /// **'Cash dkhal'**
  String get financeDelivered;

  /// No description provided for @financeCourier.
  ///
  /// In aeb, this message translates to:
  /// **'Menhom eli 9abdhou el livreur'**
  String get financeCourier;

  /// No description provided for @financeDeliveryCost.
  ///
  /// In aeb, this message translates to:
  /// **'Masarif el livraison'**
  String get financeDeliveryCost;

  /// No description provided for @financeOtherCost.
  ///
  /// In aeb, this message translates to:
  /// **'Masarif okhrin'**
  String get financeOtherCost;

  /// No description provided for @financeDiscounts.
  ///
  /// In aeb, this message translates to:
  /// **'Remises'**
  String get financeDiscounts;

  /// No description provided for @financeRefunds.
  ///
  /// In aeb, this message translates to:
  /// **'Flous raj3et lel chari'**
  String get financeRefunds;

  /// No description provided for @financeCancelled.
  ///
  /// In aeb, this message translates to:
  /// **'Commandes bottlou'**
  String get financeCancelled;

  /// No description provided for @financeRefused.
  ///
  /// In aeb, this message translates to:
  /// **'Rafdhouhom 3and el livraison'**
  String get financeRefused;

  /// No description provided for @financeReturned.
  ///
  /// In aeb, this message translates to:
  /// **'Raj3in wala rj3ou'**
  String get financeReturned;

  /// No description provided for @financeNet.
  ///
  /// In aeb, this message translates to:
  /// **'Ereba7 esafi'**
  String get financeNet;

  /// No description provided for @financeStatsTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Statistiques'**
  String get financeStatsTitle;

  /// No description provided for @financeStepDay.
  ///
  /// In aeb, this message translates to:
  /// **'B nhar'**
  String get financeStepDay;

  /// No description provided for @financeStepWeek.
  ///
  /// In aeb, this message translates to:
  /// **'B jom3a'**
  String get financeStepWeek;

  /// No description provided for @financeStepMonth.
  ///
  /// In aeb, this message translates to:
  /// **'B chhar'**
  String get financeStepMonth;

  /// No description provided for @financeStepYear.
  ///
  /// In aeb, this message translates to:
  /// **'B 3am'**
  String get financeStepYear;

  /// No description provided for @financeBucket.
  ///
  /// In aeb, this message translates to:
  /// **'{count} commande · {amount}'**
  String financeBucket(int count, String amount);

  /// No description provided for @financeExpensesTitle.
  ///
  /// In aeb, this message translates to:
  /// **'El masarif'**
  String get financeExpensesTitle;

  /// No description provided for @financeExpensesEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Mazelt ma ktebt 7atta masrouf.'**
  String get financeExpensesEmpty;

  /// No description provided for @financeAddExpense.
  ///
  /// In aeb, this message translates to:
  /// **'Zid masrouf'**
  String get financeAddExpense;

  /// No description provided for @expenseDelivery.
  ///
  /// In aeb, this message translates to:
  /// **'Livraison'**
  String get expenseDelivery;

  /// No description provided for @expensePackaging.
  ///
  /// In aeb, this message translates to:
  /// **'Emballage'**
  String get expensePackaging;

  /// No description provided for @expenseOther.
  ///
  /// In aeb, this message translates to:
  /// **'Okhrin'**
  String get expenseOther;

  /// No description provided for @expenseCategory.
  ///
  /// In aeb, this message translates to:
  /// **'Chnowa'**
  String get expenseCategory;

  /// No description provided for @expenseAmount.
  ///
  /// In aeb, this message translates to:
  /// **'El mablagh (DT)'**
  String get expenseAmount;

  /// No description provided for @expenseNote.
  ///
  /// In aeb, this message translates to:
  /// **'Mole7dha (ken t7eb)'**
  String get expenseNote;

  /// No description provided for @expenseDate.
  ///
  /// In aeb, this message translates to:
  /// **'Nhar: {date}'**
  String expenseDate(String date);

  /// No description provided for @expenseSave.
  ///
  /// In aeb, this message translates to:
  /// **'Sajjel'**
  String get expenseSave;

  /// No description provided for @expenseDelete.
  ///
  /// In aeb, this message translates to:
  /// **'Fasakh el masrouf'**
  String get expenseDelete;

  /// No description provided for @expenseAdded.
  ///
  /// In aeb, this message translates to:
  /// **'El masrouf tsajjel'**
  String get expenseAdded;

  /// No description provided for @expenseInvalid.
  ///
  /// In aeb, this message translates to:
  /// **'Ekteb mablagh s7i7'**
  String get expenseInvalid;

  /// No description provided for @ruleAlreadySeller.
  ///
  /// In aeb, this message translates to:
  /// **'Enti deja baye3'**
  String get ruleAlreadySeller;

  /// No description provided for @ruleApplicationOpen.
  ///
  /// In aeb, this message translates to:
  /// **'Talab mte3ek mazel yestanna fel mouraj3a'**
  String get ruleApplicationOpen;

  /// No description provided for @sellerApplyTile.
  ///
  /// In aeb, this message translates to:
  /// **'Walli baye3 3al FripiLive'**
  String get sellerApplyTile;

  /// No description provided for @sellerApplyTileHint.
  ///
  /// In aeb, this message translates to:
  /// **'Ab3ath talab w nrodou 3lik'**
  String get sellerApplyTileHint;

  /// No description provided for @sellerApplyTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Talab bech twalli baye3'**
  String get sellerApplyTitle;

  /// No description provided for @sellerApplyIntro.
  ///
  /// In aeb, this message translates to:
  /// **'Nchoufou talab mte3ek b yedna. Ki ne9eblouh, tet7al el boutique mte3ek w tnajjem ta3mel lives.'**
  String get sellerApplyIntro;

  /// No description provided for @sellerApplyShopName.
  ///
  /// In aeb, this message translates to:
  /// **'Esm el boutique'**
  String get sellerApplyShopName;

  /// No description provided for @sellerApplyPhone.
  ///
  /// In aeb, this message translates to:
  /// **'Noumrou el telifoun'**
  String get sellerApplyPhone;

  /// No description provided for @sellerApplyGovernorate.
  ///
  /// In aeb, this message translates to:
  /// **'El wilaya'**
  String get sellerApplyGovernorate;

  /// No description provided for @sellerApplyKindIndividual.
  ///
  /// In aeb, this message translates to:
  /// **'Chakhs'**
  String get sellerApplyKindIndividual;

  /// No description provided for @sellerApplyKindCompany.
  ///
  /// In aeb, this message translates to:
  /// **'Charika'**
  String get sellerApplyKindCompany;

  /// No description provided for @sellerApplyBusinessName.
  ///
  /// In aeb, this message translates to:
  /// **'Esm echarika'**
  String get sellerApplyBusinessName;

  /// No description provided for @sellerApplyRegistration.
  ///
  /// In aeb, this message translates to:
  /// **'Noumrou et-tasjil (RNE)'**
  String get sellerApplyRegistration;

  /// No description provided for @sellerApplyIdFront.
  ///
  /// In aeb, this message translates to:
  /// **'Taswira 9odameya lel carte d\'identité'**
  String get sellerApplyIdFront;

  /// No description provided for @sellerApplyIdBack.
  ///
  /// In aeb, this message translates to:
  /// **'Taswira mel lteli mta3 el carte'**
  String get sellerApplyIdBack;

  /// No description provided for @sellerApplySelfie.
  ///
  /// In aeb, this message translates to:
  /// **'Selfie bel carte (ken t7eb)'**
  String get sellerApplySelfie;

  /// No description provided for @sellerApplyPrivacy.
  ///
  /// In aeb, this message translates to:
  /// **'Tsawer el carte ma yrahomch ken enti w fari9 FripiLive.'**
  String get sellerApplyPrivacy;

  /// No description provided for @sellerApplySend.
  ///
  /// In aeb, this message translates to:
  /// **'Ab3ath et-talab'**
  String get sellerApplySend;

  /// No description provided for @sellerApplySent.
  ///
  /// In aeb, this message translates to:
  /// **'Talab mte3ek wsel'**
  String get sellerApplySent;

  /// No description provided for @sellerStatusPending.
  ///
  /// In aeb, this message translates to:
  /// **'Talab mte3ek yestanna fel mouraj3a'**
  String get sellerStatusPending;

  /// No description provided for @sellerStatusApproved.
  ///
  /// In aeb, this message translates to:
  /// **'Mabrouk! Talab mte3ek te9bel, enti tawa bayya3'**
  String get sellerStatusApproved;

  /// No description provided for @sellerStatusRefused.
  ///
  /// In aeb, this message translates to:
  /// **'Talab mte3ek ma te9belech'**
  String get sellerStatusRefused;

  /// No description provided for @sellerStatusReason.
  ///
  /// In aeb, this message translates to:
  /// **'Es-sabab: {reason}'**
  String sellerStatusReason(String reason);

  /// No description provided for @sellerApplyAgain.
  ///
  /// In aeb, this message translates to:
  /// **'3awed ab3ath talab'**
  String get sellerApplyAgain;

  /// No description provided for @sellerVerified.
  ///
  /// In aeb, this message translates to:
  /// **'Bayya3 mwatha9'**
  String get sellerVerified;

  /// No description provided for @sellerStartSelling.
  ///
  /// In aeb, this message translates to:
  /// **'Abda bi3'**
  String get sellerStartSelling;

  /// No description provided for @summaryTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Molakhes el live'**
  String get summaryTitle;

  /// No description provided for @summaryDuration.
  ///
  /// In aeb, this message translates to:
  /// **'El modda'**
  String get summaryDuration;

  /// No description provided for @summaryPeakViewers.
  ///
  /// In aeb, this message translates to:
  /// **'Akther 3dad tfarrjou m3a b3adhhom'**
  String get summaryPeakViewers;

  /// No description provided for @summaryOrderValue.
  ///
  /// In aeb, this message translates to:
  /// **'9imet el byou3'**
  String get summaryOrderValue;

  /// No description provided for @summaryDeliveryFees.
  ///
  /// In aeb, this message translates to:
  /// **'Masarif el livraison (taqdir)'**
  String get summaryDeliveryFees;

  /// No description provided for @summaryRequests.
  ///
  /// In aeb, this message translates to:
  /// **'Talabet Buy Now'**
  String get summaryRequests;

  /// No description provided for @summaryConversion.
  ///
  /// In aeb, this message translates to:
  /// **'Men el metfarjin chrew'**
  String get summaryConversion;

  /// No description provided for @summaryComments.
  ///
  /// In aeb, this message translates to:
  /// **'Commentaires'**
  String get summaryComments;

  /// No description provided for @summaryReactions.
  ///
  /// In aeb, this message translates to:
  /// **'Reactions'**
  String get summaryReactions;

  /// No description provided for @summarySold.
  ///
  /// In aeb, this message translates to:
  /// **'Elli tbe3 ({count})'**
  String summarySold(int count);

  /// No description provided for @summaryUnsold.
  ///
  /// In aeb, this message translates to:
  /// **'Elli ma tbe3ch ({count})'**
  String summaryUnsold(int count);

  /// No description provided for @summaryAuctions.
  ///
  /// In aeb, this message translates to:
  /// **'Nata2ej el mazed'**
  String get summaryAuctions;

  /// No description provided for @summaryAuctionWon.
  ///
  /// In aeb, this message translates to:
  /// **'{amount} · {bidders} mozaydin'**
  String summaryAuctionWon(String amount, int bidders);

  /// No description provided for @summaryAuctionNoWinner.
  ///
  /// In aeb, this message translates to:
  /// **'Ma chrahech 7ad'**
  String get summaryAuctionNoWinner;

  /// No description provided for @summaryBuyers.
  ///
  /// In aeb, this message translates to:
  /// **'El charin ({count})'**
  String summaryBuyers(int count);

  /// No description provided for @summaryBuyerLine.
  ///
  /// In aeb, this message translates to:
  /// **'{count} 7weyej · {amount}'**
  String summaryBuyerLine(int count, String amount);

  /// No description provided for @summaryPrepareOrders.
  ///
  /// In aeb, this message translates to:
  /// **'7adher el commandes'**
  String get summaryPrepareOrders;

  /// No description provided for @summaryNothing.
  ///
  /// In aeb, this message translates to:
  /// **'Ma tba3 chay fel live hedha.'**
  String get summaryNothing;

  /// No description provided for @analyticsOpen.
  ///
  /// In aeb, this message translates to:
  /// **'Statistiques mte3i'**
  String get analyticsOpen;

  /// No description provided for @analyticsTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Statistiques'**
  String get analyticsTitle;

  /// No description provided for @analyticsSales.
  ///
  /// In aeb, this message translates to:
  /// **'El bi3'**
  String get analyticsSales;

  /// No description provided for @analyticsPrevious.
  ///
  /// In aeb, this message translates to:
  /// **'9bal: {amount}'**
  String analyticsPrevious(String amount);

  /// No description provided for @analyticsOrders.
  ///
  /// In aeb, this message translates to:
  /// **'Commandes'**
  String get analyticsOrders;

  /// No description provided for @analyticsCompleted.
  ///
  /// In aeb, this message translates to:
  /// **'Commandes wosslet'**
  String get analyticsCompleted;

  /// No description provided for @analyticsProducts.
  ///
  /// In aeb, this message translates to:
  /// **'7weyej tba3ou'**
  String get analyticsProducts;

  /// No description provided for @analyticsAverageOrder.
  ///
  /// In aeb, this message translates to:
  /// **'Mo3addel les commandes'**
  String get analyticsAverageOrder;

  /// No description provided for @analyticsAverageAuction.
  ///
  /// In aeb, this message translates to:
  /// **'Mo3addel soum el mazed'**
  String get analyticsAverageAuction;

  /// No description provided for @analyticsConfirmation.
  ///
  /// In aeb, this message translates to:
  /// **'Nesbet et-ta2kid'**
  String get analyticsConfirmation;

  /// No description provided for @analyticsDelivery.
  ///
  /// In aeb, this message translates to:
  /// **'Nesbet el livraison en-nej7a'**
  String get analyticsDelivery;

  /// No description provided for @analyticsCancellation.
  ///
  /// In aeb, this message translates to:
  /// **'Nesbet el commandes elli tbattlou'**
  String get analyticsCancellation;

  /// No description provided for @analyticsRefusal.
  ///
  /// In aeb, this message translates to:
  /// **'Nesbet er-rafdh 3and el bab'**
  String get analyticsRefusal;

  /// No description provided for @analyticsReturn.
  ///
  /// In aeb, this message translates to:
  /// **'Nesbet el raj3in'**
  String get analyticsReturn;

  /// No description provided for @analyticsRepeat.
  ///
  /// In aeb, this message translates to:
  /// **'Des clients rja3ou chrew marra okhra'**
  String get analyticsRepeat;

  /// No description provided for @analyticsTopLives.
  ///
  /// In aeb, this message translates to:
  /// **'A7sen lives'**
  String get analyticsTopLives;

  /// No description provided for @analyticsTopCategories.
  ///
  /// In aeb, this message translates to:
  /// **'A7sen catégories'**
  String get analyticsTopCategories;

  /// No description provided for @analyticsEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Mazel ma famma 7atta commande fel modda hedhi.'**
  String get analyticsEmpty;

  /// No description provided for @notificationsTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Notifications'**
  String get notificationsTitle;

  /// No description provided for @notificationsTile.
  ///
  /// In aeb, this message translates to:
  /// **'Notifications'**
  String get notificationsTile;

  /// No description provided for @notificationsUnread.
  ///
  /// In aeb, this message translates to:
  /// **'{count} jdod'**
  String notificationsUnread(String count);

  /// No description provided for @notificationsEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Mafamma 7atta notification ltaw'**
  String get notificationsEmpty;

  /// No description provided for @notificationPrefsTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Chnowa t7eb yousslek'**
  String get notificationPrefsTitle;

  /// No description provided for @notificationGroupLives.
  ///
  /// In aeb, this message translates to:
  /// **'Lives mta3 el vendeurs eli taba3 fehom'**
  String get notificationGroupLives;

  /// No description provided for @notificationGroupAuctions.
  ///
  /// In aeb, this message translates to:
  /// **'Enchères (7ad 3adda 3lik, rba7t)'**
  String get notificationGroupAuctions;

  /// No description provided for @notificationGroupOrders.
  ///
  /// In aeb, this message translates to:
  /// **'Mochtarayet w talabiyet'**
  String get notificationGroupOrders;

  /// No description provided for @notificationGroupSelling.
  ///
  /// In aeb, this message translates to:
  /// **'Bi3 (stock 9lil, demande vendeur)'**
  String get notificationGroupSelling;

  /// No description provided for @notificationPushNote.
  ///
  /// In aeb, this message translates to:
  /// **'Les notifications 3al telephone yemchiw ki ykoun el serveur jehez. Tawa tal9ahom lahna.'**
  String get notificationPushNote;

  /// No description provided for @notifFollowedLive.
  ///
  /// In aeb, this message translates to:
  /// **'Live bda tawa: {title}'**
  String notifFollowedLive(String title);

  /// No description provided for @notifLiveScheduled.
  ///
  /// In aeb, this message translates to:
  /// **'Live jdid mbarmej: {title} ({when})'**
  String notifLiveScheduled(String title, String when);

  /// No description provided for @notifLiveReminder.
  ///
  /// In aeb, this message translates to:
  /// **'Ba3d se3a yebda el live: {title}'**
  String notifLiveReminder(String title);

  /// No description provided for @notifPurchaseConfirmed.
  ///
  /// In aeb, this message translates to:
  /// **'Mabrouk! El produit mte3ek b {amount}'**
  String notifPurchaseConfirmed(String amount);

  /// No description provided for @notifOutbid.
  ///
  /// In aeb, this message translates to:
  /// **'7ad fetek : {amount}'**
  String notifOutbid(String amount);

  /// No description provided for @notifAuctionWon.
  ///
  /// In aeb, this message translates to:
  /// **'Rba7t el mazed b {amount}'**
  String notifAuctionWon(String amount);

  /// No description provided for @notifOrderUpdate.
  ///
  /// In aeb, this message translates to:
  /// **'Commande {number} tbadlet'**
  String notifOrderUpdate(String number);

  /// No description provided for @notifRequestUpdate.
  ///
  /// In aeb, this message translates to:
  /// **'Famma jdid 3la demande mte3ek'**
  String get notifRequestUpdate;

  /// No description provided for @notifLowStock.
  ///
  /// In aeb, this message translates to:
  /// **'Stock 9lil: {title} (b9a {stock})'**
  String notifLowStock(String title, String stock);

  /// No description provided for @notifApplicationApproved.
  ///
  /// In aeb, this message translates to:
  /// **'Demande el vendeur t9eblet, tnajem tebda tbi3'**
  String get notifApplicationApproved;

  /// No description provided for @notifApplicationRefused.
  ///
  /// In aeb, this message translates to:
  /// **'Demande el vendeur ma t9ebletech, chouf el sbab'**
  String get notifApplicationRefused;

  /// No description provided for @ruleLimitReached.
  ///
  /// In aeb, this message translates to:
  /// **'Wselt lel 7add. Na77i 7aja 9bal ma tzid.'**
  String get ruleLimitReached;

  /// No description provided for @follow.
  ///
  /// In aeb, this message translates to:
  /// **'Tba3'**
  String get follow;

  /// No description provided for @unfollow.
  ///
  /// In aeb, this message translates to:
  /// **'Tba3t'**
  String get unfollow;

  /// No description provided for @followerCount.
  ///
  /// In aeb, this message translates to:
  /// **'{count} yetba3ou'**
  String followerCount(String count);

  /// No description provided for @shareShop.
  ///
  /// In aeb, this message translates to:
  /// **'Partagi el boutique'**
  String get shareShop;

  /// No description provided for @shareLive.
  ///
  /// In aeb, this message translates to:
  /// **'Partagi el live'**
  String get shareLive;

  /// No description provided for @shareShopText.
  ///
  /// In aeb, this message translates to:
  /// **'Chouf el boutique {name} 3la FripiLive: {link}'**
  String shareShopText(String name, String link);

  /// No description provided for @shareLiveText.
  ///
  /// In aeb, this message translates to:
  /// **'Live {title} 3la FripiLive: {link}'**
  String shareLiveText(String title, String link);

  /// No description provided for @bookmark.
  ///
  /// In aeb, this message translates to:
  /// **'Sajjel'**
  String get bookmark;

  /// No description provided for @unbookmark.
  ///
  /// In aeb, this message translates to:
  /// **'Msajjel'**
  String get unbookmark;

  /// No description provided for @followingLiveNow.
  ///
  /// In aeb, this message translates to:
  /// **'Live tawa'**
  String get followingLiveNow;

  /// No description provided for @followingUpcoming.
  ///
  /// In aeb, this message translates to:
  /// **'Jeyin'**
  String get followingUpcoming;

  /// No description provided for @followingBookmarkedItems.
  ///
  /// In aeb, this message translates to:
  /// **'Produits msajlin'**
  String get followingBookmarkedItems;

  /// No description provided for @followingBookmarkedLives.
  ///
  /// In aeb, this message translates to:
  /// **'Lives msajlin'**
  String get followingBookmarkedLives;

  /// No description provided for @followingSavedSearches.
  ///
  /// In aeb, this message translates to:
  /// **'Recherches msajlin'**
  String get followingSavedSearches;

  /// No description provided for @followingNothingYet.
  ///
  /// In aeb, this message translates to:
  /// **'Taba3 vendeurs, sajel produits w lives, w yodhhrou lehna.'**
  String get followingNothingYet;

  /// No description provided for @saveSearch.
  ///
  /// In aeb, this message translates to:
  /// **'Sajel el recherche'**
  String get saveSearch;

  /// No description provided for @saveSearchName.
  ///
  /// In aeb, this message translates to:
  /// **'Esm el recherche'**
  String get saveSearchName;

  /// No description provided for @saveSearchDone.
  ///
  /// In aeb, this message translates to:
  /// **'Tsajlet'**
  String get saveSearchDone;

  /// No description provided for @deleteSavedSearch.
  ///
  /// In aeb, this message translates to:
  /// **'Afsa5'**
  String get deleteSavedSearch;

  /// No description provided for @ruleAlreadyReviewed.
  ///
  /// In aeb, this message translates to:
  /// **'3titou ra2yek 3al commande hedhi 9bal'**
  String get ruleAlreadyReviewed;

  /// No description provided for @ruleInvalidReview.
  ///
  /// In aeb, this message translates to:
  /// **'Thabbet: najmet men 1 l 5, 1000 7arf w 3 tsawer akther 7aja'**
  String get ruleInvalidReview;

  /// No description provided for @notifReviewReceived.
  ///
  /// In aeb, this message translates to:
  /// **'Ta9yim jdid {stars}★ 3la commande {number}'**
  String notifReviewReceived(String stars, String number);

  /// No description provided for @reviewsTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Ta9yimet'**
  String get reviewsTitle;

  /// No description provided for @reviewNone.
  ///
  /// In aeb, this message translates to:
  /// **'Famech ta9yimet'**
  String get reviewNone;

  /// No description provided for @reviewAverage.
  ///
  /// In aeb, this message translates to:
  /// **'{average} ({count} avis)'**
  String reviewAverage(String average, String count);

  /// No description provided for @reviewVerifiedBuyer.
  ///
  /// In aeb, this message translates to:
  /// **'{name} · chrat w wsoltlou'**
  String reviewVerifiedBuyer(String name);

  /// No description provided for @reviewSellerReply.
  ///
  /// In aeb, this message translates to:
  /// **'Jweb el vendeur: {reply}'**
  String reviewSellerReply(String reply);

  /// No description provided for @reviewReply.
  ///
  /// In aeb, this message translates to:
  /// **'Jaweb'**
  String get reviewReply;

  /// No description provided for @reviewReplyDone.
  ///
  /// In aeb, this message translates to:
  /// **'Jawebek teb3ath'**
  String get reviewReplyDone;

  /// No description provided for @reviewReport.
  ///
  /// In aeb, this message translates to:
  /// **'Signali'**
  String get reviewReport;

  /// No description provided for @reviewReportDone.
  ///
  /// In aeb, this message translates to:
  /// **'Wsel lel equipe, ychoufouh'**
  String get reviewReportDone;

  /// No description provided for @reviewWrite.
  ///
  /// In aeb, this message translates to:
  /// **'9ayyem el commande'**
  String get reviewWrite;

  /// No description provided for @reviewMine.
  ///
  /// In aeb, this message translates to:
  /// **'Ra2yek'**
  String get reviewMine;

  /// No description provided for @reviewStars.
  ///
  /// In aeb, this message translates to:
  /// **'Njoum (lazem)'**
  String get reviewStars;

  /// No description provided for @reviewQuality.
  ///
  /// In aeb, this message translates to:
  /// **'Qualité el produit'**
  String get reviewQuality;

  /// No description provided for @reviewCommunication.
  ///
  /// In aeb, this message translates to:
  /// **'Ta3amol el vendeur'**
  String get reviewCommunication;

  /// No description provided for @reviewPackaging.
  ///
  /// In aeb, this message translates to:
  /// **'Taghlif'**
  String get reviewPackaging;

  /// No description provided for @reviewAccuracy.
  ///
  /// In aeb, this message translates to:
  /// **'Kima fel description'**
  String get reviewAccuracy;

  /// No description provided for @reviewBody.
  ///
  /// In aeb, this message translates to:
  /// **'Ektib rayek (ikhtiyari)'**
  String get reviewBody;

  /// No description provided for @reviewSend.
  ///
  /// In aeb, this message translates to:
  /// **'Ab3ath'**
  String get reviewSend;

  /// No description provided for @reviewDone.
  ///
  /// In aeb, this message translates to:
  /// **'Ya3tik sa77a 3la ra2yek'**
  String get reviewDone;

  /// No description provided for @homeCategories.
  ///
  /// In aeb, this message translates to:
  /// **'El categories'**
  String get homeCategories;

  /// No description provided for @homePopularSellers.
  ///
  /// In aeb, this message translates to:
  /// **'El bayya3a el ma3roufin'**
  String get homePopularSellers;

  /// No description provided for @homeTrendingSellers.
  ///
  /// In aeb, this message translates to:
  /// **'Tal3in el jem3a hedhi'**
  String get homeTrendingSellers;

  /// No description provided for @homeNewSellers.
  ///
  /// In aeb, this message translates to:
  /// **'Bayya3a jdod'**
  String get homeNewSellers;

  /// No description provided for @filterTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Filtri'**
  String get filterTitle;

  /// No description provided for @filterGovernorate.
  ///
  /// In aeb, this message translates to:
  /// **'Wilayet el bayya3'**
  String get filterGovernorate;

  /// No description provided for @filterAnyGovernorate.
  ///
  /// In aeb, this message translates to:
  /// **'Kol el wilayet'**
  String get filterAnyGovernorate;

  /// No description provided for @filterRating.
  ///
  /// In aeb, this message translates to:
  /// **'Taqyim el bayya3'**
  String get filterRating;

  /// No description provided for @filterAny.
  ///
  /// In aeb, this message translates to:
  /// **'Ay wa7ed'**
  String get filterAny;

  /// No description provided for @filterRatingAtLeast.
  ///
  /// In aeb, this message translates to:
  /// **'{stars}+ ★'**
  String filterRatingAtLeast(String stars);

  /// No description provided for @filterFormat.
  ///
  /// In aeb, this message translates to:
  /// **'Kifech yetba3'**
  String get filterFormat;

  /// No description provided for @filterMinPrice.
  ///
  /// In aeb, this message translates to:
  /// **'Soum men (DT)'**
  String get filterMinPrice;

  /// No description provided for @filterMaxPrice.
  ///
  /// In aeb, this message translates to:
  /// **'Soum ila (DT)'**
  String get filterMaxPrice;

  /// No description provided for @filterClear.
  ///
  /// In aeb, this message translates to:
  /// **'Fassa5 el kol'**
  String get filterClear;

  /// No description provided for @filterApply.
  ///
  /// In aeb, this message translates to:
  /// **'Warri'**
  String get filterApply;

  /// No description provided for @discoveryProducts.
  ///
  /// In aeb, this message translates to:
  /// **'Produits'**
  String get discoveryProducts;

  /// No description provided for @filterRemove.
  ///
  /// In aeb, this message translates to:
  /// **'Na77i el filtre'**
  String get filterRemove;

  /// No description provided for @reasonFollowed.
  ///
  /// In aeb, this message translates to:
  /// **'Baye3 taba3 fih'**
  String get reasonFollowed;

  /// No description provided for @reasonInterest.
  ///
  /// In aeb, this message translates to:
  /// **'Kif el 7wayej elli t7ebhom'**
  String get reasonInterest;

  /// No description provided for @reasonSimilar.
  ///
  /// In aeb, this message translates to:
  /// **'Kif el bayya3a elli taba3 fehom '**
  String get reasonSimilar;

  /// No description provided for @reasonNewSeller.
  ///
  /// In aeb, this message translates to:
  /// **'Baye3 jdid'**
  String get reasonNewSeller;

  /// No description provided for @performanceTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Tartibek fel app'**
  String get performanceTitle;

  /// No description provided for @performanceScore.
  ///
  /// In aeb, this message translates to:
  /// **'{score} / 100'**
  String performanceScore(String score);

  /// No description provided for @performanceHint.
  ///
  /// In aeb, this message translates to:
  /// **'Mebni 3al ta9yim, el livraison, el annulations, el chikayet w el followers fi 90 youm lekhrin.'**
  String get performanceHint;

  /// No description provided for @performanceRating.
  ///
  /// In aeb, this message translates to:
  /// **'Taqyim'**
  String get performanceRating;

  /// No description provided for @performanceRatingFew.
  ///
  /// In aeb, this message translates to:
  /// **'Mazel (lazem 3 avis)'**
  String get performanceRatingFew;

  /// No description provided for @performanceDelivery.
  ///
  /// In aeb, this message translates to:
  /// **'Livraison nej7a'**
  String get performanceDelivery;

  /// No description provided for @performanceCancels.
  ///
  /// In aeb, this message translates to:
  /// **'Annulations mta3ek'**
  String get performanceCancels;

  /// No description provided for @performanceComplaints.
  ///
  /// In aeb, this message translates to:
  /// **'Chikayet m9boula'**
  String get performanceComplaints;

  /// No description provided for @performanceFollowers.
  ///
  /// In aeb, this message translates to:
  /// **'Followers'**
  String get performanceFollowers;

  /// No description provided for @ruleBlocked.
  ///
  /// In aeb, this message translates to:
  /// **'Ma tnajjemch tab3ath: famma blocage binkom'**
  String get ruleBlocked;

  /// No description provided for @ruleInvalidMessage.
  ///
  /// In aeb, this message translates to:
  /// **'El message lazem bin 1 w 1000 7arf'**
  String get ruleInvalidMessage;

  /// No description provided for @messagesTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Messages'**
  String get messagesTitle;

  /// No description provided for @messagesEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Mafamma 7atta conversation'**
  String get messagesEmpty;

  /// No description provided for @messagesUnread.
  ///
  /// In aeb, this message translates to:
  /// **'{count} jdod'**
  String messagesUnread(String count);

  /// No description provided for @messageHint.
  ///
  /// In aeb, this message translates to:
  /// **'Ekteb message...'**
  String get messageHint;

  /// No description provided for @messageSend.
  ///
  /// In aeb, this message translates to:
  /// **'Ab3ath'**
  String get messageSend;

  /// No description provided for @messageSeller.
  ///
  /// In aeb, this message translates to:
  /// **'Ab3ath message'**
  String get messageSeller;

  /// No description provided for @messageBuyer.
  ///
  /// In aeb, this message translates to:
  /// **'Ab3ath lel client'**
  String get messageBuyer;

  /// No description provided for @messageAttachItem.
  ///
  /// In aeb, this message translates to:
  /// **'Zid produit'**
  String get messageAttachItem;

  /// No description provided for @messagePickItem.
  ///
  /// In aeb, this message translates to:
  /// **'A5tar produit'**
  String get messagePickItem;

  /// No description provided for @messageAboutOrder.
  ///
  /// In aeb, this message translates to:
  /// **'3la el commande #{number}'**
  String messageAboutOrder(String number);

  /// No description provided for @messageBlock.
  ///
  /// In aeb, this message translates to:
  /// **'Bloqui'**
  String get messageBlock;

  /// No description provided for @messageUnblock.
  ///
  /// In aeb, this message translates to:
  /// **'Na77i el blocage'**
  String get messageUnblock;

  /// No description provided for @messageBlockedBanner.
  ///
  /// In aeb, this message translates to:
  /// **'Bloquit el 3abd hedha. Ma ynajjemch yab3athlek.'**
  String get messageBlockedBanner;

  /// No description provided for @messageReport.
  ///
  /// In aeb, this message translates to:
  /// **'Signali'**
  String get messageReport;

  /// No description provided for @messageReportDone.
  ///
  /// In aeb, this message translates to:
  /// **'Wsel el signalement, merci'**
  String get messageReportDone;

  /// No description provided for @messageNoReply.
  ///
  /// In aeb, this message translates to:
  /// **'El bayya3 ynajjem yjewbek ken bdit inti wela 3andkom commande'**
  String get messageNoReply;

  /// No description provided for @notificationGroupMessages.
  ///
  /// In aeb, this message translates to:
  /// **'Messages'**
  String get notificationGroupMessages;

  /// No description provided for @notifMessage.
  ///
  /// In aeb, this message translates to:
  /// **'{name}: {preview}'**
  String notifMessage(String name, String preview);

  /// No description provided for @ruleInvalidFlashSale.
  ///
  /// In aeb, this message translates to:
  /// **'El ta5fidh, el kammiya w el wa9t lazem ykounou s7a7'**
  String get ruleInvalidFlashSale;

  /// No description provided for @ruleFlashSaleRunning.
  ///
  /// In aeb, this message translates to:
  /// **'Famma ta5fidh sari3 deja fel live hedha'**
  String get ruleFlashSaleRunning;

  /// No description provided for @flashSaleStart.
  ///
  /// In aeb, this message translates to:
  /// **'Ebda ta5fidh sari3'**
  String get flashSaleStart;

  /// No description provided for @flashKindPercent.
  ///
  /// In aeb, this message translates to:
  /// **'Pourcentage'**
  String get flashKindPercent;

  /// No description provided for @flashKindAmount.
  ///
  /// In aeb, this message translates to:
  /// **'Montant (DT)'**
  String get flashKindAmount;

  /// No description provided for @flashValuePercent.
  ///
  /// In aeb, this message translates to:
  /// **'9addech % tna9es'**
  String get flashValuePercent;

  /// No description provided for @flashValueAmount.
  ///
  /// In aeb, this message translates to:
  /// **'9addech tna9es (DT)'**
  String get flashValueAmount;

  /// No description provided for @flashQuantity.
  ///
  /// In aeb, this message translates to:
  /// **'9addech men 9it3a bel soum hedha'**
  String get flashQuantity;

  /// No description provided for @flashDuration.
  ///
  /// In aeb, this message translates to:
  /// **'El wa9t'**
  String get flashDuration;

  /// No description provided for @flashMinutes.
  ///
  /// In aeb, this message translates to:
  /// **'{count} d9i9a'**
  String flashMinutes(int count);

  /// No description provided for @flashPreview.
  ///
  /// In aeb, this message translates to:
  /// **'Soum jdid: {price}'**
  String flashPreview(String price);

  /// No description provided for @flashSaleGo.
  ///
  /// In aeb, this message translates to:
  /// **'Ebda'**
  String get flashSaleGo;

  /// No description provided for @flashSaleEnd.
  ///
  /// In aeb, this message translates to:
  /// **'Wa9ef'**
  String get flashSaleEnd;

  /// No description provided for @flashSaleTitle.
  ///
  /// In aeb, this message translates to:
  /// **'ta5fidh sari3: {title}'**
  String flashSaleTitle(String title);

  /// No description provided for @flashLeft.
  ///
  /// In aeb, this message translates to:
  /// **'{count} ba9in bel soum hedha'**
  String flashLeft(int count);

  /// No description provided for @flashOff.
  ///
  /// In aeb, this message translates to:
  /// **'-{percent}%'**
  String flashOff(int percent);

  /// No description provided for @ruleInvalidCoupon.
  ///
  /// In aeb, this message translates to:
  /// **'El code, el ta5fidh wala el modda moch s7a7'**
  String get ruleInvalidCoupon;

  /// No description provided for @ruleCouponCodeTaken.
  ///
  /// In aeb, this message translates to:
  /// **'El code hedha 3andek deja'**
  String get ruleCouponCodeTaken;

  /// No description provided for @ruleCouponNotValid.
  ///
  /// In aeb, this message translates to:
  /// **'El code hedha moch s7i7 wala wfé'**
  String get ruleCouponNotValid;

  /// No description provided for @ruleCouponMinimum.
  ///
  /// In aeb, this message translates to:
  /// **'El commande ta7t el minimum mta3 el code'**
  String get ruleCouponMinimum;

  /// No description provided for @ruleCouponUsedUp.
  ///
  /// In aeb, this message translates to:
  /// **'El code hedha ma3adch yesta3mel'**
  String get ruleCouponUsedUp;

  /// No description provided for @ruleCouponFollowersOnly.
  ///
  /// In aeb, this message translates to:
  /// **'El code hedha ken lel nes elli taba3 fel boutique'**
  String get ruleCouponFollowersOnly;

  /// No description provided for @couponsTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Codes promo'**
  String get couponsTitle;

  /// No description provided for @couponsEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Ma3andekch codes promo. A3mel wa7ed lel clients mte3ek.'**
  String get couponsEmpty;

  /// No description provided for @couponNew.
  ///
  /// In aeb, this message translates to:
  /// **'Code jdid'**
  String get couponNew;

  /// No description provided for @couponCodeLabel.
  ///
  /// In aeb, this message translates to:
  /// **'El code (3 l 20 7arf wala ra9m)'**
  String get couponCodeLabel;

  /// No description provided for @couponMinLabel.
  ///
  /// In aeb, this message translates to:
  /// **'Minimum mta3 el commande (DT, ikhtiyari)'**
  String get couponMinLabel;

  /// No description provided for @couponMaxUsesLabel.
  ///
  /// In aeb, this message translates to:
  /// **'9addech men marra tosta3mel(ikhtiyari)'**
  String get couponMaxUsesLabel;

  /// No description provided for @couponDaysLabel.
  ///
  /// In aeb, this message translates to:
  /// **'Modet sala7eya'**
  String get couponDaysLabel;

  /// No description provided for @couponDays.
  ///
  /// In aeb, this message translates to:
  /// **'{count} youm'**
  String couponDays(int count);

  /// No description provided for @couponOnce.
  ///
  /// In aeb, this message translates to:
  /// **'Marra wa7da l kol client'**
  String get couponOnce;

  /// No description provided for @couponFollowers.
  ///
  /// In aeb, this message translates to:
  /// **'Ken lel nes elli taba3 faya'**
  String get couponFollowers;

  /// No description provided for @couponCreate.
  ///
  /// In aeb, this message translates to:
  /// **'A3mel el code'**
  String get couponCreate;

  /// No description provided for @couponUses.
  ///
  /// In aeb, this message translates to:
  /// **'Testa3mel {count} marrat'**
  String couponUses(int count);

  /// No description provided for @couponUsesOf.
  ///
  /// In aeb, this message translates to:
  /// **'Testa3mel {count}/{max} marrat'**
  String couponUsesOf(int count, int max);

  /// No description provided for @couponExpires.
  ///
  /// In aeb, this message translates to:
  /// **'Youfa {date}'**
  String couponExpires(String date);

  /// No description provided for @couponOff.
  ///
  /// In aeb, this message translates to:
  /// **'Wfé wala msakker'**
  String get couponOff;

  /// No description provided for @couponMinShort.
  ///
  /// In aeb, this message translates to:
  /// **'Min {amount}'**
  String couponMinShort(String amount);

  /// No description provided for @couponFollowersShort.
  ///
  /// In aeb, this message translates to:
  /// **'Ken lel followers '**
  String get couponFollowersShort;

  /// No description provided for @checkoutCouponLabel.
  ///
  /// In aeb, this message translates to:
  /// **'Code promo'**
  String get checkoutCouponLabel;

  /// No description provided for @checkoutCouponApply.
  ///
  /// In aeb, this message translates to:
  /// **'Tabba9'**
  String get checkoutCouponApply;

  /// No description provided for @checkoutCouponRemove.
  ///
  /// In aeb, this message translates to:
  /// **'Na7i el code'**
  String get checkoutCouponRemove;

  /// No description provided for @orderDiscount.
  ///
  /// In aeb, this message translates to:
  /// **'Ta5fidh ({code})'**
  String orderDiscount(String code);

  /// No description provided for @ruleInvalidOffer.
  ///
  /// In aeb, this message translates to:
  /// **'Essoum lazem ykoun men nos soum el 7aja w a9al menou'**
  String get ruleInvalidOffer;

  /// No description provided for @ruleOfferClosed.
  ///
  /// In aeb, this message translates to:
  /// **'El offre hedhi wfét wala jéha jweb'**
  String get ruleOfferClosed;

  /// No description provided for @ruleOfferAlreadyOpen.
  ///
  /// In aeb, this message translates to:
  /// **'3andek deja offre 3al 7aja hedhi'**
  String get ruleOfferAlreadyOpen;

  /// No description provided for @offerMake.
  ///
  /// In aeb, this message translates to:
  /// **'A3ti soumek'**
  String get offerMake;

  /// No description provided for @offerRegular.
  ///
  /// In aeb, this message translates to:
  /// **'Soumha: {price}'**
  String offerRegular(String price);

  /// No description provided for @offerRange.
  ///
  /// In aeb, this message translates to:
  /// **'Bin {min} w a9al men {price}'**
  String offerRange(String min, String price);

  /// No description provided for @offerTheirs.
  ///
  /// In aeb, this message translates to:
  /// **'Offre mta3ou: {amount}'**
  String offerTheirs(String amount);

  /// No description provided for @offerAmountLabel.
  ///
  /// In aeb, this message translates to:
  /// **'Es-soum (DT)'**
  String get offerAmountLabel;

  /// No description provided for @offerSend.
  ///
  /// In aeb, this message translates to:
  /// **'Ab3ath'**
  String get offerSend;

  /// No description provided for @offerSent.
  ///
  /// In aeb, this message translates to:
  /// **'Offre tba3thet lel baye3'**
  String get offerSent;

  /// No description provided for @offerPending.
  ///
  /// In aeb, this message translates to:
  /// **'Offre {amount} · testanna fil baye3'**
  String offerPending(String amount);

  /// No description provided for @offerCountered.
  ///
  /// In aeb, this message translates to:
  /// **'El baye3 y9ollek {amount}'**
  String offerCountered(String amount);

  /// No description provided for @offerWithdraw.
  ///
  /// In aeb, this message translates to:
  /// **'Na77i'**
  String get offerWithdraw;

  /// No description provided for @offerAccept.
  ///
  /// In aeb, this message translates to:
  /// **'9bel'**
  String get offerAccept;

  /// No description provided for @offerReject.
  ///
  /// In aeb, this message translates to:
  /// **'Rfadh'**
  String get offerReject;

  /// No description provided for @offerCounter.
  ///
  /// In aeb, this message translates to:
  /// **'A3ti soum e5er'**
  String get offerCounter;

  /// No description provided for @offerCounterTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Soum e5er'**
  String get offerCounterTitle;

  /// No description provided for @offerAccepted.
  ///
  /// In aeb, this message translates to:
  /// **'Tfehmtou! El 7aja m7jouza b {amount}'**
  String offerAccepted(String amount);

  /// No description provided for @sellerOffersTab.
  ///
  /// In aeb, this message translates to:
  /// **'Offres'**
  String get sellerOffersTab;

  /// No description provided for @sellerOffersEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Ma famma 7atta offre'**
  String get sellerOffersEmpty;

  /// No description provided for @sellerOfferLine.
  ///
  /// In aeb, this message translates to:
  /// **'{name} y9ollek {amount} (soumha {price})'**
  String sellerOfferLine(String name, String amount, String price);

  /// No description provided for @sellerOfferCountered.
  ///
  /// In aeb, this message translates to:
  /// **'{name}: 9otlou {amount}, testanna fih'**
  String sellerOfferCountered(String name, String amount);

  /// No description provided for @notifOfferReceived.
  ///
  /// In aeb, this message translates to:
  /// **'Offre jdida {amount} 3la {title}'**
  String notifOfferReceived(String amount, String title);

  /// No description provided for @notifOfferCountered.
  ///
  /// In aeb, this message translates to:
  /// **'El bayya3 y9ollek {amount} 3la {title}'**
  String notifOfferCountered(String amount, String title);

  /// No description provided for @notifOfferAccepted.
  ///
  /// In aeb, this message translates to:
  /// **'Offre ma9boula: {title} b {amount}'**
  String notifOfferAccepted(String title, String amount);

  /// No description provided for @notifOfferRejected.
  ///
  /// In aeb, this message translates to:
  /// **'Offre marfoudha: {title}'**
  String notifOfferRejected(String title);

  /// No description provided for @ruleCouponReturningOnly.
  ///
  /// In aeb, this message translates to:
  /// **'El code hedha ken lel nes elli 3andhom commande wfet m3a el boutique'**
  String get ruleCouponReturningOnly;

  /// No description provided for @ruleInvalidLoyalty.
  ///
  /// In aeb, this message translates to:
  /// **'Thabbet fil 3adad, fil ta5fidh w fil modda'**
  String get ruleInvalidLoyalty;

  /// No description provided for @couponReturning.
  ///
  /// In aeb, this message translates to:
  /// **'Ken lel clients elli rj3ou'**
  String get couponReturning;

  /// No description provided for @couponReturningShort.
  ///
  /// In aeb, this message translates to:
  /// **'Clients fidèles'**
  String get couponReturningShort;

  /// No description provided for @loyaltyTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Points w badges'**
  String get loyaltyTitle;

  /// No description provided for @loyaltyPoints.
  ///
  /// In aeb, this message translates to:
  /// **'{count} points'**
  String loyaltyPoints(int count);

  /// No description provided for @loyaltyNext.
  ///
  /// In aeb, this message translates to:
  /// **'Mazelek {missing} points 3al badge {badge}'**
  String loyaltyNext(int missing, String badge);

  /// No description provided for @loyaltyNotMoney.
  ///
  /// In aeb, this message translates to:
  /// **'El points cadeaux bark: ma yetbadlouch b flous w ma yetna9lou l 7add.'**
  String get loyaltyNotMoney;

  /// No description provided for @loyaltyRewards.
  ///
  /// In aeb, this message translates to:
  /// **'Codes cadeaux'**
  String get loyaltyRewards;

  /// No description provided for @loyaltyRewardUsed.
  ///
  /// In aeb, this message translates to:
  /// **'Esta3maltou'**
  String get loyaltyRewardUsed;

  /// No description provided for @loyaltyHistory.
  ///
  /// In aeb, this message translates to:
  /// **'Tarikh el points'**
  String get loyaltyHistory;

  /// No description provided for @loyaltyEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Ma3andek 7atta point. Kol dinar tkhallsou f commande wfét = 1 point.'**
  String get loyaltyEmpty;

  /// No description provided for @loyaltyEarned.
  ///
  /// In aeb, this message translates to:
  /// **'Commande m3a {shop}'**
  String loyaltyEarned(String shop);

  /// No description provided for @loyaltyReversed.
  ///
  /// In aeb, this message translates to:
  /// **'Commande retour'**
  String get loyaltyReversed;

  /// No description provided for @badgeFirstOrder.
  ///
  /// In aeb, this message translates to:
  /// **'Awel commande'**
  String get badgeFirstOrder;

  /// No description provided for @badgeBronze.
  ///
  /// In aeb, this message translates to:
  /// **'Bronze'**
  String get badgeBronze;

  /// No description provided for @badgeSilver.
  ///
  /// In aeb, this message translates to:
  /// **'Argent'**
  String get badgeSilver;

  /// No description provided for @badgeGold.
  ///
  /// In aeb, this message translates to:
  /// **'Or'**
  String get badgeGold;

  /// No description provided for @sellerLoyaltyTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Fidélité'**
  String get sellerLoyaltyTitle;

  /// No description provided for @loyaltyReturningBuyers.
  ///
  /// In aeb, this message translates to:
  /// **'{returning} men {total} clients raj3ou'**
  String loyaltyReturningBuyers(int returning, int total);

  /// No description provided for @loyaltyReturningOrders.
  ///
  /// In aeb, this message translates to:
  /// **'{returning} men {total} commandes jew men clients raj3ou'**
  String loyaltyReturningOrders(int returning, int total);

  /// No description provided for @loyaltyProgramTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Programme fidélité'**
  String get loyaltyProgramTitle;

  /// No description provided for @loyaltyProgramHelp.
  ///
  /// In aeb, this message translates to:
  /// **'Kol ma client ykammel 3adad men el commandes m3ak, ya5ou code cadeau lih wa7dou.'**
  String get loyaltyProgramHelp;

  /// No description provided for @loyaltyActive.
  ///
  /// In aeb, this message translates to:
  /// **'Programme ye5dem'**
  String get loyaltyActive;

  /// No description provided for @loyaltyOrdersLabel.
  ///
  /// In aeb, this message translates to:
  /// **'Kol 9addech men commande'**
  String get loyaltyOrdersLabel;

  /// No description provided for @loyaltySaved.
  ///
  /// In aeb, this message translates to:
  /// **'Tsajjel'**
  String get loyaltySaved;

  /// No description provided for @notifLoyaltyReward.
  ///
  /// In aeb, this message translates to:
  /// **'Cadeau men {shop}: code {code}'**
  String notifLoyaltyReward(String shop, String code);

  /// No description provided for @ruleMuted.
  ///
  /// In aeb, this message translates to:
  /// **'Il baye3 saktek chwaya, ma tnajjemch tekteb tawa'**
  String get ruleMuted;

  /// No description provided for @ruleBlockedWord.
  ///
  /// In aeb, this message translates to:
  /// **'Fama kelma mamnou3a fi commentaire mte3ek'**
  String get ruleBlockedWord;

  /// No description provided for @ruleInvalidBlockedWord.
  ///
  /// In aeb, this message translates to:
  /// **'Kelma wa7da, men 2 l 30 7arf'**
  String get ruleInvalidBlockedWord;

  /// No description provided for @ruleInvalidMute.
  ///
  /// In aeb, this message translates to:
  /// **'Ekhtar 5, 15 wala 60 d9i9a'**
  String get ruleInvalidMute;

  /// No description provided for @ruleVerifiedBuyersOnly.
  ///
  /// In aeb, this message translates to:
  /// **'Hal live lel clients elli wosletlhom commande 9bal bark'**
  String get ruleVerifiedBuyersOnly;

  /// No description provided for @ruleInvalidPoll.
  ///
  /// In aeb, this message translates to:
  /// **'Sou2al w men 2 l 4 ajouba (40 7arf l kol jaweb)'**
  String get ruleInvalidPoll;

  /// No description provided for @rulePollOpen.
  ///
  /// In aeb, this message translates to:
  /// **'Fama istetle3 ma7loul, sakrou 9bal'**
  String get rulePollOpen;

  /// No description provided for @rulePollClosed.
  ///
  /// In aeb, this message translates to:
  /// **'istetle3 tsakkar'**
  String get rulePollClosed;

  /// No description provided for @audienceTab.
  ///
  /// In aeb, this message translates to:
  /// **'Jomhour'**
  String get audienceTab;

  /// No description provided for @viewersTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Elli ytfarrjou ({count})'**
  String viewersTitle(int count);

  /// No description provided for @viewersEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'7atta 7ad ma da5el ltaw'**
  String get viewersEmpty;

  /// No description provided for @viewerVerified.
  ///
  /// In aeb, this message translates to:
  /// **'Mwatha9'**
  String get viewerVerified;

  /// No description provided for @viewerMutedUntil.
  ///
  /// In aeb, this message translates to:
  /// **'Msaktinek 7atta {time}'**
  String viewerMutedUntil(String time);

  /// No description provided for @muteFor.
  ///
  /// In aeb, this message translates to:
  /// **'Saket {minutes} d9aye9'**
  String muteFor(int minutes);

  /// No description provided for @unmuteViewer.
  ///
  /// In aeb, this message translates to:
  /// **'Na77i el taskit'**
  String get unmuteViewer;

  /// No description provided for @blockViewer.
  ///
  /// In aeb, this message translates to:
  /// **'Bloki'**
  String get blockViewer;

  /// No description provided for @viewerBlockedDone.
  ///
  /// In aeb, this message translates to:
  /// **'Tbloka: ma ynajjemch yekteb wala yechri'**
  String get viewerBlockedDone;

  /// No description provided for @verifiedOnlyTitle.
  ///
  /// In aeb, this message translates to:
  /// **'El chra lel clients el mwath9in bark'**
  String get verifiedOnlyTitle;

  /// No description provided for @verifiedOnlySubtitle.
  ///
  /// In aeb, this message translates to:
  /// **'Elli wosletlhom commande 9bal'**
  String get verifiedOnlySubtitle;

  /// No description provided for @blockedWordsButton.
  ///
  /// In aeb, this message translates to:
  /// **'Klem mamnou3'**
  String get blockedWordsButton;

  /// No description provided for @blockedWordsTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Klem mamnou3 fil chat'**
  String get blockedWordsTitle;

  /// No description provided for @blockedWordHint.
  ///
  /// In aeb, this message translates to:
  /// **'Kelma'**
  String get blockedWordHint;

  /// No description provided for @blockedWordAdd.
  ///
  /// In aeb, this message translates to:
  /// **'Zid'**
  String get blockedWordAdd;

  /// No description provided for @blockedWordsEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Ma famma 7atta kelma'**
  String get blockedWordsEmpty;

  /// No description provided for @newPollButton.
  ///
  /// In aeb, this message translates to:
  /// **'Istetle3 jdid'**
  String get newPollButton;

  /// No description provided for @pollQuestionLabel.
  ///
  /// In aeb, this message translates to:
  /// **'Esou2al'**
  String get pollQuestionLabel;

  /// No description provided for @pollOptionLabel.
  ///
  /// In aeb, this message translates to:
  /// **'Jaweb {n}'**
  String pollOptionLabel(int n);

  /// No description provided for @pollAddOption.
  ///
  /// In aeb, this message translates to:
  /// **'Zid jeweb'**
  String get pollAddOption;

  /// No description provided for @pollStart.
  ///
  /// In aeb, this message translates to:
  /// **'Ab3ath'**
  String get pollStart;

  /// No description provided for @pollClose.
  ///
  /// In aeb, this message translates to:
  /// **'Sakker'**
  String get pollClose;

  /// No description provided for @pollVotes.
  ///
  /// In aeb, this message translates to:
  /// **'{count} vote'**
  String pollVotes(int count);

  /// No description provided for @pollClosedLabel.
  ///
  /// In aeb, this message translates to:
  /// **'Tsakkar'**
  String get pollClosedLabel;

  /// No description provided for @chatFilterAll.
  ///
  /// In aeb, this message translates to:
  /// **'Kol chay'**
  String get chatFilterAll;

  /// No description provided for @chatFilterQuestions.
  ///
  /// In aeb, this message translates to:
  /// **'As2la'**
  String get chatFilterQuestions;

  /// No description provided for @chatFilterBuyers.
  ///
  /// In aeb, this message translates to:
  /// **'Elli chraw'**
  String get chatFilterBuyers;

  /// No description provided for @hideMessage.
  ///
  /// In aeb, this message translates to:
  /// **'Khabbi'**
  String get hideMessage;

  /// No description provided for @showMessage.
  ///
  /// In aeb, this message translates to:
  /// **'Warri'**
  String get showMessage;

  /// No description provided for @hiddenLabel.
  ///
  /// In aeb, this message translates to:
  /// **'makhfi'**
  String get hiddenLabel;

  /// No description provided for @mutedNotice.
  ///
  /// In aeb, this message translates to:
  /// **'El bayya3 saktek 7atta {time}'**
  String mutedNotice(String time);

  /// No description provided for @verifiedOnlyNotice.
  ///
  /// In aeb, this message translates to:
  /// **'El chra lel clients elli wosletlhom commande 9bal'**
  String get verifiedOnlyNotice;

  /// No description provided for @statsTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Ar9am el live'**
  String get statsTitle;

  /// No description provided for @openLiveStats.
  ///
  /// In aeb, this message translates to:
  /// **'Ar9am'**
  String get openLiveStats;

  /// No description provided for @statsViewers.
  ///
  /// In aeb, this message translates to:
  /// **'Ytfarrjou tawa'**
  String get statsViewers;

  /// No description provided for @statsDuration.
  ///
  /// In aeb, this message translates to:
  /// **'9adech 3add'**
  String get statsDuration;

  /// No description provided for @statsProducts.
  ///
  /// In aeb, this message translates to:
  /// **'Produits mobe3'**
  String get statsProducts;

  /// No description provided for @statsActiveOrders.
  ///
  /// In aeb, this message translates to:
  /// **'Commandes mazelou mechyin'**
  String get statsActiveOrders;

  /// No description provided for @statsGross.
  ///
  /// In aeb, this message translates to:
  /// **'9imet el commandes (ta9diri)'**
  String get statsGross;

  /// No description provided for @statsAuction.
  ///
  /// In aeb, this message translates to:
  /// **'Men el mazadet (ta9diri)'**
  String get statsAuction;

  /// No description provided for @statsFixed.
  ///
  /// In aeb, this message translates to:
  /// **'Men Buy now (ta9diri)'**
  String get statsFixed;

  /// No description provided for @statsNewFollowers.
  ///
  /// In aeb, this message translates to:
  /// **'Followers jdod'**
  String get statsNewFollowers;

  /// No description provided for @statsShares.
  ///
  /// In aeb, this message translates to:
  /// **'Partages'**
  String get statsShares;

  /// No description provided for @statsTopBuyers.
  ///
  /// In aeb, this message translates to:
  /// **'A7sen clients'**
  String get statsTopBuyers;

  /// No description provided for @statsBidders.
  ///
  /// In aeb, this message translates to:
  /// **'Yzaydou tawa'**
  String get statsBidders;

  /// No description provided for @statsStock.
  ///
  /// In aeb, this message translates to:
  /// **'Stock ba9i'**
  String get statsStock;

  /// No description provided for @analyticsTopProducts.
  ///
  /// In aeb, this message translates to:
  /// **'A7sen produits'**
  String get analyticsTopProducts;

  /// No description provided for @analyticsConversion.
  ///
  /// In aeb, this message translates to:
  /// **'Men elli tfarrjou l elli chraw'**
  String get analyticsConversion;

  /// No description provided for @analyticsNewFollowers.
  ///
  /// In aeb, this message translates to:
  /// **'Followers jdod'**
  String get analyticsNewFollowers;

  /// No description provided for @liveConversionShort.
  ///
  /// In aeb, this message translates to:
  /// **'{percent} chraw'**
  String liveConversionShort(String percent);

  /// No description provided for @ruleReservationLimit.
  ///
  /// In aeb, this message translates to:
  /// **'3andek barcha 7ajet mazelt ma tconfirmach. Confirmi commandetek 9bal'**
  String get ruleReservationLimit;

  /// No description provided for @ruleAccountRestricted.
  ///
  /// In aeb, this message translates to:
  /// **'Hesabek mamnou3 mel chari tawa'**
  String get ruleAccountRestricted;

  /// No description provided for @ruleTooManyRequests.
  ///
  /// In aeb, this message translates to:
  /// **'Barcha fard wa9t, stanna chwaya w 3awed'**
  String get ruleTooManyRequests;

  /// No description provided for @ruleInvalidAppeal.
  ///
  /// In aeb, this message translates to:
  /// **'Ekteb mel 10 lel 500 7arf'**
  String get ruleInvalidAppeal;

  /// No description provided for @ruleAppealOpen.
  ///
  /// In aeb, this message translates to:
  /// **'3andek talab mazel ma jewbouch'**
  String get ruleAppealOpen;

  /// No description provided for @trustTile.
  ///
  /// In aeb, this message translates to:
  /// **'Hesabi w chari'**
  String get trustTile;

  /// No description provided for @trustReservations.
  ///
  /// In aeb, this message translates to:
  /// **'{open}/{limit} 7ajet mestanyin confirmation'**
  String trustReservations(int open, int limit);

  /// No description provided for @trustGood.
  ///
  /// In aeb, this message translates to:
  /// **'Hesabek mrigel'**
  String get trustGood;

  /// No description provided for @trustRestricted.
  ///
  /// In aeb, this message translates to:
  /// **'Hesabek m7added: tnajjem ta7jez 7aja 9lila barka 9bal ma tconfirmi'**
  String get trustRestricted;

  /// No description provided for @trustBlocked.
  ///
  /// In aeb, this message translates to:
  /// **'Hesabek mamnou3 mel chari, el mozeyda w el offres'**
  String get trustBlocked;

  /// No description provided for @trustUntil.
  ///
  /// In aeb, this message translates to:
  /// **'7atta {date}'**
  String trustUntil(String date);

  /// No description provided for @trustWhy.
  ///
  /// In aeb, this message translates to:
  /// **'El 7add ytla3 ki el colis yeterfadh wala commande ma tetconfirmach. Confirmi commandetek w 5oudh el colis bech yarja3 el limite'**
  String get trustWhy;

  /// No description provided for @trustAppeal.
  ///
  /// In aeb, this message translates to:
  /// **'Nchouf ghalta? Ab3ath talab'**
  String get trustAppeal;

  /// No description provided for @trustAppealHint.
  ///
  /// In aeb, this message translates to:
  /// **'9olna 3lech t7eb nrajj3ou el limite'**
  String get trustAppealHint;

  /// No description provided for @trustAppealSend.
  ///
  /// In aeb, this message translates to:
  /// **'Ab3ath'**
  String get trustAppealSend;

  /// No description provided for @trustAppealOpen.
  ///
  /// In aeb, this message translates to:
  /// **'Talabek wsel, nraj3ouh fi a9rab wa9t'**
  String get trustAppealOpen;

  /// No description provided for @trustAppealAnswered.
  ///
  /// In aeb, this message translates to:
  /// **'Jewebna 3la talabek'**
  String get trustAppealAnswered;

  /// No description provided for @ruleInvalidAutoBid.
  ///
  /// In aeb, this message translates to:
  /// **'El max lazem bin 0 w 100 000 DT'**
  String get ruleInvalidAutoBid;

  /// No description provided for @autoBidOpen.
  ///
  /// In aeb, this message translates to:
  /// **'Mozeyda auto'**
  String get autoBidOpen;

  /// No description provided for @autoBidTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Mozeyda automatique'**
  String get autoBidTitle;

  /// No description provided for @autoBidHelp.
  ///
  /// In aeb, this message translates to:
  /// **'N7otlek mozeyda bi taref bi taref , 7atta limite max mte3ek. 7add ma ychouf el limite max mte3ek.'**
  String get autoBidHelp;

  /// No description provided for @autoBidMax.
  ///
  /// In aeb, this message translates to:
  /// **'Akther soum (DT)'**
  String get autoBidMax;

  /// No description provided for @autoBidSave.
  ///
  /// In aeb, this message translates to:
  /// **'Sajjel'**
  String get autoBidSave;

  /// No description provided for @autoBidMine.
  ///
  /// In aeb, this message translates to:
  /// **'Auto 7atta {amount}'**
  String autoBidMine(String amount);

  /// No description provided for @autoBidCancel.
  ///
  /// In aeb, this message translates to:
  /// **'Na77i el auto'**
  String get autoBidCancel;

  /// No description provided for @autoBidSaved.
  ///
  /// In aeb, this message translates to:
  /// **'Mozeyda auto msajla'**
  String get autoBidSaved;

  /// No description provided for @autoBidTag.
  ///
  /// In aeb, this message translates to:
  /// **'auto'**
  String get autoBidTag;

  /// No description provided for @rulePreBiddingOff.
  ///
  /// In aeb, this message translates to:
  /// **'El bayya3 ma 7allech el mozeyda 9bal el live 3la el 7aja hedhi'**
  String get rulePreBiddingOff;

  /// No description provided for @preBidOpen.
  ///
  /// In aeb, this message translates to:
  /// **'Mozeyda 9bal'**
  String get preBidOpen;

  /// No description provided for @preBidTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Mozeyda 9bal el live'**
  String get preBidTitle;

  /// No description provided for @preBidHelp.
  ///
  /// In aeb, this message translates to:
  /// **'9oul akther soum t7ebb tod5el bih. Ki tebda el mozeyda, n7otlek mozeyda wa7da 3la wa7da 7atta l max mte3ek. 7add ma ychouf el max mte3ek.'**
  String get preBidHelp;

  /// No description provided for @preBidMine.
  ///
  /// In aeb, this message translates to:
  /// **'Mozeyda 9bal: 7atta {amount}'**
  String preBidMine(String amount);

  /// No description provided for @preBidSaved.
  ///
  /// In aeb, this message translates to:
  /// **'Mozeydtek msajla'**
  String get preBidSaved;

  /// No description provided for @preBidCancel.
  ///
  /// In aeb, this message translates to:
  /// **'Na77i el mozeyda'**
  String get preBidCancel;

  /// No description provided for @preBidToggle.
  ///
  /// In aeb, this message translates to:
  /// **'Mozeyda 9bal el live'**
  String get preBidToggle;

  /// No description provided for @preBidCount.
  ///
  /// In aeb, this message translates to:
  /// **'{count} mzeydin'**
  String preBidCount(int count);

  /// No description provided for @openCamera.
  ///
  /// In aeb, this message translates to:
  /// **'El camera men hna'**
  String get openCamera;

  /// No description provided for @openCameraHelp.
  ///
  /// In aeb, this message translates to:
  /// **'Telifoun hedha ybath el live'**
  String get openCameraHelp;

  /// No description provided for @openControls.
  ///
  /// In aeb, this message translates to:
  /// **'Ta7akom 3an bo3ed'**
  String get openControls;

  /// No description provided for @openControlsHelp.
  ///
  /// In aeb, this message translates to:
  /// **'Telifoun theni: 3aredh montajet w el mazadet w talabiyet bla camera '**
  String get openControlsHelp;

  /// No description provided for @controlsBanner.
  ///
  /// In aeb, this message translates to:
  /// **'Ta7akom 3an bo3ed · el camera fi telifoun e5er'**
  String get controlsBanner;

  /// No description provided for @liveOrdersTab.
  ///
  /// In aeb, this message translates to:
  /// **'Commandes'**
  String get liveOrdersTab;

  /// No description provided for @liveOrdersEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Mazelt ma t3adet 7atta commande fel live hedha'**
  String get liveOrdersEmpty;

  /// No description provided for @checkoutJoinsPackage.
  ///
  /// In aeb, this message translates to:
  /// **'Yemchi m3a {number} fel colis wa7ed: livraison bla flous'**
  String checkoutJoinsPackage(String number);

  /// No description provided for @orderDeliveryInPackage.
  ///
  /// In aeb, this message translates to:
  /// **'Livraison (m3a {number})'**
  String orderDeliveryInPackage(String number);

  /// No description provided for @packageWith.
  ///
  /// In aeb, this message translates to:
  /// **'Colis m3a {number}'**
  String packageWith(String number);

  /// No description provided for @techCheck.
  ///
  /// In aeb, this message translates to:
  /// **'Test 9bal el live'**
  String get techCheck;

  /// No description provided for @checkTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Test 9bal el live'**
  String get checkTitle;

  /// No description provided for @checkFrontCamera.
  ///
  /// In aeb, this message translates to:
  /// **'Camera eli 9odemek'**
  String get checkFrontCamera;

  /// No description provided for @checkBackCamera.
  ///
  /// In aeb, this message translates to:
  /// **'Camera eli lteli'**
  String get checkBackCamera;

  /// No description provided for @checkCamera.
  ///
  /// In aeb, this message translates to:
  /// **'Camera'**
  String get checkCamera;

  /// No description provided for @checkMic.
  ///
  /// In aeb, this message translates to:
  /// **'Micro'**
  String get checkMic;

  /// No description provided for @checkNetwork.
  ///
  /// In aeb, this message translates to:
  /// **'Connexion'**
  String get checkNetwork;

  /// No description provided for @checkProducts.
  ///
  /// In aeb, this message translates to:
  /// **'Produits'**
  String get checkProducts;

  /// No description provided for @checkProductsHelp.
  ///
  /// In aeb, this message translates to:
  /// **'Zid produits lel live walla kammel ma3louméthom'**
  String get checkProductsHelp;

  /// No description provided for @checkQuality.
  ///
  /// In aeb, this message translates to:
  /// **'Qualité: {preset}'**
  String checkQuality(String preset);

  /// No description provided for @checkWeakNetwork.
  ///
  /// In aeb, this message translates to:
  /// **'Connexion dh3ifa: el live ynajjem yo9ef. 9arreb mel wifi walla badel blasa.'**
  String get checkWeakNetwork;

  /// No description provided for @checkNoNetwork.
  ///
  /// In aeb, this message translates to:
  /// **'Ma famech connexion: ma tnajjemch tebda el live.'**
  String get checkNoNetwork;

  /// No description provided for @checkAgain.
  ///
  /// In aeb, this message translates to:
  /// **'3awed el test'**
  String get checkAgain;

  /// No description provided for @checkChecking.
  ///
  /// In aeb, this message translates to:
  /// **'9a3ed ntesti'**
  String get checkChecking;

  /// No description provided for @checkOk.
  ///
  /// In aeb, this message translates to:
  /// **'Behi'**
  String get checkOk;

  /// No description provided for @checkWarning.
  ///
  /// In aeb, this message translates to:
  /// **'rod belek'**
  String get checkWarning;

  /// No description provided for @checkFailed.
  ///
  /// In aeb, this message translates to:
  /// **'Mouch 5adem'**
  String get checkFailed;

  /// No description provided for @checkNoPreview.
  ///
  /// In aeb, this message translates to:
  /// **'Ma famech apercu lel camera'**
  String get checkNoPreview;

  /// No description provided for @rehearsalButton.
  ///
  /// In aeb, this message translates to:
  /// **'tajerba'**
  String get rehearsalButton;

  /// No description provided for @rehearsalTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Tajerba khassa'**
  String get rehearsalTitle;

  /// No description provided for @rehearsalBanner.
  ///
  /// In aeb, this message translates to:
  /// **'Tajerba khassa: 7add ma ychoufek, w el byou3 test barka. 7atta commande ma tet3ada.'**
  String get rehearsalBanner;

  /// No description provided for @rehearsalBuy.
  ///
  /// In aeb, this message translates to:
  /// **'Client tajribi yechri'**
  String get rehearsalBuy;

  /// No description provided for @rehearsalPin.
  ///
  /// In aeb, this message translates to:
  /// **'3arehd'**
  String get rehearsalPin;

  /// No description provided for @rehearsalStartAuction.
  ///
  /// In aeb, this message translates to:
  /// **'Tajrebet mozeyda'**
  String get rehearsalStartAuction;

  /// No description provided for @rehearsalBid.
  ///
  /// In aeb, this message translates to:
  /// **'faux client yjareb yzeyed'**
  String get rehearsalBid;

  /// No description provided for @rehearsalClose.
  ///
  /// In aeb, this message translates to:
  /// **'Sakker'**
  String get rehearsalClose;

  /// No description provided for @rehearsalNoBid.
  ///
  /// In aeb, this message translates to:
  /// **'7atta 7ad ma zed'**
  String get rehearsalNoBid;

  /// No description provided for @rehearsalLeader.
  ///
  /// In aeb, this message translates to:
  /// **'El louwel: {buyer}'**
  String rehearsalLeader(String buyer);

  /// No description provided for @rehearsalSoldTo.
  ///
  /// In aeb, this message translates to:
  /// **'Tba3 l {buyer}'**
  String rehearsalSoldTo(String buyer);

  /// No description provided for @rehearsalUnsold.
  ///
  /// In aeb, this message translates to:
  /// **'Ma tba3ch'**
  String get rehearsalUnsold;

  /// No description provided for @rehearsalBuyer.
  ///
  /// In aeb, this message translates to:
  /// **'Client test {n}'**
  String rehearsalBuyer(int n);

  /// No description provided for @rehearsalSales.
  ///
  /// In aeb, this message translates to:
  /// **'{count} test byou3'**
  String rehearsalSales(int count);

  /// No description provided for @rehearsalEnd.
  ///
  /// In aeb, this message translates to:
  /// **'Kammel el test'**
  String get rehearsalEnd;

  /// No description provided for @liveRepeatWeekly.
  ///
  /// In aeb, this message translates to:
  /// **'Kol jem3a'**
  String get liveRepeatWeekly;

  /// No description provided for @liveRepeatWeeklyHelp.
  ///
  /// In aeb, this message translates to:
  /// **'Ki youfa el live, el live eli ba3dou yetbarmej wa7dou jem3a ba3d, b nafs el produits eli mazelou.'**
  String get liveRepeatWeeklyHelp;

  /// No description provided for @liveWeekly.
  ///
  /// In aeb, this message translates to:
  /// **'Kol jem3a'**
  String get liveWeekly;

  /// No description provided for @liveCancelStopsSeries.
  ///
  /// In aeb, this message translates to:
  /// **'El annulation to9ef el lives mta3 kol jem3a. Bech tfawet jem3a, badel el wa9t 5ir.'**
  String get liveCancelStopsSeries;

  /// No description provided for @interestedCount.
  ///
  /// In aeb, this message translates to:
  /// **'{count} mehtammin (7atouh fel favoris)'**
  String interestedCount(int count);

  /// No description provided for @webSellersOnly.
  ///
  /// In aeb, this message translates to:
  /// **'El site hedha lel bayya3in barka. Bech techri, 7el l\'application FripiLive 3al telifoun.'**
  String get webSellersOnly;

  /// No description provided for @webGoLiveFromPhone.
  ///
  /// In aeb, this message translates to:
  /// **'Ebda el live mel telifoun. Hna tnajjem tetsarref fih ki yabda.'**
  String get webGoLiveFromPhone;

  /// No description provided for @shopDeliveryDays.
  ///
  /// In aeb, this message translates to:
  /// **'Wa9t el livraison'**
  String get shopDeliveryDays;

  /// No description provided for @shopDeliveryDaysHelp.
  ///
  /// In aeb, this message translates to:
  /// **'9addech men nhar tousel el commande l dar el client 3adatan. Yban fil boutique w fil live.'**
  String get shopDeliveryDaysHelp;

  /// No description provided for @shopDeliveryDaysUnset.
  ///
  /// In aeb, this message translates to:
  /// **'Ma 7addedtech'**
  String get shopDeliveryDaysUnset;

  /// No description provided for @deliveryDaysShort.
  ///
  /// In aeb, this message translates to:
  /// **'{count}j'**
  String deliveryDaysShort(int count);

  /// No description provided for @shopDeliveryTime.
  ///
  /// In aeb, this message translates to:
  /// **'Tousel 3adatan fi {count, plural, =1{nhar} other{{count} iyem}}'**
  String shopDeliveryTime(int count);

  /// No description provided for @buyChatHint.
  ///
  /// In aeb, this message translates to:
  /// **'Es2el el boutique 3al produit…'**
  String get buyChatHint;

  /// No description provided for @liveWinnerBought.
  ///
  /// In aeb, this message translates to:
  /// **'chra {code}!'**
  String liveWinnerBought(String code);

  /// No description provided for @liveWinnerAuction.
  ///
  /// In aeb, this message translates to:
  /// **'rba7 el mazed!'**
  String get liveWinnerAuction;

  /// No description provided for @liveLeading.
  ///
  /// In aeb, this message translates to:
  /// **'{name} howa el a3la!'**
  String liveLeading(String name);

  /// No description provided for @liveSoundOn.
  ///
  /// In aeb, this message translates to:
  /// **'Sout'**
  String get liveSoundOn;

  /// No description provided for @liveSoundOff.
  ///
  /// In aeb, this message translates to:
  /// **'Sakket el sout'**
  String get liveSoundOff;

  /// No description provided for @liveSettings.
  ///
  /// In aeb, this message translates to:
  /// **'Réglages'**
  String get liveSettings;

  /// No description provided for @liveShareLabel.
  ///
  /// In aeb, this message translates to:
  /// **'Partagi'**
  String get liveShareLabel;

  /// No description provided for @liveWalletLabel.
  ///
  /// In aeb, this message translates to:
  /// **'Commandeti'**
  String get liveWalletLabel;

  /// No description provided for @liveShopLabel.
  ///
  /// In aeb, this message translates to:
  /// **'Boutique'**
  String get liveShopLabel;

  /// No description provided for @liveWalletTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Commandeti f el live hedha'**
  String get liveWalletTitle;

  /// No description provided for @liveWalletEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Mazelt ma chrit chay f el live hedha. Kol produit tchrih yetzed lel commande.'**
  String get liveWalletEmpty;

  /// No description provided for @liveWalletCash.
  ///
  /// In aeb, this message translates to:
  /// **'El khlas cash ki tousel el commande, mafamech flous fil application.'**
  String get liveWalletCash;

  /// No description provided for @liveMyOrders.
  ///
  /// In aeb, this message translates to:
  /// **'Commandeti el kol'**
  String get liveMyOrders;

  /// No description provided for @liveHideChat.
  ///
  /// In aeb, this message translates to:
  /// **'Khabbi el commentairet'**
  String get liveHideChat;

  /// No description provided for @liveShowChat.
  ///
  /// In aeb, this message translates to:
  /// **'Warri el commentairet'**
  String get liveShowChat;

  /// No description provided for @liveLeave.
  ///
  /// In aeb, this message translates to:
  /// **'Okhrej mel live'**
  String get liveLeave;

  /// No description provided for @liveMaxBid.
  ///
  /// In aeb, this message translates to:
  /// **'Maximum'**
  String get liveMaxBid;

  /// No description provided for @liveBuyAction.
  ///
  /// In aeb, this message translates to:
  /// **'Echri taw · {price}'**
  String liveBuyAction(String price);

  /// No description provided for @liveStockLeft.
  ///
  /// In aeb, this message translates to:
  /// **'Ba9i {count}'**
  String liveStockLeft(int count);

  /// No description provided for @liveDeliveryExtra.
  ///
  /// In aeb, this message translates to:
  /// **'+ livraison'**
  String get liveDeliveryExtra;

  /// No description provided for @liveLike.
  ///
  /// In aeb, this message translates to:
  /// **'3jebni'**
  String get liveLike;

  /// No description provided for @liveMyBidTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Mozeyda mta3ek'**
  String get liveMyBidTitle;

  /// No description provided for @liveWatchToWin.
  ///
  /// In aeb, this message translates to:
  /// **'Etfarej w erba7'**
  String get liveWatchToWin;

  /// No description provided for @liveGiveaway.
  ///
  /// In aeb, this message translates to:
  /// **'Cadeaux'**
  String get liveGiveaway;

  /// No description provided for @liveGiveawayEntries.
  ///
  /// In aeb, this message translates to:
  /// **'{count} msharkin'**
  String liveGiveawayEntries(int count);

  /// No description provided for @liveViewers.
  ///
  /// In aeb, this message translates to:
  /// **'{count} ytfarjou'**
  String liveViewers(int count);

  /// No description provided for @ruleAccountFrozen.
  ///
  /// In aeb, this message translates to:
  /// **'Hesabek mjammed 7atta nchoufouh: el boutique, el lives, el commandet w el messaget yestannew'**
  String get ruleAccountFrozen;

  /// No description provided for @accountSecurityTile.
  ///
  /// In aeb, this message translates to:
  /// **'Amen el hesab'**
  String get accountSecurityTile;

  /// No description provided for @accountSecurityFrozenShort.
  ///
  /// In aeb, this message translates to:
  /// **'Mjammed 7atta nchoufouh'**
  String get accountSecurityFrozenShort;

  /// No description provided for @accountSecurityTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Amen el hesab'**
  String get accountSecurityTitle;

  /// No description provided for @accountSecurityGoogle.
  ///
  /// In aeb, this message translates to:
  /// **'Hesabek mrbout b Google, ma 3andekch mot de passe fi FripiLive. Ken nsit, wala tesra9 , wala tbaddel el telephone: rajja3 hesab Google mta3ek w odkhol mel jdid, tal9a kol chay kima howa.'**
  String get accountSecurityGoogle;

  /// No description provided for @signOutOthers.
  ///
  /// In aeb, this message translates to:
  /// **'Okhrej mel telephonet lo5rin'**
  String get signOutOthers;

  /// No description provided for @signOutOthersHelp.
  ///
  /// In aeb, this message translates to:
  /// **'Ysakker FripiLive fi kol telephone wala navigateur e5er, w hedha yeb9a.'**
  String get signOutOthersHelp;

  /// No description provided for @signOutOthersConfirm.
  ///
  /// In aeb, this message translates to:
  /// **'Nkharjouk men kol telephone e5er?'**
  String get signOutOthersConfirm;

  /// No description provided for @signOutOthersYes.
  ///
  /// In aeb, this message translates to:
  /// **'Ey, okhrej'**
  String get signOutOthersYes;

  /// No description provided for @signOutOthersDone.
  ///
  /// In aeb, this message translates to:
  /// **'Kharrejnek mel telephonet lo5rin.'**
  String get signOutOthersDone;

  /// No description provided for @reportHacked.
  ///
  /// In aeb, this message translates to:
  /// **'Hesabi tesra9'**
  String get reportHacked;

  /// No description provided for @reportHackedHelp.
  ///
  /// In aeb, this message translates to:
  /// **'Njammdou el boutique, el lives w el commandet 7atta nchoufou hesabek b yeddina.'**
  String get reportHackedHelp;

  /// No description provided for @reportHackedTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Hesabek tesra9?'**
  String get reportHackedTitle;

  /// No description provided for @reportHackedBody.
  ///
  /// In aeb, this message translates to:
  /// **'Ki tab3ath:\n• el lives elli yemchiw yetsakkrou\n• el boutique, el commandet el ma7loulin w el messaget yetjammdou\n• nkharjouk men kol telephone e5er\nBa3d nchoufou hesabek b yeddina w nraj3ouhoulek.'**
  String get reportHackedBody;

  /// No description provided for @reportHackedGoogleFirst.
  ///
  /// In aeb, this message translates to:
  /// **'9bal kol chay, amen hesab Google mta3ek (baddel el mot de passe).'**
  String get reportHackedGoogleFirst;

  /// No description provided for @reportHackedNote.
  ///
  /// In aeb, this message translates to:
  /// **'Chnowa sar? (ikhtiyari)'**
  String get reportHackedNote;

  /// No description provided for @reportHackedSend.
  ///
  /// In aeb, this message translates to:
  /// **'Jammed hesabi'**
  String get reportHackedSend;

  /// No description provided for @reportHackedDone.
  ///
  /// In aeb, this message translates to:
  /// **'Jammedna hesabek. Nchoufouh w nraj3ouhlek.'**
  String get reportHackedDone;

  /// No description provided for @accountFrozenBanner.
  ///
  /// In aeb, this message translates to:
  /// **'Hesabek mjammed mel {date}. El boutique, el lives, el commandet el ma7loulin w el messaget yestannew 7atta nchoufouh b yeddina.'**
  String accountFrozenBanner(String date);

  /// No description provided for @accountReleasedNote.
  ///
  /// In aeb, this message translates to:
  /// **'Chofna hsebek w rja3 ye5dem.'**
  String get accountReleasedNote;

  /// Seller notification: a buyer pressed Buy Now and holds the piece.
  ///
  /// In aeb, this message translates to:
  /// **'{name} theb techri {code} {title} b {amount}'**
  String notifBuyRequest(String name, String code, String title, String amount);

  /// Seller notification: a buyer pressed Buy Now after the stock ran out and waits in line.
  ///
  /// In aeb, this message translates to:
  /// **'{name} theb techri {code} {title} b {amount} (fil saf, ra9m {position})'**
  String notifBuyRequestBackup(
    String name,
    String code,
    String title,
    String amount,
    String position,
  );

  /// No description provided for @notifBuyerPhone.
  ///
  /// In aeb, this message translates to:
  /// **'Tel: {phone}'**
  String notifBuyerPhone(String phone);

  /// No description provided for @notifBuyerNoPhone.
  ///
  /// In aeb, this message translates to:
  /// **'Ma 7attech noumrou'**
  String get notifBuyerNoPhone;

  /// No description provided for @openChat.
  ///
  /// In aeb, this message translates to:
  /// **'7al chat'**
  String get openChat;

  /// No description provided for @chatWithBuyer.
  ///
  /// In aeb, this message translates to:
  /// **'A7ki m3a el client'**
  String get chatWithBuyer;

  /// No description provided for @talkToSeller.
  ///
  /// In aeb, this message translates to:
  /// **'A7ki m3a el baye3'**
  String get talkToSeller;

  /// No description provided for @orderSentTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Commande mte3ek tba3thet'**
  String get orderSentTitle;

  /// No description provided for @orderSentBody.
  ///
  /// In aeb, this message translates to:
  /// **'B3athna lel baye3 esmek, adrestek, noumrouk w chnouwa theb techri. Tnajjem t7ki m3ah tawa.'**
  String get orderSentBody;

  /// No description provided for @orderSentLater.
  ///
  /// In aeb, this message translates to:
  /// **'Ba3d'**
  String get orderSentLater;

  /// First message a buyer sends to the seller with their order confirmation.
  ///
  /// In aeb, this message translates to:
  /// **'Salam, confirmit el commande {number}.'**
  String orderMessageIntro(String number);

  /// No description provided for @orderMessageName.
  ///
  /// In aeb, this message translates to:
  /// **'Esmi: {name}'**
  String orderMessageName(String name);

  /// No description provided for @orderMessageAddress.
  ///
  /// In aeb, this message translates to:
  /// **'Adresse: {address}'**
  String orderMessageAddress(String address);

  /// No description provided for @orderMessagePhone.
  ///
  /// In aeb, this message translates to:
  /// **'Tel: {phone}'**
  String orderMessagePhone(String phone);

  /// No description provided for @orderMessageWants.
  ///
  /// In aeb, this message translates to:
  /// **'Nheb nechri:'**
  String get orderMessageWants;

  /// No description provided for @orderMessageLine.
  ///
  /// In aeb, this message translates to:
  /// **'- 9at3a code {code} ({title}) b {price}'**
  String orderMessageLine(String code, String title, String price);

  /// No description provided for @orderMessageMore.
  ///
  /// In aeb, this message translates to:
  /// **'- w {count} 9ta3 okhrin'**
  String orderMessageMore(String count);

  /// No description provided for @orderMessageTotal.
  ///
  /// In aeb, this message translates to:
  /// **'Total: {total} m3a el livraison'**
  String orderMessageTotal(String total);

  /// Under Buy Now: the seller sees the buyer name and phone.
  ///
  /// In aeb, this message translates to:
  /// **'Ki tenzel 3la Echri, el bayya3 ychouf esmek w noumrou tel mte3ek.'**
  String get buyNowPrivacyNote;

  /// Fixed price, every unit held: join the backup line.
  ///
  /// In aeb, this message translates to:
  /// **'Dkhol fel saf · {price}'**
  String buyerJoinLine(String price);

  /// No description provided for @buyerJoinLineHint.
  ///
  /// In aeb, this message translates to:
  /// **'El 9taya3 el kol mahjouzin. Ken wa7ed ma confirmach, tji 3lik.'**
  String get buyerJoinLineHint;

  /// The buyer holds a unit: open their order in this live.
  ///
  /// In aeb, this message translates to:
  /// **'Kammel commande mte3ek'**
  String get buyerHolding;

  /// No description provided for @buyerWaiting.
  ///
  /// In aeb, this message translates to:
  /// **'Rak fel saf, stana dourek'**
  String get buyerWaiting;

  /// No description provided for @buyerSoldOut.
  ///
  /// In aeb, this message translates to:
  /// **'Tba3et'**
  String get buyerSoldOut;

  /// Auction not started, pre-bidding open.
  ///
  /// In aeb, this message translates to:
  /// **'Mozeyda 9bal · men {price}'**
  String buyerPreBid(String price);

  /// No description provided for @buyerPreBidMine.
  ///
  /// In aeb, this message translates to:
  /// **'Mozeydtek: {price} · badel'**
  String buyerPreBidMine(String price);

  /// No description provided for @buyerAuctionSoon.
  ///
  /// In aeb, this message translates to:
  /// **'El mazed mazel ma bdech'**
  String get buyerAuctionSoon;

  /// No description provided for @buyerAuctionOver.
  ///
  /// In aeb, this message translates to:
  /// **'Kmel el mazed, stanna el 9at3a el jeya'**
  String get buyerAuctionOver;

  /// Layout only until the owner legal check (P3-08).
  ///
  /// In aeb, this message translates to:
  /// **'Cadeaux: etfarej w tnajjem terba7'**
  String get buyerGiveaway;

  /// No description provided for @buyerVerifiedOnly.
  ///
  /// In aeb, this message translates to:
  /// **'El chra houni lel clients elli wosletlhom commande 9bal'**
  String get buyerVerifiedOnly;

  /// Selling-type tag on the product on show in the live room.
  ///
  /// In aeb, this message translates to:
  /// **'Soum fix'**
  String get chipFixedPrice;

  /// No description provided for @chipAuction.
  ///
  /// In aeb, this message translates to:
  /// **'Mazed'**
  String get chipAuction;

  /// No description provided for @chipAuctionNow.
  ///
  /// In aeb, this message translates to:
  /// **'Mazed taw'**
  String get chipAuctionNow;

  /// No description provided for @chipAuctionOver.
  ///
  /// In aeb, this message translates to:
  /// **'Mazed kmel'**
  String get chipAuctionOver;

  /// No description provided for @voiceTestTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Test mta3 el sout'**
  String get voiceTestTitle;

  /// No description provided for @voiceFakeEngine.
  ///
  /// In aeb, this message translates to:
  /// **'Hedha test b sout mzayef: el natijet ma yes7ou chay'**
  String get voiceFakeEngine;

  /// No description provided for @voiceModelTitle.
  ///
  /// In aeb, this message translates to:
  /// **'El model mta3 el francais'**
  String get voiceModelTitle;

  /// No description provided for @voiceModelAbout.
  ///
  /// In aeb, this message translates to:
  /// **'Yetnazel marra bark ({size} MB) w yo93od fi telifounek. Lazem {free} MB fer8in.'**
  String voiceModelAbout(String size, String free);

  /// No description provided for @voiceModelDownload.
  ///
  /// In aeb, this message translates to:
  /// **'Nazzel ({size} MB)'**
  String voiceModelDownload(String size);

  /// No description provided for @voiceModelResume.
  ///
  /// In aeb, this message translates to:
  /// **'Kammel el tanzil ({done} men {size} MB)'**
  String voiceModelResume(String done, String size);

  /// No description provided for @voiceModelConfirmTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Tnazzel {size} MB?'**
  String voiceModelConfirmTitle(String size);

  /// No description provided for @voiceModelConfirmBody.
  ///
  /// In aeb, this message translates to:
  /// **'El model yetnazel marra bark, w el sout ma yo5rejch men telifounek.'**
  String get voiceModelConfirmBody;

  /// No description provided for @voiceModelMobileData.
  ///
  /// In aeb, this message translates to:
  /// **'Rak 3al data mta3 el telifoun, mouch wifi: {size} MB bech yetna7aw mel forfait.'**
  String voiceModelMobileData(String size);

  /// No description provided for @voiceModelDownloading.
  ///
  /// In aeb, this message translates to:
  /// **'9a3ed yetnazel: {done} men {size} MB'**
  String voiceModelDownloading(String done, String size);

  /// No description provided for @voiceModelInstalling.
  ///
  /// In aeb, this message translates to:
  /// **'9a3ed nthabtou w n7adhrou fih...'**
  String get voiceModelInstalling;

  /// No description provided for @voiceModelReady.
  ///
  /// In aeb, this message translates to:
  /// **'El model 7adher'**
  String get voiceModelReady;

  /// No description provided for @voiceModelDelete.
  ///
  /// In aeb, this message translates to:
  /// **'Fassakh el model'**
  String get voiceModelDelete;

  /// No description provided for @voiceModelNetwork.
  ///
  /// In aeb, this message translates to:
  /// **'El connexion t9asset. 3awed, w ykammel men win w9ef.'**
  String get voiceModelNetwork;

  /// No description provided for @voiceModelBadFile.
  ///
  /// In aeb, this message translates to:
  /// **'El fichier mouch s7i7, fassa5neh. 3awed nazzlou.'**
  String get voiceModelBadFile;

  /// No description provided for @voiceModelStorage.
  ///
  /// In aeb, this message translates to:
  /// **'Ma najjamnech nsajlouh. Farra8 blasa fel telifoun w 3awed.'**
  String get voiceModelStorage;

  /// No description provided for @voiceMicDenied.
  ///
  /// In aeb, this message translates to:
  /// **'Lazem tkhalli el app testa3mel el micro. 7ellou mel paramètres mta3 el telifoun.'**
  String get voiceMicDenied;

  /// No description provided for @voiceNoSound.
  ///
  /// In aeb, this message translates to:
  /// **'El micro t7al ama ma ja 7atta sout. 3awed, w kan tet3awed 9olna.'**
  String get voiceNoSound;

  /// No description provided for @voiceEngineFailed.
  ///
  /// In aeb, this message translates to:
  /// **'El model wa9ef. 3awed jarreb.'**
  String get voiceEngineFailed;

  /// No description provided for @voiceLiveTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Jarreb el sout'**
  String get voiceLiveTitle;

  /// No description provided for @voiceLiveStart.
  ///
  /// In aeb, this message translates to:
  /// **'Esma3ni'**
  String get voiceLiveStart;

  /// No description provided for @voiceTalkStart.
  ///
  /// In aeb, this message translates to:
  /// **'Klem 3adi (10 d9aye9)'**
  String get voiceTalkStart;

  /// No description provided for @voiceTalkHelp.
  ///
  /// In aeb, this message translates to:
  /// **'E7ki kima fi live 3adi, men 8ir 7atta commande: kol carte tetla3 hia 8alta.'**
  String get voiceTalkHelp;

  /// No description provided for @voiceStop.
  ///
  /// In aeb, this message translates to:
  /// **'Wa9ef'**
  String get voiceStop;

  /// No description provided for @voiceLoading.
  ///
  /// In aeb, this message translates to:
  /// **'9a3ed n7adhrou...'**
  String get voiceLoading;

  /// No description provided for @voiceHeardLabel.
  ///
  /// In aeb, this message translates to:
  /// **'Sma3na: {text}'**
  String voiceHeardLabel(String text);

  /// No description provided for @voiceHeardNothing.
  ///
  /// In aeb, this message translates to:
  /// **'Mazelna ma sma3na chay'**
  String get voiceHeardNothing;

  /// No description provided for @voiceUnderstoodLabel.
  ///
  /// In aeb, this message translates to:
  /// **'Fhemna: {command}'**
  String voiceUnderstoodLabel(String command);

  /// No description provided for @voiceUnclear.
  ///
  /// In aeb, this message translates to:
  /// **'Mouch wadh7a, ma badalna chay'**
  String get voiceUnclear;

  /// No description provided for @voiceNoCommand.
  ///
  /// In aeb, this message translates to:
  /// **'Mahich commande'**
  String get voiceNoCommand;

  /// No description provided for @voiceDelayLabel.
  ///
  /// In aeb, this message translates to:
  /// **'El wa9t: {seconds} s'**
  String voiceDelayLabel(String seconds);

  /// No description provided for @voiceLiveCount.
  ///
  /// In aeb, this message translates to:
  /// **'{time}, {cards} cartes'**
  String voiceLiveCount(String time, String cards);

  /// No description provided for @voiceCameraOn.
  ///
  /// In aeb, this message translates to:
  /// **'7ell el camera m3aha'**
  String get voiceCameraOn;

  /// No description provided for @voicePhraseTitle.
  ///
  /// In aeb, this message translates to:
  /// **'El jomal'**
  String get voicePhraseTitle;

  /// No description provided for @voiceSpeaker.
  ///
  /// In aeb, this message translates to:
  /// **'Sahb el sout: {number}'**
  String voiceSpeaker(String number);

  /// No description provided for @voiceSpeakerPractice.
  ///
  /// In aeb, this message translates to:
  /// **'Tajriba (ma tet7sebch)'**
  String get voiceSpeakerPractice;

  /// No description provided for @voiceSpeakerHelp.
  ///
  /// In aeb, this message translates to:
  /// **'Numro bark, 7atta esm ma yetkteb.'**
  String get voiceSpeakerHelp;

  /// No description provided for @voiceRoundQuiet.
  ///
  /// In aeb, this message translates to:
  /// **'Blasa sekta'**
  String get voiceRoundQuiet;

  /// No description provided for @voiceRoundNoisy.
  ///
  /// In aeb, this message translates to:
  /// **'Fi wost el 7ess'**
  String get voiceRoundNoisy;

  /// No description provided for @voicePhraseCount.
  ///
  /// In aeb, this message translates to:
  /// **'Jomla {number} men {total}'**
  String voicePhraseCount(String number, String total);

  /// No description provided for @voiceCardShowing.
  ///
  /// In aeb, this message translates to:
  /// **'(kaeno famma carte tetla3 taw)'**
  String get voiceCardShowing;

  /// No description provided for @voiceRecord.
  ///
  /// In aeb, this message translates to:
  /// **'Sajjel'**
  String get voiceRecord;

  /// No description provided for @voiceDone.
  ///
  /// In aeb, this message translates to:
  /// **'Kammalt'**
  String get voiceDone;

  /// No description provided for @voiceFinishing.
  ///
  /// In aeb, this message translates to:
  /// **'Os8ot chwaya...'**
  String get voiceFinishing;

  /// No description provided for @voiceRecognizing.
  ///
  /// In aeb, this message translates to:
  /// **'9a3ed na9ra...'**
  String get voiceRecognizing;

  /// No description provided for @voicePrevious.
  ///
  /// In aeb, this message translates to:
  /// **'Elli 9balha'**
  String get voicePrevious;

  /// No description provided for @voiceNext.
  ///
  /// In aeb, this message translates to:
  /// **'Elli ba3dha'**
  String get voiceNext;

  /// No description provided for @voiceScoreCorrect.
  ///
  /// In aeb, this message translates to:
  /// **'S7i7a'**
  String get voiceScoreCorrect;

  /// No description provided for @voiceScoreWrong.
  ///
  /// In aeb, this message translates to:
  /// **'8alta'**
  String get voiceScoreWrong;

  /// No description provided for @voiceScoreMissed.
  ///
  /// In aeb, this message translates to:
  /// **'Ma tfehmetch'**
  String get voiceScoreMissed;

  /// No description provided for @voiceConsentTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Sahb el sout {number} 9bel?'**
  String voiceConsentTitle(String number);

  /// No description provided for @voiceConsentBody.
  ///
  /// In aeb, this message translates to:
  /// **'Es2lou 9bal: sout yetsajjel fel telifoun hedha bark, ma yetb3ath l 7ad, w yetfassakh wa9t el test youfa.'**
  String get voiceConsentBody;

  /// No description provided for @voiceConsentYes.
  ///
  /// In aeb, this message translates to:
  /// **'Ey, 9bel'**
  String get voiceConsentYes;

  /// No description provided for @voiceResultsTitle.
  ///
  /// In aeb, this message translates to:
  /// **'El natija'**
  String get voiceResultsTitle;

  /// No description provided for @voiceResultsEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Mazel ma famma 7atta natija'**
  String get voiceResultsEmpty;

  /// No description provided for @voiceRoundResult.
  ///
  /// In aeb, this message translates to:
  /// **'{round}: {correct} s7a7, {wrong} 8altin, {missed} ma tfehmouch, men {total}'**
  String voiceRoundResult(
    String round,
    String correct,
    String wrong,
    String missed,
    String total,
  );

  /// No description provided for @voiceRoundPercent.
  ///
  /// In aeb, this message translates to:
  /// **'S7a7 {correct}% (lazem {minCorrect}%), 8altin {wrong}% (max {maxWrong}%)'**
  String voiceRoundPercent(
    String correct,
    String minCorrect,
    String wrong,
    String maxWrong,
  );

  /// No description provided for @voiceRoundSpeed.
  ///
  /// In aeb, this message translates to:
  /// **'9 men 10 fi {delay} s (max {maxDelay} s), charge {load} (max {maxLoad}), memoire {memory} MB (max {maxMemory})'**
  String voiceRoundSpeed(
    String delay,
    String maxDelay,
    String load,
    String maxLoad,
    String memory,
    String maxMemory,
  );

  /// No description provided for @voiceSpeakersDone.
  ///
  /// In aeb, this message translates to:
  /// **'Nes kamlou el lista: {count} men {needed}'**
  String voiceSpeakersDone(String count, String needed);

  /// No description provided for @voiceSpeakerResult.
  ///
  /// In aeb, this message translates to:
  /// **'{speaker}: sekta {quiet}, 7ess {noisy}'**
  String voiceSpeakerResult(String speaker, String quiet, String noisy);

  /// No description provided for @voiceFalseCards.
  ///
  /// In aeb, this message translates to:
  /// **'Klem 3adi: {cards} cartes 8altin fi {time}'**
  String voiceFalseCards(String cards, String time);

  /// No description provided for @voiceVerdictNotEnough.
  ///
  /// In aeb, this message translates to:
  /// **'Mazel: lazem {speakers} men nes, kol we7ed ykammel {phrases} jomla fel zouz blays'**
  String voiceVerdictNotEnough(String speakers, String phrases);

  /// No description provided for @voiceVerdictPassed.
  ///
  /// In aeb, this message translates to:
  /// **'Ne7jet el test fel 7ajet elli yetkessou houni'**
  String get voiceVerdictPassed;

  /// No description provided for @voiceVerdictFailed.
  ///
  /// In aeb, this message translates to:
  /// **'Ma ne7jetch el test'**
  String get voiceVerdictFailed;

  /// No description provided for @voiceShareText.
  ///
  /// In aeb, this message translates to:
  /// **'Eb3ath el molakhas'**
  String get voiceShareText;

  /// No description provided for @voiceShareCsv.
  ///
  /// In aeb, this message translates to:
  /// **'Eb3ath CSV'**
  String get voiceShareCsv;

  /// No description provided for @voiceReplayAll.
  ///
  /// In aeb, this message translates to:
  /// **'3awed a9ra el tasjilet'**
  String get voiceReplayAll;

  /// No description provided for @voiceReplaying.
  ///
  /// In aeb, this message translates to:
  /// **'9a3ed n3awdou: {done} men {total}'**
  String voiceReplaying(String done, String total);

  /// No description provided for @voiceDeleteRecordings.
  ///
  /// In aeb, this message translates to:
  /// **'Fassakh el tasjilet el kol'**
  String get voiceDeleteRecordings;

  /// No description provided for @voiceDeleteRecordingsBody.
  ///
  /// In aeb, this message translates to:
  /// **'El aswat yetfas5ou w ma yerj3ouch. El natijet yo93dou.'**
  String get voiceDeleteRecordingsBody;

  /// No description provided for @voiceDeleteSpeaker.
  ///
  /// In aeb, this message translates to:
  /// **'Fassakh kol chay mta3 {number}'**
  String voiceDeleteSpeaker(String number);

  /// No description provided for @voiceDeleteSpeakerBody.
  ///
  /// In aeb, this message translates to:
  /// **'El aswat w el natijet mta3ou yetfas5ou w ma yerj3ouch.'**
  String get voiceDeleteSpeakerBody;

  /// No description provided for @voiceCredits.
  ///
  /// In aeb, this message translates to:
  /// **'sherpa-onnx w vosk-model-small-fr-0.22 (Alpha Cephei), Apache 2.0'**
  String get voiceCredits;

  /// No description provided for @voiceLicences.
  ///
  /// In aeb, this message translates to:
  /// **'El licences'**
  String get voiceLicences;

  /// What the seller says, in French (scope 18.5): do not translate.
  ///
  /// In aeb, this message translates to:
  /// **'code {code}'**
  String voiceSayCode(String code);

  /// What the seller says, in French (scope 18.5): do not translate.
  ///
  /// In aeb, this message translates to:
  /// **'prix {dinars} dinars'**
  String voiceSayPrice(String dinars);

  /// What the seller says, in French (scope 18.5): do not translate.
  ///
  /// In aeb, this message translates to:
  /// **'prix {dinars} dinars {millimes}'**
  String voiceSayPriceMillimes(String dinars, String millimes);

  /// What the seller says, in French (scope 18.5): do not translate.
  ///
  /// In aeb, this message translates to:
  /// **'quantité {quantity}'**
  String voiceSayQuantity(String quantity);

  /// What the seller says, in French (scope 18.5): do not translate.
  ///
  /// In aeb, this message translates to:
  /// **'suivant'**
  String get voiceSayNext;

  /// What the seller says, in French (scope 18.5): do not translate.
  ///
  /// In aeb, this message translates to:
  /// **'annuler'**
  String get voiceSayCancel;

  /// No description provided for @navLive.
  ///
  /// In aeb, this message translates to:
  /// **'Live'**
  String get navLive;

  /// No description provided for @marketMenu.
  ///
  /// In aeb, this message translates to:
  /// **'Menu'**
  String get marketMenu;

  /// No description provided for @marketOptions.
  ///
  /// In aeb, this message translates to:
  /// **'Options'**
  String get marketOptions;

  /// No description provided for @marketShortcuts.
  ///
  /// In aeb, this message translates to:
  /// **'Raccourcis'**
  String get marketShortcuts;

  /// No description provided for @marketSell.
  ///
  /// In aeb, this message translates to:
  /// **'Vendre'**
  String get marketSell;

  /// No description provided for @marketDiscover.
  ///
  /// In aeb, this message translates to:
  /// **'Découvrir'**
  String get marketDiscover;

  /// No description provided for @marketLocal.
  ///
  /// In aeb, this message translates to:
  /// **'Locale'**
  String get marketLocal;

  /// No description provided for @marketMore.
  ///
  /// In aeb, this message translates to:
  /// **'Plus'**
  String get marketMore;

  /// No description provided for @marketBadgeNew.
  ///
  /// In aeb, this message translates to:
  /// **'Annonce jdida'**
  String get marketBadgeNew;

  /// No description provided for @marketBadgeNearby.
  ///
  /// In aeb, this message translates to:
  /// **'9rib mennek'**
  String get marketBadgeNearby;

  /// No description provided for @marketEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Mazel ma famma 7atta produit lehna'**
  String get marketEmpty;

  /// No description provided for @marketPickGovernorate.
  ///
  /// In aeb, this message translates to:
  /// **'Ekhtar el wilaya'**
  String get marketPickGovernorate;

  /// No description provided for @productTitle.
  ///
  /// In aeb, this message translates to:
  /// **'El produit'**
  String get productTitle;

  /// No description provided for @productGone.
  ///
  /// In aeb, this message translates to:
  /// **'El produit hedha ma 3adech mawjoud'**
  String get productGone;

  /// No description provided for @productOnlyInLive.
  ///
  /// In aeb, this message translates to:
  /// **'Techri ken fel live mta3 el bayya3'**
  String get productOnlyInLive;

  /// No description provided for @productDeliveryTo.
  ///
  /// In aeb, this message translates to:
  /// **'Livraison l {governorate}: {fee}'**
  String productDeliveryTo(String governorate, String fee);

  /// No description provided for @productDeliveryFree.
  ///
  /// In aeb, this message translates to:
  /// **'Livraison bilech'**
  String get productDeliveryFree;

  /// No description provided for @profileFollowing.
  ///
  /// In aeb, this message translates to:
  /// **'Suivies'**
  String get profileFollowing;

  /// No description provided for @profileFollowingEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Mazelt ma tab3t 7atta bayya3'**
  String get profileFollowingEmpty;

  /// No description provided for @profileSaved.
  ///
  /// In aeb, this message translates to:
  /// **'El 7ajet el msajlin'**
  String get profileSaved;

  /// No description provided for @productProposePrice.
  ///
  /// In aeb, this message translates to:
  /// **'Proposi soum'**
  String get productProposePrice;

  /// No description provided for @offerCardTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Proposition 3la {title}'**
  String offerCardTitle(String title);

  /// No description provided for @offerCardAmount.
  ///
  /// In aeb, this message translates to:
  /// **'Essoum el mo9tra7: {amount}'**
  String offerCardAmount(String amount);

  /// No description provided for @offerCardWaiting.
  ///
  /// In aeb, this message translates to:
  /// **'Testanna fel jweb'**
  String get offerCardWaiting;

  /// No description provided for @offerCardExpired.
  ///
  /// In aeb, this message translates to:
  /// **'El proposition wfét'**
  String get offerCardExpired;

  /// No description provided for @offerCardRejected.
  ///
  /// In aeb, this message translates to:
  /// **'El proposition marfoudha'**
  String get offerCardRejected;

  /// No description provided for @offerCardWithdrawn.
  ///
  /// In aeb, this message translates to:
  /// **'El proposition tna77at'**
  String get offerCardWithdrawn;

  /// No description provided for @offerFinishOrder.
  ///
  /// In aeb, this message translates to:
  /// **'Kammel el commande'**
  String get offerFinishOrder;

  /// No description provided for @ordersOutsideLive.
  ///
  /// In aeb, this message translates to:
  /// **'Barra mel live'**
  String get ordersOutsideLive;

  /// No description provided for @checkoutPriceChanged.
  ///
  /// In aeb, this message translates to:
  /// **'Essoum tbaddel, el total el jdid {total}. Ken mrigel, akked el commande.'**
  String checkoutPriceChanged(String total);

  /// No description provided for @directFlashSale.
  ///
  /// In aeb, this message translates to:
  /// **'El produit hedha tawa fi ta5fidh sari3 fel live'**
  String get directFlashSale;

  /// No description provided for @directOpenLive.
  ///
  /// In aeb, this message translates to:
  /// **'Chouf el live'**
  String get directOpenLive;

  /// No description provided for @rulePriceChanged.
  ///
  /// In aeb, this message translates to:
  /// **'Essoum tbaddel, chouf el jdid w 3awed'**
  String get rulePriceChanged;

  /// No description provided for @ruleAlreadyOrdered.
  ///
  /// In aeb, this message translates to:
  /// **'3andek deja commande 3al produit hedha, stanna el bayya3 yconfirmiha'**
  String get ruleAlreadyOrdered;

  /// No description provided for @itemStockChanged.
  ///
  /// In aeb, this message translates to:
  /// **'El quantité tbadlet: tawa {stock}. Thabet fiha w 3awed sajjel.'**
  String itemStockChanged(String stock);

  /// No description provided for @priceFrom.
  ///
  /// In aeb, this message translates to:
  /// **'Men {price}'**
  String priceFrom(String price);

  /// Title of the row of products picked from the buyer's searches and views (P4-21)
  ///
  /// In aeb, this message translates to:
  /// **'Lik inti'**
  String get forYouTitle;

  /// No description provided for @forYouHint.
  ///
  /// In aeb, this message translates to:
  /// **'3la 7sab chnouwa tlawwej w chnouwa t7ell'**
  String get forYouHint;

  /// No description provided for @clearHistoryTile.
  ///
  /// In aeb, this message translates to:
  /// **'Fassa5 chnouwa lawwajt w chnouwa 7allit'**
  String get clearHistoryTile;

  /// No description provided for @clearHistoryHint.
  ///
  /// In aeb, this message translates to:
  /// **'Nesta3mlouh bech nekhtarou lik \"Lik inti\"'**
  String get clearHistoryHint;

  /// No description provided for @clearHistoryConfirm.
  ///
  /// In aeb, this message translates to:
  /// **'Tfassa5 kol chay? \"Lik inti\" yebda men jdid.'**
  String get clearHistoryConfirm;

  /// No description provided for @clearHistoryDone.
  ///
  /// In aeb, this message translates to:
  /// **'Tfassa5'**
  String get clearHistoryDone;

  /// No description provided for @miniShopSellTile.
  ///
  /// In aeb, this message translates to:
  /// **'Habat haja lel bi3'**
  String get miniShopSellTile;

  /// Page of the items a buyer who is not a seller puts up for sale (ADR 0022)
  ///
  /// In aeb, this message translates to:
  /// **'Mini boutique'**
  String get miniShopTitle;

  /// No description provided for @miniShopEmpty.
  ///
  /// In aeb, this message translates to:
  /// **'Mazelt ma habatt 7atta haja lel bi3'**
  String get miniShopEmpty;

  /// No description provided for @miniShopLimit.
  ///
  /// In aeb, this message translates to:
  /// **'Tnajem thabet 7atta 5 7ajet bark'**
  String get miniShopLimit;

  /// No description provided for @miniShopCategoryRequired.
  ///
  /// In aeb, this message translates to:
  /// **'Lazem tekhtar categorie'**
  String get miniShopCategoryRequired;

  /// No description provided for @miniShopOnSale.
  ///
  /// In aeb, this message translates to:
  /// **'{count}/{max} lel bi3'**
  String miniShopOnSale(String count, String max);

  /// No description provided for @loginDevAdmin.
  ///
  /// In aeb, this message translates to:
  /// **'Odkhol ka admin (test)'**
  String get loginDevAdmin;

  /// No description provided for @scoreBuyer.
  ///
  /// In aeb, this message translates to:
  /// **'Score chari: {points}'**
  String scoreBuyer(String points);

  /// No description provided for @scoreSeller.
  ///
  /// In aeb, this message translates to:
  /// **'Points bayya3: {points}'**
  String scoreSeller(String points);

  /// No description provided for @moneyBought.
  ///
  /// In aeb, this message translates to:
  /// **'Chra b {amount}'**
  String moneyBought(String amount);

  /// No description provided for @moneySold.
  ///
  /// In aeb, this message translates to:
  /// **'Be3 b {amount}'**
  String moneySold(String amount);

  /// No description provided for @sellerClosedBadge.
  ///
  /// In aeb, this message translates to:
  /// **'Boutique msakkra'**
  String get sellerClosedBadge;

  /// No description provided for @ruleSellerClosed.
  ///
  /// In aeb, this message translates to:
  /// **'El boutique msakkra: ma famech live, bi3 wala commande jdida'**
  String get ruleSellerClosed;

  /// No description provided for @reportSeller.
  ///
  /// In aeb, this message translates to:
  /// **'Signali el bayya3'**
  String get reportSeller;

  /// No description provided for @reportSellerAlready.
  ///
  /// In aeb, this message translates to:
  /// **'Deja signalit el bayya3 hedha, el equipe tchouf fih'**
  String get reportSellerAlready;

  /// No description provided for @reportSellerNote.
  ///
  /// In aeb, this message translates to:
  /// **'Chnowa sar? (ikhtiyari)'**
  String get reportSellerNote;

  /// No description provided for @reportReasonWrongProduct.
  ///
  /// In aeb, this message translates to:
  /// **'Produit ghalet'**
  String get reportReasonWrongProduct;

  /// No description provided for @reportReasonAbusive.
  ///
  /// In aeb, this message translates to:
  /// **'Kalem khayeb'**
  String get reportReasonAbusive;

  /// No description provided for @reportReasonNeverDelivered.
  ///
  /// In aeb, this message translates to:
  /// **'El commande ma wsoltch'**
  String get reportReasonNeverDelivered;

  /// No description provided for @reportReasonHarassment.
  ///
  /// In aeb, this message translates to:
  /// **'Y9alla9 fiya'**
  String get reportReasonHarassment;

  /// No description provided for @adminTitle.
  ///
  /// In aeb, this message translates to:
  /// **'Admin'**
  String get adminTitle;

  /// No description provided for @adminForbidden.
  ///
  /// In aeb, this message translates to:
  /// **'Lel admin bark'**
  String get adminForbidden;

  /// No description provided for @adminSearchHint.
  ///
  /// In aeb, this message translates to:
  /// **'Lawej 3la 7ad...'**
  String get adminSearchHint;

  /// No description provided for @adminFilterBuyers.
  ///
  /// In aeb, this message translates to:
  /// **'Charin'**
  String get adminFilterBuyers;

  /// No description provided for @adminFilterSellers.
  ///
  /// In aeb, this message translates to:
  /// **'Bayya3a'**
  String get adminFilterSellers;

  /// No description provided for @adminFilterClosed.
  ///
  /// In aeb, this message translates to:
  /// **'Msakkrin'**
  String get adminFilterClosed;

  /// No description provided for @adminNobody.
  ///
  /// In aeb, this message translates to:
  /// **'Ma l9ina 7ad'**
  String get adminNobody;

  /// No description provided for @adminOpenReports.
  ///
  /// In aeb, this message translates to:
  /// **'Signalet: {count}'**
  String adminOpenReports(int count);

  /// No description provided for @adminReports.
  ///
  /// In aeb, this message translates to:
  /// **'Signalet ({open} ma7loulin men {total})'**
  String adminReports(int open, int total);

  /// No description provided for @adminOrdersBought.
  ///
  /// In aeb, this message translates to:
  /// **'Commandet elli chrahom'**
  String get adminOrdersBought;

  /// No description provided for @adminOrdersSold.
  ///
  /// In aeb, this message translates to:
  /// **'Commandet elli be3hom'**
  String get adminOrdersSold;

  /// No description provided for @adminLedgerOrder.
  ///
  /// In aeb, this message translates to:
  /// **'Commande'**
  String get adminLedgerOrder;

  /// No description provided for @adminLedgerRating.
  ///
  /// In aeb, this message translates to:
  /// **'Ta9yim'**
  String get adminLedgerRating;

  /// No description provided for @adminLedgerInfo.
  ///
  /// In aeb, this message translates to:
  /// **'ma ybaddelch el score'**
  String get adminLedgerInfo;

  /// No description provided for @adminAssign.
  ///
  /// In aeb, this message translates to:
  /// **'Zid walla na99es points'**
  String get adminAssign;

  /// No description provided for @adminPointsField.
  ///
  /// In aeb, this message translates to:
  /// **'9addech men point (1 l {max})'**
  String adminPointsField(int max);

  /// No description provided for @adminReason.
  ///
  /// In aeb, this message translates to:
  /// **'El sbab'**
  String get adminReason;

  /// No description provided for @adminClose.
  ///
  /// In aeb, this message translates to:
  /// **'Sakker el boutique'**
  String get adminClose;

  /// No description provided for @adminCloseConfirm.
  ///
  /// In aeb, this message translates to:
  /// **'El bayya3 ma 3adch ynajem ya3mel live, yhabet produit wala ye5ou commande jdida. El live elli yemchi yetsakker. El commandet el ma7loulin yetkamlou 3adi.'**
  String get adminCloseConfirm;

  /// No description provided for @adminReopen.
  ///
  /// In aeb, this message translates to:
  /// **'7ell el boutique'**
  String get adminReopen;

  /// No description provided for @adminReopenConfirm.
  ///
  /// In aeb, this message translates to:
  /// **'El bayya3 yarja3 ya3mel lives w ybi3 kima 9bal.'**
  String get adminReopenConfirm;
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
      <String>['aeb', 'ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'aeb':
      return AppLocalizationsAeb();
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
