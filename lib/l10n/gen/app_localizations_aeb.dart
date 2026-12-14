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
}
