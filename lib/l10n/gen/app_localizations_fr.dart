// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'FripiLive';

  @override
  String get discoveryTitle => 'Les lives';

  @override
  String get discoverySearchHint => 'Cherche quelque chose...';

  @override
  String get discoveryEmpty => 'Aucun live pour le moment';

  @override
  String get liveNowBadge => 'En live';

  @override
  String get upcomingBadge => 'Bientôt';

  @override
  String get sellerStudioTitle => 'Mon studio';

  @override
  String get prepareLiveTitle => 'Prépare les produits avant le live';

  @override
  String get goLiveButton => 'Lancer le live';

  @override
  String get liveConnecting => 'Connexion...';

  @override
  String get liveReconnecting => 'Connexion perdue, reconnexion...';

  @override
  String get liveEnded => 'Le live est terminé';

  @override
  String get liveFailed => 'Un problème est survenu, réessaie';

  @override
  String viewerCount(int count) {
    return '$count spectateurs';
  }

  @override
  String get loginTitle => 'Bienvenue sur FripiLive';

  @override
  String get loginSubtitle => 'Achète et vends en live, à bon prix';

  @override
  String get loginGoogle => 'Se connecter avec Google';

  @override
  String get loginGoogleSoon =>
      'Google sera disponible une fois les clés ajoutées';

  @override
  String get loginDevBuyer => 'Se connecter en acheteur (test)';

  @override
  String get loginDevSeller => 'Se connecter en vendeur (test)';

  @override
  String get appLanguage => 'Langue';

  @override
  String get navProfile => 'Profil';

  @override
  String get categoryAll => 'Tout';

  @override
  String categoryName(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'hwayej': 'Vêtements',
      'hwayej_robe': 'Robes',
      'hwayej_mrawel': 'Pantalons',
      'hwayej_jean': 'Jeans',
      'hwayej_jupe': 'Jupes',
      'hwayej_tricou': 'T-shirts',
      'hwayej_chemise': 'Chemises',
      'hwayej_vestoett': 'Vestes',
      'hwayej_kabbout': 'Manteaux',
      'hwayej_pull': 'Pulls',
      'hwayej_costume': 'Costumes',
      'hwayej_jebba': 'Jebbas et tenues traditionnelles',
      'hwayej_sport': 'Vêtements de sport',
      'hwayej_pyjama': 'Pyjamas',
      'hwayej_dakhili': 'Sous-vêtements',
      'hwayej_hijab': 'Hijabs',
      'sbabet': 'Chaussures',
      'sbabet_sbadri': 'Baskets',
      'sbabet_sandale': 'Sandales',
      'sbabet_botte': 'Bottes',
      'sbabet_talon': 'Talons',
      'sbabet_claquette': 'Claquettes',
      'sbabet_mocassin': 'Mocassins',
      'accessoires': 'Accessoires',
      'accessoires_sac': 'Sacs',
      'accessoires_montre': 'Montres',
      'accessoires_bijoux': 'Bijoux',
      'accessoires_lunettes': 'Lunettes',
      'accessoires_foulard': 'Foulards',
      'accessoires_ceinture': 'Ceintures',
      'accessoires_casquette': 'Casquettes et bonnets',
      'accessoires_portefeuille': 'Portefeuilles',
      'sghar': 'Enfants',
      'sghar_bebe': 'Bébé',
      'sghar_bnet': 'Filles',
      'sghar_wled': 'Garçons',
      'sghar_sbabet': 'Chaussures enfant',
      'sghar_jouets': 'Jouets',
      'sghar_poussette': 'Poussettes',
      'maquillage': 'Maquillage',
      'maquillage_wejh': 'Visage',
      'maquillage_yeux': 'Yeux',
      'maquillage_levres': 'Lèvres',
      'maquillage_ongles': 'Ongles',
      'maquillage_parfum': 'Parfums',
      'maquillage_peau': 'Soin de la peau',
      'maquillage_cheveux': 'Cheveux',
      'electronique': 'Électronique',
      'electronique_telephone': 'Téléphones',
      'electronique_casque': 'Casques et écouteurs',
      'electronique_chargeur': 'Chargeurs et câbles',
      'electronique_montre': 'Montres connectées',
      'electronique_pc': 'PC et tablettes',
      'electronique_tv': 'TV',
      'electronique_jeuxvideo': 'Jeux vidéo',
      'electronique_photo': 'Appareils photo',
      'electromenager': 'Électroménager',
      'electromenager_frigo': 'Réfrigérateurs',
      'electromenager_machine': 'Machines à laver',
      'electromenager_four': 'Fours et cuisinières',
      'electromenager_climatiseur': 'Climatiseurs',
      'electromenager_petit': 'Petit électroménager',
      'dar': 'Maison',
      'dar_tapis': 'Tapis',
      'dar_rideaux': 'Rideaux',
      'dar_lampe': 'Lampes',
      'dar_decoration': 'Décoration',
      'dar_mraya': 'Miroirs',
      'dar_jardin': 'Jardin',
      'bitnoum': 'Chambre à coucher',
      'bitnoum_lit': 'Lits',
      'bitnoum_matelas': 'Matelas',
      'bitnoum_armoire': 'Armoires',
      'bitnoum_draps': 'Draps',
      'bitnoum_couverture': 'Couvertures',
      'bitnoum_oreiller': 'Oreillers',
      'sala': 'Salon',
      'sala_canape': 'Canapés',
      'sala_table': 'Tables',
      'sala_meubletv': 'Meubles TV',
      'sala_chaise': 'Chaises',
      'sala_coussin': 'Coussins',
      'koujina': 'Cuisine',
      'koujina_fnajel': 'Tasses et verres',
      'koujina_plats': 'Assiettes et plats',
      'koujina_casseroles': 'Casseroles',
      'koujina_nappe': 'Nappes',
      'koujina_rangement': 'Rangement',
      'sport': 'Sport',
      'sport_equipement': 'Équipement sportif',
      'sport_velo': 'Vélos',
      'sport_foot': 'Football',
      'sport_camping': 'Camping',
      'ktob': 'Livres et école',
      'ktob_livres': 'Livres',
      'ktob_fournitures': 'Fournitures scolaires',
      'ktob_cartable': 'Cartables',
      'ktob_jeux': 'Jeux éducatifs',
      'artisanat': 'Artisanat',
      'artisanat_fokhar': 'Poterie',
      'artisanat_margoum': 'Margoum',
      'artisanat_cuivre': 'Cuivre',
      'artisanat_bois': 'Bois',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get retry => 'Réessayer';

  @override
  String get cancel => 'Annuler';

  @override
  String get pinnedItemTitle => 'En vente maintenant';

  @override
  String get requestNoPinned => 'Attends que le vendeur montre un produit';

  @override
  String get simulatedLive => 'Live test (pas de vraie vidéo)';

  @override
  String get cameraUnavailable => 'La caméra ne fonctionne pas';

  @override
  String get studioNewLive => 'Nouveau live';

  @override
  String get studioMyLives => 'Mes lives';

  @override
  String get studioNoLives => 'Tu n\'as encore fait aucun live';

  @override
  String get studioOpenLive => 'Continuer le live';

  @override
  String get newLiveTitleLabel => 'Titre du live';

  @override
  String get newLiveCategoryLabel => 'Catégorie';

  @override
  String get newLiveCreate => 'Créer';

  @override
  String get noItems => 'Tu n\'as aucun produit';

  @override
  String get endLiveButton => 'Arrêter le live';

  @override
  String get pinButton => 'Montrer';

  @override
  String get pinnedLabel => 'En cours d\'affichage';

  @override
  String get ruleNotOwner => 'Tu n\'as pas le droit de faire ça';

  @override
  String get ruleNotFound => 'Introuvable';

  @override
  String get ruleLiveNotOn => 'Le live n\'est pas en cours';

  @override
  String get networkError => 'Problème de connexion internet';

  @override
  String get profileRoleSeller => 'Vendeur';

  @override
  String get profileRoleBuyer => 'Acheteur';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get mockModeNote =>
      'Mode test : données de test, pas de vrai argent ni de vraie vidéo';

  @override
  String sellerBy(String name) {
    return 'Chez $name';
  }

  @override
  String get buyNow => 'Acheter';

  @override
  String get buyReserved =>
      'Bravo ! Le produit t\'est réservé, le vendeur va te contacter pour confirmer';

  @override
  String buyBackup(int position) {
    return 'Quelqu\'un a été plus rapide. Tu es n°$position sur la liste : si le premier ne confirme pas, le vendeur te contactera';
  }

  @override
  String get buyStatusReserved => 'Réservé pour toi';

  @override
  String buyStatusBackup(int position) {
    return 'N°$position sur la liste';
  }

  @override
  String get ruleSoldOut => 'Tout est vendu, quelqu\'un a été plus rapide';

  @override
  String get ruleNotForSale => 'Ce produit ne se vend pas avec Acheter';

  @override
  String get ruleNotPinnable =>
      'Il faut un code, un prix et une quantité avant de montrer le produit';

  @override
  String get buyersPanelTitle => 'Qui a acheté';

  @override
  String get buyersPanelEmpty => 'Personne n\'a encore acheté';

  @override
  String get purchaseStatusReserved => 'Réservé';

  @override
  String get purchaseStatusBackup => 'En attente';

  @override
  String get passToNext => 'Passer au suivant';

  @override
  String get passToNextTooltip => 'Pas confirmé : donner le produit au suivant';

  @override
  String get passedToNext => 'Passé au suivant';

  @override
  String buyerPosition(int position, String name) {
    return '$position. $name';
  }

  @override
  String get studioOpenPurchasesTitle => 'Achats en attente';

  @override
  String get studioOpenPurchasesEmpty => 'Aucun achat en attente';

  @override
  String get productReady => 'Prêt';

  @override
  String productMissing(String missing) {
    return 'Manque : $missing';
  }

  @override
  String get pinMissingCode => 'code';

  @override
  String get pinMissingPrice => 'prix';

  @override
  String get pinMissingStock => 'quantité';

  @override
  String itemStock(int count) {
    return '$count en stock';
  }

  @override
  String get sellingMethodFixed => 'Prix fixe';

  @override
  String get sellingMethodAuction => 'Enchère';

  @override
  String get save => 'Enregistrer';

  @override
  String get saved => 'Enregistré';

  @override
  String get delete => 'Supprimer';

  @override
  String get deleted => 'Supprimé';

  @override
  String get fieldRequired => 'Ce champ est obligatoire';

  @override
  String get profileEdit => 'Modifier le profil';

  @override
  String get profileName => 'Ton nom';

  @override
  String get profileUsername => 'Nom d\'utilisateur';

  @override
  String get profileUsernameHelp => 'De 3 à 20 caractères : a-z, 0-9, _ et .';

  @override
  String get profilePhone => 'Numéro de téléphone';

  @override
  String get profilePhoneHint => '22 123 456';

  @override
  String get profilePhotoGallery => 'Choisir depuis la galerie';

  @override
  String get profilePhotoCamera => 'Prendre une photo';

  @override
  String get addressesTitle => 'Adresses de livraison';

  @override
  String get addressesEmpty => 'Tu n\'as encore ajouté aucune adresse';

  @override
  String get addressAdd => 'Ajouter une adresse';

  @override
  String get addressEdit => 'Modifier l\'adresse';

  @override
  String get addressLabel => 'Nom de l\'adresse (maison, travail...)';

  @override
  String get addressRecipient => 'Destinataire';

  @override
  String get addressPhone => 'Numéro de téléphone';

  @override
  String get addressSecondPhone => 'Autre numéro (facultatif)';

  @override
  String get addressGovernorate => 'Gouvernorat';

  @override
  String get addressDelegation => 'Délégation';

  @override
  String get addressStreet => 'Adresse (rue, numéro, immeuble...)';

  @override
  String get addressInstructions => 'Un mot pour le livreur (facultatif)';

  @override
  String get addressDefault => 'Adresse principale';

  @override
  String get addressMakeDefault => 'Définir comme principale';

  @override
  String get ruleInvalidPhone => 'Numéro tunisien invalide : 8 chiffres requis';

  @override
  String get ruleInvalidUsername =>
      'Nom d\'utilisateur invalide : 3 à 20 caractères, a-z 0-9 _ .';

  @override
  String get ruleUsernameTaken => 'Ce nom d\'utilisateur est déjà pris';

  @override
  String get ruleInvalidName => 'Entre un nom valide';

  @override
  String get ruleMissingAddressField =>
      'Complète l\'adresse : destinataire, délégation et adresse';

  @override
  String get shopEditTitle => 'Ma boutique';

  @override
  String get shopMyShop => 'Ma boutique';

  @override
  String get shopSetUp => 'Configure ta boutique';

  @override
  String get shopName => 'Nom de la boutique';

  @override
  String get shopDescription => 'À propos de la boutique';

  @override
  String get shopCategories => 'Ce que tu vends';

  @override
  String get shopConditions => 'Neuf ou occasion';

  @override
  String get shopPhone => 'Ton numéro';

  @override
  String get shopCity => 'Lieu (ville)';

  @override
  String get shopDefaultFee => 'Frais de livraison standard';

  @override
  String get shopFeesPerGovernorate => 'Frais de livraison par gouvernorat';

  @override
  String get shopFeesPerGovernorateHelp => 'Vide = frais standard';

  @override
  String get shopPickLogo => 'Logo';

  @override
  String get shopPickCover => 'Photo de l\'emballage';

  @override
  String get shopDeliveryPolicy => 'Livraison';

  @override
  String get shopReturnPolicy => 'Retours';

  @override
  String get shopExchangePolicy => 'Échanges';

  @override
  String get shopLives => 'Les lives';

  @override
  String get shopAboutTab => 'La boutique';

  @override
  String get shopEditOpen => 'Modifier ma boutique';

  @override
  String get shopProducts => 'Les produits';

  @override
  String get shopNoProducts => 'Aucun produit';

  @override
  String shopDeliveryFrom(String fee) {
    return 'Livraison dès $fee';
  }

  @override
  String get shopOpen => 'Voir la boutique';

  @override
  String get ruleInvalidFee => 'Frais de livraison invalides (de 0 à 100 DT)';

  @override
  String get inventoryTitle => 'Stock';

  @override
  String get inventoryNewItem => 'Nouveau produit';

  @override
  String get inventoryEmpty => 'Aucun produit ici';

  @override
  String get inventorySearchHint => 'Cherche par nom ou code (#012)';

  @override
  String inventoryCounts(int available, int reserved, int sold) {
    return '$available dispo · $reserved réservés · $sold vendus';
  }

  @override
  String get inventorySoldOut => 'Épuisé';

  @override
  String get inventoryLowStock => 'Bientôt épuisé';

  @override
  String get inventoryAvailable => 'Disponible';

  @override
  String get inventoryReserved => 'Réservé';

  @override
  String get inventorySold => 'Vendu';

  @override
  String itemDeleteTitle(String code) {
    return 'Supprimer $code ?';
  }

  @override
  String get itemDeleteBody =>
      'Le produit sera retiré du stock et de la boutique. Impossible d’annuler.';

  @override
  String get stockFilterInStock => 'En stock';

  @override
  String get itemStatusDraft => 'Brouillon';

  @override
  String get itemStatusActive => 'Actif';

  @override
  String get itemStatusInactive => 'Inactif';

  @override
  String get itemActivate => 'Activer le produit';

  @override
  String get itemDeactivate => 'Désactiver le produit';

  @override
  String get itemDuplicate => 'Dupliquer';

  @override
  String get itemEdit => 'Modifier';

  @override
  String get itemTitle => 'Nom du produit';

  @override
  String get itemPrice => 'Prix';

  @override
  String get itemStartPrice => 'Prix de départ';

  @override
  String get itemQuantity => 'Quantité disponible';

  @override
  String get itemCategory => 'Catégorie';

  @override
  String get categoryPickerTitle => 'Choisis la catégorie';

  @override
  String get categoryPickerSearch => 'Cherche une catégorie…';

  @override
  String get categoryPickerEmpty => 'Aucune catégorie trouvée';

  @override
  String categoryWholeGroup(String group) {
    return 'Tout : $group';
  }

  @override
  String get tagsTitle => 'Choisis les tags';

  @override
  String tagsCount(int count) {
    return '$count/10';
  }

  @override
  String get tagGroupForWhom => 'Pour qui';

  @override
  String get tagGroupMaterial => 'Matière';

  @override
  String get tagGroupStyle => 'Style';

  @override
  String get tagGroupOccasion => 'Occasion';

  @override
  String get tagGroupSeason => 'Saison';

  @override
  String get tagGroupExtras => 'En plus';

  @override
  String tagName(String tag) {
    String _temp0 = intl.Intl.selectLogic(tag, {
      'nsa': 'Femme',
      'rjel': 'Homme',
      'sghar': 'Enfant',
      'bebe': 'Bébé',
      'unisex': 'Unisexe',
      'coton': 'Coton',
      'souf': 'Laine',
      'jeld': 'Cuir',
      'hrir': 'Soie',
      'lin': 'Lin',
      'denim': 'Denim',
      'velours': 'Velours',
      'khchab': 'Bois',
      'metal': 'Métal',
      'casual': 'Décontracté',
      'chic': 'Chic',
      'classique': 'Classique',
      'sportif': 'Sportif',
      'vintage': 'Vintage',
      'moderne': 'Moderne',
      'traditionnel': 'Traditionnel',
      'oversize': 'Oversize',
      'ers': 'Mariage',
      'aid': 'Aïd',
      'khedma': 'Travail',
      'sahra': 'Soirée',
      'rentree': 'Rentrée',
      'cadeau': 'Cadeau',
      'sif': 'Été',
      'chta': 'Hiver',
      'rabi': 'Printemps',
      'khrif': 'Automne',
      'fripe': 'Fripe',
      'promo': 'Promo',
      'marque': 'Marque',
      'faitmain': 'Fait main',
      'original': 'Original',
      'tounsi': 'Tunisien',
      'limite': 'Quantité limitée',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get itemSize => 'Taille';

  @override
  String get itemColor => 'Couleur';

  @override
  String get itemDescription => 'Quelques mots sur le produit';

  @override
  String get itemLiveOnly => 'Live uniquement';

  @override
  String get itemLiveOnlyHelp =>
      'Pas vendu dans la boutique, seulement en live';

  @override
  String get itemLiveOnlyBadge => 'Live uniquement';

  @override
  String get itemSaveDraft => 'Enregistrer le brouillon';

  @override
  String itemSaved(String code) {
    return '$code enregistré';
  }

  @override
  String get conditionNew => 'Neuf';

  @override
  String get conditionSecondHand => 'Occasion';

  @override
  String get pinMissingActive => 'produit inactif';

  @override
  String get ruleItemHasSales =>
      'Impossible de supprimer un produit déjà acheté, désactive-le plutôt';

  @override
  String get ruleInvalidItem =>
      'Complète le produit : nom, catégorie, prix supérieur à 0 et quantité';

  @override
  String get studioInventory => 'Mon stock';

  @override
  String get liveEdit => 'Modifier le live';

  @override
  String get liveDescription => 'À propos du live';

  @override
  String get liveCover => 'Photo ou vidéo du live';

  @override
  String get liveNow => 'Maintenant';

  @override
  String get liveLater => 'Plus tard (choisir l\'heure)';

  @override
  String get liveReschedule => 'Changer l\'heure';

  @override
  String get liveSchedule => 'Programmer le live';

  @override
  String liveProducts(int count) {
    return 'Produits ($count)';
  }

  @override
  String get liveChooseProducts => 'Choisir';

  @override
  String get liveMoveUp => 'Monter';

  @override
  String liveProductsDone(int count) {
    return 'Valider ($count)';
  }

  @override
  String get liveCancel => 'Annuler le live';

  @override
  String get liveCancelled => 'Live annulé';

  @override
  String get liveCancelConfirm => 'Annuler ce live ?';

  @override
  String get prepareNoProducts =>
      'Tu n\'as choisi aucun produit pour le live. Tu peux épingler n\'importe quel produit disponible.';

  @override
  String get ruleInvalidLive =>
      'Complète le live : titre et catégorie, et ne choisis pas de brouillon';

  @override
  String get ruleScheduleInPast =>
      'Cette heure est passée, choisis une heure à venir';

  @override
  String get ruleLiveNotEditable =>
      'Le live a commencé ou est terminé, tu ne peux plus le modifier';

  @override
  String get endLiveConfirm => 'Arrêter le live maintenant ?';

  @override
  String get endLiveConfirmBody =>
      'Les spectateurs seront déconnectés et tu ne pourras pas reprendre ce live.';

  @override
  String get endLiveYes => 'Oui, arrêter';

  @override
  String get micOff => 'Couper le micro';

  @override
  String get micOn => 'Activer le micro';

  @override
  String get cameraOff => 'Éteindre la caméra';

  @override
  String get cameraOn => 'Allumer la caméra';

  @override
  String get switchCamera => 'Changer de caméra';

  @override
  String get cameraOffNotice => 'Caméra éteinte';

  @override
  String get faceMaskOn => 'Cacher mon visage';

  @override
  String get faceMaskOff => 'Montrer mon visage';

  @override
  String get faceMaskActive => 'Ton visage est caché';

  @override
  String get faceMaskOffConfirm =>
      'Tout le monde verra ton visage. Tu es sûr ?';

  @override
  String get faceMaskNoFace => 'Je ne vois pas ton visage, il peut apparaître';

  @override
  String get faceMaskFailed =>
      'Le masque s\'est arrêté, on a figé l\'image pour que ton visage n\'apparaisse pas';

  @override
  String get linkExcellent => 'Connexion excellente';

  @override
  String get linkGood => 'Bonne connexion';

  @override
  String get linkPoor => 'Connexion faible';

  @override
  String get linkLost => 'Connexion perdue';

  @override
  String get linkUnknown => 'Connexion : vérification…';

  @override
  String elapsedLabel(String time) {
    return 'Durée du live $time';
  }

  @override
  String get liveShop => 'Boutique';

  @override
  String get liveShopBuyNow => 'Achat immédiat';

  @override
  String get liveShopAuction => 'Enchères';

  @override
  String get liveShopSold => 'Vendus';

  @override
  String get liveShopEmpty => 'Aucun produit ici';

  @override
  String liveShopAvailable(int count) {
    return '$count disponibles';
  }

  @override
  String get liveShopAuctionSoon =>
      'L\'enchère commence quand le vendeur présente le produit';

  @override
  String get liveShopImport => 'Ajouter depuis le stock';

  @override
  String get liveShopNewProduct => 'Nouveau produit';

  @override
  String get liveShopAdded => 'Ajouté au live';

  @override
  String get unpinButton => 'Retirer';

  @override
  String get nextProduct => 'Suivant';

  @override
  String get noNextProduct => 'Plus aucun produit à présenter';

  @override
  String get editProduct => 'Modifier';

  @override
  String get ruleInvalidAuction =>
      'Le prix de départ, le pas et la durée doivent être valides';

  @override
  String get ruleAuctionRunning => 'Une enchère est déjà en cours dans ce live';

  @override
  String get ruleAuctionOver => 'L\'enchère est terminée';

  @override
  String get ruleAuctionNotOver => 'L\'enchère n\'est pas encore terminée';

  @override
  String get ruleBidTooLow => 'Mise trop basse';

  @override
  String get ruleAlreadyHighest => 'Tu es déjà le meilleur enchérisseur';

  @override
  String get auctionStart => 'Lancer l\'enchère';

  @override
  String get auctionStartPrice => 'Prix de départ (DT)';

  @override
  String get auctionIncrement => 'Pas minimum (DT)';

  @override
  String get auctionDuration => 'Durée';

  @override
  String auctionSeconds(int count) {
    return '$count s';
  }

  @override
  String get auctionStandard => 'Standard';

  @override
  String get auctionSuddenDeath => 'Temps fixe';

  @override
  String get auctionModeHelp =>
      'Standard : une enchère dans les 10 dernières sec ajoute 10 sec. Temps fixe : pas de prolongation.';

  @override
  String auctionCurrentBid(String price) {
    return 'Meilleure mise : $price';
  }

  @override
  String auctionNoBid(String price) {
    return 'Aucune mise, départ à $price';
  }

  @override
  String auctionBidders(int count) {
    return '$count enchérisseurs';
  }

  @override
  String auctionLeader(String name) {
    return 'En tête : $name';
  }

  @override
  String get auctionYouLead => 'Tu es en tête !';

  @override
  String auctionBidButton(String price) {
    return 'Miser $price';
  }

  @override
  String get auctionCustomBid => 'Autre mise (DT)';

  @override
  String get auctionSend => 'Envoyer';

  @override
  String get auctionBidPlaced => 'Ta mise est enregistrée';

  @override
  String auctionWon(String name, String price) {
    return '$name remporte pour $price';
  }

  @override
  String auctionYouWon(String price) {
    return 'Bravo ! Tu as gagné pour $price, le produit t\'est réservé';
  }

  @override
  String get auctionUnsold => 'Invendu, retour au stock';

  @override
  String get auctionRestart => 'Relancer l\'enchère';

  @override
  String get auctionExtended => 'Temps prolongé !';

  @override
  String get auctionStartButton => 'Enchère';

  @override
  String get ruleInvalidComment =>
      'Le commentaire doit faire entre 1 et 200 caractères';

  @override
  String get ruleNotPinnableMessage => 'Tu ne peux épingler qu\'un commentaire';

  @override
  String get chatHint => 'Écris un commentaire…';

  @override
  String get chatSend => 'Envoyer';

  @override
  String get chatEmpty => 'Aucun commentaire, sois le premier';

  @override
  String get chatSellerBadge => 'Vendeur';

  @override
  String chatEventPurchase(String name, String code) {
    return '🛒 $name · Achat immédiat $code';
  }

  @override
  String chatEventBid(String name, String price) {
    return '🔨 $name · mise $price';
  }

  @override
  String chatEventWon(String name, String code, String price) {
    return '🏆 $code adjugé à $name pour $price';
  }

  @override
  String get chatPinned => 'Message épinglé';

  @override
  String get pinMessage => 'Épingler le message';

  @override
  String get unpinMessage => 'Désépingler';

  @override
  String reactionTotal(int count) {
    return 'Réactions : $count';
  }

  @override
  String get moreReactions => 'Autres réactions';

  @override
  String get react => 'Réagir';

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
  String get orderOneParcel => 'Tout dans un seul colis';

  @override
  String get orderLineBuyNow => 'Achat immédiat';

  @override
  String get orderLineAuction => 'Gagné aux enchères';

  @override
  String get orderSubtotal => 'Sous-total';

  @override
  String get ordersTitle => 'Commandes';

  @override
  String get ordersByLive => 'Par live';

  @override
  String get ordersByBuyer => 'Par client';

  @override
  String get ordersEmpty => 'Aucune commande pour l\'instant';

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
  String get studioOrders => 'Commandes';

  @override
  String get ruleOrderNotOpen =>
      'Cette commande a déjà été envoyée ou clôturée';

  @override
  String get ruleEmptyOrder => 'La commande ne contient aucun produit';

  @override
  String get checkoutTitle => 'Confirmer la commande';

  @override
  String get checkoutAddress => 'Où te livrer ?';

  @override
  String get checkoutAddAddress => 'Ajouter une adresse';

  @override
  String get checkoutDeliveryOption => 'Livraison par la boutique';

  @override
  String get checkoutCashTotal => 'Tu paies cash à la livraison';

  @override
  String get checkoutCashNote =>
      'Pas de carte ni de paiement en ligne : tu paies le livreur en cash à la réception du colis.';

  @override
  String get checkoutConfirm => 'Confirmer la commande';

  @override
  String get checkoutSent =>
      'Commande envoyée à la boutique, en attente de confirmation';

  @override
  String get orderGoCheckout => 'Confirmer la commande';

  @override
  String get orderStatusOpen => 'Pas encore confirmée';

  @override
  String get orderStatusAwaitingSeller => 'En attente de la boutique';

  @override
  String get orderStatusConfirmed => 'Confirmée';

  @override
  String get orderStatusExpired => 'Expirée';

  @override
  String get orderStatusCancelled => 'Annulée';

  @override
  String get orderDelivery => 'Livraison';

  @override
  String get orderCashTotal => 'À payer à la livraison';

  @override
  String get ruleWrongOrderStatus =>
      'Impossible avec le statut actuel de la commande';

  @override
  String get ruleInvalidReason => 'Écris la raison (3 caractères minimum)';

  @override
  String get myOrdersTitle => 'Mes commandes';

  @override
  String get myOrdersActive => 'En cours';

  @override
  String get myOrdersPast => 'Passées';

  @override
  String get myOrdersEmpty => 'Aucune commande ici';

  @override
  String orderConfirmBy(String time) {
    return 'Confirme avant $time, sinon les produits iront à quelqu\'un d\'autre';
  }

  @override
  String orderSeller(String name) {
    return 'Boutique : $name';
  }

  @override
  String orderBuyer(String name) {
    return 'Client : $name';
  }

  @override
  String orderFromLive(String title) {
    return 'Live : $title';
  }

  @override
  String orderCancelReason(String reason) {
    return 'Raison de l\'annulation : $reason';
  }

  @override
  String get sellerConfirmOrder => 'Confirmer la commande';

  @override
  String get sellerCancelOrder => 'Annuler';

  @override
  String get sellerCancelTitle => 'Annuler la commande ?';

  @override
  String get sellerCancelHint => 'Raison de l\'annulation';

  @override
  String get sellerCancelNote =>
      'Les produits iront au client suivant dans la file, sinon ils retourneront au stock.';

  @override
  String get sellerCancelSubmit => 'Annuler la commande';

  @override
  String get orderConfirmedDone => 'Commande confirmée';

  @override
  String get orderCancelledDone => 'Commande annulée';

  @override
  String orderCallBuyer(String phone) {
    return 'Appeler le client : $phone';
  }

  @override
  String get profileMyOrders => 'Mes commandes';

  @override
  String get navHome => 'Accueil';

  @override
  String get navDiscover => 'Explorer';

  @override
  String get navOrders => 'Commandes';

  @override
  String get navHub => 'Hub';

  @override
  String get navStock => 'Stock';

  @override
  String get navGoLive => 'Go Live';

  @override
  String get homeLiveNow => 'En live';

  @override
  String get homeUpcoming => 'À venir';

  @override
  String get feedMore => 'À venir et vendeurs';

  @override
  String get feedEnd => 'Il n\'y a plus d\'autres lives pour le moment';

  @override
  String get followingEmpty =>
      'Tu ne suis encore aucune boutique. Cherche des boutiques que tu aimes.';

  @override
  String get switchToBuying => 'Acheter';

  @override
  String get switchToSelling => 'Retour au Seller Hub';

  @override
  String get orderStatusPreparing => 'En préparation';

  @override
  String get orderStatusReady => 'Prête pour le livreur';

  @override
  String get orderStatusShipped => 'Expédiée';

  @override
  String get orderStatusOutForDelivery => 'Chez le livreur';

  @override
  String get orderStatusDelivered => 'Livrée';

  @override
  String get orderStatusCompleted => 'Terminée';

  @override
  String get orderStatusDeliveryFailed => 'Livraison échouée';

  @override
  String get orderStatusRefused => 'Colis refusé par le client';

  @override
  String get orderStatusReturning => 'Retour vers la boutique';

  @override
  String get orderStatusReturned => 'Retournée à la boutique';

  @override
  String get stepPreparing => 'Préparation commencée';

  @override
  String get stepReady => 'Prête pour le livreur';

  @override
  String get stepShipped => 'Partie avec le livreur';

  @override
  String get stepOutForDelivery => 'En route vers le client';

  @override
  String get stepDelivered => 'Livrée et payée';

  @override
  String get stepDeliveryFailed => 'Échec de livraison';

  @override
  String get stepRefused => 'Refusée par le client';

  @override
  String get stepReturning => 'Retour vers la boutique';

  @override
  String get stepReturned => 'Retournée à la boutique';

  @override
  String get stepNoteTitle => 'Que s\'est-il passé ?';

  @override
  String get stepNoteHint => 'La raison (ex. : pas de réponse)';

  @override
  String get stepSubmit => 'Enregistrer';

  @override
  String get stepDone => 'Enregistré';

  @override
  String get deliverTitle => 'Cash encaissé';

  @override
  String get deliverAmount => 'Montant payé (DT)';

  @override
  String get collectedBySeller => 'J\'ai encaissé l\'argent';

  @override
  String get collectedByCourier => 'Le livreur l\'a encaissé';

  @override
  String get returnTitle => 'Le colis est revenu à la boutique';

  @override
  String get returnRestock => 'Remettre les produits en stock';

  @override
  String cashExpected(String amount) {
    return 'Cash à encaisser : $amount';
  }

  @override
  String cashCollectedBySeller(String amount) {
    return 'Cash : $amount, encaissé par toi';
  }

  @override
  String cashCollectedByCourier(String amount) {
    return 'Cash : $amount, encaissé par le livreur';
  }

  @override
  String get cashNotCollected => 'Rien n\'a été encaissé';

  @override
  String get settlementAwaiting => 'En attente de l\'argent du livreur';

  @override
  String get settlementSettled => 'Argent reçu';

  @override
  String get settleOrder => 'J\'ai reçu l\'argent';

  @override
  String get settleDone => 'Enregistré : argent reçu';

  @override
  String get confirmReceipt => 'J\'ai reçu le colis';

  @override
  String get receiptDone => 'Merci ! Commande terminée';

  @override
  String get orderHistory => 'Historique de la commande';

  @override
  String orderStatusNote(String note) {
    return 'Remarque : $note';
  }

  @override
  String get ruleInvalidCash =>
      'Indique le montant payé et qui a encaissé l\'argent';

  @override
  String get ordersSearchHint => 'Rechercher : nom, téléphone, FRP-…, #code';

  @override
  String get stageAll => 'Toutes';

  @override
  String get stageToConfirm => 'À confirmer';

  @override
  String get stageToPrepare => 'À préparer';

  @override
  String get stageOnTheWay => 'En route';

  @override
  String get stageDelivered => 'Livrées';

  @override
  String get stageClosed => 'Clôturées';

  @override
  String get periodAll => 'Toute période';

  @override
  String get periodToday => 'Aujourd\'hui';

  @override
  String get periodWeek => '7 jours';

  @override
  String get periodMonth => '30 jours';

  @override
  String get exportCsv => 'Exporter en CSV';

  @override
  String get packingList => 'Liste de préparation';

  @override
  String packingListTitle(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commandes',
      one: '1 commande',
    );
    return 'Liste de préparation · $date · $_temp0';
  }

  @override
  String packingCash(String amount) {
    return 'Cash : $amount';
  }

  @override
  String packingNote(String note) {
    return 'Note : $note';
  }

  @override
  String get ordersNoMatch => 'Aucune commande avec ce filtre';

  @override
  String get sellerNote => 'Note interne (visible par toi seul)';

  @override
  String get sellerNoteAdd => 'Ajouter une note interne';

  @override
  String get sellerNoteSave => 'Enregistrer';

  @override
  String get sellerNoteSaved => 'Note enregistrée';

  @override
  String get cancelLine => 'Retirer le produit';

  @override
  String get cancelLineTitle => 'Retirer ce produit de la commande ?';

  @override
  String get cancelLineNote =>
      'Le produit passe au client suivant dans la file, ou retourne en stock.';

  @override
  String get cancelLineDone => 'Produit retiré';

  @override
  String get ruleLastLine =>
      'C\'est le dernier produit : annule toute la commande';

  @override
  String get shopFreeDeliveryFrom => 'Livraison gratuite dès';

  @override
  String get shopFreeDeliveryFromHelp =>
      'Si la commande atteint ce montant, la livraison est gratuite. Vide = jamais.';

  @override
  String get shopFreeDeliveryInvalid => 'Montant invalide (de 1 à 10000 DT)';

  @override
  String get ruleInvalidShipment =>
      'Nom du transporteur ou numéro de suivi trop long, ou nombre de colis hors de 1 à 10';

  @override
  String get shipmentTitle => 'Expédition';

  @override
  String get shipmentNone => 'Ajoute le transporteur et le numéro de suivi';

  @override
  String get shipmentCarrier => 'Société de livraison';

  @override
  String get shipmentTracking => 'Numéro de suivi';

  @override
  String get shipmentPackages => 'Nombre de colis';

  @override
  String get shipmentSave => 'Enregistrer';

  @override
  String get shipmentSaved => 'Expédition enregistrée';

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
    return 'De : $shop';
  }

  @override
  String get labelTo => 'À :';

  @override
  String labelCod(String amount) {
    return 'Paiement à la livraison : $amount';
  }

  @override
  String labelPackage(int index, int count) {
    return 'Colis $index/$count';
  }

  @override
  String get cashTitle => 'Argent';

  @override
  String get cashExpectedTotal => 'Reste à encaisser';

  @override
  String get cashAwaitingTotal => 'Chez le livreur';

  @override
  String get cashSettledTotal => 'Reçu';

  @override
  String get cashAwaitingList => 'Commandes en attente de l\'argent du livreur';

  @override
  String get cashAwaitingEmpty => 'Aucun argent chez le livreur';

  @override
  String get recordSettlement => 'Enregistrer l\'argent reçu';

  @override
  String recordSettlementCount(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commandes',
      one: '1 commande',
    );
    return 'Enregistrer $_temp0 · $amount';
  }

  @override
  String get settlementReference => 'Référence (virement, bon…)';

  @override
  String settlementRecorded(String amount) {
    return 'Enregistré : $amount reçus';
  }

  @override
  String get settlementsPast => 'Argent reçu';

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
  String get orderUpdated => 'Mise à jour';

  @override
  String ordersUnseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commandes mises à jour',
      one: '1 commande mise à jour',
    );
    return '$_temp0';
  }

  @override
  String get orderTracking => 'Suivi de la commande';

  @override
  String get ruleRequestOpen =>
      'Une demande est déjà en cours pour cette commande';

  @override
  String get ruleReturnWindowClosed =>
      'Le délai pour signaler un problème est dépassé';

  @override
  String get ruleInvalidRequest =>
      'Trop de photos (5 max.) ou montant invalide';

  @override
  String get requestCancelOrder => 'Je veux annuler la commande';

  @override
  String get requestCancelLine => 'Je veux retirer un produit';

  @override
  String get requestReport => 'Signaler un problème';

  @override
  String get requestTitle => 'Demande';

  @override
  String get requestKindCancelOrder => 'Annulation de la commande';

  @override
  String get requestKindCancelLine => 'Retrait d\'un produit';

  @override
  String get requestKindReport => 'Problème de commande';

  @override
  String get reasonChangedMind => 'J\'ai changé d\'avis';

  @override
  String get reasonMistake => 'Erreur d\'achat';

  @override
  String get reasonTooSlow => 'Trop de retard';

  @override
  String get reasonDamaged => 'Cassé ou abîmé';

  @override
  String get reasonMissing => 'Produit manquant';

  @override
  String get reasonIncorrect => 'Pas le produit acheté';

  @override
  String get reasonNotAsDescribed => 'Pas comme dans le live';

  @override
  String get reasonOther => 'Autre chose';

  @override
  String get requestReason => 'Pourquoi ?';

  @override
  String get requestDetails => 'Explique ce qui s\'est passé';

  @override
  String get requestWhichProduct => 'Quel produit ?';

  @override
  String get requestAllProducts => 'Toute la commande';

  @override
  String get requestWantsReturn => 'Je veux renvoyer le colis';

  @override
  String get requestAddPhoto => 'Ajouter une photo';

  @override
  String requestPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
      zero: 'Aucune photo',
    );
    return '$_temp0';
  }

  @override
  String get requestSend => 'Envoyer';

  @override
  String get requestSent => 'Demande envoyée à la boutique';

  @override
  String get requestStatusPending => 'En attente de la réponse de la boutique';

  @override
  String get requestStatusAccepted => 'Acceptée par la boutique';

  @override
  String get requestStatusRefused => 'Refusée par la boutique';

  @override
  String get requestStatusDisputed => 'En examen chez FripiLive';

  @override
  String get requestStatusResolved => 'Clôturée';

  @override
  String get requestStatusWithdrawn => 'Retirée';

  @override
  String requestSellerNote(String note) {
    return 'Réponse de la boutique : $note';
  }

  @override
  String requestRefund(String amount) {
    return 'Remboursé : $amount';
  }

  @override
  String requestReportUntil(String date) {
    return 'Tu peux signaler un problème jusqu\'au $date';
  }

  @override
  String get requestWithdraw => 'Retirer la demande';

  @override
  String get requestEscalate => 'Faire intervenir FripiLive';

  @override
  String get requestEscalated => 'Demande envoyée à FripiLive';

  @override
  String get requestAccept => 'Accepter';

  @override
  String get requestRefuse => 'Refuser';

  @override
  String get requestRefuseHint => 'Pourquoi refuser ? (3 caractères min.)';

  @override
  String get requestAcceptNote => 'Un mot pour le client (facultatif)';

  @override
  String get requestAnswered => 'Réponse envoyée';

  @override
  String get requestResolve => 'Enregistrer le remboursement';

  @override
  String get requestRefundAmount => 'Montant remboursé (DT, 0 si aucun)';

  @override
  String get requestResolved => 'Enregistré';

  @override
  String get requestMessages => 'Messages';

  @override
  String get requestMessageHint => 'Écris un message…';

  @override
  String get requestNoMessages => 'Aucun message';

  @override
  String get requestBadge => 'Demande';

  @override
  String get stageRequests => 'Demandes';

  @override
  String get shopReturnWindow => 'Jours pour un retour client';

  @override
  String get shopReturnWindowHelp =>
      'Nombre de jours après la livraison pour signaler un problème. 0 = pas de retour.';

  @override
  String get financeOpen => 'Mes comptes';

  @override
  String get financeTitle => 'Comptes';

  @override
  String get financeRangeToday => 'Aujourd\'hui';

  @override
  String get financeRangeWeek => '7 derniers jours';

  @override
  String get financeRangeMonth => 'Ce mois-ci';

  @override
  String get financeRangeYear => 'Cette année';

  @override
  String get financeRangeAll => 'Depuis le début';

  @override
  String get financeAllLives => 'Tous les lives';

  @override
  String get financeLiveHint =>
      'Si tu choisis un seul live, les dépenses ne sont pas comptées.';

  @override
  String financeOrderCount(int count) {
    return 'Commandes : $count';
  }

  @override
  String get financeTotalValue => 'Valeur totale des commandes';

  @override
  String get financeConfirmed => 'Commandes confirmées';

  @override
  String get financeActive => 'En cours (estimation)';

  @override
  String get financeDelivered => 'Cash encaissé';

  @override
  String get financeCourier => 'Dont encaissé par le livreur';

  @override
  String get financeDeliveryCost => 'Frais de livraison';

  @override
  String get financeOtherCost => 'Autres frais';

  @override
  String get financeDiscounts => 'Remises';

  @override
  String get financeRefunds => 'Remboursements aux acheteurs';

  @override
  String get financeCancelled => 'Commandes annulées';

  @override
  String get financeRefused => 'Refusées à la livraison';

  @override
  String get financeReturned => 'En retour ou retournées';

  @override
  String get financeNet => 'Bénéfice net';

  @override
  String get financeStatsTitle => 'Statistiques';

  @override
  String get financeStepDay => 'Par jour';

  @override
  String get financeStepWeek => 'Par semaine';

  @override
  String get financeStepMonth => 'Par mois';

  @override
  String get financeStepYear => 'Par an';

  @override
  String financeBucket(int count, String amount) {
    return 'Commandes : $count · $amount';
  }

  @override
  String get financeExpensesTitle => 'Dépenses';

  @override
  String get financeExpensesEmpty => 'Tu n\'as encore ajouté aucune dépense.';

  @override
  String get financeAddExpense => 'Ajouter une dépense';

  @override
  String get expenseDelivery => 'Livraison';

  @override
  String get expensePackaging => 'Emballage';

  @override
  String get expenseOther => 'Autres';

  @override
  String get expenseCategory => 'Catégorie';

  @override
  String get expenseAmount => 'Montant (DT)';

  @override
  String get expenseNote => 'Note (facultatif)';

  @override
  String expenseDate(String date) {
    return 'Date : $date';
  }

  @override
  String get expenseSave => 'Enregistrer';

  @override
  String get expenseDelete => 'Supprimer la dépense';

  @override
  String get expenseAdded => 'Dépense enregistrée';

  @override
  String get expenseInvalid => 'Saisis un montant valide';

  @override
  String get ruleAlreadySeller => 'Tu es déjà vendeur';

  @override
  String get ruleApplicationOpen =>
      'Ta demande est toujours en cours d\'examen';

  @override
  String get sellerApplyTile => 'Deviens vendeur sur FripiLive';

  @override
  String get sellerApplyTileHint => 'Envoie ta demande, on te répond';

  @override
  String get sellerApplyTitle => 'Demande pour devenir vendeur';

  @override
  String get sellerApplyIntro =>
      'Nous examinons ta demande nous-mêmes. Une fois acceptée, ta boutique s\'ouvre et tu peux faire des lives.';

  @override
  String get sellerApplyShopName => 'Nom de la boutique';

  @override
  String get sellerApplyPhone => 'Numéro de téléphone';

  @override
  String get sellerApplyGovernorate => 'Gouvernorat';

  @override
  String get sellerApplyKindIndividual => 'Particulier';

  @override
  String get sellerApplyKindCompany => 'Société';

  @override
  String get sellerApplyBusinessName => 'Nom de la société';

  @override
  String get sellerApplyRegistration => 'Numéro d\'immatriculation (RNE)';

  @override
  String get sellerApplyIdFront => 'Photo du recto de la carte d\'identité';

  @override
  String get sellerApplyIdBack => 'Photo du verso de la carte';

  @override
  String get sellerApplySelfie => 'Selfie avec la carte (facultatif)';

  @override
  String get sellerApplyPrivacy =>
      'Les photos de ta carte ne sont visibles que par toi et l\'équipe FripiLive.';

  @override
  String get sellerApplySend => 'Envoyer la demande';

  @override
  String get sellerApplySent => 'Demande reçue';

  @override
  String get sellerStatusPending => 'Ta demande est en cours d\'examen';

  @override
  String get sellerStatusApproved =>
      'Félicitations ! Ta demande est acceptée, tu es maintenant vendeur';

  @override
  String get sellerStatusRefused => 'Ta demande n\'a pas été acceptée';

  @override
  String sellerStatusReason(String reason) {
    return 'Motif : $reason';
  }

  @override
  String get sellerApplyAgain => 'Renvoyer une demande';

  @override
  String get sellerVerified => 'Vendeur vérifié';

  @override
  String get sellerStartSelling => 'Commence à vendre';

  @override
  String get summaryTitle => 'Résumé du live';

  @override
  String get summaryDuration => 'Durée';

  @override
  String get summaryPeakViewers => 'Pic de spectateurs';

  @override
  String get summaryOrderValue => 'Montant des ventes';

  @override
  String get summaryDeliveryFees => 'Frais de livraison (estimation)';

  @override
  String get summaryRequests => 'Demandes Buy Now';

  @override
  String get summaryConversion => 'Spectateurs devenus acheteurs';

  @override
  String get summaryComments => 'Commentaires';

  @override
  String get summaryReactions => 'Réactions';

  @override
  String summarySold(int count) {
    return 'Vendus ($count)';
  }

  @override
  String summaryUnsold(int count) {
    return 'Invendus ($count)';
  }

  @override
  String get summaryAuctions => 'Résultats des enchères';

  @override
  String summaryAuctionWon(String amount, int bidders) {
    return '$amount · $bidders enchérisseurs';
  }

  @override
  String get summaryAuctionNoWinner => 'Aucun acheteur';

  @override
  String summaryBuyers(int count) {
    return 'Acheteurs ($count)';
  }

  @override
  String summaryBuyerLine(int count, String amount) {
    return '$count articles · $amount';
  }

  @override
  String get summaryPrepareOrders => 'Préparer les commandes';

  @override
  String get summaryNothing => 'Rien n\'a été vendu pendant ce live.';

  @override
  String get analyticsOpen => 'Mes statistiques';

  @override
  String get analyticsTitle => 'Statistiques';

  @override
  String get analyticsSales => 'Ventes';

  @override
  String analyticsPrevious(String amount) {
    return 'Avant : $amount';
  }

  @override
  String get analyticsOrders => 'Commandes';

  @override
  String get analyticsCompleted => 'Commandes livrées';

  @override
  String get analyticsProducts => 'Articles vendus';

  @override
  String get analyticsAverageOrder => 'Panier moyen';

  @override
  String get analyticsAverageAuction => 'Prix moyen aux enchères';

  @override
  String get analyticsConfirmation => 'Taux de confirmation';

  @override
  String get analyticsDelivery => 'Taux de livraison réussie';

  @override
  String get analyticsCancellation => 'Taux d\'annulation';

  @override
  String get analyticsRefusal => 'Taux de refus à la livraison';

  @override
  String get analyticsReturn => 'Taux de retours';

  @override
  String get analyticsRepeat => 'Acheteurs revenus';

  @override
  String get analyticsTopLives => 'Meilleurs lives';

  @override
  String get analyticsTopCategories => 'Meilleures catégories';

  @override
  String get analyticsEmpty =>
      'Aucune commande sur cette période pour l\'instant.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsTile => 'Notifications';

  @override
  String notificationsUnread(String count) {
    return '$count nouvelles';
  }

  @override
  String get notificationsEmpty => 'Aucune notification pour l\'instant';

  @override
  String get notificationPrefsTitle => 'Ce que tu veux recevoir';

  @override
  String get notificationGroupLives => 'Lives des vendeurs que tu suis';

  @override
  String get notificationGroupAuctions => 'Enchères (surenchère, victoire)';

  @override
  String get notificationGroupOrders => 'Achats et commandes';

  @override
  String get notificationGroupSelling =>
      'Ventes (stock faible, demande vendeur)';

  @override
  String get notificationPushNote =>
      'Les notifications sur le téléphone arriveront quand le serveur sera prêt. Pour l\'instant, tu les trouves ici.';

  @override
  String notifFollowedLive(String title) {
    return 'Un live vient de commencer : $title';
  }

  @override
  String notifLiveScheduled(String title, String when) {
    return 'Nouveau live programmé : $title ($when)';
  }

  @override
  String notifLiveReminder(String title) {
    return 'Le live commence dans une heure : $title';
  }

  @override
  String notifPurchaseConfirmed(String amount) {
    return 'Félicitations ! Le produit est à toi pour $amount';
  }

  @override
  String notifOutbid(String amount) {
    return 'Quelqu\'un a surenchéri : $amount';
  }

  @override
  String notifAuctionWon(String amount) {
    return 'Tu as remporté l\'enchère à $amount';
  }

  @override
  String notifOrderUpdate(String number) {
    return 'Commande $number mise à jour';
  }

  @override
  String get notifRequestUpdate => 'Du nouveau sur ta demande';

  @override
  String notifLowStock(String title, String stock) {
    return 'Stock faible : $title (il reste $stock)';
  }

  @override
  String get notifApplicationApproved =>
      'Demande vendeur acceptée, tu peux commencer à vendre';

  @override
  String get notifApplicationRefused =>
      'Demande vendeur refusée, consulte le motif';

  @override
  String get ruleLimitReached =>
      'Limite atteinte. Supprime quelque chose avant d\'en ajouter.';

  @override
  String get follow => 'Suivre';

  @override
  String get unfollow => 'Suivi';

  @override
  String followerCount(String count) {
    return '$count abonnés';
  }

  @override
  String get shareShop => 'Partager la boutique';

  @override
  String get shareLive => 'Partager le live';

  @override
  String shareShopText(String name, String link) {
    return 'Découvre la boutique $name sur FripiLive : $link';
  }

  @override
  String shareLiveText(String title, String link) {
    return 'Live $title sur FripiLive : $link';
  }

  @override
  String get bookmark => 'Enregistrer';

  @override
  String get unbookmark => 'Enregistré';

  @override
  String get followingLiveNow => 'En live';

  @override
  String get followingUpcoming => 'À venir';

  @override
  String get followingBookmarkedItems => 'Produits enregistrés';

  @override
  String get followingBookmarkedLives => 'Lives enregistrés';

  @override
  String get followingSavedSearches => 'Recherches enregistrées';

  @override
  String get followingNothingYet =>
      'Suis des vendeurs, enregistre des produits et des lives, et ils apparaîtront ici.';

  @override
  String get saveSearch => 'Enregistrer la recherche';

  @override
  String get saveSearchName => 'Nom de la recherche';

  @override
  String get saveSearchDone => 'Enregistrée';

  @override
  String get deleteSavedSearch => 'Supprimer';

  @override
  String get ruleAlreadyReviewed =>
      'Tu as déjà donné ton avis sur cette commande';

  @override
  String get ruleInvalidReview =>
      'Vérifie : 1 à 5 étoiles, 1000 caractères et 3 photos maximum';

  @override
  String notifReviewReceived(String stars, String number) {
    return 'Nouvel avis $stars★ sur la commande $number';
  }

  @override
  String get reviewsTitle => 'Avis';

  @override
  String get reviewNone => 'Aucun avis pour l\'instant';

  @override
  String reviewAverage(String average, String count) {
    return '$average ($count avis)';
  }

  @override
  String reviewVerifiedBuyer(String name) {
    return '$name · achat vérifié';
  }

  @override
  String reviewSellerReply(String reply) {
    return 'Réponse du vendeur : $reply';
  }

  @override
  String get reviewReply => 'Répondre';

  @override
  String get reviewReplyDone => 'Réponse envoyée';

  @override
  String get reviewReport => 'Signaler';

  @override
  String get reviewReportDone => 'Transmis à l\'équipe, elle va vérifier';

  @override
  String get reviewWrite => 'Évaluer la commande';

  @override
  String get reviewMine => 'Ton avis';

  @override
  String get reviewStars => 'Étoiles (obligatoire)';

  @override
  String get reviewQuality => 'Qualité du produit';

  @override
  String get reviewCommunication => 'Attitude du vendeur';

  @override
  String get reviewPackaging => 'Emballage';

  @override
  String get reviewAccuracy => 'Conforme à la description';

  @override
  String get reviewBody => 'Écris ton avis (facultatif)';

  @override
  String get reviewSend => 'Envoyer';

  @override
  String get reviewDone => 'Merci pour ton avis';

  @override
  String get homeCategories => 'Catégories';

  @override
  String get homePopularSellers => 'Vendeurs populaires';

  @override
  String get homeTrendingSellers => 'En vogue cette semaine';

  @override
  String get homeNewSellers => 'Nouveaux vendeurs';

  @override
  String get filterTitle => 'Filtres';

  @override
  String get filterGovernorate => 'Gouvernorat du vendeur';

  @override
  String get filterAnyGovernorate => 'Tous les gouvernorats';

  @override
  String get filterRating => 'Note du vendeur';

  @override
  String get filterAny => 'Tous';

  @override
  String filterRatingAtLeast(String stars) {
    return '$stars+ ★';
  }

  @override
  String get filterFormat => 'Mode de vente';

  @override
  String get filterMinPrice => 'Prix min (DT)';

  @override
  String get filterMaxPrice => 'Prix max (DT)';

  @override
  String get filterClear => 'Tout effacer';

  @override
  String get filterApply => 'Afficher';

  @override
  String get discoveryProducts => 'Produits';

  @override
  String get filterRemove => 'Retirer le filtre';

  @override
  String get reasonFollowed => 'Vendeur que tu suis';

  @override
  String get reasonInterest => 'Comme les articles que tu aimes';

  @override
  String get reasonSimilar => 'Comme les vendeurs que tu suis';

  @override
  String get reasonNewSeller => 'Nouveau vendeur';

  @override
  String get performanceTitle => 'Ton classement dans l\'app';

  @override
  String performanceScore(String score) {
    return '$score / 100';
  }

  @override
  String get performanceHint =>
      'Basé sur les notes, la livraison, les annulations, les réclamations et les abonnés des 90 derniers jours.';

  @override
  String get performanceRating => 'Note';

  @override
  String get performanceRatingFew => 'Pas encore (3 avis requis)';

  @override
  String get performanceDelivery => 'Livraisons réussies';

  @override
  String get performanceCancels => 'Tes annulations';

  @override
  String get performanceComplaints => 'Réclamations acceptées';

  @override
  String get performanceFollowers => 'Abonnés';

  @override
  String get ruleBlocked =>
      'Impossible d\'envoyer : l\'un de vous a bloqué l\'autre';

  @override
  String get ruleInvalidMessage =>
      'Le message doit contenir entre 1 et 1000 caractères';

  @override
  String get messagesTitle => 'Messages';

  @override
  String get messagesEmpty => 'Aucune conversation';

  @override
  String messagesUnread(String count) {
    return '$count nouveaux';
  }

  @override
  String get messageHint => 'Écris un message...';

  @override
  String get messageSend => 'Envoyer';

  @override
  String get messageSeller => 'Envoyer un message';

  @override
  String get messageBuyer => 'Écrire au client';

  @override
  String get messageAttachItem => 'Ajouter un produit';

  @override
  String get messagePickItem => 'Choisir un produit';

  @override
  String messageAboutOrder(String number) {
    return 'À propos de la commande #$number';
  }

  @override
  String get messageBlock => 'Bloquer';

  @override
  String get messageUnblock => 'Débloquer';

  @override
  String get messageBlockedBanner =>
      'Tu as bloqué cette personne. Elle ne peut pas t\'écrire.';

  @override
  String get messageReport => 'Signaler';

  @override
  String get messageReportDone => 'Signalement reçu, merci';

  @override
  String get messageNoReply =>
      'Le vendeur peut te répondre seulement si tu écris en premier ou si vous avez une commande';

  @override
  String get notificationGroupMessages => 'Messages';

  @override
  String notifMessage(String name, String preview) {
    return '$name : $preview';
  }

  @override
  String get ruleInvalidFlashSale =>
      'La réduction, la quantité et la durée doivent être valides';

  @override
  String get ruleFlashSaleRunning =>
      'Une vente flash est déjà en cours dans ce live';

  @override
  String get flashSaleStart => 'Lancer une vente flash';

  @override
  String get flashKindPercent => 'Pourcentage';

  @override
  String get flashKindAmount => 'Montant (DT)';

  @override
  String get flashValuePercent => 'Réduction (%)';

  @override
  String get flashValueAmount => 'Réduction (DT)';

  @override
  String get flashQuantity => 'Quantité à ce prix';

  @override
  String get flashDuration => 'Durée';

  @override
  String flashMinutes(int count) {
    return '$count min';
  }

  @override
  String flashPreview(String price) {
    return 'Nouveau prix : $price';
  }

  @override
  String get flashSaleGo => 'Lancer';

  @override
  String get flashSaleEnd => 'Arrêter';

  @override
  String flashSaleTitle(String title) {
    return 'Flash : $title';
  }

  @override
  String flashLeft(int count) {
    return 'Plus que $count à ce prix';
  }

  @override
  String flashOff(int percent) {
    return '-$percent%';
  }

  @override
  String get ruleInvalidCoupon =>
      'Le code, la réduction ou la durée n\'est pas valide';

  @override
  String get ruleCouponCodeTaken => 'Tu as déjà ce code';

  @override
  String get ruleCouponNotValid => 'Ce code n\'est pas valide ou a expiré';

  @override
  String get ruleCouponMinimum => 'La commande est sous le minimum de ce code';

  @override
  String get ruleCouponUsedUp => 'Ce code ne peut plus être utilisé';

  @override
  String get ruleCouponFollowersOnly =>
      'Ce code est réservé aux abonnés de la boutique';

  @override
  String get couponsTitle => 'Codes promo';

  @override
  String get couponsEmpty =>
      'Tu n\'as aucun code promo. Crées-en un pour tes clients.';

  @override
  String get couponNew => 'Nouveau code';

  @override
  String get couponCodeLabel => 'Code (3 à 20 lettres ou chiffres)';

  @override
  String get couponMinLabel => 'Commande minimum (DT, facultatif)';

  @override
  String get couponMaxUsesLabel =>
      'Nombre d\'utilisations au total (facultatif)';

  @override
  String get couponDaysLabel => 'Valable pendant';

  @override
  String couponDays(int count) {
    return '$count jours';
  }

  @override
  String get couponOnce => 'Une fois par client';

  @override
  String get couponFollowers => 'Seulement pour mes abonnés';

  @override
  String get couponCreate => 'Créer le code';

  @override
  String couponUses(int count) {
    return 'Utilisations : $count';
  }

  @override
  String couponUsesOf(int count, int max) {
    return 'Utilisations : $count/$max';
  }

  @override
  String couponExpires(String date) {
    return 'Expire le $date';
  }

  @override
  String get couponOff => 'Expiré ou désactivé';

  @override
  String couponMinShort(String amount) {
    return 'Min $amount';
  }

  @override
  String get couponFollowersShort => 'Abonnés seulement';

  @override
  String get checkoutCouponLabel => 'Code promo';

  @override
  String get checkoutCouponApply => 'Appliquer';

  @override
  String get checkoutCouponRemove => 'Retirer le code';

  @override
  String orderDiscount(String code) {
    return 'Réduction ($code)';
  }

  @override
  String get ruleInvalidOffer =>
      'Le prix doit être au moins la moitié du prix de l\'article et inférieur à celui-ci';

  @override
  String get ruleOfferClosed =>
      'Cette offre a expiré ou a déjà reçu une réponse';

  @override
  String get ruleOfferAlreadyOpen => 'Tu as déjà une offre sur cet article';

  @override
  String get offerMake => 'Proposer un prix';

  @override
  String offerRegular(String price) {
    return 'Son prix : $price';
  }

  @override
  String offerRange(String min, String price) {
    return 'De $min à moins de $price';
  }

  @override
  String offerTheirs(String amount) {
    return 'Son offre : $amount';
  }

  @override
  String get offerAmountLabel => 'Prix (DT)';

  @override
  String get offerSend => 'Envoyer';

  @override
  String get offerSent => 'Offre envoyée au vendeur';

  @override
  String offerPending(String amount) {
    return 'Offre $amount · en attente du vendeur';
  }

  @override
  String offerCountered(String amount) {
    return 'Le vendeur te propose $amount';
  }

  @override
  String get offerWithdraw => 'Retirer';

  @override
  String get offerAccept => 'Accepter';

  @override
  String get offerReject => 'Refuser';

  @override
  String get offerCounter => 'Proposer un autre prix';

  @override
  String get offerCounterTitle => 'Autre prix';

  @override
  String offerAccepted(String amount) {
    return 'Marché conclu ! Article réservé à $amount';
  }

  @override
  String get sellerOffersTab => 'Offres';

  @override
  String get sellerOffersEmpty => 'Aucune offre';

  @override
  String sellerOfferLine(String name, String amount, String price) {
    return '$name propose $amount (prix $price)';
  }

  @override
  String sellerOfferCountered(String name, String amount) {
    return '$name : tu as proposé $amount, en attente de sa réponse';
  }

  @override
  String notifOfferReceived(String amount, String title) {
    return 'Nouvelle offre de $amount sur $title';
  }

  @override
  String notifOfferCountered(String amount, String title) {
    return 'Le vendeur te propose $amount pour $title';
  }

  @override
  String notifOfferAccepted(String title, String amount) {
    return 'Offre acceptée : $title à $amount';
  }

  @override
  String notifOfferRejected(String title) {
    return 'Offre refusée : $title';
  }

  @override
  String get ruleCouponReturningOnly =>
      'Ce code est réservé aux clients ayant déjà une commande terminée avec la boutique';

  @override
  String get ruleInvalidLoyalty =>
      'Vérifie le nombre, la réduction et la durée';

  @override
  String get couponReturning => 'Seulement pour les clients fidèles';

  @override
  String get couponReturningShort => 'Clients fidèles';

  @override
  String get loyaltyTitle => 'Points et badges';

  @override
  String loyaltyPoints(int count) {
    return '$count points';
  }

  @override
  String loyaltyNext(int missing, String badge) {
    return 'Encore $missing points pour le badge $badge';
  }

  @override
  String get loyaltyNotMoney =>
      'Les points sont juste des cadeaux : ils ne s\'échangent pas contre de l\'argent et ne se transfèrent pas.';

  @override
  String get loyaltyRewards => 'Codes cadeaux';

  @override
  String get loyaltyRewardUsed => 'Utilisé';

  @override
  String get loyaltyHistory => 'Historique des points';

  @override
  String get loyaltyEmpty =>
      'Tu n\'as aucun point. Chaque dinar payé sur une commande terminée = 1 point.';

  @override
  String loyaltyEarned(String shop) {
    return 'Commande chez $shop';
  }

  @override
  String get loyaltyReversed => 'Commande retournée';

  @override
  String get badgeFirstOrder => 'Première commande';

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
    return '$returning clients sur $total sont revenus';
  }

  @override
  String loyaltyReturningOrders(int returning, int total) {
    return '$returning commandes sur $total viennent de clients fidèles';
  }

  @override
  String get loyaltyProgramTitle => 'Programme de fidélité';

  @override
  String get loyaltyProgramHelp =>
      'Chaque fois qu\'un client atteint un nombre de commandes chez toi, il reçoit un code cadeau personnel.';

  @override
  String get loyaltyActive => 'Programme actif';

  @override
  String get loyaltyOrdersLabel => 'Récompense toutes les X commandes';

  @override
  String get loyaltySaved => 'Enregistré';

  @override
  String notifLoyaltyReward(String shop, String code) {
    return 'Cadeau de $shop : code $code';
  }

  @override
  String get ruleMuted =>
      'Le vendeur t\'a mis en sourdine un moment, tu ne peux pas écrire pour l\'instant';

  @override
  String get ruleBlockedWord => 'Ton commentaire contient un mot interdit';

  @override
  String get ruleInvalidBlockedWord => 'Un seul mot, de 2 à 30 caractères';

  @override
  String get ruleInvalidMute => 'Choisis 5, 15 ou 60 minutes';

  @override
  String get ruleVerifiedBuyersOnly =>
      'Ce live est réservé aux clients ayant déjà reçu une commande';

  @override
  String get ruleInvalidPoll =>
      'Une question et 2 à 4 réponses (40 caractères max par réponse)';

  @override
  String get rulePollOpen => 'Un sondage est déjà ouvert, ferme-le d\'abord';

  @override
  String get rulePollClosed => 'Sondage fermé';

  @override
  String get audienceTab => 'Audience';

  @override
  String viewersTitle(int count) {
    return 'Spectateurs ($count)';
  }

  @override
  String get viewersEmpty => 'Personne n\'est encore entré';

  @override
  String get viewerVerified => 'Vérifié';

  @override
  String viewerMutedUntil(String time) {
    return 'En sourdine jusqu\'à $time';
  }

  @override
  String muteFor(int minutes) {
    return 'Sourdine $minutes min';
  }

  @override
  String get unmuteViewer => 'Réactiver';

  @override
  String get blockViewer => 'Bloquer';

  @override
  String get viewerBlockedDone => 'Bloqué : il ne peut plus écrire ni acheter';

  @override
  String get verifiedOnlyTitle => 'Achat réservé aux clients vérifiés';

  @override
  String get verifiedOnlySubtitle => 'Ceux qui ont déjà reçu une commande';

  @override
  String get blockedWordsButton => 'Mots interdits';

  @override
  String get blockedWordsTitle => 'Mots interdits dans le chat';

  @override
  String get blockedWordHint => 'Mot';

  @override
  String get blockedWordAdd => 'Ajouter';

  @override
  String get blockedWordsEmpty => 'Aucun mot';

  @override
  String get newPollButton => 'Nouveau sondage';

  @override
  String get pollQuestionLabel => 'Question';

  @override
  String pollOptionLabel(int n) {
    return 'Réponse $n';
  }

  @override
  String get pollAddOption => 'Ajouter une réponse';

  @override
  String get pollStart => 'Envoyer';

  @override
  String get pollClose => 'Fermer';

  @override
  String pollVotes(int count) {
    return 'Votes : $count';
  }

  @override
  String get pollClosedLabel => 'Fermé';

  @override
  String get chatFilterAll => 'Tout';

  @override
  String get chatFilterQuestions => 'Questions';

  @override
  String get chatFilterBuyers => 'Acheteurs';

  @override
  String get hideMessage => 'Masquer';

  @override
  String get showMessage => 'Afficher';

  @override
  String get hiddenLabel => 'masqué';

  @override
  String mutedNotice(String time) {
    return 'Le vendeur t\'a mis en sourdine jusqu\'à $time';
  }

  @override
  String get verifiedOnlyNotice =>
      'Achat réservé aux clients ayant déjà reçu une commande';

  @override
  String get statsTitle => 'Stats du live';

  @override
  String get openLiveStats => 'Stats';

  @override
  String get statsViewers => 'Spectateurs en ce moment';

  @override
  String get statsDuration => 'Durée';

  @override
  String get statsProducts => 'Produits vendus';

  @override
  String get statsActiveOrders => 'Commandes en cours';

  @override
  String get statsGross => 'Valeur des commandes (estimation)';

  @override
  String get statsAuction => 'Des enchères (estimation)';

  @override
  String get statsFixed => 'De Buy now (estimation)';

  @override
  String get statsNewFollowers => 'Nouveaux abonnés';

  @override
  String get statsShares => 'Partages';

  @override
  String get statsTopBuyers => 'Meilleurs clients';

  @override
  String get statsBidders => 'Enchérisseurs en ce moment';

  @override
  String get statsStock => 'Stock restant';

  @override
  String get analyticsTopProducts => 'Meilleurs produits';

  @override
  String get analyticsConversion => 'Spectateurs devenus acheteurs';

  @override
  String get analyticsNewFollowers => 'Nouveaux abonnés';

  @override
  String liveConversionShort(String percent) {
    return '$percent ont acheté';
  }

  @override
  String get ruleReservationLimit =>
      'Tu as trop d\'articles non confirmés. Confirme d\'abord tes commandes';

  @override
  String get ruleAccountRestricted =>
      'Ton compte ne peut pas acheter pour le moment';

  @override
  String get ruleTooManyRequests =>
      'Trop de tentatives d\'un coup, attends un peu et réessaie';

  @override
  String get ruleInvalidAppeal => 'Écris entre 10 et 500 caractères';

  @override
  String get ruleAppealOpen => 'Tu as déjà une demande en attente de réponse';

  @override
  String get trustTile => 'Mon compte et mes achats';

  @override
  String trustReservations(int open, int limit) {
    return '$open/$limit articles en attente de confirmation';
  }

  @override
  String get trustGood => 'Ton compte est en règle';

  @override
  String get trustRestricted =>
      'Ton compte est limité : tu ne peux réserver que quelques articles avant de confirmer';

  @override
  String get trustBlocked =>
      'Ton compte est bloqué pour les achats, les enchères et les offres';

  @override
  String trustUntil(String date) {
    return 'Jusqu\'au $date';
  }

  @override
  String get trustWhy =>
      'La limite s\'applique quand un colis est refusé ou qu\'une commande n\'est pas confirmée. Confirme tes commandes et accepte tes colis pour retrouver ta limite.';

  @override
  String get trustAppeal => 'Une erreur ? Envoie une demande';

  @override
  String get trustAppealHint =>
      'Dis-nous pourquoi tu veux qu\'on revoie la limite';

  @override
  String get trustAppealSend => 'Envoyer';

  @override
  String get trustAppealOpen => 'Demande reçue, on la traite au plus vite';

  @override
  String get trustAppealAnswered => 'On a répondu à ta demande';

  @override
  String get ruleInvalidAutoBid => 'Le max doit être entre 0 et 100 000 DT';

  @override
  String get autoBidOpen => 'Enchère auto';

  @override
  String get autoBidTitle => 'Enchère automatique';

  @override
  String get autoBidHelp =>
      'On enchérit pour toi, palier par palier, jusqu\'à ton max. Personne ne voit ton max.';

  @override
  String get autoBidMax => 'Prix max (DT)';

  @override
  String get autoBidSave => 'Enregistrer';

  @override
  String autoBidMine(String amount) {
    return 'Auto jusqu\'à $amount';
  }

  @override
  String get autoBidCancel => 'Annuler l\'auto';

  @override
  String get autoBidSaved => 'Enchère auto enregistrée';

  @override
  String get autoBidTag => 'auto';

  @override
  String get rulePreBiddingOff =>
      'Le vendeur n\'a pas ouvert les enchères avant le live pour cet article';

  @override
  String get preBidOpen => 'Pré-enchère';

  @override
  String get preBidTitle => 'Enchérir avant le live';

  @override
  String get preBidHelp =>
      'Indique le prix max que tu es prêt à mettre. Quand l\'enchère commence, on enchérit pour toi palier par palier jusqu\'à ton max. Personne ne voit ton max.';

  @override
  String preBidMine(String amount) {
    return 'Pré-enchère : jusqu\'à $amount';
  }

  @override
  String get preBidSaved => 'Ton enchère est enregistrée';

  @override
  String get preBidCancel => 'Annuler l\'enchère';

  @override
  String get preBidToggle => 'Enchères avant le live';

  @override
  String preBidCount(int count) {
    return '$count enchérisseurs';
  }

  @override
  String get openCamera => 'Caméra sur ce téléphone';

  @override
  String get openCameraHelp => 'Ce téléphone diffuse le live';

  @override
  String get openControls => 'Télécommande';

  @override
  String get openControlsHelp =>
      'Deuxième téléphone : épingle, enchères et commandes, sans caméra';

  @override
  String get controlsBanner => 'Télécommande · caméra sur un autre téléphone';

  @override
  String get liveOrdersTab => 'Commandes';

  @override
  String get liveOrdersEmpty => 'Aucune commande dans ce live pour l\'instant';

  @override
  String checkoutJoinsPackage(String number) {
    return 'Part avec $number dans un seul colis : livraison gratuite';
  }

  @override
  String orderDeliveryInPackage(String number) {
    return 'Livraison (avec $number)';
  }

  @override
  String packageWith(String number) {
    return 'Colis avec $number';
  }

  @override
  String get techCheck => 'Test avant le live';

  @override
  String get checkTitle => 'Test avant le live';

  @override
  String get checkFrontCamera => 'Caméra avant';

  @override
  String get checkBackCamera => 'Caméra arrière';

  @override
  String get checkCamera => 'Caméra';

  @override
  String get checkMic => 'Micro';

  @override
  String get checkNetwork => 'Connexion';

  @override
  String get checkProducts => 'Produits';

  @override
  String get checkProductsHelp =>
      'Ajoute des produits au live ou complète leurs infos';

  @override
  String checkQuality(String preset) {
    return 'Qualité : $preset';
  }

  @override
  String get checkWeakNetwork =>
      'Connexion faible : le live peut se couper. Rapproche-toi du Wi-Fi ou change d\'endroit.';

  @override
  String get checkNoNetwork =>
      'Pas de connexion : tu ne peux pas lancer le live.';

  @override
  String get checkAgain => 'Refaire le test';

  @override
  String get checkChecking => 'Test en cours';

  @override
  String get checkOk => 'OK';

  @override
  String get checkWarning => 'Attention';

  @override
  String get checkFailed => 'Ne marche pas';

  @override
  String get checkNoPreview => 'Pas d\'aperçu de la caméra';

  @override
  String get rehearsalButton => 'Répétition';

  @override
  String get rehearsalTitle => 'Répétition privée';

  @override
  String get rehearsalBanner =>
      'Répétition privée : personne ne te voit, et les ventes sont des tests. Aucune commande n\'est créée.';

  @override
  String get rehearsalBuy => 'Un client test achète';

  @override
  String get rehearsalPin => 'Épingler';

  @override
  String get rehearsalStartAuction => 'Enchère test';

  @override
  String get rehearsalBid => 'Un client test enchérit';

  @override
  String get rehearsalClose => 'Clôturer';

  @override
  String get rehearsalNoBid => 'Aucune enchère pour l\'instant';

  @override
  String rehearsalLeader(String buyer) {
    return 'En tête : $buyer';
  }

  @override
  String rehearsalSoldTo(String buyer) {
    return 'Vendu à $buyer';
  }

  @override
  String get rehearsalUnsold => 'Non vendu';

  @override
  String rehearsalBuyer(int n) {
    return 'Client test $n';
  }

  @override
  String rehearsalSales(int count) {
    return '$count ventes test';
  }

  @override
  String get rehearsalEnd => 'Terminer la répétition';

  @override
  String get liveRepeatWeekly => 'Chaque semaine';

  @override
  String get liveRepeatWeeklyHelp =>
      'À la fin du live, le suivant est programmé automatiquement une semaine après, avec les produits restants.';

  @override
  String get liveWeekly => 'Chaque semaine';

  @override
  String get liveCancelStopsSeries =>
      'Annuler arrête les lives hebdomadaires. Pour sauter une semaine, change plutôt l\'horaire.';

  @override
  String interestedCount(int count) {
    return '$count intéressés (en favoris)';
  }

  @override
  String get webSellersOnly =>
      'Ce site est réservé aux vendeurs. Pour acheter, ouvre l\'application FripiLive sur ton téléphone.';

  @override
  String get webGoLiveFromPhone =>
      'Lance le live depuis ton téléphone. Ici, tu peux le gérer une fois commencé.';

  @override
  String get shopDeliveryDays => 'Délai de livraison';

  @override
  String get shopDeliveryDaysHelp =>
      'Combien de jours met en général une commande pour arriver chez le client. Affiché dans la boutique et dans les lives.';

  @override
  String get shopDeliveryDaysUnset => 'Non défini';

  @override
  String deliveryDaysShort(int count) {
    return '$count j';
  }

  @override
  String shopDeliveryTime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return 'Livré en général en $_temp0';
  }

  @override
  String get buyChatHint => 'Pose une question à la boutique sur le produit…';

  @override
  String liveWinnerBought(String code) {
    return 'a acheté $code !';
  }

  @override
  String get liveWinnerAuction => 'a remporté l\'enchère !';

  @override
  String liveLeading(String name) {
    return '$name est en tête !';
  }

  @override
  String get liveSoundOn => 'Activer le son';

  @override
  String get liveSoundOff => 'Couper le son';

  @override
  String get liveSettings => 'Réglages';

  @override
  String get liveShareLabel => 'Partager';

  @override
  String get liveWalletLabel => 'Ma commande';

  @override
  String get liveShopLabel => 'Boutique';

  @override
  String get liveWalletTitle => 'Ma commande dans ce live';

  @override
  String get liveWalletEmpty =>
      'Tu n\'as encore rien acheté dans ce live. Chaque produit acheté s\'ajoute à la commande.';

  @override
  String get liveWalletCash =>
      'Paiement en espèces à la livraison, aucun paiement dans l\'application.';

  @override
  String get liveMyOrders => 'Toutes mes commandes';

  @override
  String get liveHideChat => 'Masquer les commentaires';

  @override
  String get liveShowChat => 'Afficher les commentaires';

  @override
  String get liveLeave => 'Quitter le live';

  @override
  String get liveMaxBid => 'Max';

  @override
  String liveBuyAction(String price) {
    return 'Acheter · $price';
  }

  @override
  String liveStockLeft(int count) {
    return 'Reste $count';
  }

  @override
  String get liveDeliveryExtra => '+ livraison';

  @override
  String get liveLike => 'J\'aime';

  @override
  String get liveMyBidTitle => 'Ta mise';

  @override
  String get liveWatchToWin => 'Regarde et gagne';

  @override
  String get liveGiveaway => 'Giveaway';

  @override
  String liveGiveawayEntries(int count) {
    return '$count participants';
  }

  @override
  String liveViewers(int count) {
    return '$count spectateurs';
  }

  @override
  String get ruleAccountFrozen =>
      'Ton compte est gelé en attendant vérification : boutique, lives, commandes et messages sont en pause';

  @override
  String get accountSecurityTile => 'Sécurité du compte';

  @override
  String get accountSecurityFrozenShort => 'Gelé en attendant vérification';

  @override
  String get accountSecurityTitle => 'Sécurité du compte';

  @override
  String get accountSecurityGoogle =>
      'Ton compte est lié à Google, tu n\'as pas de mot de passe FripiLive. En cas d\'oubli, de vol ou de changement de téléphone : récupère ton compte Google et reconnecte-toi, tu retrouveras tout comme avant.';

  @override
  String get signOutOthers => 'Déconnecter les autres téléphones';

  @override
  String get signOutOthersHelp =>
      'Ferme FripiLive sur tous les autres téléphones ou navigateurs, celui-ci reste connecté.';

  @override
  String get signOutOthersConfirm =>
      'Te déconnecter de tous les autres téléphones ?';

  @override
  String get signOutOthersYes => 'Oui, déconnecter';

  @override
  String get signOutOthersDone => 'Tu as été déconnecté des autres téléphones.';

  @override
  String get reportHacked => 'Mon compte a été piraté';

  @override
  String get reportHackedHelp =>
      'On gèle la boutique, les lives et les commandes le temps de vérifier ton compte nous-mêmes.';

  @override
  String get reportHackedTitle => 'Ton compte a été piraté ?';

  @override
  String get reportHackedBody =>
      'Quand tu envoies :\n• les lives en cours sont arrêtés\n• la boutique, les commandes ouvertes et les messages sont gelés\n• on te déconnecte de tous les autres téléphones\nEnsuite, on vérifie ton compte nous-mêmes et on te le rend.';

  @override
  String get reportHackedGoogleFirst =>
      'Avant tout, sécurise ton compte Google (change le mot de passe).';

  @override
  String get reportHackedNote => 'Que s\'est-il passé ? (facultatif)';

  @override
  String get reportHackedSend => 'Geler mon compte';

  @override
  String get reportHackedDone =>
      'Ton compte est gelé. On le vérifie et on te le rend.';

  @override
  String accountFrozenBanner(String date) {
    return 'Ton compte est gelé depuis le $date. La boutique, les lives, les commandes ouvertes et les messages sont en pause jusqu\'à notre vérification.';
  }

  @override
  String get accountReleasedNote =>
      'On a vérifié ton compte, il fonctionne à nouveau.';

  @override
  String notifBuyRequest(
    String name,
    String code,
    String title,
    String amount,
  ) {
    return '$name veut acheter $code $title à $amount';
  }

  @override
  String notifBuyRequestBackup(
    String name,
    String code,
    String title,
    String amount,
    String position,
  ) {
    return '$name veut acheter $code $title à $amount (en file, n° $position)';
  }

  @override
  String notifBuyerPhone(String phone) {
    return 'Tél : $phone';
  }

  @override
  String get notifBuyerNoPhone => 'Aucun numéro indiqué';

  @override
  String get openChat => 'Ouvrir le chat';

  @override
  String get chatWithBuyer => 'Discuter avec le client';

  @override
  String get talkToSeller => 'Discuter avec le vendeur';

  @override
  String get orderSentTitle => 'Ta commande a été envoyée';

  @override
  String get orderSentBody =>
      'On a envoyé au vendeur ton nom, ton adresse, ton numéro et ce que tu veux acheter. Tu peux discuter avec lui maintenant.';

  @override
  String get orderSentLater => 'Plus tard';

  @override
  String orderMessageIntro(String number) {
    return 'Bonjour, j\'ai confirmé la commande $number.';
  }

  @override
  String orderMessageName(String name) {
    return 'Nom : $name';
  }

  @override
  String orderMessageAddress(String address) {
    return 'Adresse : $address';
  }

  @override
  String orderMessagePhone(String phone) {
    return 'Tél : $phone';
  }

  @override
  String get orderMessageWants => 'Je veux acheter :';

  @override
  String orderMessageLine(String code, String title, String price) {
    return '- Pièce code $code ($title) à $price';
  }

  @override
  String orderMessageMore(String count) {
    return '- et $count autres pièces';
  }

  @override
  String orderMessageTotal(String total) {
    return 'Total : $total livraison comprise';
  }

  @override
  String get buyNowPrivacyNote =>
      'Quand tu appuies sur Acheter, le vendeur voit ton nom et ton numéro de téléphone.';

  @override
  String buyerJoinLine(String price) {
    return 'Rejoindre la file · $price';
  }

  @override
  String get buyerJoinLineHint =>
      'Toutes les pièces sont réservées. Si quelqu\'un ne confirme pas, c\'est ton tour.';

  @override
  String get buyerHolding => 'Finalise ta commande';

  @override
  String get buyerWaiting => 'Tu es dans la file, attends ton tour';

  @override
  String get buyerSoldOut => 'Épuisé';

  @override
  String buyerPreBid(String price) {
    return 'Pré-enchère · dès $price';
  }

  @override
  String buyerPreBidMine(String price) {
    return 'Ton enchère : $price · modifier';
  }

  @override
  String get buyerAuctionSoon => 'L\'enchère n\'a pas encore commencé';

  @override
  String get buyerAuctionOver => 'Enchère terminée, attends la prochaine pièce';

  @override
  String get buyerGiveaway => 'Giveaway : regarde et tu peux gagner';

  @override
  String get buyerVerifiedOnly =>
      'Ici, l\'achat est réservé aux clients qui ont déjà reçu une commande';

  @override
  String get chipFixedPrice => 'Prix fixe';

  @override
  String get chipAuction => 'Enchère';

  @override
  String get chipAuctionNow => 'Enchère en cours';

  @override
  String get chipAuctionOver => 'Enchère terminée';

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
  String get marketBadgeNew => 'Annonce récente';

  @override
  String get marketBadgeNearby => 'Près de toi';

  @override
  String get marketEmpty => 'Aucun produit ici pour le moment';

  @override
  String get marketPickGovernorate => 'Choisis le gouvernorat';

  @override
  String get productTitle => 'Le produit';

  @override
  String get productGone => 'Ce produit n\'est plus disponible';

  @override
  String get productOnlyInLive =>
      'L\'achat se fait seulement pendant le live du vendeur';

  @override
  String productDeliveryTo(String governorate, String fee) {
    return 'Livraison à $governorate : $fee';
  }

  @override
  String get productDeliveryFree => 'Livraison gratuite';

  @override
  String get profileFollowing => 'Suivis';

  @override
  String get profileFollowingEmpty => 'Tu ne suis encore aucun vendeur';

  @override
  String get profileSaved => 'Enregistrés';

  @override
  String get productProposePrice => 'Proposer un prix';

  @override
  String offerCardTitle(String title) {
    return 'Proposition sur $title';
  }

  @override
  String offerCardAmount(String amount) {
    return 'Prix proposé : $amount';
  }

  @override
  String get offerCardWaiting => 'En attente de réponse';

  @override
  String get offerCardExpired => 'Proposition expirée';

  @override
  String get offerCardRejected => 'Proposition refusée';

  @override
  String get offerCardWithdrawn => 'Proposition retirée';

  @override
  String get offerFinishOrder => 'Terminer la commande';

  @override
  String get ordersOutsideLive => 'Hors live';

  @override
  String checkoutPriceChanged(String total) {
    return 'Le prix a changé : le nouveau total est $total. Si ça te va, confirme la commande.';
  }

  @override
  String get directFlashSale =>
      'Ce produit est en vente flash dans le live en ce moment';

  @override
  String get directOpenLive => 'Voir le live';

  @override
  String get rulePriceChanged =>
      'Le prix a changé, regarde le nouveau et réessaie';

  @override
  String get ruleAlreadyOrdered =>
      'Tu as déjà une commande pour ce produit, attends que le vendeur la confirme';

  @override
  String itemStockChanged(String stock) {
    return 'La quantité a changé : il en reste $stock. Vérifie-la puis enregistre à nouveau.';
  }

  @override
  String priceFrom(String price) {
    return 'Dès $price';
  }

  @override
  String get forYouTitle => 'Pour toi';

  @override
  String get forYouHint => 'D\'après ce que tu cherches et ce que tu ouvres';

  @override
  String get clearHistoryTile =>
      'Effacer mes recherches et ce que j\'ai ouvert';

  @override
  String get clearHistoryHint => 'Sert à choisir « Pour toi »';

  @override
  String get clearHistoryConfirm =>
      'Tout effacer ? « Pour toi » repartira de zéro.';

  @override
  String get clearHistoryDone => 'C\'est effacé';

  @override
  String get miniShopSellTile => 'Mettre un article en vente';

  @override
  String get miniShopTitle => 'Mini boutique';

  @override
  String get miniShopEmpty => 'Tu n\'as encore rien mis en vente';

  @override
  String get miniShopLimit => 'Tu peux mettre en vente 5 articles au maximum';

  @override
  String get miniShopCategoryRequired => 'Choisis une catégorie';

  @override
  String miniShopOnSale(String count, String max) {
    return '$count/$max en vente';
  }

  @override
  String get loginDevAdmin => 'Se connecter en admin (test)';

  @override
  String scoreBuyer(String points) {
    return 'Score acheteur : $points';
  }

  @override
  String scoreSeller(String points) {
    return 'Points vendeur : $points';
  }

  @override
  String moneyBought(String amount) {
    return 'Achats : $amount';
  }

  @override
  String moneySold(String amount) {
    return 'Ventes : $amount';
  }

  @override
  String get sellerClosedBadge => 'Boutique fermée';

  @override
  String get ruleSellerClosed =>
      'Boutique fermée : pas de live, de vente ni de nouvelle commande';

  @override
  String get reportSeller => 'Signaler le vendeur';

  @override
  String get reportSellerAlready =>
      'Tu as déjà signalé ce vendeur, l\'équipe s\'en occupe';

  @override
  String get reportSellerNote => 'Que s\'est-il passé ? (facultatif)';

  @override
  String get reportReasonWrongProduct => 'Mauvais produit';

  @override
  String get reportReasonAbusive => 'Propos injurieux';

  @override
  String get reportReasonNeverDelivered => 'Commande jamais reçue';

  @override
  String get reportReasonHarassment => 'Harcèlement';

  @override
  String get adminTitle => 'Admin';

  @override
  String get adminForbidden => 'Réservé à l\'admin';

  @override
  String get adminSearchHint => 'Chercher une personne...';

  @override
  String get adminFilterBuyers => 'Acheteurs';

  @override
  String get adminFilterSellers => 'Vendeurs';

  @override
  String get adminFilterClosed => 'Fermés';

  @override
  String get adminNobody => 'Personne trouvé';

  @override
  String adminOpenReports(int count) {
    return 'Signalements : $count';
  }

  @override
  String adminReports(int open, int total) {
    return 'Signalements ($open ouverts sur $total)';
  }

  @override
  String get adminOrdersBought => 'Commandes passées';

  @override
  String get adminOrdersSold => 'Commandes vendues';

  @override
  String get adminLedgerOrder => 'Commande';

  @override
  String get adminLedgerRating => 'Avis';

  @override
  String get adminLedgerInfo => 'ne change pas le score';

  @override
  String get adminAssign => 'Ajouter ou retirer des points';

  @override
  String adminPointsField(int max) {
    return 'Nombre de points (1 à $max)';
  }

  @override
  String get adminReason => 'Raison';

  @override
  String get adminClose => 'Fermer la boutique';

  @override
  String get adminCloseConfirm =>
      'Le vendeur ne pourra plus faire de live, publier de produit ni recevoir de nouvelle commande. Son live en cours s\'arrête. Les commandes ouvertes continuent normalement.';

  @override
  String get adminReopen => 'Rouvrir la boutique';

  @override
  String get adminReopenConfirm =>
      'Le vendeur pourra refaire des lives et vendre comme avant.';
}
