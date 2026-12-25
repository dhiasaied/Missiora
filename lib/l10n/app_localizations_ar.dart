import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class L10nAr extends L10n {
  L10nAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'ميسيورا';

  @override
  String get tagline => 'مهامك، بالشبكة أو بدونها.';

  @override
  String get signInTitle => 'تسجيل الدخول';

  @override
  String get username => 'اسم المستخدم';

  @override
  String get password => 'كلمة المرور';

  @override
  String get showPassword => 'إظهار كلمة المرور';

  @override
  String get hidePassword => 'إخفاء كلمة المرور';

  @override
  String get signIn => 'دخول';

  @override
  String get fieldRequired => 'املأ هذا الحقل.';

  @override
  String get badCredentials => 'اسم المستخدم أو كلمة المرور غير صحيحة.';

  @override
  String get signInOffline => 'لا يوجد اتصال. يتطلب الدخول الأول توفر الشبكة.';

  @override
  String get serverBusy => 'الخادم غير متاح. حاول بعد قليل.';

  @override
  String get sessionExpired => 'انتهت جلستك. سجّل الدخول من جديد ليُرسل العمل المحفوظ على هذا الهاتف.';

  @override
  String get mockAccounts => 'خادم تجريبي. اختر دوراً لملء النموذج.';

  @override
  String get roleDriver => 'سائق';

  @override
  String get rolePicker => 'مُجهّز طلبات';

  @override
  String get roleHotel => 'فريق الفندق';

  @override
  String get tabMissions => 'المهام';

  @override
  String get tabMap => 'الخريطة';

  @override
  String get tabPicking => 'التجهيز';

  @override
  String get tabRooms => 'الغرف';

  @override
  String get tabScan => 'المسح';

  @override
  String get tabMore => 'المزيد';

  @override
  String get filterOpen => 'قيد الإنجاز';

  @override
  String get filterDone => 'السجل';

  @override
  String get nowSection => 'الآن';

  @override
  String get nextSection => 'التالي';

  @override
  String get emptyOpenTitle => 'لا شيء للإنجاز الآن';

  @override
  String get emptyOpenBody => 'تظهر المهام الجديدة هنا فور إرسالها من الموزّع.';

  @override
  String get emptyDoneTitle => 'لا توجد مهام منتهية بعد';

  @override
  String get emptyDoneBody => 'تُحفظ هنا المهام المنجزة والمهام المحوّلة إلى غيرك.';

  @override
  String get loadErrorTitle => 'تعذّر فتح المهام';

  @override
  String get loadErrorBody => 'عملك ما زال على هذا الهاتف. حاول مجدداً.';

  @override
  String get tryAgain => 'إعادة المحاولة';

  @override
  String get statusAssigned => 'بانتظار القبول';

  @override
  String get statusAccepted => 'مقبولة';

  @override
  String get statusInProgress => 'قيد التنفيذ';

  @override
  String get statusIssue => 'تم الإبلاغ عن مشكلة';

  @override
  String get statusCompleted => 'منجزة';

  @override
  String get statusCancelled => 'ملغاة';

  @override
  String get statusReassigned => 'حُوّلت إلى شخص آخر';

  @override
  String get priorityLow => 'أولوية منخفضة';

  @override
  String get priorityNormal => 'أولوية عادية';

  @override
  String get priorityHigh => 'أولوية عالية';

  @override
  String get priorityUrgent => 'عاجل';

  @override
  String get late => 'متأخرة';

  @override
  String get newBadge => 'جديدة';

  @override
  String get accept => 'قبول المهمة';

  @override
  String get start => 'بدء المهمة';

  @override
  String get resume => 'استئناف المهمة';

  @override
  String get scanCodes => 'مسح الرموز';

  @override
  String get addProof => 'إضافة الإثبات والإنهاء';

  @override
  String get complete => 'إنهاء المهمة';

  @override
  String get reportProblem => 'الإبلاغ عن مشكلة';

  @override
  String get open => 'فتح';

  @override
  String get close => 'إغلاق';

  @override
  String get cancel => 'إلغاء';

  @override
  String get back => 'رجوع';

  @override
  String get instructions => 'التعليمات';

  @override
  String get contact => 'جهة الاتصال';

  @override
  String get call => 'اتصال';

  @override
  String get navigate => 'الاتجاهات';

  @override
  String get cannotOpen => 'لا يوجد تطبيق يمكنه فتح هذا.';

  @override
  String get itemsToScan => 'للمسح';

  @override
  String scannedOf(String done, String total) {
    return 'تم مسح $done من $total';
  }

  @override
  String quantityOf(String n) {
    return 'الكمية $n';
  }

  @override
  String get missionGone => 'لم تعد هذه المهمة على هذا الهاتف.';

  @override
  String get issueTitle => 'ما المشكلة؟';

  @override
  String get issueNobodyThere => 'لا أحد في المكان';

  @override
  String get issueWrongAddress => 'عنوان أو مكان خاطئ';

  @override
  String get issueDamaged => 'بضاعة متضررة';

  @override
  String get issueMissingItem => 'شيء ناقص';

  @override
  String get issueNoAccess => 'تعذّر الدخول';

  @override
  String get issueOther => 'أمر آخر';

  @override
  String get issueNote => 'ملاحظة للموزّع (اختياري)';

  @override
  String get issueSend => 'إرسال البلاغ';

  @override
  String get scanTitle => 'مسح رمز';

  @override
  String get scanHint => 'ضع الرمز داخل الإطار.';

  @override
  String get scanOfflineOk => 'يتم التحقق من الرموز على هذا الهاتف حتى دون شبكة.';

  @override
  String get torch => 'الضوء';

  @override
  String get typeCode => 'كتابة الرمز';

  @override
  String get codeField => 'الرمز أسفل QR';

  @override
  String get checkCode => 'تحقق من الرمز';

  @override
  String scanOk(String label) {
    return '$label: الرمز صحيح';
  }

  @override
  String scanAlready(String label) {
    return '$label: تم مسحه سابقاً';
  }

  @override
  String scanOther(String code) {
    return 'هذا الرمز يخص $code.';
  }

  @override
  String get scanUnknown => 'هذا الرمز غير متوقع. تحقق من الملصق وأعد المسح.';

  @override
  String scanStartFirst(String code) {
    return 'ابدأ $code قبل مسح رموزها.';
  }

  @override
  String get scanAllDone => 'تم مسح كل الرموز';

  @override
  String get cameraDeniedTitle => 'الكاميرا غير مسموح بها';

  @override
  String get cameraDeniedBody => 'اسمح بالكاميرا من إعدادات الهاتف، أو اكتب الرمز.';

  @override
  String get cameraErrorTitle => 'لم تعمل الكاميرا';

  @override
  String get cameraErrorBody => 'أغلق التطبيقات الأخرى التي تستخدمها، أو اكتب الرمز.';

  @override
  String get openSettings => 'فتح الإعدادات';

  @override
  String get proofTitle => 'إثبات التنفيذ';

  @override
  String get proofPhoto => 'الصورة';

  @override
  String get proofTakePhoto => 'التقاط صورة';

  @override
  String get proofRetake => 'إعادة التقاط الصورة';

  @override
  String get proofPhotoFailed => 'تعذّر التقاط الصورة. تأكد من السماح بالكاميرا.';

  @override
  String get proofSignature => 'التوقيع';

  @override
  String get proofSignHere => 'وقّع هنا';

  @override
  String get proofClear => 'مسح التوقيع';

  @override
  String get proofSignedBy => 'اسم الشخص الموقّع';

  @override
  String get proofPlaceTime => 'المكان والوقت';

  @override
  String get proofLocating => 'جارٍ تحديد موقعك…';

  @override
  String proofPosition(String lat, String lng, String metres) {
    return '$lat, $lng، بدقة $metres م';
  }

  @override
  String get proofNoPosition => 'الموقع غير متاح. سيُرسل الإثبات بدونه.';

  @override
  String get proofAllowPosition => 'السماح بالموقع';

  @override
  String proofMissing(String items) {
    return 'ما زال مطلوباً: $items';
  }

  @override
  String get proofSubmit => 'إنهاء المهمة';

  @override
  String get doneTitle => 'اكتملت المهمة';

  @override
  String get doneStamp => 'تم';

  @override
  String get doneSaved => 'حُفظت على هذا الهاتف. سترسل عند عودة الشبكة.';

  @override
  String get doneSent => 'استلمها الموزّع.';

  @override
  String get doneNext => 'العودة إلى المهام';

  @override
  String get offlineStrip => 'دون شبكة. عملك محفوظ على هذا الهاتف.';

  @override
  String get busyStrip => 'الخادم غير متاح. تُعاد المحاولة تلقائياً.';

  @override
  String get decisionStrip => 'هناك مهمة تنتظر قرارك.';

  @override
  String get syncTitle => 'المزامنة';

  @override
  String get syncNow => 'المزامنة الآن';

  @override
  String get syncUpToDate => 'تم إرسال كل شيء';

  @override
  String get syncWorking => 'جارٍ المزامنة…';

  @override
  String syncLast(String time) {
    return 'آخر اتصال بالخادم: $time';
  }

  @override
  String get syncNever => 'لم يتم أي اتصال بالخادم بعد';

  @override
  String get syncEmpty => 'ستُعرض إجراءاتك هنا.';

  @override
  String get statePending => 'بانتظار الإرسال';

  @override
  String get stateSending => 'جارٍ الإرسال';

  @override
  String get stateConflict => 'تنتظر قرارك';

  @override
  String get stateRejected => 'رفضها الخادم';

  @override
  String get stateDone => 'استلمها الخادم';

  @override
  String get stateDiscarded => 'وضعتها جانباً';

  @override
  String get actionAccept => 'قبول المهمة';

  @override
  String get actionStart => 'بدء المهمة';

  @override
  String get actionScan => 'مسح رمز';

  @override
  String get actionReportIssue => 'الإبلاغ عن مشكلة';

  @override
  String get actionProof => 'إضافة الإثبات';

  @override
  String get actionComplete => 'إنهاء المهمة';

  @override
  String get conflictTitle => 'تغيّرت المهمة';

  @override
  String conflictBody(String code) {
    return 'عملت على $code بينما كان الموزّع يغيّرها. اختر ما يُعتمد.';
  }

  @override
  String get conflictYours => 'عملك';

  @override
  String get conflictTheirs => 'الموزّع';

  @override
  String get conflictKeep => 'اعتماد عملي';

  @override
  String get conflictTake => 'اعتماد نسخة الموزّع';

  @override
  String get conflictTakeNote => 'تبقى إجراءاتك في السجل كموضوعة جانباً، ولا تُرسل.';

  @override
  String get conflictNoKeep => 'أنهى شخص آخر هذه المهمة، فلا يمكن لعملك أن يحل محل عمله.';

  @override
  String rejectedBody(String code) {
    return 'رفض الخادم إجراءً على $code. يمكنك إعادة إرساله أو وضعه جانباً.';
  }

  @override
  String get sendAgain => 'إعادة الإرسال';

  @override
  String get decide => 'اتخاذ القرار';

  @override
  String get noticeAssigned => 'مهمة جديدة';

  @override
  String get noticeReassigned => 'حُوّلت إلى شخص آخر';

  @override
  String get noticeCancelled => 'أُلغيت المهمة';

  @override
  String get noticeUpdated => 'تغيّرت المهمة';

  @override
  String get mapNoPlaces => 'لا توجد مهمة بعنوان على الخريطة';

  @override
  String get mapNoPlacesBody => 'تظهر هنا المهام التي لها موقع.';

  @override
  String get mapMe => 'موقعي';

  @override
  String get mapNoMe => 'موقعك غير متاح. تأكد من تفعيل خدمة الموقع والسماح بها.';

  @override
  String get mapSave => 'حفظ هذه المنطقة';

  @override
  String mapSaving(String percent) {
    return 'حفظ الخريطة: $percent%';
  }

  @override
  String get mapSaved => 'هذه المنطقة متاحة دون شبكة.';

  @override
  String get mapSaveFailed => 'تعذّر حفظ جزء من الخريطة. حاول مجدداً بشبكة أفضل.';

  @override
  String get mapTooLarge => 'كبّر الخريطة لحفظ منطقة أصغر.';

  @override
  String get pickingTitle => 'قائمة التجهيز';

  @override
  String get pickingEmpty => 'لا شيء للتجهيز';

  @override
  String get pickingEmptyBody => 'تظهر هنا أسطر الطلبيات المقبولة مرتبة حسب الممر.';

  @override
  String aisle(String name) {
    return 'الممر $name';
  }

  @override
  String get roomsTitle => 'الغرف';

  @override
  String get roomsEmpty => 'لا غرف للإنجاز';

  @override
  String get roomsEmptyBody => 'تظهر هنا الغرف التي لها مهمة مفتوحة، طابقاً بطابق.';

  @override
  String floor(String name) {
    return 'الطابق $name';
  }

  @override
  String get appearance => 'الألوان';

  @override
  String get appearanceBody => 'تُطبّق على كل الشاشات.';

  @override
  String get themePetrol => 'بترولي';

  @override
  String get themeCobalt => 'كوبالت';

  @override
  String get themePlum => 'برقوقي';

  @override
  String get themeBrick => 'آجري';

  @override
  String get themeForest => 'غابي';

  @override
  String get themeGraphite => 'غرافيت';

  @override
  String get themeCustom => 'ألواني';

  @override
  String get mainColour => 'اللون الرئيسي';

  @override
  String get accentColour => 'اللون المميز';

  @override
  String get hue => 'درجة اللون';

  @override
  String get strength => 'الشدة';

  @override
  String get lightness => 'الإضاءة';

  @override
  String get brightness => 'فاتح أو داكن';

  @override
  String get modeSystem => 'الهاتف';

  @override
  String get modeLight => 'فاتح';

  @override
  String get modeDark => 'داكن';

  @override
  String get contrastNote => 'تُضبط النصوص لتبقى مقروءة تحت الشمس مهما كانت الألوان.';

  @override
  String get language => 'اللغة';

  @override
  String get languageSystem => 'مثل الهاتف';

  @override
  String get trackingTitle => 'مشاركة موقعي أثناء المهام';

  @override
  String get trackingBody => 'يُسجَّل فقط أثناء تنفيذ مهمة، ويتوقف فور انتهائها.';

  @override
  String trackingOn(String code) {
    return 'يتم تسجيل موقعك للمهمة $code.';
  }

  @override
  String get trackingBlocked => 'الهاتف لا يسمح بتحديد الموقع. لا يُسجَّل شيء.';

  @override
  String get trackingAskTitle => 'هل تشارك موقعك؟';

  @override
  String get trackingAskBody => 'يستطيع الموزّع متابعة المهمة والمساعدة أسرع. يُسجَّل موقعك فقط أثناء تنفيذ مهمة، ويمكنك تغيير ذلك في أي وقت من المزيد.';

  @override
  String get trackingYes => 'المشاركة أثناء المهام';

  @override
  String get trackingNo => 'عدم المشاركة';

  @override
  String get trackingNotice => 'مهمة قيد التنفيذ';

  @override
  String get trackingNoticeBody => 'يُسجَّل موقعك حتى نهاية المهمة.';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get signOutTitle => 'تسجيل الخروج؟';

  @override
  String get signOutClean => 'تم إرسال كل شيء.';

  @override
  String signOutUnsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إجراءً لم يُرسل بعد. تبقى مشفرة على هذا الهاتف وتُرسل عند دخولك هنا مجدداً.',
      few: '$count إجراءات لم تُرسل بعد. تبقى مشفرة على هذا الهاتف وتُرسل عند دخولك هنا مجدداً.',
      two: 'إجراءان لم يُرسلا بعد. يبقيان مشفرين على هذا الهاتف ويُرسلان عند دخولك هنا مجدداً.',
      one: 'إجراء واحد لم يُرسل بعد. يبقى مشفراً على هذا الهاتف ويُرسل عند دخولك هنا مجدداً.',
    );
    return '$_temp0';
  }

  @override
  String unsent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count إجراءً للإرسال',
      few: '$count إجراءات للإرسال',
      two: 'إجراءان للإرسال',
      one: 'إجراء واحد للإرسال',
      zero: 'تم إرسال كل شيء',
    );
    return '$_temp0';
  }

  @override
  String get pushOff => 'الإشعارات والتطبيق مغلق معطّلة: لا يحتوي هذا الإصدار على إعداد Firebase.';

  @override
  String get mockTitle => 'موزّع تجريبي';

  @override
  String get mockBody => 'هذا الإصدار غير متصل بـ Dispatcher AI. استخدم هذه الأزرار لتمثيل دور الموزّع.';

  @override
  String get mockBadge => 'بيانات تجريبية';

  @override
  String get mockOffline => 'قطع الشبكة';

  @override
  String get mockNew => 'إرسال مهمة جديدة';

  @override
  String get mockReassign => 'تحويل المهمة التالية إلى غيرك';

  @override
  String get mockUrgent => 'جعل المهمة التالية عاجلة';

  @override
  String get mockReset => 'البدء من جديد بمهام جديدة';

  @override
  String get mockCodes => 'رموز هذه المهمة';

  @override
  String get mockNothing => 'لا توجد مهمة مفتوحة.';

  @override
  String get mockSent => 'تم. تصل التغييرات عند عودة الشبكة.';
}
