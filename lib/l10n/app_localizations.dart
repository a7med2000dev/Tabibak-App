import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('ar')];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'طبيبك'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In ar, this message translates to:
  /// **'استشارات طبية وحجز مواعيد في عيادات غزة'**
  String get appTagline;

  /// No description provided for @galleryTitle.
  ///
  /// In ar, this message translates to:
  /// **'كل الشاشات'**
  String get galleryTitle;

  /// No description provided for @galleryPatient.
  ///
  /// In ar, this message translates to:
  /// **'المريض'**
  String get galleryPatient;

  /// No description provided for @galleryDoctor.
  ///
  /// In ar, this message translates to:
  /// **'الطبيب'**
  String get galleryDoctor;

  /// No description provided for @galleryAdmin.
  ///
  /// In ar, this message translates to:
  /// **'إدارة العيادة'**
  String get galleryAdmin;

  /// No description provided for @galleryStates.
  ///
  /// In ar, this message translates to:
  /// **'الحالات'**
  String get galleryStates;

  /// No description provided for @loading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ التحميل'**
  String get loading;

  /// No description provided for @onboardingTitle.
  ///
  /// In ar, this message translates to:
  /// **'احجز موعدك في عيادات غزة'**
  String get onboardingTitle;

  /// No description provided for @onboardingText.
  ///
  /// In ar, this message translates to:
  /// **'تصفّح العيادات والنقاط الطبية الميدانية، واختر الطبيب والوقت المناسب، أو أرسل استشارة نصية.'**
  String get onboardingText;

  /// No description provided for @next.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get next;

  /// No description provided for @skip.
  ///
  /// In ar, this message translates to:
  /// **'تخطي'**
  String get skip;

  /// No description provided for @limitsTitle.
  ///
  /// In ar, this message translates to:
  /// **'قبل أن تبدأ'**
  String get limitsTitle;

  /// No description provided for @limitsPoint1.
  ///
  /// In ar, this message translates to:
  /// **'التطبيق ليس للحالات الطارئة. في الطوارئ اتصل بالإسعاف 101.'**
  String get limitsPoint1;

  /// No description provided for @limitsPoint2.
  ///
  /// In ar, this message translates to:
  /// **'الاستشارة توجيه أولي فقط، ولا تُعد تشخيصًا نهائيًا.'**
  String get limitsPoint2;

  /// No description provided for @limitsPoint3.
  ///
  /// In ar, this message translates to:
  /// **'قد يوصي الطبيب بزيارة العيادة للفحص المباشر.'**
  String get limitsPoint3;

  /// No description provided for @limitsPoint4.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك الطبية خاصة ولا يراها إلا طبيبك.'**
  String get limitsPoint4;

  /// No description provided for @agree.
  ///
  /// In ar, this message translates to:
  /// **'فهمت وأوافق'**
  String get agree;

  /// No description provided for @loginTitle.
  ///
  /// In ar, this message translates to:
  /// **'مرحبًا بعودتك'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول بالبريد الإلكتروني للمتابعة'**
  String get loginSubtitle;

  /// No description provided for @email.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get email;

  /// No description provided for @password.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get password;

  /// No description provided for @forgotPassword.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة المرور؟'**
  String get forgotPassword;

  /// No description provided for @loginPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'أقرّ بأنني قرأت سياسة الخصوصية وأن التطبيق ليس للطوارئ'**
  String get loginPrivacy;

  /// No description provided for @login.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get login;

  /// No description provided for @noAccount.
  ///
  /// In ar, this message translates to:
  /// **'ليس لديك حساب؟'**
  String get noAccount;

  /// No description provided for @createAccount.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ حسابًا'**
  String get createAccount;

  /// No description provided for @registerTitle.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ حساب مريض باستخدام بريدك الإلكتروني.'**
  String get registerSubtitle;

  /// No description provided for @fullName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الكامل'**
  String get fullName;

  /// No description provided for @fullNameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: سارة أحمد'**
  String get fullNameHint;

  /// No description provided for @passwordRule.
  ///
  /// In ar, this message translates to:
  /// **'8 أحرف على الأقل، وتتضمن رقمًا.'**
  String get passwordRule;

  /// No description provided for @confirmPassword.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة المرور'**
  String get confirmPassword;

  /// No description provided for @registerPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'أوافق على سياسة الخصوصية وشروط الاستخدام'**
  String get registerPrivacy;

  /// No description provided for @createAccountButton.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الحساب'**
  String get createAccountButton;

  /// No description provided for @haveAccount.
  ///
  /// In ar, this message translates to:
  /// **'لديك حساب؟ سجّل الدخول'**
  String get haveAccount;

  /// No description provided for @recoveryTitle.
  ///
  /// In ar, this message translates to:
  /// **'استعادة كلمة المرور'**
  String get recoveryTitle;

  /// No description provided for @recoveryHeading.
  ///
  /// In ar, this message translates to:
  /// **'نسيت كلمة المرور؟'**
  String get recoveryHeading;

  /// No description provided for @recoveryText.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريدك الإلكتروني وسنرسل لك رابطًا لإعادة تعيين كلمة المرور.'**
  String get recoveryText;

  /// No description provided for @sendLink.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الرابط'**
  String get sendLink;

  /// No description provided for @recoverySent.
  ///
  /// In ar, this message translates to:
  /// **'أرسلنا رابط إعادة التعيين إلى بريدك. تحقق من صندوق الوارد أو الرسائل غير المرغوبة.'**
  String get recoverySent;

  /// No description provided for @statusSubmitted.
  ///
  /// In ar, this message translates to:
  /// **'جديدة'**
  String get statusSubmitted;

  /// No description provided for @statusUnderReview.
  ///
  /// In ar, this message translates to:
  /// **'قيد المراجعة'**
  String get statusUnderReview;

  /// No description provided for @statusWaitingForPatient.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار المريض'**
  String get statusWaitingForPatient;

  /// No description provided for @statusAnswered.
  ///
  /// In ar, this message translates to:
  /// **'تم الرد'**
  String get statusAnswered;

  /// No description provided for @statusRecommended.
  ///
  /// In ar, this message translates to:
  /// **'يوصى بزيارة'**
  String get statusRecommended;

  /// No description provided for @statusClosed.
  ///
  /// In ar, this message translates to:
  /// **'مغلقة'**
  String get statusClosed;

  /// No description provided for @statusPending.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار التأكيد'**
  String get statusPending;

  /// No description provided for @statusConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'مؤكد'**
  String get statusConfirmed;

  /// No description provided for @statusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغى'**
  String get statusCancelled;

  /// No description provided for @statusCompleted.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get statusCompleted;

  /// No description provided for @statusNoShow.
  ///
  /// In ar, this message translates to:
  /// **'لم يحضر'**
  String get statusNoShow;

  /// No description provided for @statusActive.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get statusActive;

  /// No description provided for @statusSuspended.
  ///
  /// In ar, this message translates to:
  /// **'موقوف'**
  String get statusSuspended;

  /// No description provided for @statusPendingVerification.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار التحقق'**
  String get statusPendingVerification;

  /// No description provided for @typeClinic.
  ///
  /// In ar, this message translates to:
  /// **'عيادة'**
  String get typeClinic;

  /// No description provided for @typeFieldPoint.
  ///
  /// In ar, this message translates to:
  /// **'نقطة طبية ميدانية'**
  String get typeFieldPoint;

  /// No description provided for @availableToday.
  ///
  /// In ar, this message translates to:
  /// **'متاح اليوم'**
  String get availableToday;

  /// No description provided for @lastUpdated.
  ///
  /// In ar, this message translates to:
  /// **'آخر تحديث: {time}'**
  String lastUpdated(String time);

  /// No description provided for @availableTodayAt.
  ///
  /// In ar, this message translates to:
  /// **'متاح اليوم: {time}'**
  String availableTodayAt(String time);

  /// No description provided for @nextSlot.
  ///
  /// In ar, this message translates to:
  /// **'أقرب موعد: {time}'**
  String nextSlot(String time);

  /// No description provided for @navHome.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get navHome;

  /// No description provided for @navClinics.
  ///
  /// In ar, this message translates to:
  /// **'العيادات'**
  String get navClinics;

  /// No description provided for @navHistory.
  ///
  /// In ar, this message translates to:
  /// **'السجل'**
  String get navHistory;

  /// No description provided for @navNotifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get navNotifications;

  /// No description provided for @navAccount.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get navAccount;

  /// No description provided for @navConsultations.
  ///
  /// In ar, this message translates to:
  /// **'الاستشارات'**
  String get navConsultations;

  /// No description provided for @navSchedule.
  ///
  /// In ar, this message translates to:
  /// **'جدولي'**
  String get navSchedule;

  /// No description provided for @navClinic.
  ///
  /// In ar, this message translates to:
  /// **'العيادة'**
  String get navClinic;

  /// No description provided for @navDoctors.
  ///
  /// In ar, this message translates to:
  /// **'الأطباء'**
  String get navDoctors;

  /// No description provided for @navBookings.
  ///
  /// In ar, this message translates to:
  /// **'الحجوزات'**
  String get navBookings;

  /// No description provided for @navUsers.
  ///
  /// In ar, this message translates to:
  /// **'المستخدمون'**
  String get navUsers;

  /// No description provided for @hello.
  ///
  /// In ar, this message translates to:
  /// **'أهلًا، {name}'**
  String hello(String name);

  /// No description provided for @homeSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'نتمنى لك يومًا بصحة جيدة'**
  String get homeSubtitle;

  /// No description provided for @lastSync.
  ///
  /// In ar, this message translates to:
  /// **'آخر مزامنة: {time}'**
  String lastSync(String time);

  /// No description provided for @offlineBanner.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت – تعرض بيانات محفوظة'**
  String get offlineBanner;

  /// No description provided for @bookAppointment.
  ///
  /// In ar, this message translates to:
  /// **'احجز موعدًا'**
  String get bookAppointment;

  /// No description provided for @browseClinics.
  ///
  /// In ar, this message translates to:
  /// **'تصفّح العيادات'**
  String get browseClinics;

  /// No description provided for @newConsultation.
  ///
  /// In ar, this message translates to:
  /// **'استشارة جديدة'**
  String get newConsultation;

  /// No description provided for @sendSymptoms.
  ///
  /// In ar, this message translates to:
  /// **'أرسل أعراضك لطبيب'**
  String get sendSymptoms;

  /// No description provided for @nextAppointment.
  ///
  /// In ar, this message translates to:
  /// **'موعدك القادم'**
  String get nextAppointment;

  /// No description provided for @viewAll.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get viewAll;

  /// No description provided for @activeConsultations.
  ///
  /// In ar, this message translates to:
  /// **'استشاراتك النشطة'**
  String get activeConsultations;

  /// No description provided for @draftSampleTitle.
  ///
  /// In ar, this message translates to:
  /// **'ألم في الأذن (مسودة)'**
  String get draftSampleTitle;

  /// No description provided for @draftSampleText.
  ///
  /// In ar, this message translates to:
  /// **'محفوظة على جهازك – ستُرسل عند عودة الاتصال'**
  String get draftSampleText;

  /// No description provided for @clinicsTitle.
  ///
  /// In ar, this message translates to:
  /// **'العيادات والنقاط الطبية'**
  String get clinicsTitle;

  /// No description provided for @searchClinic.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن عيادة أو طبيب'**
  String get searchClinic;

  /// No description provided for @all.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get all;

  /// No description provided for @filterClinics.
  ///
  /// In ar, this message translates to:
  /// **'عيادات'**
  String get filterClinics;

  /// No description provided for @filterFieldPoints.
  ///
  /// In ar, this message translates to:
  /// **'نقاط ميدانية'**
  String get filterFieldPoints;

  /// No description provided for @placesCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} أماكن'**
  String placesCount(int count);

  /// No description provided for @clinicDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل العيادة'**
  String get clinicDetailsTitle;

  /// No description provided for @address.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get address;

  /// No description provided for @workingHours.
  ///
  /// In ar, this message translates to:
  /// **'ساعات العمل'**
  String get workingHours;

  /// No description provided for @phone.
  ///
  /// In ar, this message translates to:
  /// **'الهاتف'**
  String get phone;

  /// No description provided for @infoUpdatedBy.
  ///
  /// In ar, this message translates to:
  /// **'آخر تحديث للمعلومات: {time} بواسطة إدارة العيادة'**
  String infoUpdatedBy(String time);

  /// No description provided for @openInMaps.
  ///
  /// In ar, this message translates to:
  /// **'فتح الموقع في الخرائط'**
  String get openInMaps;

  /// No description provided for @clinicDoctors.
  ///
  /// In ar, this message translates to:
  /// **'أطباء العيادة ({count})'**
  String clinicDoctors(int count);

  /// No description provided for @doctorProfileTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملف الطبيب'**
  String get doctorProfileTitle;

  /// No description provided for @bookAt.
  ///
  /// In ar, this message translates to:
  /// **'احجز {time}'**
  String bookAt(String time);

  /// No description provided for @sendConsultation.
  ///
  /// In ar, this message translates to:
  /// **'أرسل استشارة'**
  String get sendConsultation;

  /// No description provided for @doctorSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'طب عام · عيادة الشفاء التخصصية'**
  String get doctorSubtitle;

  /// No description provided for @verifiedDoctor.
  ///
  /// In ar, this message translates to:
  /// **'طبيب موثّق من إدارة العيادة'**
  String get verifiedDoctor;

  /// No description provided for @about.
  ///
  /// In ar, this message translates to:
  /// **'نبذة'**
  String get about;

  /// No description provided for @doctorAbout.
  ///
  /// In ar, this message translates to:
  /// **'خبرة 12 عامًا في الطب العام ومتابعة الأمراض المزمنة.'**
  String get doctorAbout;

  /// No description provided for @availableSlots.
  ///
  /// In ar, this message translates to:
  /// **'المواعيد المتاحة'**
  String get availableSlots;

  /// No description provided for @today.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In ar, this message translates to:
  /// **'غدًا'**
  String get tomorrow;

  /// No description provided for @bookingTitle.
  ///
  /// In ar, this message translates to:
  /// **'حجز موعد'**
  String get bookingTitle;

  /// No description provided for @confirmBooking.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الحجز'**
  String get confirmBooking;

  /// No description provided for @doctor.
  ///
  /// In ar, this message translates to:
  /// **'الطبيب'**
  String get doctor;

  /// No description provided for @clinic.
  ///
  /// In ar, this message translates to:
  /// **'العيادة'**
  String get clinic;

  /// No description provided for @date.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get date;

  /// No description provided for @availableTime.
  ///
  /// In ar, this message translates to:
  /// **'الوقت المتاح'**
  String get availableTime;

  /// No description provided for @visitReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الزيارة'**
  String get visitReason;

  /// No description provided for @visitReasonHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: متابعة الصداع وقياس الضغط'**
  String get visitReasonHint;

  /// No description provided for @bookingInfo.
  ///
  /// In ar, this message translates to:
  /// **'يُثبَّت الموعد بعد تأكيد إدارة العيادة، وسيصلك إشعار.'**
  String get bookingInfo;

  /// No description provided for @slotTakenTitle.
  ///
  /// In ar, this message translates to:
  /// **'هذا الموعد لم يعد متاحًا'**
  String get slotTakenTitle;

  /// No description provided for @slotTakenText.
  ///
  /// In ar, this message translates to:
  /// **'حجز مريض آخر هذا الوقت قبل لحظات. اختر وقتًا آخر من المواعيد المتاحة.'**
  String get slotTakenText;

  /// No description provided for @chooseAnotherTime.
  ///
  /// In ar, this message translates to:
  /// **'اختيار وقت آخر'**
  String get chooseAnotherTime;

  /// No description provided for @close.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get close;

  /// No description provided for @bookingSentTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال طلب الحجز'**
  String get bookingSentTitle;

  /// No description provided for @bookingSentText.
  ///
  /// In ar, this message translates to:
  /// **'طلبك بانتظار تأكيد إدارة العيادة. سنرسل لك إشعارًا عند التأكيد.'**
  String get bookingSentText;

  /// No description provided for @appointment.
  ///
  /// In ar, this message translates to:
  /// **'الموعد'**
  String get appointment;

  /// No description provided for @bookingNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم الحجز'**
  String get bookingNumber;

  /// No description provided for @viewAppointment.
  ///
  /// In ar, this message translates to:
  /// **'عرض تفاصيل الموعد'**
  String get viewAppointment;

  /// No description provided for @backHome.
  ///
  /// In ar, this message translates to:
  /// **'العودة للرئيسية'**
  String get backHome;

  /// No description provided for @consultationSent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الاستشارة بنجاح'**
  String get consultationSent;

  /// No description provided for @ok.
  ///
  /// In ar, this message translates to:
  /// **'حسنًا'**
  String get ok;

  /// No description provided for @deleteDraft.
  ///
  /// In ar, this message translates to:
  /// **'حذف المسودة'**
  String get deleteDraft;

  /// No description provided for @sendConsultationButton.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الاستشارة'**
  String get sendConsultationButton;

  /// No description provided for @savedAsDraft.
  ///
  /// In ar, this message translates to:
  /// **'محفوظة كمسودة'**
  String get savedAsDraft;

  /// No description provided for @draftText.
  ///
  /// In ar, this message translates to:
  /// **'حُفظت الاستشارة على جهازك، وستُرسل تلقائيًا عند عودة الاتصال، وسيصلك إشعار.'**
  String get draftText;

  /// No description provided for @notForEmergencies.
  ///
  /// In ar, this message translates to:
  /// **'ليس للطوارئ'**
  String get notForEmergencies;

  /// No description provided for @emergencyText.
  ///
  /// In ar, this message translates to:
  /// **'هذا التطبيق ليس للحالات الطارئة. في الطوارئ اتصل بالإسعاف 101 أو توجّه لأقرب مستشفى.'**
  String get emergencyText;

  /// No description provided for @changeDoctor.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الطبيب'**
  String get changeDoctor;

  /// No description provided for @mainComplaint.
  ///
  /// In ar, this message translates to:
  /// **'الشكوى الرئيسية'**
  String get mainComplaint;

  /// No description provided for @mainComplaintHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: صداع مستمر'**
  String get mainComplaintHint;

  /// No description provided for @symptoms.
  ///
  /// In ar, this message translates to:
  /// **'الأعراض'**
  String get symptoms;

  /// No description provided for @symptomsHint.
  ///
  /// In ar, this message translates to:
  /// **'صف الأعراض بالتفصيل'**
  String get symptomsHint;

  /// No description provided for @duration.
  ///
  /// In ar, this message translates to:
  /// **'مدة الأعراض'**
  String get duration;

  /// No description provided for @choose.
  ///
  /// In ar, this message translates to:
  /// **'اختر'**
  String get choose;

  /// No description provided for @notesOptional.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات إضافية (اختياري)'**
  String get notesOptional;

  /// No description provided for @notesHint.
  ///
  /// In ar, this message translates to:
  /// **'أدوية تتناولها، أمراض مزمنة…'**
  String get notesHint;

  /// No description provided for @notes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get notes;

  /// No description provided for @attachments.
  ///
  /// In ar, this message translates to:
  /// **'المرفقات'**
  String get attachments;

  /// No description provided for @compressedInfo.
  ///
  /// In ar, this message translates to:
  /// **'{size} م.ب · تم الضغط من {original} م.ب'**
  String compressedInfo(String size, String original);

  /// No description provided for @uploading.
  ///
  /// In ar, this message translates to:
  /// **'جارٍ الرفع… {percent}%'**
  String uploading(int percent);

  /// No description provided for @fileRejected.
  ///
  /// In ar, this message translates to:
  /// **'نوع غير مدعوم. المسموح: PDF أو JPEG أو PNG حتى 10 م.ب'**
  String get fileRejected;

  /// No description provided for @attachFile.
  ///
  /// In ar, this message translates to:
  /// **'إرفاق ملف طبي'**
  String get attachFile;

  /// No description provided for @allowedFiles.
  ///
  /// In ar, this message translates to:
  /// **'PDF أو JPEG أو PNG – حتى 10 م.ب'**
  String get allowedFiles;

  /// No description provided for @consultationDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الاستشارة'**
  String get consultationDetailsTitle;

  /// No description provided for @sentAgo.
  ///
  /// In ar, this message translates to:
  /// **'أُرسلت قبل {time}'**
  String sentAgo(String time);

  /// No description provided for @complaintAndSymptoms.
  ///
  /// In ar, this message translates to:
  /// **'الشكوى والأعراض'**
  String get complaintAndSymptoms;

  /// No description provided for @doctorNeedsInfo.
  ///
  /// In ar, this message translates to:
  /// **'الطبيب يطلب معلومات إضافية'**
  String get doctorNeedsInfo;

  /// No description provided for @doctorRecommendsVisit.
  ///
  /// In ar, this message translates to:
  /// **'يوصي الطبيب بزيارة العيادة'**
  String get doctorRecommendsVisit;

  /// No description provided for @bookNow.
  ///
  /// In ar, this message translates to:
  /// **'احجز موعدًا الآن'**
  String get bookNow;

  /// No description provided for @writeMessage.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رسالة…'**
  String get writeMessage;

  /// No description provided for @historyTitle.
  ///
  /// In ar, this message translates to:
  /// **'السجل'**
  String get historyTitle;

  /// No description provided for @consultations.
  ///
  /// In ar, this message translates to:
  /// **'الاستشارات'**
  String get consultations;

  /// No description provided for @appointments.
  ///
  /// In ar, this message translates to:
  /// **'المواعيد'**
  String get appointments;

  /// No description provided for @emptyConsultationsTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد استشارات بعد'**
  String get emptyConsultationsTitle;

  /// No description provided for @emptyConsultationsText.
  ///
  /// In ar, this message translates to:
  /// **'عندما ترسل استشارة لطبيب ستظهر هنا مع حالتها.'**
  String get emptyConsultationsText;

  /// No description provided for @startConsultation.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ استشارة جديدة'**
  String get startConsultation;

  /// No description provided for @upcoming.
  ///
  /// In ar, this message translates to:
  /// **'قادمة'**
  String get upcoming;

  /// No description provided for @completedFilter.
  ///
  /// In ar, this message translates to:
  /// **'مكتملة'**
  String get completedFilter;

  /// No description provided for @cancelledFilter.
  ///
  /// In ar, this message translates to:
  /// **'ملغاة'**
  String get cancelledFilter;

  /// No description provided for @periodLast3Months.
  ///
  /// In ar, this message translates to:
  /// **'الفترة: آخر 3 أشهر'**
  String get periodLast3Months;

  /// No description provided for @noResults.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد نتائج'**
  String get noResults;

  /// No description provided for @noResultsText.
  ///
  /// In ar, this message translates to:
  /// **'جرّب تغيير الفلاتر أو الفترة الزمنية.'**
  String get noResultsText;

  /// No description provided for @appointmentDetailsTitle.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل الموعد'**
  String get appointmentDetailsTitle;

  /// No description provided for @cancelAppointment.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الموعد'**
  String get cancelAppointment;

  /// No description provided for @cancelTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الموعد؟'**
  String get cancelTitle;

  /// No description provided for @cancelText.
  ///
  /// In ar, this message translates to:
  /// **'سيُلغى موعدك ويصبح الوقت متاحًا لمرضى آخرين.'**
  String get cancelText;

  /// No description provided for @yesCancel.
  ///
  /// In ar, this message translates to:
  /// **'نعم، ألغِ الموعد'**
  String get yesCancel;

  /// No description provided for @goBack.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get goBack;

  /// No description provided for @appointmentCancelled.
  ///
  /// In ar, this message translates to:
  /// **'تم إلغاء الموعد'**
  String get appointmentCancelled;

  /// No description provided for @cancelRule.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك إلغاء الموعد قبل موعده بساعتين على الأقل.'**
  String get cancelRule;

  /// No description provided for @notificationsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notificationsTitle;

  /// No description provided for @notifConfirmedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد موعدك'**
  String get notifConfirmedTitle;

  /// No description provided for @notifConfirmedText.
  ///
  /// In ar, this message translates to:
  /// **'أصبح موعدك القادم مؤكدًا.'**
  String get notifConfirmedText;

  /// No description provided for @notifReplyTitle.
  ///
  /// In ar, this message translates to:
  /// **'رد جديد على استشارتك'**
  String get notifReplyTitle;

  /// No description provided for @notifReplyText.
  ///
  /// In ar, this message translates to:
  /// **'لديك رد جديد من طبيبك. افتح التطبيق لقراءته.'**
  String get notifReplyText;

  /// No description provided for @notifInfoTitle.
  ///
  /// In ar, this message translates to:
  /// **'مطلوب معلومات إضافية'**
  String get notifInfoTitle;

  /// No description provided for @notifInfoText.
  ///
  /// In ar, this message translates to:
  /// **'طلب طبيبك معلومات إضافية لاستكمال المراجعة.'**
  String get notifInfoText;

  /// No description provided for @notifDraftTitle.
  ///
  /// In ar, this message translates to:
  /// **'أُرسلت المسودة'**
  String get notifDraftTitle;

  /// No description provided for @notifDraftText.
  ///
  /// In ar, this message translates to:
  /// **'أُرسلت استشارتك المحفوظة تلقائيًا بعد عودة الاتصال.'**
  String get notifDraftText;

  /// No description provided for @notifCancelTitle.
  ///
  /// In ar, this message translates to:
  /// **'أُلغي موعد'**
  String get notifCancelTitle;

  /// No description provided for @notifCancelText.
  ///
  /// In ar, this message translates to:
  /// **'أُلغي أحد مواعيدك من قبل العيادة.'**
  String get notifCancelText;

  /// No description provided for @notifPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'لا تحتوي الإشعارات على أي تفاصيل طبية حفاظًا على خصوصيتك.'**
  String get notifPrivacy;

  /// No description provided for @yesterday.
  ///
  /// In ar, this message translates to:
  /// **'أمس'**
  String get yesterday;

  /// No description provided for @myAccount.
  ///
  /// In ar, this message translates to:
  /// **'حسابي'**
  String get myAccount;

  /// No description provided for @editProfile.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الملف الشخصي'**
  String get editProfile;

  /// No description provided for @changePassword.
  ///
  /// In ar, this message translates to:
  /// **'تغيير كلمة المرور'**
  String get changePassword;

  /// No description provided for @notificationSettings.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات الإشعارات'**
  String get notificationSettings;

  /// No description provided for @privacyPolicy.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get privacyPolicy;

  /// No description provided for @serviceLimits.
  ///
  /// In ar, this message translates to:
  /// **'حدود الخدمة'**
  String get serviceLimits;

  /// No description provided for @logout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get logout;

  /// No description provided for @saveChanges.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التغييرات'**
  String get saveChanges;

  /// No description provided for @changesSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ التغييرات'**
  String get changesSaved;

  /// No description provided for @changePhoto.
  ///
  /// In ar, this message translates to:
  /// **'تغيير الصورة'**
  String get changePhoto;

  /// No description provided for @emailLocked.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تغيير البريد الإلكتروني من التطبيق.'**
  String get emailLocked;

  /// No description provided for @birthDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الميلاد'**
  String get birthDate;

  /// No description provided for @gender.
  ///
  /// In ar, this message translates to:
  /// **'الجنس'**
  String get gender;

  /// No description provided for @female.
  ///
  /// In ar, this message translates to:
  /// **'أنثى'**
  String get female;

  /// No description provided for @area.
  ///
  /// In ar, this message translates to:
  /// **'المنطقة'**
  String get area;

  /// No description provided for @phoneOptional.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف (اختياري)'**
  String get phoneOptional;

  /// No description provided for @phoneError.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقمًا صحيحًا من 10 أرقام'**
  String get phoneError;

  /// No description provided for @updatePassword.
  ///
  /// In ar, this message translates to:
  /// **'تحديث كلمة المرور'**
  String get updatePassword;

  /// No description provided for @passwordChanged.
  ///
  /// In ar, this message translates to:
  /// **'تم تغيير كلمة المرور'**
  String get passwordChanged;

  /// No description provided for @passwordAdvice.
  ///
  /// In ar, this message translates to:
  /// **'استخدم كلمة مرور قوية لا تستخدمها في حسابات أخرى.'**
  String get passwordAdvice;

  /// No description provided for @currentPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الحالية'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الجديدة'**
  String get newPassword;

  /// No description provided for @passwordStrong.
  ///
  /// In ar, this message translates to:
  /// **'قوية · 8 أحرف على الأقل وتتضمن رقمًا'**
  String get passwordStrong;

  /// No description provided for @confirmNewPassword.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة المرور الجديدة'**
  String get confirmNewPassword;

  /// No description provided for @goodMorning.
  ///
  /// In ar, this message translates to:
  /// **'صباح الخير، {name}'**
  String goodMorning(String name);

  /// No description provided for @statNewConsultations.
  ///
  /// In ar, this message translates to:
  /// **'استشارات جديدة'**
  String get statNewConsultations;

  /// No description provided for @statTodayAppointments.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد اليوم'**
  String get statTodayAppointments;

  /// No description provided for @statAnsweredWeek.
  ///
  /// In ar, this message translates to:
  /// **'تم الرد هذا الأسبوع'**
  String get statAnsweredWeek;

  /// No description provided for @needsReview.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج مراجعتك'**
  String get needsReview;

  /// No description provided for @todayAppointments.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد اليوم'**
  String get todayAppointments;

  /// No description provided for @searchPatient.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم المريض أو الشكوى'**
  String get searchPatient;

  /// No description provided for @sortOldest.
  ///
  /// In ar, this message translates to:
  /// **'الترتيب: الأقدم أولًا'**
  String get sortOldest;

  /// No description provided for @reviewTitle.
  ///
  /// In ar, this message translates to:
  /// **'مراجعة الاستشارة'**
  String get reviewTitle;

  /// No description provided for @doctorEmergencyText.
  ///
  /// In ar, this message translates to:
  /// **'إن كانت الأعراض توحي بحالة طارئة، وجّه المريض فورًا للإسعاف 101 أو أقرب مستشفى.'**
  String get doctorEmergencyText;

  /// No description provided for @attachedFiles.
  ///
  /// In ar, this message translates to:
  /// **'الملفات المرفقة ({count})'**
  String attachedFiles(int count);

  /// No description provided for @conversation.
  ///
  /// In ar, this message translates to:
  /// **'المحادثة'**
  String get conversation;

  /// No description provided for @yourReply.
  ///
  /// In ar, this message translates to:
  /// **'ردّك على المريض'**
  String get yourReply;

  /// No description provided for @replyHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب توجيهك الطبي هنا…'**
  String get replyHint;

  /// No description provided for @sendReply.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الرد'**
  String get sendReply;

  /// No description provided for @replySent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الرد'**
  String get replySent;

  /// No description provided for @requestInfo.
  ///
  /// In ar, this message translates to:
  /// **'طلب معلومات'**
  String get requestInfo;

  /// No description provided for @recommendVisit.
  ///
  /// In ar, this message translates to:
  /// **'التوصية بزيارة'**
  String get recommendVisit;

  /// No description provided for @recommendTitle.
  ///
  /// In ar, this message translates to:
  /// **'التوصية بزيارة العيادة'**
  String get recommendTitle;

  /// No description provided for @recommendText.
  ///
  /// In ar, this message translates to:
  /// **'ستتغير حالة الاستشارة إلى «يوصى بزيارة»، ويظهر للمريض زر الحجز.'**
  String get recommendText;

  /// No description provided for @noteToPatient.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة للمريض'**
  String get noteToPatient;

  /// No description provided for @noteHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب هنا…'**
  String get noteHint;

  /// No description provided for @highPriority.
  ///
  /// In ar, this message translates to:
  /// **'تحديد كأولوية عالية'**
  String get highPriority;

  /// No description provided for @confirmRecommendation.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد التوصية'**
  String get confirmRecommendation;

  /// No description provided for @recommendationSent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال التوصية'**
  String get recommendationSent;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @requestInfoTitle.
  ///
  /// In ar, this message translates to:
  /// **'طلب معلومات إضافية'**
  String get requestInfoTitle;

  /// No description provided for @requestInfoText.
  ///
  /// In ar, this message translates to:
  /// **'ستتغير الحالة إلى «بانتظار المريض» ويصله إشعار بدون تفاصيل طبية.'**
  String get requestInfoText;

  /// No description provided for @whatIsNeeded.
  ///
  /// In ar, this message translates to:
  /// **'ما المطلوب من المريض؟'**
  String get whatIsNeeded;

  /// No description provided for @sendRequest.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الطلب'**
  String get sendRequest;

  /// No description provided for @requestSent.
  ///
  /// In ar, this message translates to:
  /// **'تم إرسال الطلب'**
  String get requestSent;

  /// No description provided for @scheduleSummary.
  ///
  /// In ar, this message translates to:
  /// **'الأربعاء 12 نوفمبر · {count} مواعيد'**
  String scheduleSummary(int count);

  /// No description provided for @freeSlot.
  ///
  /// In ar, this message translates to:
  /// **'وقت متاح – لا يوجد حجز'**
  String get freeSlot;

  /// No description provided for @verifiedAccount.
  ///
  /// In ar, this message translates to:
  /// **'حساب موثّق ومفعّل'**
  String get verifiedAccount;

  /// No description provided for @specialty.
  ///
  /// In ar, this message translates to:
  /// **'التخصص'**
  String get specialty;

  /// No description provided for @experience.
  ///
  /// In ar, this message translates to:
  /// **'سنوات الخبرة'**
  String get experience;

  /// No description provided for @licenseNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم المزاولة'**
  String get licenseNumber;

  /// No description provided for @adminOnlyFields.
  ///
  /// In ar, this message translates to:
  /// **'التخصص والعيادة ورقم المزاولة تعدّلها إدارة العيادة فقط.'**
  String get adminOnlyFields;

  /// No description provided for @editBio.
  ///
  /// In ar, this message translates to:
  /// **'تعديل النبذة والصورة'**
  String get editBio;

  /// No description provided for @adminTitle.
  ///
  /// In ar, this message translates to:
  /// **'لوحة الإدارة'**
  String get adminTitle;

  /// No description provided for @statTodayBookings.
  ///
  /// In ar, this message translates to:
  /// **'حجوزات اليوم'**
  String get statTodayBookings;

  /// No description provided for @statActiveDoctors.
  ///
  /// In ar, this message translates to:
  /// **'أطباء نشطون'**
  String get statActiveDoctors;

  /// No description provided for @needsAction.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج إجراء'**
  String get needsAction;

  /// No description provided for @taskVerifyDoctors.
  ///
  /// In ar, this message translates to:
  /// **'{count} أطباء بانتظار التحقق والتفعيل'**
  String taskVerifyDoctors(int count);

  /// No description provided for @taskConfirmBookings.
  ///
  /// In ar, this message translates to:
  /// **'{count} حجوزات بانتظار التأكيد'**
  String taskConfirmBookings(int count);

  /// No description provided for @taskUpdateClinic.
  ///
  /// In ar, this message translates to:
  /// **'حدّث معلومات العيادة'**
  String get taskUpdateClinic;

  /// No description provided for @manageSchedules.
  ///
  /// In ar, this message translates to:
  /// **'إدارة المواعيد'**
  String get manageSchedules;

  /// No description provided for @todayBookings.
  ///
  /// In ar, this message translates to:
  /// **'حجوزات اليوم'**
  String get todayBookings;

  /// No description provided for @clinicInfoTitle.
  ///
  /// In ar, this message translates to:
  /// **'معلومات العيادة'**
  String get clinicInfoTitle;

  /// No description provided for @clinicInfoNotice.
  ///
  /// In ar, this message translates to:
  /// **'يرى المرضى تاريخ آخر تحديث، فحدّث المعلومات عند أي تغيير.'**
  String get clinicInfoNotice;

  /// No description provided for @clinicName.
  ///
  /// In ar, this message translates to:
  /// **'اسم العيادة'**
  String get clinicName;

  /// No description provided for @placeType.
  ///
  /// In ar, this message translates to:
  /// **'نوع المكان'**
  String get placeType;

  /// No description provided for @detailedAddress.
  ///
  /// In ar, this message translates to:
  /// **'العنوان التفصيلي'**
  String get detailedAddress;

  /// No description provided for @mapLocation.
  ///
  /// In ar, this message translates to:
  /// **'الموقع على الخريطة'**
  String get mapLocation;

  /// No description provided for @pickLocation.
  ///
  /// In ar, this message translates to:
  /// **'اضغط لتحديد الموقع أو استخدم موقعي الحالي'**
  String get pickLocation;

  /// No description provided for @closed.
  ///
  /// In ar, this message translates to:
  /// **'مغلق'**
  String get closed;

  /// No description provided for @clinicPhone.
  ///
  /// In ar, this message translates to:
  /// **'هاتف العيادة'**
  String get clinicPhone;

  /// No description provided for @saveAndPublish.
  ///
  /// In ar, this message translates to:
  /// **'حفظ ونشر التحديث'**
  String get saveAndPublish;

  /// No description provided for @addDoctor.
  ///
  /// In ar, this message translates to:
  /// **'إضافة طبيب'**
  String get addDoctor;

  /// No description provided for @searchDoctor.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن طبيب'**
  String get searchDoctor;

  /// No description provided for @verifyActivate.
  ///
  /// In ar, this message translates to:
  /// **'تحقق وتفعيل'**
  String get verifyActivate;

  /// No description provided for @doctorActivated.
  ///
  /// In ar, this message translates to:
  /// **'تم تفعيل حساب الطبيب'**
  String get doctorActivated;

  /// No description provided for @viewDocuments.
  ///
  /// In ar, this message translates to:
  /// **'عرض الوثائق'**
  String get viewDocuments;

  /// No description provided for @edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get edit;

  /// No description provided for @suspend.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف'**
  String get suspend;

  /// No description provided for @reactivate.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تفعيل'**
  String get reactivate;

  /// No description provided for @addDoctorText.
  ///
  /// In ar, this message translates to:
  /// **'أدخل البريد الإلكتروني للطبيب. سيصله رابط لإنشاء كلمة المرور، ويبقى الحساب «بانتظار التحقق» حتى تفعّله.'**
  String get addDoctorText;

  /// No description provided for @doctorEmail.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني للطبيب'**
  String get doctorEmail;

  /// No description provided for @sendInvite.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الدعوة'**
  String get sendInvite;

  /// No description provided for @inviteSent.
  ///
  /// In ar, this message translates to:
  /// **'أُرسلت الدعوة. الحالة: بانتظار التحقق.'**
  String get inviteSent;

  /// No description provided for @emailUsed.
  ///
  /// In ar, this message translates to:
  /// **'هذا البريد مسجّل مسبقًا لحساب آخر.'**
  String get emailUsed;

  /// No description provided for @scheduleManagementTitle.
  ///
  /// In ar, this message translates to:
  /// **'إدارة المواعيد'**
  String get scheduleManagementTitle;

  /// No description provided for @booked.
  ///
  /// In ar, this message translates to:
  /// **'محجوز'**
  String get booked;

  /// No description provided for @free.
  ///
  /// In ar, this message translates to:
  /// **'متاح'**
  String get free;

  /// No description provided for @inactive.
  ///
  /// In ar, this message translates to:
  /// **'غير مفعّل'**
  String get inactive;

  /// No description provided for @addSlotTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة فترة'**
  String get addSlotTitle;

  /// No description provided for @addSlot.
  ///
  /// In ar, this message translates to:
  /// **'إضافة الفترة'**
  String get addSlot;

  /// No description provided for @from.
  ///
  /// In ar, this message translates to:
  /// **'من'**
  String get from;

  /// No description provided for @to.
  ///
  /// In ar, this message translates to:
  /// **'إلى'**
  String get to;

  /// No description provided for @overlapTitle.
  ///
  /// In ar, this message translates to:
  /// **'تداخل في المواعيد'**
  String get overlapTitle;

  /// No description provided for @overlapText.
  ///
  /// In ar, this message translates to:
  /// **'الفترة 10:15 ص – 10:45 ص تتداخل مع فترة 10:30 ص – 11:00 ص لنفس الطبيب. عدّل الوقت للمتابعة.'**
  String get overlapText;

  /// No description provided for @slotLength.
  ///
  /// In ar, this message translates to:
  /// **'مدة الموعد'**
  String get slotLength;

  /// No description provided for @minutes.
  ///
  /// In ar, this message translates to:
  /// **'{count} دقيقة'**
  String minutes(int count);

  /// No description provided for @allDoctors.
  ///
  /// In ar, this message translates to:
  /// **'كل الأطباء'**
  String get allDoctors;

  /// No description provided for @confirm.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد'**
  String get confirm;

  /// No description provided for @bookingConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'تم تأكيد الحجز'**
  String get bookingConfirmed;

  /// No description provided for @searchUser.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم أو البريد'**
  String get searchUser;

  /// No description provided for @patients.
  ///
  /// In ar, this message translates to:
  /// **'مرضى'**
  String get patients;

  /// No description provided for @doctors.
  ///
  /// In ar, this message translates to:
  /// **'أطباء'**
  String get doctors;

  /// No description provided for @rolePatient.
  ///
  /// In ar, this message translates to:
  /// **'مريض'**
  String get rolePatient;

  /// No description provided for @roleDoctor.
  ///
  /// In ar, this message translates to:
  /// **'طبيب'**
  String get roleDoctor;

  /// No description provided for @rolesNote.
  ///
  /// In ar, this message translates to:
  /// **'لا يمكن تغيير دور المستخدم من التطبيق. الحسابات الجديدة تُنشأ دائمًا كمريض، ويُضاف الأطباء عبر «إضافة طبيب».'**
  String get rolesNote;

  /// No description provided for @errorTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل البيانات'**
  String get errorTitle;

  /// No description provided for @errorText.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ أثناء الاتصال بالخادم. تحقق من الاتصال ثم حاول مرة أخرى.'**
  String get errorText;

  /// No description provided for @errorCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز الخطأ: {code}'**
  String errorCode(String code);

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @pendingTitle.
  ///
  /// In ar, this message translates to:
  /// **'حسابك بانتظار التحقق'**
  String get pendingTitle;

  /// No description provided for @pendingText.
  ///
  /// In ar, this message translates to:
  /// **'ستراجع إدارة العيادة بياناتك وتفعّل حسابك، وسيصلك إشعار عند التفعيل.'**
  String get pendingText;

  /// No description provided for @refreshStatus.
  ///
  /// In ar, this message translates to:
  /// **'تحديث الحالة'**
  String get refreshStatus;

  /// No description provided for @suspendedTitle.
  ///
  /// In ar, this message translates to:
  /// **'تم إيقاف حسابك'**
  String get suspendedTitle;

  /// No description provided for @suspendedText.
  ///
  /// In ar, this message translates to:
  /// **'أوقفت إدارة العيادة حسابك مؤقتًا، فلا يمكنك حجز مواعيد أو إرسال استشارات.'**
  String get suspendedText;

  /// No description provided for @contactClinic.
  ///
  /// In ar, this message translates to:
  /// **'التواصل مع العيادة'**
  String get contactClinic;

  /// No description provided for @errSlotPast.
  ///
  /// In ar, this message translates to:
  /// **'هذا الوقت انتهى. اختر وقتًا لاحقًا.'**
  String get errSlotPast;

  /// No description provided for @noInternet.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد اتصال بالإنترنت. حاول مرة أخرى.'**
  String get noInternet;

  /// No description provided for @genericError.
  ///
  /// In ar, this message translates to:
  /// **'حدث خطأ غير متوقع. حاول مرة أخرى.'**
  String get genericError;

  /// No description provided for @wrongCredentials.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني أو كلمة المرور غير صحيحة.'**
  String get wrongCredentials;

  /// No description provided for @tooManyRequests.
  ///
  /// In ar, this message translates to:
  /// **'محاولات كثيرة. انتظر قليلًا ثم حاول مرة أخرى.'**
  String get tooManyRequests;

  /// No description provided for @fieldRequired.
  ///
  /// In ar, this message translates to:
  /// **'هذا الحقل مطلوب'**
  String get fieldRequired;

  /// No description provided for @invalidEmail.
  ///
  /// In ar, this message translates to:
  /// **'أدخل بريدًا إلكترونيًا صحيحًا'**
  String get invalidEmail;

  /// No description provided for @nameTooShort.
  ///
  /// In ar, this message translates to:
  /// **'أدخل الاسم الكامل (3 أحرف على الأقل)'**
  String get nameTooShort;

  /// No description provided for @passwordsDontMatch.
  ///
  /// In ar, this message translates to:
  /// **'كلمتا المرور غير متطابقتين'**
  String get passwordsDontMatch;

  /// No description provided for @invalidNumber.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رقمًا صحيحًا'**
  String get invalidNumber;

  /// No description provided for @chooseDoctor.
  ///
  /// In ar, this message translates to:
  /// **'اختر الطبيب'**
  String get chooseDoctor;

  /// No description provided for @chooseDuration.
  ///
  /// In ar, this message translates to:
  /// **'اختر مدة الأعراض'**
  String get chooseDuration;

  /// No description provided for @durationToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get durationToday;

  /// No description provided for @duration1to3.
  ///
  /// In ar, this message translates to:
  /// **'1 – 3 أيام'**
  String get duration1to3;

  /// No description provided for @durationWeek.
  ///
  /// In ar, this message translates to:
  /// **'أسبوع تقريبًا'**
  String get durationWeek;

  /// No description provided for @durationMonth.
  ///
  /// In ar, this message translates to:
  /// **'شهر تقريبًا'**
  String get durationMonth;

  /// No description provided for @durationLonger.
  ///
  /// In ar, this message translates to:
  /// **'أكثر من شهر'**
  String get durationLonger;

  /// No description provided for @symptomsTooShort.
  ///
  /// In ar, this message translates to:
  /// **'اكتب وصفًا أوضح للأعراض (10 أحرف على الأقل)'**
  String get symptomsTooShort;

  /// No description provided for @fileTooBig.
  ///
  /// In ar, this message translates to:
  /// **'الملف أكبر من 10 م.ب'**
  String get fileTooBig;

  /// No description provided for @fileNotAdded.
  ///
  /// In ar, this message translates to:
  /// **'لم يُضف الملف'**
  String get fileNotAdded;

  /// No description provided for @fileOpenError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح الملف'**
  String get fileOpenError;

  /// No description provided for @messageSendError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إرسال الرسالة. حاول مرة أخرى.'**
  String get messageSendError;

  /// No description provided for @noMessages.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد رسائل بعد.'**
  String get noMessages;

  /// No description provided for @replyBelow.
  ///
  /// In ar, this message translates to:
  /// **'اكتب ردّك في خانة الرسائل أسفل الشاشة.'**
  String get replyBelow;

  /// No description provided for @patient.
  ///
  /// In ar, this message translates to:
  /// **'المريض'**
  String get patient;

  /// No description provided for @noUpcomingAppointments.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مواعيد قادمة.'**
  String get noUpcomingAppointments;

  /// No description provided for @chooseTime.
  ///
  /// In ar, this message translates to:
  /// **'اختر وقتًا'**
  String get chooseTime;

  /// No description provided for @noSlots.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مواعيد في هذا اليوم'**
  String get noSlots;

  /// No description provided for @noSlotsText.
  ///
  /// In ar, this message translates to:
  /// **'جرّب يومًا آخر، أو أرسل استشارة للطبيب.'**
  String get noSlotsText;

  /// No description provided for @noSlotsToday.
  ///
  /// In ar, this message translates to:
  /// **'لا مواعيد متاحة اليوم'**
  String get noSlotsToday;

  /// No description provided for @noDoctors.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد أطباء مفعّلون بعد.'**
  String get noDoctors;

  /// No description provided for @activeFilter.
  ///
  /// In ar, this message translates to:
  /// **'نشطة'**
  String get activeFilter;

  /// No description provided for @periodAll.
  ///
  /// In ar, this message translates to:
  /// **'كل الفترات'**
  String get periodAll;

  /// No description provided for @periodLastMonth.
  ///
  /// In ar, this message translates to:
  /// **'آخر شهر'**
  String get periodLastMonth;

  /// No description provided for @emptyAppointmentsTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مواعيد بعد'**
  String get emptyAppointmentsTitle;

  /// No description provided for @emptyAppointmentsText.
  ///
  /// In ar, this message translates to:
  /// **'عندما تحجز موعدًا سيظهر هنا مع حالته.'**
  String get emptyAppointmentsText;

  /// No description provided for @emptyNotificationsTitle.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد إشعارات'**
  String get emptyNotificationsTitle;

  /// No description provided for @male.
  ///
  /// In ar, this message translates to:
  /// **'ذكر'**
  String get male;

  /// No description provided for @areaHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: الرمال – غزة'**
  String get areaHint;

  /// No description provided for @aiTitle.
  ///
  /// In ar, this message translates to:
  /// **'مساعد طبيبك'**
  String get aiTitle;

  /// No description provided for @aiHomeHint.
  ///
  /// In ar, this message translates to:
  /// **'اسأل عن عيادة أو طبيب متاح، أو رتّب وصف أعراضك'**
  String get aiHomeHint;

  /// No description provided for @aiIntro.
  ///
  /// In ar, this message translates to:
  /// **'يساعدك المساعد في إيجاد العيادة والطبيب والموعد المناسب، وفي ترتيب وصف أعراضك قبل إرسال استشارة لطبيب حقيقي.'**
  String get aiIntro;

  /// No description provided for @aiNotDoctor.
  ///
  /// In ar, this message translates to:
  /// **'المساعد ليس طبيبًا'**
  String get aiNotDoctor;

  /// No description provided for @aiNotDoctorShort.
  ///
  /// In ar, this message translates to:
  /// **'مساعد آلي مجاني وليس طبيبًا، ولا يقدّم تشخيصًا.'**
  String get aiNotDoctorShort;

  /// No description provided for @aiConsent.
  ///
  /// In ar, this message translates to:
  /// **'لا يشخّص ولا يصف أدوية. يعمل داخل التطبيق ولا يرسل ما تكتبه لأي جهة خارجية، ولا تُحفظ المحادثة. الحجز تقوم به أنت من التطبيق.'**
  String get aiConsent;

  /// No description provided for @aiAgree.
  ///
  /// In ar, this message translates to:
  /// **'فهمت، ابدأ'**
  String get aiAgree;

  /// No description provided for @aiSuggest1.
  ///
  /// In ar, this message translates to:
  /// **'أريد طبيب أطفال متاحًا اليوم'**
  String get aiSuggest1;

  /// No description provided for @aiSuggest2.
  ///
  /// In ar, this message translates to:
  /// **'ما النقاط الطبية الميدانية في خان يونس؟'**
  String get aiSuggest2;

  /// No description provided for @aiSuggest3.
  ///
  /// In ar, this message translates to:
  /// **'ساعدني في وصف أعراضي قبل الاستشارة'**
  String get aiSuggest3;

  /// No description provided for @aiHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب سؤالك…'**
  String get aiHint;

  /// No description provided for @aiThinking.
  ///
  /// In ar, this message translates to:
  /// **'المساعد يكتب…'**
  String get aiThinking;

  /// No description provided for @aiDailyLimit.
  ///
  /// In ar, this message translates to:
  /// **'وصلت للحد اليومي للمساعد. حاول غدًا.'**
  String get aiDailyLimit;

  /// No description provided for @aiNotConfigured.
  ///
  /// In ar, this message translates to:
  /// **'المساعد غير مفعّل حاليًا.'**
  String get aiNotConfigured;

  /// No description provided for @callAmbulance.
  ///
  /// In ar, this message translates to:
  /// **'اتصل بالإسعاف 101'**
  String get callAmbulance;

  /// No description provided for @you.
  ///
  /// In ar, this message translates to:
  /// **'أنت'**
  String get you;

  /// No description provided for @doctorHomeSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'استشاراتك ومواعيدك اليوم'**
  String get doctorHomeSubtitle;

  /// No description provided for @nothingToReview.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد استشارات تنتظر المراجعة.'**
  String get nothingToReview;

  /// No description provided for @noAppointmentsToday.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد مواعيد في هذا اليوم.'**
  String get noAppointmentsToday;

  /// No description provided for @closeConsultation.
  ///
  /// In ar, this message translates to:
  /// **'إغلاق'**
  String get closeConsultation;

  /// No description provided for @consultationClosed.
  ///
  /// In ar, this message translates to:
  /// **'أُغلقت الاستشارة'**
  String get consultationClosed;

  /// No description provided for @scheduleCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} مواعيد'**
  String scheduleCount(int count);

  /// No description provided for @noClinicLinked.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عيادة مرتبطة بحسابك.'**
  String get noClinicLinked;

  /// No description provided for @latitude.
  ///
  /// In ar, this message translates to:
  /// **'خط العرض'**
  String get latitude;

  /// No description provided for @longitude.
  ///
  /// In ar, this message translates to:
  /// **'خط الطول'**
  String get longitude;

  /// No description provided for @hoursHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: السبت – الخميس، 8:00 ص – 2:00 م'**
  String get hoursHint;

  /// No description provided for @doctorSuspended.
  ///
  /// In ar, this message translates to:
  /// **'تم إيقاف حساب الطبيب'**
  String get doctorSuspended;

  /// No description provided for @doctorNameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: د. هبة النجار'**
  String get doctorNameHint;

  /// No description provided for @specialtyHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: طب أطفال'**
  String get specialtyHint;

  /// No description provided for @addDoctorPasswordNote.
  ///
  /// In ar, this message translates to:
  /// **'بعد الإضافة يفتح الطبيب التطبيق ويضغط «نسيت كلمة المرور؟» ليختار كلمة مروره، ثم ينتظر تفعيلك.'**
  String get addDoctorPasswordNote;

  /// No description provided for @slotAdded.
  ///
  /// In ar, this message translates to:
  /// **'تمت إضافة الفترة'**
  String get slotAdded;

  /// No description provided for @noSlotsThisDay.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فترات في هذا اليوم.'**
  String get noSlotsThisDay;

  /// No description provided for @activate.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل'**
  String get activate;

  /// No description provided for @deactivate.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف'**
  String get deactivate;

  /// No description provided for @overlapTextShort.
  ///
  /// In ar, this message translates to:
  /// **'هذه الفترة تتداخل مع فترة أخرى لنفس الطبيب. عدّل الوقت.'**
  String get overlapTextShort;

  /// No description provided for @overlapWith.
  ///
  /// In ar, this message translates to:
  /// **'تتداخل مع الفترة {time}. عدّل الوقت للمتابعة.'**
  String overlapWith(String time);

  /// No description provided for @next7Days.
  ///
  /// In ar, this message translates to:
  /// **'7 أيام'**
  String get next7Days;

  /// No description provided for @fromRecommendation.
  ///
  /// In ar, this message translates to:
  /// **'موصى به من استشارة'**
  String get fromRecommendation;

  /// No description provided for @markCompleted.
  ///
  /// In ar, this message translates to:
  /// **'تمّ الموعد'**
  String get markCompleted;

  /// No description provided for @markNoShow.
  ///
  /// In ar, this message translates to:
  /// **'لم يحضر'**
  String get markNoShow;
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
      <String>['ar'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
