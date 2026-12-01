// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'لواج لايف';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get signIn => 'دخول';

  @override
  String get voyageurHomeTitle => 'فضاء المسافر';

  @override
  String get chauffeurHomeTitle => 'فضاء السائق';

  @override
  String get agentHomeTitle => 'فضاء عون المحطة';

  @override
  String get adminHomeTitle => 'الإدارة';

  @override
  String get changeLanguage => 'تغيير اللغة';

  @override
  String get genericError => 'حدث خطأ. يرجى المحاولة مرة أخرى.';

  @override
  String get loginFailed => 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get fieldRequired => 'هذا الحقل إجباري.';

  @override
  String get emailInvalid => 'عنوان البريد الإلكتروني غير صالح.';

  @override
  String get loginEmailNotConfirmed => 'عنوان البريد الإلكتروني غير مؤكَّد.';

  @override
  String get loginTooManyAttempts =>
      'محاولات كثيرة جدًا، أعد المحاولة بعد قليل.';

  @override
  String get loginNetworkError => 'لا يوجد اتصال بالإنترنت.';

  @override
  String get createAccount => 'إنشاء حساب';

  @override
  String get noAccountCreateOne => 'ليس لديك حساب؟ أنشئ حسابًا';

  @override
  String get staffAccountNote =>
      'السائقون وأعوان المحطات: يُنشئ المسؤول حسابكم.';

  @override
  String get alreadyHaveAccount => 'لديك حساب؟ سجّل الدخول';

  @override
  String get firstName => 'الاسم';

  @override
  String get lastName => 'اللقب';

  @override
  String get phone => 'الهاتف';

  @override
  String get phoneHint => 'مثال: 98 123 456';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get phoneInvalid => 'رقم غير صالح: 8 أرقام، و‎+216 اختياري.';

  @override
  String passwordTooShort(int min) {
    return '$min أحرف على الأقل.';
  }

  @override
  String get passwordsDontMatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get signUpEmailExists => 'يوجد حساب بهذا البريد الإلكتروني.';

  @override
  String signUpWeakPassword(int min) {
    return 'كلمة المرور ضعيفة جدًا ($min أحرف على الأقل).';
  }

  @override
  String get signUpTooManyAttempts =>
      'محاولات كثيرة جدًا، أعد المحاولة لاحقًا.';

  @override
  String get checkEmailTitle => 'تحقّق من بريدك الإلكتروني';

  @override
  String get checkEmailSentTo => 'أرسلنا رابط تأكيد إلى:';

  @override
  String get checkEmailNextStep =>
      'افتح هذا الرابط لتفعيل حسابك، ثم سجّل الدخول.';

  @override
  String get backToLogin => 'العودة إلى تسجيل الدخول';

  @override
  String get chauffeurNoLouage =>
      'لا يوجد لواج مرتبط بحسابك، اتصل بعون المحطة.';

  @override
  String louageCapacite(int capacite) {
    String _temp0 = intl.Intl.pluralLogic(
      capacite,
      locale: localeName,
      other: '$capacite مقعدًا',
      few: '$capacite مقاعد',
      two: 'مقعدان',
      one: 'مقعد واحد',
    );
    return 'السعة: $_temp0';
  }

  @override
  String chauffeurInQueue(String station, String ville) {
    return 'أنت في الطابور: $station ← $ville';
  }

  @override
  String get scanStationQr => 'امسح رمز QR الخاص بالمحطة';

  @override
  String get scannerHint => 'ضع رمز QR الخاص بالمحطة داخل الإطار.';

  @override
  String get torchOn => 'تشغيل المصباح';

  @override
  String get torchOff => 'إطفاء المصباح';

  @override
  String get cameraPermissionDenied =>
      'اسمح بالوصول إلى الكاميرا لمسح رمز QR الخاص بالمحطة.';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get cameraUnavailable => 'تعذّر استعمال الكاميرا على هذا الجهاز.';

  @override
  String get chooseLine => 'اختر خطّك';

  @override
  String get noActiveLine => 'لا يوجد خط نشط في هذه المحطة.';

  @override
  String tarifDt(String tarif) {
    return '$tarif د.ت';
  }

  @override
  String joinQueueConfirm(String station, String ville) {
    return 'الانضمام إلى طابور $station ← $ville؟';
  }

  @override
  String get cancel => 'إلغاء';

  @override
  String get joinQueue => 'انضمام';

  @override
  String get joinedQueue => 'انضممت إلى الطابور.';

  @override
  String get fileErrAccesRefuse => 'يمكن للسائقين فقط الانضمام إلى الطابور.';

  @override
  String get fileErrAucunLouage => 'لا يوجد لواج نشط مرتبط بحسابك.';

  @override
  String get fileErrQrInvalide =>
      'رمز QR غير معروف. امسح رمز QR الخاص بالمحطة.';

  @override
  String get fileErrDejaEnFile => 'لواجك موجود بالفعل في طابور.';

  @override
  String get fileErrReservationDejaEnCours => 'لديك حجز قيد الانتظار بالفعل.';

  @override
  String get fileErrLouagePasEnTete =>
      'لا يمكن الحجز إلا في اللواج الذي في مقدمة الطابور.';

  @override
  String get fileErrLouagePasComplet => 'يجب أن يكون اللواج ممتلئًا للانطلاق.';

  @override
  String get fileErrReservationEnAttente => 'توجد حجوزات لم يتم مسحها بعد.';

  @override
  String fileErrReservationEnAttenteJusqua(DateTime heure) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return 'يوجد حجز لم يتم مسحه بعد. ينتهي على الساعة ⁦$heureString⁩.';
  }

  @override
  String get fileErrPlacesSousReservations =>
      'غير ممكن: عدد المقاعد أقل من عدد الحجوزات.';

  @override
  String get comingSoon => 'ستتوفر الميزات في المراحل القادمة.';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get profileErrorGeneric =>
      'تعذّر تحميل ملفك الشخصي. أعد المحاولة أو اتصل بالمسؤول.';

  @override
  String get profileErrorNetwork =>
      'تعذّر تحميل ملفك الشخصي. تحقّق من اتصالك بالإنترنت.';

  @override
  String get configMissing =>
      'إعدادات Supabase مفقودة. شغّل التطبيق باستعمال ‎--dart-define-from-file=config/env.json (راجع README).';

  @override
  String seatsOccupiedA11y(int occupied, int capacity) {
    return 'المقاعد المشغولة: $occupied من $capacity';
  }

  @override
  String get statusEnAttente => 'في الانتظار';

  @override
  String get statusEnRemplissage => 'قيد التعبئة';

  @override
  String get statusPresqueComplet => 'شبه ممتلئ';

  @override
  String get statusComplet => 'ممتلئ';

  @override
  String get statusParti => 'انطلق';

  @override
  String get statusRetire => 'سُحب';

  @override
  String get reservationEnAttente => 'في الانتظار';

  @override
  String get reservationConfirmee => 'مؤكَّد';

  @override
  String get reservationAnnulee => 'ملغى';

  @override
  String get reservationExpiree => 'منتهي الصلاحية';

  @override
  String get queueHead => 'في رأس الطابور';

  @override
  String queueRankA11y(int rank) {
    return 'الرتبة $rank';
  }

  @override
  String get etaLabel => 'الانطلاق المتوقع';

  @override
  String get fareLabel => 'التعريفة';

  @override
  String get liveNow => 'مباشر';

  @override
  String liveUpdatedSecondsAgo(int seconds) {
    return 'آخر تحديث منذ $seconds ث';
  }

  @override
  String liveUpdatedMinutesAgo(int minutes) {
    return 'آخر تحديث منذ $minutes د';
  }

  @override
  String get liveOffline => 'غير متصل';

  @override
  String get loading => 'جارٍ التحميل…';

  @override
  String get seatStepperRemove => 'إزالة مقعد';

  @override
  String get seatStepperAdd => 'إضافة مقعد';

  @override
  String seatStepperValueA11y(int value) {
    return 'المقاعد: $value';
  }

  @override
  String get galleryTitle => 'معرض المكوّنات';

  @override
  String get gallerySubtitle => 'لواج أبيض';

  @override
  String get galleryOpen => 'فتح المعرض';

  @override
  String get galleryDarkMode => 'الوضع الداكن';

  @override
  String get galleryArabic => 'العربية (من اليمين لليسار)';

  @override
  String get galleryReduceMotion => 'بدون حركة';

  @override
  String get galleryConnected => 'متصل';

  @override
  String get galleryLoading => 'تحميل';

  @override
  String get galleryButtons => 'الأزرار';

  @override
  String get gallerySeats => 'المقاعد';

  @override
  String get galleryChips => 'الحالات';

  @override
  String get galleryCards => 'بطاقات اللواج';

  @override
  String get galleryBanners => 'الشرائط';

  @override
  String get galleryFields => 'الحقول';

  @override
  String get galleryStepper => 'عدّاد السائق';

  @override
  String get galleryStatusView => 'شاشة الحالة';

  @override
  String get gallerySkeleton => 'تحميل (هيكل)';

  @override
  String get galleryTypography => 'الخطوط';

  @override
  String get galleryAppBar => 'شريط التطبيق';

  @override
  String get galleryLive => 'الوقت الحقيقي';

  @override
  String get galleryPrimary => 'رئيسي';

  @override
  String get gallerySecondary => 'ثانوي';

  @override
  String get galleryOutline => 'محدَّد';

  @override
  String get galleryText => 'نص';

  @override
  String get galleryDestructive => 'حذف';

  @override
  String get galleryDriver => 'بدء الانطلاق';

  @override
  String get galleryRoute => 'باب سعدون ← سوسة';

  @override
  String get galleryEta => '≈ 10 د';

  @override
  String get galleryBannerOffline =>
      'لا يوجد اتصال. قد تكون المقاعد المعروضة قديمة.';

  @override
  String get galleryBannerError => 'تعذّر تحديث الطابور.';

  @override
  String get galleryBannerWarn => 'بقي مقعدان فقط في هذا اللواج.';

  @override
  String get galleryBannerOk => 'تم تأكيد الحجز.';

  @override
  String get galleryStatusTitle => 'لا يوجد لواج في الطابور';

  @override
  String get galleryStatusMessage =>
      'ستظهر اللواجات هنا بمجرد انضمام سائق إلى الطابور.';

  @override
  String get splashTagline => 'اللواج مباشرةً';

  @override
  String get otherLanguageName => 'Français';

  @override
  String get loginSubtitle => 'تابع لواجك مباشرةً.';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get forgotPasswordInfo =>
      'لإعادة تعيين كلمة المرور، اتصل بعون المحطة أو بالمشرف.';

  @override
  String get signingIn => 'جارٍ الدخول…';

  @override
  String get noAccountYet => 'ليس لديك حساب؟';

  @override
  String get createTravelerAccount => 'أنشئ حساب مسافر';

  @override
  String get loginOfflineBanner =>
      'لا يوجد اتصال بالإنترنت. يمكنك الدخول عند عودة الشبكة.';

  @override
  String get loginFieldCheckCredentials =>
      'تحقّق من البريد الإلكتروني وكلمة المرور.';

  @override
  String get loginFieldEmailNotConfirmed =>
      'افتح الرابط الذي وصلك بالبريد لتأكيد هذا العنوان.';

  @override
  String get createMyAccount => 'إنشاء حسابي';

  @override
  String get alreadyHaveAccountQuestion => 'لديك حساب؟';

  @override
  String get back => 'رجوع';

  @override
  String get profileErrorTitle => 'الملف الشخصي غير موجود';

  @override
  String get changePasswordTitle => 'كلمة مرور جديدة';

  @override
  String signedInAs(String email) {
    return 'متصل باسم $email';
  }

  @override
  String get changePasswordTempBanner =>
      'أُنشئ حسابك بكلمة مرور مؤقتة. اختر كلمة مرور جديدة للمتابعة.';

  @override
  String get newPasswordLabel => 'كلمة المرور الجديدة';

  @override
  String get confirmShort => 'تأكيد';

  @override
  String ruleMinLength(int min) {
    return '$min أحرف على الأقل';
  }

  @override
  String get ruleDigit => 'رقم واحد على الأقل';

  @override
  String get ruleMatch => 'كلمتا المرور متطابقتان';

  @override
  String ruleMetA11y(String rule) {
    return '$rule: مستوفى';
  }

  @override
  String ruleNotMetA11y(String rule) {
    return '$rule: غير مستوفى';
  }

  @override
  String get saveAndContinue => 'حفظ ومتابعة';

  @override
  String get saving => 'جارٍ الحفظ…';

  @override
  String get changePwdErrWeak => 'كلمة المرور ضعيفة أو شائعة جدًا. اختر غيرها.';

  @override
  String get changePwdErrSame =>
      'يجب أن تختلف كلمة المرور الجديدة عن كلمة المرور المؤقتة.';

  @override
  String get changePwdErrSession =>
      'انتهت جلستك. سجّل الدخول من جديد ثم أعد المحاولة.';

  @override
  String ligneLabel(String depart, String arrivee) {
    return '$depart ← $arrivee';
  }

  @override
  String get statusHorsFile => 'خارج الطابور';

  @override
  String chauffeurGreeting(String prenom) {
    return 'مرحبًا $prenom';
  }

  @override
  String get chauffeurGreetingNoName => 'مرحبًا';

  @override
  String get myLouage => 'لواجي';

  @override
  String louagePlaces(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مقعدًا',
      few: '$count مقاعد',
      two: 'مقعدان',
      one: 'مقعد واحد',
    );
    return '$_temp0';
  }

  @override
  String get arrivedAtStation => 'وصلت إلى المحطة؟';

  @override
  String get arrivedAtStationHint =>
      'امسح رمز QR المعروض عند الشبّاك للانضمام إلى الطابور.';

  @override
  String get joinTheQueue => 'الانضمام إلى الطابور';

  @override
  String get myDepartures => 'رحلاتي';

  @override
  String get chauffeurOfflineBanner =>
      'لا يوجد اتصال. قد تكون الأرقام المعروضة قديمة.';

  @override
  String get close => 'إغلاق';

  @override
  String get enterCode => 'إدخال الرمز';

  @override
  String get enterCodeTitle => 'رمز المحطة';

  @override
  String get enterCodeHint => 'الرمز المطبوع تحت رمز QR';

  @override
  String get validate => 'تأكيد';

  @override
  String stationRecognized(String nom) {
    return 'تم التعرّف على محطة $nom';
  }

  @override
  String louagesAhead(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count لواجًا أمامك',
      few: '$count لواجات أمامك',
      two: 'لواجان أمامك',
      one: 'لواج واحد أمامك',
      zero: 'لا يوجد لواج أمامك',
    );
    return '$_temp0';
  }

  @override
  String get enterQueue => 'دخول الطابور';

  @override
  String get scanAnother => 'مسح رمز آخر';

  @override
  String get queueYourPlace => 'مكانك في الطابور';

  @override
  String queueRankOrdinal(int rank) {
    return '$rank';
  }

  @override
  String yourLouage(String plaque) {
    return 'لواجك: $plaque';
  }

  @override
  String get queueTitle => 'الطابور';

  @override
  String get queueYou => 'أنت';

  @override
  String get queueStayNear =>
      'ابقَ قرب لواجك. سيرنّ الهاتف عندما تصل إلى رأس الطابور.';

  @override
  String get leaveQueue => 'مغادرة الطابور';

  @override
  String get leaveQueueConfirmTitle => 'مغادرة الطابور؟';

  @override
  String leaveQueueConfirmBody(String plaque) {
    return 'سيفقد $plaque مكانه في الطابور.';
  }

  @override
  String get headAlertTitle => 'حان دورك!';

  @override
  String headAlertBody(String ligne) {
    return 'لواجك في رأس طابور $ligne.';
  }

  @override
  String get headAlertChannel => 'رأس الطابور';

  @override
  String headOfQueueSubtitle(String plaque) {
    return '$plaque · في رأس الطابور';
  }

  @override
  String seatsFree(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مقعدًا شاغرًا',
      few: '$count مقاعد شاغرة',
      two: 'مقعدان شاغران',
      one: 'مقعد شاغر واحد',
      zero: 'لا توجد مقاعد شاغرة',
    );
    return '$_temp0';
  }

  @override
  String reservationsToScan(int count, DateTime heure) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حجزًا للمسح',
      few: '$count حجوزات للمسح',
      two: 'حجزان للمسح',
      one: 'حجز واحد للمسح',
    );
    return '$_temp0 · ينتهي على الساعة ⁦$heureString⁩';
  }

  @override
  String get scanReservation => 'مسح حجز';

  @override
  String get retireTitle => 'سُحب اللواج من الطابور';

  @override
  String retireMessage(
    String station,
    String plaque,
    String ligne,
    DateTime heure,
  ) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return 'قام عون محطة $station بسحب $plaque من طابور $ligne على الساعة ⁦$heureString⁩.';
  }

  @override
  String retireMessageNoTime(String station, String plaque, String ligne) {
    return 'قام عون محطة $station بسحب $plaque من طابور $ligne.';
  }

  @override
  String get retireTalkToAgent => 'تحدّث مع العون عند الشبّاك.';

  @override
  String get joinAQueue => 'الانضمام إلى طابور';

  @override
  String get backToHome => 'العودة إلى الرئيسية';

  @override
  String get comingSoonTitle => 'قريبًا';

  @override
  String get fileErrLouageComplet => 'اللواج ممتلئ بالفعل.';

  @override
  String get statusQuitte => 'غادر الطابور';

  @override
  String get leftQueue => 'غادرت الطابور.';

  @override
  String get fileErrQuitterImpossibleEnTete =>
      'لواجك في رأس الطابور ولا يمكنه مغادرته الآن. تحدّث مع العون.';

  @override
  String get fileErrPassageDejaTermine => 'لواجك لم يعد في هذا الطابور.';

  @override
  String get navAccueil => 'الرئيسية';

  @override
  String get navReservations => 'الحجوزات';

  @override
  String get navProfil => 'حسابي';

  @override
  String get notifications => 'الإشعارات';

  @override
  String voyageurGreeting(String prenom) {
    return 'مرحبًا $prenom';
  }

  @override
  String get voyageurGreetingNoName => 'مرحبًا';

  @override
  String get searchFrom => 'من';

  @override
  String get searchTo => 'إلى';

  @override
  String get searchToAll => 'كل الوجهات';

  @override
  String get searchSwap => 'تبديل الانطلاق والوصول';

  @override
  String get chooseStation => 'اختر محطة';

  @override
  String get chooseDestination => 'اختر وجهة';

  @override
  String get seeDepartures => 'عرض الانطلاقات';

  @override
  String get myLines => 'خطوطي';

  @override
  String get myLinesEmpty => 'ستظهر هنا الخطوط التي تتابعها، مباشرة.';

  @override
  String seatsLeftChip(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مقعدًا متبقيًا',
      few: '$count مقاعد متبقية',
      two: 'مقعدان متبقيان',
      one: 'مقعد واحد متبقٍّ',
    );
    return '$_temp0';
  }

  @override
  String get noLouageInQueue => 'لا يوجد لواج في الطابور';

  @override
  String departuresTitle(String station) {
    return 'الانطلاقات · $station';
  }

  @override
  String departuresSummary(int count, String ville) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count خطًا من $ville.',
      few: '$count خطوط من $ville.',
      two: 'خطان من $ville.',
      one: 'خط واحد من $ville.',
    );
    return '$_temp0 وحده اللواج في رأس الطابور يمتلئ.';
  }

  @override
  String get departuresEmptyTitle => 'لا توجد خطوط';

  @override
  String get departuresEmptyMessage =>
      'لا يوجد حاليًا خط نشط من هذه المحطة نحو هذه الوجهة.';

  @override
  String estimatedDepartureAt(DateTime heure) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return 'الانطلاق المتوقع ⁦$heureString⁩';
  }

  @override
  String get estimatedDepartureUnknown => 'الانطلاق المتوقع ⁦—⁩';

  @override
  String moreInQueue(int count) {
    return '⁦+$count⁩ في الطابور';
  }

  @override
  String etaTime(DateTime heure) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return '$heureString';
  }

  @override
  String etaIn(int minutes) {
    return 'بعد ~⁦$minutes⁩ دق';
  }

  @override
  String get etaImminent => 'انطلاق وشيك';

  @override
  String get etaNoData => 'لا توجد بيانات كافية بعد';

  @override
  String get freeSeatsLabel => 'مقاعد شاغرة';

  @override
  String get nextInQueue => 'التالي في الطابور';

  @override
  String get nextInQueueEmpty => 'لا يوجد لواج آخر في الانتظار.';

  @override
  String get queueEmptyMessage =>
      'ستظهر اللواجات هنا بمجرد انضمام سائق إلى الطابور.';

  @override
  String reserveSeat(String tarif) {
    return 'احجز مقعدًا · ⁦$tarif⁩';
  }

  @override
  String get reserveDisabledComplet =>
      'هذا اللواج ممتلئ. يتقدّم اللواج التالي إلى رأس الطابور فور انطلاقه.';

  @override
  String get reserveDisabledNoHead => 'لا يوجد لواج يمتلئ على هذا الخط حاليًا.';

  @override
  String get reserveDisabledOffline =>
      'لا يوجد اتصال: يمكنك الحجز فور عودة الشبكة.';

  @override
  String get reserveTitle => 'حجز مقعد';

  @override
  String get lineNotFound => 'هذا الخط لم يعد نشطًا.';

  @override
  String get voyageurOfflineBanner =>
      'لا يوجد اتصال. قد تكون المقاعد المعروضة قديمة.';

  @override
  String get languageLabel => 'اللغة';

  @override
  String villeNom(String ville) {
    String _temp0 = intl.Intl.selectLogic(ville, {
      'Tunis': 'تونس',
      'Sousse': 'سوسة',
      'Sfax': 'صفاقس',
      'Nabeul': 'نابل',
      'Bizerte': 'بنزرت',
      'Monastir': 'المنستير',
      'Mahdia': 'المهدية',
      'Kairouan': 'القيروان',
      'Gafsa': 'قفصة',
      'other': '$ville',
    });
    return '$_temp0';
  }

  @override
  String get fileErrReservationImpossible => 'لا يمكن الحجز في هذا اللواج.';

  @override
  String get fileErrReservationIntrouvable => 'الحجز غير موجود.';

  @override
  String get fileErrAnnulationImpossible => 'لم يعد بالإمكان إلغاء هذا الحجز.';

  @override
  String get rowLouage => 'اللواج';

  @override
  String get rowPlacesOccupees => 'المقاعد المشغولة';

  @override
  String get rowPlacesReservees => 'المقاعد المحجوزة';

  @override
  String get rowAPayer => 'المبلغ للدفع للسائق';

  @override
  String get ticketPlaces => 'المقاعد';

  @override
  String get ticketAPayer => 'للدفع';

  @override
  String reservationHoldInfo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes دقيقة',
      few: '$minutes دقائق',
      two: 'دقيقتين',
      one: 'دقيقة واحدة',
    );
    return 'يُحتفظ بمقعدك لمدة $_temp0. بعد هذه المدة دون مسح الرمز، ينتهي الحجز ويُحرَّر المقعد.';
  }

  @override
  String get reservationHoldInfoNoN =>
      'يُحتفظ بمقعدك لبضع دقائق. بعد هذه المدة دون مسح الرمز، ينتهي الحجز ويُحرَّر المقعد.';

  @override
  String get reservationRules =>
      'الدفع نقدًا للسائق عند الصعود. حجز واحد في كل مرة.';

  @override
  String get confirmReservation => 'تأكيد الحجز';

  @override
  String get myTicket => 'تذكرتي';

  @override
  String expiresIn(String time) {
    return 'ينتهي بعد ⁦$time⁩';
  }

  @override
  String get showToDriver => 'أظهر هذا الرمز للسائق';

  @override
  String get qrA11y => 'رمز QR لحجزك';

  @override
  String get cancelReservation => 'إلغاء الحجز';

  @override
  String get cancelSheetTitle => 'إلغاء الحجز؟';

  @override
  String get cancelSheetBody =>
      'يُحرَّر مقعدك فورًا لمسافر آخر. دون أي غرامة: يمكنك الحجز من جديد إن بقيت مقاعد.';

  @override
  String get keepMySeat => 'الاحتفاظ بمقعدي';

  @override
  String get reservationConfirmedBanner => 'أكّد السائق حجزك. رحلة سعيدة!';

  @override
  String get ticketOfflineBanner =>
      'لا يوجد اتصال: التذكرة محفوظة على الهاتف وتبقى صالحة.';

  @override
  String get reservationExpiredTitle => 'انتهى الحجز';

  @override
  String get reservationCancelledTitle => 'أُلغي الحجز';

  @override
  String reservationExpiredAt(DateTime heure) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return 'لم يُمسح رمز مقعدك قبل ⁦$heureString⁩، فتم تحريره.';
  }

  @override
  String reservationCancelledAt(DateTime heure) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return 'أُلغي الحجز على الساعة ⁦$heureString⁩ وتم تحرير المقعد.';
  }

  @override
  String get sameLouageStillOpen => 'لا تزال في هذا اللواج مقاعد شاغرة';

  @override
  String get bookAgain => 'احجز من جديد';

  @override
  String get sectionEnCours => 'الجاري';

  @override
  String get sectionPassees => 'السابقة';

  @override
  String get showTicket => 'عرض التذكرة';

  @override
  String get reservationsEmptyTitle => 'لا توجد حجوزات';

  @override
  String get reservationsEmptyMessage =>
      'احجز مقعدًا من طابور أحد الخطوط: سيظهر هنا مع تذكرته.';

  @override
  String get searchTrip => 'البحث عن رحلة';

  @override
  String pastReservationMeta(DateTime date, DateTime heure, String tarif) {
    final intl.DateFormat dateDateFormat = intl.DateFormat.MMMd(localeName);
    final String dateString = dateDateFormat.format(date);
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return '$dateString · ⁦$heureString⁩ · ⁦$tarif⁩';
  }

  @override
  String activeReservationMeta(String plaque, String eta, String tarif) {
    return '$plaque · ⁦$eta⁩ · ⁦$tarif⁩';
  }

  @override
  String get scanResaHint => 'ضع رمز QR الخاص بتذكرة المسافر داخل الإطار.';

  @override
  String get scanResaValidee => 'تم تأكيد الحجز';

  @override
  String get scanResaVoyageur => 'المسافر';

  @override
  String get scanResaPlaces => 'المقاعد';

  @override
  String get scanResaAEncaisser => 'المبلغ المطلوب';

  @override
  String scanResaDejaComptee(int occupees, int capacite) {
    return 'المقعد محسوب مسبقًا: يبقى اللواج ⁦$occupees/$capacite⁩.';
  }

  @override
  String get backToLouage => 'العودة إلى اللواج';

  @override
  String get scanAnotherReservation => 'مسح حجز آخر';

  @override
  String voyageurNom(String prenom, String initiale) {
    return '$prenom $initiale.';
  }

  @override
  String get voyageurSansNom => 'مسافر';

  @override
  String get fileErrQrReservationInvalide =>
      'رمز QR هذا ليس تذكرة Louage Live.';

  @override
  String get fileErrReservationAutreLouage => 'هذا الحجز خاص بلواج آخر.';

  @override
  String get fileErrReservationDejaScannee => 'تم مسح هذا الحجز من قبل.';

  @override
  String get fileErrReservationExpiree =>
      'انتهت صلاحية هذا الحجز: لم يعد صالحًا.';

  @override
  String get fileErrReservationAnnulee => 'ألغى المسافر هذا الحجز.';

  @override
  String get departResaScannees => 'الحجوزات الممسوحة';

  @override
  String get departAucuneReservation => 'لا يوجد';

  @override
  String get departPassagers => 'الركاب';

  @override
  String departPassagersValeur(int passagers, String montant) {
    return '⁦$passagers⁩ · ⁦$montant⁩';
  }

  @override
  String get departSuivantEnTete =>
      'بعد انطلاقك، يصبح اللواج التالي في المقدمة تلقائيًا.';

  @override
  String get confirmDepart => 'تأكيد الانطلاق';

  @override
  String get confirmDepartTitle => 'تأكيد الانطلاق؟';

  @override
  String confirmDepartBody(String plaque, String ligne, int passagers) {
    String _temp0 = intl.Intl.pluralLogic(
      passagers,
      locale: localeName,
      other: '$passagers راكبًا',
      few: '$passagers ركاب',
      two: 'راكبين',
      one: 'راكب واحد',
    );
    return 'يغادر $plaque طابور $ligne مع $_temp0. لا يمكن إلغاء الانطلاق بعد ذلك.';
  }

  @override
  String departBloqueTitre(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count حجزًا لم يُمسح بعد',
      few: '$count حجوزات لم تُمسح بعد',
      two: 'حجزان لم يُمسحا بعد',
      one: 'حجز واحد لم يُمسح بعد',
    );
    return '$_temp0';
  }

  @override
  String departBloqueLigne(String voyageur, DateTime heure, String restant) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return '$voyageur · ينتهي على الساعة ⁦$heureString⁩ ($restant)';
  }

  @override
  String departBloqueLigneSansNom(DateTime heure, String restant) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return 'ينتهي على الساعة ⁦$heureString⁩ ($restant)';
  }

  @override
  String dansMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'خلال $minutes دقيقة',
      few: 'خلال $minutes دقائق',
      two: 'خلال دقيقتين',
      one: 'خلال دقيقة',
      zero: 'خلال أقل من دقيقة',
    );
    return '$_temp0';
  }

  @override
  String get departBloqueAgent =>
      'يمكن لعون المحطة السماح بالانطلاق، وعندها يُلغى الحجز.';

  @override
  String get bonVoyageTitre => 'رحلة سعيدة!';

  @override
  String bonVoyageMessage(String ligne, int passagers) {
    String _temp0 = intl.Intl.pluralLogic(
      passagers,
      locale: localeName,
      other: '$passagers راكبًا',
      few: '$passagers ركاب',
      two: 'راكبان',
      one: 'راكب واحد',
    );
    return '$ligne · $_temp0';
  }

  @override
  String get bonVoyageSuivant => 'اللواج التالي أصبح في مقدمة الطابور.';

  @override
  String get departsAujourdhui => 'اليوم';

  @override
  String departsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count انطلاقًا',
      few: '$count انطلاقات',
      two: 'انطلاقان',
      one: 'انطلاق واحد',
      zero: 'لا انطلاقات',
    );
    return '$_temp0';
  }

  @override
  String passagersCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count راكبًا',
      few: '$count ركاب',
      two: 'راكبان',
      one: 'راكب واحد',
      zero: '0 راكب',
    );
    return '$_temp0';
  }

  @override
  String departDetail(int occupees, int capacite, int reservations) {
    String _temp0 = intl.Intl.pluralLogic(
      reservations,
      locale: localeName,
      other: '$reservations حجزًا',
      few: '$reservations حجوزات',
      two: 'حجزان',
      one: 'حجز واحد',
      zero: 'بدون حجز',
    );
    return '⁦$occupees/$capacite⁩ · $_temp0';
  }

  @override
  String departHeure(DateTime heure) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return '$heureString';
  }

  @override
  String get departsVide => 'لا انطلاقات اليوم. ستظهر هنا انطلاقاتك المؤكدة.';

  @override
  String agentSousTitre(String station) {
    return 'الوكيل · $station';
  }

  @override
  String get agentProfil => 'ملفي الشخصي';

  @override
  String agentFigLouages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'لواجات في الطابور',
      one: 'لواج في الطابور',
    );
    return '$_temp0';
  }

  @override
  String agentFigReservations(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'حجوزات نشطة',
      one: 'حجز نشط',
    );
    return '$_temp0';
  }

  @override
  String agentFigDeparts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'انطلاقات اليوم',
      one: 'انطلاق اليوم',
    );
    return '$_temp0';
  }

  @override
  String get agentDepartBloqueTitre => 'الانطلاق معطّل';

  @override
  String agentDepartBloqueTexte(int count, DateTime heure) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count حجوزات لم تُمسح بعد. آخرها ينتهي على الساعة ⁦$heureString⁩.',
      one: 'حجز واحد لم يُمسح بعد. ينتهي على الساعة ⁦$heureString⁩.',
    );
    return '$_temp0';
  }

  @override
  String get agentAutoriserDepart => 'السماح بالانطلاق';

  @override
  String get agentFileVide => 'لا يوجد أي لواج في الطابور حاليًا.';

  @override
  String agentEtatRemplissage(int occupees, int capacite) {
    return 'قيد الامتلاء · ⁦$occupees/$capacite⁩';
  }

  @override
  String agentEtatComplet(int occupees, int capacite) {
    return 'ممتلئ · ⁦$occupees/$capacite⁩';
  }

  @override
  String agentEtatAttente(DateTime heure) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return 'في الانتظار منذ ⁦$heureString⁩';
  }

  @override
  String agentActionsA11y(String plate) {
    return 'إجراءات $plate';
  }

  @override
  String get agentCorrigerPlaces => 'تصحيح المقاعد';

  @override
  String get agentRetirer => 'إخراج من الطابور';

  @override
  String get agentAjouterLouage => 'إضافة لواج إلى الطابور';

  @override
  String get agentNouveauChauffeur => 'سائق جديد';

  @override
  String get agentAucuneLigneTitre => 'لا يوجد خط مُسند';

  @override
  String get agentAucuneLigneTexte =>
      'حسابك غير مرتبط بأي خط نشط. اتصل بالمسؤول.';

  @override
  String agentAutoriserTitre(String plate) {
    return 'السماح بانطلاق $plate؟';
  }

  @override
  String get agentRowResaNonScannee => 'حجز غير ممسوح';

  @override
  String agentResaValeur(String voyageur, int places) {
    String _temp0 = intl.Intl.pluralLogic(
      places,
      locale: localeName,
      other: '$places مقاعد',
      one: 'مقعد واحد',
    );
    return '$voyageur · $_temp0';
  }

  @override
  String get agentRowExpireA => 'ينتهي على الساعة';

  @override
  String agentHeure(DateTime heure) {
    final intl.DateFormat heureDateFormat = intl.DateFormat.Hm(localeName);
    final String heureString = heureDateFormat.format(heure);

    return '$heureString';
  }

  @override
  String get agentRowPartA => 'ينطلق اللواج بـ';

  @override
  String agentAutoriserTexte(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'تُلغى الحجوزات الـ$count ويتلقى المسافرون إشعارًا.',
      one: 'يُلغى الحجز ويتلقى المسافر إشعارًا.',
    );
    return '$_temp0 لا يمكن التراجع عن هذا الإجراء.';
  }

  @override
  String agentAutoriserConfirmer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'إلغاء الحجوزات والسماح',
      one: 'إلغاء الحجز والسماح',
    );
    return '$_temp0';
  }

  @override
  String agentAttendreVoyageur(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'انتظار المسافرين',
      one: 'انتظار المسافر',
    );
    return '$_temp0';
  }

  @override
  String agentDepartAutorise(String plate) {
    return 'انطلق $plate. يتقدّم اللواج التالي إلى رأس الطابور.';
  }

  @override
  String agentRetirerTitre(String plate) {
    return 'إخراج $plate من الطابور؟';
  }

  @override
  String get agentRowPosition => 'الترتيب';

  @override
  String get agentRowEnsuite => 'بعد ذلك';

  @override
  String agentEnsuiteTete(String plate) {
    return '$plate يصبح في رأس الطابور';
  }

  @override
  String agentEnsuiteAvance(String plate) {
    return '$plate يتقدّم بمرتبة';
  }

  @override
  String get agentEnsuiteAucun => 'لا يوجد لواج خلفه';

  @override
  String get agentRowChauffeurPrevenu => 'إعلام السائق';

  @override
  String agentChauffeurPrevenuOui(String nom) {
    return 'نعم · $nom';
  }

  @override
  String get agentChauffeurPrevenuNon => 'لا (بدون حساب)';

  @override
  String get agentRetirerTexte =>
      'يخرج اللواج من الطابور فورًا. تُلغى حجوزاته غير الممسوحة ويتلقى المسافرون إشعارًا.';

  @override
  String get agentGarder => 'إبقاؤه في الطابور';

  @override
  String agentLouageRetire(String plate) {
    return 'تم إخراج $plate من الطابور.';
  }

  @override
  String get agentDansLApp => 'في التطبيق';

  @override
  String get agentCompteSurPlace => 'العدّ في المكان';

  @override
  String agentCorrigerAide(int min) {
    String _temp0 = intl.Intl.pluralLogic(
      min,
      locale: localeName,
      other:
          'عُدّ المسافرين الجالسين في اللواج. الحد الأدنى $min: $min حجوزات محسوبة مسبقًا.',
      one: 'عُدّ المسافرين الجالسين في اللواج. الحد الأدنى 1: حجز واحد محسوب مسبقًا.',
      zero: 'عُدّ المسافرين الجالسين في اللواج.',
    );
    return '$_temp0';
  }

  @override
  String agentEnregistrer(int places, int capacite) {
    return 'حفظ ⁦$places/$capacite⁩';
  }

  @override
  String agentPlacesCorrigees(int places, int capacite) {
    return 'تم تصحيح المقاعد: ⁦$places/$capacite⁩.';
  }

  @override
  String get agentPlusEnTeteTitre => 'هذا اللواج لم يعد في رأس الطابور';

  @override
  String get agentPlusEnTeteTexte => 'لقد انطلق أو أُخرج من الطابور.';

  @override
  String get agentRetourFile => 'العودة إلى الطابور';

  @override
  String get agentErrAccesRefuse => 'هذا اللواج ليس على خطّك.';

  @override
  String get agentErrPassageDejaTermine => 'هذا اللواج لم يعد في الطابور.';

  @override
  String get agentErrLouagePasEnTete => 'هذا اللواج ليس في رأس الطابور.';
}
