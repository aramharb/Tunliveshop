// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tunisian Arabic (`aeb`).
class AppLocalizationsAeb extends AppLocalizations {
  AppLocalizationsAeb([String locale = 'aeb']) : super(locale);

  @override
  String get appTitle => 'FripiLive';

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
  String get prepareLiveTitle => '7adher el produits 9bal el live';

  @override
  String get goLiveButton => 'Ebda el live';

  @override
  String get liveConnecting => '9a3ed yconnecti...';

  @override
  String get liveReconnecting => 'El connexion ta7et, 9a3din nraj3ou faha...';

  @override
  String get liveEnded => 'El live wfa';

  @override
  String get liveFailed => 'Famma mochkla, 3awed jarreb';

  @override
  String viewerCount(int count) {
    return '$count ytfarrjou';
  }

  @override
  String get loginTitle => 'Marhbe bik fi FripiLive';

  @override
  String get loginSubtitle => 'echhri w bi3 fel live, b soum sem7';

  @override
  String get loginGoogle => 'Odkhol b Google';

  @override
  String get loginGoogleSoon => 'Google yemchi ki nzidouh el key';

  @override
  String get loginDevBuyer => 'Odkhol ka chari (test)';

  @override
  String get loginDevSeller => 'Odkhol ka bayya3 (test)';

  @override
  String get appLanguage => 'El lougha';

  @override
  String get navProfile => 'Profil';

  @override
  String get categoryAll => 'Kol chay';

