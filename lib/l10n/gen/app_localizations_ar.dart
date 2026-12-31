// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'FripiLive';

  @override
  String get discoveryTitle => 'البثوث المباشرة';

  @override
  String get discoverySearchHint => 'ابحث عن شيء...';

  @override
  String get discoveryEmpty => 'لا يوجد بث مباشر حاليًا';

  @override
  String get liveNowBadge => 'مباشر الآن';

  @override
  String get upcomingBadge => 'قريبًا';

  @override
  String get sellerStudioTitle => 'الاستوديو الخاص بي';

  @override
  String get prepareLiveTitle => 'جهّز المنتجات قبل البث';

  @override
  String get goLiveButton => 'ابدأ البث';

  @override
  String get liveConnecting => 'جارٍ الاتصال...';

  @override
  String get liveReconnecting => 'انقطع الاتصال، جارٍ إعادة الاتصال...';

  @override
  String get liveEnded => 'انتهى البث';

  @override
  String get liveFailed => 'حدثت مشكلة، أعد المحاولة';

  @override
  String viewerCount(int count) {
    return '$count يشاهدون';
  }

  @override
  String get loginTitle => 'مرحبًا بك في FripiLive';

  @override
  String get loginSubtitle => 'اشترِ وبِع في البث المباشر بأسعار جيدة';

  @override
  String get loginGoogle => 'سجّل الدخول عبر Google';

  @override
  String get loginGoogleSoon => 'سيعمل Google بعد إضافة المفاتيح';

  @override
  String get loginDevBuyer => 'الدخول كمشترٍ (تجربة)';

  @override
  String get loginDevSeller => 'الدخول كبائع (تجربة)';

  @override
  String get appLanguage => 'اللغة';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get categoryAll => 'الكل';

  @override
  String categoryName(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'hwayej': 'ملابس',
      'hwayej_robe': 'فساتين',
      'hwayej_mrawel': 'سراويل',
      'hwayej_jean': 'جينز',
      'hwayej_jupe': 'تنانير',
      'hwayej_tricou': 'تيشرتات',
      'hwayej_chemise': 'قمصان',
      'hwayej_vestoett': 'سترات',
      'hwayej_kabbout': 'معاطف',
      'hwayej_pull': 'كنزات',
      'hwayej_costume': 'بدلات رسمية',
      'hwayej_jebba': 'جبة ولباس تقليدي',
      'hwayej_sport': 'ملابس رياضية',
      'hwayej_pyjama': 'بيجامات',
      'hwayej_dakhili': 'ملابس داخلية',
      'hwayej_hijab': 'حجاب',
      'sbabet': 'أحذية',
      'sbabet_sbadri': 'أحذية رياضية',
      'sbabet_sandale': 'صنادل',
      'sbabet_botte': 'جزم',
      'sbabet_talon': 'كعب عال',
      'sbabet_claquette': 'شباشب',
      'sbabet_mocassin': 'موكاسان',
      'accessoires': 'إكسسوارات',
      'accessoires_sac': 'حقائب يد',
      'accessoires_montre': 'ساعات',
      'accessoires_bijoux': 'مجوهرات',
      'accessoires_lunettes': 'نظارات',
      'accessoires_foulard': 'أوشحة',
      'accessoires_ceinture': 'أحزمة',
      'accessoires_casquette': 'قبعات',
      'accessoires_portefeuille': 'محافظ',
      'sghar': 'أطفال',
      'sghar_bebe': 'رضع',
      'sghar_bnet': 'بنات',
      'sghar_wled': 'أولاد',
      'sghar_sbabet': 'أحذية أطفال',
      'sghar_jouets': 'ألعاب',
      'sghar_poussette': 'عربات أطفال',
      'maquillage': 'مستحضرات التجميل',
      'maquillage_wejh': 'وجه',
      'maquillage_yeux': 'عيون',
      'maquillage_levres': 'شفاه',
      'maquillage_ongles': 'أظافر',
      'maquillage_parfum': 'عطور',
      'maquillage_peau': 'عناية بالبشرة',
      'maquillage_cheveux': 'شعر',
      'electronique': 'إلكترونيات',
      'electronique_telephone': 'هواتف',
      'electronique_casque': 'سماعات',
      'electronique_chargeur': 'شواحن وكابلات',
      'electronique_montre': 'ساعات ذكية',
      'electronique_pc': 'حواسيب وأجهزة لوحية',
      'electronique_tv': 'تلفاز',
      'electronique_jeuxvideo': 'ألعاب فيديو',
      'electronique_photo': 'كاميرات',
      'electromenager': 'أجهزة منزلية',
      'electromenager_frigo': 'ثلاجات',
      'electromenager_machine': 'غسالات',
      'electromenager_four': 'أفران ومواقد',
      'electromenager_climatiseur': 'مكيفات',
      'electromenager_petit': 'أجهزة صغيرة',
      'dar': 'المنزل',
      'dar_tapis': 'سجاد',
      'dar_rideaux': 'ستائر',
      'dar_lampe': 'مصابيح',
      'dar_decoration': 'ديكور',
      'dar_mraya': 'مرايا',
      'dar_jardin': 'حديقة',
      'bitnoum': 'غرفة نوم',
      'bitnoum_lit': 'أسرة',
      'bitnoum_matelas': 'مراتب',
      'bitnoum_armoire': 'خزائن ملابس',
      'bitnoum_draps': 'شراشف',
      'bitnoum_couverture': 'أغطية',
      'bitnoum_oreiller': 'مخدات',
      'sala': 'صالون',
      'sala_canape': 'أرائك',
      'sala_table': 'طاولات',
      'sala_meubletv': 'طاولات تلفاز',
      'sala_chaise': 'كراسي',
      'sala_coussin': 'وسائد',
      'koujina': 'مطبخ',
      'koujina_fnajel': 'فناجين وكؤوس',
      'koujina_plats': 'صحون',
      'koujina_casseroles': 'أواني طبخ',
      'koujina_nappe': 'مفارش طاولة',
      'koujina_rangement': 'تخزين وترتيب',
      'sport': 'رياضة',
      'sport_equipement': 'معدات رياضية',
      'sport_velo': 'دراجات',
      'sport_foot': 'كرة قدم',
      'sport_camping': 'تخييم',
      'ktob': 'كتب ودراسة',
      'ktob_livres': 'كتب',
      'ktob_fournitures': 'أدوات مدرسية',
      'ktob_cartable': 'حقائب مدرسية',
      'ktob_jeux': 'ألعاب تعليمية',
      'artisanat': 'صناعات تقليدية',
      'artisanat_fokhar': 'فخار',
      'artisanat_margoum': 'مرقوم',
      'artisanat_cuivre': 'نحاس',
      'artisanat_bois': 'خشب',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get retry => 'أعد المحاولة';

  @override
  String get cancel => 'إلغاء';

  @override
  String get pinnedItemTitle => 'المعروض للبيع الآن';

  @override
  String get requestNoPinned => 'انتظر حتى يعرض البائع منتجًا';

  @override
  String get simulatedLive => 'بث تجريبي (بدون فيديو حقيقي)';

  @override
  String get cameraUnavailable => 'الكاميرا لا تعمل';

  @override
  String get studioNewLive => 'بث جديد';

  @override
  String get studioMyLives => 'بثوثي';

  @override
  String get studioNoLives => 'لم تقم بأي بث بعد';

  @override
  String get studioOpenLive => 'تابع البث';

  @override
  String get newLiveTitleLabel => 'عنوان البث';

  @override
  String get newLiveCategoryLabel => 'الفئة';

  @override
  String get newLiveCreate => 'إنشاء';

  @override
  String get noItems => 'ليس لديك منتجات';

  @override
  String get endLiveButton => 'أوقف البث';

  @override
  String get pinButton => 'اعرض';

  @override
  String get pinnedLabel => 'معروض الآن';

  @override
  String get ruleNotOwner => 'لا تملك صلاحية القيام بهذا';

  @override
  String get ruleNotFound => 'غير موجود';

  @override
  String get ruleLiveNotOn => 'البث غير جارٍ حاليًا';

  @override
  String get networkError => 'مشكلة في الاتصال بالإنترنت';

  @override
  String get profileRoleSeller => 'بائع';

  @override
  String get profileRoleBuyer => 'مشترٍ';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get mockModeNote =>
      'وضع تجريبي: بيانات تجريبية، بدون أموال أو فيديو حقيقي';

  @override
  String sellerBy(String name) {
    return 'لدى $name';
  }

  @override
  String get buyNow => 'اشترِ الآن';

  @override
  String get buyReserved =>
      'مبروك! المنتج محجوز لك، وسيتواصل معك البائع للتأكيد';

  @override
  String buyBackup(int position) {
    return 'سبقك شخص آخر. أنت رقم $position في القائمة: إذا لم يؤكد الأول، سيتواصل معك البائع';
  }

  @override
  String get buyStatusReserved => 'محجوز لك';

  @override
  String buyStatusBackup(int position) {
    return 'رقم $position في القائمة';
  }

  @override
  String get ruleSoldOut => 'نفدت الكمية، سبقك شخص آخر';

  @override
  String get ruleNotForSale => 'هذا المنتج غير متاح عبر اشترِ الآن';

  @override
  String get ruleNotPinnable => 'يجب إدخال الرمز والسعر والكمية قبل عرض المنتج';

  @override
  String get buyersPanelTitle => 'من اشترى';

  @override
  String get buyersPanelEmpty => 'لم يشترِ أحد بعد';

  @override
  String get purchaseStatusReserved => 'محجوز';

  @override
  String get purchaseStatusBackup => 'في الانتظار';

  @override
  String get passToNext => 'انتقل إلى التالي';

  @override
  String get passToNextTooltip => 'لم يؤكد: أعطِ المنتج للتالي';

  @override
  String get passedToNext => 'تم التحويل إلى التالي';

  @override
  String buyerPosition(int position, String name) {
    return '$position. $name';
  }

  @override
  String get studioOpenPurchasesTitle => 'مشتريات في الانتظار';

  @override
  String get studioOpenPurchasesEmpty => 'لا توجد مشتريات في الانتظار';

  @override
  String get productReady => 'جاهز';

  @override
  String productMissing(String missing) {
    return 'ينقص: $missing';
  }

  @override
  String get pinMissingCode => 'الرمز';

  @override
  String get pinMissingPrice => 'السعر';

  @override
  String get pinMissingStock => 'الكمية';

  @override
  String itemStock(int count) {
    return '$count في المخزون';
  }

  @override
  String get sellingMethodFixed => 'سعر ثابت';

  @override
  String get sellingMethodAuction => 'مزاد';

  @override
  String get save => 'حفظ';

  @override
  String get saved => 'تم الحفظ';

  @override
  String get delete => 'حذف';

  @override
  String get deleted => 'تم الحذف';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get profileEdit => 'تعديل الملف الشخصي';

  @override
  String get profileName => 'اسمك';

  @override
  String get profileUsername => 'اسم المستخدم';

  @override
  String get profileUsernameHelp => 'من 3 إلى 20 حرفًا: a-z و0-9 و_ و.';

  @override
  String get profilePhone => 'رقم الهاتف';

  @override
  String get profilePhoneHint => '22 123 456';

  @override
  String get profilePhotoGallery => 'اختر من المعرض';

  @override
  String get profilePhotoCamera => 'التقط صورة';

  @override
  String get addressesTitle => 'عناوين التوصيل';

  @override
  String get addressesEmpty => 'لم تضف أي عنوان بعد';

  @override
  String get addressAdd => 'أضف عنوانًا';

  @override
  String get addressEdit => 'تعديل العنوان';

  @override
  String get addressLabel => 'اسم العنوان (المنزل، العمل...)';

  @override
  String get addressRecipient => 'المستلم';

  @override
  String get addressPhone => 'رقم الهاتف';

  @override
  String get addressSecondPhone => 'رقم آخر (اختياري)';

  @override
  String get addressGovernorate => 'الولاية';

  @override
  String get addressDelegation => 'المعتمدية';

  @override
  String get addressStreet => 'العنوان (النهج، الرقم، العمارة...)';

  @override
  String get addressInstructions => 'ملاحظة لعامل التوصيل (اختياري)';

  @override
  String get addressDefault => 'العنوان الرئيسي';

  @override
  String get addressMakeDefault => 'اجعله العنوان الرئيسي';

  @override
  String get ruleInvalidPhone => 'رقم تونسي غير صحيح: يجب أن يتكون من 8 أرقام';

  @override
  String get ruleInvalidUsername =>
      'اسم مستخدم غير صحيح: من 3 إلى 20 حرفًا، a-z 0-9 _ .';

  @override
  String get ruleUsernameTaken => 'اسم المستخدم هذا مستخدم من قبل';

  @override
  String get ruleInvalidName => 'أدخل اسمًا صحيحًا';

  @override
  String get ruleMissingAddressField =>
      'أكمل العنوان: المستلم والمعتمدية والعنوان';

  @override
  String get shopEditTitle => 'متجري';

  @override
  String get shopMyShop => 'متجري';

  @override
  String get shopSetUp => 'جهّز متجرك';

  @override
  String get shopName => 'اسم المتجر';

  @override
  String get shopDescription => 'حول المتجر';

  @override
  String get shopCategories => 'ماذا تبيع';

  @override
  String get shopConditions => 'جديد أو مستعمل';

  @override
  String get shopPhone => 'رقمك';

  @override
  String get shopCity => 'الموقع (المدينة)';

  @override
  String get shopDefaultFee => 'رسوم التوصيل العادية';

  @override
  String get shopFeesPerGovernorate => 'رسوم التوصيل حسب الولاية';

  @override
  String get shopFeesPerGovernorateHelp => 'فارغ = الرسوم العادية';

  @override
  String get shopPickLogo => 'الشعار';

  @override
  String get shopPickCover => 'صورة التغليف';

  @override
  String get shopDeliveryPolicy => 'التوصيل';

  @override
  String get shopReturnPolicy => 'الإرجاع';

  @override
  String get shopExchangePolicy => 'الاستبدال';

  @override
  String get shopLives => 'البثوث المباشرة';

  @override
  String get shopAboutTab => 'عن المتجر';

  @override
  String get shopEditOpen => 'تعديل المتجر';

  @override
  String get shopProducts => 'المنتجات';

  @override
  String get shopNoProducts => 'لا توجد منتجات';

  @override
  String shopDeliveryFrom(String fee) {
    return 'التوصيل ابتداءً من $fee';
  }

  @override
  String get shopOpen => 'عرض المتجر';

  @override
  String get ruleInvalidFee => 'رسوم توصيل غير صحيحة (من 0 إلى 100 DT)';

  @override
  String get inventoryTitle => 'المخزون';

  @override
  String get inventoryNewItem => 'منتج جديد';

  @override
  String get inventoryEmpty => 'لا توجد منتجات هنا';

  @override
  String get inventorySearchHint => 'ابحث بالاسم أو الرمز (#012)';

  @override
  String inventoryCounts(int available, int reserved, int sold) {
    return '$available متوفر · $reserved محجوز · $sold مباع';
  }

  @override
  String get inventorySoldOut => 'نفدت الكمية';

  @override
  String get inventoryLowStock => 'على وشك النفاد';

  @override
  String get inventoryAvailable => 'متوفر';

  @override
  String get inventoryReserved => 'محجوز';

  @override
  String get inventorySold => 'مباع';

  @override
  String itemDeleteTitle(String code) {
    return 'حذف $code؟';
  }

  @override
  String get itemDeleteBody =>
      'سيُحذف المنتج من المخزون ومن المتجر. لا يمكن التراجع عن ذلك.';

  @override
  String get stockFilterInStock => 'متوفر';

  @override
  String get itemStatusDraft => 'مسودة';

  @override
  String get itemStatusActive => 'نشط';

  @override
  String get itemStatusInactive => 'غير نشط';

  @override
  String get itemActivate => 'فعّل المنتج';

  @override
  String get itemDeactivate => 'أوقف المنتج';

  @override
  String get itemDuplicate => 'أنشئ نسخة';

  @override
  String get itemEdit => 'تعديل';

  @override
  String get itemTitle => 'اسم المنتج';

  @override
  String get itemPrice => 'السعر';

  @override
  String get itemStartPrice => 'السعر الابتدائي';

  @override
  String get itemQuantity => 'الكمية المتوفرة';

  @override
  String get itemCategory => 'الفئة';

  @override
  String get categoryPickerTitle => 'اختر الفئة';

  @override
  String get categoryPickerSearch => 'ابحث عن فئة...';

  @override
  String get categoryPickerEmpty => 'لم نجد أي فئة';

  @override
  String categoryWholeGroup(String group) {
    return 'الكل: $group';
  }

  @override
  String get tagsTitle => 'اختر الوسوم';

  @override
  String tagsCount(int count) {
    return '$count/10';
  }

  @override
  String get tagGroupForWhom => 'لمن';

  @override
  String get tagGroupMaterial => 'الخامة';

  @override
  String get tagGroupStyle => 'الأسلوب';

  @override
  String get tagGroupOccasion => 'المناسبة';

  @override
  String get tagGroupSeason => 'الموسم';

  @override
  String get tagGroupExtras => 'المزيد';

  @override
  String tagName(String tag) {
    String _temp0 = intl.Intl.selectLogic(tag, {
      'nsa': 'نساء',
      'rjel': 'رجال',
      'sghar': 'أطفال',
      'bebe': 'رضع',
      'unisex': 'للجنسين',
      'coton': 'قطن',
      'souf': 'صوف',
      'jeld': 'جلد',
      'hrir': 'حرير',
      'lin': 'كتان',
      'denim': 'دنيم',
      'velours': 'مخمل',
      'khchab': 'خشب',
      'metal': 'معدن',
      'casual': 'كاجوال',
      'chic': 'أنيق',
      'classique': 'كلاسيكي',
      'sportif': 'رياضي',
      'vintage': 'فينتاج',
      'moderne': 'عصري',
      'traditionnel': 'تقليدي',
      'oversize': 'واسع',
      'ers': 'عرس',
      'aid': 'عيد',
      'khedma': 'عمل',
      'sahra': 'سهرة',
      'rentree': 'عودة مدرسية',
      'cadeau': 'هدية',
      'sif': 'صيف',
      'chta': 'شتاء',
      'rabi': 'ربيع',
      'khrif': 'خريف',
      'fripe': 'مستعمل',
      'promo': 'تخفيض',
      'marque': 'ماركة',
      'faitmain': 'صناعة يدوية',
      'original': 'أصلي',
      'tounsi': 'تونسي',
      'limite': 'كمية محدودة',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get itemSize => 'المقاس';

  @override
  String get itemColor => 'اللون';

  @override
  String get itemDescription => 'وصف قصير للمنتج';

  @override
  String get itemLiveOnly => 'في البث فقط';

  @override
  String get itemLiveOnlyHelp => 'لا يُباع في المتجر، فقط في البث';

  @override
  String get itemLiveOnlyBadge => 'في البث فقط';

  @override
  String get itemSaveDraft => 'حفظ كمسودة';

  @override
  String itemSaved(String code) {
    return 'تم حفظ $code';
  }

  @override
  String get conditionNew => 'جديد';

  @override
  String get conditionSecondHand => 'مستعمل';

  @override
  String get pinMissingActive => 'المنتج غير نشط';

  @override
  String get ruleItemHasSales =>
      'لا يمكن حذف منتج اشتراه أحد، أوقفه بدلًا من ذلك';

  @override
  String get ruleInvalidItem =>
      'أكمل المنتج: الاسم والفئة وسعر أكبر من 0 والكمية';

  @override
  String get studioInventory => 'مخزوني';

  @override
  String get liveEdit => 'تعديل البث';

  @override
  String get liveDescription => 'حول البث';

  @override
  String get liveCover => 'صورة أو فيديو للبث';

  @override
  String get liveNow => 'الآن';

  @override
  String get liveLater => 'لاحقًا (حدّد الوقت)';

  @override
  String get liveReschedule => 'غيّر الوقت';

  @override
  String get liveSchedule => 'جدولة البث';

  @override
  String liveProducts(int count) {
    return 'المنتجات ($count)';
  }

  @override
  String get liveChooseProducts => 'اختر';

  @override
  String get liveMoveUp => 'انقل للأعلى';

  @override
  String liveProductsDone(int count) {
    return 'حفظ ($count)';
  }

  @override
  String get liveCancel => 'إلغاء البث';

  @override
  String get liveCancelled => 'تم إلغاء البث';

  @override
  String get liveCancelConfirm => 'إلغاء هذا البث؟';

  @override
  String get prepareNoProducts =>
      'لم تختر أي منتج للبث. يمكنك تثبيت أي منتج متاح.';

  @override
  String get ruleInvalidLive => 'أكمل البث: العنوان والفئة، ولا تختر مسودة';

  @override
  String get ruleScheduleInPast => 'هذا الوقت مضى، اختر وقتًا قادمًا';

  @override
  String get ruleLiveNotEditable => 'البث بدأ أو انتهى، لا يمكنك تعديله';

  @override
  String get endLiveConfirm => 'إنهاء البث الآن؟';

  @override
  String get endLiveConfirmBody =>
      'سيخرج المشاهدون ولن تتمكن من مواصلة هذا البث.';

  @override
  String get endLiveYes => 'نعم، أنهِ البث';

  @override
  String get micOff => 'أوقف الميكروفون';

  @override
  String get micOn => 'شغّل الميكروفون';

  @override
  String get cameraOff => 'أطفئ الكاميرا';

  @override
  String get cameraOn => 'شغّل الكاميرا';

  @override
  String get switchCamera => 'بدّل الكاميرا';

  @override
  String get cameraOffNotice => 'الكاميرا مطفأة';

  @override
  String get faceMaskOn => 'إخفاء وجهي';

  @override
  String get faceMaskOff => 'إظهار وجهي';

  @override
  String get faceMaskActive => 'وجهك مخفي';

  @override
  String get faceMaskOffConfirm => 'سيرى الجميع وجهك. هل أنت متأكد؟';

  @override
  String get faceMaskNoFace => 'لا أرى وجهك، قد يظهر';

  @override
  String get faceMaskFailed => 'توقف القناع، فأوقفنا الصورة حتى لا يظهر وجهك';

  @override
  String get linkExcellent => 'اتصال ممتاز';

  @override
  String get linkGood => 'اتصال جيد';

  @override
  String get linkPoor => 'اتصال ضعيف';

  @override
  String get linkLost => 'انقطع الاتصال';

  @override
  String get linkUnknown => 'الاتصال: جارٍ التحقق…';

  @override
  String elapsedLabel(String time) {
    return 'مدة البث $time';
  }

  @override
  String get liveShop => 'المتجر';

  @override
  String get liveShopBuyNow => 'اشترِ الآن';

  @override
  String get liveShopAuction => 'المزادات';

  @override
  String get liveShopSold => 'المباعة';

  @override
  String get liveShopEmpty => 'لا توجد منتجات هنا';

  @override
  String liveShopAvailable(int count) {
    return '$count متوفر';
  }

  @override
  String get liveShopAuctionSoon => 'يبدأ المزاد عندما يعرضه البائع';

  @override
  String get liveShopImport => 'أضف من المخزون';

  @override
  String get liveShopNewProduct => 'منتج جديد';

  @override
  String get liveShopAdded => 'أُضيف إلى البث';

  @override
  String get unpinButton => 'إلغاء التثبيت';

  @override
  String get nextProduct => 'التالي';

  @override
  String get noNextProduct => 'لا توجد منتجات أخرى للعرض';

  @override
  String get editProduct => 'تعديل';

  @override
  String get ruleInvalidAuction =>
      'يجب أن يكون سعر البداية والزيادة والمدة صحيحة';

  @override
  String get ruleAuctionRunning => 'يوجد مزاد جارٍ بالفعل في هذا البث';

  @override
  String get ruleAuctionOver => 'انتهى المزاد';

  @override
  String get ruleAuctionNotOver => 'المزاد لم ينتهِ بعد';

  @override
  String get ruleBidTooLow => 'المزايدة منخفضة جدًا';

  @override
  String get ruleAlreadyHighest => 'أنت بالفعل صاحب أعلى مزايدة';

  @override
  String get auctionStart => 'ابدأ المزاد';

  @override
  String get auctionStartPrice => 'سعر البداية (DT)';

  @override
  String get auctionIncrement => 'أقل زيادة (DT)';

  @override
  String get auctionDuration => 'المدة';

  @override
  String auctionSeconds(int count) {
    return '$count ث';
  }

  @override
  String get auctionStandard => 'عادي';

  @override
  String get auctionSuddenDeath => 'انتهاء المزايدة بعد العد';

  @override
  String get auctionModeHelp =>
      'عادي: أي مزايدة في آخر 10 ثوانٍ تضيف 10 ثوانٍ. انتهاء المزايدة بعد العد: بدون تمديد.';

  @override
  String auctionCurrentBid(String price) {
    return 'أعلى مزايدة: $price';
  }

  @override
  String auctionNoBid(String price) {
    return 'لا مزايدات بعد، يبدأ من $price';
  }

  @override
  String auctionBidders(int count) {
    return '$count مزايدين';
  }

  @override
  String auctionLeader(String name) {
    return 'الأعلى: $name';
  }

  @override
  String get auctionYouLead => 'أنت الأعلى!';

  @override
  String auctionBidButton(String price) {
    return 'زايد $price';
  }

  @override
  String get auctionCustomBid => 'مزايدة أخرى (DT)';

  @override
  String get auctionSend => 'أرسل';

  @override
  String get auctionBidPlaced => 'تم تسجيل مزايدتك';

  @override
  String auctionWon(String name, String price) {
    return '$name فاز بـ $price';
  }

  @override
  String auctionYouWon(String price) {
    return 'مبروك! فزت بـ $price، المنتج محجوز لك';
  }

  @override
  String get auctionUnsold => 'لم يُبع، عاد إلى المخزون';

  @override
  String get auctionRestart => 'أعد المزاد';

  @override
  String get auctionExtended => 'تم تمديد الوقت!';

  @override
  String get auctionStartButton => 'مزاد';

  @override
  String get ruleInvalidComment => 'يجب أن يكون التعليق من 1 إلى 200 حرف';

  @override
  String get ruleNotPinnableMessage => 'يمكنك تثبيت التعليقات فقط';

  @override
  String get chatHint => 'اكتب تعليقًا…';

  @override
  String get chatSend => 'أرسل';

  @override
  String get chatEmpty => 'لا توجد تعليقات، كن الأول';

  @override
  String get chatSellerBadge => 'البائع';

  @override
  String chatEventPurchase(String name, String code) {
    return '🛒 $name · اشترى الآن $code';
  }

  @override
  String chatEventBid(String name, String price) {
    return '🔨 $name · زايد $price';
  }

  @override
  String chatEventWon(String name, String code, String price) {
    return '🏆 $code ذهب إلى $name بـ $price';
  }

  @override
  String get chatPinned => 'رسالة مثبتة';

  @override
  String get pinMessage => 'ثبّت الرسالة';

  @override
  String get unpinMessage => 'إلغاء التثبيت';

  @override
  String reactionTotal(int count) {
    return 'التفاعلات: $count';
  }

  @override
  String get moreReactions => 'تفاعلات أخرى';

  @override
  String get react => 'تفاعل';

  @override
  String get tabChat => 'الدردشة';

  @override
  String orderRunning(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count منتجات',
      one: '1 منتج',
    );
    return '$_temp0 · $total';
  }

  @override
  String orderTitle(String number) {
    return 'الطلب $number';
  }

  @override
  String get orderOneParcel => 'الكل في طرد واحد';

  @override
  String get orderLineBuyNow => 'شراء فوري';

  @override
  String get orderLineAuction => 'فزت به في المزاد';

  @override
  String get orderSubtotal => 'المجموع الفرعي';

  @override
  String get ordersTitle => 'الطلبات';

  @override
  String get ordersByLive => 'حسب البث';

  @override
  String get ordersByBuyer => 'حسب العميل';

  @override
  String get ordersEmpty => 'لا توجد طلبات بعد';

  @override
  String ordersGroupTotal(int count, String total) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلبات',
      one: '1 طلب',
    );
    return '$_temp0 · $total';
  }

  @override
  String get studioOrders => 'الطلبات';

  @override
  String get ruleOrderNotOpen => 'هذا الطلب أُرسل أو أُغلق';

  @override
  String get ruleEmptyOrder => 'لا توجد منتجات في الطلب';

  @override
  String get checkoutTitle => 'تأكيد الطلب';

  @override
  String get checkoutAddress => 'أين نوصل طلبك؟';

  @override
  String get checkoutAddAddress => 'أضف عنوانًا';

  @override
  String get checkoutDeliveryOption => 'التوصيل عبر المتجر';

  @override
  String get checkoutCashTotal => 'ادفع نقدًا عند الاستلام';

  @override
  String get checkoutCashNote =>
      'لا بطاقة ولا دفع إلكتروني: ادفع نقدًا لعامل التوصيل عند استلام الطرد.';

  @override
  String get checkoutConfirm => 'أكّد الطلب';

  @override
  String get checkoutSent => 'أُرسل الطلب إلى المتجر، بانتظار التأكيد';

  @override
  String get orderGoCheckout => 'أكّد الطلب';

  @override
  String get orderStatusOpen => 'لم يُؤكَّد بعد';

  @override
  String get orderStatusAwaitingSeller => 'بانتظار تأكيد المتجر';

  @override
  String get orderStatusConfirmed => 'مؤكَّد';

  @override
  String get orderStatusExpired => 'منتهي الصلاحية';

  @override
  String get orderStatusCancelled => 'ملغى';

  @override
  String get orderDelivery => 'التوصيل';

  @override
  String get orderCashTotal => 'الدفع عند الاستلام';

  @override
  String get ruleWrongOrderStatus => 'لا يمكن ذلك في حالة الطلب الحالية';

  @override
  String get ruleInvalidReason => 'اكتب السبب (3 أحرف على الأقل)';

  @override
  String get myOrdersTitle => 'طلباتي';

  @override
  String get myOrdersActive => 'الحالية';

  @override
  String get myOrdersPast => 'السابقة';

  @override
  String get myOrdersEmpty => 'لا توجد طلبات هنا';

  @override
  String orderConfirmBy(String time) {
    return 'أكّد قبل $time، وإلا ستذهب المنتجات لغيرك';
  }

  @override
  String orderSeller(String name) {
    return 'المتجر: $name';
  }

  @override
  String orderBuyer(String name) {
    return 'العميل: $name';
  }

  @override
  String orderFromLive(String title) {
    return 'البث: $title';
  }

  @override
  String orderCancelReason(String reason) {
    return 'سبب الإلغاء: $reason';
  }

  @override
  String get sellerConfirmOrder => 'أكّد الطلب';

  @override
  String get sellerCancelOrder => 'إلغاء';

  @override
  String get sellerCancelTitle => 'إلغاء الطلب؟';

  @override
  String get sellerCancelHint => 'سبب الإلغاء';

  @override
  String get sellerCancelNote =>
      'ستذهب المنتجات إلى العميل التالي في الدور، أو تعود إلى المخزون.';

  @override
  String get sellerCancelSubmit => 'ألغِ الطلب';

  @override
  String get orderConfirmedDone => 'تم تأكيد الطلب';

  @override
  String get orderCancelledDone => 'تم إلغاء الطلب';

  @override
  String orderCallBuyer(String phone) {
    return 'اتصل بالعميل: $phone';
  }

  @override
  String get profileMyOrders => 'طلباتي';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navDiscover => 'استكشف';

  @override
  String get navOrders => 'الطلبات';

  @override
  String get navHub => 'لوحة البائع';

  @override
  String get navStock => 'المخزون';

  @override
  String get navGoLive => 'ابدأ البث';

  @override
  String get homeLiveNow => 'مباشر الآن';

  @override
  String get homeUpcoming => 'قريبًا';

  @override
  String get feedMore => 'القادمة والبائعون';

  @override
  String get feedEnd => 'لا يوجد بث مباشر آخر حاليًا';

  @override
  String get followingEmpty => 'لا تتابع أي متجر بعد. ابحث عن متاجر تعجبك.';

  @override
  String get switchToBuying => 'تسوّق';

  @override
  String get switchToSelling => 'العودة إلى لوحة البائع';

  @override
  String get orderStatusPreparing => 'قيد التجهيز';

  @override
  String get orderStatusReady => 'جاهز لعامل التوصيل';

  @override
  String get orderStatusShipped => 'تم الشحن';

  @override
  String get orderStatusOutForDelivery => 'مع عامل التوصيل';

  @override
  String get orderStatusDelivered => 'تم التوصيل';

  @override
  String get orderStatusCompleted => 'مكتمل';

  @override
  String get orderStatusDeliveryFailed => 'فشل التوصيل';

  @override
  String get orderStatusRefused => 'رفض العميل الطرد';

  @override
  String get orderStatusReturning => 'في طريق العودة للمتجر';

  @override
  String get orderStatusReturned => 'عاد إلى المتجر';

  @override
  String get stepPreparing => 'بدأ التجهيز';

  @override
  String get stepReady => 'جاهز لعامل التوصيل';

  @override
  String get stepShipped => 'خرج مع عامل التوصيل';

  @override
  String get stepOutForDelivery => 'في الطريق إلى العميل';

  @override
  String get stepDelivered => 'تم التوصيل والدفع';

  @override
  String get stepDeliveryFailed => 'لم يتم التوصيل';

  @override
  String get stepRefused => 'رفضه العميل';

  @override
  String get stepReturning => 'في طريق العودة للمتجر';

  @override
  String get stepReturned => 'أُعيد إلى المتجر';

  @override
  String get stepNoteTitle => 'ماذا حدث؟';

  @override
  String get stepNoteHint => 'السبب (مثلًا: لم يرد)';

  @override
  String get stepSubmit => 'حفظ';

  @override
  String get stepDone => 'تم الحفظ';

  @override
  String get deliverTitle => 'المبلغ النقدي المحصّل';

  @override
  String get deliverAmount => 'المبلغ المدفوع (DT)';

  @override
  String get collectedBySeller => 'استلمتُ المبلغ بنفسي';

  @override
  String get collectedByCourier => 'استلمه عامل التوصيل';

  @override
  String get returnTitle => 'عاد الطرد إلى المتجر';

  @override
  String get returnRestock => 'أعِد المنتجات إلى المخزون';

  @override
  String cashExpected(String amount) {
    return 'المبلغ المستحق نقدًا: $amount';
  }

  @override
  String cashCollectedBySeller(String amount) {
    return 'نقدًا: $amount، حصّلته بنفسك';
  }

  @override
  String cashCollectedByCourier(String amount) {
    return 'نقدًا: $amount، حصّله عامل التوصيل';
  }

  @override
  String get cashNotCollected => 'لم يُحصَّل أي مبلغ';

  @override
  String get settlementAwaiting => 'بانتظار المبلغ من عامل التوصيل';

  @override
  String get settlementSettled => 'تم استلام المبلغ';

  @override
  String get settleOrder => 'استلمتُ المبلغ';

  @override
  String get settleDone => 'تم الحفظ: تم استلام المبلغ';

  @override
  String get confirmReceipt => 'استلمتُ الطرد';

  @override
  String get receiptDone => 'شكرًا! اكتمل الطلب';

  @override
  String get orderHistory => 'سجل الطلب';

  @override
  String orderStatusNote(String note) {
    return 'ملاحظة: $note';
  }

  @override
  String get ruleInvalidCash => 'أدخل المبلغ المدفوع ومن استلمه';

  @override
  String get ordersSearchHint => 'ابحث: الاسم، الهاتف، FRP-…، #code';

  @override
  String get stageAll => 'الكل';

  @override
  String get stageToConfirm => 'بانتظار التأكيد';

  @override
  String get stageToPrepare => 'بانتظار التجهيز';

  @override
  String get stageOnTheWay => 'في الطريق';

  @override
  String get stageDelivered => 'تم التوصيل';

  @override
  String get stageClosed => 'مغلقة';

  @override
  String get periodAll => 'كل الفترات';

  @override
  String get periodToday => 'اليوم';

  @override
  String get periodWeek => '7 أيام';

  @override
  String get periodMonth => '30 يومًا';

  @override
  String get exportCsv => 'تصدير CSV';

  @override
  String get packingList => 'قائمة التجهيز';

  @override
  String packingListTitle(String date, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلبات',
      one: '1 طلب',
    );
    return 'قائمة التجهيز · $date · $_temp0';
  }

  @override
  String packingCash(String amount) {
    return 'نقدًا: $amount';
  }

  @override
  String packingNote(String note) {
    return 'ملاحظة: $note';
  }

  @override
  String get ordersNoMatch => 'لا توجد طلبات تطابق هذا الفلتر';

  @override
  String get sellerNote => 'ملاحظة داخلية (تظهر لك فقط)';

  @override
  String get sellerNoteAdd => 'أضف ملاحظة داخلية';

  @override
  String get sellerNoteSave => 'حفظ';

  @override
  String get sellerNoteSaved => 'تم حفظ الملاحظة';

  @override
  String get cancelLine => 'إزالة المنتج';

  @override
  String get cancelLineTitle => 'إزالة المنتج من الطلب؟';

  @override
  String get cancelLineNote =>
      'ينتقل المنتج إلى الزبون التالي في قائمة الانتظار، أو يعود إلى المخزون.';

  @override
  String get cancelLineDone => 'تمت إزالة المنتج';

  @override
  String get ruleLastLine => 'هذا آخر منتج: ألغِ الطلب بالكامل';

  @override
  String get shopFreeDeliveryFrom => 'توصيل مجاني ابتداءً من';

  @override
  String get shopFreeDeliveryFromHelp =>
      'إذا بلغ الطلب هذا المبلغ، يكون التوصيل مجانيًا. فارغ = أبدًا.';

  @override
  String get shopFreeDeliveryInvalid => 'مبلغ غير صحيح (من 1 إلى 10000 DT)';

  @override
  String get ruleInvalidShipment =>
      'اسم شركة الشحن أو رقم التتبع طويل جدًا، أو عدد الطرود ليس بين 1 و10';

  @override
  String get shipmentTitle => 'الشحن';

  @override
  String get shipmentNone => 'أضف شركة الشحن ورقم التتبع';

  @override
  String get shipmentCarrier => 'شركة التوصيل';

  @override
  String get shipmentTracking => 'رقم التتبع';

  @override
  String get shipmentPackages => 'عدد الطرود';

  @override
  String get shipmentSave => 'حفظ';

  @override
  String get shipmentSaved => 'تم حفظ الشحنة';

  @override
  String shipmentLine(String carrier, String tracking, int packages) {
    String _temp0 = intl.Intl.pluralLogic(
      packages,
      locale: localeName,
      other: '$packages طرود',
      one: '1 طرد',
    );
    return '$carrier · $tracking · $_temp0';
  }

  @override
  String get printLabel => 'ملصق PDF';

  @override
  String labelFrom(String shop) {
    return 'من: $shop';
  }

  @override
  String get labelTo => 'إلى:';

  @override
  String labelCod(String amount) {
    return 'الدفع عند الاستلام: $amount';
  }

  @override
  String labelPackage(int index, int count) {
    return 'طرد $index/$count';
  }

  @override
  String get cashTitle => 'الأموال';

  @override
  String get cashExpectedTotal => 'لم يُحصَّل بعد';

  @override
  String get cashAwaitingTotal => 'لدى عامل التوصيل';

  @override
  String get cashSettledTotal => 'تم الاستلام';

  @override
  String get cashAwaitingList => 'طلبات بانتظار المبلغ من عامل التوصيل';

  @override
  String get cashAwaitingEmpty => 'لا توجد مبالغ لدى عامل التوصيل';

  @override
  String get recordSettlement => 'سجّل المبلغ المستلم';

  @override
  String recordSettlementCount(int count, String amount) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلبات',
      one: '1 طلب',
    );
    return 'سجّل $_temp0 · $amount';
  }

  @override
  String get settlementReference => 'المرجع (تحويل، وصل…)';

  @override
  String settlementRecorded(String amount) {
    return 'تم الحفظ: استلمتَ $amount';
  }

  @override
  String get settlementsPast => 'المبالغ المستلمة';

  @override
  String settlementLine(int count, String date) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count طلبات',
      one: '1 طلب',
    );
    return '$_temp0 · $date';
  }

  @override
  String get orderUpdated => 'تم التحديث';

  @override
  String ordersUnseen(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تم تحديث $count طلبات',
      one: 'تم تحديث طلب واحد',
    );
    return '$_temp0';
  }

  @override
  String get orderTracking => 'تتبع الطلب';

  @override
  String get ruleRequestOpen => 'يوجد طلب قيد المعالجة لهذا الطلب';

  @override
  String get ruleReturnWindowClosed => 'انتهت مهلة الإبلاغ عن مشكلة';

  @override
  String get ruleInvalidRequest => 'صور كثيرة (5 كحد أقصى) أو مبلغ غير صالح';

  @override
  String get requestCancelOrder => 'أريد إلغاء الطلب';

  @override
  String get requestCancelLine => 'أريد إزالة منتج';

  @override
  String get requestReport => 'الإبلاغ عن مشكلة';

  @override
  String get requestTitle => 'طلب';

  @override
  String get requestKindCancelOrder => 'إلغاء الطلب';

  @override
  String get requestKindCancelLine => 'إزالة منتج';

  @override
  String get requestKindReport => 'مشكلة في الطلب';

  @override
  String get reasonChangedMind => 'غيّرتُ رأيي';

  @override
  String get reasonMistake => 'اشتريتُ عن طريق الخطأ';

  @override
  String get reasonTooSlow => 'تأخر كثيرًا';

  @override
  String get reasonDamaged => 'مكسور أو تالف';

  @override
  String get reasonMissing => 'منتج ناقص';

  @override
  String get reasonIncorrect => 'ليس المنتج الذي اشتريته';

  @override
  String get reasonNotAsDescribed => 'ليس كما ظهر في البث';

  @override
  String get reasonOther => 'سبب آخر';

  @override
  String get requestReason => 'لماذا؟';

  @override
  String get requestDetails => 'اشرح ما حدث';

  @override
  String get requestWhichProduct => 'أي منتج؟';

  @override
  String get requestAllProducts => 'الطلب بالكامل';

  @override
  String get requestWantsReturn => 'أريد إرجاع الطرد';

  @override
  String get requestAddPhoto => 'أضف صورة';

  @override
  String requestPhotos(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count صور',
      one: '1 صورة',
      zero: 'لا توجد صور',
    );
    return '$_temp0';
  }

  @override
  String get requestSend => 'إرسال';

  @override
  String get requestSent => 'تم إرسال الطلب إلى المتجر';

  @override
  String get requestStatusPending => 'بانتظار رد المتجر';

  @override
  String get requestStatusAccepted => 'قبِلها المتجر';

  @override
  String get requestStatusRefused => 'رفضها المتجر';

  @override
  String get requestStatusDisputed => 'قيد المراجعة لدى FripiLive';

  @override
  String get requestStatusResolved => 'مغلق';

  @override
  String get requestStatusWithdrawn => 'تم السحب';

  @override
  String requestSellerNote(String note) {
    return 'رد المتجر: $note';
  }

  @override
  String requestRefund(String amount) {
    return 'المبلغ المسترد: $amount';
  }

  @override
  String requestReportUntil(String date) {
    return 'يمكنك الإبلاغ عن مشكلة حتى $date';
  }

  @override
  String get requestWithdraw => 'اسحب الطلب';

  @override
  String get requestEscalate => 'اطلب مراجعة FripiLive';

  @override
  String get requestEscalated => 'تم إرسال الطلب إلى FripiLive';

  @override
  String get requestAccept => 'قبول';

  @override
  String get requestRefuse => 'رفض';

  @override
  String get requestRefuseHint => 'سبب الرفض؟ (3 أحرف على الأقل)';

  @override
  String get requestAcceptNote => 'رسالة إلى الزبون (اختياري)';

  @override
  String get requestAnswered => 'تم إرسال الرد';

  @override
  String get requestResolve => 'سجّل المبلغ المسترد';

  @override
  String get requestRefundAmount => 'المبلغ المسترد (DT، 0 إن لم يوجد)';

  @override
  String get requestResolved => 'تم الحفظ';

  @override
  String get requestMessages => 'الرسائل';

  @override
  String get requestMessageHint => 'اكتب رسالة…';

  @override
  String get requestNoMessages => 'لا توجد رسائل';

  @override
  String get requestBadge => 'طلب';

  @override
  String get stageRequests => 'الطلبات';

  @override
  String get shopReturnWindow => 'مدة الإرجاع (أيام)';

  @override
  String get shopReturnWindowHelp =>
      'عدد الأيام بعد التوصيل للإبلاغ عن مشكلة. 0 = لا إرجاع.';

  @override
  String get financeOpen => 'حساباتي';

  @override
  String get financeTitle => 'الحسابات';

  @override
  String get financeRangeToday => 'اليوم';

  @override
  String get financeRangeWeek => 'آخر 7 أيام';

  @override
  String get financeRangeMonth => 'هذا الشهر';

  @override
  String get financeRangeYear => 'هذه السنة';

  @override
  String get financeRangeAll => 'منذ البداية';

  @override
  String get financeAllLives => 'كل البثوث';

  @override
  String get financeLiveHint => 'عند اختيار بث واحد، لا تُحتسب المصاريف.';

  @override
  String financeOrderCount(int count) {
    return 'الطلبات: $count';
  }

  @override
  String get financeTotalValue => 'القيمة الإجمالية للطلبات';

  @override
  String get financeConfirmed => 'الطلبات المؤكدة';

  @override
  String get financeActive => 'قيد التنفيذ (تقديري)';

  @override
  String get financeDelivered => 'النقد المحصّل';

  @override
  String get financeCourier => 'منه ما حصّله عامل التوصيل';

  @override
  String get financeDeliveryCost => 'مصاريف التوصيل';

  @override
  String get financeOtherCost => 'مصاريف أخرى';

  @override
  String get financeDiscounts => 'الخصومات';

  @override
  String get financeRefunds => 'المبالغ المستردة للمشترين';

  @override
  String get financeCancelled => 'الطلبات الملغاة';

  @override
  String get financeRefused => 'مرفوضة عند التوصيل';

  @override
  String get financeReturned => 'قيد الإرجاع أو مُرجعة';

  @override
  String get financeNet => 'صافي الربح';

  @override
  String get financeStatsTitle => 'الإحصائيات';

  @override
  String get financeStepDay => 'حسب اليوم';

  @override
  String get financeStepWeek => 'حسب الأسبوع';

  @override
  String get financeStepMonth => 'حسب الشهر';

  @override
  String get financeStepYear => 'حسب السنة';

  @override
  String financeBucket(int count, String amount) {
    return 'الطلبات: $count · $amount';
  }

  @override
  String get financeExpensesTitle => 'المصاريف';

  @override
  String get financeExpensesEmpty => 'لم تُضف أي مصروف بعد.';

  @override
  String get financeAddExpense => 'أضف مصروفًا';

  @override
  String get expenseDelivery => 'التوصيل';

  @override
  String get expensePackaging => 'التغليف';

  @override
  String get expenseOther => 'أخرى';

  @override
  String get expenseCategory => 'الفئة';

  @override
  String get expenseAmount => 'المبلغ (DT)';

  @override
  String get expenseNote => 'ملاحظة (اختياري)';

  @override
  String expenseDate(String date) {
    return 'التاريخ: $date';
  }

  @override
  String get expenseSave => 'حفظ';

  @override
  String get expenseDelete => 'حذف المصروف';

  @override
  String get expenseAdded => 'تم تسجيل المصروف';

  @override
  String get expenseInvalid => 'أدخل مبلغًا صحيحًا';

  @override
  String get ruleAlreadySeller => 'أنت بائع بالفعل';

  @override
  String get ruleApplicationOpen => 'طلبك لا يزال قيد المراجعة';

  @override
  String get sellerApplyTile => 'كن بائعًا على FripiLive';

  @override
  String get sellerApplyTileHint => 'أرسل طلبك وسنرد عليك';

  @override
  String get sellerApplyTitle => 'طلب الانضمام كبائع';

  @override
  String get sellerApplyIntro =>
      'نراجع طلبك بأنفسنا. عند قبوله، يُفتح متجرك ويمكنك تقديم بث مباشر.';

  @override
  String get sellerApplyShopName => 'اسم المتجر';

  @override
  String get sellerApplyPhone => 'رقم الهاتف';

  @override
  String get sellerApplyGovernorate => 'الولاية';

  @override
  String get sellerApplyKindIndividual => 'شخص';

  @override
  String get sellerApplyKindCompany => 'شركة';

  @override
  String get sellerApplyBusinessName => 'اسم الشركة';

  @override
  String get sellerApplyRegistration => 'رقم التسجيل (RNE)';

  @override
  String get sellerApplyIdFront => 'صورة الوجه الأمامي لبطاقة التعريف';

  @override
  String get sellerApplyIdBack => 'صورة الوجه الخلفي للبطاقة';

  @override
  String get sellerApplySelfie => 'صورة سيلفي مع البطاقة (اختياري)';

  @override
  String get sellerApplyPrivacy =>
      'صور بطاقتك لا يراها إلا أنت وفريق FripiLive.';

  @override
  String get sellerApplySend => 'إرسال الطلب';

  @override
  String get sellerApplySent => 'تم استلام طلبك';

  @override
  String get sellerStatusPending => 'طلبك قيد المراجعة';

  @override
  String get sellerStatusApproved => 'مبروك! تم قبول طلبك، أنت الآن بائع';

  @override
  String get sellerStatusRefused => 'لم يتم قبول طلبك';

  @override
  String sellerStatusReason(String reason) {
    return 'السبب: $reason';
  }

  @override
  String get sellerApplyAgain => 'أعد إرسال الطلب';

  @override
  String get sellerVerified => 'بائع موثّق';

  @override
  String get sellerStartSelling => 'ابدأ البيع';

  @override
  String get summaryTitle => 'ملخص البث';

  @override
  String get summaryDuration => 'المدة';

  @override
  String get summaryPeakViewers => 'ذروة المشاهدين';

  @override
  String get summaryOrderValue => 'قيمة المبيعات';

  @override
  String get summaryDeliveryFees => 'رسوم التوصيل (تقديرية)';

  @override
  String get summaryRequests => 'طلبات «اشترِ الآن»';

  @override
  String get summaryConversion => 'مشاهدون اشتروا';

  @override
  String get summaryComments => 'التعليقات';

  @override
  String get summaryReactions => 'التفاعلات';

  @override
  String summarySold(int count) {
    return 'المُباع ($count)';
  }

  @override
  String summaryUnsold(int count) {
    return 'غير المُباع ($count)';
  }

  @override
  String get summaryAuctions => 'نتائج المزادات';

  @override
  String summaryAuctionWon(String amount, int bidders) {
    return '$amount · $bidders مزايدين';
  }

  @override
  String get summaryAuctionNoWinner => 'لم يشترِه أحد';

  @override
  String summaryBuyers(int count) {
    return 'المشترون ($count)';
  }

  @override
  String summaryBuyerLine(int count, String amount) {
    return '$count منتجات · $amount';
  }

  @override
  String get summaryPrepareOrders => 'جهّز الطلبات';

  @override
  String get summaryNothing => 'لم يُبع أي شيء في هذا البث.';

  @override
  String get analyticsOpen => 'إحصائياتي';

  @override
  String get analyticsTitle => 'الإحصائيات';

  @override
  String get analyticsSales => 'المبيعات';

  @override
  String analyticsPrevious(String amount) {
    return 'السابق: $amount';
  }

  @override
  String get analyticsOrders => 'الطلبات';

  @override
  String get analyticsCompleted => 'الطلبات المُسلّمة';

  @override
  String get analyticsProducts => 'المنتجات المُباعة';

  @override
  String get analyticsAverageOrder => 'متوسط الطلب';

  @override
  String get analyticsAverageAuction => 'متوسط سعر المزاد';

  @override
  String get analyticsConfirmation => 'نسبة التأكيد';

  @override
  String get analyticsDelivery => 'نسبة التوصيل الناجح';

  @override
  String get analyticsCancellation => 'نسبة الطلبات الملغاة';

  @override
  String get analyticsRefusal => 'نسبة الرفض عند الاستلام';

  @override
  String get analyticsReturn => 'نسبة الإرجاع';

  @override
  String get analyticsRepeat => 'مشترون عادوا للشراء';

  @override
  String get analyticsTopLives => 'أفضل البثوث';

  @override
  String get analyticsTopCategories => 'أفضل الفئات';

  @override
  String get analyticsEmpty => 'لا توجد طلبات في هذه الفترة بعد.';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notificationsTile => 'الإشعارات';

  @override
  String notificationsUnread(String count) {
    return '$count جديدة';
  }

  @override
  String get notificationsEmpty => 'لا توجد إشعارات حتى الآن';

  @override
  String get notificationPrefsTitle => 'ما الذي تريد تلقيه';

  @override
  String get notificationGroupLives => 'بث البائعين الذين تتابعهم';

  @override
  String get notificationGroupAuctions => 'المزادات (تجاوز مزايدتك، الفوز)';

  @override
  String get notificationGroupOrders => 'المشتريات والطلبات';

  @override
  String get notificationGroupSelling => 'البيع (مخزون منخفض، طلب البائع)';

  @override
  String get notificationPushNote =>
      'ستصل الإشعارات على الهاتف عندما يكون الخادم جاهزًا. حاليًا تجدها هنا.';

  @override
  String notifFollowedLive(String title) {
    return 'بدأ بث الآن: $title';
  }

  @override
  String notifLiveScheduled(String title, String when) {
    return 'بث جديد مُبرمج: $title ($when)';
  }

  @override
  String notifLiveReminder(String title) {
    return 'يبدأ البث بعد ساعة: $title';
  }

  @override
  String notifPurchaseConfirmed(String amount) {
    return 'مبروك! المنتج لك مقابل $amount';
  }

  @override
  String notifOutbid(String amount) {
    return 'تجاوز أحدهم مزايدتك: $amount';
  }

  @override
  String notifAuctionWon(String amount) {
    return 'فزت بالمزاد مقابل $amount';
  }

  @override
  String notifOrderUpdate(String number) {
    return 'تم تحديث الطلب $number';
  }

  @override
  String get notifRequestUpdate => 'يوجد جديد بخصوص طلبك';

  @override
  String notifLowStock(String title, String stock) {
    return 'مخزون منخفض: $title (بقي $stock)';
  }

  @override
  String get notifApplicationApproved => 'تم قبول طلب البائع، يمكنك بدء البيع';

  @override
  String get notifApplicationRefused => 'تم رفض طلب البائع، اطّلع على السبب';

  @override
  String get ruleLimitReached => 'تم بلوغ الحد. احذف شيئًا قبل الإضافة.';

  @override
  String get follow => 'متابعة';

  @override
  String get unfollow => 'تتابعه';

  @override
  String followerCount(String count) {
    return '$count متابع';
  }

  @override
  String get shareShop => 'مشاركة المتجر';

  @override
  String get shareLive => 'مشاركة البث';

  @override
  String shareShopText(String name, String link) {
    return 'اكتشف متجر $name على FripiLive: $link';
  }

  @override
  String shareLiveText(String title, String link) {
    return 'بث $title على FripiLive: $link';
  }

  @override
  String get bookmark => 'حفظ';

  @override
  String get unbookmark => 'محفوظ';

  @override
  String get followingLiveNow => 'مباشر الآن';

  @override
  String get followingUpcoming => 'القادمة';

  @override
  String get followingBookmarkedItems => 'المنتجات المحفوظة';

  @override
  String get followingBookmarkedLives => 'البثوث المحفوظة';

  @override
  String get followingSavedSearches => 'عمليات البحث المحفوظة';

  @override
  String get followingNothingYet =>
      'تابع البائعين واحفظ المنتجات والبثوث، وستظهر هنا.';

  @override
  String get saveSearch => 'حفظ البحث';

  @override
  String get saveSearchName => 'اسم البحث';

  @override
  String get saveSearchDone => 'تم الحفظ';

  @override
  String get deleteSavedSearch => 'حذف';

  @override
  String get ruleAlreadyReviewed => 'سبق أن قيّمت هذا الطلب';

  @override
  String get ruleInvalidReview =>
      'تحقّق: من 1 إلى 5 نجوم، و1000 حرف و3 صور كحد أقصى';

  @override
  String notifReviewReceived(String stars, String number) {
    return 'تقييم جديد $stars★ على الطلب $number';
  }

  @override
  String get reviewsTitle => 'التقييمات';

  @override
  String get reviewNone => 'لا توجد تقييمات بعد';

  @override
  String reviewAverage(String average, String count) {
    return '$average ($count تقييم)';
  }

  @override
  String reviewVerifiedBuyer(String name) {
    return '$name · شراء موثّق';
  }

  @override
  String reviewSellerReply(String reply) {
    return 'رد البائع: $reply';
  }

  @override
  String get reviewReply => 'رد';

  @override
  String get reviewReplyDone => 'تم إرسال الرد';

  @override
  String get reviewReport => 'إبلاغ';

  @override
  String get reviewReportDone => 'تم الإرسال إلى الفريق للمراجعة';

  @override
  String get reviewWrite => 'قيّم الطلب';

  @override
  String get reviewMine => 'تقييمك';

  @override
  String get reviewStars => 'النجوم (إلزامي)';

  @override
  String get reviewQuality => 'جودة المنتج';

  @override
  String get reviewCommunication => 'تعامل البائع';

  @override
  String get reviewPackaging => 'التغليف';

  @override
  String get reviewAccuracy => 'مطابق للوصف';

  @override
  String get reviewBody => 'اكتب رأيك (اختياري)';

  @override
  String get reviewSend => 'إرسال';

  @override
  String get reviewDone => 'شكرًا على تقييمك';

  @override
  String get homeCategories => 'الفئات';

  @override
  String get homePopularSellers => 'البائعون المشهورون';

  @override
  String get homeTrendingSellers => 'الأكثر رواجًا هذا الأسبوع';

  @override
  String get homeNewSellers => 'بائعون جدد';

  @override
  String get filterTitle => 'التصفية';

  @override
  String get filterGovernorate => 'ولاية البائع';

  @override
  String get filterAnyGovernorate => 'كل الولايات';

  @override
  String get filterRating => 'تقييم البائع';

  @override
  String get filterAny => 'الكل';

  @override
  String filterRatingAtLeast(String stars) {
    return '$stars+ ★';
  }

  @override
  String get filterFormat => 'طريقة البيع';

  @override
  String get filterMinPrice => 'السعر من (DT)';

  @override
  String get filterMaxPrice => 'السعر إلى (DT)';

  @override
  String get filterClear => 'مسح الكل';

  @override
  String get filterApply => 'اعرض';

  @override
  String get discoveryProducts => 'المنتجات';

  @override
  String get filterRemove => 'أزل التصفية';

  @override
  String get reasonFollowed => 'بائع تتابعه';

  @override
  String get reasonInterest => 'مثل المنتجات التي تحبها';

  @override
  String get reasonSimilar => 'مثل البائعين الذين تتابعهم';

  @override
  String get reasonNewSeller => 'بائع جديد';

  @override
  String get performanceTitle => 'ترتيبك في التطبيق';

  @override
  String performanceScore(String score) {
    return '$score / 100';
  }

  @override
  String get performanceHint =>
      'يعتمد على التقييمات والتوصيل والإلغاءات والشكاوى والمتابعين خلال آخر 90 يومًا.';

  @override
  String get performanceRating => 'التقييم';

  @override
  String get performanceRatingFew => 'ليس بعد (يلزم 3 تقييمات)';

  @override
  String get performanceDelivery => 'التوصيلات الناجحة';

  @override
  String get performanceCancels => 'إلغاءاتك';

  @override
  String get performanceComplaints => 'الشكاوى المقبولة';

  @override
  String get performanceFollowers => 'المتابعون';

  @override
  String get ruleBlocked => 'لا يمكن الإرسال: هناك حظر بينكما';

  @override
  String get ruleInvalidMessage => 'يجب أن تكون الرسالة بين 1 و1000 حرف';

  @override
  String get messagesTitle => 'الرسائل';

  @override
  String get messagesEmpty => 'لا توجد محادثات';

  @override
  String messagesUnread(String count) {
    return '$count جديدة';
  }

  @override
  String get messageHint => 'اكتب رسالة...';

  @override
  String get messageSend => 'إرسال';

  @override
  String get messageSeller => 'إرسال رسالة';

  @override
  String get messageBuyer => 'راسل المشتري';

  @override
  String get messageAttachItem => 'أضف منتجًا';

  @override
  String get messagePickItem => 'اختر منتجًا';

  @override
  String messageAboutOrder(String number) {
    return 'بخصوص الطلب #$number';
  }

  @override
  String get messageBlock => 'حظر';

  @override
  String get messageUnblock => 'إلغاء الحظر';

  @override
  String get messageBlockedBanner => 'لقد حظرت هذا الشخص. لا يمكنه مراسلتك.';

  @override
  String get messageReport => 'إبلاغ';

  @override
  String get messageReportDone => 'تم استلام البلاغ، شكرًا';

  @override
  String get messageNoReply =>
      'يمكن للبائع الرد عليك فقط إذا بدأت المحادثة أو كان بينكما طلب';

  @override
  String get notificationGroupMessages => 'الرسائل';

  @override
  String notifMessage(String name, String preview) {
    return '$name: $preview';
  }

  @override
  String get ruleInvalidFlashSale => 'يجب أن يكون التخفيض والكمية والمدة صحيحة';

  @override
  String get ruleFlashSaleRunning => 'يوجد عرض فلاش جارٍ بالفعل في هذا البث';

  @override
  String get flashSaleStart => 'ابدأ عرض فلاش';

  @override
  String get flashKindPercent => 'نسبة مئوية';

  @override
  String get flashKindAmount => 'مبلغ (DT)';

  @override
  String get flashValuePercent => 'نسبة التخفيض (%)';

  @override
  String get flashValueAmount => 'قيمة التخفيض (DT)';

  @override
  String get flashQuantity => 'الكمية بهذا السعر';

  @override
  String get flashDuration => 'المدة';

  @override
  String flashMinutes(int count) {
    return '$count د';
  }

  @override
  String flashPreview(String price) {
    return 'السعر الجديد: $price';
  }

  @override
  String get flashSaleGo => 'ابدأ';

  @override
  String get flashSaleEnd => 'أوقف';

  @override
  String flashSaleTitle(String title) {
    return 'فلاش: $title';
  }

  @override
  String flashLeft(int count) {
    return 'تبقّى $count بهذا السعر';
  }

  @override
  String flashOff(int percent) {
    return '-$percent%';
  }

  @override
  String get ruleInvalidCoupon => 'الرمز أو التخفيض أو المدة غير صحيح';

  @override
  String get ruleCouponCodeTaken => 'لديك هذا الرمز بالفعل';

  @override
  String get ruleCouponNotValid => 'هذا الرمز غير صالح أو منتهي الصلاحية';

  @override
  String get ruleCouponMinimum => 'الطلب أقل من الحد الأدنى لهذا الرمز';

  @override
  String get ruleCouponUsedUp => 'لم يعد بالإمكان استخدام هذا الرمز';

  @override
  String get ruleCouponFollowersOnly => 'هذا الرمز لمتابعي المتجر فقط';

  @override
  String get couponsTitle => 'رموز الخصم';

  @override
  String get couponsEmpty => 'ليس لديك رموز خصم. أنشئ رمزًا لعملائك.';

  @override
  String get couponNew => 'رمز جديد';

  @override
  String get couponCodeLabel => 'الرمز (من 3 إلى 20 حرفًا أو رقمًا)';

  @override
  String get couponMinLabel => 'الحد الأدنى للطلب (DT، اختياري)';

  @override
  String get couponMaxUsesLabel => 'عدد مرات الاستخدام الإجمالي (اختياري)';

  @override
  String get couponDaysLabel => 'صالح لمدة';

  @override
  String couponDays(int count) {
    return '$count يوم';
  }

  @override
  String get couponOnce => 'مرة واحدة لكل عميل';

  @override
  String get couponFollowers => 'لمتابعيّ فقط';

  @override
  String get couponCreate => 'أنشئ الرمز';

  @override
  String couponUses(int count) {
    return 'الاستخدامات: $count';
  }

  @override
  String couponUsesOf(int count, int max) {
    return 'الاستخدامات: $count/$max';
  }

  @override
  String couponExpires(String date) {
    return 'ينتهي في $date';
  }

  @override
  String get couponOff => 'منتهي أو متوقف';

  @override
  String couponMinShort(String amount) {
    return 'الحد الأدنى $amount';
  }

  @override
  String get couponFollowersShort => 'للمتابعين فقط';

  @override
  String get checkoutCouponLabel => 'رمز الخصم';

  @override
  String get checkoutCouponApply => 'طبّق';

  @override
  String get checkoutCouponRemove => 'أزل الرمز';

  @override
  String orderDiscount(String code) {
    return 'خصم ($code)';
  }

  @override
  String get ruleInvalidOffer =>
      'يجب أن يكون السعر نصف سعر المنتج على الأقل وأقل منه';

  @override
  String get ruleOfferClosed => 'انتهى هذا العرض أو تم الرد عليه';

  @override
  String get ruleOfferAlreadyOpen => 'لديك عرض بالفعل على هذا المنتج';

  @override
  String get offerMake => 'اقترح سعرك';

  @override
  String offerRegular(String price) {
    return 'سعره: $price';
  }

  @override
  String offerRange(String min, String price) {
    return 'من $min إلى أقل من $price';
  }

  @override
  String offerTheirs(String amount) {
    return 'عرضه: $amount';
  }

  @override
  String get offerAmountLabel => 'السعر (DT)';

  @override
  String get offerSend => 'أرسل';

  @override
  String get offerSent => 'تم إرسال العرض إلى البائع';

  @override
  String offerPending(String amount) {
    return 'عرض $amount · في انتظار البائع';
  }

  @override
  String offerCountered(String amount) {
    return 'البائع يقترح عليك $amount';
  }

  @override
  String get offerWithdraw => 'اسحب';

  @override
  String get offerAccept => 'اقبل';

  @override
  String get offerReject => 'ارفض';

  @override
  String get offerCounter => 'اقترح سعرًا آخر';

  @override
  String get offerCounterTitle => 'سعر آخر';

  @override
  String offerAccepted(String amount) {
    return 'تم الاتفاق! المنتج محجوز بـ $amount';
  }

  @override
  String get sellerOffersTab => 'العروض';

  @override
  String get sellerOffersEmpty => 'لا توجد عروض';

  @override
  String sellerOfferLine(String name, String amount, String price) {
    return '$name يقترح $amount (السعر $price)';
  }

  @override
  String sellerOfferCountered(String name, String amount) {
    return '$name: اقترحت $amount، في انتظار رده';
  }

  @override
  String notifOfferReceived(String amount, String title) {
    return 'عرض جديد $amount على $title';
  }

  @override
  String notifOfferCountered(String amount, String title) {
    return 'البائع يقترح عليك $amount مقابل $title';
  }

  @override
  String notifOfferAccepted(String title, String amount) {
    return 'تم قبول العرض: $title بـ $amount';
  }

  @override
  String notifOfferRejected(String title) {
    return 'تم رفض العرض: $title';
  }

  @override
  String get ruleCouponReturningOnly =>
      'هذا الرمز فقط لمن لديهم طلب مكتمل مع المتجر';

  @override
  String get ruleInvalidLoyalty => 'تحقق من العدد والتخفيض والمدة';

  @override
  String get couponReturning => 'للعملاء العائدين فقط';

  @override
  String get couponReturningShort => 'عملاء دائمون';

  @override
  String get loyaltyTitle => 'النقاط والشارات';

  @override
  String loyaltyPoints(int count) {
    return '$count نقطة';
  }

  @override
  String loyaltyNext(int missing, String badge) {
    return 'تبقّى $missing نقطة لشارة $badge';
  }

  @override
  String get loyaltyNotMoney =>
      'النقاط هدايا فقط: لا تُستبدل بالمال ولا تُحوَّل لأحد.';

  @override
  String get loyaltyRewards => 'رموز الهدايا';

  @override
  String get loyaltyRewardUsed => 'مُستخدَم';

  @override
  String get loyaltyHistory => 'سجل النقاط';

  @override
  String get loyaltyEmpty =>
      'ليس لديك أي نقطة. كل دينار تدفعه في طلب مكتمل = 1 نقطة.';

  @override
  String loyaltyEarned(String shop) {
    return 'طلب من $shop';
  }

  @override
  String get loyaltyReversed => 'تم إرجاع الطلب';

  @override
  String get badgeFirstOrder => 'أول طلب';

  @override
  String get badgeBronze => 'برونزي';

  @override
  String get badgeSilver => 'فضي';

  @override
  String get badgeGold => 'ذهبي';

  @override
  String get sellerLoyaltyTitle => 'الولاء';

  @override
  String loyaltyReturningBuyers(int returning, int total) {
    return 'عاد $returning من أصل $total عميل';
  }

  @override
  String loyaltyReturningOrders(int returning, int total) {
    return '$returning من أصل $total طلب من عملاء عائدين';
  }

  @override
  String get loyaltyProgramTitle => 'برنامج الولاء';

  @override
  String get loyaltyProgramHelp =>
      'كلما أكمل العميل عددًا من الطلبات معك، يحصل على رمز هدية خاص به.';

  @override
  String get loyaltyActive => 'البرنامج مفعّل';

  @override
  String get loyaltyOrdersLabel => 'مكافأة كل X طلبات';

  @override
  String get loyaltySaved => 'تم الحفظ';

  @override
  String notifLoyaltyReward(String shop, String code) {
    return 'هدية من $shop: الرمز $code';
  }

  @override
  String get ruleMuted => 'كتمك البائع لفترة، لا يمكنك الكتابة الآن';

  @override
  String get ruleBlockedWord => 'تعليقك يحتوي على كلمة محظورة';

  @override
  String get ruleInvalidBlockedWord => 'كلمة واحدة، من 2 إلى 30 حرفًا';

  @override
  String get ruleInvalidMute => 'اختر 5 أو 15 أو 60 دقيقة';

  @override
  String get ruleVerifiedBuyersOnly =>
      'هذا البث فقط للعملاء الذين استلموا طلبًا من قبل';

  @override
  String get ruleInvalidPoll =>
      'سؤال و2 إلى 4 إجابات (40 حرفًا كحد أقصى لكل إجابة)';

  @override
  String get rulePollOpen => 'يوجد استطلاع مفتوح، أغلقه أولًا';

  @override
  String get rulePollClosed => 'تم إغلاق الاستطلاع';

  @override
  String get audienceTab => 'الجمهور';

  @override
  String viewersTitle(int count) {
    return 'المشاهدون ($count)';
  }

  @override
  String get viewersEmpty => 'لم يدخل أحد بعد';

  @override
  String get viewerVerified => 'موثّق';

  @override
  String viewerMutedUntil(String time) {
    return 'مكتوم حتى $time';
  }

  @override
  String muteFor(int minutes) {
    return 'اكتم $minutes دقيقة';
  }

  @override
  String get unmuteViewer => 'إلغاء الكتم';

  @override
  String get blockViewer => 'حظر';

  @override
  String get viewerBlockedDone => 'تم الحظر: لا يمكنه الكتابة أو الشراء';

  @override
  String get verifiedOnlyTitle => 'الشراء للعملاء الموثّقين فقط';

  @override
  String get verifiedOnlySubtitle => 'من استلموا طلبًا من قبل';

  @override
  String get blockedWordsButton => 'الكلمات المحظورة';

  @override
  String get blockedWordsTitle => 'الكلمات المحظورة في الدردشة';

  @override
  String get blockedWordHint => 'كلمة';

  @override
  String get blockedWordAdd => 'أضف';

  @override
  String get blockedWordsEmpty => 'لا توجد كلمات';

  @override
  String get newPollButton => 'استطلاع جديد';

  @override
  String get pollQuestionLabel => 'السؤال';

  @override
  String pollOptionLabel(int n) {
    return 'الإجابة $n';
  }

  @override
  String get pollAddOption => 'أضف إجابة';

  @override
  String get pollStart => 'أرسل';

  @override
  String get pollClose => 'أغلق';

  @override
  String pollVotes(int count) {
    return 'الأصوات: $count';
  }

  @override
  String get pollClosedLabel => 'مغلق';

  @override
  String get chatFilterAll => 'الكل';

  @override
  String get chatFilterQuestions => 'الأسئلة';

  @override
  String get chatFilterBuyers => 'المشترون';

  @override
  String get hideMessage => 'إخفاء';

  @override
  String get showMessage => 'إظهار';

  @override
  String get hiddenLabel => 'مخفي';

  @override
  String mutedNotice(String time) {
    return 'كتمك البائع حتى $time';
  }

  @override
  String get verifiedOnlyNotice =>
      'الشراء فقط للعملاء الذين استلموا طلبًا من قبل';

  @override
  String get statsTitle => 'إحصائيات البث';

  @override
  String get openLiveStats => 'الإحصائيات';

  @override
  String get statsViewers => 'يشاهدون الآن';

  @override
  String get statsDuration => 'المدة';

  @override
  String get statsProducts => 'المنتجات المباعة';

  @override
  String get statsActiveOrders => 'طلبات قيد التنفيذ';

  @override
  String get statsGross => 'قيمة الطلبات (تقديرية)';

  @override
  String get statsAuction => 'من المزادات (تقديري)';

  @override
  String get statsFixed => 'من الشراء الفوري (تقديري)';

  @override
  String get statsNewFollowers => 'متابعون جدد';

  @override
  String get statsShares => 'المشاركات';

  @override
  String get statsTopBuyers => 'أفضل العملاء';

  @override
  String get statsBidders => 'يزايدون الآن';

  @override
  String get statsStock => 'المخزون المتبقي';

  @override
  String get analyticsTopProducts => 'أفضل المنتجات';

  @override
  String get analyticsConversion => 'نسبة المشاهدين الذين اشتروا';

  @override
  String get analyticsNewFollowers => 'متابعون جدد';

  @override
  String liveConversionShort(String percent) {
    return '$percent اشتروا';
  }

  @override
  String get ruleReservationLimit =>
      'لديك منتجات كثيرة غير مؤكدة. أكّد طلباتك أولًا';

  @override
  String get ruleAccountRestricted => 'حسابك ممنوع من الشراء حاليًا';

  @override
  String get ruleTooManyRequests =>
      'محاولات كثيرة في وقت واحد، انتظر قليلًا وأعد المحاولة';

  @override
  String get ruleInvalidAppeal => 'اكتب من 10 إلى 500 حرف';

  @override
  String get ruleAppealOpen => 'لديك طلب لم يتم الرد عليه بعد';

  @override
  String get trustTile => 'حسابي ومشترياتي';

  @override
  String trustReservations(int open, int limit) {
    return '$open/$limit منتجات بانتظار التأكيد';
  }

  @override
  String get trustGood => 'حسابك سليم';

  @override
  String get trustRestricted =>
      'حسابك محدود: يمكنك حجز عدد قليل فقط من المنتجات قبل التأكيد';

  @override
  String get trustBlocked => 'حسابك ممنوع من الشراء والمزايدة والعروض';

  @override
  String trustUntil(String date) {
    return 'حتى $date';
  }

  @override
  String get trustWhy =>
      'يُطبَّق الحد عند رفض طرد أو عدم تأكيد طلب. أكّد طلباتك واستلم طرودك لاستعادة حدّك.';

  @override
  String get trustAppeal => 'هل ترى خطأ؟ أرسل طلبًا';

  @override
  String get trustAppealHint => 'أخبرنا لماذا تريد مراجعة الحد';

  @override
  String get trustAppealSend => 'أرسل';

  @override
  String get trustAppealOpen => 'وصل طلبك، سنراجعه في أقرب وقت';

  @override
  String get trustAppealAnswered => 'رددنا على طلبك';

  @override
  String get ruleInvalidAutoBid => 'يجب أن يكون الحد الأقصى بين 0 و100 000 DT';

  @override
  String get autoBidOpen => 'مزايدة تلقائية';

  @override
  String get autoBidTitle => 'المزايدة التلقائية';

  @override
  String get autoBidHelp =>
      'نزايد عنك خطوة بخطوة حتى حدّك الأقصى. لا أحد يرى حدّك الأقصى.';

  @override
  String get autoBidMax => 'أقصى سعر (DT)';

  @override
  String get autoBidSave => 'احفظ';

  @override
  String autoBidMine(String amount) {
    return 'تلقائي حتى $amount';
  }

  @override
  String get autoBidCancel => 'ألغِ المزايدة التلقائية';

  @override
  String get autoBidSaved => 'تم حفظ المزايدة التلقائية';

  @override
  String get autoBidTag => 'تلقائي';

  @override
  String get rulePreBiddingOff =>
      'لم يفتح البائع المزايدة قبل البث لهذا المنتج';

  @override
  String get preBidOpen => 'مزايدة مسبقة';

  @override
  String get preBidTitle => 'المزايدة قبل البث';

  @override
  String get preBidHelp =>
      'حدّد أقصى سعر تريد الدخول به. عند بدء المزاد، نزايد عنك خطوة بخطوة حتى حدّك الأقصى. لا أحد يرى حدّك الأقصى.';

  @override
  String preBidMine(String amount) {
    return 'مزايدة مسبقة: حتى $amount';
  }

  @override
  String get preBidSaved => 'تم حفظ مزايدتك';

  @override
  String get preBidCancel => 'ألغِ المزايدة';

  @override
  String get preBidToggle => 'المزايدة قبل البث';

  @override
  String preBidCount(int count) {
    return '$count مزايدين';
  }

  @override
  String get openCamera => 'الكاميرا من هذا الهاتف';

  @override
  String get openCameraHelp => 'هذا الهاتف ينقل البث';

  @override
  String get openControls => 'جهاز التحكم';

  @override
  String get openControlsHelp =>
      'هاتف ثانٍ: التثبيت والمزايدات والطلبات، بدون كاميرا';

  @override
  String get controlsBanner => 'جهاز التحكم · الكاميرا على هاتف آخر';

  @override
  String get liveOrdersTab => 'الطلبات';

  @override
  String get liveOrdersEmpty => 'لا توجد طلبات في هذا البث بعد';

  @override
  String checkoutJoinsPackage(String number) {
    return 'يُشحن مع $number في طرد واحد: توصيل مجاني';
  }

  @override
  String orderDeliveryInPackage(String number) {
    return 'التوصيل (مع $number)';
  }

  @override
  String packageWith(String number) {
    return 'طرد مع $number';
  }

  @override
  String get techCheck => 'اختبار قبل البث';

  @override
  String get checkTitle => 'اختبار قبل البث';

  @override
  String get checkFrontCamera => 'الكاميرا الأمامية';

  @override
  String get checkBackCamera => 'الكاميرا الخلفية';

  @override
  String get checkCamera => 'الكاميرا';

  @override
  String get checkMic => 'الميكروفون';

  @override
  String get checkNetwork => 'الاتصال';

  @override
  String get checkProducts => 'المنتجات';

  @override
  String get checkProductsHelp => 'أضف منتجات إلى البث أو أكمل معلوماتها';

  @override
  String checkQuality(String preset) {
    return 'الجودة: $preset';
  }

  @override
  String get checkWeakNetwork =>
      'اتصال ضعيف: قد يتوقف البث. اقترب من الواي فاي أو غيّر مكانك.';

  @override
  String get checkNoNetwork => 'لا يوجد اتصال: لا يمكنك بدء البث.';

  @override
  String get checkAgain => 'أعد الاختبار';

  @override
  String get checkChecking => 'جارٍ الاختبار';

  @override
  String get checkOk => 'جيد';

  @override
  String get checkWarning => 'تنبيه';

  @override
  String get checkFailed => 'لا يعمل';

  @override
  String get checkNoPreview => 'لا توجد معاينة للكاميرا';

  @override
  String get rehearsalButton => 'تجربة';

  @override
  String get rehearsalTitle => 'تجربة خاصة';

  @override
  String get rehearsalBanner =>
      'تجربة خاصة: لا أحد يراك، والبيع تجريبي فقط. لن يُنشأ أي طلب.';

  @override
  String get rehearsalBuy => 'عميل تجريبي يشتري';

  @override
  String get rehearsalPin => 'ثبّت';

  @override
  String get rehearsalStartAuction => 'مزاد تجريبي';

  @override
  String get rehearsalBid => 'عميل تجريبي يزايد';

  @override
  String get rehearsalClose => 'أغلق';

  @override
  String get rehearsalNoBid => 'لا مزايدات بعد';

  @override
  String rehearsalLeader(String buyer) {
    return 'في الصدارة: $buyer';
  }

  @override
  String rehearsalSoldTo(String buyer) {
    return 'بيع إلى $buyer';
  }

  @override
  String get rehearsalUnsold => 'لم يُبع';

  @override
  String rehearsalBuyer(int n) {
    return 'عميل تجريبي $n';
  }

  @override
  String rehearsalSales(int count) {
    return '$count مبيعات تجريبية';
  }

  @override
  String get rehearsalEnd => 'أنهِ التجربة';

  @override
  String get liveRepeatWeekly => 'كل أسبوع';

  @override
  String get liveRepeatWeeklyHelp =>
      'عند انتهاء البث، يُجدوَل البث التالي تلقائيًا بعد أسبوع، بالمنتجات المتبقية.';

  @override
  String get liveWeekly => 'كل أسبوع';

  @override
  String get liveCancelStopsSeries =>
      'الإلغاء يوقف البث الأسبوعي. لتخطي أسبوع، غيّر الموعد بدلًا من ذلك.';

  @override
  String interestedCount(int count) {
    return '$count مهتمين (في المفضلة)';
  }

  @override
  String get webSellersOnly =>
      'هذا الموقع مخصص للبائعين فقط. للشراء، افتح تطبيق FripiLive على هاتفك.';

  @override
  String get webGoLiveFromPhone =>
      'ابدأ البث من هاتفك. يمكنك إدارته من هنا عند بدئه.';

  @override
  String get shopDeliveryDays => 'مدة التوصيل';

  @override
  String get shopDeliveryDaysHelp =>
      'كم يومًا يستغرق الطلب عادةً للوصول إلى العميل. يظهر في المتجر وفي البث.';

  @override
  String get shopDeliveryDaysUnset => 'غير محدد';

  @override
  String deliveryDaysShort(int count) {
    return '$count يوم';
  }

  @override
  String shopDeliveryTime(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أيام',
      one: 'يوم واحد',
    );
    return 'يصل عادةً خلال $_temp0';
  }

  @override
  String get buyChatHint => 'اسأل المتجر عن المنتج…';

  @override
  String liveWinnerBought(String code) {
    return 'اشترى $code!';
  }

  @override
  String get liveWinnerAuction => 'ربح المزاد!';

  @override
  String liveLeading(String name) {
    return '$name في الصدارة!';
  }

  @override
  String get liveSoundOn => 'شغّل الصوت';

  @override
  String get liveSoundOff => 'اكتم الصوت';

  @override
  String get liveSettings => 'الإعدادات';

  @override
  String get liveShareLabel => 'مشاركة';

  @override
  String get liveWalletLabel => 'طلبي';

  @override
  String get liveShopLabel => 'المتجر';

  @override
  String get liveWalletTitle => 'طلبي في هذا البث';

  @override
  String get liveWalletEmpty =>
      'لم تشترِ شيئًا في هذا البث بعد. كل منتج تشتريه يُضاف إلى الطلب.';

  @override
  String get liveWalletCash => 'الدفع نقدًا عند الاستلام، لا دفع في التطبيق.';

  @override
  String get liveMyOrders => 'كل طلباتي';

  @override
  String get liveHideChat => 'أخفِ التعليقات';

  @override
  String get liveShowChat => 'أظهر التعليقات';

  @override
  String get liveLeave => 'اخرج من البث';

  @override
  String get liveMaxBid => 'الحد الأقصى';

  @override
  String liveBuyAction(String price) {
    return 'اشترِ الآن · $price';
  }

  @override
  String liveStockLeft(int count) {
    return 'بقي $count';
  }

  @override
  String get liveDeliveryExtra => '+ التوصيل';

  @override
  String get liveLike => 'أعجبني';

  @override
  String get liveMyBidTitle => 'مزايدتك';

  @override
  String get liveWatchToWin => 'شاهد واربح';

  @override
  String get liveGiveaway => 'سحب على هدية';

  @override
  String liveGiveawayEntries(int count) {
    return '$count مشاركين';
  }

  @override
  String liveViewers(int count) {
    return '$count يشاهدون';
  }

  @override
  String get ruleAccountFrozen =>
      'حسابك مجمّد حتى المراجعة: المتجر والبث والطلبات والرسائل معلّقة';

  @override
  String get accountSecurityTile => 'أمان الحساب';

  @override
  String get accountSecurityFrozenShort => 'مجمّد حتى المراجعة';

  @override
  String get accountSecurityTitle => 'أمان الحساب';

  @override
  String get accountSecurityGoogle =>
      'حسابك مرتبط بـGoogle، وليس لديك كلمة مرور في FripiLive. إذا نسيتها أو سُرق حسابك أو غيّرت هاتفك: استرجع حساب Google وسجّل الدخول من جديد، ستجد كل شيء كما هو.';

  @override
  String get signOutOthers => 'سجّل الخروج من الهواتف الأخرى';

  @override
  String get signOutOthersHelp =>
      'يغلق FripiLive على كل هاتف أو متصفح آخر، ويبقى هذا الجهاز متصلًا.';

  @override
  String get signOutOthersConfirm => 'تسجيل خروجك من كل الهواتف الأخرى؟';

  @override
  String get signOutOthersYes => 'نعم، سجّل الخروج';

  @override
  String get signOutOthersDone => 'تم تسجيل خروجك من الهواتف الأخرى.';

  @override
  String get reportHacked => 'تم اختراق حسابي';

  @override
  String get reportHackedHelp =>
      'نجمّد المتجر والبث والطلبات حتى نراجع حسابك بأنفسنا.';

  @override
  String get reportHackedTitle => 'هل تم اختراق حسابك؟';

  @override
  String get reportHackedBody =>
      'عند الإرسال:\n• يتوقف البث الجاري\n• يتم تجميد المتجر والطلبات المفتوحة والرسائل\n• نسجّل خروجك من كل الهواتف الأخرى\nثم نراجع حسابك بأنفسنا ونعيده إليك.';

  @override
  String get reportHackedGoogleFirst =>
      'قبل كل شيء، أمّن حساب Google الخاص بك (غيّر كلمة المرور).';

  @override
  String get reportHackedNote => 'ماذا حدث؟ (اختياري)';

  @override
  String get reportHackedSend => 'جمّد حسابي';

  @override
  String get reportHackedDone => 'تم تجميد حسابك. سنراجعه ونعيده إليك.';

  @override
  String accountFrozenBanner(String date) {
    return 'حسابك مجمّد منذ $date. المتجر والبث والطلبات المفتوحة والرسائل معلّقة حتى نراجعه بأنفسنا.';
  }

  @override
  String get accountReleasedNote => 'راجعنا حسابك وعاد للعمل.';

  @override
  String notifBuyRequest(
    String name,
    String code,
    String title,
    String amount,
  ) {
    return '$name يريد شراء $code $title بـ$amount';
  }

  @override
  String notifBuyRequestBackup(
    String name,
    String code,
    String title,
    String amount,
    String position,
  ) {
    return '$name يريد شراء $code $title بـ$amount (في الانتظار، رقم $position)';
  }

  @override
  String notifBuyerPhone(String phone) {
    return 'الهاتف: $phone';
  }

  @override
  String get notifBuyerNoPhone => 'لم يضع رقمًا';

  @override
  String get openChat => 'افتح المحادثة';

  @override
  String get chatWithBuyer => 'تحدّث مع العميل';

  @override
  String get talkToSeller => 'تحدّث مع البائع';

  @override
  String get orderSentTitle => 'تم إرسال طلبك';

  @override
  String get orderSentBody =>
      'أرسلنا إلى البائع اسمك وعنوانك ورقمك وما تريد شراءه. يمكنك التحدث معه الآن.';

  @override
  String get orderSentLater => 'لاحقًا';

  @override
  String orderMessageIntro(String number) {
    return 'مرحبًا، أكّدت الطلب $number.';
  }

  @override
  String orderMessageName(String name) {
    return 'الاسم: $name';
  }

  @override
  String orderMessageAddress(String address) {
    return 'العنوان: $address';
  }

  @override
  String orderMessagePhone(String phone) {
    return 'الهاتف: $phone';
  }

  @override
  String get orderMessageWants => 'أريد شراء:';

  @override
  String orderMessageLine(String code, String title, String price) {
    return '- القطعة رمز $code ($title) بـ$price';
  }

  @override
  String orderMessageMore(String count) {
    return '- و$count قطع أخرى';
  }

  @override
  String orderMessageTotal(String total) {
    return 'المجموع: $total مع التوصيل';
  }

  @override
  String get buyNowPrivacyNote =>
      'عند الضغط على «اشترِ الآن»، يرى البائع اسمك ورقم هاتفك.';

  @override
  String buyerJoinLine(String price) {
    return 'انضم إلى الانتظار · $price';
  }

  @override
  String get buyerJoinLineHint =>
      'كل القطع محجوزة. إذا لم يؤكّد أحدهم، تصبح لك.';

  @override
  String get buyerHolding => 'أكمل طلبك';

  @override
  String get buyerWaiting => 'أنت في الانتظار، انتظر دورك';

  @override
  String get buyerSoldOut => 'نفدت الكمية';

  @override
  String buyerPreBid(String price) {
    return 'مزايدة مسبقة · من $price';
  }

  @override
  String buyerPreBidMine(String price) {
    return 'مزايدتك: $price · غيّر';
  }

  @override
  String get buyerAuctionSoon => 'لم يبدأ المزاد بعد';

  @override
  String get buyerAuctionOver => 'انتهى المزاد، انتظر القطعة التالية';

  @override
  String get buyerGiveaway => 'سحب على هدية: شاهد ويمكنك أن تربح';

  @override
  String get buyerVerifiedOnly =>
      'الشراء هنا متاح فقط للعملاء الذين استلموا طلبًا من قبل';

  @override
  String get chipFixedPrice => 'سعر ثابت';

  @override
  String get chipAuction => 'مزاد';

  @override
  String get chipAuctionNow => 'مزاد الآن';

  @override
  String get chipAuctionOver => 'انتهى المزاد';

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
  String get navLive => 'بث مباشر';

  @override
  String get marketMenu => 'القائمة';

  @override
  String get marketOptions => 'خيارات';

  @override
  String get marketShortcuts => 'اختصارات';

  @override
  String get marketSell => 'بيع';

  @override
  String get marketDiscover => 'اكتشف';

  @override
  String get marketLocal => 'محلي';

  @override
  String get marketMore => 'المزيد';

  @override
  String get marketBadgeNew => 'إعلان جديد';

  @override
  String get marketBadgeNearby => 'قريب منك';

  @override
  String get marketEmpty => 'لا توجد منتجات هنا بعد';

  @override
  String get marketPickGovernorate => 'اختر الولاية';

  @override
  String get productTitle => 'المنتج';

  @override
  String get productGone => 'لم يعد هذا المنتج متوفرًا';

  @override
  String get productOnlyInLive => 'الشراء متاح فقط أثناء البث المباشر للبائع';

  @override
  String productDeliveryTo(String governorate, String fee) {
    return 'التوصيل إلى $governorate: $fee';
  }

  @override
  String get productDeliveryFree => 'توصيل مجاني';

  @override
  String get profileFollowing => 'المتابَعون';

  @override
  String get profileFollowingEmpty => 'لا تتابع أي بائع بعد';

  @override
  String get profileSaved => 'المحفوظات';

  @override
  String get productProposePrice => 'اقترح سعرًا';

  @override
  String offerCardTitle(String title) {
    return 'عرض سعر على $title';
  }

  @override
  String offerCardAmount(String amount) {
    return 'السعر المقترح: $amount';
  }

  @override
  String get offerCardWaiting => 'في انتظار الرد';

  @override
  String get offerCardExpired => 'انتهت صلاحية العرض';

  @override
  String get offerCardRejected => 'تم رفض العرض';

  @override
  String get offerCardWithdrawn => 'تم سحب العرض';

  @override
  String get offerFinishOrder => 'أكمل الطلب';

  @override
  String get ordersOutsideLive => 'خارج البث';

  @override
  String checkoutPriceChanged(String total) {
    return 'تغيّر السعر، المجموع الجديد $total. إذا كان مناسبًا لك، أكّد الطلب.';
  }

  @override
  String get directFlashSale => 'هذا المنتج الآن في عرض فلاش في البث';

  @override
  String get directOpenLive => 'شاهد البث';

  @override
  String get rulePriceChanged => 'تغيّر السعر، راجع السعر الجديد وأعد المحاولة';

  @override
  String get ruleAlreadyOrdered =>
      'لديك طلب على هذا المنتج، انتظر تأكيد البائع';

  @override
  String itemStockChanged(String stock) {
    return 'تغيّرت الكمية: أصبحت $stock. تحقق منها ثم احفظ من جديد.';
  }

  @override
  String priceFrom(String price) {
    return 'ابتداءً من $price';
  }

  @override
  String get forYouTitle => 'لك أنت';

  @override
  String get forYouHint => 'حسب ما تبحث عنه وما تفتحه';

  @override
  String get clearHistoryTile => 'امسح عمليات البحث وما فتحته';

  @override
  String get clearHistoryHint => 'يُستعمل لاختيار «لك أنت»';

  @override
  String get clearHistoryConfirm => 'مسح الكل؟ ستبدأ «لك أنت» من جديد.';

  @override
  String get clearHistoryDone => 'تم المسح';

  @override
  String get miniShopSellTile => 'اعرض شيئًا للبيع';

  @override
  String get miniShopTitle => 'متجري الصغير';

  @override
  String get miniShopEmpty => 'لم تعرض أي شيء للبيع بعد';

  @override
  String get miniShopLimit => 'يمكنك عرض 5 أشياء كحد أقصى';

  @override
  String get miniShopCategoryRequired => 'يجب أن تختار فئة';

  @override
  String miniShopOnSale(String count, String max) {
    return '$count/$max معروضة للبيع';
  }

  @override
  String get loginDevAdmin => 'الدخول كمشرف (تجربة)';

  @override
  String scoreBuyer(String points) {
    return 'نقاط المشتري: $points';
  }

  @override
  String scoreSeller(String points) {
    return 'نقاط البائع: $points';
  }

  @override
  String moneyBought(String amount) {
    return 'اشترى بـ $amount';
  }

  @override
  String moneySold(String amount) {
    return 'باع بـ $amount';
  }

  @override
  String get sellerClosedBadge => 'المتجر مغلق';

  @override
  String get ruleSellerClosed => 'المتجر مغلق: لا بث ولا بيع ولا طلبات جديدة';

  @override
  String get reportSeller => 'الإبلاغ عن البائع';

  @override
  String get reportSellerAlready =>
      'لقد أبلغت عن هذا البائع، والفريق يراجع البلاغ';

  @override
  String get reportSellerNote => 'ماذا حدث؟ (اختياري)';

  @override
  String get reportReasonWrongProduct => 'منتج خاطئ';

  @override
  String get reportReasonAbusive => 'كلام مسيء';

  @override
  String get reportReasonNeverDelivered => 'الطلب لم يصل';

  @override
  String get reportReasonHarassment => 'مضايقة';

  @override
  String get adminTitle => 'الإدارة';

  @override
  String get adminForbidden => 'للمشرف فقط';

  @override
  String get adminSearchHint => 'ابحث عن شخص...';

  @override
  String get adminFilterBuyers => 'مشترون';

  @override
  String get adminFilterSellers => 'بائعون';

  @override
  String get adminFilterClosed => 'مغلقون';

  @override
  String get adminNobody => 'لم نجد أحدا';

  @override
  String adminOpenReports(int count) {
    return 'بلاغات: $count';
  }

  @override
  String adminReports(int open, int total) {
    return 'البلاغات ($open مفتوحة من $total)';
  }

  @override
  String get adminOrdersBought => 'طلبات الشراء';

  @override
  String get adminOrdersSold => 'طلبات البيع';

  @override
  String get adminLedgerOrder => 'طلب';

  @override
  String get adminLedgerRating => 'تقييم';

  @override
  String get adminLedgerInfo => 'لا يغيّر النتيجة';

  @override
  String get adminAssign => 'إضافة نقاط أو خصمها';

  @override
  String adminPointsField(int max) {
    return 'عدد النقاط (1 إلى $max)';
  }

  @override
  String get adminReason => 'السبب';

  @override
  String get adminClose => 'إغلاق المتجر';

  @override
  String get adminCloseConfirm =>
      'لن يتمكن البائع من البث أو عرض منتجات أو تلقي طلبات جديدة. البث الجاري يتوقف. الطلبات المفتوحة تستمر بشكل عادي.';

  @override
  String get adminReopen => 'إعادة فتح المتجر';

  @override
  String get adminReopenConfirm =>
      'سيتمكن البائع من البث والبيع كما في السابق.';
}
