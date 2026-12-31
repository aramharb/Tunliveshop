// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FripiLive';

  @override
  String get discoveryTitle => 'Lives';

  @override
  String get discoverySearchHint => 'Search for something...';

  @override
  String get discoveryEmpty => 'No lives right now';

  @override
  String get liveNowBadge => 'Live now';

  @override
  String get upcomingBadge => 'Coming soon';

  @override
  String get sellerStudioTitle => 'My studio';

  @override
  String get prepareLiveTitle => 'Prepare items before the live';

  @override
  String get goLiveButton => 'Go live';

  @override
  String get liveConnecting => 'Connecting...';

  @override
  String get liveReconnecting => 'Connection lost, reconnecting...';

  @override
  String get liveEnded => 'The live has ended';

  @override
  String get liveFailed => 'Something went wrong, try again';

  @override
  String viewerCount(int count) {
    return '$count watching';
  }

  @override
  String get loginTitle => 'Welcome to FripiLive';

  @override
  String get loginSubtitle => 'Buy and sell live, at great prices';

  @override
  String get loginGoogle => 'Sign in with Google';

  @override
  String get loginGoogleSoon =>
      'Google sign-in will work once the keys are added';

  @override
  String get loginDevBuyer => 'Sign in as buyer (test)';

  @override
  String get loginDevSeller => 'Sign in as seller (test)';

  @override
  String get appLanguage => 'Language';

  @override
  String get navProfile => 'Profile';

  @override
  String get categoryAll => 'All';

  @override
  String categoryName(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'hwayej': 'Clothes',
      'hwayej_robe': 'Dresses',
      'hwayej_mrawel': 'Trousers',
      'hwayej_jean': 'Jeans',
      'hwayej_jupe': 'Skirts',
      'hwayej_tricou': 'T-shirts',
      'hwayej_chemise': 'Shirts',
      'hwayej_vestoett': 'Jackets',
      'hwayej_kabbout': 'Coats',
      'hwayej_pull': 'Sweaters',
      'hwayej_costume': 'Suits',
      'hwayej_jebba': 'Jebba and traditional wear',
      'hwayej_sport': 'Sportswear',
      'hwayej_pyjama': 'Pyjamas',
      'hwayej_dakhili': 'Underwear',
      'hwayej_hijab': 'Hijabs',
      'sbabet': 'Shoes',
      'sbabet_sbadri': 'Sneakers',
      'sbabet_sandale': 'Sandals',
      'sbabet_botte': 'Boots',
      'sbabet_talon': 'High heels',
      'sbabet_claquette': 'Slippers',
      'sbabet_mocassin': 'Loafers',
      'accessoires': 'Accessories',
      'accessoires_sac': 'Bags',
      'accessoires_montre': 'Watches',
      'accessoires_bijoux': 'Jewellery',
      'accessoires_lunettes': 'Glasses',
      'accessoires_foulard': 'Scarves',
      'accessoires_ceinture': 'Belts',
      'accessoires_casquette': 'Caps and hats',
      'accessoires_portefeuille': 'Wallets',
      'sghar': 'Kids',
      'sghar_bebe': 'Baby',
      'sghar_bnet': 'Girls',
      'sghar_wled': 'Boys',
      'sghar_sbabet': 'Kids shoes',
      'sghar_jouets': 'Toys',
      'sghar_poussette': 'Strollers',
      'maquillage': 'Beauty',
      'maquillage_wejh': 'Face',
      'maquillage_yeux': 'Eyes',
      'maquillage_levres': 'Lips',
      'maquillage_ongles': 'Nails',
      'maquillage_parfum': 'Perfume',
      'maquillage_peau': 'Skin care',
      'maquillage_cheveux': 'Hair',
      'electronique': 'Electronics',
      'electronique_telephone': 'Phones',
      'electronique_casque': 'Headphones',
      'electronique_chargeur': 'Chargers and cables',
      'electronique_montre': 'Smartwatches',
      'electronique_pc': 'Computers and tablets',
      'electronique_tv': 'TV',
      'electronique_jeuxvideo': 'Video games',
      'electronique_photo': 'Cameras',
      'electromenager': 'Home appliances',
      'electromenager_frigo': 'Fridges',
      'electromenager_machine': 'Washing machines',
      'electromenager_four': 'Ovens and cookers',
      'electromenager_climatiseur': 'Air conditioners',
      'electromenager_petit': 'Small appliances',
      'dar': 'Home',
      'dar_tapis': 'Rugs',
      'dar_rideaux': 'Curtains',
      'dar_lampe': 'Lamps',
      'dar_decoration': 'Decoration',
      'dar_mraya': 'Mirrors',
      'dar_jardin': 'Garden',
      'bitnoum': 'Bedroom',
      'bitnoum_lit': 'Beds',
      'bitnoum_matelas': 'Mattresses',
      'bitnoum_armoire': 'Wardrobes',
      'bitnoum_draps': 'Bed sheets',
      'bitnoum_couverture': 'Blankets',
      'bitnoum_oreiller': 'Pillows',
      'sala': 'Living room',
      'sala_canape': 'Sofas',
      'sala_table': 'Tables',
      'sala_meubletv': 'TV stands',
      'sala_chaise': 'Chairs',
      'sala_coussin': 'Cushions',
      'koujina': 'Kitchen',
      'koujina_fnajel': 'Cups and glasses',
      'koujina_plats': 'Plates and dishes',
      'koujina_casseroles': 'Pots and pans',
      'koujina_nappe': 'Tablecloths',
      'koujina_rangement': 'Storage',
      'sport': 'Sport',
      'sport_equipement': 'Sports equipment',
      'sport_velo': 'Bikes',
      'sport_foot': 'Football',
      'sport_camping': 'Camping',
      'ktob': 'Books and school',
      'ktob_livres': 'Books',
      'ktob_fournitures': 'School supplies',
      'ktob_cartable': 'School bags',
      'ktob_jeux': 'Educational games',
      'artisanat': 'Handicrafts',
      'artisanat_fokhar': 'Pottery',
      'artisanat_margoum': 'Margoum rugs',
      'artisanat_cuivre': 'Copper',
      'artisanat_bois': 'Wood',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get retry => 'Retry';

  @override
  String get cancel => 'Cancel';

  @override
  String get pinnedItemTitle => 'On sale now';

  @override
  String get requestNoPinned => 'Wait for the seller to show an item';

  @override
  String get simulatedLive => 'Test live (no real video)';

  @override
  String get cameraUnavailable => 'The camera isn\'t working';

  @override
  String get studioNewLive => 'New live';

  @override
  String get studioMyLives => 'My lives';

  @override
  String get studioNoLives => 'You haven\'t done a live yet';

  @override
  String get studioOpenLive => 'Continue live';

  @override
  String get newLiveTitleLabel => 'Live title';

  @override
  String get newLiveCategoryLabel => 'Category';

  @override
  String get newLiveCreate => 'Create';

  @override
  String get noItems => 'You have no items';

  @override
  String get endLiveButton => 'End live';

  @override
  String get pinButton => 'Show';

  @override
  String get pinnedLabel => 'Showing now';

  @override
  String get ruleNotOwner => 'You\'re not allowed to do this';

  @override
  String get ruleNotFound => 'Not found';

  @override
  String get ruleLiveNotOn => 'The live isn\'t on right now';

  @override
  String get networkError => 'Internet connection problem';

  @override
  String get profileRoleSeller => 'Seller';

  @override
  String get profileRoleBuyer => 'Buyer';

  @override
  String get signOut => 'Sign out';

  @override
  String get mockModeNote => 'Test mode: test data, no real money or video';

  @override
  String sellerBy(String name) {
    return 'By $name';
  }

  @override
  String get buyNow => 'Buy now';

  @override
  String get buyReserved =>
      'Congrats! The item is reserved for you, the seller will contact you to confirm';

  @override
  String buyBackup(int position) {
    return 'Someone was faster. You\'re #$position on the list: if the first buyer doesn\'t confirm, the seller will contact you';
  }

  @override
  String get buyStatusReserved => 'Reserved for you';

  @override
  String buyStatusBackup(int position) {
    return '#$position on the list';
  }

  @override
  String get ruleSoldOut => 'Sold out, someone was faster';

  @override
  String get ruleNotForSale => 'This item can\'t be bought with Buy now';

  @override
  String get ruleNotPinnable =>
      'A code, price and quantity are required before showing the item';

  @override
  String get buyersPanelTitle => 'Who bought';

  @override
  String get buyersPanelEmpty => 'No one has bought yet';

  @override
  String get purchaseStatusReserved => 'Reserved';

  @override
  String get purchaseStatusBackup => 'Waiting';

  @override
  String get passToNext => 'Pass to next';

  @override
  String get passToNextTooltip =>
      'Not confirmed: give the item to the next buyer';

  @override
  String get passedToNext => 'Passed to next';

  @override
  String buyerPosition(int position, String name) {
    return '$position. $name';
  }

  @override
  String get studioOpenPurchasesTitle => 'Pending purchases';

  @override
  String get studioOpenPurchasesEmpty => 'No pending purchases';

  @override
  String get productReady => 'Ready';

  @override
  String productMissing(String missing) {
    return 'Missing: $missing';
  }

  @override
  String get pinMissingCode => 'code';

  @override
  String get pinMissingPrice => 'price';

  @override
  String get pinMissingStock => 'quantity';

  @override
  String itemStock(int count) {
    return '$count in stock';
  }

  @override
  String get sellingMethodFixed => 'Fixed price';

  @override
  String get sellingMethodAuction => 'Auction';

  @override
  String get save => 'Save';

  @override
  String get saved => 'Saved';

  @override
  String get delete => 'Delete';

  @override
  String get deleted => 'Deleted';

  @override
  String get fieldRequired => 'This field is required';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get profileName => 'Your name';

  @override
  String get profileUsername => 'Username';

  @override
  String get profileUsernameHelp => '3 to 20 characters: a-z, 0-9, _ and .';

  @override
  String get profilePhone => 'Phone number';

  @override
  String get profilePhoneHint => '22 123 456';

  @override
  String get profilePhotoGallery => 'Choose from gallery';

  @override
  String get profilePhotoCamera => 'Take a photo';

  @override
  String get addressesTitle => 'Delivery addresses';

  @override
  String get addressesEmpty => 'You haven\'t added an address yet';

  @override
  String get addressAdd => 'Add address';

  @override
  String get addressEdit => 'Edit address';

  @override
  String get addressLabel => 'Address name (home, work...)';

  @override
  String get addressRecipient => 'Recipient';

  @override
  String get addressPhone => 'Phone number';

  @override
  String get addressSecondPhone => 'Other number (optional)';

  @override
  String get addressGovernorate => 'Governorate';

  @override
  String get addressDelegation => 'Delegation';

  @override
  String get addressStreet => 'Address (street, number, building...)';

  @override
  String get addressInstructions => 'Note for the courier (optional)';

  @override
  String get addressDefault => 'Default address';

  @override
  String get addressMakeDefault => 'Set as default';

  @override
  String get ruleInvalidPhone => 'Invalid Tunisian number: 8 digits required';

  @override
  String get ruleInvalidUsername =>
      'Invalid username: 3 to 20 characters, a-z 0-9 _ .';

  @override
  String get ruleUsernameTaken => 'This username is already taken';

  @override
  String get ruleInvalidName => 'Enter a valid name';

  @override
  String get ruleMissingAddressField =>
      'Complete the address: recipient, delegation and address';

  @override
  String get shopEditTitle => 'My shop';

  @override
  String get shopMyShop => 'My shop';

  @override
  String get shopSetUp => 'Set up your shop';

  @override
  String get shopName => 'Shop name';

  @override
  String get shopDescription => 'About the shop';

  @override
  String get shopCategories => 'What you sell';

  @override
  String get shopConditions => 'New or used';

  @override
  String get shopPhone => 'Your number';

  @override
  String get shopCity => 'Location (city)';

  @override
  String get shopDefaultFee => 'Standard delivery fee';

  @override
  String get shopFeesPerGovernorate => 'Delivery fee by governorate';

  @override
  String get shopFeesPerGovernorateHelp => 'Empty = standard fee';

  @override
  String get shopPickLogo => 'Logo';

  @override
  String get shopPickCover => 'Packaging photo';

  @override
  String get shopDeliveryPolicy => 'Delivery';

  @override
  String get shopReturnPolicy => 'Returns';

  @override
  String get shopExchangePolicy => 'Exchanges';

  @override
  String get shopLives => 'Lives';

  @override
  String get shopAboutTab => 'About';

  @override
  String get shopEditOpen => 'Edit my shop';

  @override
  String get shopProducts => 'Products';

  @override
  String get shopNoProducts => 'No products';

  @override
  String shopDeliveryFrom(String fee) {
    return 'Delivery from $fee';
  }

  @override
  String get shopOpen => 'View shop';

  @override
  String get ruleInvalidFee => 'Invalid delivery fee (0 to 100 DT)';

  @override
  String get inventoryTitle => 'Inventory';

  @override
  String get inventoryNewItem => 'New item';

  @override
  String get inventoryEmpty => 'No items here';

  @override
  String get inventorySearchHint => 'Search by name or code (#012)';

  @override
  String inventoryCounts(int available, int reserved, int sold) {
    return '$available available · $reserved reserved · $sold sold';
  }

  @override
  String get inventorySoldOut => 'Sold out';

  @override
  String get inventoryLowStock => 'Low stock';

  @override
  String get inventoryAvailable => 'Available';

  @override
  String get inventoryReserved => 'Reserved';

  @override
  String get inventorySold => 'Sold';

  @override
  String itemDeleteTitle(String code) {
    return 'Delete $code?';
  }

  @override
  String get itemDeleteBody =>
      'The product leaves your stock and your shop. This cannot be undone.';

  @override
  String get stockFilterInStock => 'In stock';

  @override
  String get itemStatusDraft => 'Draft';

  @override
  String get itemStatusActive => 'Active';

  @override
  String get itemStatusInactive => 'Inactive';

  @override
  String get itemActivate => 'Activate item';

  @override
  String get itemDeactivate => 'Deactivate item';

  @override
  String get itemDuplicate => 'Duplicate';

  @override
  String get itemEdit => 'Edit';

  @override
  String get itemTitle => 'Item name';

  @override
  String get itemPrice => 'Price';

  @override
  String get itemStartPrice => 'Starting price';

  @override
  String get itemQuantity => 'Available quantity';

  @override
  String get itemCategory => 'Category';

  @override
  String get categoryPickerTitle => 'Choose a category';

  @override
  String get categoryPickerSearch => 'Search categories...';

  @override
  String get categoryPickerEmpty => 'No category found';

  @override
  String categoryWholeGroup(String group) {
    return 'All $group';
  }

  @override
  String get tagsTitle => 'Choose tags';

  @override
  String tagsCount(int count) {
    return '$count/10';
  }

  @override
  String get tagGroupForWhom => 'For whom';

  @override
  String get tagGroupMaterial => 'Material';

  @override
  String get tagGroupStyle => 'Style';

  @override
  String get tagGroupOccasion => 'Occasion';

  @override
  String get tagGroupSeason => 'Season';

  @override
  String get tagGroupExtras => 'Extras';

  @override
  String tagName(String tag) {
    String _temp0 = intl.Intl.selectLogic(tag, {
      'nsa': 'Women',
      'rjel': 'Men',
      'sghar': 'Kids',
      'bebe': 'Baby',
      'unisex': 'Unisex',
      'coton': 'Cotton',
      'souf': 'Wool',
      'jeld': 'Leather',
      'hrir': 'Silk',
      'lin': 'Linen',
      'denim': 'Denim',
      'velours': 'Velvet',
      'khchab': 'Wood',
      'metal': 'Metal',
      'casual': 'Casual',
      'chic': 'Elegant',
      'classique': 'Classic',
      'sportif': 'Sporty',
      'vintage': 'Vintage',
      'moderne': 'Modern',
      'traditionnel': 'Traditional',
      'oversize': 'Oversized',
      'ers': 'Wedding',
      'aid': 'Eid',
      'khedma': 'Work',
      'sahra': 'Evening',
      'rentree': 'Back to school',
      'cadeau': 'Gift',
      'sif': 'Summer',
      'chta': 'Winter',
      'rabi': 'Spring',
      'khrif': 'Autumn',
      'fripe': 'Second-hand',
      'promo': 'On sale',
      'marque': 'Brand name',
      'faitmain': 'Handmade',
      'original': 'Original',
      'tounsi': 'Tunisian',
      'limite': 'Limited stock',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get itemSize => 'Size';

  @override
  String get itemColor => 'Color';

  @override
  String get itemDescription => 'A few words about the item';

  @override
  String get itemLiveOnly => 'Live only';

  @override
  String get itemLiveOnlyHelp => 'Not sold in the shop, only during lives';

  @override
  String get itemLiveOnlyBadge => 'Live only';

  @override
  String get itemSaveDraft => 'Save draft';

  @override
  String itemSaved(String code) {
    return '$code saved';
  }

  @override
  String get conditionNew => 'New';

  @override
  String get conditionSecondHand => 'Used';

  @override
  String get pinMissingActive => 'item not active';

  @override
  String get ruleItemHasSales =>
      'You can\'t delete an item someone bought, deactivate it instead';

  @override
  String get ruleInvalidItem =>
      'Complete the item: name, category, price above 0 and quantity';

  @override
  String get studioInventory => 'My inventory';

  @override
  String get liveEdit => 'Edit live';

  @override
  String get liveDescription => 'About the live';

  @override
  String get liveCover => 'Live photo or video';

  @override
  String get liveNow => 'Now';

  @override
  String get liveLater => 'Later (set a time)';

  @override
  String get liveReschedule => 'Change time';

  @override
  String get liveSchedule => 'Schedule live';

  @override
  String liveProducts(int count) {
    return 'Products ($count)';
  }

  @override
  String get liveChooseProducts => 'Choose';

  @override
  String get liveMoveUp => 'Move up';

  @override
  String liveProductsDone(int count) {
    return 'Done ($count)';
  }

  @override
  String get liveCancel => 'Cancel live';

  @override
  String get liveCancelled => 'Live cancelled';

  @override
  String get liveCancelConfirm => 'Cancel this live?';

  @override
  String get prepareNoProducts =>
      'You haven\'t picked any products for the live. You can pin any available product.';

  @override
  String get ruleInvalidLive =>
      'Complete the live: title and category, and don\'t pick a draft';

  @override
  String get ruleScheduleInPast => 'That time has passed, pick a future time';

  @override
  String get ruleLiveNotEditable =>
      'The live has started or ended, you can\'t edit it';

  @override
  String get endLiveConfirm => 'End the live now?';

  @override
  String get endLiveConfirmBody =>
      'Viewers will leave and you can\'t resume this live.';

  @override
  String get endLiveYes => 'Yes, end it';

  @override
  String get micOff => 'Mute mic';

  @override
  String get micOn => 'Unmute mic';

  @override
  String get cameraOff => 'Turn camera off';

  @override
  String get cameraOn => 'Turn camera on';

  @override
  String get switchCamera => 'Switch camera';

  @override
  String get cameraOffNotice => 'Camera is off';

  @override
  String get faceMaskOn => 'Hide my face';

  @override
  String get faceMaskOff => 'Show my face';

  @override
  String get faceMaskActive => 'Your face is hidden';

  @override
  String get faceMaskOffConfirm => 'Everyone will see your face. Are you sure?';

  @override
  String get faceMaskNoFace => 'I can\'t see your face, so it may show';

  @override
  String get faceMaskFailed =>
      'The mask stopped, so we paused the picture to keep your face hidden';

  @override
  String get linkExcellent => 'Excellent connection';

  @override
  String get linkGood => 'Good connection';

  @override
  String get linkPoor => 'Weak connection';

  @override
  String get linkLost => 'Connection lost';

  @override
  String get linkUnknown => 'Connection: checking…';

  @override
  String elapsedLabel(String time) {
    return 'Live time $time';
  }

  @override
  String get liveShop => 'Shop';

  @override
  String get liveShopBuyNow => 'Buy now';

  @override
  String get liveShopAuction => 'Auctions';

  @override
  String get liveShopSold => 'Sold';

  @override
  String get liveShopEmpty => 'No products here';

  @override
  String liveShopAvailable(int count) {
    return '$count available';
  }

  @override
  String get liveShopAuctionSoon =>
      'The auction starts when the seller shows it';

  @override
  String get liveShopImport => 'Add from stock';

  @override
  String get liveShopNewProduct => 'New product';

  @override
  String get liveShopAdded => 'Added to the live';

  @override
  String get unpinButton => 'Unpin';

  @override
  String get nextProduct => 'Next';

  @override
  String get noNextProduct => 'No more products to show';

  @override
  String get editProduct => 'Edit';

  @override
  String get ruleInvalidAuction =>
      'Starting price, increment and duration must be valid';

  @override
  String get ruleAuctionRunning => 'An auction is already running in this live';

  @override
  String get ruleAuctionOver => 'The auction has ended';

  @override
  String get ruleAuctionNotOver => 'The auction hasn\'t ended yet';

  @override
  String get ruleBidTooLow => 'Bid too low';

  @override
  String get ruleAlreadyHighest => 'You\'re already the highest bidder';

  @override
  String get auctionStart => 'Start auction';

  @override
  String get auctionStartPrice => 'Starting price (DT)';

  @override
  String get auctionIncrement => 'Minimum increment (DT)';

  @override
  String get auctionDuration => 'Duration';

  @override
  String auctionSeconds(int count) {
    return '$count s';
  }

  @override
  String get auctionStandard => 'Standard';

  @override
  String get auctionSuddenDeath => 'Fixed time';

  @override
  String get auctionModeHelp =>
      'Standard: a bid in the last 10 sec adds 10 sec. Fixed time: no extension.';

  @override
  String auctionCurrentBid(String price) {
    return 'Top bid: $price';
  }

  @override
  String auctionNoBid(String price) {
    return 'No bids yet, starts at $price';
  }

  @override
  String auctionBidders(int count) {
    return '$count bidders';
  }

  @override
  String auctionLeader(String name) {
    return 'Leading: $name';
  }

  @override
  String get auctionYouLead => 'You\'re winning!';

  @override
  String auctionBidButton(String price) {
    return 'Bid $price';
  }

  @override
  String get auctionCustomBid => 'Custom bid (DT)';

  @override
  String get auctionSend => 'Send';

  @override
  String get auctionBidPlaced => 'Your bid is placed';

  @override
  String auctionWon(String name, String price) {
    return '$name won for $price';
  }

  @override
  String auctionYouWon(String price) {
    return 'Congrats! You won for $price, the item is reserved for you';
  }

  @override
  String get auctionUnsold => 'Unsold, back to stock';

  @override
  String get auctionRestart => 'Restart auction';

  @override
  String get auctionExtended => 'Time extended!';

  @override
  String get auctionStartButton => 'Auction';

  @override
  String get ruleInvalidComment => 'Comment must be 1 to 200 characters';

  @override
  String get ruleNotPinnableMessage => 'You can only pin a comment';

  @override
  String get chatHint => 'Write a comment…';

  @override
  String get chatSend => 'Send';

  @override
  String get chatEmpty => 'No comments yet, be the first';

  @override
  String get chatSellerBadge => 'Seller';

  @override
  String chatEventPurchase(String name, String code) {
    return '🛒 $name · Buy now $code';
  }

  @override
  String chatEventBid(String name, String price) {
    return '🔨 $name · bid $price';
  }

  @override
  String chatEventWon(String name, String code, String price) {
    return '🏆 $code went to $name for $price';
  }

  @override
  String get chatPinned => 'Pinned message';

  @override
  String get pinMessage => 'Pin message';

  @override
  String get unpinMessage => 'Unpin';

  @override
  String reactionTotal(int count) {
    return 'Reactions: $count';
  }

  @override
  String get moreReactions => 'More reactions';

  @override
  String get react => 'React';

  @override
  String get tabChat => 'Chat';

  @override
  String orderRunning(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0 · $total';
  }

  @override
  String orderTitle(String number) {
    return 'Order $number';
  }

  @override
  String get orderOneParcel => 'All in one parcel';

  @override
  String get orderLineBuyNow => 'Buy now';

  @override
  String get orderLineAuction => 'Won at auction';

  @override
  String get orderSubtotal => 'Subtotal';

  @override
  String get ordersTitle => 'Orders';

  @override
  String get ordersByLive => 'By live';

  @override
  String get ordersByBuyer => 'By customer';

  @override
  String get ordersEmpty => 'No orders yet';

  @override
  String ordersGroupTotal(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders',
      one: '1 order',
    );
    return '$_temp0 · $total';
  }

  @override
  String get studioOrders => 'Orders';

  @override
  String get ruleOrderNotOpen => 'This order was already sent or closed';

  @override
  String get ruleEmptyOrder => 'The order has no items';

  @override
  String get checkoutTitle => 'Confirm order';

  @override
  String get checkoutAddress => 'Where should we deliver?';

  @override
  String get checkoutAddAddress => 'Add address';

  @override
  String get checkoutDeliveryOption => 'Shop delivery';

  @override
  String get checkoutCashTotal => 'Pay cash on delivery';

  @override
  String get checkoutCashNote =>
      'No card or online payment: pay the courier in cash when the parcel arrives.';

  @override
  String get checkoutConfirm => 'Confirm order';

  @override
  String get checkoutSent => 'Order sent to the shop, awaiting confirmation';

  @override
  String get orderGoCheckout => 'Confirm order';

  @override
  String get orderStatusOpen => 'Not confirmed yet';

  @override
  String get orderStatusAwaitingSeller => 'Awaiting shop confirmation';

  @override
  String get orderStatusConfirmed => 'Confirmed';

  @override
  String get orderStatusExpired => 'Expired';

  @override
  String get orderStatusCancelled => 'Cancelled';

  @override
  String get orderDelivery => 'Delivery';

  @override
  String get orderCashTotal => 'Due on delivery';

  @override
  String get ruleWrongOrderStatus =>
      'Not possible with the order\'s current status';

  @override
  String get ruleInvalidReason => 'Write the reason (at least 3 characters)';

  @override
  String get myOrdersTitle => 'My orders';

  @override
  String get myOrdersActive => 'Active';

  @override
  String get myOrdersPast => 'Past';

  @override
  String get myOrdersEmpty => 'No orders here';

  @override
  String orderConfirmBy(String time) {
    return 'Confirm before $time, or the items go to someone else';
  }

  @override
  String orderSeller(String name) {
    return 'Shop: $name';
  }

  @override
  String orderBuyer(String name) {
    return 'Customer: $name';
  }

  @override
  String orderFromLive(String title) {
    return 'Live: $title';
  }

  @override
  String orderCancelReason(String reason) {
    return 'Cancellation reason: $reason';
  }

  @override
  String get sellerConfirmOrder => 'Confirm order';

  @override
  String get sellerCancelOrder => 'Cancel';

  @override
  String get sellerCancelTitle => 'Cancel the order?';

  @override
  String get sellerCancelHint => 'Cancellation reason';

  @override
  String get sellerCancelNote =>
      'The items go to the next customer in line, or back to stock.';

  @override
  String get sellerCancelSubmit => 'Cancel order';

  @override
  String get orderConfirmedDone => 'Order confirmed';

  @override
  String get orderCancelledDone => 'Order cancelled';

  @override
  String orderCallBuyer(String phone) {
    return 'Call customer: $phone';
  }

  @override
  String get profileMyOrders => 'My orders';

  @override
  String get navHome => 'Home';

  @override
  String get navDiscover => 'Discover';

  @override
  String get navOrders => 'Orders';

  @override
  String get navHub => 'Hub';

  @override
  String get navStock => 'Stock';

  @override
  String get navGoLive => 'Go live';

  @override
  String get homeLiveNow => 'Live now';

  @override
  String get homeUpcoming => 'Upcoming';

  @override
  String get feedMore => 'Upcoming and sellers';

  @override
  String get feedEnd => 'No more lives right now';

  @override
  String get followingEmpty =>
      'You don\'t follow any shops yet. Find shops you like.';

  @override
  String get switchToBuying => 'Shop';

  @override
  String get switchToSelling => 'Back to Seller Hub';

  @override
  String get orderStatusPreparing => 'Preparing';

  @override
  String get orderStatusReady => 'Ready for courier';

  @override
  String get orderStatusShipped => 'Shipped';

  @override
  String get orderStatusOutForDelivery => 'Out for delivery';

  @override
  String get orderStatusDelivered => 'Delivered';

  @override
  String get orderStatusCompleted => 'Completed';

  @override
  String get orderStatusDeliveryFailed => 'Delivery failed';

  @override
  String get orderStatusRefused => 'Customer refused the parcel';

  @override
  String get orderStatusReturning => 'Returning to shop';

  @override
  String get orderStatusReturned => 'Returned to shop';

  @override
  String get stepPreparing => 'Preparation started';

  @override
  String get stepReady => 'Ready for courier';

  @override
  String get stepShipped => 'Left with the courier';

  @override
  String get stepOutForDelivery => 'On the way to the customer';

  @override
  String get stepDelivered => 'Delivered and paid';

  @override
  String get stepDeliveryFailed => 'Delivery failed';

  @override
  String get stepRefused => 'Refused by customer';

  @override
  String get stepReturning => 'Returning to shop';

  @override
  String get stepReturned => 'Returned to shop';

  @override
  String get stepNoteTitle => 'What happened?';

  @override
  String get stepNoteHint => 'Reason (e.g. no answer)';

  @override
  String get stepSubmit => 'Save';

  @override
  String get stepDone => 'Saved';

  @override
  String get deliverTitle => 'Cash collected';

  @override
  String get deliverAmount => 'Amount paid (DT)';

  @override
  String get collectedBySeller => 'I collected the cash';

  @override
  String get collectedByCourier => 'The courier collected it';

  @override
  String get returnTitle => 'The parcel came back to the shop';

  @override
  String get returnRestock => 'Put the items back in stock';

  @override
  String cashExpected(String amount) {
    return 'Cash to collect: $amount';
  }

  @override
  String cashCollectedBySeller(String amount) {
    return 'Cash: $amount, collected by you';
  }

  @override
  String cashCollectedByCourier(String amount) {
    return 'Cash: $amount, collected by courier';
  }

  @override
  String get cashNotCollected => 'Nothing collected';

  @override
  String get settlementAwaiting => 'Awaiting cash from courier';

  @override
  String get settlementSettled => 'Cash received';

  @override
  String get settleOrder => 'I got the cash';

  @override
  String get settleDone => 'Saved: cash received';

  @override
  String get confirmReceipt => 'I received the parcel';

  @override
  String get receiptDone => 'Thanks! Order complete';

  @override
  String get orderHistory => 'Order history';

  @override
  String orderStatusNote(String note) {
    return 'Note: $note';
  }

  @override
  String get ruleInvalidCash =>
      'Enter the amount paid and who collected the cash';

  @override
  String get ordersSearchHint => 'Search: name, phone, FRP-…, #code';

  @override
  String get stageAll => 'All';

  @override
  String get stageToConfirm => 'To confirm';

  @override
  String get stageToPrepare => 'To prepare';

  @override
  String get stageOnTheWay => 'On the way';

  @override
  String get stageDelivered => 'Delivered';

  @override
  String get stageClosed => 'Closed';

  @override
  String get periodAll => 'Any time';

  @override
  String get periodToday => 'Today';

  @override
  String get periodWeek => '7 days';

  @override
  String get periodMonth => '30 days';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get packingList => 'Packing list';

  @override
  String packingListTitle(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders',
      one: '1 order',
    );
    return 'Packing list · $date · $_temp0';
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
  String get ordersNoMatch => 'No orders match this filter';

  @override
  String get sellerNote => 'Internal note (only you can see it)';

  @override
  String get sellerNoteAdd => 'Add internal note';

  @override
  String get sellerNoteSave => 'Save';

  @override
  String get sellerNoteSaved => 'Note saved';

  @override
  String get cancelLine => 'Remove item';

  @override
  String get cancelLineTitle => 'Remove this item from the order?';

  @override
  String get cancelLineNote =>
      'The item goes to the next customer in line, or back to stock.';

  @override
  String get cancelLineDone => 'Item removed';

  @override
  String get ruleLastLine => 'This is the last item: cancel the whole order';

  @override
  String get shopFreeDeliveryFrom => 'Free delivery from';

  @override
  String get shopFreeDeliveryFromHelp =>
      'If the order reaches this amount, delivery is free. Empty = never.';

  @override
  String get shopFreeDeliveryInvalid => 'Invalid amount (1 to 10000 DT)';

  @override
  String get ruleInvalidShipment =>
      'Carrier name or tracking number too long, or package count not 1 to 10';

  @override
  String get shipmentTitle => 'Shipment';

  @override
  String get shipmentNone => 'Add the carrier and tracking number';

  @override
  String get shipmentCarrier => 'Delivery company';

  @override
  String get shipmentTracking => 'Tracking number';

  @override
  String get shipmentPackages => 'Number of parcels';

  @override
  String get shipmentSave => 'Save';

  @override
  String get shipmentSaved => 'Shipment saved';

  @override
  String shipmentLine(String carrier, String tracking, int packages) {
    String _temp0 = intl.Intl.pluralLogic(
      packages,
      locale: localeName,
      other: '$packages parcels',
      one: '1 parcel',
    );
    return '$carrier · $tracking · $_temp0';
  }

  @override
  String get printLabel => 'PDF label';

  @override
  String labelFrom(String shop) {
    return 'From: $shop';
  }

  @override
  String get labelTo => 'To:';

  @override
  String labelCod(String amount) {
    return 'Cash on delivery: $amount';
  }

  @override
  String labelPackage(int index, int count) {
    return 'Parcel $index/$count';
  }

  @override
  String get cashTitle => 'Cash';

  @override
  String get cashExpectedTotal => 'Still to collect';

  @override
  String get cashAwaitingTotal => 'With the courier';

  @override
  String get cashSettledTotal => 'Received';

  @override
  String get cashAwaitingList => 'Orders awaiting cash from courier';

  @override
  String get cashAwaitingEmpty => 'No cash held by the courier';

  @override
  String get recordSettlement => 'Record cash received';

  @override
  String recordSettlementCount(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders',
      one: '1 order',
    );
    return 'Record $_temp0 · $amount';
  }

  @override
  String get settlementReference => 'Reference (transfer, receipt…)';

  @override
  String settlementRecorded(String amount) {
    return 'Saved: $amount received';
  }

  @override
  String get settlementsPast => 'Cash received';

  @override
  String settlementLine(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders',
      one: '1 order',
    );
    return '$_temp0 · $date';
  }

  @override
  String get orderUpdated => 'Updated';

  @override
  String ordersUnseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count orders updated',
      one: '1 order updated',
    );
    return '$_temp0';
  }

  @override
  String get orderTracking => 'Order tracking';

  @override
  String get ruleRequestOpen => 'A request is already open for this order';

  @override
  String get ruleReturnWindowClosed =>
      'The time to report a problem has passed';

  @override
  String get ruleInvalidRequest => 'Too many photos (max 5) or invalid amount';

  @override
  String get requestCancelOrder => 'I want to cancel the order';

  @override
  String get requestCancelLine => 'I want to remove an item';

  @override
  String get requestReport => 'Report a problem';

  @override
  String get requestTitle => 'Request';

  @override
  String get requestKindCancelOrder => 'Cancel order';

  @override
  String get requestKindCancelLine => 'Remove an item';

  @override
  String get requestKindReport => 'Problem with order';

  @override
  String get reasonChangedMind => 'I changed my mind';

  @override
  String get reasonMistake => 'Bought by mistake';

  @override
  String get reasonTooSlow => 'Took too long';

  @override
  String get reasonDamaged => 'Broken or damaged';

  @override
  String get reasonMissing => 'Item missing';

  @override
  String get reasonIncorrect => 'Not the item I bought';

  @override
  String get reasonNotAsDescribed => 'Not as shown in the live';

  @override
  String get reasonOther => 'Something else';

  @override
  String get requestReason => 'Why?';

  @override
  String get requestDetails => 'Explain what happened';

  @override
  String get requestWhichProduct => 'Which item?';

  @override
  String get requestAllProducts => 'Whole order';

  @override
  String get requestWantsReturn => 'I want to return the parcel';

  @override
  String get requestAddPhoto => 'Add photo';

  @override
  String requestPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
      zero: 'No photos',
    );
    return '$_temp0';
  }

  @override
  String get requestSend => 'Send';

  @override
  String get requestSent => 'Request sent to the shop';

  @override
  String get requestStatusPending => 'Awaiting shop\'s reply';

  @override
  String get requestStatusAccepted => 'Accepted by the shop';

  @override
  String get requestStatusRefused => 'Refused by the shop';

  @override
  String get requestStatusDisputed => 'Under review by FripiLive';

  @override
  String get requestStatusResolved => 'Closed';

  @override
  String get requestStatusWithdrawn => 'Withdrawn';

  @override
  String requestSellerNote(String note) {
    return 'Shop\'s reply: $note';
  }

  @override
  String requestRefund(String amount) {
    return 'Refunded: $amount';
  }

  @override
  String requestReportUntil(String date) {
    return 'You can report a problem until $date';
  }

  @override
  String get requestWithdraw => 'Withdraw request';

  @override
  String get requestEscalate => 'Ask FripiLive to review';

  @override
  String get requestEscalated => 'Request sent to FripiLive';

  @override
  String get requestAccept => 'Accept';

  @override
  String get requestRefuse => 'Refuse';

  @override
  String get requestRefuseHint => 'Why refuse? (min. 3 characters)';

  @override
  String get requestAcceptNote => 'Message to the customer (optional)';

  @override
  String get requestAnswered => 'Reply sent';

  @override
  String get requestResolve => 'Record refund';

  @override
  String get requestRefundAmount => 'Amount refunded (DT, 0 if none)';

  @override
  String get requestResolved => 'Saved';

  @override
  String get requestMessages => 'Messages';

  @override
  String get requestMessageHint => 'Write a message…';

  @override
  String get requestNoMessages => 'No messages';

  @override
  String get requestBadge => 'Request';

  @override
  String get stageRequests => 'Requests';

  @override
  String get shopReturnWindow => 'Return window (days)';

  @override
  String get shopReturnWindowHelp =>
      'Days after delivery the customer can report a problem. 0 = no returns.';

  @override
  String get financeOpen => 'My finances';

  @override
  String get financeTitle => 'Finances';

  @override
  String get financeRangeToday => 'Today';

  @override
  String get financeRangeWeek => 'Last 7 days';

  @override
  String get financeRangeMonth => 'This month';

  @override
  String get financeRangeYear => 'This year';

  @override
  String get financeRangeAll => 'All time';

  @override
  String get financeAllLives => 'All lives';

  @override
  String get financeLiveHint =>
      'When you pick one live, expenses aren\'t counted.';

  @override
  String financeOrderCount(int count) {
    return 'Orders: $count';
  }

  @override
  String get financeTotalValue => 'Total order value';

  @override
  String get financeConfirmed => 'Confirmed orders';

  @override
  String get financeActive => 'In progress (estimate)';

  @override
  String get financeDelivered => 'Cash collected';

  @override
  String get financeCourier => 'Of which collected by courier';

  @override
  String get financeDeliveryCost => 'Delivery costs';

  @override
  String get financeOtherCost => 'Other costs';

  @override
  String get financeDiscounts => 'Discounts';

  @override
  String get financeRefunds => 'Refunds to buyers';

  @override
  String get financeCancelled => 'Cancelled orders';

  @override
  String get financeRefused => 'Refused on delivery';

  @override
  String get financeReturned => 'Returning or returned';

  @override
  String get financeNet => 'Net profit';

  @override
  String get financeStatsTitle => 'Statistics';

  @override
  String get financeStepDay => 'By day';

  @override
  String get financeStepWeek => 'By week';

  @override
  String get financeStepMonth => 'By month';

  @override
  String get financeStepYear => 'By year';

  @override
  String financeBucket(int count, String amount) {
    return 'Orders: $count · $amount';
  }

  @override
  String get financeExpensesTitle => 'Expenses';

  @override
  String get financeExpensesEmpty => 'You haven\'t added any expenses yet.';

  @override
  String get financeAddExpense => 'Add expense';

  @override
  String get expenseDelivery => 'Delivery';

  @override
  String get expensePackaging => 'Packaging';

  @override
  String get expenseOther => 'Other';

  @override
  String get expenseCategory => 'Category';

  @override
  String get expenseAmount => 'Amount (DT)';

  @override
  String get expenseNote => 'Note (optional)';

  @override
  String expenseDate(String date) {
    return 'Date: $date';
  }

  @override
  String get expenseSave => 'Save';

  @override
  String get expenseDelete => 'Delete expense';

  @override
  String get expenseAdded => 'Expense saved';

  @override
  String get expenseInvalid => 'Enter a valid amount';

  @override
  String get ruleAlreadySeller => 'You\'re already a seller';

  @override
  String get ruleApplicationOpen => 'Your application is still under review';

  @override
  String get sellerApplyTile => 'Become a seller on FripiLive';

  @override
  String get sellerApplyTileHint =>
      'Send your application and we\'ll get back to you';

  @override
  String get sellerApplyTitle => 'Seller application';

  @override
  String get sellerApplyIntro =>
      'We review your application ourselves. Once approved, your shop opens and you can go live.';

  @override
  String get sellerApplyShopName => 'Shop name';

  @override
  String get sellerApplyPhone => 'Phone number';

  @override
  String get sellerApplyGovernorate => 'Governorate';

  @override
  String get sellerApplyKindIndividual => 'Individual';

  @override
  String get sellerApplyKindCompany => 'Company';

  @override
  String get sellerApplyBusinessName => 'Company name';

  @override
  String get sellerApplyRegistration => 'Registration number (RNE)';

  @override
  String get sellerApplyIdFront => 'Photo of ID card (front)';

  @override
  String get sellerApplyIdBack => 'Photo of ID card (back)';

  @override
  String get sellerApplySelfie => 'Selfie with ID card (optional)';

  @override
  String get sellerApplyPrivacy =>
      'Your ID photos are only visible to you and the FripiLive team.';

  @override
  String get sellerApplySend => 'Send application';

  @override
  String get sellerApplySent => 'Application received';

  @override
  String get sellerStatusPending => 'Your application is under review';

  @override
  String get sellerStatusApproved =>
      'Congrats! Your application is approved, you\'re now a seller';

  @override
  String get sellerStatusRefused => 'Your application was not approved';

  @override
  String sellerStatusReason(String reason) {
    return 'Reason: $reason';
  }

  @override
  String get sellerApplyAgain => 'Apply again';

  @override
  String get sellerVerified => 'Verified seller';

  @override
  String get sellerStartSelling => 'Start selling';

  @override
  String get summaryTitle => 'Live summary';

  @override
  String get summaryDuration => 'Duration';

  @override
  String get summaryPeakViewers => 'Peak viewers';

  @override
  String get summaryOrderValue => 'Sales value';

  @override
  String get summaryDeliveryFees => 'Delivery fees (estimate)';

  @override
  String get summaryRequests => 'Buy Now requests';

  @override
  String get summaryConversion => 'Viewers who bought';

  @override
  String get summaryComments => 'Comments';

  @override
  String get summaryReactions => 'Reactions';

  @override
  String summarySold(int count) {
    return 'Sold ($count)';
  }

  @override
  String summaryUnsold(int count) {
    return 'Unsold ($count)';
  }

  @override
  String get summaryAuctions => 'Auction results';

  @override
  String summaryAuctionWon(String amount, int bidders) {
    return '$amount · $bidders bidders';
  }

  @override
  String get summaryAuctionNoWinner => 'No buyer';

  @override
  String summaryBuyers(int count) {
    return 'Buyers ($count)';
  }

  @override
  String summaryBuyerLine(int count, String amount) {
    return '$count items · $amount';
  }

  @override
  String get summaryPrepareOrders => 'Prepare orders';

  @override
  String get summaryNothing => 'Nothing was sold in this live.';

  @override
  String get analyticsOpen => 'My stats';

  @override
  String get analyticsTitle => 'Stats';

  @override
  String get analyticsSales => 'Sales';

  @override
  String analyticsPrevious(String amount) {
    return 'Previous: $amount';
  }

  @override
  String get analyticsOrders => 'Orders';

  @override
  String get analyticsCompleted => 'Delivered orders';

  @override
  String get analyticsProducts => 'Items sold';

  @override
  String get analyticsAverageOrder => 'Average order';

  @override
  String get analyticsAverageAuction => 'Average auction price';

  @override
  String get analyticsConfirmation => 'Confirmation rate';

  @override
  String get analyticsDelivery => 'Successful delivery rate';

  @override
  String get analyticsCancellation => 'Cancellation rate';

  @override
  String get analyticsRefusal => 'Refused at the door rate';

  @override
  String get analyticsReturn => 'Return rate';

  @override
  String get analyticsRepeat => 'Repeat buyers';

  @override
  String get analyticsTopLives => 'Top lives';

  @override
  String get analyticsTopCategories => 'Top categories';

  @override
  String get analyticsEmpty => 'No orders in this period yet.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsTile => 'Notifications';

  @override
  String notificationsUnread(String count) {
    return '$count new';
  }

  @override
  String get notificationsEmpty => 'No notifications yet';

  @override
  String get notificationPrefsTitle => 'What you want to receive';

  @override
  String get notificationGroupLives => 'Lives from sellers you follow';

  @override
  String get notificationGroupAuctions => 'Auctions (outbid, won)';

  @override
  String get notificationGroupOrders => 'Purchases and orders';

  @override
  String get notificationGroupSelling =>
      'Selling (low stock, seller application)';

  @override
  String get notificationPushNote =>
      'Phone notifications will come once the server is ready. For now, you\'ll find them here.';

  @override
  String notifFollowedLive(String title) {
    return 'A live just started: $title';
  }

  @override
  String notifLiveScheduled(String title, String when) {
    return 'New live scheduled: $title ($when)';
  }

  @override
  String notifLiveReminder(String title) {
    return 'Live starts in one hour: $title';
  }

  @override
  String notifPurchaseConfirmed(String amount) {
    return 'Congrats! The item is yours for $amount';
  }

  @override
  String notifOutbid(String amount) {
    return 'You\'ve been outbid: $amount';
  }

  @override
  String notifAuctionWon(String amount) {
    return 'You won the auction at $amount';
  }

  @override
  String notifOrderUpdate(String number) {
    return 'Order $number updated';
  }

  @override
  String get notifRequestUpdate => 'There\'s an update on your request';

  @override
  String notifLowStock(String title, String stock) {
    return 'Low stock: $title ($stock left)';
  }

  @override
  String get notifApplicationApproved =>
      'Seller application approved, you can start selling';

  @override
  String get notifApplicationRefused =>
      'Seller application declined, see the reason';

  @override
  String get ruleLimitReached =>
      'Limit reached. Remove something before adding more.';

  @override
  String get follow => 'Follow';

  @override
  String get unfollow => 'Following';

  @override
  String followerCount(String count) {
    return '$count followers';
  }

  @override
  String get shareShop => 'Share shop';

  @override
  String get shareLive => 'Share live';

  @override
  String shareShopText(String name, String link) {
    return 'Check out the $name shop on FripiLive: $link';
  }

  @override
  String shareLiveText(String title, String link) {
    return 'Live $title on FripiLive: $link';
  }

  @override
  String get bookmark => 'Save';

  @override
  String get unbookmark => 'Saved';

  @override
  String get followingLiveNow => 'Live now';

  @override
  String get followingUpcoming => 'Upcoming';

  @override
  String get followingBookmarkedItems => 'Saved items';

  @override
  String get followingBookmarkedLives => 'Saved lives';

  @override
  String get followingSavedSearches => 'Saved searches';

  @override
  String get followingNothingYet =>
      'Follow sellers, save items and lives, and they\'ll show up here.';

  @override
  String get saveSearch => 'Save search';

  @override
  String get saveSearchName => 'Search name';

  @override
  String get saveSearchDone => 'Saved';

  @override
  String get deleteSavedSearch => 'Delete';

  @override
  String get ruleAlreadyReviewed => 'You\'ve already reviewed this order';

  @override
  String get ruleInvalidReview =>
      'Check: 1 to 5 stars, up to 1000 characters and 3 photos';

  @override
  String notifReviewReceived(String stars, String number) {
    return 'New $stars★ review on order $number';
  }

  @override
  String get reviewsTitle => 'Reviews';

  @override
  String get reviewNone => 'No reviews yet';

  @override
  String reviewAverage(String average, String count) {
    return '$average ($count reviews)';
  }

  @override
  String reviewVerifiedBuyer(String name) {
    return '$name · verified purchase';
  }

  @override
  String reviewSellerReply(String reply) {
    return 'Seller\'s reply: $reply';
  }

  @override
  String get reviewReply => 'Reply';

  @override
  String get reviewReplyDone => 'Reply sent';

  @override
  String get reviewReport => 'Report';

  @override
  String get reviewReportDone => 'Sent to the team for review';

  @override
  String get reviewWrite => 'Rate this order';

  @override
  String get reviewMine => 'Your review';

  @override
  String get reviewStars => 'Stars (required)';

  @override
  String get reviewQuality => 'Item quality';

  @override
  String get reviewCommunication => 'Seller communication';

  @override
  String get reviewPackaging => 'Packaging';

  @override
  String get reviewAccuracy => 'As described';

  @override
  String get reviewBody => 'Write your review (optional)';

  @override
  String get reviewSend => 'Send';

  @override
  String get reviewDone => 'Thanks for your review';

  @override
  String get homeCategories => 'Categories';

  @override
  String get homePopularSellers => 'Popular sellers';

  @override
  String get homeTrendingSellers => 'Trending this week';

  @override
  String get homeNewSellers => 'New sellers';

  @override
  String get filterTitle => 'Filters';

  @override
  String get filterGovernorate => 'Seller\'s governorate';

  @override
  String get filterAnyGovernorate => 'All governorates';

  @override
  String get filterRating => 'Seller rating';

  @override
  String get filterAny => 'Any';

  @override
  String filterRatingAtLeast(String stars) {
    return '$stars+ ★';
  }

  @override
  String get filterFormat => 'Selling format';

  @override
  String get filterMinPrice => 'Min price (DT)';

  @override
  String get filterMaxPrice => 'Max price (DT)';

  @override
  String get filterClear => 'Clear all';

  @override
  String get filterApply => 'Show';

  @override
  String get discoveryProducts => 'Products';

  @override
  String get filterRemove => 'Remove filter';

  @override
  String get reasonFollowed => 'Seller you follow';

  @override
  String get reasonInterest => 'Like items you love';

  @override
  String get reasonSimilar => 'Like sellers you follow';

  @override
  String get reasonNewSeller => 'New seller';

  @override
  String get performanceTitle => 'Your ranking in the app';

  @override
  String performanceScore(String score) {
    return '$score / 100';
  }

  @override
  String get performanceHint =>
      'Based on ratings, delivery, cancellations, complaints and followers over the last 90 days.';

  @override
  String get performanceRating => 'Rating';

  @override
  String get performanceRatingFew => 'Not yet (3 reviews needed)';

  @override
  String get performanceDelivery => 'Successful deliveries';

  @override
  String get performanceCancels => 'Your cancellations';

  @override
  String get performanceComplaints => 'Upheld complaints';

  @override
  String get performanceFollowers => 'Followers';

  @override
  String get ruleBlocked => 'Can\'t send: one of you has blocked the other';

  @override
  String get ruleInvalidMessage => 'Message must be 1 to 1000 characters';

  @override
  String get messagesTitle => 'Messages';

  @override
  String get messagesEmpty => 'No conversations yet';

  @override
  String messagesUnread(String count) {
    return '$count new';
  }

  @override
  String get messageHint => 'Write a message...';

  @override
  String get messageSend => 'Send';

  @override
  String get messageSeller => 'Send message';

  @override
  String get messageBuyer => 'Message buyer';

  @override
  String get messageAttachItem => 'Add item';

  @override
  String get messagePickItem => 'Choose item';

  @override
  String messageAboutOrder(String number) {
    return 'About order #$number';
  }

  @override
  String get messageBlock => 'Block';

  @override
  String get messageUnblock => 'Unblock';

  @override
  String get messageBlockedBanner =>
      'You blocked this person. They can\'t message you.';

  @override
  String get messageReport => 'Report';

  @override
  String get messageReportDone => 'Report received, thanks';

  @override
  String get messageNoReply =>
      'The seller can reply only if you write first or you have an order together';

  @override
  String get notificationGroupMessages => 'Messages';

  @override
  String notifMessage(String name, String preview) {
    return '$name: $preview';
  }

  @override
  String get ruleInvalidFlashSale =>
      'Discount, quantity and duration must be valid';

  @override
  String get ruleFlashSaleRunning =>
      'A flash sale is already running in this live';

  @override
  String get flashSaleStart => 'Start flash sale';

  @override
  String get flashKindPercent => 'Percentage';

  @override
  String get flashKindAmount => 'Amount (DT)';

  @override
  String get flashValuePercent => 'Discount (%)';

  @override
  String get flashValueAmount => 'Discount (DT)';

  @override
  String get flashQuantity => 'Quantity at this price';

  @override
  String get flashDuration => 'Duration';

  @override
  String flashMinutes(int count) {
    return '$count min';
  }

  @override
  String flashPreview(String price) {
    return 'New price: $price';
  }

  @override
  String get flashSaleGo => 'Start';

  @override
  String get flashSaleEnd => 'Stop';

  @override
  String flashSaleTitle(String title) {
    return 'Flash: $title';
  }

  @override
  String flashLeft(int count) {
    return '$count left at this price';
  }

  @override
  String flashOff(int percent) {
    return '-$percent%';
  }

  @override
  String get ruleInvalidCoupon => 'Code, discount or duration is invalid';

  @override
  String get ruleCouponCodeTaken => 'You already have this code';

  @override
  String get ruleCouponNotValid => 'This code is invalid or expired';

  @override
  String get ruleCouponMinimum => 'Order is below this code\'s minimum';

  @override
  String get ruleCouponUsedUp => 'This code can no longer be used';

  @override
  String get ruleCouponFollowersOnly =>
      'This code is for the shop\'s followers only';

  @override
  String get couponsTitle => 'Promo codes';

  @override
  String get couponsEmpty =>
      'You have no promo codes. Create one for your customers.';

  @override
  String get couponNew => 'New code';

  @override
  String get couponCodeLabel => 'Code (3 to 20 letters or digits)';

  @override
  String get couponMinLabel => 'Minimum order (DT, optional)';

  @override
  String get couponMaxUsesLabel => 'Total number of uses (optional)';

  @override
  String get couponDaysLabel => 'Valid for';

  @override
  String couponDays(int count) {
    return '$count days';
  }

  @override
  String get couponOnce => 'Once per customer';

  @override
  String get couponFollowers => 'Only for my followers';

  @override
  String get couponCreate => 'Create code';

  @override
  String couponUses(int count) {
    return 'Uses: $count';
  }

  @override
  String couponUsesOf(int count, int max) {
    return 'Uses: $count/$max';
  }

  @override
  String couponExpires(String date) {
    return 'Expires $date';
  }

  @override
  String get couponOff => 'Expired or off';

  @override
  String couponMinShort(String amount) {
    return 'Min $amount';
  }

  @override
  String get couponFollowersShort => 'Followers only';

  @override
  String get checkoutCouponLabel => 'Promo code';

  @override
  String get checkoutCouponApply => 'Apply';

  @override
  String get checkoutCouponRemove => 'Remove code';

  @override
  String orderDiscount(String code) {
    return 'Discount ($code)';
  }

  @override
  String get ruleInvalidOffer =>
      'Price must be at least half the item price and below it';

  @override
  String get ruleOfferClosed =>
      'This offer has expired or already been answered';

  @override
  String get ruleOfferAlreadyOpen => 'You already have an offer on this item';

  @override
  String get offerMake => 'Make an offer';

  @override
  String offerRegular(String price) {
    return 'Price: $price';
  }

  @override
  String offerRange(String min, String price) {
    return 'From $min to under $price';
  }

  @override
  String offerTheirs(String amount) {
    return 'Their offer: $amount';
  }

  @override
  String get offerAmountLabel => 'Price (DT)';

  @override
  String get offerSend => 'Send';

  @override
  String get offerSent => 'Offer sent to the seller';

  @override
  String offerPending(String amount) {
    return 'Offer $amount · waiting for the seller';
  }

  @override
  String offerCountered(String amount) {
    return 'The seller offers you $amount';
  }

  @override
  String get offerWithdraw => 'Withdraw';

  @override
  String get offerAccept => 'Accept';

  @override
  String get offerReject => 'Decline';

  @override
  String get offerCounter => 'Counter-offer';

  @override
  String get offerCounterTitle => 'Counter-offer';

  @override
  String offerAccepted(String amount) {
    return 'Deal! Item reserved at $amount';
  }

  @override
  String get sellerOffersTab => 'Offers';

  @override
  String get sellerOffersEmpty => 'No offers yet';

  @override
  String sellerOfferLine(String name, String amount, String price) {
    return '$name offers $amount (price $price)';
  }

  @override
  String sellerOfferCountered(String name, String amount) {
    return '$name: you offered $amount, awaiting reply';
  }

  @override
  String notifOfferReceived(String amount, String title) {
    return 'New offer of $amount on $title';
  }

  @override
  String notifOfferCountered(String amount, String title) {
    return 'The seller offers $amount for $title';
  }

  @override
  String notifOfferAccepted(String title, String amount) {
    return 'Offer accepted: $title at $amount';
  }

  @override
  String notifOfferRejected(String title) {
    return 'Offer declined: $title';
  }

  @override
  String get ruleCouponReturningOnly =>
      'This code is only for customers with a completed order from this shop';

  @override
  String get ruleInvalidLoyalty => 'Check the number, discount and duration';

  @override
  String get couponReturning => 'Returning customers only';

  @override
  String get couponReturningShort => 'Returning customers';

  @override
  String get loyaltyTitle => 'Points & badges';

  @override
  String loyaltyPoints(int count) {
    return '$count points';
  }

  @override
  String loyaltyNext(int missing, String badge) {
    return '$missing more points to the $badge badge';
  }

  @override
  String get loyaltyNotMoney =>
      'Points are just rewards: they can\'t be exchanged for money or transferred.';

  @override
  String get loyaltyRewards => 'Gift codes';

  @override
  String get loyaltyRewardUsed => 'Used';

  @override
  String get loyaltyHistory => 'Points history';

  @override
  String get loyaltyEmpty =>
      'You have no points yet. Each dinar paid on a completed order = 1 point.';

  @override
  String loyaltyEarned(String shop) {
    return 'Order from $shop';
  }

  @override
  String get loyaltyReversed => 'Order returned';

  @override
  String get badgeFirstOrder => 'First order';

  @override
  String get badgeBronze => 'Bronze';

  @override
  String get badgeSilver => 'Silver';

  @override
  String get badgeGold => 'Gold';

  @override
  String get sellerLoyaltyTitle => 'Loyalty';

  @override
  String loyaltyReturningBuyers(int returning, int total) {
    return '$returning of $total customers came back';
  }

  @override
  String loyaltyReturningOrders(int returning, int total) {
    return '$returning of $total orders came from returning customers';
  }

  @override
  String get loyaltyProgramTitle => 'Loyalty program';

  @override
  String get loyaltyProgramHelp =>
      'Each time a customer reaches a set number of orders with you, they get a personal gift code.';

  @override
  String get loyaltyActive => 'Program active';

  @override
  String get loyaltyOrdersLabel => 'Reward every X orders';

  @override
  String get loyaltySaved => 'Saved';

  @override
  String notifLoyaltyReward(String shop, String code) {
    return 'Gift from $shop: code $code';
  }

  @override
  String get ruleMuted =>
      'The seller muted you for a while, you can\'t write now';

  @override
  String get ruleBlockedWord => 'Your comment contains a banned word';

  @override
  String get ruleInvalidBlockedWord => 'One word, 2 to 30 characters';

  @override
  String get ruleInvalidMute => 'Choose 5, 15 or 60 minutes';

  @override
  String get ruleVerifiedBuyersOnly =>
      'This live is only for customers who already received an order';

  @override
  String get ruleInvalidPoll =>
      'A question and 2 to 4 answers (40 characters max each)';

  @override
  String get rulePollOpen => 'A poll is already open, close it first';

  @override
  String get rulePollClosed => 'Poll closed';

  @override
  String get audienceTab => 'Audience';

  @override
  String viewersTitle(int count) {
    return 'Viewers ($count)';
  }

  @override
  String get viewersEmpty => 'No one has joined yet';

  @override
  String get viewerVerified => 'Verified';

  @override
  String viewerMutedUntil(String time) {
    return 'Muted until $time';
  }

  @override
  String muteFor(int minutes) {
    return 'Mute for $minutes min';
  }

  @override
  String get unmuteViewer => 'Unmute';

  @override
  String get blockViewer => 'Block';

  @override
  String get viewerBlockedDone => 'Blocked: they can\'t write or buy';

  @override
  String get verifiedOnlyTitle => 'Buying for verified customers only';

  @override
  String get verifiedOnlySubtitle => 'Those who already received an order';

  @override
  String get blockedWordsButton => 'Banned words';

  @override
  String get blockedWordsTitle => 'Banned words in chat';

  @override
  String get blockedWordHint => 'Word';

  @override
  String get blockedWordAdd => 'Add';

  @override
  String get blockedWordsEmpty => 'No words yet';

  @override
  String get newPollButton => 'New poll';

  @override
  String get pollQuestionLabel => 'Question';

  @override
  String pollOptionLabel(int n) {
    return 'Answer $n';
  }

  @override
  String get pollAddOption => 'Add answer';

  @override
  String get pollStart => 'Send';

  @override
  String get pollClose => 'Close';

  @override
  String pollVotes(int count) {
    return 'Votes: $count';
  }

  @override
  String get pollClosedLabel => 'Closed';

  @override
  String get chatFilterAll => 'All';

  @override
  String get chatFilterQuestions => 'Questions';

  @override
  String get chatFilterBuyers => 'Buyers';

  @override
  String get hideMessage => 'Hide';

  @override
  String get showMessage => 'Show';

  @override
  String get hiddenLabel => 'hidden';

  @override
  String mutedNotice(String time) {
    return 'The seller muted you until $time';
  }

  @override
  String get verifiedOnlyNotice =>
      'Buying is only for customers who already received an order';

  @override
  String get statsTitle => 'Live stats';

  @override
  String get openLiveStats => 'Stats';

  @override
  String get statsViewers => 'Watching now';

  @override
  String get statsDuration => 'Duration';

  @override
  String get statsProducts => 'Items sold';

  @override
  String get statsActiveOrders => 'Orders in progress';

  @override
  String get statsGross => 'Order value (estimate)';

  @override
  String get statsAuction => 'From auctions (estimate)';

  @override
  String get statsFixed => 'From Buy now (estimate)';

  @override
  String get statsNewFollowers => 'New followers';

  @override
  String get statsShares => 'Shares';

  @override
  String get statsTopBuyers => 'Top buyers';

  @override
  String get statsBidders => 'Bidding now';

  @override
  String get statsStock => 'Stock left';

  @override
  String get analyticsTopProducts => 'Top items';

  @override
  String get analyticsConversion => 'Viewers who bought';

  @override
  String get analyticsNewFollowers => 'New followers';

  @override
  String liveConversionShort(String percent) {
    return '$percent bought';
  }

  @override
  String get ruleReservationLimit =>
      'You have too many unconfirmed items. Confirm your orders first';

  @override
  String get ruleAccountRestricted => 'Your account can\'t buy right now';

  @override
  String get ruleTooManyRequests =>
      'Too many tries at once, wait a bit and try again';

  @override
  String get ruleInvalidAppeal => 'Write 10 to 500 characters';

  @override
  String get ruleAppealOpen => 'You already have a request awaiting a reply';

  @override
  String get trustTile => 'My account & purchases';

  @override
  String trustReservations(int open, int limit) {
    return '$open/$limit items awaiting confirmation';
  }

  @override
  String get trustGood => 'Your account is in good standing';

  @override
  String get trustRestricted =>
      'Your account is limited: you can only hold a few items before confirming';

  @override
  String get trustBlocked =>
      'Your account is blocked from buying, bidding and offers';

  @override
  String trustUntil(String date) {
    return 'Until $date';
  }

  @override
  String get trustWhy =>
      'Limits apply when a parcel is refused or an order isn\'t confirmed. Confirm your orders and accept your parcels to get your limit back.';

  @override
  String get trustAppeal => 'See a mistake? Send a request';

  @override
  String get trustAppealHint => 'Tell us why you want us to review the limit';

  @override
  String get trustAppealSend => 'Send';

  @override
  String get trustAppealOpen =>
      'Request received, we\'ll review it as soon as possible';

  @override
  String get trustAppealAnswered => 'We\'ve answered your request';

  @override
  String get ruleInvalidAutoBid => 'The max must be between 0 and 100,000 DT';

  @override
  String get autoBidOpen => 'Auto bid';

  @override
  String get autoBidTitle => 'Automatic bidding';

  @override
  String get autoBidHelp =>
      'We bid for you, one step at a time, up to your max. No one sees your max.';

  @override
  String get autoBidMax => 'Max price (DT)';

  @override
  String get autoBidSave => 'Save';

  @override
  String autoBidMine(String amount) {
    return 'Auto up to $amount';
  }

  @override
  String get autoBidCancel => 'Cancel auto bid';

  @override
  String get autoBidSaved => 'Auto bid saved';

  @override
  String get autoBidTag => 'auto';

  @override
  String get rulePreBiddingOff =>
      'The seller hasn\'t opened bidding before the live for this item';

  @override
  String get preBidOpen => 'Pre-bid';

  @override
  String get preBidTitle => 'Bid before the live';

  @override
  String get preBidHelp =>
      'Set the most you\'re willing to pay. When the auction starts, we bid for you one step at a time up to your max. No one sees your max.';

  @override
  String preBidMine(String amount) {
    return 'Pre-bid: up to $amount';
  }

  @override
  String get preBidSaved => 'Your bid is saved';

  @override
  String get preBidCancel => 'Cancel bid';

  @override
  String get preBidToggle => 'Bidding before the live';

  @override
  String preBidCount(int count) {
    return '$count bidders';
  }

  @override
  String get openCamera => 'Camera on this phone';

  @override
  String get openCameraHelp => 'This phone streams the live';

  @override
  String get openControls => 'Remote control';

  @override
  String get openControlsHelp =>
      'Second phone: pins, bids and orders, no camera';

  @override
  String get controlsBanner => 'Remote control · camera on another phone';

  @override
  String get liveOrdersTab => 'Orders';

  @override
  String get liveOrdersEmpty => 'No orders in this live yet';

  @override
  String checkoutJoinsPackage(String number) {
    return 'Ships with $number in one parcel: free delivery';
  }

  @override
  String orderDeliveryInPackage(String number) {
    return 'Delivery (with $number)';
  }

  @override
  String packageWith(String number) {
    return 'Parcel with $number';
  }

  @override
  String get techCheck => 'Pre-live check';

  @override
  String get checkTitle => 'Pre-live check';

  @override
  String get checkFrontCamera => 'Front camera';

  @override
  String get checkBackCamera => 'Back camera';

  @override
  String get checkCamera => 'Camera';

  @override
  String get checkMic => 'Microphone';

  @override
  String get checkNetwork => 'Connection';

  @override
  String get checkProducts => 'Products';

  @override
  String get checkProductsHelp =>
      'Add products to the live or complete their details';

  @override
  String checkQuality(String preset) {
    return 'Quality: $preset';
  }

  @override
  String get checkWeakNetwork =>
      'Weak connection: the live may stop. Move closer to Wi-Fi or change places.';

  @override
  String get checkNoNetwork => 'No connection: you can\'t start the live.';

  @override
  String get checkAgain => 'Test again';

  @override
  String get checkChecking => 'Testing';

  @override
  String get checkOk => 'OK';

  @override
  String get checkWarning => 'Warning';

  @override
  String get checkFailed => 'Not working';

  @override
  String get checkNoPreview => 'No camera preview';

  @override
  String get rehearsalButton => 'Rehearsal';

  @override
  String get rehearsalTitle => 'Private rehearsal';

  @override
  String get rehearsalBanner =>
      'Private rehearsal: no one can see you and sales are only tests. No orders are created.';

  @override
  String get rehearsalBuy => 'Test buyer buys';

  @override
  String get rehearsalPin => 'Pin';

  @override
  String get rehearsalStartAuction => 'Test auction';

  @override
  String get rehearsalBid => 'Test buyer bids';

  @override
  String get rehearsalClose => 'Close';

  @override
  String get rehearsalNoBid => 'No bids yet';

  @override
  String rehearsalLeader(String buyer) {
    return 'Leading: $buyer';
  }

  @override
  String rehearsalSoldTo(String buyer) {
    return 'Sold to $buyer';
  }

  @override
  String get rehearsalUnsold => 'Not sold';

  @override
  String rehearsalBuyer(int n) {
    return 'Test buyer $n';
  }

  @override
  String rehearsalSales(int count) {
    return '$count test sales';
  }

  @override
  String get rehearsalEnd => 'End rehearsal';

  @override
  String get liveRepeatWeekly => 'Every week';

  @override
  String get liveRepeatWeeklyHelp =>
      'When the live ends, the next one is scheduled automatically a week later, with the remaining products.';

  @override
  String get liveWeekly => 'Weekly';

  @override
  String get liveCancelStopsSeries =>
      'Cancelling stops the weekly lives. To skip a week, change the time instead.';

  @override
  String interestedCount(int count) {
    return '$count interested (in favourites)';
  }

  @override
  String get webSellersOnly =>
      'This site is for sellers only. To buy, open the FripiLive app on your phone.';

  @override
  String get webGoLiveFromPhone =>
      'Start the live from your phone. You can manage it here once it starts.';

  @override
  String get shopDeliveryDays => 'Delivery time';

  @override
  String get shopDeliveryDaysHelp =>
      'How many days an order usually takes to reach the customer. Shown in your shop and in lives.';

  @override
  String get shopDeliveryDaysUnset => 'Not set';

  @override
  String deliveryDaysShort(int count) {
    return '${count}d';
  }

  @override
  String shopDeliveryTime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return 'Usually arrives in $_temp0';
  }

  @override
  String get buyChatHint => 'Ask the shop about this item…';

  @override
  String liveWinnerBought(String code) {
    return 'bought $code!';
  }

  @override
  String get liveWinnerAuction => 'won the auction!';

  @override
  String liveLeading(String name) {
    return '$name is leading!';
  }

  @override
  String get liveSoundOn => 'Sound on';

  @override
  String get liveSoundOff => 'Mute';

  @override
  String get liveSettings => 'Settings';

  @override
  String get liveShareLabel => 'Share';

  @override
  String get liveWalletLabel => 'My order';

  @override
  String get liveShopLabel => 'Shop';

  @override
  String get liveWalletTitle => 'My order in this live';

  @override
  String get liveWalletEmpty =>
      'You haven\'t bought anything in this live yet. Each item you buy is added to the order.';

  @override
  String get liveWalletCash => 'Pay cash on delivery, no payment in the app.';

  @override
  String get liveMyOrders => 'All my orders';

  @override
  String get liveHideChat => 'Hide comments';

  @override
  String get liveShowChat => 'Show comments';

  @override
  String get liveLeave => 'Leave the live';

  @override
  String get liveMaxBid => 'Max';

  @override
  String liveBuyAction(String price) {
    return 'Buy now · $price';
  }

  @override
  String liveStockLeft(int count) {
    return '$count left';
  }

  @override
  String get liveDeliveryExtra => '+ delivery';

  @override
  String get liveLike => 'Like';

  @override
  String get liveMyBidTitle => 'Your bid';

  @override
  String get liveWatchToWin => 'Watch to win';

  @override
  String get liveGiveaway => 'Giveaway';

  @override
  String liveGiveawayEntries(int count) {
    return '$count entries';
  }

  @override
  String liveViewers(int count) {
    return '$count watching';
  }

  @override
  String get ruleAccountFrozen =>
      'Your account is frozen pending review: shop, lives, orders and messages are on hold';

  @override
  String get accountSecurityTile => 'Account security';

  @override
  String get accountSecurityFrozenShort => 'Frozen pending review';

  @override
  String get accountSecurityTitle => 'Account security';

  @override
  String get accountSecurityGoogle =>
      'Your account is linked to Google, so you have no FripiLive password. If you forget it, it gets stolen or you change phones: recover your Google account and sign in again, everything will be as it was.';

  @override
  String get signOutOthers => 'Sign out of other phones';

  @override
  String get signOutOthersHelp =>
      'Signs FripiLive out on every other phone or browser; this one stays signed in.';

  @override
  String get signOutOthersConfirm => 'Sign you out of every other phone?';

  @override
  String get signOutOthersYes => 'Yes, sign out';

  @override
  String get signOutOthersDone => 'Signed out of your other phones.';

  @override
  String get reportHacked => 'My account was hacked';

  @override
  String get reportHackedHelp =>
      'We freeze the shop, lives and orders while we check your account ourselves.';

  @override
  String get reportHackedTitle => 'Was your account hacked?';

  @override
  String get reportHackedBody =>
      'When you send this:\n• your running lives are stopped\n• your shop, open orders and messages are frozen\n• we sign you out of every other phone\nThen we check your account ourselves and give it back to you.';

  @override
  String get reportHackedGoogleFirst =>
      'First, secure your Google account (change the password).';

  @override
  String get reportHackedNote => 'What happened? (optional)';

  @override
  String get reportHackedSend => 'Freeze my account';

  @override
  String get reportHackedDone =>
      'Your account is frozen. We\'ll check it and give it back to you.';

  @override
  String accountFrozenBanner(String date) {
    return 'Your account has been frozen since $date. Your shop, lives, open orders and messages are on hold until we review it.';
  }

  @override
  String get accountReleasedNote =>
      'We checked your account and it works again.';

  @override
  String notifBuyRequest(
    String name,
    String code,
    String title,
    String amount,
  ) {
    return '$name wants to buy $code $title for $amount';
  }

  @override
  String notifBuyRequestBackup(
    String name,
    String code,
    String title,
    String amount,
    String position,
  ) {
    return '$name wants to buy $code $title for $amount (in line, #$position)';
  }

  @override
  String notifBuyerPhone(String phone) {
    return 'Phone: $phone';
  }

  @override
  String get notifBuyerNoPhone => 'No number given';

  @override
  String get openChat => 'Open chat';

  @override
  String get chatWithBuyer => 'Chat with the buyer';

  @override
  String get talkToSeller => 'Chat with the seller';

  @override
  String get orderSentTitle => 'Your order was sent';

  @override
  String get orderSentBody =>
      'We sent the seller your name, address, number and what you want to buy. You can chat with them now.';

  @override
  String get orderSentLater => 'Later';

  @override
  String orderMessageIntro(String number) {
    return 'Hi, I confirmed order $number.';
  }

  @override
  String orderMessageName(String name) {
    return 'Name: $name';
  }

  @override
  String orderMessageAddress(String address) {
    return 'Address: $address';
  }

  @override
  String orderMessagePhone(String phone) {
    return 'Phone: $phone';
  }

  @override
  String get orderMessageWants => 'I\'d like to buy:';

  @override
  String orderMessageLine(String code, String title, String price) {
    return '- Item code $code ($title) at $price';
  }

  @override
  String orderMessageMore(String count) {
    return '- and $count more items';
  }

  @override
  String orderMessageTotal(String total) {
    return 'Total: $total including delivery';
  }

  @override
  String get buyNowPrivacyNote =>
      'When you tap Buy now, the seller sees your name and phone number.';

  @override
  String buyerJoinLine(String price) {
    return 'Join the line · $price';
  }

  @override
  String get buyerJoinLineHint =>
      'All items are held. If someone doesn\'t confirm, it\'s yours.';

  @override
  String get buyerHolding => 'Complete your order';

  @override
  String get buyerWaiting => 'You\'re in line, wait your turn';

  @override
  String get buyerSoldOut => 'Sold out';

  @override
  String buyerPreBid(String price) {
    return 'Pre-bid · from $price';
  }

  @override
  String buyerPreBidMine(String price) {
    return 'Your bid: $price · change';
  }

  @override
  String get buyerAuctionSoon => 'The auction hasn\'t started yet';

  @override
  String get buyerAuctionOver => 'Auction over, wait for the next item';

  @override
  String get buyerGiveaway => 'Giveaway: watch and you could win';

  @override
  String get buyerVerifiedOnly =>
      'Buying here is only for customers who\'ve received an order before';

  @override
  String get chipFixedPrice => 'Fixed price';

  @override
  String get chipAuction => 'Auction';

  @override
  String get chipAuctionNow => 'Auction live';

  @override
  String get chipAuctionOver => 'Auction ended';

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
  String get marketShortcuts => 'Shortcuts';

  @override
  String get marketSell => 'Sell';

  @override
  String get marketDiscover => 'Discover';

  @override
  String get marketLocal => 'Local';

  @override
  String get marketMore => 'More';

  @override
  String get marketBadgeNew => 'New listing';

  @override
  String get marketBadgeNearby => 'Near you';

  @override
  String get marketEmpty => 'No products here yet';

  @override
  String get marketPickGovernorate => 'Choose the governorate';

  @override
  String get productTitle => 'Product';

  @override
  String get productGone => 'This product is no longer available';

  @override
  String get productOnlyInLive => 'You can only buy during the seller\'s live';

  @override
  String productDeliveryTo(String governorate, String fee) {
    return 'Delivery to $governorate: $fee';
  }

  @override
  String get productDeliveryFree => 'Free delivery';

  @override
  String get profileFollowing => 'Following';

  @override
  String get profileFollowingEmpty => 'You don\'t follow any sellers yet';

  @override
  String get profileSaved => 'Saved';

  @override
  String get productProposePrice => 'Propose a price';

  @override
  String offerCardTitle(String title) {
    return 'Offer on $title';
  }

  @override
  String offerCardAmount(String amount) {
    return 'Offered price: $amount';
  }

  @override
  String get offerCardWaiting => 'Waiting for an answer';

  @override
  String get offerCardExpired => 'Offer expired';

  @override
  String get offerCardRejected => 'Offer declined';

  @override
  String get offerCardWithdrawn => 'Offer withdrawn';

  @override
  String get offerFinishOrder => 'Finish the order';

  @override
  String get ordersOutsideLive => 'Outside a live';

  @override
  String checkoutPriceChanged(String total) {
    return 'The price changed: the new total is $total. If that works for you, confirm the order.';
  }

  @override
  String get directFlashSale =>
      'This item is in a flash sale in the live right now';

  @override
  String get directOpenLive => 'See the live';

  @override
  String get rulePriceChanged =>
      'The price changed, check the new one and try again';

  @override
  String get ruleAlreadyOrdered =>
      'You already have an order for this item, wait for the seller to confirm it';

  @override
  String itemStockChanged(String stock) {
    return 'The quantity changed: it is now $stock. Check it and save again.';
  }

  @override
  String priceFrom(String price) {
    return 'From $price';
  }

  @override
  String get forYouTitle => 'For you';

  @override
  String get forYouHint => 'Based on what you search for and open';

  @override
  String get clearHistoryTile => 'Clear my searches and what I opened';

  @override
  String get clearHistoryHint => 'Used to pick \"For you\"';

  @override
  String get clearHistoryConfirm =>
      'Clear everything? \"For you\" will start over.';

  @override
  String get clearHistoryDone => 'Cleared';

  @override
  String get miniShopSellTile => 'Put something up for sale';

  @override
  String get miniShopTitle => 'Mini shop';

  @override
  String get miniShopEmpty => 'You haven\'t put anything up for sale yet';

  @override
  String get miniShopLimit => 'You can have up to 5 items on sale';

  @override
  String get miniShopCategoryRequired => 'You need to choose a category';

  @override
  String miniShopOnSale(String count, String max) {
    return '$count/$max on sale';
  }

  @override
  String get loginDevAdmin => 'Sign in as admin (test)';

  @override
  String scoreBuyer(String points) {
    return 'Buyer score: $points';
  }

  @override
  String scoreSeller(String points) {
    return 'Seller points: $points';
  }

  @override
  String moneyBought(String amount) {
    return 'Bought: $amount';
  }

  @override
  String moneySold(String amount) {
    return 'Sold: $amount';
  }

  @override
  String get sellerClosedBadge => 'Shop closed';

  @override
  String get ruleSellerClosed =>
      'This shop is closed: no lives, sales or new orders';

  @override
  String get reportSeller => 'Report the seller';

  @override
  String get reportSellerAlready =>
      'You already reported this seller, the team is looking into it';

  @override
  String get reportSellerNote => 'What happened? (optional)';

  @override
  String get reportReasonWrongProduct => 'Wrong product';

  @override
  String get reportReasonAbusive => 'Abusive language';

  @override
  String get reportReasonNeverDelivered => 'Order never arrived';

  @override
  String get reportReasonHarassment => 'Harassment';

  @override
  String get adminTitle => 'Admin';

  @override
  String get adminForbidden => 'Admins only';

  @override
  String get adminSearchHint => 'Search for a person...';

  @override
  String get adminFilterBuyers => 'Buyers';

  @override
  String get adminFilterSellers => 'Sellers';

  @override
  String get adminFilterClosed => 'Closed';

  @override
  String get adminNobody => 'Nobody found';

  @override
  String adminOpenReports(int count) {
    return 'Reports: $count';
  }

  @override
  String adminReports(int open, int total) {
    return 'Reports ($open open of $total)';
  }

  @override
  String get adminOrdersBought => 'Orders placed';

  @override
  String get adminOrdersSold => 'Orders sold';

  @override
  String get adminLedgerOrder => 'Order';

  @override
  String get adminLedgerRating => 'Rating';

  @override
  String get adminLedgerInfo => 'does not change the score';

  @override
  String get adminAssign => 'Give or take points';

  @override
  String adminPointsField(int max) {
    return 'How many points (1 to $max)';
  }

  @override
  String get adminReason => 'Reason';

  @override
  String get adminClose => 'Close the shop';

  @override
  String get adminCloseConfirm =>
      'The seller can no longer go live, publish products or take new orders. A live on air stops. Open orders go on as usual.';

  @override
  String get adminReopen => 'Reopen the shop';

  @override
  String get adminReopenConfirm =>
      'The seller can go live and sell again as before.';
}
