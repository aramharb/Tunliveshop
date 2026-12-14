// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tunisian Arabic (`aeb`).
class AppLocalizationsAeb extends AppLocalizations {
  AppLocalizationsAeb([String locale = 'aeb']) : super(locale);

  @override
  String get appTitle => 'Souk Live';

  @override
  String get discoveryTitle => 'El lives';

  @override
  String get discoverySearchHint => 'Lawej 3la 7aja...';

  @override
  String get discoveryEmpty => 'Mafamma 7atta live taw';

  @override
  String get liveNowBadge => 'Live taw';

  @override
  String get upcomingBadge => 'Ba3d chwaya';

  @override
  String get sellerStudioTitle => 'El studio mte3i';

  @override
  String get prepareLiveTitle => 'Thabbet fel 7wayej 9bal el live';

  @override
  String get goLiveButton => 'Ebda el live';

  @override
  String get goLiveBlocked =>
      'Lazem tthabbet 3al a9al 7aja wa7da 9bal ma tebda';

  @override
  String get liveConnecting => '9a3ed yconnecti...';

  @override
  String get liveReconnecting => 'El connexion ta7et, 9a3ed nraj3ouha...';

  @override
  String get liveEnded => 'El live wfa';

  @override
  String get liveFailed => 'Famma mochkla, 3awed jarreb';

  @override
  String get requestBuy => 'N7eb nechri';

  @override
  String get requestAccept => 'Mriguel';

  @override
  String get requestHold => 'Khalliha ba3d';

  @override
  String get requestReject => 'Le';

  @override
  String get heldRequestsTitle => 'Talabet testanna fik';

  @override
  String viewerCount(int count) {
    return '$count ytfarrjou';
  }

  @override
  String get loginTitle => 'Marhbe bik fi Souk Live';

  @override
  String get loginSubtitle => 'Chri w bi3 fel live, b soum mezyen';

  @override
  String get loginGoogle => 'Odkhol b Google';

  @override
  String get loginGoogleSoon => 'Google yemchi ki nzidou el mfeti7';

  @override
  String get loginDevBuyer => 'Odkhol ka chari (test)';

  @override
  String get loginDevSeller => 'Odkhol ka bayya3 (test)';

  @override
  String get navLives => 'Lives';

  @override
  String get navStudio => 'Studio';

  @override
  String get navProfile => 'Profil';

  @override
  String get categoryAll => 'Kol chay';

  @override
  String get categoryClothes => '7wayej';

  @override
  String get categoryShoes => 'Sbabet';

  @override
  String get categoryBeauty => 'Maquillage';

  @override
  String get categoryTech => 'Electronique';

  @override
  String get categoryHome => 'Dar';

  @override
  String get retry => '3awed';

  @override
  String get cancel => 'Batel';

  @override
  String get pinnedItemTitle => 'El 7aja elli tetbe3 taw';

  @override
  String get requestNoPinned => 'Estanna el bayya3 ywarri 7aja';

  @override
  String get requestSent => 'Talabek wsel lel bayya3';

  @override
  String get simulatedLive => 'Live test (mafamech video 7a9i9i)';

  @override
  String get cameraUnavailable => 'El camera ma 5dmetch';

  @override
  String get studioNewLive => 'Live jdid';

  @override
  String get studioMyLives => 'Lives mte3i';

  @override
  String get studioNoLives => 'Mazelt ma 3maltech live';

  @override
  String get studioOpenLive => 'Kammel';

  @override
  String get newLiveTitleLabel => '3onwen el live';

  @override
  String get newLiveCategoryLabel => 'Categorie';

  @override
  String get newLiveCreate => 'A3mel';

  @override
  String get heldEmpty => 'Mafamma 7atta talab yestanna';

  @override
  String get heldConfirm => 'Akked';

  @override
  String get noItems => 'Ma3andekch 7wayej';

  @override
  String get checkPhoto => 'Taswira mriguela';

  @override
  String get checkPrice => 'Essoum s7i7';

  @override
  String get checkSize => 'El 9ays s7i7';

  @override
  String get checkCondition => 'El 7ala mriguela';

  @override
  String get checkStock => 'Mawjouda fel stock';

  @override
  String get checkComplete => 'Mthabta';

  @override
  String checkedCount(int checked, int total) {
    return '$checked mthabtin men $total';
  }

  @override
  String get endLiveButton => 'Wa99ef el live';

  @override
  String get requestQueueTitle => 'Talabet';

  @override
  String get requestQueueEmpty => 'Mazelt ma jet 7atta talab';

  @override
  String get pinButton => 'Warri';

  @override
  String get pinnedLabel => '9a3da tetwarra';

  @override
  String get requestStatusPending => 'Jdid';

  @override
  String get requestStatusHeld => 'Testanna';

  @override
  String get requestStatusAccepted => 'Mriguel';

  @override
  String get requestStatusRejected => 'Mrfoudh';

  @override
  String get orderCreated => 'Commande t3amlet, el 5lass ki tousel';

  @override
  String get ruleItemNotChecked => 'El 7aja hedhi mazelt ma tthabtetch';

  @override
  String get ruleNotOwner => 'Ma3andekch el 7a9 ta3mel hedhi';

  @override
  String get ruleNotFound => 'Ma l9inech';

  @override
  String get ruleLiveNotOn => 'El live mouch ye5dem taw';

  @override
  String get networkError => 'Famma mochkla fel internet';

  @override
  String get profileRoleSeller => 'Bayya3';

  @override
  String get profileRoleBuyer => 'Chari';

  @override
  String get signOut => 'O5rej';

  @override
  String get mockModeNote =>
      'Mode test: data mta3 test, mafamech flous wala video 7a9i9i';

  @override
  String sellerBy(String name) {
    return '3and $name';
  }
}
