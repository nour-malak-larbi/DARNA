// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navDashboard => 'لوحة المتابعة';

  @override
  String get navFamily => 'العائلة';

  @override
  String get navPlanner => 'المخطط';

  @override
  String get navProfile => 'حسابي';

  @override
  String get commonToday => 'اليوم';

  @override
  String get commonTomorrow => 'غدًا';

  @override
  String get commonOverdue => 'متأخر';

  @override
  String get statusUpcoming => 'قادمة';

  @override
  String get statusPaidRecorded => 'مدفوعة · مسجلة';

  @override
  String get statusOverdue => 'متأخرة';

  @override
  String get statusReview => 'للمراجعة';

  @override
  String get statusManual => 'يدوي';

  @override
  String get serviceElectricity => 'الكهرباء';

  @override
  String get serviceWater => 'الماء';

  @override
  String get serviceGas => 'الغاز';

  @override
  String get serviceRent => 'الإيجار';

  @override
  String get serviceHousingInstallments => 'أقساط السكن';

  @override
  String get recurrenceMonthly => 'شهريًا';

  @override
  String get recurrenceQuarterly => 'كل ثلاثة أشهر';

  @override
  String get recurrenceYearly => 'سنويًا';

  @override
  String get validationEmailOrPhone =>
      'يرجى إدخال بريدك الإلكتروني أو رقم هاتفك.';

  @override
  String get validationPassword => 'يرجى إدخال كلمة المرور.';

  @override
  String get validationFullName => 'يرجى إدخال اسمك الكامل.';

  @override
  String get validationPasswordRule => '8 أحرف على الأقل، منها حرف ورقم.';

  @override
  String get validationPasswordsMismatch => 'كلمتا المرور غير متطابقتين.';

  @override
  String get validationEmail => 'أدخل بريدًا إلكترونيًا صحيحًا.';

  @override
  String get validationAmount => 'أدخل مبلغًا أكبر من 0 دج.';

  @override
  String get validationBillName => 'أدخل اسم الفاتورة.';

  @override
  String get authLogIn => 'تسجيل الدخول';

  @override
  String get authEmailOrPhone => 'البريد الإلكتروني أو الهاتف';

  @override
  String get authPassword => 'كلمة المرور';

  @override
  String get welcomeHeadline => 'هدوء أكثر قليلًا.\nوبيت أكثر بكثير.';

  @override
  String get welcomeIntro =>
      'الفواتير وخطط العائلة ومصاريف كل يوم. مكان واحد مدروس ليمضي بيتكم معًا.';

  @override
  String get welcomeSharedSense => 'إحساس مشترك بالبيت';

  @override
  String get welcomeLessToKeep => 'أشياء أقل لتتذكرها.';

  @override
  String get welcomeBetterTogether => 'أفضل، معًا.';

  @override
  String get welcomeLittleThings => 'التفاصيل الصغيرة، تحت السيطرة.';

  @override
  String get welcomeClearBills => 'فواتير واضحة. مسؤوليات مشتركة.';

  @override
  String get welcomeGetStarted => 'ابدأ الآن';

  @override
  String get welcomeTagline => 'بيتك، بتنظيم أفضل.';

  @override
  String get loginWelcomeBack => 'مرحبًا بعودتك';

  @override
  String loginWelcomeBackName(String name) {
    return 'مرحبًا بعودتك\n$name';
  }

  @override
  String get loginSubtitle => 'مكان مألوف لكل ما يخص البيت.';

  @override
  String get loginForgotPassword => 'نسيت كلمة المرور؟';

  @override
  String get loginCreateAccountLink => 'جديد على دارنا؟ أنشئ حسابًا';

  @override
  String get loginPrivacyTitle => 'بيتك، معلوماتك';

  @override
  String get loginPrivacyBody =>
      'تابع مصاريفك دون ربط حساب بنكي. دارنا لا تحرك أموالك أبدًا.';

  @override
  String get registerEyebrow => 'أنشئ حسابك';

  @override
  String get registerTitle => 'أفسح المجال\nللهدوء';

  @override
  String get registerSubtitle =>
      'ابدأ بنفسك، وادعُ أهل بيتك عندما تكون مستعدًا.';

  @override
  String get registerFullName => 'الاسم الكامل';

  @override
  String get registerConfirmPassword => 'تأكيد كلمة المرور';

  @override
  String get registerTerms =>
      'بإنشاء حساب، فإنك توافق على شروط الاستخدام وسياسة الخصوصية. تجدهما في الإعدادات ← الخصوصية والحساب.';

  @override
  String get registerLoginLink => 'لديك حساب في دارنا؟ سجّل الدخول';

  @override
  String get registerCreateAccount => 'إنشاء حساب';

  @override
  String get forgotEyebrow => 'استعادة الحساب';

  @override
  String get forgotTitle => 'لنُعِدك إلى حسابك';

  @override
  String get forgotSubtitle =>
      'أدخل البريد الإلكتروني لحسابك، وسنرسل لك تعليمات إعادة تعيين كلمة المرور.';

  @override
  String get forgotEmailLabel => 'البريد الإلكتروني';

  @override
  String get forgotSend => 'إرسال التعليمات';

  @override
  String get forgotCheckInbox => 'تفقد بريدك';

  @override
  String forgotRequestedFor(String email) {
    return 'طُلبت تعليمات إعادة التعيين لـ $email. إذا كان هناك حساب، فستصلك رسالة قريبًا.';
  }

  @override
  String get forgotOpenLink =>
      'افتح الرابط الآمن في بريدك لاختيار كلمة مرور جديدة، ثم عد إلى تسجيل الدخول.';

  @override
  String get forgotBackToLogin => 'العودة إلى تسجيل الدخول';

  @override
  String get forgotNoEmail =>
      'لم تصلك رسالة؟ تفقد مجلد الرسائل غير المرغوب فيها أو أعد الإرسال بعد 60 ثانية.';

  @override
  String get homeGoodMorning => 'صباح الخير،';

  @override
  String get homeReminders => 'التذكيرات';

  @override
  String get homeAllCaughtUp => 'لا شيء ينتظرك.';

  @override
  String homeTaskSubtitle(String when, String who, String category) {
    return '$when · $who · البيت: $category';
  }

  @override
  String homeBillOverdue(String title) {
    return '$title متأخرة';
  }

  @override
  String homeBillDueToday(String title) {
    return '$title مستحقة اليوم';
  }

  @override
  String homeBillDueTomorrow(String title) {
    return '$title مستحقة غدًا';
  }

  @override
  String homeBillDueInDays(String title, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$title مستحقة بعد $days يومًا',
      few: '$title مستحقة بعد $days أيام',
      two: '$title مستحقة بعد يومين',
      one: '$title مستحقة بعد يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String homeTaskOverdue(String date, String who) {
    return 'متأخر · $date · $who';
  }

  @override
  String homeTaskToday(String who) {
    return 'اليوم · $who';
  }

  @override
  String get homeNextUpToday => 'التالي · اليوم';

  @override
  String get homeNextUpTomorrow => 'التالي · غدًا';

  @override
  String homeNextUpInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'التالي · بعد $days يومًا',
      few: 'التالي · بعد $days أيام',
      two: 'التالي · بعد يومين',
      one: 'التالي · بعد يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String homeBillDueOn(String title, String date) {
    return '$title مستحقة يوم $date';
  }

  @override
  String homeIsOnIt(String name) {
    return '$name يتكفل بها';
  }

  @override
  String get homeReviewBill => 'مراجعة الفاتورة';

  @override
  String get homeYourServices => 'خدماتك';

  @override
  String get homeAllBills => 'كل الفواتير';

  @override
  String get homeHousingShort => 'أقساط\nالسكن';

  @override
  String get homeAddObligation => 'أضف التزامًا';

  @override
  String get homeQuickAccess => 'وصول سريع';

  @override
  String get homeFamilySpace => 'فضاء العائلة';

  @override
  String get homeTodoList => 'المهام';

  @override
  String get homeSalary => 'توزيع\nالراتب';

  @override
  String get homeDontForget => 'لا تنسَ';

  @override
  String get homePlannerLink => 'المخطط ←';

  @override
  String billsEyebrow(String month) {
    return '$month · دج';
  }

  @override
  String get billsTitle => 'كل الفواتير';

  @override
  String get billsFindBill => 'ابحث عن فاتورة';

  @override
  String get billsSearchHint => 'اسم الخدمة أو الفاتورة';

  @override
  String get billsFilterAll => 'الكل';

  @override
  String get billsFilterUpcoming => 'قادمة';

  @override
  String get billsFilterPaid => 'مدفوعة';

  @override
  String get billsFilterOverdue => 'متأخرة';

  @override
  String get billsNoneYet => 'لا توجد فواتير بعد.';

  @override
  String billsNoMatch(String query) {
    return 'لا توجد فواتير تطابق «$query»';
  }

  @override
  String get billsUtilities => 'الخدمات';

  @override
  String get billsHomeObligations => 'التزامات البيت';

  @override
  String get billsStatusDisclaimer =>
      'حالة الدفع تعكس ما سجله أهل البيت، وليست تأكيدًا من المزوّد.';

  @override
  String billsMonthTotal(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'مجموع $month · $count فاتورة',
      few: 'مجموع $month · $count فواتير',
      two: 'مجموع $month · فاتورتان',
      one: 'مجموع $month · فاتورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String billsUnpaidCount(int count) {
    return 'غير مدفوعة · $count';
  }

  @override
  String billsPaidCount(int count) {
    return 'مدفوعة · $count';
  }

  @override
  String get billsAddBill => 'إضافة فاتورة';

  @override
  String get addBillEyebrow => 'إعداد الخدمة · 2 من 2';

  @override
  String addBillTitle(String service) {
    return 'فاتورة جديدة · $service';
  }

  @override
  String get addBillVariableUnpaid => 'مبلغ متغير · غير مدفوعة';

  @override
  String get addBillFixedUnpaid => 'مبلغ ثابت · غير مدفوعة';

  @override
  String addBillDueResponsible(String date, String name) {
    return 'الاستحقاق $date · المسؤول: $name';
  }

  @override
  String get addBillThisBillCaption => 'دج · هذه الفاتورة';

  @override
  String get addBillName => 'اسم الفاتورة';

  @override
  String get addBillProvider => 'المزوّد · اختياري';

  @override
  String get addBillReference => 'رقم الحساب / المرجع · اختياري';

  @override
  String get addBillExpected => 'المتوقع · دج';

  @override
  String get addBillThisBill => 'هذه الفاتورة · دج';

  @override
  String get addBillAmount => 'المبلغ · دج';

  @override
  String get addBillRecurrence => 'التكرار';

  @override
  String get addBillDueDate => 'تاريخ الاستحقاق';

  @override
  String get addBillReminder => 'التذكير';

  @override
  String get addBillDefaultReminder => 'قبل يومين · 9:00 صباحًا';

  @override
  String get addBillResponsible => 'الفرد المسؤول';

  @override
  String get addBillNotes => 'ملاحظات · اختياري';

  @override
  String get addBillVariableHelp =>
      'تتغير فواتير الخدمات كل شهر. المبلغ المتوقع تقدير للتخطيط، أما المبلغ الفعلي فيُستعمل لهذه الفاتورة. أدخل مبلغ الفاتورة القادمة عند وصولها.';

  @override
  String get addBillFixedHelp =>
      'الالتزامات الثابتة تتكرر بالمبلغ نفسه. يمكنك تعديله لاحقًا إذا تغيّر.';

  @override
  String get addBillRecordTitle => 'تسجيل خاص بك، وليس دفعًا للمزوّد';

  @override
  String get addBillRecordBody =>
      'احفظ هذه الفاتورة في بيتك. يمكنك تسجيل دفع خارجي لاحقًا. لا تمر أي أموال عبر دارنا.';

  @override
  String get addBillSave => 'حفظ الفاتورة';

  @override
  String get billDetailsCurrentBill => 'الفاتورة الحالية';

  @override
  String billDetailsDue(String date) {
    return 'الاستحقاق $date';
  }

  @override
  String billDetailsRecurrenceDay(String recurrence, int day) {
    return '$recurrence · يوم $day';
  }

  @override
  String get billDetailsReviewAlert => 'مراجعة التنبيه';

  @override
  String get billDetailsUnpaidUpcoming => 'غير مدفوعة · قادمة';

  @override
  String get billDetailsUnpaidOverdue => 'غير مدفوعة · متأخرة';

  @override
  String get billDetailsProvider => 'المزوّد';

  @override
  String get billDetailsReference => 'المرجع';

  @override
  String get billDetailsRecurrence => 'التكرار';

  @override
  String get billDetailsInstallments => 'الأقساط';

  @override
  String billDetailsInstallmentsRecorded(int paid, int total) {
    return 'سُجّل $paid من $total قسطًا';
  }

  @override
  String get billDetailsNotes => 'ملاحظات';

  @override
  String get billDetailsHistory => 'سجل الفاتورة الأخير';

  @override
  String get billDetailsShowLess => 'عرض أقل';

  @override
  String get billDetailsViewHistory => 'عرض السجل';

  @override
  String get billDetailsNoPayments => 'لم تُسجَّل أي دفعة بعد.';

  @override
  String billDetailsHistoryRow(String date, String name) {
    return '$date · دُفعت · $name';
  }

  @override
  String get billDetailsAverage => 'متوسط 3 أشهر';

  @override
  String billDetailsNextOccurrence(String date) {
    return 'الاستحقاق القادم · $date';
  }

  @override
  String billDetailsExpectedAround(String amount) {
    return 'المتوقع حوالي $amount. أدخل المبلغ الفعلي عند وصول الفاتورة.';
  }

  @override
  String billDetailsSameAmount(String amount) {
    return 'المبلغ نفسه: $amount.';
  }

  @override
  String get billDetailsWorthALook => 'تستحق نظرة';

  @override
  String billDetailsHigherThanUsual(String amount) {
    return 'أعلى من فاتورتك المعتادة بـ $amount';
  }

  @override
  String billDetailsComparedWithAverage(int percent, String average) {
    return '+$percent% مقارنة بمتوسطك البالغ $average. قد يفسر ذلك تغيّر في الاستهلاك أو الأسعار.';
  }

  @override
  String get billDetailsWhoTakesCare => 'من يتكفل بها؟';

  @override
  String get billDetailsAssign => 'تعيين';

  @override
  String billDetailsResponsibleDue(String date) {
    return 'المسؤول · الاستحقاق $date';
  }

  @override
  String get billDetailsReminderOn => 'التذكير مفعّل';

  @override
  String billDetailsReminderWhen(String date) {
    return '$date · 9:00 صباحًا · تعديل التذكير';
  }

  @override
  String get billDetailsRecordingNotPaying => 'التسجيل ليس دفعًا';

  @override
  String get billDetailsRecordingBody =>
      'تسجيل الدفع لا يدفع للمزوّد. ادفع أولًا بطريقتك المعتادة، ثم أضف تسجيل الدفع هنا.';

  @override
  String get billDetailsEditBill => 'تعديل الفاتورة';

  @override
  String get billDetailsMarkAsPaid => 'تحديد كمدفوعة';

  @override
  String get paymentRecorded => 'تم تسجيل الدفع';

  @override
  String get settingsEyebrow => 'الإعدادات';

  @override
  String get settingsTitle => 'البيت بيتك';

  @override
  String get settingsNudge => 'تذكير لطيف';

  @override
  String get settingsBillReminders => 'تذكيرات الفواتير';

  @override
  String get settingsBillRemindersSub => 'مفعّلة · قبل يومين، 9:00 صباحًا';

  @override
  String get settingsFamilyAssignments => 'مهام العائلة';

  @override
  String get settingsFamilyAssignmentsSub => 'عند مشاركة مسؤولية';

  @override
  String get settingsTasksEvents => 'المهام والمواعيد';

  @override
  String get settingsTasksEventsSub => 'في الوقت الذي تختاره';

  @override
  String get settingsWeeklySummary => 'ملخص أسبوعي للبيت';

  @override
  String get settingsWeeklySummarySub => 'نظرة هادئة كل أحد';

  @override
  String get settingsReminderTime => 'وقت التذكير الافتراضي';

  @override
  String get settingsReminderTimeSub => '9:00 صباحًا · إفريقيا/الجزائر';

  @override
  String get settingsPreferences => 'تفضيلاتك';

  @override
  String get settingsCurrency => 'العملة والمنطقة';

  @override
  String get settingsCurrencySub => 'دج · الجزائر';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsLanguagePhone => 'لغة الهاتف';

  @override
  String get settingsChooseLanguage => 'اختر اللغة';

  @override
  String get settingsPrivacyAccount => 'الخصوصية والحساب';

  @override
  String get settingsPrivacyData => 'الخصوصية والبيانات';

  @override
  String get settingsPrivacyDataSub => 'سجلاتك، تحت تصرفك';

  @override
  String get settingsSecurity => 'أمان الحساب';

  @override
  String get settingsSecuritySub => 'كلمة المرور والمساعدة في الدخول';

  @override
  String get settingsHelp => 'المساعدة والدعم';

  @override
  String get settingsHelpSub => 'أدلة وتواصل وملاحظات';

  @override
  String get settingsTerms => 'شروط الاستخدام';

  @override
  String get settingsTermsSub => 'كيف تعمل دارنا';

  @override
  String get settingsLogOut => 'تسجيل الخروج';

  @override
  String get settingsFooter => 'دارنا 1.0 · يدخلها المستخدم، ويتشاركها البيت.';

  @override
  String get messageBillUpdated => 'تم تحديث الفاتورة';

  @override
  String get messageResponsibilityAssigned => 'تم تعيين المسؤولية';

  @override
  String get messageSalaryComingSoon => 'تخطيط الراتب سيأتي بعد النسخة الأولى.';

  @override
  String get messageHelpComingSoon =>
      'المساعدة والدعم ستأتي بعد النسخة الأولى.';

  @override
  String get messageComingSoon => 'هذه الميزة ستأتي بعد النسخة الأولى.';

  @override
  String get billDetailsDeleteBill => 'حذف الفاتورة';

  @override
  String deleteBillTitle(String bill) {
    return 'حذف $bill؟';
  }

  @override
  String get deleteBillBody =>
      'ستُحذف الفاتورة وسجل مدفوعاتها من هذا الهاتف. لا يمكن التراجع عن ذلك.';

  @override
  String messageBillDeleted(String bill) {
    return 'تم حذف $bill';
  }

  @override
  String deleteTaskTitle(String task) {
    return 'حذف «$task»؟';
  }

  @override
  String get deleteTaskBody =>
      'ستُحذف المهمة من هذا الهاتف. لا يمكن التراجع عن ذلك.';

  @override
  String messageTaskDeleted(String task) {
    return 'تم حذف «$task»';
  }

  @override
  String get deleteTaskTooltip => 'حذف المهمة';

  @override
  String get deleteConfirm => 'حذف';

  @override
  String get deleteKeep => 'إبقاء';

  @override
  String get messageRemindersComingSoon =>
      'تذكيرات الفواتير ستأتي بعد النسخة الأولى.';

  @override
  String get messageProfileSaved => 'تم حفظ الملف الشخصي';

  @override
  String get logOutTitle => 'تسجيل الخروج من دارنا؟';

  @override
  String get logOutBody =>
      'سجلات بيتك محفوظة. يمكنك تسجيل الدخول مجددًا في أي وقت.';

  @override
  String get logOutStay => 'البقاء في دارنا';

  @override
  String get categoryTask => 'مهمة';

  @override
  String get categoryEvent => 'موعد';

  @override
  String get categoryPurchase => 'شراء';

  @override
  String get categoryBill => 'فاتورة';

  @override
  String get roleOwner => 'صاحب البيت';

  @override
  String get roleAdmin => 'مشرف';

  @override
  String get roleMember => 'فرد';

  @override
  String get commonUpcoming => 'قادم';

  @override
  String get commonCompleted => 'المنجزة';

  @override
  String get commonSave => 'حفظ';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get commonEmail => 'البريد الإلكتروني';

  @override
  String get commonPhone => 'الهاتف';

  @override
  String get commonYou => 'أنت';

  @override
  String get commonPaid => 'مدفوعة';

  @override
  String get commonUnpaid => 'غير مدفوعة';

  @override
  String get commonOpen => 'مفتوحة';

  @override
  String get commonDone => 'منجزة';

  @override
  String get commonType => 'النوع';

  @override
  String get commonDate => 'التاريخ';

  @override
  String get commonNotes => 'ملاحظات';

  @override
  String get commonAssignee => 'المكلّف';

  @override
  String get commonDue => 'الاستحقاق';

  @override
  String get commonResponsible => 'المسؤول';

  @override
  String get commonRepeats => 'التكرار';

  @override
  String commonBillCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فاتورة',
      few: '$count فواتير',
      two: 'فاتورتان',
      one: 'فاتورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String commonTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة',
      few: '$count مهام',
      two: 'مهمتان',
      one: 'مهمة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get validationTaskTitle => 'أعطِ المهمة عنوانًا.';

  @override
  String get validationName => 'أدخل اسمه.';

  @override
  String get validationYourName => 'أدخل اسمك.';

  @override
  String get validationAlreadyMember => 'هذا الشخص موجود في البيت بالفعل.';

  @override
  String get validationEmailTaken => 'هذا البريد يخص فردًا آخر.';

  @override
  String get chooseEyebrow => 'إضافة التزام · 1 من 2';

  @override
  String get chooseTitle => 'ماذا نضيف؟';

  @override
  String get chooseSubtitle => 'اختر خدمة، وسنحتفظ فقط بالتفاصيل المهمة لها.';

  @override
  String get chooseVariable => 'مبلغ متغير · متكرر أو لمرة واحدة';

  @override
  String get chooseFixedRecurring => 'مبلغ ثابت · متكرر';

  @override
  String get chooseFixedPlan => 'مبلغ ثابت · خطة تقسيط';

  @override
  String get chooseMadeFor => 'مصمم لبيتك';

  @override
  String get chooseMadeForBody =>
      'إضافة خدمة تنشئ سجل متابعة فقط. لا حاجة لربط حساب أو دفع.';

  @override
  String get billCreatedEyebrow => 'تم حفظ الفاتورة';

  @override
  String get billCreatedTitle => 'شيء أقل لتتذكره';

  @override
  String billCreatedOnList(String title) {
    return '$title في القائمة.';
  }

  @override
  String get billCreatedHouseholdSees =>
      'يرى أهل البيت الفاتورة ومن يتكفل بها.';

  @override
  String billCreatedSavedTo(String month) {
    return 'حُفظت في $month';
  }

  @override
  String billCreatedSummary(
    String bills,
    String total,
    String paid,
    String remaining,
  ) {
    return '$bills · المجموع $total. سُجّل $paid كمدفوع، ويبقى $remaining غير مدفوع.';
  }

  @override
  String get billCreatedViewDetails => 'عرض تفاصيل الفاتورة';

  @override
  String get billCreatedBackToAll => 'العودة إلى كل الفواتير';

  @override
  String editBillEyebrow(String month) {
    return 'تعديل الفاتورة · $month';
  }

  @override
  String editBillTitle(String service) {
    return 'تعديل · $service';
  }

  @override
  String editBillDue(String date) {
    return 'الاستحقاق $date';
  }

  @override
  String editBillDueAverage(String date, String average) {
    return 'الاستحقاق $date · المتوسط الأخير $average';
  }

  @override
  String editBillMonthPaid(String month) {
    return '$month · مدفوعة';
  }

  @override
  String editBillVariableAmount(String service) {
    return '$service · مبلغ متغير';
  }

  @override
  String editBillFixedAmount(String service) {
    return '$service · مبلغ ثابت';
  }

  @override
  String get editBillFootnote =>
      'التعديلات تغيّر هذا السجل فقط. الرجوع يُبقي الفاتورة كما هي.';

  @override
  String get editBillSave => 'حفظ التغييرات';

  @override
  String get payFootnote =>
      'بعد التأكيد تعود إلى تفاصيل الفاتورة مع هذا الدفع المسجل.';

  @override
  String get payTitle => 'تسجيل دفعة';

  @override
  String get payTheProvider => 'المزوّد';

  @override
  String get payAlreadyPaid => 'هل دفعت خارج دارنا؟';

  @override
  String payTrackingOnly(String provider) {
    return 'هذا يحدّث سجل المتابعة في بيتك فقط. دارنا لن ترسل مالًا ولن تدفع إلى $provider.';
  }

  @override
  String get payAmountPaid => 'المبلغ المدفوع خارجيًا · دج';

  @override
  String get payProviderReference => 'مرجع المزوّد';

  @override
  String get payDate => 'تاريخ الدفع';

  @override
  String get payRecordedBy => 'سجّله';

  @override
  String get payNote => 'ملاحظة / وصل خارجي · اختياري';

  @override
  String get payNoteHint => 'مثال: دُفعت في مكتب البريد';

  @override
  String get payAfterConfirm => 'بعد التأكيد';

  @override
  String payBillPaidRecorded(String title) {
    return '$title · مدفوعة · مسجلة';
  }

  @override
  String payMonthPaid(String month, int count, int total) {
    return 'مدفوعة في $month · $count من $total';
  }

  @override
  String payMonthUnpaid(String month, int count, int total) {
    return 'غير مدفوعة في $month · $count من $total';
  }

  @override
  String get payReminderStops =>
      'سيتوقف تذكير هذه الفاتورة، ويُحفظ الدفع في سجلها.';

  @override
  String get payConfirm => 'تأكيد تسجيل الدفع';

  @override
  String get dashTitle => 'الصورة الكاملة';

  @override
  String get dashRemaining => 'المتبقي للتسجيل هذا الشهر';

  @override
  String dashPaidBills(String bills) {
    return 'مدفوعة · $bills';
  }

  @override
  String dashUnpaidBills(String bills) {
    return 'غير مدفوعة · $bills';
  }

  @override
  String dashPercentPaid(int percent, String total) {
    return '$percent% من $total مسجلة كمدفوعة';
  }

  @override
  String get dashMonthlyPayments => 'المدفوعات الشهرية';

  @override
  String get dashRecordedSoFar => 'المسجل حتى الآن هذا الشهر';

  @override
  String dashPaymentsRecorded(int count) {
    return 'الدفعات المسجلة · $count';
  }

  @override
  String get dashStillToRecord => 'المتبقي للتسجيل';

  @override
  String dashInProgress(String month, String date) {
    return '¹ شهر $month جارٍ، حتى $date.  ·  دفعات سجلتها أنت، وليست عمليات بنكية.';
  }

  @override
  String dashInstallmentNote(int paid, int total, int left) {
    return 'سُجّلت $paid من $total دفعة · بقي $left.';
  }

  @override
  String dashNextDate(String date) {
    return ' القادمة: $date.';
  }

  @override
  String get dashHomeStep => 'بيت، خطوة بخطوة';

  @override
  String dashPaidToward(String total) {
    return 'المدفوع من $total';
  }

  @override
  String get dashRemainingShort => 'المتبقي';

  @override
  String get dashNextDue => 'الاستحقاقات القادمة';

  @override
  String get dashAllPaid => 'كل فواتير هذا الشهر مسجلة كمدفوعة.';

  @override
  String get dashViewDetails => 'عرض التفاصيل المالية';

  @override
  String get finIntro => 'نظرة واضحة على المخطط والمستحق وما سُجّل.';

  @override
  String get finTitle => 'التفاصيل المالية';

  @override
  String get finSalary => 'توزيع الراتب';

  @override
  String get finPlan => 'خطتك الشهرية';

  @override
  String get finPreview => 'معاينة · بعد النسخة الأولى';

  @override
  String get finIncome => 'الدخل · يدخله المستخدم';

  @override
  String get finAllocated => 'الميزانية الموزعة';

  @override
  String get finUnallocated => 'غير موزع';

  @override
  String finAllocatedOf(String allocated, String income) {
    return 'موزع $allocated من $income';
  }

  @override
  String finObligations(String month) {
    return 'التزامات $month';
  }

  @override
  String finUtilities(String bills) {
    return 'الخدمات · $bills';
  }

  @override
  String finRent(String bills) {
    return 'الإيجار · $bills';
  }

  @override
  String finHousing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'السكن · $count قسطًا',
      few: 'السكن · $count أقساط',
      two: 'السكن · قسطان',
      one: 'السكن · قسط واحد',
    );
    return '$_temp0';
  }

  @override
  String finTotal(String bills) {
    return 'المجموع · $bills';
  }

  @override
  String finPaidOf(int count, int total) {
    return 'مدفوعة · $count من $total';
  }

  @override
  String finUnpaidOf(int count, int total) {
    return 'غير مدفوعة · $count من $total';
  }

  @override
  String get finViewAll => 'عرض كل الفواتير';

  @override
  String finThrough(String date) {
    return 'حتى $date';
  }

  @override
  String get finSpending => 'المصاريف المسجلة';

  @override
  String get finNoPayments => 'لا دفعات مسجلة هذا الشهر بعد';

  @override
  String finPaidOn(String title, String date) {
    return '$title · دُفعت $date';
  }

  @override
  String finTotalThrough(String date) {
    return 'المجموع حتى $date';
  }

  @override
  String get finPlannedNotSpent => 'المخطط ليس هو المصروف';

  @override
  String get finPlannedBody =>
      'الميزانيات توزيعك الخاص. المصاريف تشمل الدفعات التي تسجلها فقط، ولا تُحسب الفواتير القادمة كمصروفة.';

  @override
  String get assignWhoCanHelp => 'من يمكنه المساعدة؟';

  @override
  String get assignWhatNeedsHand => 'ما الذي يحتاج إلى مساعدة؟';

  @override
  String assignWorkload(String bills, String tasks) {
    return '$bills قادمة · $tasks';
  }

  @override
  String assignYouWorkload(String load) {
    return 'أنت · $load';
  }

  @override
  String get assignAllPaid => 'كل الفواتير مسجلة كمدفوعة بالفعل.';

  @override
  String get assignChooseBill => 'اختر الفاتورة';

  @override
  String assignWillSee(String name) {
    return 'سيرى $name هذه المهمة';
  }

  @override
  String assignAlreadyResponsible(String name, String bill) {
    return '$name مسؤول بالفعل عن $bill.';
  }

  @override
  String assignMoves(String bill, String from, String to) {
    return 'تنتقل $bill من $from إلى $to. يبقى المبلغ وتاريخ الاستحقاق كما هما، ولا يتم أي دفع.';
  }

  @override
  String get assignWhatToBuy => 'ماذا نشتري';

  @override
  String get assignHintPurchase => 'مثال: خبز وحليب';

  @override
  String get assignHintTask => 'مثال: الاتصال بالسبّاك';

  @override
  String get assignDeadline => 'الموعد النهائي';

  @override
  String get assignNote => 'ملاحظة · اختياري';

  @override
  String get assignPurchaseAppears =>
      'يظهر الشراء في قائمة مهامه. لا تتحرك أي أموال.';

  @override
  String get assignTaskAppears =>
      'تظهر المهمة في قائمة مهامه. لا تتحرك أي أموال.';

  @override
  String get assignTitle => 'شارك مسؤولية';

  @override
  String get assignSubtitle => 'مساعدة صغيرة تخفف يوم الجميع.';

  @override
  String assignAssigningTo(String name) {
    return 'التعيين لـ $name';
  }

  @override
  String get assignConfirm => 'تأكيد التعيين';

  @override
  String memberSummary(String bills, String pending) {
    return '$bills · $pending';
  }

  @override
  String memberPendingTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مهمة معلقة',
      few: '$count مهام معلقة',
      two: 'مهمتان معلقتان',
      one: 'مهمة واحدة معلقة',
    );
    return '$_temp0';
  }

  @override
  String get memberPending => 'المعلقة';

  @override
  String memberNothingPending(String name) {
    return 'لا شيء معلق لـ $name.';
  }

  @override
  String get memberNoCompleted => 'لا مهام منجزة بعد.';

  @override
  String get memberYourShare => 'نصيبك من البيت.';

  @override
  String memberThanks(String name) {
    return 'شكرًا على مساعدتك يا $name.';
  }

  @override
  String memberNext(String date) {
    return 'القادم: $date';
  }

  @override
  String get memberAssignedBills => 'الفواتير المسندة';

  @override
  String memberNoBills(String name) {
    return 'لا فواتير مسندة إلى $name بعد.';
  }

  @override
  String memberStillToRecord(int count) {
    return '$count للتسجيل';
  }

  @override
  String memberCompletedOn(String date) {
    return 'أُنجزت $date';
  }

  @override
  String get memberLinkedPurchases => 'المشتريات المرتبطة';

  @override
  String memberNoPurchases(String name) {
    return 'لا مشتريات مسندة إلى $name بعد. يمكنك مشاركة مهمة تسوق من فضاء العائلة.';
  }

  @override
  String get memberAssignAnother => 'إسناد مسؤولية أخرى';

  @override
  String familyMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فردًا',
      few: '$count أفراد',
      two: 'فردان',
      one: 'فرد واحد',
    );
    return '$_temp0';
  }

  @override
  String familyPendingCount(int count) {
    return ' · $count معلقة';
  }

  @override
  String get familyEyebrow => 'فضاء العائلة';

  @override
  String get familyTagline => 'بيت مشترك. وقليل من التعاون.';

  @override
  String get familyInviteButton => '+ دعوة';

  @override
  String get familyAllRecorded => 'كل فواتير هذا الشهر مسجلة. تعاون رائع.';

  @override
  String familyCouldSomeoneHelp(String title, String date, String name) {
    return '$title مستحقة يوم $date. هل يمكن لأحد مساعدة $name هذا الأسبوع؟';
  }

  @override
  String get familyThisWeek => 'هذا الأسبوع، معًا';

  @override
  String get familyBillsToRecord => 'فواتير للتسجيل';

  @override
  String get familyOpenTasks => 'مهام مفتوحة';

  @override
  String get familyThisWeekFooter => 'هذا الأسبوع';

  @override
  String get familyAssign => 'إسناد مسؤولية';

  @override
  String get familyMembers => 'الأفراد';

  @override
  String get familyInvite => 'دعوة';

  @override
  String familyInvitationPending(String code) {
    return 'دعوة معلقة · $code';
  }

  @override
  String get familyWhoTakesCare => 'من يتكفل بماذا؟';

  @override
  String get familyAllPaid => 'كل الفواتير مسجلة كمدفوعة.';

  @override
  String familyPaidLine(String title, String amount, String name, String date) {
    return '$title · $amount · $name · أضيف الدفع $date';
  }

  @override
  String get familyLittleThings => 'التفاصيل الصغيرة، مشتركة';

  @override
  String get familyNothingOpen => 'لا شيء مفتوح. استمتع بالهدوء.';

  @override
  String familyWhenToday(String date) {
    return 'اليوم · $date';
  }

  @override
  String familyWhenTomorrow(String date) {
    return 'غدًا · $date';
  }

  @override
  String familyWhenOverdue(String date) {
    return 'متأخر · $date';
  }

  @override
  String get inviteIntro =>
      'ادعُ شخصًا تثق به ليرى الفواتير والخطط ومسؤوليات البيت.';

  @override
  String get inviteName => 'اسم الفرد';

  @override
  String get inviteSend => 'إنشاء الدعوة';

  @override
  String get inviteBackToFamily => 'العودة إلى فضاء العائلة';

  @override
  String inviteTo(String household) {
    return 'دعوة إلى $household';
  }

  @override
  String get inviteTitle => 'البيت أجمل بالمشاركة';

  @override
  String get inviteRole => 'الدور';

  @override
  String get inviteRoleMember => 'فرد من البيت';

  @override
  String get inviteRoleAdmin => 'مشرف · يدير الأفراد';

  @override
  String get inviteWhatTheySee => 'ما الذي يمكنه رؤيته';

  @override
  String get inviteWhatTheySeeBody =>
      'يمكن للأفراد رؤية سجلات البيت المشتركة وإضافة مهام وتسجيل دفعات خارجية. لا تُربط أي معلومات بنكية.';

  @override
  String get inviteSent => 'تم إنشاء الدعوة';

  @override
  String get invitePendingAcceptance => 'بانتظار القبول';

  @override
  String inviteShareCode(String code) {
    return 'شارك هذا الرمز: $code';
  }

  @override
  String invitePlaceAtHome(String name) {
    return 'مكان في البيت لـ $name.';
  }

  @override
  String inviteSentBody(String name) {
    return 'أرسل هذا الرمز إلى $name، عبر واتساب مثلًا. يدخله في فضاء العائلة › الانضمام إلى منزل ويظهر هنا بعد انضمامه. الرمز صالح لمرة واحدة.';
  }

  @override
  String get inviteShareButton => 'مشاركة الرمز';

  @override
  String get inviteCopyButton => 'نسخ الرمز';

  @override
  String get messageInviteCopied => 'تم نسخ رمز الدعوة';

  @override
  String get inviteShareSubject => 'انضم إلى منزلنا على دارنا';

  @override
  String inviteShareMessage(String name, String household, String code) {
    return 'مرحبًا $name! انضم إلى منزلنا «$household» على دارنا: افتح التطبيق، ثم فضاء العائلة › الانضمام إلى منزل، وأدخل الرمز $code. الرمز صالح لمرة واحدة.';
  }

  @override
  String get inviteStatus => 'حالة الدعوة';

  @override
  String get calBillBadge => 'فاتورة';

  @override
  String get calPaidBadge => 'مدفوعة';

  @override
  String calBillDue(String title) {
    return '$title مستحقة';
  }

  @override
  String calBillPaid(String title) {
    return '$title مدفوعة';
  }

  @override
  String get calEyebrow => 'مخطط البيت';

  @override
  String get calTitle => 'مكان لكل شيء';

  @override
  String get calWeekdays => 'ن,ث,ر,خ,ج,س,ح';

  @override
  String calLegendToday(String date) {
    return 'المحاط: اليوم، $date';
  }

  @override
  String get calLegendDot => 'النقطة: نشاط';

  @override
  String get calTodaySuffix => ' · اليوم';

  @override
  String calNothingPlanned(String date) {
    return 'لا شيء مخطط يوم $date.';
  }

  @override
  String get calComingUp => 'القادم';

  @override
  String get calNothingElse => 'لا شيء آخر قادم. استمتع بالهدوء.';

  @override
  String get calAddEvent => 'إضافة موعد';

  @override
  String createEyebrow(String household) {
    return '$household · المخطط';
  }

  @override
  String get createTitle => 'إنشاء مهمة';

  @override
  String get createFieldTitle => 'عنوان المهمة أو الموعد';

  @override
  String get createHint => 'مثال: قراءة العداد';

  @override
  String get createNotes => 'ملاحظات · اختياري';

  @override
  String get createInfoTitle => 'مهمة منزلية، وليست دفعًا للمزوّد';

  @override
  String get createInfoBody => 'احفظ المهمة في خطة بيتك. لا تتحرك أي أموال.';

  @override
  String get createButton => 'إنشاء المهمة';

  @override
  String get taskCreatedEyebrow => 'تم حفظ المهمة';

  @override
  String get taskCreatedTitle => 'مخطط بيتك خطا خطوة إلى الأمام';

  @override
  String taskCreatedOnList(String category) {
    return 'البيت: $category، في القائمة.';
  }

  @override
  String get taskCreatedHouseholdSees => 'يرى أهل البيت ما هو قادم.';

  @override
  String taskCreatedKind(String category) {
    return 'البيت: $category';
  }

  @override
  String taskCreatedSavedTo(String month) {
    return 'حُفظت في $month';
  }

  @override
  String get taskCreatedPlanKnows => 'خطة بيتك تعرف الآن هذه المهمة.';

  @override
  String get taskCreatedViewPlanner => 'عرض في المخطط';

  @override
  String get taskCreatedBack => 'العودة إلى قائمة المهام';

  @override
  String get todoEveryone => 'الجميع';

  @override
  String get todoMine => 'مهامي';

  @override
  String todoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أمرًا للقيام به. أيادٍ كثيرة للمساعدة.',
      few: '$count أمور للقيام بها. أيادٍ كثيرة للمساعدة.',
      two: 'أمران للقيام بهما. أيادٍ كثيرة للمساعدة.',
      one: 'أمر واحد للقيام به. أيادٍ كثيرة للمساعدة.',
      zero: 'كل شيء منجز. استمتع بالهدوء.',
    );
    return '$_temp0';
  }

  @override
  String todoCompletedLine(String date, String name) {
    return 'أُنجزت $date · $name';
  }

  @override
  String todoTodayLine(String kind, String name) {
    return 'اليوم · $kind · $name';
  }

  @override
  String todoOverdueLine(String date, String kind, String name) {
    return 'متأخرة · $date · $kind · $name';
  }

  @override
  String todoTodayTitle(String date) {
    return 'اليوم · $date';
  }

  @override
  String get todoEyebrow => 'قائمة مهام البيت';

  @override
  String get todoTitle => 'التفاصيل الصغيرة';

  @override
  String get todoWins => 'الإنجازات الصغيرة مهمة.';

  @override
  String get todoNoneCompleted =>
      'لم تُنجز أي مهمة هذا الشهر بعد. الأولى شعورها رائع.';

  @override
  String todoCompletedThisMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أُنجزت $count مهمة منزلية هذا الشهر. شكرًا على المواصلة.',
      few: 'أُنجزت $count مهام منزلية هذا الشهر. شكرًا على المواصلة.',
      two: 'أُنجزت مهمتان منزليتان هذا الشهر. شكرًا على المواصلة.',
      one: 'أُنجزت مهمة منزلية واحدة هذا الشهر. شكرًا على المواصلة.',
    );
    return '$_temp0';
  }

  @override
  String get todoAddTask => 'إضافة مهمة';

  @override
  String get profileTagline => 'دارنا · بيتك، بتنظيم أفضل.';

  @override
  String get profileEyebrow => 'الملف الشخصي';

  @override
  String get profileTitle => 'ركنك في البيت';

  @override
  String get profileNotAdded => 'غير مضاف';

  @override
  String get profileEditButton => 'تعديل الملف';

  @override
  String get profileEditTitle => 'تعديل الملف الشخصي';

  @override
  String get profilePhoneOptional => 'الهاتف · اختياري';

  @override
  String profileAnd(String first, String last) {
    return '$first و$last';
  }

  @override
  String profilePeople(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who · $count شخصًا يتشاركون اليوميات.',
      few: '$who · $count أشخاص يتشاركون اليوميات.',
      two: '$who · شخصان يتشاركان اليوميات.',
      one: '$who · شخص واحد يتشارك اليوميات.',
    );
    return '$_temp0';
  }

  @override
  String get profileOpenFamily => 'فتح فضاء العائلة';

  @override
  String get profileMakeYours => 'اجعل دارنا على مقاسك';

  @override
  String get profileSettings => 'الإعدادات';

  @override
  String get profileSettingsSub => 'التذكيرات والعملة واللغة والحساب';

  @override
  String get profileHelpSub => 'قليل من الإرشاد عند الحاجة';

  @override
  String get anomalyKicker => 'تغيّر محتمل · الكهرباء';

  @override
  String get anomalyTitle => 'فاتورة تستحق نظرة';

  @override
  String get anomalyInvestigateTitle => 'التحقق من الارتفاع';

  @override
  String anomalyDueLine(String month, String date) {
    return 'فاتورة $month · تستحق في $date';
  }

  @override
  String get anomalyHigherTitle => 'أعلى من متوسطك الأخير';

  @override
  String get anomalyHigherBody =>
      'هذا مجرد تنبيه لطيف وليس خطأً مؤكدًا. قد يكون هناك سبب عادي تمامًا.';

  @override
  String get anomalyHomeElectricity => 'كهرباء المنزل';

  @override
  String get anomalyUsualAvg => 'المتوسط المعتاد';

  @override
  String anomalyRecentAverage(String range) {
    return 'المتوسط الأخير · $range';
  }

  @override
  String anomalyBasedOn(String bills) {
    return 'بناءً على 3 فواتير مُدخلة يدويًا: $bills.';
  }

  @override
  String get anomalyExplainTitle => 'ما الذي قد يفسّر ذلك؟';

  @override
  String get anomalyExplainBody =>
      'قد يرفع المزيد من التبريد أو فترة فوترة أطول أو تغيّر التعريفة قيمة الفاتورة. راجع إدخالك وكشف المزوّد قبل أن تقرّر.';

  @override
  String get anomalyReviewBill => 'مراجعة الفاتورة';

  @override
  String get anomalyBackToAlert => 'العودة إلى التنبيه';

  @override
  String get anomalyMarkExpected => 'تحديد كمتوقَّعة';

  @override
  String get anomalyInvestigate => 'تحقّق';

  @override
  String anomalyMarkExpectedNote(String month) {
    return 'يُغلق «تحديد كمتوقَّعة» تنبيه $month هذا فقط. لا يغيّر المبلغ ولا يسجّل أي دفعة.';
  }

  @override
  String get anomalyInvestigateNote =>
      'المزيد من السياق يساعد. يمكن لأفراد الأسرة مناقشة الاستهلاك وعادات التبريد أو تغيّر فترة الفوترة.';

  @override
  String get salaryTitle => 'ضع خطة لدخلك';

  @override
  String get salaryIncomeLabel => 'الدخل الشهري للأسرة';

  @override
  String get salaryIncomeSource => 'أدخلته أنت · تعديل الدخل';

  @override
  String get salaryRemaining => 'المتبقي غير الموزّع';

  @override
  String salaryAllocatedPercent(int percent) {
    return 'موزّع $percent%';
  }

  @override
  String get salaryFlexibleNote =>
      'حافظ على المرونة — ليس على كل دينار أن يكون له دور الآن.';

  @override
  String salaryAllocatedTotal(String amount) {
    return '$amount موزّعة';
  }

  @override
  String salaryIncomeTotal(String amount) {
    return '$amount دخل';
  }

  @override
  String get salaryUtilities => 'المرافق';

  @override
  String get salaryUtilitiesSub => 'الكهرباء والماء والغاز';

  @override
  String get salaryRentSub => 'إيجار المسكن الشهري';

  @override
  String get salaryHousingSub => 'خطة سداد مسكن العائلة';

  @override
  String get salaryGroceries => 'المشتريات الغذائية';

  @override
  String get salaryGroceriesSub => 'ميزانية مشتريات المنزل';

  @override
  String get salaryOther => 'أخرى';

  @override
  String get salaryOtherSub => 'مرونة يومية';

  @override
  String get salaryYourAllocations => 'توزيعاتك';

  @override
  String get salaryEditAll => 'تعديل الكل';

  @override
  String get salaryRulesTitle => 'مالك، قواعدك';

  @override
  String get salaryRulesBody =>
      'المبالغ تحددها أنت وليست نسبًا ثابتة. هذه الخطة لا تنقل المال ولا تتصل بأي بنك ولا تدفع الفواتير تلقائيًا.';

  @override
  String get salaryEditAllocation => 'تعديل التوزيع';

  @override
  String get errorNoConnection =>
      'لا يوجد اتصال. تحقّق من الإنترنت وحاول مجددًا.';

  @override
  String get errorWrongPassword =>
      'البريد الإلكتروني أو كلمة المرور غير صحيحة.';

  @override
  String get errorEmailTaken =>
      'هذا البريد الإلكتروني مستخدم في حساب آخر. سجّل الدخول بدلًا من ذلك.';

  @override
  String get errorWeakPassword =>
      'كلمة المرور ضعيفة جدًا. اختر كلمة أطول تحتوي على حروف وأرقام.';

  @override
  String get errorEmailNotConfirmed =>
      'أكّد بريدك الإلكتروني أولًا: افتح الرابط الذي أرسلناه ثم سجّل الدخول.';

  @override
  String get errorUseEmail =>
      'استخدم بريدك الإلكتروني. تسجيل الدخول برقم الهاتف غير متاح بعد.';

  @override
  String get errorInvalidCode =>
      'هذا الرمز غير صحيح أو منتهي الصلاحية أو مستخدم من قبل.';

  @override
  String get errorNotAllowed =>
      'ليست لديك صلاحية القيام بذلك. اطلب ذلك من صاحب المنزل.';

  @override
  String get errorTooManyRequests =>
      'محاولات كثيرة جدًا. انتظر دقيقة ثم حاول مجددًا.';

  @override
  String get errorNeedsAccount =>
      'يتطلب هذا حسابًا على الإنترنت. التطبيق يعمل في وضع العرض التجريبي.';

  @override
  String get errorUnknown => 'حدث خطأ ما. يرجى المحاولة مرة أخرى.';

  @override
  String get familyJoinLink => 'لديك رمز دعوة؟ انضم إلى منزل';

  @override
  String get joinTitle => 'الانضمام إلى منزل';

  @override
  String get joinIntro =>
      'أدخل رمز الدعوة الذي وصلك. ستنضم إلى ذلك المنزل وترى أفراده.';

  @override
  String get joinCodeLabel => 'رمز الدعوة';

  @override
  String get joinButton => 'الانضمام إلى المنزل';

  @override
  String get joinValidation => 'أدخل رمز الدعوة.';

  @override
  String messageJoined(String household) {
    return 'انضممت إلى $household.';
  }

  @override
  String get todoShowAll => 'عرض كل المهام';

  @override
  String get holidayBadge => 'عطلة';

  @override
  String get holidayPublic => 'عطلة رسمية';

  @override
  String holidayLine(String name) {
    return 'عطلة رسمية · $name';
  }

  @override
  String get holidayNewYear => 'رأس السنة الميلادية';

  @override
  String get holidayYennayer => 'رأس السنة الأمازيغية (يناير)';

  @override
  String get holidayLabourDay => 'عيد العمال';

  @override
  String get holidayIndependence => 'عيد الاستقلال';

  @override
  String get holidayRevolution => 'عيد الثورة';

  @override
  String get settingsPush => 'الإشعارات الفورية';

  @override
  String get settingsPushPermission => 'الإذن';

  @override
  String get settingsPushAllowed => 'مسموح بها على هذا الهاتف';

  @override
  String get settingsPushDenied => 'محظورة. اسمح بها من إعدادات الهاتف';

  @override
  String get settingsPushNotAsked => 'غير مسموح بها بعد';

  @override
  String get settingsPushUnsupported => 'متاحة في تطبيق أندرويد';

  @override
  String get settingsPushAllow => 'السماح';

  @override
  String get settingsPushToken => 'رمز الجهاز';

  @override
  String get settingsPushNoToken => 'غير متوفر بعد';

  @override
  String get settingsPushCopy => 'نسخ';

  @override
  String get messageTokenCopied => 'تم نسخ الرمز';
}
