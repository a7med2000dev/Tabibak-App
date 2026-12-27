// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'طبيبك';

  @override
  String get appTagline => 'استشارات طبية وحجز مواعيد في عيادات غزة';

  @override
  String get galleryTitle => 'كل الشاشات';

  @override
  String get galleryPatient => 'المريض';

  @override
  String get galleryDoctor => 'الطبيب';

  @override
  String get galleryAdmin => 'إدارة العيادة';

  @override
  String get galleryStates => 'الحالات';

  @override
  String get loading => 'جارٍ التحميل';

  @override
  String get onboardingTitle => 'احجز موعدك في عيادات غزة';

  @override
  String get onboardingText =>
      'تصفّح العيادات والنقاط الطبية الميدانية، واختر الطبيب والوقت المناسب، أو أرسل استشارة نصية.';

  @override
  String get next => 'التالي';

  @override
  String get skip => 'تخطي';

  @override
  String get limitsTitle => 'قبل أن تبدأ';

  @override
  String get limitsPoint1 =>
      'التطبيق ليس للحالات الطارئة. في الطوارئ اتصل بالإسعاف 101.';

  @override
  String get limitsPoint2 =>
      'الاستشارة توجيه أولي فقط، ولا تُعد تشخيصًا نهائيًا.';

  @override
  String get limitsPoint3 => 'قد يوصي الطبيب بزيارة العيادة للفحص المباشر.';

  @override
  String get limitsPoint4 => 'بياناتك الطبية خاصة ولا يراها إلا طبيبك.';

  @override
  String get agree => 'فهمت وأوافق';

  @override
  String get loginTitle => 'مرحبًا بعودتك';

  @override
  String get loginSubtitle => 'سجّل الدخول بالبريد الإلكتروني للمتابعة';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get password => 'كلمة المرور';

  @override
  String get forgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get loginPrivacy =>
      'أقرّ بأنني قرأت سياسة الخصوصية وأن التطبيق ليس للطوارئ';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get noAccount => 'ليس لديك حساب؟';

  @override
  String get createAccount => 'أنشئ حسابًا';

  @override
  String get registerTitle => 'إنشاء حساب';

  @override
  String get registerSubtitle => 'أنشئ حساب مريض باستخدام بريدك الإلكتروني.';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get fullNameHint => 'مثال: سارة أحمد';

  @override
  String get passwordRule => '8 أحرف على الأقل، وتتضمن رقمًا.';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور';

  @override
  String get registerPrivacy => 'أوافق على سياسة الخصوصية وشروط الاستخدام';

  @override
  String get createAccountButton => 'إنشاء الحساب';

  @override
  String get haveAccount => 'لديك حساب؟ سجّل الدخول';

  @override
  String get recoveryTitle => 'استعادة كلمة المرور';

  @override
  String get recoveryHeading => 'نسيت كلمة المرور؟';

  @override
  String get recoveryText =>
      'أدخل بريدك الإلكتروني وسنرسل لك رابطًا لإعادة تعيين كلمة المرور.';

  @override
  String get sendLink => 'إرسال الرابط';

  @override
  String get recoverySent =>
      'أرسلنا رابط إعادة التعيين إلى بريدك. تحقق من صندوق الوارد أو الرسائل غير المرغوبة.';

  @override
  String get statusSubmitted => 'جديدة';

  @override
  String get statusUnderReview => 'قيد المراجعة';

  @override
  String get statusWaitingForPatient => 'بانتظار المريض';

  @override
  String get statusAnswered => 'تم الرد';

  @override
  String get statusRecommended => 'يوصى بزيارة';

  @override
  String get statusClosed => 'مغلقة';

  @override
  String get statusPending => 'بانتظار التأكيد';

  @override
  String get statusConfirmed => 'مؤكد';

  @override
  String get statusCancelled => 'ملغى';

  @override
  String get statusCompleted => 'مكتمل';

  @override
  String get statusNoShow => 'لم يحضر';

  @override
  String get statusActive => 'نشط';

  @override
  String get statusSuspended => 'موقوف';

  @override
  String get statusPendingVerification => 'بانتظار التحقق';

  @override
  String get typeClinic => 'عيادة';

  @override
  String get typeFieldPoint => 'نقطة طبية ميدانية';

  @override
  String get availableToday => 'متاح اليوم';

  @override
  String lastUpdated(String time) {
    return 'آخر تحديث: $time';
  }

  @override
  String availableTodayAt(String time) {
    return 'متاح اليوم: $time';
  }

  @override
  String nextSlot(String time) {
    return 'أقرب موعد: $time';
  }

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navClinics => 'العيادات';

  @override
  String get navHistory => 'السجل';

  @override
  String get navNotifications => 'الإشعارات';

  @override
  String get navAccount => 'حسابي';

  @override
  String get navConsultations => 'الاستشارات';

  @override
  String get navSchedule => 'جدولي';

  @override
  String get navClinic => 'العيادة';

  @override
  String get navDoctors => 'الأطباء';

  @override
  String get navBookings => 'الحجوزات';

  @override
  String get navUsers => 'المستخدمون';

  @override
  String hello(String name) {
    return 'أهلًا، $name';
  }

  @override
  String get homeSubtitle => 'نتمنى لك يومًا بصحة جيدة';

  @override
  String lastSync(String time) {
    return 'آخر مزامنة: $time';
  }

  @override
  String get offlineBanner => 'لا يوجد اتصال بالإنترنت – تعرض بيانات محفوظة';

  @override
  String get bookAppointment => 'احجز موعدًا';

  @override
  String get browseClinics => 'تصفّح العيادات';

  @override
  String get newConsultation => 'استشارة جديدة';

  @override
  String get sendSymptoms => 'أرسل أعراضك لطبيب';

  @override
  String get nextAppointment => 'موعدك القادم';

  @override
  String get viewAll => 'عرض الكل';

  @override
  String get activeConsultations => 'استشاراتك النشطة';

  @override
  String get draftSampleTitle => 'ألم في الأذن (مسودة)';

  @override
  String get draftSampleText => 'محفوظة على جهازك – ستُرسل عند عودة الاتصال';

  @override
  String get clinicsTitle => 'العيادات والنقاط الطبية';

  @override
  String get searchClinic => 'ابحث عن عيادة أو طبيب';

  @override
  String get all => 'الكل';

  @override
  String get filterClinics => 'عيادات';

  @override
  String get filterFieldPoints => 'نقاط ميدانية';

  @override
  String placesCount(int count) {
    return '$count أماكن';
  }

  @override
  String get clinicDetailsTitle => 'تفاصيل العيادة';

  @override
  String get address => 'العنوان';

  @override
  String get workingHours => 'ساعات العمل';

  @override
  String get phone => 'الهاتف';

  @override
  String infoUpdatedBy(String time) {
    return 'آخر تحديث للمعلومات: $time بواسطة إدارة العيادة';
  }

  @override
  String get openInMaps => 'فتح الموقع في الخرائط';

  @override
  String clinicDoctors(int count) {
    return 'أطباء العيادة ($count)';
  }

  @override
  String get doctorProfileTitle => 'ملف الطبيب';

  @override
  String bookAt(String time) {
    return 'احجز $time';
  }

  @override
  String get sendConsultation => 'أرسل استشارة';

  @override
  String get doctorSubtitle => 'طب عام · عيادة الشفاء التخصصية';

  @override
  String get verifiedDoctor => 'طبيب موثّق من إدارة العيادة';

  @override
  String get about => 'نبذة';

  @override
  String get doctorAbout =>
      'خبرة 12 عامًا في الطب العام ومتابعة الأمراض المزمنة.';

  @override
  String get availableSlots => 'المواعيد المتاحة';

  @override
  String get today => 'اليوم';

  @override
  String get tomorrow => 'غدًا';

  @override
  String get bookingTitle => 'حجز موعد';

  @override
  String get confirmBooking => 'تأكيد الحجز';

  @override
  String get doctor => 'الطبيب';

  @override
  String get clinic => 'العيادة';

  @override
  String get date => 'التاريخ';

  @override
  String get availableTime => 'الوقت المتاح';

  @override
  String get visitReason => 'سبب الزيارة';

  @override
  String get visitReasonHint => 'مثال: متابعة الصداع وقياس الضغط';

  @override
  String get bookingInfo =>
      'يُثبَّت الموعد بعد تأكيد إدارة العيادة، وسيصلك إشعار.';

  @override
  String get slotTakenTitle => 'هذا الموعد لم يعد متاحًا';

  @override
  String get slotTakenText =>
      'حجز مريض آخر هذا الوقت قبل لحظات. اختر وقتًا آخر من المواعيد المتاحة.';

  @override
  String get chooseAnotherTime => 'اختيار وقت آخر';

  @override
  String get close => 'إغلاق';

  @override
  String get bookingSentTitle => 'تم إرسال طلب الحجز';

  @override
  String get bookingSentText =>
      'طلبك بانتظار تأكيد إدارة العيادة. سنرسل لك إشعارًا عند التأكيد.';

  @override
  String get appointment => 'الموعد';

  @override
  String get bookingNumber => 'رقم الحجز';

  @override
  String get viewAppointment => 'عرض تفاصيل الموعد';

  @override
  String get backHome => 'العودة للرئيسية';

  @override
  String get consultationSent => 'تم إرسال الاستشارة بنجاح';

  @override
  String get ok => 'حسنًا';

  @override
  String get deleteDraft => 'حذف المسودة';

  @override
  String get sendConsultationButton => 'إرسال الاستشارة';

  @override
  String get savedAsDraft => 'محفوظة كمسودة';

  @override
  String get draftText =>
      'حُفظت الاستشارة على جهازك، وستُرسل تلقائيًا عند عودة الاتصال، وسيصلك إشعار.';

  @override
  String get notForEmergencies => 'ليس للطوارئ';

  @override
  String get emergencyText =>
      'هذا التطبيق ليس للحالات الطارئة. في الطوارئ اتصل بالإسعاف 101 أو توجّه لأقرب مستشفى.';

  @override
  String get changeDoctor => 'تغيير الطبيب';

  @override
  String get mainComplaint => 'الشكوى الرئيسية';

  @override
  String get mainComplaintHint => 'مثال: صداع مستمر';

  @override
  String get symptoms => 'الأعراض';

  @override
  String get symptomsHint => 'صف الأعراض بالتفصيل';

  @override
  String get duration => 'مدة الأعراض';

  @override
  String get choose => 'اختر';

  @override
  String get notesOptional => 'ملاحظات إضافية (اختياري)';

  @override
  String get notesHint => 'أدوية تتناولها، أمراض مزمنة…';

  @override
  String get notes => 'ملاحظات';

  @override
  String get attachments => 'المرفقات';

  @override
  String compressedInfo(String size, String original) {
    return '$size م.ب · تم الضغط من $original م.ب';
  }

  @override
  String uploading(int percent) {
    return 'جارٍ الرفع… $percent%';
  }

  @override
  String get fileRejected =>
      'نوع غير مدعوم. المسموح: PDF أو JPEG أو PNG حتى 10 م.ب';

  @override
  String get attachFile => 'إرفاق ملف طبي';

  @override
  String get allowedFiles => 'PDF أو JPEG أو PNG – حتى 10 م.ب';

  @override
  String get consultationDetailsTitle => 'تفاصيل الاستشارة';

  @override
  String sentAgo(String time) {
    return 'أُرسلت قبل $time';
  }

  @override
  String get complaintAndSymptoms => 'الشكوى والأعراض';

  @override
  String get doctorNeedsInfo => 'الطبيب يطلب معلومات إضافية';

  @override
  String get doctorRecommendsVisit => 'يوصي الطبيب بزيارة العيادة';

  @override
  String get bookNow => 'احجز موعدًا الآن';

  @override
  String get writeMessage => 'اكتب رسالة…';

  @override
  String get historyTitle => 'السجل';

  @override
  String get consultations => 'الاستشارات';

  @override
  String get appointments => 'المواعيد';

  @override
  String get emptyConsultationsTitle => 'لا توجد استشارات بعد';

  @override
  String get emptyConsultationsText =>
      'عندما ترسل استشارة لطبيب ستظهر هنا مع حالتها.';

  @override
  String get startConsultation => 'ابدأ استشارة جديدة';

  @override
  String get upcoming => 'قادمة';

  @override
  String get completedFilter => 'مكتملة';

  @override
  String get cancelledFilter => 'ملغاة';

  @override
  String get periodLast3Months => 'الفترة: آخر 3 أشهر';

  @override
  String get noResults => 'لا توجد نتائج';

  @override
  String get noResultsText => 'جرّب تغيير الفلاتر أو الفترة الزمنية.';

  @override
  String get appointmentDetailsTitle => 'تفاصيل الموعد';

  @override
  String get cancelAppointment => 'إلغاء الموعد';

  @override
  String get cancelTitle => 'إلغاء الموعد؟';

  @override
  String get cancelText => 'سيُلغى موعدك ويصبح الوقت متاحًا لمرضى آخرين.';

  @override
  String get yesCancel => 'نعم، ألغِ الموعد';

  @override
  String get goBack => 'تراجع';

  @override
  String get appointmentCancelled => 'تم إلغاء الموعد';

  @override
  String get cancelRule => 'يمكنك إلغاء الموعد قبل موعده بساعتين على الأقل.';

  @override
  String get notificationsTitle => 'الإشعارات';

  @override
  String get notifConfirmedTitle => 'تم تأكيد موعدك';

  @override
  String get notifConfirmedText => 'أصبح موعدك القادم مؤكدًا.';

  @override
  String get notifReplyTitle => 'رد جديد على استشارتك';

  @override
  String get notifReplyText => 'لديك رد جديد من طبيبك. افتح التطبيق لقراءته.';

  @override
  String get notifInfoTitle => 'مطلوب معلومات إضافية';

  @override
  String get notifInfoText => 'طلب طبيبك معلومات إضافية لاستكمال المراجعة.';

  @override
  String get notifDraftTitle => 'أُرسلت المسودة';

  @override
  String get notifDraftText =>
      'أُرسلت استشارتك المحفوظة تلقائيًا بعد عودة الاتصال.';

  @override
  String get notifCancelTitle => 'أُلغي موعد';

  @override
  String get notifCancelText => 'أُلغي أحد مواعيدك من قبل العيادة.';

  @override
  String get notifPrivacy =>
      'لا تحتوي الإشعارات على أي تفاصيل طبية حفاظًا على خصوصيتك.';

  @override
  String get yesterday => 'أمس';

  @override
  String get myAccount => 'حسابي';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get notificationSettings => 'إعدادات الإشعارات';

  @override
  String get privacyPolicy => 'سياسة الخصوصية';

  @override
  String get serviceLimits => 'حدود الخدمة';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get changesSaved => 'تم حفظ التغييرات';

  @override
  String get changePhoto => 'تغيير الصورة';

  @override
  String get emailLocked => 'لا يمكن تغيير البريد الإلكتروني من التطبيق.';

  @override
  String get birthDate => 'تاريخ الميلاد';

  @override
  String get gender => 'الجنس';

  @override
  String get female => 'أنثى';

  @override
  String get area => 'المنطقة';

  @override
  String get phoneOptional => 'رقم الهاتف (اختياري)';

  @override
  String get phoneError => 'أدخل رقمًا صحيحًا من 10 أرقام';

  @override
  String get updatePassword => 'تحديث كلمة المرور';

  @override
  String get passwordChanged => 'تم تغيير كلمة المرور';

  @override
  String get passwordAdvice =>
      'استخدم كلمة مرور قوية لا تستخدمها في حسابات أخرى.';

  @override
  String get currentPassword => 'كلمة المرور الحالية';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get passwordStrong => 'قوية · 8 أحرف على الأقل وتتضمن رقمًا';

  @override
  String get confirmNewPassword => 'تأكيد كلمة المرور الجديدة';

  @override
  String goodMorning(String name) {
    return 'صباح الخير، $name';
  }

  @override
  String get statNewConsultations => 'استشارات جديدة';

  @override
  String get statTodayAppointments => 'مواعيد اليوم';

  @override
  String get statAnsweredWeek => 'تم الرد هذا الأسبوع';

  @override
  String get needsReview => 'تحتاج مراجعتك';

  @override
  String get todayAppointments => 'مواعيد اليوم';

  @override
  String get searchPatient => 'ابحث باسم المريض أو الشكوى';

  @override
  String get sortOldest => 'الترتيب: الأقدم أولًا';

  @override
  String get reviewTitle => 'مراجعة الاستشارة';

  @override
  String get doctorEmergencyText =>
      'إن كانت الأعراض توحي بحالة طارئة، وجّه المريض فورًا للإسعاف 101 أو أقرب مستشفى.';

  @override
  String attachedFiles(int count) {
    return 'الملفات المرفقة ($count)';
  }

  @override
  String get conversation => 'المحادثة';

  @override
  String get yourReply => 'ردّك على المريض';

  @override
  String get replyHint => 'اكتب توجيهك الطبي هنا…';

  @override
  String get sendReply => 'إرسال الرد';

  @override
  String get replySent => 'تم إرسال الرد';

  @override
  String get requestInfo => 'طلب معلومات';

  @override
  String get recommendVisit => 'التوصية بزيارة';

  @override
  String get recommendTitle => 'التوصية بزيارة العيادة';

  @override
  String get recommendText =>
      'ستتغير حالة الاستشارة إلى «يوصى بزيارة»، ويظهر للمريض زر الحجز.';

  @override
  String get noteToPatient => 'ملاحظة للمريض';

  @override
  String get noteHint => 'اكتب هنا…';

  @override
  String get highPriority => 'تحديد كأولوية عالية';

  @override
  String get confirmRecommendation => 'تأكيد التوصية';

  @override
  String get recommendationSent => 'تم إرسال التوصية';

  @override
  String get cancel => 'إلغاء';

  @override
  String get requestInfoTitle => 'طلب معلومات إضافية';

  @override
  String get requestInfoText =>
      'ستتغير الحالة إلى «بانتظار المريض» ويصله إشعار بدون تفاصيل طبية.';

  @override
  String get whatIsNeeded => 'ما المطلوب من المريض؟';

  @override
  String get sendRequest => 'إرسال الطلب';

  @override
  String get requestSent => 'تم إرسال الطلب';

  @override
  String scheduleSummary(int count) {
    return 'الأربعاء 12 نوفمبر · $count مواعيد';
  }

  @override
  String get freeSlot => 'وقت متاح – لا يوجد حجز';

  @override
  String get verifiedAccount => 'حساب موثّق ومفعّل';

  @override
  String get specialty => 'التخصص';

  @override
  String get experience => 'سنوات الخبرة';

  @override
  String get licenseNumber => 'رقم المزاولة';

  @override
  String get adminOnlyFields =>
      'التخصص والعيادة ورقم المزاولة تعدّلها إدارة العيادة فقط.';

  @override
  String get editBio => 'تعديل النبذة والصورة';

  @override
  String get adminTitle => 'لوحة الإدارة';

  @override
  String get statTodayBookings => 'حجوزات اليوم';

  @override
  String get statActiveDoctors => 'أطباء نشطون';

  @override
  String get needsAction => 'يحتاج إجراء';

  @override
  String taskVerifyDoctors(int count) {
    return '$count أطباء بانتظار التحقق والتفعيل';
  }

  @override
  String taskConfirmBookings(int count) {
    return '$count حجوزات بانتظار التأكيد';
  }

  @override
  String get taskUpdateClinic => 'حدّث معلومات العيادة';

  @override
  String get manageSchedules => 'إدارة المواعيد';

  @override
  String get todayBookings => 'حجوزات اليوم';

  @override
  String get clinicInfoTitle => 'معلومات العيادة';

  @override
  String get clinicInfoNotice =>
      'يرى المرضى تاريخ آخر تحديث، فحدّث المعلومات عند أي تغيير.';

  @override
  String get clinicName => 'اسم العيادة';

  @override
  String get placeType => 'نوع المكان';

  @override
  String get detailedAddress => 'العنوان التفصيلي';

  @override
  String get mapLocation => 'الموقع على الخريطة';

  @override
  String get pickLocation => 'اضغط لتحديد الموقع أو استخدم موقعي الحالي';

  @override
  String get closed => 'مغلق';

  @override
  String get clinicPhone => 'هاتف العيادة';

  @override
  String get saveAndPublish => 'حفظ ونشر التحديث';

  @override
  String get addDoctor => 'إضافة طبيب';

  @override
  String get searchDoctor => 'ابحث عن طبيب';

  @override
  String get verifyActivate => 'تحقق وتفعيل';

  @override
  String get doctorActivated => 'تم تفعيل حساب الطبيب';

  @override
  String get viewDocuments => 'عرض الوثائق';

  @override
  String get edit => 'تعديل';

  @override
  String get suspend => 'إيقاف';

  @override
  String get reactivate => 'إعادة تفعيل';

  @override
  String get addDoctorText =>
      'أدخل البريد الإلكتروني للطبيب. سيصله رابط لإنشاء كلمة المرور، ويبقى الحساب «بانتظار التحقق» حتى تفعّله.';

  @override
  String get doctorEmail => 'البريد الإلكتروني للطبيب';

  @override
  String get sendInvite => 'إرسال الدعوة';

  @override
  String get inviteSent => 'أُرسلت الدعوة. الحالة: بانتظار التحقق.';

  @override
  String get emailUsed => 'هذا البريد مسجّل مسبقًا لحساب آخر.';

  @override
  String get scheduleManagementTitle => 'إدارة المواعيد';

  @override
  String get booked => 'محجوز';

  @override
  String get free => 'متاح';

  @override
  String get inactive => 'غير مفعّل';

  @override
  String get addSlotTitle => 'إضافة فترة';

  @override
  String get addSlot => 'إضافة الفترة';

  @override
  String get from => 'من';

  @override
  String get to => 'إلى';

  @override
  String get overlapTitle => 'تداخل في المواعيد';

  @override
  String get overlapText =>
      'الفترة 10:15 ص – 10:45 ص تتداخل مع فترة 10:30 ص – 11:00 ص لنفس الطبيب. عدّل الوقت للمتابعة.';

  @override
  String get slotLength => 'مدة الموعد';

  @override
  String minutes(int count) {
    return '$count دقيقة';
  }

  @override
  String get allDoctors => 'كل الأطباء';

  @override
  String get confirm => 'تأكيد';

  @override
  String get bookingConfirmed => 'تم تأكيد الحجز';

  @override
  String get searchUser => 'ابحث بالاسم أو البريد';

  @override
  String get patients => 'مرضى';

  @override
  String get doctors => 'أطباء';

  @override
  String get rolePatient => 'مريض';

  @override
  String get roleDoctor => 'طبيب';

  @override
  String get rolesNote =>
      'لا يمكن تغيير دور المستخدم من التطبيق. الحسابات الجديدة تُنشأ دائمًا كمريض، ويُضاف الأطباء عبر «إضافة طبيب».';

  @override
  String get errorTitle => 'تعذّر تحميل البيانات';

  @override
  String get errorText =>
      'حدث خطأ أثناء الاتصال بالخادم. تحقق من الاتصال ثم حاول مرة أخرى.';

  @override
  String errorCode(String code) {
    return 'رمز الخطأ: $code';
  }

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get pendingTitle => 'حسابك بانتظار التحقق';

  @override
  String get pendingText =>
      'ستراجع إدارة العيادة بياناتك وتفعّل حسابك، وسيصلك إشعار عند التفعيل.';

  @override
  String get refreshStatus => 'تحديث الحالة';

  @override
  String get suspendedTitle => 'تم إيقاف حسابك';

  @override
  String get suspendedText =>
      'أوقفت إدارة العيادة حسابك مؤقتًا، فلا يمكنك حجز مواعيد أو إرسال استشارات.';

  @override
  String get contactClinic => 'التواصل مع العيادة';

  @override
  String get errSlotPast => 'هذا الوقت انتهى. اختر وقتًا لاحقًا.';

  @override
  String get noInternet => 'لا يوجد اتصال بالإنترنت. حاول مرة أخرى.';

  @override
  String get genericError => 'حدث خطأ غير متوقع. حاول مرة أخرى.';

  @override
  String get wrongCredentials => 'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get tooManyRequests => 'محاولات كثيرة. انتظر قليلًا ثم حاول مرة أخرى.';

  @override
  String get fieldRequired => 'هذا الحقل مطلوب';

  @override
  String get invalidEmail => 'أدخل بريدًا إلكترونيًا صحيحًا';

  @override
  String get nameTooShort => 'أدخل الاسم الكامل (3 أحرف على الأقل)';

  @override
  String get passwordsDontMatch => 'كلمتا المرور غير متطابقتين';

  @override
  String get invalidNumber => 'أدخل رقمًا صحيحًا';

  @override
  String get chooseDoctor => 'اختر الطبيب';

  @override
  String get chooseDuration => 'اختر مدة الأعراض';

  @override
  String get durationToday => 'اليوم';

  @override
  String get duration1to3 => '1 – 3 أيام';

  @override
  String get durationWeek => 'أسبوع تقريبًا';

  @override
  String get durationMonth => 'شهر تقريبًا';

  @override
  String get durationLonger => 'أكثر من شهر';

  @override
  String get symptomsTooShort => 'اكتب وصفًا أوضح للأعراض (10 أحرف على الأقل)';

  @override
  String get fileTooBig => 'الملف أكبر من 10 م.ب';

  @override
  String get fileNotAdded => 'لم يُضف الملف';

  @override
  String get fileOpenError => 'تعذّر فتح الملف';

  @override
  String get messageSendError => 'تعذّر إرسال الرسالة. حاول مرة أخرى.';

  @override
  String get noMessages => 'لا توجد رسائل بعد.';

  @override
  String get replyBelow => 'اكتب ردّك في خانة الرسائل أسفل الشاشة.';

  @override
  String get patient => 'المريض';

  @override
  String get noUpcomingAppointments => 'لا توجد مواعيد قادمة.';

  @override
  String get chooseTime => 'اختر وقتًا';

  @override
  String get noSlots => 'لا توجد مواعيد في هذا اليوم';

  @override
  String get noSlotsText => 'جرّب يومًا آخر، أو أرسل استشارة للطبيب.';

  @override
  String get noSlotsToday => 'لا مواعيد متاحة اليوم';

  @override
  String get noDoctors => 'لا يوجد أطباء مفعّلون بعد.';

  @override
  String get activeFilter => 'نشطة';

  @override
  String get periodAll => 'كل الفترات';

  @override
  String get periodLastMonth => 'آخر شهر';

  @override
  String get emptyAppointmentsTitle => 'لا توجد مواعيد بعد';

  @override
  String get emptyAppointmentsText => 'عندما تحجز موعدًا سيظهر هنا مع حالته.';

  @override
  String get emptyNotificationsTitle => 'لا توجد إشعارات';

  @override
  String get male => 'ذكر';

  @override
  String get areaHint => 'مثال: الرمال – غزة';

  @override
  String get aiTitle => 'مساعد طبيبك';

  @override
  String get aiHomeHint => 'اسأل عن عيادة أو طبيب متاح، أو رتّب وصف أعراضك';

  @override
  String get aiIntro =>
      'يساعدك المساعد في إيجاد العيادة والطبيب والموعد المناسب، وفي ترتيب وصف أعراضك قبل إرسال استشارة لطبيب حقيقي.';

  @override
  String get aiNotDoctor => 'المساعد ليس طبيبًا';

  @override
  String get aiNotDoctorShort =>
      'مساعد آلي مجاني وليس طبيبًا، ولا يقدّم تشخيصًا.';

  @override
  String get aiConsent =>
      'لا يشخّص ولا يصف أدوية. يعمل داخل التطبيق ولا يرسل ما تكتبه لأي جهة خارجية، ولا تُحفظ المحادثة. الحجز تقوم به أنت من التطبيق.';

  @override
  String get aiAgree => 'فهمت، ابدأ';

  @override
  String get aiSuggest1 => 'أريد طبيب أطفال متاحًا اليوم';

  @override
  String get aiSuggest2 => 'ما النقاط الطبية الميدانية في خان يونس؟';

  @override
  String get aiSuggest3 => 'ساعدني في وصف أعراضي قبل الاستشارة';

  @override
  String get aiHint => 'اكتب سؤالك…';

  @override
  String get aiThinking => 'المساعد يكتب…';

  @override
  String get aiDailyLimit => 'وصلت للحد اليومي للمساعد. حاول غدًا.';

  @override
  String get aiNotConfigured => 'المساعد غير مفعّل حاليًا.';

  @override
  String get callAmbulance => 'اتصل بالإسعاف 101';

  @override
  String get you => 'أنت';

  @override
  String get doctorHomeSubtitle => 'استشاراتك ومواعيدك اليوم';

  @override
  String get nothingToReview => 'لا توجد استشارات تنتظر المراجعة.';

  @override
  String get noAppointmentsToday => 'لا توجد مواعيد في هذا اليوم.';

  @override
  String get closeConsultation => 'إغلاق';

  @override
  String get consultationClosed => 'أُغلقت الاستشارة';

  @override
  String scheduleCount(int count) {
    return '$count مواعيد';
  }

  @override
  String get noClinicLinked => 'لا توجد عيادة مرتبطة بحسابك.';

  @override
  String get latitude => 'خط العرض';

  @override
  String get longitude => 'خط الطول';

  @override
  String get hoursHint => 'مثال: السبت – الخميس، 8:00 ص – 2:00 م';

  @override
  String get doctorSuspended => 'تم إيقاف حساب الطبيب';

  @override
  String get doctorNameHint => 'مثال: د. هبة النجار';

  @override
  String get specialtyHint => 'مثال: طب أطفال';

  @override
  String get addDoctorPasswordNote =>
      'بعد الإضافة يفتح الطبيب التطبيق ويضغط «نسيت كلمة المرور؟» ليختار كلمة مروره، ثم ينتظر تفعيلك.';

  @override
  String get slotAdded => 'تمت إضافة الفترة';

  @override
  String get noSlotsThisDay => 'لا توجد فترات في هذا اليوم.';

  @override
  String get activate => 'تفعيل';

  @override
  String get deactivate => 'إيقاف';

  @override
  String get overlapTextShort =>
      'هذه الفترة تتداخل مع فترة أخرى لنفس الطبيب. عدّل الوقت.';

  @override
  String overlapWith(String time) {
    return 'تتداخل مع الفترة $time. عدّل الوقت للمتابعة.';
  }

  @override
  String get next7Days => '7 أيام';

  @override
  String get fromRecommendation => 'موصى به من استشارة';

  @override
  String get markCompleted => 'تمّ الموعد';

  @override
  String get markNoShow => 'لم يحضر';
}