  @override
  String categoryName(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'hwayej': '7wayej',
      'hwayej_robe': 'Robe',
      'hwayej_mrawel': 'Mrawel',
      'hwayej_jean': 'Jean',
      'hwayej_jupe': 'Jupe',
      'hwayej_tricou': 'Tricou',
      'hwayej_chemise': 'Chemise',
      'hwayej_vestoett': 'Vestoett',
      'hwayej_kabbout': 'Kabbout',
      'hwayej_pull': 'Pull',
      'hwayej_costume': 'Costume',
      'hwayej_jebba': 'Jebba w lebsa ta9lidia',
      'hwayej_sport': '7wayej sport',
      'hwayej_pyjama': 'Pyjama',
      'hwayej_dakhili': '7wayej dakhlania',
      'hwayej_hijab': '7ijab',
      'sbabet': 'Sbabet',
      'sbabet_sbadri': 'Sbadri',
      'sbabet_sandale': 'Sandale',
      'sbabet_botte': 'Botte',
      'sbabet_talon': 'Talon',
      'sbabet_claquette': 'Claquette',
      'sbabet_mocassin': 'Mocassin',
      'accessoires': 'Accessoires',
      'accessoires_sac': 'Sac',
      'accessoires_montre': 'Mongela',
      'accessoires_bijoux': 'Bijoux',
      'accessoires_lunettes': 'Nadharat',
      'accessoires_foulard': 'Foulard',
      'accessoires_ceinture': 'Sebta',
      'accessoires_casquette': 'Casquette w bonnet',
      'accessoires_portefeuille': 'Portefeuille',
      'sghar': 'Sghar',
      'sghar_bebe': 'Bebe',
      'sghar_bnet': 'Bnet',
      'sghar_wled': 'Wled',
      'sghar_sbabet': 'Sbabet sghar',
      'sghar_jouets': 'L3ab',
      'sghar_poussette': 'Poussette',
      'maquillage': 'Maquillage',
      'maquillage_wejh': 'Wejh',
      'maquillage_yeux': '3inin',
      'maquillage_levres': 'Chwereb',
      'maquillage_ongles': 'Dhwefer',
      'maquillage_parfum': 'Parfum',
      'maquillage_peau': 'Creme w bachra',
      'maquillage_cheveux': 'Ch3ar',
      'electronique': 'Electronique',
      'electronique_telephone': 'Telifoun',
      'electronique_casque': 'Casque w kit',
      'electronique_chargeur': 'Chargeur w cable',
      'electronique_montre': 'Montre connectée',
      'electronique_pc': 'PC w tablette',
      'electronique_tv': 'TV',
      'electronique_jeuxvideo': 'Jeux vidéo',
      'electronique_photo': 'Appareil photo',
      'electromenager': 'Electromenager',
      'electromenager_frigo': 'Frigidaire',
      'electromenager_machine': 'Machine ghsil',
      'electromenager_four': 'Four w gaz',
      'electromenager_climatiseur': 'Climatiseur',
      'electromenager_petit': 'Petit electro',
      'dar': 'Dar',
      'dar_tapis': 'Zrabi',
      'dar_rideaux': 'Rideaux',
      'dar_lampe': 'Lampe',
      'dar_decoration': 'Decoration',
      'dar_mraya': 'Mraya',
      'dar_jardin': 'Jnina',
      'bitnoum': 'Bit noum',
      'bitnoum_lit': 'Farch',
      'bitnoum_matelas': 'Matelas',
      'bitnoum_armoire': 'Khzena',
      'bitnoum_draps': 'Drapet',
      'bitnoum_couverture': 'Couverture w ghta',
      'bitnoum_oreiller': 'Mkhadda',
      'sala': 'Sala',
      'sala_canape': 'Canapé',
      'sala_table': 'Tawla',
      'sala_meubletv': 'Meuble TV',
      'sala_chaise': 'Kirsi',
      'sala_coussin': 'Coussin',
      'koujina': 'Koujina',
      'koujina_fnajel': 'Fnajel w kisen',
      'koujina_plats': 'S7oun',
      'koujina_casseroles': 'Tnajer',
      'koujina_nappe': 'Nappe',
      'koujina_rangement': 'Rangement',
      'sport': 'Sport',
      'sport_equipement': 'Materiel sport',
      'sport_velo': 'Bisklet',
      'sport_foot': 'Koura',
      'sport_camping': 'Camping',
      'ktob': 'Ktob w 9raya',
      'ktob_livres': 'Ktob',
      'ktob_fournitures': 'Adawet 9raya',
      'ktob_cartable': 'Cartable',
      'ktob_jeux': 'Jeux w puzzle',
      'artisanat': 'Artisanat',
      'artisanat_fokhar': 'Fokhar',
      'artisanat_margoum': 'Margoum',
      'artisanat_cuivre': 'N7as',
      'artisanat_bois': 'Khchab',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get retry => '3awed';

  @override
  String get cancel => 'cancel';

  @override
  String get pinnedItemTitle => 'El 7aja elli tetbe3 taw';

  @override
  String get requestNoPinned => 'Estanna el bayya3 ywarri produit';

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
  String get noItems => 'Ma3andekch 7wayej';

  @override
  String get endLiveButton => 'Wa99ef el live';

  @override
  String get pinButton => 'Warri';

  @override
  String get pinnedLabel => '9a3da tetwarra';

  @override
  String get ruleNotOwner => 'Ma3andekch el 7a9 ta3mel hedhi';

  @override
  String get ruleNotFound => 'mch mawjoud';

  @override
  String get ruleLiveNotOn => 'El live mouch ye5dem taw';

  @override
  String get networkError => 'Famma mochkla fel internet';

  @override
  String get profileRoleSeller => 'baya3';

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

  @override
  String get buyNow => 'Echri taw';

  @override
  String get buyReserved =>
      'Mabrouk! El produit mahjouzlek, el bayya3 bech ykallmek bech yconfirmi';

  @override
  String buyBackup(int position) {
    return 'seb9ouk fel offre. Enti n°$position fil liste: ken el lowel ma akkedch, el bayya3 ykallmek';
  }

  @override
  String get buyStatusReserved => 'Mahjouzlek';

  @override
  String buyStatusBackup(int position) {
    return 'N°$position fil liste';
  }

  @override
  String get ruleSoldOut => 'Tbe3 kol chay, sbe9ouk elli jaw bekry';

  @override
  String get ruleNotForSale =>
      'El produit hedha ma yetbe3ch b boutton Echri taw';

  @override
  String get ruleNotPinnable =>
      'Lazem code, soum w quantité 9bal ma twarri el produit';

  @override
  String get buyersPanelTitle => 'Chkoun chra';

  @override
  String get buyersPanelEmpty => 'mazel machra had ';

  @override
  String get purchaseStatusReserved => 'Mahjouz';

  @override
  String get purchaseStatusBackup => 'asbar';

  @override
  String get passToNext => 't3ada leli ba3dou';

  @override
  String get passToNextTooltip =>
      'ma confirmach : a3ti lproduit leli ba3dou fel lista ';

  @override
  String get passedToNext => 'T3adda lel li ba3dou';

  @override
  String buyerPosition(int position, String name) {
    return '$position. $name';
  }

  @override
  String get studioOpenPurchasesTitle => 'Chkoun chra w mazel yestanna';

  @override
  String get studioOpenPurchasesEmpty => 'Mafamma 7atta chy mechry';

  @override
  String get productReady => '7adher';

  @override
  String productMissing(String missing) {
    return 'Ynaqsou: $missing';
  }

  @override
  String get pinMissingCode => 'code';

  @override
  String get pinMissingPrice => 'soum';

  @override
  String get pinMissingStock => 'quantité';

  @override
  String itemStock(int count) {
    return '$count fel stock';
  }

  @override
  String get sellingMethodFixed => 'soum fixe';

  @override
  String get sellingMethodAuction => 'chkoun zad';

  @override
  String get save => 'Sajjel';

  @override
  String get saved => 'tsajalt mabrouk';

  @override
  String get delete => 'Fasakh';

  @override
  String get deleted => 'Tfasakh';

  @override
  String get fieldRequired => 'Lazem t3abbi hedhi';

  @override
  String get profileEdit => 'Badel el profil';

  @override
  String get profileName => 'Esmek';

  @override
  String get profileUsername => 'Username';

  @override
  String get profileUsernameHelp => 'Men 3 l 20 7arf: a-z, 0-9, _ w .';

  @override
  String get profilePhone => 'Noumrou el telifoun';

  @override
  String get profilePhoneHint => '22 123 456';

  @override
  String get profilePhotoGallery => '5ou taswira mel galerie';

  @override
  String get profilePhotoCamera => 'Sawwer b el camera';

  @override
  String get addressesTitle => 'Adresset el livraison';

  @override
  String get addressesEmpty => 'Mazelt ma zedt 7atta adresse';

  @override
  String get addressAdd => 'Zid adresse';

  @override
  String get addressEdit => 'Badel el adresse';

  @override
  String get addressLabel => 'Esm el adresse (dar, khedma...)';

  @override
  String get addressRecipient => 'chkoun chya5ou commande';

  @override
  String get addressPhone => 'Noumrou el telifoun';

  @override
  String get addressSecondPhone => 'Noumrou e5er (ki t7eb)';

  @override
  String get addressGovernorate => 'El wilaya';

  @override
  String get addressDelegation => 'El mo3tamdiya';

  @override
  String get addressStreet => 'El adresse (nahj, noumrou, 3imara...)';

  @override
  String get addressInstructions => 'Kelma lel livreur (ki t7eb)';

  @override
  String get addressDefault => 'adresse principale';

  @override
  String get addressMakeDefault => 'rodha principale';

  @override
  String get ruleInvalidPhone => 'Noumrou tounsi ghalet: lazem 8 ar9am';

  @override
  String get ruleInvalidUsername =>
      'Username ghalet: men 3 l 20 7arf, a-z 0-9 _ .';

  @override
  String get ruleUsernameTaken => 'El ism hedha 5dhah 7ad e5er';

  @override
  String get ruleInvalidName => 'Ekteb esm s7i7';

  @override
  String get ruleMissingAddressField =>
      'Kammel el adresse: chkoun yestlem, el mo3tamdiya w el adresse';

  @override
  String get shopEditTitle => 'El boutique mte3i';

  @override
  String get shopMyShop => 'El boutique mte3i';

  @override
  String get shopSetUp => '7adher el boutique mte3ek';

  @override
  String get shopName => 'Esm el boutique';

  @override
  String get shopDescription => '3la el boutique';

  @override
  String get shopCategories => 'Chnowa tbi3';

  @override
  String get shopConditions => 'Jdid oula mesta3mal';

  @override
  String get shopPhone => 'Noumrouk';

  @override
  String get shopCity => 'El blasa (mdina)';

  @override
  String get shopDefaultFee => 'Soum el livraison el 3adi';

  @override
  String get shopFeesPerGovernorate => 'Soum el livraison 7asb el wilaya';

  @override
  String get shopFeesPerGovernorateHelp => 'Fergha = el soum el 3adi';

  @override
  String get shopPickLogo => 'Logo';

  @override
  String get shopPickCover => 'taswiret l\'ambalage';

  @override
  String get shopDeliveryPolicy => 'El livraison';

  @override
  String get shopReturnPolicy => 'El retour';

  @override
  String get shopExchangePolicy => 'El tabdil';

  @override
  String get shopLives => 'El lives';

  @override
  String get shopAboutTab => '3al boutique';

  @override
  String get shopEditOpen => 'Baddel el boutique';

  @override
  String get shopProducts => 'El produits';

  @override
  String get shopNoProducts => 'Mafamma 7atta produit';

  @override
  String shopDeliveryFrom(String fee) {
    return 'Livraison men $fee';
  }

  @override
  String get shopOpen => 'Chouf el boutique';

  @override
  String get ruleInvalidFee => 'Soum el livraison ghalet (men 0 l 100 DT)';

  @override
  String get inventoryTitle => 'El stock';

  @override
  String get inventoryNewItem => 'Produit jdid';

  @override
  String get inventoryEmpty => 'Mafamma 7atta produit hna';

  @override
  String get inventorySearchHint => 'Lawej b el esm wala el code (#012)';

  @override
  String inventoryCounts(int available, int reserved, int sold) {
    return '$available mawjoud · $reserved m7joz · $sold mabi3';
  }

  @override
  String get inventorySoldOut => 'Wfa';

  @override
  String get inventoryLowStock => '9rib youfa';

  @override
  String get inventoryAvailable => 'Mawjoud';

  @override
  String get inventoryReserved => 'M7joz';

  @override
  String get inventorySold => 'Mabi3';

  @override
  String itemDeleteTitle(String code) {
    return 'Nfasakh $code?';
  }

  @override
  String get itemDeleteBody =>
      'El produit yetna77a men el stock w men el boutique. Ma tnajjemch traja3ou.';

  @override
  String get stockFilterInStock => 'Mawjoud';

  @override
  String get itemStatusDraft => 'Brouillon';

  @override
  String get itemStatusActive => 'Ma7loul';

  @override
  String get itemStatusInactive => 'Msaker';

  @override
  String get itemActivate => '7ell el produit';

  @override
  String get itemDeactivate => 'Saker el produit';

  @override
  String get itemDuplicate => 'A3mel nos5a';

  @override
  String get itemEdit => 'Badel';

  @override
  String get itemTitle => 'Esm el produit';

  @override
  String get itemPrice => 'El soum';

  @override
  String get itemStartPrice => 'Soum el loul';

  @override
  String get itemQuantity => '9addech fama';

  @override
  String get itemCategory => 'El categorie';

  @override
  String get categoryPickerTitle => 'Khtar el categorie';

  @override
  String get categoryPickerSearch => 'Lawej 3la categorie...';

  @override
  String get categoryPickerEmpty => 'Mal9ina 7atta categorie';

  @override
  String categoryWholeGroup(String group) {
    return 'Kol $group';
  }

  @override
  String get tagsTitle => 'Khtar les tags';

  @override
  String tagsCount(int count) {
    return '$count/10';
  }

  @override
  String get tagGroupForWhom => 'L chkoun';

  @override
  String get tagGroupMaterial => 'El matiere';

  @override
  String get tagGroupStyle => 'El style';

  @override
  String get tagGroupOccasion => 'El mounesba';

  @override
  String get tagGroupSeason => 'El mousem';

  @override
  String get tagGroupExtras => 'Zeda';

  @override
  String tagName(String tag) {
    String _temp0 = intl.Intl.selectLogic(tag, {
      'nsa': 'Nsa',
      'rjel': 'Rjel',
      'sghar': 'Sghar',
      'bebe': 'Bebe',
      'unisex': 'Unisex',
      'coton': 'Coton',
      'souf': 'Souf',
      'jeld': 'Jeld',
      'hrir': '7rir',
      'lin': 'Lin',
      'denim': 'Jean',
      'velours': 'Velours',
      'khchab': 'Khchab',
      'metal': '7did',
      'casual': 'Casual',
      'chic': 'Chic',
      'classique': 'Classique',
      'sportif': 'Sportif',
      'vintage': 'Vintage',
      'moderne': 'Moderne',
      'traditionnel': 'Ta9lidi',
      'oversize': 'Oversize',
      'ers': '3ers',
      'aid': '3id',
      'khedma': 'Khedma',
      'sahra': 'Sahra',
      'rentree': 'Rentrée',
      'cadeau': 'Hdiya',
      'sif': 'Sif',
      'chta': 'Chta',
      'rabi': 'Rbi3',
      'khrif': 'Khrif',
      'fripe': 'Fripe',
      'promo': 'Promo',
      'marque': 'Marque',
      'faitmain': 'Khedmet yed',
      'original': 'Original',
      'tounsi': 'Tounsi',
      'limite': 'Kemmia 9lila',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get itemSize => 'El 9yes';

  @override
  String get itemColor => 'El lon';

  @override
  String get itemDescription => 'a3tini rayek';

  @override
  String get itemLiveOnly => 'Ken fel live';

  @override
  String get itemLiveOnlyHelp => 'Ma yetba3ch men el boutique, ken fel live';

  @override
  String get itemLiveOnlyBadge => 'Ken fel live';

  @override
  String get itemSaveDraft => 'Sajjel brouillon';

  @override
  String itemSaved(String code) {
    return 'Tsajjel $code';
  }

  @override
  String get conditionNew => 'Jdid';

  @override
  String get conditionSecondHand => 'Mesta3mal';

  @override
  String get pinMissingActive => 'produit mouch ma7loul';

  @override
  String get ruleItemHasSales =>
      'Ma tnajjemch tfasakh produit chrah 7ad, sakkru 5ir';

  @override
  String get ruleInvalidItem =>
      'Kammel el produit: esm, categorie, soum akther men 0 w 9addech mawjoud';

  @override
  String get studioInventory => 'El stock mte3i';

  @override
  String get liveEdit => 'Badel el live';

  @override
  String get liveDescription => '3la el live';

  @override
  String get liveCover => 'Taswira wala video lel live';

  @override
  String get liveNow => 'Taw';

  @override
  String get liveLater => 'Ba3d (7added wa9t)';

  @override
  String get liveReschedule => 'Badel el wa9t';

  @override
  String get liveSchedule => 'Na7ji el live';

  @override
  String liveProducts(int count) {
    return 'El produits ($count)';
  }

  @override
  String get liveChooseProducts => 'A5tar';

  @override
  String get liveMoveUp => 'Tla3 l fou9';

  @override
  String liveProductsDone(int count) {
    return 'Sajjel ($count)';
  }

  @override
  String get liveCancel => 'Batel el live';

  @override
  String get liveCancelled => 'live tlgha';

  @override
  String get liveCancelConfirm => 'Tbatel el live hedha?';

  @override
  String get prepareNoProducts =>
      'Ma 5tartech produits lel live. Tnajjem twarinni ay produit ma7loul.';

  @override
  String get ruleInvalidLive =>
      'Kammel el live: 3onwen w categorie, w ma t5tarech brouillon';

  @override
  String get ruleScheduleInPast => 'El wa9t fet, a5tar wa9t jey';

  @override
  String get ruleLiveNotEditable =>
      'El live bda wala wfa, ma tnajjemch tbadlou';

  @override
  String get endLiveConfirm => 'Twa99ef el live tawa?';

  @override
  String get endLiveConfirmBody =>
      'El viewers ykhorjou w ma tnajjemch tkammel nafs el live.';

  @override
  String get endLiveYes => 'Ey, wa99ef';

  @override
  String get micOff => 'Sakker el micro';

  @override
  String get micOn => 'Khadem el micro';

  @override
  String get cameraOff => 'Tafi el camera';

  @override
  String get cameraOn => 'khadem el camera';

  @override
  String get switchCamera => 'Baddel el camera';

  @override
  String get cameraOffNotice => 'El camera tafya';

  @override
  String get faceMaskOn => 'Khabbi wejhi';

  @override
  String get faceMaskOff => 'Warri wejhi';

  @override
  String get faceMaskActive => 'Wejhek m5obbi';

  @override
  String get faceMaskOffConfirm =>
      'El nes el kol bech ychoufou wejhek. Met2aked?';

  @override
  String get faceMaskNoFace => 'Ma nchoufech wejhek, ynajjem yodhher';

  @override
  String get faceMaskFailed =>
      'El masque wa9ef, w9efna el taswira bech wejhek ma yodhherch';

  @override
  String get linkExcellent => 'Connexion behya barcha';

  @override
  String get linkGood => 'Connexion behya';

  @override
  String get linkPoor => 'Connexion dh3ifa';

  @override
  String get linkLost => 'Connexion ma9sousa';

  @override
  String get linkUnknown => 'Connexion: 9a3ed nchoufou';

  @override
  String elapsedLabel(String time) {
    return 'Wa9t el live $time';
  }

  @override
  String get liveShop => 'El boutique';

  @override
  String get liveShopBuyNow => 'Echri taw';

  @override
  String get liveShopAuction => 'el mazadet';

  @override
  String get liveShopSold => 'tba3o';

  @override
  String get liveShopEmpty => 'Ma famma 7atta produit houni';

  @override
  String liveShopAvailable(int count) {
    return '$count mawjoudin';
  }

  @override
  String get liveShopAuctionSoon => 'El mazed yebda ki baya3 ywarri el produit';

  @override
  String get liveShopImport => 'Zid men el stock';

  @override
  String get liveShopNewProduct => 'Produit jdid';

  @override
  String get liveShopAdded => 'Tzed lel live';

  @override
  String get unpinButton => 'Na77i';

  @override
  String get nextProduct => 'produit Elli ba3dou';

  @override
  String get noNextProduct => 'Ma famma 7atta produit akher yetwarra';

  @override
  String get editProduct => 'Baddel';

  @override
  String get ruleInvalidAuction =>
      'lezem ykoun soum loul w zyade w el w9t kol shah';

  @override
  String get ruleAuctionRunning => 'Famma mazed deja fel live hedha';

  @override
  String get ruleAuctionOver => 'El mazad wfe';

  @override
  String get ruleAuctionNotOver => 'El mazad mazele ma wfech';

  @override
  String get ruleBidTooLow => 'El soum tayah barcha';

  @override
  String get ruleAlreadyHighest => 'soumk déjà a3la soum';

  @override
  String get auctionStart => 'Ebda lmazad';

  @override
  String get auctionStartPrice => 'Soum el bidaya (DT)';

  @override
  String get auctionIncrement => 'A9al zyeda (DT)';

  @override
  String get auctionDuration => 'El wa9t';

  @override
  String auctionSeconds(int count) {
    return '$count s';
  }

  @override
  String get auctionStandard => '3adi';

  @override
  String get auctionSuddenDeath => 'wa9t fixe';

  @override
  String get auctionModeHelp =>
      '3adi: mise fel 10 sec lekhrin tzid 10 sec. Wa9t fixe: ma tzidch.';

  @override
  String auctionCurrentBid(String price) {
    return 'A3la mise: $price';
  }

  @override
  String auctionNoBid(String price) {
    return 'Mazel thamach hata mise, el bidaya b $price';
  }

  @override
  String auctionBidders(int count) {
    return '$count ymisiw';
  }

  @override
  String auctionLeader(String name) {
    return 'El a3la: $name';
  }

  @override
  String get auctionYouLead => 'Enti akther wahed!';

  @override
  String auctionBidButton(String price) {
    return 'Mise $price';
  }

  @override
  String get auctionCustomBid => 'Mise e5er (DT)';

  @override
  String get auctionSend => 'Ab3ath';

  @override
  String get auctionBidPlaced => 'Mise mte3ek t9ayyed';

  @override
  String auctionWon(String name, String price) {
    return '$name rba7 b $price';
  }

  @override
  String auctionYouWon(String price) {
    return 'Mabrouk! Rba7t b $price, el produit mahjouzlek';
  }

  @override
  String get auctionUnsold => 'Ma tba3ech, rja3 lel stock';

  @override
  String get auctionRestart => '3awed el mozayda';

  @override
  String get auctionExtended => 'zedna fel wa9t !';

  @override
  String get auctionStartButton => 'mazad';

  @override
  String get ruleInvalidComment =>
      'El commentaire lazem ykoun men 1 l 200 7arf';

  @override
  String get ruleNotPinnableMessage => 'Tnajjem tthabbet ken commentaire';

  @override
  String get chatHint => 'Ekteb commentaire…';

  @override
  String get chatSend => 'Ab3eth';

  @override
  String get chatEmpty => 'Mafamma 7atta commentaire, ebda enti';

  @override
  String get chatSellerBadge => 'Bayya3';

  @override
  String chatEventPurchase(String name, String code) {
    return '🛒 $name · Echri taw $code';
  }

  @override
  String chatEventBid(String name, String price) {
    return '🔨 $name · mise $price';
  }

  @override
  String chatEventWon(String name, String code, String price) {
    return '🏆 $code mcha l $name b $price';
  }

  @override
  String get chatPinned => 'commentaire fixe';

  @override
  String get pinMessage => 'rod el commentaire fixe';

  @override
  String get unpinMessage => 'na7i el commentaire';

  @override
  String reactionTotal(int count) {
    return '$count réaction';
  }

  @override
  String get moreReactions => 'Réactions o5rin';

  @override
  String get react => 'Réagi';

  @override
  String get tabChat => 'Chat';

  @override
  String orderRunning(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count produits',
      one: '1 produit',
    );
    return '$_temp0 · $total';
  }

  @override
  String orderTitle(String number) {
    return 'Commande $number';
  }

  @override
  String get orderOneParcel => 'Kol chay fi colis wa7ed';

  @override
  String get orderLineBuyNow => 'Echri taw';

  @override
  String get orderLineAuction => 'rbe7tou fel mazad';

  @override
  String get orderSubtotal => 'Sous-total';

  @override
  String get ordersTitle => 'El commandes';

  @override
  String get ordersByLive => '7asb el live';

  @override
  String get ordersByBuyer => '7asb el client';

  @override
  String get ordersEmpty => 'Mazelt ma famma 7atta commande';

  @override
  String ordersGroupTotal(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commandes',
      one: '1 commande',
    );
    return '$_temp0 · $total';
  }

  @override
  String get studioOrders => 'El commandes';

  @override
  String get ruleOrderNotOpen => 'El commande hedhi tba3thet walla tsakret';

  @override
  String get ruleEmptyOrder => 'Ma fama 7atta produit fel commande';

  @override
  String get checkoutTitle => 'Ta2kid el commande';

  @override
  String get checkoutAddress => 'Win tousllek?';

  @override
  String get checkoutAddAddress => 'Zid adresse';

  @override
  String get checkoutDeliveryOption => 'Livraison m3a el boutique';

  @override
  String get checkoutCashTotal => 'Tkhallas cash ki tousllek';

  @override
  String get checkoutCashNote =>
      'Ma fama la carte la paiement en ligne: tkhallas el livreur cash ki tousllek el colis.';

  @override
  String get checkoutConfirm => 'Akked el commande';

  @override
  String get checkoutSent =>
      'El commande tba3thet lel boutique, testanna ta2kidha';

  @override
  String get orderGoCheckout => 'Akked el commande';

  @override
  String get orderStatusOpen => 'Mazelt ma akkedtech';

  @override
  String get orderStatusAwaitingSeller => 'Testanna ta2kid el boutique';

  @override
  String get orderStatusConfirmed => 'commande mrgla confirmé';

  @override
  String get orderStatusExpired => 'wfe lwa9t';

  @override
  String get orderStatusCancelled => 'Tna77at';

  @override
  String get orderDelivery => 'Livraison';

  @override
  String get orderCashTotal => 'paiment ki youselk lcolis';

  @override
  String get ruleWrongOrderStatus =>
      'Ma tnajjemch ta3mel hedha fi 7alet el commande tawa';

  @override
  String get ruleInvalidReason => 'Ekteb el sbab (3 7rouf 3al a9al)';

  @override
  String get myOrdersTitle => 'Commandeti';

  @override
  String get myOrdersActive => 'Jeyin';

  @override
  String get myOrdersPast => '9dom';

  @override
  String get myOrdersEmpty => 'Ma 3andek 7atta commande houni';

  @override
  String orderConfirmBy(String time) {
    return 'Akked 9bal $time, wela el produits yemchiw l ghirek';
  }

  @override
  String orderSeller(String name) {
    return 'Boutique: $name';
  }

  @override
  String orderBuyer(String name) {
    return 'Client: $name';
  }

  @override
  String orderFromLive(String title) {
    return 'Live: $title';
  }

  @override
  String orderCancelReason(String reason) {
    return 'Sbab el annulation: $reason';
  }

  @override
  String get sellerConfirmOrder => 'Akked el commande';

  @override
  String get sellerCancelOrder => 'Annuler';

  @override
  String get sellerCancelTitle => 'Annuler el commande?';

  @override
  String get sellerCancelHint => 'Sbab el annulation';

  @override
  String get sellerCancelNote =>
      'El produits yemchiw lel client elli ba3dou fel saf, wela yarj3ou lel stock.';

  @override
  String get sellerCancelSubmit => 'Annuler el commande';

  @override
  String get orderConfirmedDone => 'El commande t2akdet';

  @override
  String get orderCancelledDone => 'El commande tna77at';

  @override
  String orderCallBuyer(String phone) {
    return 'Kallem el client: $phone';
  }

  @override
  String get profileMyOrders => 'Commandeti';

  @override
  String get navHome => 'Accueil';

  @override
  String get navDiscover => 'Lawwej';

  @override
  String get navOrders => 'Commandes';

  @override
  String get navHub => 'Hub';

  @override
  String get navStock => 'Stock';

  @override
  String get navGoLive => 'Go Live';

  @override
  String get homeLiveNow => 'Live taw';

  @override
  String get homeUpcoming => 'Jeyin';

  @override
  String get feedMore => 'Jeyin w el bayya3a';

  @override
  String get feedEnd => 'Ma 3adech lives okhrin taw';

  @override
  String get followingEmpty =>
      'Mazelt ma tab3t 7atta boutique. Lawwej 3la boutiquet t7ebha.';

  @override
  String get switchToBuying => 'Echri';

  @override
  String get switchToSelling => 'Arja3 lel Seller Hub';

  @override
  String get orderStatusPreparing => '9a3da ta7dher';

  @override
  String get orderStatusReady => '7adhra lel livreur';

  @override
  String get orderStatusShipped => 'Kharjet';

  @override
  String get orderStatusOutForDelivery => 'M3a el livreur';

  @override
  String get orderStatusDelivered => 'Woslet';

  @override
  String get orderStatusCompleted => 'Kemla';

  @override
  String get orderStatusDeliveryFailed => 'El livraison ma t3addetch';

  @override
  String get orderStatusRefused => 'El client rfadh el colis';

  @override
  String get orderStatusReturning => 'Raj3a lel boutique';

  @override
  String get orderStatusReturned => 'Raj3et lel boutique';

  @override
  String get stepPreparing => 'Bdat ta7dher';

  @override
  String get stepReady => '7adhra lel livreur';

  @override
  String get stepShipped => 'Kharjet m3a el livreur';

  @override
  String get stepOutForDelivery => 'Fi tri9ha lel client';

  @override
  String get stepDelivered => 'Woslet w tkhalset';

  @override
  String get stepDeliveryFailed => 'Ma t3addetch';

  @override
  String get stepRefused => 'El client rfadh';

  @override
  String get stepReturning => 'Raj3a lel boutique';

  @override
  String get stepReturned => 'Woslet lel boutique';

  @override
  String get stepNoteTitle => 'Chnowa sar?';

  @override
  String get stepNoteHint => 'El sbab (mathalan: ma jawebch)';

  @override
  String get stepSubmit => 'Sajjel';

  @override
  String get stepDone => 'Tsajjel';

  @override
  String get deliverTitle => 'El cash elli tkhalles';

  @override
  String get deliverAmount => '9addeh tkhalles (DT)';

  @override
  String get collectedBySeller => 'Ena 9badht el flous';

  @override
  String get collectedByCourier => 'El livreur 9badhom';

  @override
  String get returnTitle => 'El colis rja3 lel boutique';

  @override
  String get returnRestock => 'Rajja3 el produits lel stock';

  @override
  String cashExpected(String amount) {
    return 'Cash yetkhallas: $amount';
  }

  @override
  String cashCollectedBySeller(String amount) {
    return 'Cash: $amount, 9badhtou enti';
  }

  @override
  String cashCollectedByCourier(String amount) {
    return 'Cash: $amount, 9abdhou el livreur';
  }

  @override
  String get cashNotCollected => 'Ma tkhalles chay';

  @override
  String get settlementAwaiting => 'Testanna el flous mel livreur';

  @override
  String get settlementSettled => 'El flous wosloulek';

  @override
  String get settleOrder => 'Wosslouni el flous';

  @override
  String get settleDone => 'Tsajjel: el flous wosloulek';

  @override
  String get confirmReceipt => 'Wsolni el colis';

  @override
  String get receiptDone => 'Ya3tik essa7a! El commande kmlet';

  @override
  String get orderHistory => 'El 7araka mta3 el commande';

  @override
  String orderStatusNote(String note) {
    return 'Mola7dha: $note';
  }

  @override
  String get ruleInvalidCash => 'Ekteb 9addeh tkhalles w chkoun 9bedh el flous';

  @override
  String get ordersSearchHint => 'Lawwej: esm, telifoun, FRP-…, #code';

  @override
  String get stageAll => 'Lkol';

  @override
  String get stageToConfirm => 'Lel ta2kid';

  @override
  String get stageToPrepare => 'Lel ta7dhir';

  @override
  String get stageOnTheWay => 'Fi thnia';

  @override
  String get stageDelivered => 'Woslet';

  @override
  String get stageClosed => 'Msakra';

  @override
  String get periodAll => 'Ay wa9t';

  @override
  String get periodToday => 'Lyoum';

  @override
  String get periodWeek => '7 ayyem';

  @override
  String get periodMonth => '30 yom';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get packingList => 'Liste mta3 el ta7dhir';

  @override
  String packingListTitle(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commandes',
      one: '1 commande',
    );
    return 'Liste ta7dhir · $date · $_temp0';
  }

  @override
  String packingCash(String amount) {
    return 'Cash: $amount';
  }

  @override
  String packingNote(String note) {
    return 'Note: $note';
  }

  @override
  String get ordersNoMatch => 'Ma famma 7atta commande b hal filtre';

  @override
  String get sellerNote => 'Note interne (ma yraha kan enti)';

  @override
  String get sellerNoteAdd => 'Zid note interne';

  @override
  String get sellerNoteSave => 'Sajjel';

  @override
  String get sellerNoteSaved => 'El note tsajlet';

  @override
  String get cancelLine => 'Na77i el produit';

  @override
  String get cancelLineTitle => 'Na77i el produit mel commande?';

  @override
  String get cancelLineNote =>
      'El produit yemchi lel client elli ba3dou fel saf, wela yarja3 lel stock.';

  @override
  String get cancelLineDone => 'El produit tna77a';

  @override
  String get ruleLastLine => 'Hedha e5er produit: annuler el commande kamla';

  @override
  String get shopFreeDeliveryFrom => 'Livraison blech a partir men';

  @override
  String get shopFreeDeliveryFromHelp =>
      'Ken el commande wosslet l hal soum, el livraison bilech. Fergha = jamais.';

  @override
  String get shopFreeDeliveryInvalid => 'Soum mech s7i7 (men 1 l 10000 DT)';

  @override
  String get ruleInvalidShipment =>
      'Esm el société wela numéro el suivi twil, wela 3adad el colis mech men 1 l 10';

  @override
  String get shipmentTitle => 'El expédition';

  @override
  String get shipmentNone => 'Zid el société w numéro el suivi';

  @override
  String get shipmentCarrier => 'Société mta3 el livraison';

  @override
  String get shipmentTracking => 'Numéro el suivi';

  @override
  String get shipmentPackages => '9addeh men colis';

  @override
  String get shipmentSave => 'Sajjel';

  @override
  String get shipmentSaved => 'El expédition tsajlet';

  @override
  String shipmentLine(String carrier, String tracking, int packages) {
    String _temp0 = intl.Intl.pluralLogic(
      packages,
      locale: localeName,
      other: '$packages colis',
      one: '1 colis',
    );
    return '$carrier · $tracking · $_temp0';
  }

  @override
  String get printLabel => 'Étiquette PDF';

  @override
  String labelFrom(String shop) {
    return 'Min: $shop';
  }

  @override
  String get labelTo => 'Ila :';

  @override
  String labelCod(String amount) {
    return 'Cash ki tousel: $amount';
  }

  @override
  String labelPackage(int index, int count) {
    return 'Colis $index/$count';
  }

  @override
  String get cashTitle => 'El flous';

  @override
  String get cashExpectedTotal => 'Mazel yetkhallas';

  @override
  String get cashAwaitingTotal => '3and el livreur';

  @override
  String get cashSettledTotal => 'Wosloulek';

  @override
  String get cashAwaitingList => 'Commandes testanna el flous mel livreur';

  @override
  String get cashAwaitingEmpty => 'Ma famma 7atta flous 3and el livreur';

  @override
  String get recordSettlement => 'Sajjel el flous elli woslou';

  @override
  String recordSettlementCount(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commandes',
      one: '1 commande',
    );
    return 'Sajjel $_temp0 · $amount';
  }

  @override
  String get settlementReference => 'Référence (virement, bon…)';

  @override
  String settlementRecorded(String amount) {
    return 'Tsajjel: $amount woslouk';
  }

  @override
  String get settlementsPast => 'El flous elli woslet';

  @override
  String settlementLine(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commandes',
      one: '1 commande',
    );
    return '$_temp0 · $date';
  }

  @override
  String get orderUpdated => 'Tbaddel';

  @override
  String ordersUnseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commandes tbaddlou',
      one: '1 commande tbaddlet',
    );
    return '$_temp0';
  }

  @override
  String get orderTracking => 'Win wosslet';

  @override
  String get ruleRequestOpen =>
      'Famma talab fi west el khedma 3al commande hedhi';

  @override
  String get ruleReturnWindowClosed =>
      'Wfa el w9t eli tnajem tbalegh fih 3la mochkla';

  @override
  String get ruleInvalidRequest =>
      'Barcha tsawer (5 akther 7aja) wela soum ghalet';

  @override
  String get requestCancelOrder => 'Nheb nelghi el commande';

  @override
  String get requestCancelLine => 'Nheb na77i produit';

  @override
  String get requestReport => 'Famma mochkla';

  @override
  String get requestTitle => 'Talab';

  @override
  String get requestKindCancelOrder => 'Ilgha2 el commande';

  @override
  String get requestKindCancelLine => 'Ilgha2 el produit';

  @override
  String get requestKindReport => 'Mochkla fel commande';

  @override
  String get reasonChangedMind => 'Baddalt rayi';

  @override
  String get reasonMistake => 'Ghlot fi charyen';

  @override
  String get reasonTooSlow => 'Btat barcha';

  @override
  String get reasonDamaged => 'Mkasser wela mfassed';

  @override
  String get reasonMissing => 'Na9es produit';

  @override
  String get reasonIncorrect => 'Mouch el produit elli chrito';

  @override
  String get reasonNotAsDescribed => 'Mouch kima fel live';

  @override
  String get reasonOther => '7aja okhra';

  @override
  String get requestReason => '3lech?';

  @override
  String get requestDetails => 'Fasser chnowa sar';

  @override
  String get requestWhichProduct => 'Ama produit?';

  @override
  String get requestAllProducts => 'El commande lkol';

  @override
  String get requestWantsReturn => 'Nheb nraja3 el colis';

  @override
  String get requestAddPhoto => 'Zid taswira';

  @override
  String requestPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tsawer',
      one: '1 taswira',
      zero: 'Ma famma 7atta taswira',
    );
    return '$_temp0';
  }

  @override
  String get requestSend => 'Ab3ath';

  @override
  String get requestSent => 'El talab wsel lel boutique';

  @override
  String get requestStatusPending => 'Testanna jaweb el boutique';

  @override
  String get requestStatusAccepted => 'El boutique 9blet';

  @override
  String get requestStatusRefused => 'El boutique rafdhet';

  @override
  String get requestStatusDisputed => '3and FripiLive bech ychouf';

  @override
  String get requestStatusResolved => 'Tsakker';

  @override
  String get requestStatusWithdrawn => 'Tna77a';

  @override
  String requestSellerNote(String note) {
    return 'Jweb el boutique: $note';
  }

  @override
  String requestRefund(String amount) {
    return 'Flous rajja3hom: $amount';
  }

  @override
  String requestReportUntil(String date) {
    return 'Tnajem tbalagh 3la mochkla 7atta $date';
  }

  @override
  String get requestWithdraw => 'Na77i el talab';

  @override
  String get requestEscalate => 'Nheb FripiLive ychouf';

  @override
  String get requestEscalated => 'El talab teb3ath lel FripiLive';

  @override
  String get requestAccept => 'E9bel';

  @override
  String get requestRefuse => 'Orfodh';

  @override
  String get requestRefuseHint => '3lech rfadht? (3 7rouf 3al a9al)';

  @override
  String get requestAcceptNote => 'Kelma lel client (ikhtiyari)';

  @override
  String get requestAnswered => 'El jaweb tb3ath';

  @override
  String get requestResolve => 'Sajjel el flous elli rajja3thom';

  @override
  String get requestRefundAmount => '9addeh rajja3t (DT, 0 ken ma famma)';

  @override
  String get requestResolved => 'Tsajjel';

  @override
  String get requestMessages => 'Messages';

  @override
  String get requestMessageHint => 'Ekteb message…';

  @override
  String get requestNoMessages => 'Ma famma 7atta message';

  @override
  String get requestBadge => 'Talab';

  @override
  String get stageRequests => 'Talabat';

  @override
  String get shopReturnWindow => '9adeh yab9a client periode bech yrajja3 ';

  @override
  String get shopReturnWindowHelp =>
      '9addeh men nhar ba3d el livraison ynajem yballegh 3la mochkla. 0 = ma famech tarji3.';

  @override
  String get financeOpen => 'El 7sebet mte3i';

  @override
  String get financeTitle => 'El 7sebet';

  @override
  String get financeRangeToday => 'El yom';

  @override
  String get financeRangeWeek => 'Ekher 7 eyyem';

  @override
  String get financeRangeMonth => 'El chhar hedha';

  @override
  String get financeRangeYear => 'El 3am hedha';

  @override
  String get financeRangeAll => 'Mel lowel';

  @override
  String get financeAllLives => 'El lives lkol';

  @override
  String get financeLiveHint =>
      'Ki tekhtar live wa7ed, el masarif ma yetel3ouch fel 7seb.';

  @override
  String financeOrderCount(int count) {
    return '$count commande';
  }

  @override
  String get financeTotalValue => '9imet el commandes lkol';

  @override
  String get financeConfirmed => 'Commandes confirmé';

  @override
  String get financeActive => 'Mazelet fi thniya (taqdir)';

  @override
  String get financeDelivered => 'Cash dkhal';

  @override
  String get financeCourier => 'Menhom eli 9abdhou el livreur';

  @override
  String get financeDeliveryCost => 'Masarif el livraison';

  @override
  String get financeOtherCost => 'Masarif okhrin';

  @override
  String get financeDiscounts => 'Remises';

  @override
  String get financeRefunds => 'Flous raj3et lel chari';

  @override
  String get financeCancelled => 'Commandes bottlou';

  @override
  String get financeRefused => 'Rafdhouhom 3and el livraison';

  @override
  String get financeReturned => 'Raj3in wala rj3ou';

  @override
  String get financeNet => 'Ereba7 esafi';

  @override
  String get financeStatsTitle => 'Statistiques';

  @override
  String get financeStepDay => 'B nhar';

  @override
  String get financeStepWeek => 'B jom3a';

  @override
  String get financeStepMonth => 'B chhar';

  @override
  String get financeStepYear => 'B 3am';

  @override
  String financeBucket(int count, String amount) {
    return '$count commande · $amount';
  }

  @override
  String get financeExpensesTitle => 'El masarif';

  @override
  String get financeExpensesEmpty => 'Mazelt ma ktebt 7atta masrouf.';

  @override
  String get financeAddExpense => 'Zid masrouf';

  @override
  String get expenseDelivery => 'Livraison';

  @override
  String get expensePackaging => 'Emballage';

  @override
  String get expenseOther => 'Okhrin';

  @override
  String get expenseCategory => 'Chnowa';

  @override
  String get expenseAmount => 'El mablagh (DT)';

  @override
  String get expenseNote => 'Mole7dha (ken t7eb)';

  @override
  String expenseDate(String date) {
    return 'Nhar: $date';
  }

  @override
  String get expenseSave => 'Sajjel';

  @override
  String get expenseDelete => 'Fasakh el masrouf';

  @override
  String get expenseAdded => 'El masrouf tsajjel';

  @override
  String get expenseInvalid => 'Ekteb mablagh s7i7';

  @override
  String get ruleAlreadySeller => 'Enti deja baye3';

  @override
  String get ruleApplicationOpen => 'Talab mte3ek mazel yestanna fel mouraj3a';

  @override
  String get sellerApplyTile => 'Walli baye3 3al FripiLive';

  @override
  String get sellerApplyTileHint => 'Ab3ath talab w nrodou 3lik';

  @override
  String get sellerApplyTitle => 'Talab bech twalli baye3';

  @override
  String get sellerApplyIntro =>
      'Nchoufou talab mte3ek b yedna. Ki ne9eblouh, tet7al el boutique mte3ek w tnajjem ta3mel lives.';

  @override
  String get sellerApplyShopName => 'Esm el boutique';

  @override
  String get sellerApplyPhone => 'Noumrou el telifoun';

  @override
  String get sellerApplyGovernorate => 'El wilaya';

  @override
  String get sellerApplyKindIndividual => 'Chakhs';

  @override
  String get sellerApplyKindCompany => 'Charika';

  @override
  String get sellerApplyBusinessName => 'Esm echarika';

  @override
  String get sellerApplyRegistration => 'Noumrou et-tasjil (RNE)';

  @override
  String get sellerApplyIdFront => 'Taswira 9odameya lel carte d\'identité';

  @override
  String get sellerApplyIdBack => 'Taswira mel lteli mta3 el carte';

  @override
  String get sellerApplySelfie => 'Selfie bel carte (ken t7eb)';

  @override
  String get sellerApplyPrivacy =>
      'Tsawer el carte ma yrahomch ken enti w fari9 FripiLive.';

  @override
  String get sellerApplySend => 'Ab3ath et-talab';

  @override
  String get sellerApplySent => 'Talab mte3ek wsel';

  @override
  String get sellerStatusPending => 'Talab mte3ek yestanna fel mouraj3a';

  @override
  String get sellerStatusApproved =>
      'Mabrouk! Talab mte3ek te9bel, enti tawa bayya3';

  @override
  String get sellerStatusRefused => 'Talab mte3ek ma te9belech';

  @override
  String sellerStatusReason(String reason) {
    return 'Es-sabab: $reason';
  }

  @override
  String get sellerApplyAgain => '3awed ab3ath talab';

  @override
  String get sellerVerified => 'Bayya3 mwatha9';

  @override
  String get sellerStartSelling => 'Abda bi3';

  @override
  String get summaryTitle => 'Molakhes el live';

  @override
  String get summaryDuration => 'El modda';

  @override
  String get summaryPeakViewers => 'Akther 3dad tfarrjou m3a b3adhhom';

  @override
  String get summaryOrderValue => '9imet el byou3';

  @override
  String get summaryDeliveryFees => 'Masarif el livraison (taqdir)';

  @override
  String get summaryRequests => 'Talabet Buy Now';

  @override
  String get summaryConversion => 'Men el metfarjin chrew';

  @override
  String get summaryComments => 'Commentaires';

  @override
  String get summaryReactions => 'Reactions';

  @override
  String summarySold(int count) {
    return 'Elli tbe3 ($count)';
  }

  @override
  String summaryUnsold(int count) {
    return 'Elli ma tbe3ch ($count)';
  }

  @override
  String get summaryAuctions => 'Nata2ej el mazed';

  @override
  String summaryAuctionWon(String amount, int bidders) {
    return '$amount · $bidders mozaydin';
  }

  @override
  String get summaryAuctionNoWinner => 'Ma chrahech 7ad';

  @override
  String summaryBuyers(int count) {
    return 'El charin ($count)';
  }

  @override
  String summaryBuyerLine(int count, String amount) {
    return '$count 7weyej · $amount';
  }

  @override
  String get summaryPrepareOrders => '7adher el commandes';

  @override
  String get summaryNothing => 'Ma tba3 chay fel live hedha.';

  @override
  String get analyticsOpen => 'Statistiques mte3i';

  @override
  String get analyticsTitle => 'Statistiques';

  @override
  String get analyticsSales => 'El bi3';

  @override
  String analyticsPrevious(String amount) {
    return '9bal: $amount';
  }

  @override
  String get analyticsOrders => 'Commandes';

  @override
  String get analyticsCompleted => 'Commandes wosslet';

  @override
  String get analyticsProducts => '7weyej tba3ou';

  @override
  String get analyticsAverageOrder => 'Mo3addel les commandes';

  @override
  String get analyticsAverageAuction => 'Mo3addel soum el mazed';

  @override
  String get analyticsConfirmation => 'Nesbet et-ta2kid';

  @override
  String get analyticsDelivery => 'Nesbet el livraison en-nej7a';

  @override
  String get analyticsCancellation => 'Nesbet el commandes elli tbattlou';

  @override
  String get analyticsRefusal => 'Nesbet er-rafdh 3and el bab';

  @override
  String get analyticsReturn => 'Nesbet el raj3in';

  @override
  String get analyticsRepeat => 'Des clients rja3ou chrew marra okhra';

  @override
  String get analyticsTopLives => 'A7sen lives';

  @override
  String get analyticsTopCategories => 'A7sen catégories';

  @override
  String get analyticsEmpty => 'Mazel ma famma 7atta commande fel modda hedhi.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsTile => 'Notifications';

  @override
  String notificationsUnread(String count) {
    return '$count jdod';
  }

  @override
  String get notificationsEmpty => 'Mafamma 7atta notification ltaw';

  @override
  String get notificationPrefsTitle => 'Chnowa t7eb yousslek';

  @override
  String get notificationGroupLives => 'Lives mta3 el vendeurs eli taba3 fehom';

  @override
  String get notificationGroupAuctions => 'Enchères (7ad 3adda 3lik, rba7t)';

  @override
  String get notificationGroupOrders => 'Mochtarayet w talabiyet';

  @override
  String get notificationGroupSelling => 'Bi3 (stock 9lil, demande vendeur)';

  @override
  String get notificationPushNote =>
      'Les notifications 3al telephone yemchiw ki ykoun el serveur jehez. Tawa tal9ahom lahna.';

  @override
  String notifFollowedLive(String title) {
    return 'Live bda tawa: $title';
  }

  @override
  String notifLiveScheduled(String title, String when) {
    return 'Live jdid mbarmej: $title ($when)';
  }

  @override
  String notifLiveReminder(String title) {
    return 'Ba3d se3a yebda el live: $title';
  }

  @override
  String notifPurchaseConfirmed(String amount) {
    return 'Mabrouk! El produit mte3ek b $amount';
  }

  @override
  String notifOutbid(String amount) {
    return '7ad fetek : $amount';
  }

  @override
  String notifAuctionWon(String amount) {
    return 'Rba7t el mazed b $amount';
  }

  @override
  String notifOrderUpdate(String number) {
    return 'Commande $number tbadlet';
  }

  @override
  String get notifRequestUpdate => 'Famma jdid 3la demande mte3ek';

  @override
  String notifLowStock(String title, String stock) {
    return 'Stock 9lil: $title (b9a $stock)';
  }

  @override
  String get notifApplicationApproved =>
      'Demande el vendeur t9eblet, tnajem tebda tbi3';

  @override
  String get notifApplicationRefused =>
      'Demande el vendeur ma t9ebletech, chouf el sbab';

  @override
  String get ruleLimitReached => 'Wselt lel 7add. Na77i 7aja 9bal ma tzid.';

  @override
  String get follow => 'Tba3';

  @override
  String get unfollow => 'Tba3t';

  @override
  String followerCount(String count) {
    return '$count yetba3ou';
  }

  @override
  String get shareShop => 'Partagi el boutique';

  @override
  String get shareLive => 'Partagi el live';

  @override
  String shareShopText(String name, String link) {
    return 'Chouf el boutique $name 3la FripiLive: $link';
  }

  @override
  String shareLiveText(String title, String link) {
    return 'Live $title 3la FripiLive: $link';
  }

  @override
  String get bookmark => 'Sajjel';

  @override
  String get unbookmark => 'Msajjel';

  @override
  String get followingLiveNow => 'Live tawa';

  @override
  String get followingUpcoming => 'Jeyin';

  @override
  String get followingBookmarkedItems => 'Produits msajlin';

  @override
  String get followingBookmarkedLives => 'Lives msajlin';

  @override
  String get followingSavedSearches => 'Recherches msajlin';

  @override
  String get followingNothingYet =>
      'Taba3 vendeurs, sajel produits w lives, w yodhhrou lehna.';

  @override
  String get saveSearch => 'Sajel el recherche';

  @override
  String get saveSearchName => 'Esm el recherche';

  @override
  String get saveSearchDone => 'Tsajlet';

  @override
  String get deleteSavedSearch => 'Afsa5';

  @override
  String get ruleAlreadyReviewed => '3titou ra2yek 3al commande hedhi 9bal';

  @override
  String get ruleInvalidReview =>
      'Thabbet: najmet men 1 l 5, 1000 7arf w 3 tsawer akther 7aja';

  @override
  String notifReviewReceived(String stars, String number) {
    return 'Ta9yim jdid $stars★ 3la commande $number';
  }

  @override
  String get reviewsTitle => 'Ta9yimet';

  @override
  String get reviewNone => 'Famech ta9yimet';

  @override
  String reviewAverage(String average, String count) {
    return '$average ($count avis)';
  }

  @override
  String reviewVerifiedBuyer(String name) {
    return '$name · chrat w wsoltlou';
  }

  @override
  String reviewSellerReply(String reply) {
    return 'Jweb el vendeur: $reply';
  }

  @override
  String get reviewReply => 'Jaweb';

  @override
  String get reviewReplyDone => 'Jawebek teb3ath';

  @override
  String get reviewReport => 'Signali';

  @override
  String get reviewReportDone => 'Wsel lel equipe, ychoufouh';

  @override
  String get reviewWrite => '9ayyem el commande';

  @override
  String get reviewMine => 'Ra2yek';

  @override
  String get reviewStars => 'Njoum (lazem)';

  @override
  String get reviewQuality => 'Qualité el produit';

  @override
  String get reviewCommunication => 'Ta3amol el vendeur';

  @override
  String get reviewPackaging => 'Taghlif';

  @override
  String get reviewAccuracy => 'Kima fel description';

  @override
  String get reviewBody => 'Ektib rayek (ikhtiyari)';

  @override
  String get reviewSend => 'Ab3ath';

  @override
  String get reviewDone => 'Ya3tik sa77a 3la ra2yek';

  @override
  String get homeCategories => 'El categories';

  @override
  String get homePopularSellers => 'El bayya3a el ma3roufin';

  @override
  String get homeTrendingSellers => 'Tal3in el jem3a hedhi';

  @override
  String get homeNewSellers => 'Bayya3a jdod';

  @override
  String get filterTitle => 'Filtri';

  @override
  String get filterGovernorate => 'Wilayet el bayya3';

  @override
  String get filterAnyGovernorate => 'Kol el wilayet';

  @override
  String get filterRating => 'Taqyim el bayya3';

  @override
  String get filterAny => 'Ay wa7ed';

  @override
  String filterRatingAtLeast(String stars) {
    return '$stars+ ★';
  }

  @override
  String get filterFormat => 'Kifech yetba3';

  @override
  String get filterMinPrice => 'Soum men (DT)';

  @override
  String get filterMaxPrice => 'Soum ila (DT)';

  @override
  String get filterClear => 'Fassa5 el kol';

  @override
  String get filterApply => 'Warri';

  @override
  String get discoveryProducts => 'Produits';

  @override
  String get filterRemove => 'Na77i el filtre';

  @override
  String get reasonFollowed => 'Baye3 taba3 fih';

  @override
  String get reasonInterest => 'Kif el 7wayej elli t7ebhom';

  @override
  String get reasonSimilar => 'Kif el bayya3a elli taba3 fehom ';

  @override
  String get reasonNewSeller => 'Baye3 jdid';

  @override
  String get performanceTitle => 'Tartibek fel app';

  @override
  String performanceScore(String score) {
    return '$score / 100';
  }

  @override
  String get performanceHint =>
      'Mebni 3al ta9yim, el livraison, el annulations, el chikayet w el followers fi 90 youm lekhrin.';

  @override
  String get performanceRating => 'Taqyim';

  @override
  String get performanceRatingFew => 'Mazel (lazem 3 avis)';

  @override
  String get performanceDelivery => 'Livraison nej7a';

  @override
  String get performanceCancels => 'Annulations mta3ek';

  @override
  String get performanceComplaints => 'Chikayet m9boula';

  @override
  String get performanceFollowers => 'Followers';

  @override
  String get ruleBlocked => 'Ma tnajjemch tab3ath: famma blocage binkom';

  @override
  String get ruleInvalidMessage => 'El message lazem bin 1 w 1000 7arf';

  @override
  String get messagesTitle => 'Messages';

  @override
  String get messagesEmpty => 'Mafamma 7atta conversation';

  @override
  String messagesUnread(String count) {
    return '$count jdod';
  }

  @override
  String get messageHint => 'Ekteb message...';

  @override
  String get messageSend => 'Ab3ath';

  @override
  String get messageSeller => 'Ab3ath message';

  @override
  String get messageBuyer => 'Ab3ath lel client';

  @override
  String get messageAttachItem => 'Zid produit';

  @override
  String get messagePickItem => 'A5tar produit';

  @override
  String messageAboutOrder(String number) {
    return '3la el commande #$number';
  }

  @override
  String get messageBlock => 'Bloqui';

  @override
  String get messageUnblock => 'Na77i el blocage';

  @override
  String get messageBlockedBanner =>
      'Bloquit el 3abd hedha. Ma ynajjemch yab3athlek.';

  @override
  String get messageReport => 'Signali';

  @override
  String get messageReportDone => 'Wsel el signalement, merci';

  @override
  String get messageNoReply =>
      'El bayya3 ynajjem yjewbek ken bdit inti wela 3andkom commande';

  @override
  String get notificationGroupMessages => 'Messages';

  @override
  String notifMessage(String name, String preview) {
    return '$name: $preview';
  }

  @override
  String get ruleInvalidFlashSale =>
      'El ta5fidh, el kammiya w el wa9t lazem ykounou s7a7';

  @override
  String get ruleFlashSaleRunning => 'Famma ta5fidh sari3 deja fel live hedha';

  @override
  String get flashSaleStart => 'Ebda ta5fidh sari3';

  @override
  String get flashKindPercent => 'Pourcentage';

  @override
  String get flashKindAmount => 'Montant (DT)';

  @override
  String get flashValuePercent => '9addech % tna9es';

  @override
  String get flashValueAmount => '9addech tna9es (DT)';

  @override
  String get flashQuantity => '9addech men 9it3a bel soum hedha';

  @override
  String get flashDuration => 'El wa9t';

  @override
  String flashMinutes(int count) {
    return '$count d9i9a';
  }

  @override
  String flashPreview(String price) {
    return 'Soum jdid: $price';
  }

  @override
  String get flashSaleGo => 'Ebda';

  @override
  String get flashSaleEnd => 'Wa9ef';

  @override
  String flashSaleTitle(String title) {
    return 'ta5fidh sari3: $title';
  }

  @override
  String flashLeft(int count) {
    return '$count ba9in bel soum hedha';
  }

  @override
  String flashOff(int percent) {
    return '-$percent%';
  }

  @override
  String get ruleInvalidCoupon => 'El code, el ta5fidh wala el modda moch s7a7';

  @override
  String get ruleCouponCodeTaken => 'El code hedha 3andek deja';

  @override
  String get ruleCouponNotValid => 'El code hedha moch s7i7 wala wfé';

  @override
  String get ruleCouponMinimum => 'El commande ta7t el minimum mta3 el code';

  @override
  String get ruleCouponUsedUp => 'El code hedha ma3adch yesta3mel';

  @override
  String get ruleCouponFollowersOnly =>
      'El code hedha ken lel nes elli taba3 fel boutique';

  @override
  String get couponsTitle => 'Codes promo';

  @override
  String get couponsEmpty =>
      'Ma3andekch codes promo. A3mel wa7ed lel clients mte3ek.';

  @override
  String get couponNew => 'Code jdid';

  @override
  String get couponCodeLabel => 'El code (3 l 20 7arf wala ra9m)';

  @override
  String get couponMinLabel => 'Minimum mta3 el commande (DT, ikhtiyari)';

  @override
  String get couponMaxUsesLabel => '9addech men marra tosta3mel(ikhtiyari)';

  @override
  String get couponDaysLabel => 'Modet sala7eya';

  @override
  String couponDays(int count) {
    return '$count youm';
  }

  @override
  String get couponOnce => 'Marra wa7da l kol client';

  @override
  String get couponFollowers => 'Ken lel nes elli taba3 faya';

  @override
  String get couponCreate => 'A3mel el code';

  @override
  String couponUses(int count) {
    return 'Testa3mel $count marrat';
  }

  @override
  String couponUsesOf(int count, int max) {
    return 'Testa3mel $count/$max marrat';
  }

  @override
  String couponExpires(String date) {
    return 'Youfa $date';
  }

  @override
  String get couponOff => 'Wfé wala msakker';

  @override
  String couponMinShort(String amount) {
    return 'Min $amount';
  }

  @override
  String get couponFollowersShort => 'Ken lel followers ';

  @override
  String get checkoutCouponLabel => 'Code promo';

  @override
  String get checkoutCouponApply => 'Tabba9';

  @override
  String get checkoutCouponRemove => 'Na7i el code';

  @override
  String orderDiscount(String code) {
    return 'Ta5fidh ($code)';
  }

  @override
  String get ruleInvalidOffer =>
      'Essoum lazem ykoun men nos soum el 7aja w a9al menou';

  @override
  String get ruleOfferClosed => 'El offre hedhi wfét wala jéha jweb';

  @override
  String get ruleOfferAlreadyOpen => '3andek deja offre 3al 7aja hedhi';

  @override
  String get offerMake => 'A3ti soumek';

  @override
  String offerRegular(String price) {
    return 'Soumha: $price';
  }

  @override
  String offerRange(String min, String price) {
    return 'Bin $min w a9al men $price';
  }

  @override
  String offerTheirs(String amount) {
    return 'Offre mta3ou: $amount';
  }

  @override
  String get offerAmountLabel => 'Es-soum (DT)';

  @override
  String get offerSend => 'Ab3ath';

  @override
  String get offerSent => 'Offre tba3thet lel baye3';

  @override
  String offerPending(String amount) {
    return 'Offre $amount · testanna fil baye3';
  }

  @override
  String offerCountered(String amount) {
    return 'El baye3 y9ollek $amount';
  }

  @override
  String get offerWithdraw => 'Na77i';

  @override
  String get offerAccept => '9bel';

  @override
  String get offerReject => 'Rfadh';

  @override
  String get offerCounter => 'A3ti soum e5er';

  @override
  String get offerCounterTitle => 'Soum e5er';

  @override
  String offerAccepted(String amount) {
    return 'Tfehmtou! El 7aja m7jouza b $amount';
  }

  @override
  String get sellerOffersTab => 'Offres';

  @override
  String get sellerOffersEmpty => 'Ma famma 7atta offre';

  @override
  String sellerOfferLine(String name, String amount, String price) {
    return '$name y9ollek $amount (soumha $price)';
  }

  @override
  String sellerOfferCountered(String name, String amount) {
    return '$name: 9otlou $amount, testanna fih';
  }

  @override
  String notifOfferReceived(String amount, String title) {
    return 'Offre jdida $amount 3la $title';
  }

  @override
  String notifOfferCountered(String amount, String title) {
    return 'El bayya3 y9ollek $amount 3la $title';
  }

  @override
  String notifOfferAccepted(String title, String amount) {
    return 'Offre ma9boula: $title b $amount';
  }

  @override
  String notifOfferRejected(String title) {
    return 'Offre marfoudha: $title';
  }

  @override
  String get ruleCouponReturningOnly =>
      'El code hedha ken lel nes elli 3andhom commande wfet m3a el boutique';

  @override
  String get ruleInvalidLoyalty => 'Thabbet fil 3adad, fil ta5fidh w fil modda';

  @override
  String get couponReturning => 'Ken lel clients elli rj3ou';

  @override
  String get couponReturningShort => 'Clients fidèles';

  @override
  String get loyaltyTitle => 'Points w badges';

  @override
  String loyaltyPoints(int count) {
    return '$count points';
  }

  @override
  String loyaltyNext(int missing, String badge) {
    return 'Mazelek $missing points 3al badge $badge';
  }

  @override
  String get loyaltyNotMoney =>
      'El points cadeaux bark: ma yetbadlouch b flous w ma yetna9lou l 7add.';

  @override
  String get loyaltyRewards => 'Codes cadeaux';

  @override
  String get loyaltyRewardUsed => 'Esta3maltou';

  @override
  String get loyaltyHistory => 'Tarikh el points';

  @override
  String get loyaltyEmpty =>
      'Ma3andek 7atta point. Kol dinar tkhallsou f commande wfét = 1 point.';

  @override
  String loyaltyEarned(String shop) {
    return 'Commande m3a $shop';
  }

  @override
  String get loyaltyReversed => 'Commande retour';

  @override
  String get badgeFirstOrder => 'Awel commande';

  @override
  String get badgeBronze => 'Bronze';

  @override
  String get badgeSilver => 'Argent';

  @override
  String get badgeGold => 'Or';

  @override
  String get sellerLoyaltyTitle => 'Fidélité';

  @override
  String loyaltyReturningBuyers(int returning, int total) {
    return '$returning men $total clients raj3ou';
  }

  @override
  String loyaltyReturningOrders(int returning, int total) {
    return '$returning men $total commandes jew men clients raj3ou';
  }

  @override
  String get loyaltyProgramTitle => 'Programme fidélité';

  @override
  String get loyaltyProgramHelp =>
      'Kol ma client ykammel 3adad men el commandes m3ak, ya5ou code cadeau lih wa7dou.';

  @override
  String get loyaltyActive => 'Programme ye5dem';

  @override
  String get loyaltyOrdersLabel => 'Kol 9addech men commande';

  @override
  String get loyaltySaved => 'Tsajjel';

  @override
  String notifLoyaltyReward(String shop, String code) {
    return 'Cadeau men $shop: code $code';
  }

  @override
  String get ruleMuted => 'Il baye3 saktek chwaya, ma tnajjemch tekteb tawa';

  @override
  String get ruleBlockedWord => 'Fama kelma mamnou3a fi commentaire mte3ek';

  @override
  String get ruleInvalidBlockedWord => 'Kelma wa7da, men 2 l 30 7arf';

  @override
  String get ruleInvalidMute => 'Ekhtar 5, 15 wala 60 d9i9a';

  @override
  String get ruleVerifiedBuyersOnly =>
      'Hal live lel clients elli wosletlhom commande 9bal bark';

  @override
  String get ruleInvalidPoll =>
      'Sou2al w men 2 l 4 ajouba (40 7arf l kol jaweb)';

  @override
  String get rulePollOpen => 'Fama istetle3 ma7loul, sakrou 9bal';

  @override
  String get rulePollClosed => 'istetle3 tsakkar';

  @override
  String get audienceTab => 'Jomhour';

  @override
  String viewersTitle(int count) {
    return 'Elli ytfarrjou ($count)';
  }

  @override
  String get viewersEmpty => '7atta 7ad ma da5el ltaw';

  @override
  String get viewerVerified => 'Mwatha9';

  @override
  String viewerMutedUntil(String time) {
    return 'Msaktinek 7atta $time';
  }

  @override
  String muteFor(int minutes) {
    return 'Saket $minutes d9aye9';
  }

  @override
  String get unmuteViewer => 'Na77i el taskit';

  @override
  String get blockViewer => 'Bloki';

  @override
  String get viewerBlockedDone => 'Tbloka: ma ynajjemch yekteb wala yechri';

  @override
  String get verifiedOnlyTitle => 'El chra lel clients el mwath9in bark';

  @override
  String get verifiedOnlySubtitle => 'Elli wosletlhom commande 9bal';

  @override
  String get blockedWordsButton => 'Klem mamnou3';

  @override
  String get blockedWordsTitle => 'Klem mamnou3 fil chat';

  @override
  String get blockedWordHint => 'Kelma';

  @override
  String get blockedWordAdd => 'Zid';

  @override
  String get blockedWordsEmpty => 'Ma famma 7atta kelma';

  @override
  String get newPollButton => 'Istetle3 jdid';

  @override
  String get pollQuestionLabel => 'Esou2al';

  @override
  String pollOptionLabel(int n) {
    return 'Jaweb $n';
  }

  @override
  String get pollAddOption => 'Zid jeweb';

  @override
  String get pollStart => 'Ab3ath';

  @override
  String get pollClose => 'Sakker';

  @override
  String pollVotes(int count) {
    return '$count vote';
  }

  @override
  String get pollClosedLabel => 'Tsakkar';

  @override
  String get chatFilterAll => 'Kol chay';

  @override
  String get chatFilterQuestions => 'As2la';

  @override
  String get chatFilterBuyers => 'Elli chraw';

  @override
  String get hideMessage => 'Khabbi';

  @override
  String get showMessage => 'Warri';

  @override
  String get hiddenLabel => 'makhfi';

  @override
  String mutedNotice(String time) {
    return 'El bayya3 saktek 7atta $time';
  }

  @override
  String get verifiedOnlyNotice =>
      'El chra lel clients elli wosletlhom commande 9bal';

  @override
  String get statsTitle => 'Ar9am el live';

  @override
  String get openLiveStats => 'Ar9am';

  @override
  String get statsViewers => 'Ytfarrjou tawa';

  @override
  String get statsDuration => '9adech 3add';

  @override
  String get statsProducts => 'Produits mobe3';

  @override
  String get statsActiveOrders => 'Commandes mazelou mechyin';

  @override
  String get statsGross => '9imet el commandes (ta9diri)';

  @override
  String get statsAuction => 'Men el mazadet (ta9diri)';

  @override
  String get statsFixed => 'Men Buy now (ta9diri)';

  @override
  String get statsNewFollowers => 'Followers jdod';

  @override
  String get statsShares => 'Partages';

  @override
  String get statsTopBuyers => 'A7sen clients';

  @override
  String get statsBidders => 'Yzaydou tawa';

  @override
  String get statsStock => 'Stock ba9i';

  @override
  String get analyticsTopProducts => 'A7sen produits';

  @override
  String get analyticsConversion => 'Men elli tfarrjou l elli chraw';

  @override
  String get analyticsNewFollowers => 'Followers jdod';

  @override
  String liveConversionShort(String percent) {
    return '$percent chraw';
  }

  @override
  String get ruleReservationLimit =>
      '3andek barcha 7ajet mazelt ma tconfirmach. Confirmi commandetek 9bal';

  @override
  String get ruleAccountRestricted => 'Hesabek mamnou3 mel chari tawa';

  @override
  String get ruleTooManyRequests => 'Barcha fard wa9t, stanna chwaya w 3awed';

  @override
  String get ruleInvalidAppeal => 'Ekteb mel 10 lel 500 7arf';

  @override
  String get ruleAppealOpen => '3andek talab mazel ma jewbouch';

  @override
  String get trustTile => 'Hesabi w chari';

  @override
  String trustReservations(int open, int limit) {
    return '$open/$limit 7ajet mestanyin confirmation';
  }

  @override
  String get trustGood => 'Hesabek mrigel';

  @override
  String get trustRestricted =>
      'Hesabek m7added: tnajjem ta7jez 7aja 9lila barka 9bal ma tconfirmi';

  @override
  String get trustBlocked =>
      'Hesabek mamnou3 mel chari, el mozeyda w el offres';

  @override
  String trustUntil(String date) {
    return '7atta $date';
  }

  @override
  String get trustWhy =>
      'El 7add ytla3 ki el colis yeterfadh wala commande ma tetconfirmach. Confirmi commandetek w 5oudh el colis bech yarja3 el limite';

  @override
  String get trustAppeal => 'Nchouf ghalta? Ab3ath talab';

  @override
  String get trustAppealHint => '9olna 3lech t7eb nrajj3ou el limite';

  @override
  String get trustAppealSend => 'Ab3ath';

  @override
  String get trustAppealOpen => 'Talabek wsel, nraj3ouh fi a9rab wa9t';

  @override
  String get trustAppealAnswered => 'Jewebna 3la talabek';

  @override
  String get ruleInvalidAutoBid => 'El max lazem bin 0 w 100 000 DT';

  @override
  String get autoBidOpen => 'Mozeyda auto';

  @override
  String get autoBidTitle => 'Mozeyda automatique';

  @override
  String get autoBidHelp =>
      'N7otlek mozeyda bi taref bi taref , 7atta limite max mte3ek. 7add ma ychouf el limite max mte3ek.';

  @override
  String get autoBidMax => 'Akther soum (DT)';

  @override
  String get autoBidSave => 'Sajjel';

  @override
  String autoBidMine(String amount) {
    return 'Auto 7atta $amount';
  }

  @override
  String get autoBidCancel => 'Na77i el auto';

  @override
  String get autoBidSaved => 'Mozeyda auto msajla';

  @override
  String get autoBidTag => 'auto';

  @override
  String get rulePreBiddingOff =>
      'El bayya3 ma 7allech el mozeyda 9bal el live 3la el 7aja hedhi';

  @override
  String get preBidOpen => 'Mozeyda 9bal';

  @override
  String get preBidTitle => 'Mozeyda 9bal el live';

  @override
  String get preBidHelp =>
      '9oul akther soum t7ebb tod5el bih. Ki tebda el mozeyda, n7otlek mozeyda wa7da 3la wa7da 7atta l max mte3ek. 7add ma ychouf el max mte3ek.';

  @override
  String preBidMine(String amount) {
    return 'Mozeyda 9bal: 7atta $amount';
  }

  @override
  String get preBidSaved => 'Mozeydtek msajla';

  @override
  String get preBidCancel => 'Na77i el mozeyda';

  @override
  String get preBidToggle => 'Mozeyda 9bal el live';

  @override
  String preBidCount(int count) {
    return '$count mzeydin';
  }

  @override
  String get openCamera => 'El camera men hna';

  @override
  String get openCameraHelp => 'Telifoun hedha ybath el live';

  @override
  String get openControls => 'Ta7akom 3an bo3ed';

  @override
  String get openControlsHelp =>
      'Telifoun theni: 3aredh montajet w el mazadet w talabiyet bla camera ';

  @override
  String get controlsBanner => 'Ta7akom 3an bo3ed · el camera fi telifoun e5er';

  @override
  String get liveOrdersTab => 'Commandes';

  @override
  String get liveOrdersEmpty =>
      'Mazelt ma t3adet 7atta commande fel live hedha';

  @override
  String checkoutJoinsPackage(String number) {
    return 'Yemchi m3a $number fel colis wa7ed: livraison bla flous';
  }

  @override
  String orderDeliveryInPackage(String number) {
    return 'Livraison (m3a $number)';
  }

  @override
  String packageWith(String number) {
    return 'Colis m3a $number';
  }

  @override
  String get techCheck => 'Test 9bal el live';

  @override
  String get checkTitle => 'Test 9bal el live';

  @override
  String get checkFrontCamera => 'Camera eli 9odemek';

  @override
  String get checkBackCamera => 'Camera eli lteli';

  @override
  String get checkCamera => 'Camera';

  @override
  String get checkMic => 'Micro';

  @override
  String get checkNetwork => 'Connexion';

  @override
  String get checkProducts => 'Produits';

  @override
  String get checkProductsHelp =>
      'Zid produits lel live walla kammel ma3louméthom';

  @override
  String checkQuality(String preset) {
    return 'Qualité: $preset';
  }

  @override
  String get checkWeakNetwork =>
      'Connexion dh3ifa: el live ynajjem yo9ef. 9arreb mel wifi walla badel blasa.';

  @override
  String get checkNoNetwork =>
      'Ma famech connexion: ma tnajjemch tebda el live.';

  @override
  String get checkAgain => '3awed el test';

  @override
  String get checkChecking => '9a3ed ntesti';

  @override
  String get checkOk => 'Behi';

  @override
  String get checkWarning => 'rod belek';

  @override
  String get checkFailed => 'Mouch 5adem';

  @override
  String get checkNoPreview => 'Ma famech apercu lel camera';

  @override
  String get rehearsalButton => 'tajerba';

  @override
  String get rehearsalTitle => 'Tajerba khassa';

  @override
  String get rehearsalBanner =>
      'Tajerba khassa: 7add ma ychoufek, w el byou3 test barka. 7atta commande ma tet3ada.';

  @override
  String get rehearsalBuy => 'Client tajribi yechri';

  @override
  String get rehearsalPin => '3arehd';

  @override
  String get rehearsalStartAuction => 'Tajrebet mozeyda';

  @override
  String get rehearsalBid => 'faux client yjareb yzeyed';

  @override
  String get rehearsalClose => 'Sakker';

  @override
  String get rehearsalNoBid => '7atta 7ad ma zed';

  @override
  String rehearsalLeader(String buyer) {
    return 'El louwel: $buyer';
  }

  @override
  String rehearsalSoldTo(String buyer) {
    return 'Tba3 l $buyer';
  }

  @override
  String get rehearsalUnsold => 'Ma tba3ch';

  @override
  String rehearsalBuyer(int n) {
    return 'Client test $n';
  }

  @override
  String rehearsalSales(int count) {
    return '$count test byou3';
  }

  @override
  String get rehearsalEnd => 'Kammel el test';

  @override
  String get liveRepeatWeekly => 'Kol jem3a';

  @override
  String get liveRepeatWeeklyHelp =>
      'Ki youfa el live, el live eli ba3dou yetbarmej wa7dou jem3a ba3d, b nafs el produits eli mazelou.';

  @override
  String get liveWeekly => 'Kol jem3a';

  @override
  String get liveCancelStopsSeries =>
      'El annulation to9ef el lives mta3 kol jem3a. Bech tfawet jem3a, badel el wa9t 5ir.';

  @override
  String interestedCount(int count) {
    return '$count mehtammin (7atouh fel favoris)';
  }

  @override
  String get webSellersOnly =>
      'El site hedha lel bayya3in barka. Bech techri, 7el l\'application FripiLive 3al telifoun.';

  @override
  String get webGoLiveFromPhone =>
      'Ebda el live mel telifoun. Hna tnajjem tetsarref fih ki yabda.';

  @override
  String get shopDeliveryDays => 'Wa9t el livraison';

  @override
  String get shopDeliveryDaysHelp =>
      '9addech men nhar tousel el commande l dar el client 3adatan. Yban fil boutique w fil live.';

  @override
  String get shopDeliveryDaysUnset => 'Ma 7addedtech';

  @override
  String deliveryDaysShort(int count) {
    return '${count}j';
  }

  @override
  String shopDeliveryTime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count iyem',
      one: 'nhar',
    );
    return 'Tousel 3adatan fi $_temp0';
  }

  @override
  String get buyChatHint => 'Es2el el boutique 3al produit…';

  @override
  String liveWinnerBought(String code) {
    return 'chra $code!';
  }

  @override
  String get liveWinnerAuction => 'rba7 el mazed!';

  @override
  String liveLeading(String name) {
    return '$name howa el a3la!';
  }

  @override
  String get liveSoundOn => 'Sout';

  @override
  String get liveSoundOff => 'Sakket el sout';

  @override
  String get liveSettings => 'Réglages';

  @override
  String get liveShareLabel => 'Partagi';

  @override
  String get liveWalletLabel => 'Commandeti';

  @override
  String get liveShopLabel => 'Boutique';

  @override
  String get liveWalletTitle => 'Commandeti f el live hedha';

  @override
  String get liveWalletEmpty =>
      'Mazelt ma chrit chay f el live hedha. Kol produit tchrih yetzed lel commande.';

  @override
  String get liveWalletCash =>
      'El khlas cash ki tousel el commande, mafamech flous fil application.';

  @override
  String get liveMyOrders => 'Commandeti el kol';

  @override
  String get liveHideChat => 'Khabbi el commentairet';

  @override
  String get liveShowChat => 'Warri el commentairet';

  @override
  String get liveLeave => 'Okhrej mel live';

  @override
  String get liveMaxBid => 'Maximum';

  @override
  String liveBuyAction(String price) {
    return 'Echri taw · $price';
  }

  @override
  String liveStockLeft(int count) {
    return 'Ba9i $count';
  }

  @override
  String get liveDeliveryExtra => '+ livraison';

  @override
  String get liveLike => '3jebni';

  @override
  String get liveMyBidTitle => 'Mozeyda mta3ek';

  @override
  String get liveWatchToWin => 'Etfarej w erba7';

  @override
  String get liveGiveaway => 'Cadeaux';

  @override
  String liveGiveawayEntries(int count) {
    return '$count msharkin';
  }

  @override
  String liveViewers(int count) {
    return '$count ytfarjou';
  }

  @override
  String get ruleAccountFrozen =>
      'Hesabek mjammed 7atta nchoufouh: el boutique, el lives, el commandet w el messaget yestannew';

  @override
  String get accountSecurityTile => 'Amen el hesab';

  @override
  String get accountSecurityFrozenShort => 'Mjammed 7atta nchoufouh';

  @override
  String get accountSecurityTitle => 'Amen el hesab';

  @override
  String get accountSecurityGoogle =>
      'Hesabek mrbout b Google, ma 3andekch mot de passe fi FripiLive. Ken nsit, wala tesra9 , wala tbaddel el telephone: rajja3 hesab Google mta3ek w odkhol mel jdid, tal9a kol chay kima howa.';

  @override
  String get signOutOthers => 'Okhrej mel telephonet lo5rin';

  @override
  String get signOutOthersHelp =>
      'Ysakker FripiLive fi kol telephone wala navigateur e5er, w hedha yeb9a.';

  @override
  String get signOutOthersConfirm => 'Nkharjouk men kol telephone e5er?';

  @override
  String get signOutOthersYes => 'Ey, okhrej';

  @override
  String get signOutOthersDone => 'Kharrejnek mel telephonet lo5rin.';

  @override
  String get reportHacked => 'Hesabi tesra9';

  @override
  String get reportHackedHelp =>
      'Njammdou el boutique, el lives w el commandet 7atta nchoufou hesabek b yeddina.';

  @override
  String get reportHackedTitle => 'Hesabek tesra9?';

  @override
  String get reportHackedBody =>
      'Ki tab3ath:\n• el lives elli yemchiw yetsakkrou\n• el boutique, el commandet el ma7loulin w el messaget yetjammdou\n• nkharjouk men kol telephone e5er\nBa3d nchoufou hesabek b yeddina w nraj3ouhoulek.';

  @override
  String get reportHackedGoogleFirst =>
      '9bal kol chay, amen hesab Google mta3ek (baddel el mot de passe).';

  @override
  String get reportHackedNote => 'Chnowa sar? (ikhtiyari)';

  @override
  String get reportHackedSend => 'Jammed hesabi';

  @override
  String get reportHackedDone => 'Jammedna hesabek. Nchoufouh w nraj3ouhlek.';

  @override
  String accountFrozenBanner(String date) {
    return 'Hesabek mjammed mel $date. El boutique, el lives, el commandet el ma7loulin w el messaget yestannew 7atta nchoufouh b yeddina.';
  }

  @override
  String get accountReleasedNote => 'Chofna hsebek w rja3 ye5dem.';

  @override
  String notifBuyRequest(
    String name,
    String code,
    String title,
    String amount,
  ) {
    return '$name theb techri $code $title b $amount';
  }

  @override
  String notifBuyRequestBackup(
    String name,
    String code,
    String title,
    String amount,
    String position,
  ) {
    return '$name theb techri $code $title b $amount (fil saf, ra9m $position)';
  }

  @override
  String notifBuyerPhone(String phone) {
    return 'Tel: $phone';
  }

  @override
  String get notifBuyerNoPhone => 'Ma 7attech noumrou';

  @override
  String get openChat => '7al chat';

  @override
  String get chatWithBuyer => 'A7ki m3a el client';

  @override
  String get talkToSeller => 'A7ki m3a el baye3';

  @override
  String get orderSentTitle => 'Commande mte3ek tba3thet';

  @override
  String get orderSentBody =>
      'B3athna lel baye3 esmek, adrestek, noumrouk w chnouwa theb techri. Tnajjem t7ki m3ah tawa.';

  @override
  String get orderSentLater => 'Ba3d';

  @override
  String orderMessageIntro(String number) {
    return 'Salam, confirmit el commande $number.';
  }

  @override
  String orderMessageName(String name) {
    return 'Esmi: $name';
  }

  @override
  String orderMessageAddress(String address) {
    return 'Adresse: $address';
  }

  @override
  String orderMessagePhone(String phone) {
    return 'Tel: $phone';
  }

  @override
  String get orderMessageWants => 'Nheb nechri:';

  @override
  String orderMessageLine(String code, String title, String price) {
    return '- 9at3a code $code ($title) b $price';
  }

  @override
  String orderMessageMore(String count) {
    return '- w $count 9ta3 okhrin';
  }

  @override
  String orderMessageTotal(String total) {
    return 'Total: $total m3a el livraison';
  }

  @override
  String get buyNowPrivacyNote =>
      'Ki tenzel 3la Echri, el bayya3 ychouf esmek w noumrou tel mte3ek.';

  @override
  String buyerJoinLine(String price) {
    return 'Dkhol fel saf · $price';
  }

  @override
  String get buyerJoinLineHint =>
      'El 9taya3 el kol mahjouzin. Ken wa7ed ma confirmach, tji 3lik.';

  @override
  String get buyerHolding => 'Kammel commande mte3ek';

  @override
  String get buyerWaiting => 'Rak fel saf, stana dourek';

  @override
  String get buyerSoldOut => 'Tba3et';

  @override
  String buyerPreBid(String price) {
    return 'Mozeyda 9bal · men $price';
  }

  @override
  String buyerPreBidMine(String price) {
    return 'Mozeydtek: $price · badel';
  }

  @override
  String get buyerAuctionSoon => 'El mazed mazel ma bdech';

  @override
  String get buyerAuctionOver => 'Kmel el mazed, stanna el 9at3a el jeya';

  @override
  String get buyerGiveaway => 'Cadeaux: etfarej w tnajjem terba7';

  @override
  String get buyerVerifiedOnly =>
      'El chra houni lel clients elli wosletlhom commande 9bal';

  @override
  String get chipFixedPrice => 'Soum fix';

  @override
  String get chipAuction => 'Mazed';

  @override
  String get chipAuctionNow => 'Mazed taw';

  @override
  String get chipAuctionOver => 'Mazed kmel';

  @override
  String get voiceTestTitle => 'Test mta3 el sout';

  @override
  String get voiceFakeEngine =>
      'Hedha test b sout mzayef: el natijet ma yes7ou chay';

  @override
  String get voiceModelTitle => 'El model mta3 el francais';

  @override
  String voiceModelAbout(String size, String free) {
    return 'Yetnazel marra bark ($size MB) w yo93od fi telifounek. Lazem $free MB fer8in.';
  }

  @override
  String voiceModelDownload(String size) {
    return 'Nazzel ($size MB)';
  }

  @override
  String voiceModelResume(String done, String size) {
    return 'Kammel el tanzil ($done men $size MB)';
  }

  @override
  String voiceModelConfirmTitle(String size) {
    return 'Tnazzel $size MB?';
  }

  @override
  String get voiceModelConfirmBody =>
      'El model yetnazel marra bark, w el sout ma yo5rejch men telifounek.';

  @override
  String voiceModelMobileData(String size) {
    return 'Rak 3al data mta3 el telifoun, mouch wifi: $size MB bech yetna7aw mel forfait.';
  }

  @override
  String voiceModelDownloading(String done, String size) {
    return '9a3ed yetnazel: $done men $size MB';
  }

  @override
  String get voiceModelInstalling => '9a3ed nthabtou w n7adhrou fih...';

  @override
  String get voiceModelReady => 'El model 7adher';

  @override
  String get voiceModelDelete => 'Fassakh el model';

  @override
  String get voiceModelNetwork =>
      'El connexion t9asset. 3awed, w ykammel men win w9ef.';

  @override
  String get voiceModelBadFile =>
      'El fichier mouch s7i7, fassa5neh. 3awed nazzlou.';

  @override
  String get voiceModelStorage =>
      'Ma najjamnech nsajlouh. Farra8 blasa fel telifoun w 3awed.';

  @override
  String get voiceMicDenied =>
      'Lazem tkhalli el app testa3mel el micro. 7ellou mel paramètres mta3 el telifoun.';

  @override
  String get voiceNoSound =>
      'El micro t7al ama ma ja 7atta sout. 3awed, w kan tet3awed 9olna.';

  @override
  String get voiceEngineFailed => 'El model wa9ef. 3awed jarreb.';

  @override
  String get voiceLiveTitle => 'Jarreb el sout';

  @override
  String get voiceLiveStart => 'Esma3ni';

  @override
  String get voiceTalkStart => 'Klem 3adi (10 d9aye9)';

  @override
  String get voiceTalkHelp =>
      'E7ki kima fi live 3adi, men 8ir 7atta commande: kol carte tetla3 hia 8alta.';

  @override
  String get voiceStop => 'Wa9ef';

  @override
  String get voiceLoading => '9a3ed n7adhrou...';

  @override
  String voiceHeardLabel(String text) {
    return 'Sma3na: $text';
  }

  @override
  String get voiceHeardNothing => 'Mazelna ma sma3na chay';

  @override
  String voiceUnderstoodLabel(String command) {
    return 'Fhemna: $command';
  }

  @override
  String get voiceUnclear => 'Mouch wadh7a, ma badalna chay';

  @override
  String get voiceNoCommand => 'Mahich commande';

  @override
  String voiceDelayLabel(String seconds) {
    return 'El wa9t: $seconds s';
  }

  @override
  String voiceLiveCount(String time, String cards) {
    return '$time, $cards cartes';
  }

  @override
  String get voiceCameraOn => '7ell el camera m3aha';

  @override
  String get voicePhraseTitle => 'El jomal';

  @override
  String voiceSpeaker(String number) {
    return 'Sahb el sout: $number';
  }

  @override
  String get voiceSpeakerPractice => 'Tajriba (ma tet7sebch)';

  @override
  String get voiceSpeakerHelp => 'Numro bark, 7atta esm ma yetkteb.';

  @override
  String get voiceRoundQuiet => 'Blasa sekta';

  @override
  String get voiceRoundNoisy => 'Fi wost el 7ess';

  @override
  String voicePhraseCount(String number, String total) {
    return 'Jomla $number men $total';
  }

  @override
  String get voiceCardShowing => '(kaeno famma carte tetla3 taw)';

  @override
  String get voiceRecord => 'Sajjel';

  @override
  String get voiceDone => 'Kammalt';

  @override
  String get voiceFinishing => 'Os8ot chwaya...';

  @override
  String get voiceRecognizing => '9a3ed na9ra...';

  @override
  String get voicePrevious => 'Elli 9balha';

  @override
  String get voiceNext => 'Elli ba3dha';

  @override
  String get voiceScoreCorrect => 'S7i7a';

  @override
  String get voiceScoreWrong => '8alta';

  @override
  String get voiceScoreMissed => 'Ma tfehmetch';

  @override
  String voiceConsentTitle(String number) {
    return 'Sahb el sout $number 9bel?';
  }

  @override
  String get voiceConsentBody =>
      'Es2lou 9bal: sout yetsajjel fel telifoun hedha bark, ma yetb3ath l 7ad, w yetfassakh wa9t el test youfa.';

  @override
  String get voiceConsentYes => 'Ey, 9bel';

  @override
  String get voiceResultsTitle => 'El natija';

  @override
  String get voiceResultsEmpty => 'Mazel ma famma 7atta natija';

  @override
  String voiceRoundResult(
    String round,
    String correct,
    String wrong,
    String missed,
    String total,
  ) {
    return '$round: $correct s7a7, $wrong 8altin, $missed ma tfehmouch, men $total';
  }

  @override
  String voiceRoundPercent(
    String correct,
    String minCorrect,
    String wrong,
    String maxWrong,
  ) {
    return 'S7a7 $correct% (lazem $minCorrect%), 8altin $wrong% (max $maxWrong%)';
  }

  @override
  String voiceRoundSpeed(
    String delay,
    String maxDelay,
    String load,
    String maxLoad,
    String memory,
    String maxMemory,
  ) {
    return '9 men 10 fi $delay s (max $maxDelay s), charge $load (max $maxLoad), memoire $memory MB (max $maxMemory)';
  }

  @override
  String voiceSpeakersDone(String count, String needed) {
    return 'Nes kamlou el lista: $count men $needed';
  }

  @override
  String voiceSpeakerResult(String speaker, String quiet, String noisy) {
    return '$speaker: sekta $quiet, 7ess $noisy';
  }

  @override
  String voiceFalseCards(String cards, String time) {
    return 'Klem 3adi: $cards cartes 8altin fi $time';
  }

  @override
  String voiceVerdictNotEnough(String speakers, String phrases) {
    return 'Mazel: lazem $speakers men nes, kol we7ed ykammel $phrases jomla fel zouz blays';
  }

  @override
  String get voiceVerdictPassed =>
      'Ne7jet el test fel 7ajet elli yetkessou houni';

  @override
  String get voiceVerdictFailed => 'Ma ne7jetch el test';

  @override
  String get voiceShareText => 'Eb3ath el molakhas';

  @override
  String get voiceShareCsv => 'Eb3ath CSV';

  @override
  String get voiceReplayAll => '3awed a9ra el tasjilet';

  @override
  String voiceReplaying(String done, String total) {
    return '9a3ed n3awdou: $done men $total';
  }

  @override
  String get voiceDeleteRecordings => 'Fassakh el tasjilet el kol';

  @override
  String get voiceDeleteRecordingsBody =>
      'El aswat yetfas5ou w ma yerj3ouch. El natijet yo93dou.';

  @override
  String voiceDeleteSpeaker(String number) {
    return 'Fassakh kol chay mta3 $number';
  }

  @override
  String get voiceDeleteSpeakerBody =>
      'El aswat w el natijet mta3ou yetfas5ou w ma yerj3ouch.';

  @override
  String get voiceCredits =>
      'sherpa-onnx w vosk-model-small-fr-0.22 (Alpha Cephei), Apache 2.0';

  @override
  String get voiceLicences => 'El licences';

  @override
  String voiceSayCode(String code) {
    return 'code $code';
  }

  @override
  String voiceSayPrice(String dinars) {
    return 'prix $dinars dinars';
  }

  @override
  String voiceSayPriceMillimes(String dinars, String millimes) {
    return 'prix $dinars dinars $millimes';
  }

  @override
  String voiceSayQuantity(String quantity) {
    return 'quantité $quantity';
  }

  @override
  String get voiceSayNext => 'suivant';

  @override
  String get voiceSayCancel => 'annuler';

  @override
  String get navLive => 'Live';

  @override
  String get marketMenu => 'Menu';

  @override
  String get marketOptions => 'Options';

  @override
  String get marketShortcuts => 'Raccourcis';

  @override
  String get marketSell => 'Vendre';

  @override
  String get marketDiscover => 'Découvrir';

  @override
  String get marketLocal => 'Locale';

  @override
  String get marketMore => 'Plus';

  @override
  String get marketBadgeNew => 'Annonce jdida';

  @override
  String get marketBadgeNearby => '9rib mennek';

  @override
  String get marketEmpty => 'Mazel ma famma 7atta produit lehna';

  @override
  String get marketPickGovernorate => 'Ekhtar el wilaya';

  @override
  String get productTitle => 'El produit';

  @override
  String get productGone => 'El produit hedha ma 3adech mawjoud';

  @override
  String get productOnlyInLive => 'Techri ken fel live mta3 el bayya3';

  @override
  String productDeliveryTo(String governorate, String fee) {
    return 'Livraison l $governorate: $fee';
  }

  @override
  String get productDeliveryFree => 'Livraison bilech';

  @override
  String get profileFollowing => 'Suivies';

  @override
  String get profileFollowingEmpty => 'Mazelt ma tab3t 7atta bayya3';

  @override
  String get profileSaved => 'El 7ajet el msajlin';

  @override
  String get productProposePrice => 'Proposi soum';

  @override
  String offerCardTitle(String title) {
    return 'Proposition 3la $title';
  }

  @override
  String offerCardAmount(String amount) {
    return 'Essoum el mo9tra7: $amount';
  }

  @override
  String get offerCardWaiting => 'Testanna fel jweb';

  @override
  String get offerCardExpired => 'El proposition wfét';

  @override
  String get offerCardRejected => 'El proposition marfoudha';

  @override
  String get offerCardWithdrawn => 'El proposition tna77at';

  @override
  String get offerFinishOrder => 'Kammel el commande';

  @override
  String get ordersOutsideLive => 'Barra mel live';

  @override
  String checkoutPriceChanged(String total) {
    return 'Essoum tbaddel, el total el jdid $total. Ken mrigel, akked el commande.';
  }

  @override
  String get directFlashSale =>
      'El produit hedha tawa fi ta5fidh sari3 fel live';

  @override
  String get directOpenLive => 'Chouf el live';

  @override
  String get rulePriceChanged => 'Essoum tbaddel, chouf el jdid w 3awed';

  @override
  String get ruleAlreadyOrdered =>
      '3andek deja commande 3al produit hedha, stanna el bayya3 yconfirmiha';

  @override
  String itemStockChanged(String stock) {
    return 'El quantité tbadlet: tawa $stock. Thabet fiha w 3awed sajjel.';
  }

  @override
  String priceFrom(String price) {
    return 'Men $price';
  }

  @override
  String get forYouTitle => 'Lik inti';

  @override
  String get forYouHint => '3la 7sab chnouwa tlawwej w chnouwa t7ell';

  @override
  String get clearHistoryTile => 'Fassa5 chnouwa lawwajt w chnouwa 7allit';

  @override
  String get clearHistoryHint => 'Nesta3mlouh bech nekhtarou lik \"Lik inti\"';

  @override
  String get clearHistoryConfirm =>
      'Tfassa5 kol chay? \"Lik inti\" yebda men jdid.';

  @override
  String get clearHistoryDone => 'Tfassa5';

  @override
  String get miniShopSellTile => 'Habat haja lel bi3';

  @override
  String get miniShopTitle => 'Mini boutique';

  @override
  String get miniShopEmpty => 'Mazelt ma habatt 7atta haja lel bi3';

  @override
  String get miniShopLimit => 'Tnajem thabet 7atta 5 7ajet bark';

  @override
  String get miniShopCategoryRequired => 'Lazem tekhtar categorie';

  @override
  String miniShopOnSale(String count, String max) {
    return '$count/$max lel bi3';
  }

  @override
  String get loginDevAdmin => 'Odkhol ka admin (test)';

  @override
  String scoreBuyer(String points) {
    return 'Score chari: $points';
  }

  @override
  String scoreSeller(String points) {
    return 'Points bayya3: $points';
  }

  @override
  String moneyBought(String amount) {
    return 'Chra b $amount';
  }

  @override
  String moneySold(String amount) {
    return 'Be3 b $amount';
  }

  @override
  String get sellerClosedBadge => 'Boutique msakkra';

  @override
  String get ruleSellerClosed =>
      'El boutique msakkra: ma famech live, bi3 wala commande jdida';

  @override
  String get reportSeller => 'Signali el bayya3';

  @override
  String get reportSellerAlready =>
      'Deja signalit el bayya3 hedha, el equipe tchouf fih';

  @override
  String get reportSellerNote => 'Chnowa sar? (ikhtiyari)';

  @override
  String get reportReasonWrongProduct => 'Produit ghalet';

  @override
  String get reportReasonAbusive => 'Kalem khayeb';

  @override
  String get reportReasonNeverDelivered => 'El commande ma wsoltch';

  @override
  String get reportReasonHarassment => 'Y9alla9 fiya';

  @override
  String get adminTitle => 'Admin';

  @override
  String get adminForbidden => 'Lel admin bark';

  @override
  String get adminSearchHint => 'Lawej 3la 7ad...';

  @override
  String get adminFilterBuyers => 'Charin';

  @override
  String get adminFilterSellers => 'Bayya3a';

  @override
  String get adminFilterClosed => 'Msakkrin';

  @override
  String get adminNobody => 'Ma l9ina 7ad';

  @override
  String adminOpenReports(int count) {
    return 'Signalet: $count';
  }

  @override
  String adminReports(int open, int total) {
    return 'Signalet ($open ma7loulin men $total)';
  }

  @override
  String get adminOrdersBought => 'Commandet elli chrahom';

  @override
  String get adminOrdersSold => 'Commandet elli be3hom';

  @override
  String get adminLedgerOrder => 'Commande';

  @override
  String get adminLedgerRating => 'Ta9yim';

  @override
  String get adminLedgerInfo => 'ma ybaddelch el score';

  @override
  String get adminAssign => 'Zid walla na99es points';

  @override
  String adminPointsField(int max) {
    return '9addech men point (1 l $max)';
  }

  @override
  String get adminReason => 'El sbab';

  @override
  String get adminClose => 'Sakker el boutique';

  @override
  String get adminCloseConfirm =>
      'El bayya3 ma 3adch ynajem ya3mel live, yhabet produit wala ye5ou commande jdida. El live elli yemchi yetsakker. El commandet el ma7loulin yetkamlou 3adi.';

  @override
  String get adminReopen => '7ell el boutique';

  @override
  String get adminReopenConfirm =>
      'El bayya3 yarja3 ya3mel lives w ybi3 kima 9bal.';
}
