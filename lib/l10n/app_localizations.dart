import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get navFamily;

  /// No description provided for @navPlanner.
  ///
  /// In en, this message translates to:
  /// **'Planner'**
  String get navPlanner;

  /// No description provided for @navProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// No description provided for @commonToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get commonToday;

  /// No description provided for @commonTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get commonTomorrow;

  /// No description provided for @commonOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get commonOverdue;

  /// No description provided for @statusUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get statusUpcoming;

  /// No description provided for @statusPaidRecorded.
  ///
  /// In en, this message translates to:
  /// **'Paid · recorded'**
  String get statusPaidRecorded;

  /// No description provided for @statusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get statusOverdue;

  /// No description provided for @statusReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get statusReview;

  /// No description provided for @statusManual.
  ///
  /// In en, this message translates to:
  /// **'Manual'**
  String get statusManual;

  /// No description provided for @serviceElectricity.
  ///
  /// In en, this message translates to:
  /// **'Electricity'**
  String get serviceElectricity;

  /// No description provided for @serviceWater.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get serviceWater;

  /// No description provided for @serviceGas.
  ///
  /// In en, this message translates to:
  /// **'Gas'**
  String get serviceGas;

  /// No description provided for @serviceRent.
  ///
  /// In en, this message translates to:
  /// **'Rent'**
  String get serviceRent;

  /// No description provided for @serviceHousingInstallments.
  ///
  /// In en, this message translates to:
  /// **'Housing installments'**
  String get serviceHousingInstallments;

  /// No description provided for @recurrenceMonthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get recurrenceMonthly;

  /// No description provided for @recurrenceQuarterly.
  ///
  /// In en, this message translates to:
  /// **'Quarterly'**
  String get recurrenceQuarterly;

  /// No description provided for @recurrenceYearly.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get recurrenceYearly;

  /// No description provided for @validationEmailOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email or phone.'**
  String get validationEmailOrPhone;

  /// No description provided for @validationPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password.'**
  String get validationPassword;

  /// No description provided for @validationFullName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your full name.'**
  String get validationFullName;

  /// No description provided for @validationPasswordRule.
  ///
  /// In en, this message translates to:
  /// **'Use at least 8 characters, with a letter and number.'**
  String get validationPasswordRule;

  /// No description provided for @validationPasswordsMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get validationPasswordsMismatch;

  /// No description provided for @validationEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get validationEmail;

  /// No description provided for @validationAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than 0 DZD.'**
  String get validationAmount;

  /// No description provided for @validationBillName.
  ///
  /// In en, this message translates to:
  /// **'Enter a bill name.'**
  String get validationBillName;

  /// No description provided for @authLogIn.
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get authLogIn;

  /// No description provided for @authEmailOrPhone.
  ///
  /// In en, this message translates to:
  /// **'Email or phone'**
  String get authEmailOrPhone;

  /// No description provided for @authPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPassword;

  /// No description provided for @welcomeHeadline.
  ///
  /// In en, this message translates to:
  /// **'A little more calm.\nA lot more home.'**
  String get welcomeHeadline;

  /// No description provided for @welcomeIntro.
  ///
  /// In en, this message translates to:
  /// **'Bills, family plans and everyday finances. One thoughtful place to keep your household moving together.'**
  String get welcomeIntro;

  /// No description provided for @welcomeSharedSense.
  ///
  /// In en, this message translates to:
  /// **'A SHARED SENSE OF HOME'**
  String get welcomeSharedSense;

  /// No description provided for @welcomeLessToKeep.
  ///
  /// In en, this message translates to:
  /// **'Less to keep in mind.'**
  String get welcomeLessToKeep;

  /// No description provided for @welcomeBetterTogether.
  ///
  /// In en, this message translates to:
  /// **'Better, together.'**
  String get welcomeBetterTogether;

  /// No description provided for @welcomeLittleThings.
  ///
  /// In en, this message translates to:
  /// **'The little things, handled.'**
  String get welcomeLittleThings;

  /// No description provided for @welcomeClearBills.
  ///
  /// In en, this message translates to:
  /// **'Clear bills. Shared responsibilities.'**
  String get welcomeClearBills;

  /// No description provided for @welcomeGetStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get welcomeGetStarted;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'Your home, better managed.'**
  String get welcomeTagline;

  /// No description provided for @loginWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get loginWelcomeBack;

  /// No description provided for @loginWelcomeBackName.
  ///
  /// In en, this message translates to:
  /// **'Welcome back\n{name}'**
  String loginWelcomeBackName(String name);

  /// No description provided for @loginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A familiar place for everything home.'**
  String get loginSubtitle;

  /// No description provided for @loginForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get loginForgotPassword;

  /// No description provided for @loginCreateAccountLink.
  ///
  /// In en, this message translates to:
  /// **'New to Darna? Create an account'**
  String get loginCreateAccountLink;

  /// No description provided for @loginPrivacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your household, your information'**
  String get loginPrivacyTitle;

  /// No description provided for @loginPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'Track your finances without connecting a bank account. Darna never moves your money.'**
  String get loginPrivacyBody;

  /// No description provided for @registerEyebrow.
  ///
  /// In en, this message translates to:
  /// **'CREATE YOUR ACCOUNT'**
  String get registerEyebrow;

  /// No description provided for @registerTitle.
  ///
  /// In en, this message translates to:
  /// **'Make room\nfor calm'**
  String get registerTitle;

  /// No description provided for @registerSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Start with you. Bring your household along when you\'re ready.'**
  String get registerSubtitle;

  /// No description provided for @registerFullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get registerFullName;

  /// No description provided for @registerConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get registerConfirmPassword;

  /// No description provided for @registerTerms.
  ///
  /// In en, this message translates to:
  /// **'By creating an account, you agree to the Terms of Use and Privacy Policy. Find both in Settings → Privacy & account.'**
  String get registerTerms;

  /// No description provided for @registerLoginLink.
  ///
  /// In en, this message translates to:
  /// **'Already part of Darna? Log In'**
  String get registerLoginLink;

  /// No description provided for @registerCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get registerCreateAccount;

  /// No description provided for @forgotEyebrow.
  ///
  /// In en, this message translates to:
  /// **'ACCOUNT RECOVERY'**
  String get forgotEyebrow;

  /// No description provided for @forgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Let\'s get you back in'**
  String get forgotTitle;

  /// No description provided for @forgotSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your account email. We\'ll send instructions to reset your password.'**
  String get forgotSubtitle;

  /// No description provided for @forgotEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get forgotEmailLabel;

  /// No description provided for @forgotSend.
  ///
  /// In en, this message translates to:
  /// **'Send reset instructions'**
  String get forgotSend;

  /// No description provided for @forgotCheckInbox.
  ///
  /// In en, this message translates to:
  /// **'Check your inbox'**
  String get forgotCheckInbox;

  /// No description provided for @forgotRequestedFor.
  ///
  /// In en, this message translates to:
  /// **'Reset instructions have been requested for {email}. If there\'s an account, you\'ll receive an email shortly.'**
  String forgotRequestedFor(String email);

  /// No description provided for @forgotOpenLink.
  ///
  /// In en, this message translates to:
  /// **'Open the secure reset link in your email to choose a new password, then return to Log In.'**
  String get forgotOpenLink;

  /// No description provided for @forgotBackToLogin.
  ///
  /// In en, this message translates to:
  /// **'Back to Log In'**
  String get forgotBackToLogin;

  /// No description provided for @forgotNoEmail.
  ///
  /// In en, this message translates to:
  /// **'No email? Check your spam folder or resend instructions after 60 seconds.'**
  String get forgotNoEmail;

  /// No description provided for @homeGoodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning,'**
  String get homeGoodMorning;

  /// No description provided for @homeReminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get homeReminders;

  /// No description provided for @homeAllCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up.'**
  String get homeAllCaughtUp;

  /// No description provided for @homeTaskSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{when} · {who} · Household {category}'**
  String homeTaskSubtitle(String when, String who, String category);

  /// No description provided for @homeBillOverdue.
  ///
  /// In en, this message translates to:
  /// **'{title} is overdue'**
  String homeBillOverdue(String title);

  /// No description provided for @homeBillDueToday.
  ///
  /// In en, this message translates to:
  /// **'{title} due today'**
  String homeBillDueToday(String title);

  /// No description provided for @homeBillDueTomorrow.
  ///
  /// In en, this message translates to:
  /// **'{title} due tomorrow'**
  String homeBillDueTomorrow(String title);

  /// No description provided for @homeBillDueInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{{title} due in 1 day} other{{title} due in {days} days}}'**
  String homeBillDueInDays(String title, int days);

  /// No description provided for @homeTaskOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue · {date} · {who}'**
  String homeTaskOverdue(String date, String who);

  /// No description provided for @homeTaskToday.
  ///
  /// In en, this message translates to:
  /// **'Today · {who}'**
  String homeTaskToday(String who);

  /// No description provided for @homeNextUpToday.
  ///
  /// In en, this message translates to:
  /// **'NEXT UP · TODAY'**
  String get homeNextUpToday;

  /// No description provided for @homeNextUpTomorrow.
  ///
  /// In en, this message translates to:
  /// **'NEXT UP · TOMORROW'**
  String get homeNextUpTomorrow;

  /// No description provided for @homeNextUpInDays.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =1{NEXT UP · IN 1 DAY} other{NEXT UP · IN {days} DAYS}}'**
  String homeNextUpInDays(int days);

  /// No description provided for @homeBillDueOn.
  ///
  /// In en, this message translates to:
  /// **'{title} is due {date}'**
  String homeBillDueOn(String title, String date);

  /// No description provided for @homeIsOnIt.
  ///
  /// In en, this message translates to:
  /// **'{name} is on it'**
  String homeIsOnIt(String name);

  /// No description provided for @homeReviewBill.
  ///
  /// In en, this message translates to:
  /// **'Review bill'**
  String get homeReviewBill;

  /// No description provided for @homeYourServices.
  ///
  /// In en, this message translates to:
  /// **'Your services'**
  String get homeYourServices;

  /// No description provided for @homeAllBills.
  ///
  /// In en, this message translates to:
  /// **'All bills'**
  String get homeAllBills;

  /// No description provided for @homeHousingShort.
  ///
  /// In en, this message translates to:
  /// **'Housing\ninstallments'**
  String get homeHousingShort;

  /// No description provided for @homeAddObligation.
  ///
  /// In en, this message translates to:
  /// **'Add an obligation'**
  String get homeAddObligation;

  /// No description provided for @homeQuickAccess.
  ///
  /// In en, this message translates to:
  /// **'Quick access'**
  String get homeQuickAccess;

  /// No description provided for @homeFamilySpace.
  ///
  /// In en, this message translates to:
  /// **'Family Space'**
  String get homeFamilySpace;

  /// No description provided for @homeTodoList.
  ///
  /// In en, this message translates to:
  /// **'To-do List'**
  String get homeTodoList;

  /// No description provided for @homeSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary\nDistribution'**
  String get homeSalary;

  /// No description provided for @homeDontForget.
  ///
  /// In en, this message translates to:
  /// **'Don\'t forget'**
  String get homeDontForget;

  /// No description provided for @homePlannerLink.
  ///
  /// In en, this message translates to:
  /// **'Planner →'**
  String get homePlannerLink;

  /// No description provided for @billsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'{month} · DZD'**
  String billsEyebrow(String month);

  /// No description provided for @billsTitle.
  ///
  /// In en, this message translates to:
  /// **'All bills'**
  String get billsTitle;

  /// No description provided for @billsFindBill.
  ///
  /// In en, this message translates to:
  /// **'Find a bill'**
  String get billsFindBill;

  /// No description provided for @billsSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Enter service or bill name'**
  String get billsSearchHint;

  /// No description provided for @billsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get billsFilterAll;

  /// No description provided for @billsFilterUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get billsFilterUpcoming;

  /// No description provided for @billsFilterPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get billsFilterPaid;

  /// No description provided for @billsFilterOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get billsFilterOverdue;

  /// No description provided for @billsNoneYet.
  ///
  /// In en, this message translates to:
  /// **'No bills here yet.'**
  String get billsNoneYet;

  /// No description provided for @billsNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No bills match \"{query}\"'**
  String billsNoMatch(String query);

  /// No description provided for @billsUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get billsUtilities;

  /// No description provided for @billsHomeObligations.
  ///
  /// In en, this message translates to:
  /// **'Home obligations'**
  String get billsHomeObligations;

  /// No description provided for @billsStatusDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Payment status reflects records added by your household, not provider confirmation.'**
  String get billsStatusDisclaimer;

  /// No description provided for @billsMonthTotal.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{month} total · 1 bill} other{{month} total · {count} bills}}'**
  String billsMonthTotal(String month, int count);

  /// No description provided for @billsUnpaidCount.
  ///
  /// In en, this message translates to:
  /// **'Unpaid · {count}'**
  String billsUnpaidCount(int count);

  /// No description provided for @billsPaidCount.
  ///
  /// In en, this message translates to:
  /// **'Paid · {count}'**
  String billsPaidCount(int count);

  /// No description provided for @billsAddBill.
  ///
  /// In en, this message translates to:
  /// **'Add Bill'**
  String get billsAddBill;

  /// No description provided for @addBillEyebrow.
  ///
  /// In en, this message translates to:
  /// **'CONFIGURE SERVICE · 2 OF 2'**
  String get addBillEyebrow;

  /// No description provided for @addBillTitle.
  ///
  /// In en, this message translates to:
  /// **'Add {service} bill'**
  String addBillTitle(String service);

  /// No description provided for @addBillVariableUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Variable amount · unpaid'**
  String get addBillVariableUnpaid;

  /// No description provided for @addBillFixedUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Fixed amount · unpaid'**
  String get addBillFixedUnpaid;

  /// No description provided for @addBillDueResponsible.
  ///
  /// In en, this message translates to:
  /// **'Due {date} · {name} is responsible'**
  String addBillDueResponsible(String date, String name);

  /// No description provided for @addBillThisBillCaption.
  ///
  /// In en, this message translates to:
  /// **'DZD · this bill'**
  String get addBillThisBillCaption;

  /// No description provided for @addBillName.
  ///
  /// In en, this message translates to:
  /// **'Bill name'**
  String get addBillName;

  /// No description provided for @addBillProvider.
  ///
  /// In en, this message translates to:
  /// **'Provider · optional'**
  String get addBillProvider;

  /// No description provided for @addBillReference.
  ///
  /// In en, this message translates to:
  /// **'Account / reference · optional'**
  String get addBillReference;

  /// No description provided for @addBillExpected.
  ///
  /// In en, this message translates to:
  /// **'Expected · DZD'**
  String get addBillExpected;

  /// No description provided for @addBillThisBill.
  ///
  /// In en, this message translates to:
  /// **'This bill · DZD'**
  String get addBillThisBill;

  /// No description provided for @addBillAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount · DZD'**
  String get addBillAmount;

  /// No description provided for @addBillRecurrence.
  ///
  /// In en, this message translates to:
  /// **'Recurrence'**
  String get addBillRecurrence;

  /// No description provided for @addBillDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get addBillDueDate;

  /// No description provided for @addBillReminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get addBillReminder;

  /// No description provided for @addBillDefaultReminder.
  ///
  /// In en, this message translates to:
  /// **'2 days before · 9:00 AM'**
  String get addBillDefaultReminder;

  /// No description provided for @addBillResponsible.
  ///
  /// In en, this message translates to:
  /// **'Responsible member'**
  String get addBillResponsible;

  /// No description provided for @addBillNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes · optional'**
  String get addBillNotes;

  /// No description provided for @addBillVariableHelp.
  ///
  /// In en, this message translates to:
  /// **'Utilities can change each month. Expected is a planning estimate; the actual amount is used for this bill. Enter the next bill\'s amount when it arrives.'**
  String get addBillVariableHelp;

  /// No description provided for @addBillFixedHelp.
  ///
  /// In en, this message translates to:
  /// **'Fixed obligations repeat with the same amount. You can edit it later if it changes.'**
  String get addBillFixedHelp;

  /// No description provided for @addBillRecordTitle.
  ///
  /// In en, this message translates to:
  /// **'Your record, not a provider payment'**
  String get addBillRecordTitle;

  /// No description provided for @addBillRecordBody.
  ///
  /// In en, this message translates to:
  /// **'Save this bill to your household. You can record an external payment later. No money moves through Darna.'**
  String get addBillRecordBody;

  /// No description provided for @addBillSave.
  ///
  /// In en, this message translates to:
  /// **'Save Bill'**
  String get addBillSave;

  /// No description provided for @billDetailsCurrentBill.
  ///
  /// In en, this message translates to:
  /// **'Current bill'**
  String get billDetailsCurrentBill;

  /// No description provided for @billDetailsDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String billDetailsDue(String date);

  /// No description provided for @billDetailsRecurrenceDay.
  ///
  /// In en, this message translates to:
  /// **'{recurrence} · day {day}'**
  String billDetailsRecurrenceDay(String recurrence, int day);

  /// No description provided for @billDetailsReviewAlert.
  ///
  /// In en, this message translates to:
  /// **'Review bill alert'**
  String get billDetailsReviewAlert;

  /// No description provided for @billDetailsUnpaidUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Unpaid · upcoming'**
  String get billDetailsUnpaidUpcoming;

  /// No description provided for @billDetailsUnpaidOverdue.
  ///
  /// In en, this message translates to:
  /// **'Unpaid · overdue'**
  String get billDetailsUnpaidOverdue;

  /// No description provided for @billDetailsProvider.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get billDetailsProvider;

  /// No description provided for @billDetailsReference.
  ///
  /// In en, this message translates to:
  /// **'Reference'**
  String get billDetailsReference;

  /// No description provided for @billDetailsRecurrence.
  ///
  /// In en, this message translates to:
  /// **'Recurrence'**
  String get billDetailsRecurrence;

  /// No description provided for @billDetailsInstallments.
  ///
  /// In en, this message translates to:
  /// **'Installments'**
  String get billDetailsInstallments;

  /// No description provided for @billDetailsInstallmentsRecorded.
  ///
  /// In en, this message translates to:
  /// **'{paid} of {total} installments recorded'**
  String billDetailsInstallmentsRecorded(int paid, int total);

  /// No description provided for @billDetailsNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get billDetailsNotes;

  /// No description provided for @billDetailsHistory.
  ///
  /// In en, this message translates to:
  /// **'Recent bill history'**
  String get billDetailsHistory;

  /// No description provided for @billDetailsShowLess.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get billDetailsShowLess;

  /// No description provided for @billDetailsViewHistory.
  ///
  /// In en, this message translates to:
  /// **'View history'**
  String get billDetailsViewHistory;

  /// No description provided for @billDetailsNoPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments recorded yet.'**
  String get billDetailsNoPayments;

  /// No description provided for @billDetailsHistoryRow.
  ///
  /// In en, this message translates to:
  /// **'{date} · Paid · {name}'**
  String billDetailsHistoryRow(String date, String name);

  /// No description provided for @billDetailsAverage.
  ///
  /// In en, this message translates to:
  /// **'3-month average'**
  String get billDetailsAverage;

  /// No description provided for @billDetailsNextOccurrence.
  ///
  /// In en, this message translates to:
  /// **'Next occurrence · {date}'**
  String billDetailsNextOccurrence(String date);

  /// No description provided for @billDetailsExpectedAround.
  ///
  /// In en, this message translates to:
  /// **'Expected around {amount}. Enter the actual amount when the bill arrives.'**
  String billDetailsExpectedAround(String amount);

  /// No description provided for @billDetailsSameAmount.
  ///
  /// In en, this message translates to:
  /// **'Same amount: {amount}.'**
  String billDetailsSameAmount(String amount);

  /// No description provided for @billDetailsWorthALook.
  ///
  /// In en, this message translates to:
  /// **'Worth a look'**
  String get billDetailsWorthALook;

  /// No description provided for @billDetailsHigherThanUsual.
  ///
  /// In en, this message translates to:
  /// **'{amount} higher than your usual bill'**
  String billDetailsHigherThanUsual(String amount);

  /// No description provided for @billDetailsComparedWithAverage.
  ///
  /// In en, this message translates to:
  /// **'+{percent}% compared with your {average} average. A change in usage or rates may explain it.'**
  String billDetailsComparedWithAverage(int percent, String average);

  /// No description provided for @billDetailsWhoTakesCare.
  ///
  /// In en, this message translates to:
  /// **'Who\'s taking care of it?'**
  String get billDetailsWhoTakesCare;

  /// No description provided for @billDetailsAssign.
  ///
  /// In en, this message translates to:
  /// **'Assign'**
  String get billDetailsAssign;

  /// No description provided for @billDetailsResponsibleDue.
  ///
  /// In en, this message translates to:
  /// **'Responsible · due {date}'**
  String billDetailsResponsibleDue(String date);

  /// No description provided for @billDetailsReminderOn.
  ///
  /// In en, this message translates to:
  /// **'Reminder is on'**
  String get billDetailsReminderOn;

  /// No description provided for @billDetailsReminderWhen.
  ///
  /// In en, this message translates to:
  /// **'{date} · 9:00 AM · Edit reminder'**
  String billDetailsReminderWhen(String date);

  /// No description provided for @billDetailsRecordingNotPaying.
  ///
  /// In en, this message translates to:
  /// **'Recording is not paying'**
  String get billDetailsRecordingNotPaying;

  /// No description provided for @billDetailsRecordingBody.
  ///
  /// In en, this message translates to:
  /// **'Recording a payment does not pay the provider. Pay externally first, then add your payment record here.'**
  String get billDetailsRecordingBody;

  /// No description provided for @billDetailsEditBill.
  ///
  /// In en, this message translates to:
  /// **'Edit Bill'**
  String get billDetailsEditBill;

  /// No description provided for @billDetailsMarkAsPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark as Paid'**
  String get billDetailsMarkAsPaid;

  /// No description provided for @paymentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded'**
  String get paymentRecorded;

  /// No description provided for @settingsEyebrow.
  ///
  /// In en, this message translates to:
  /// **'SETTINGS'**
  String get settingsEyebrow;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Make yourself at home'**
  String get settingsTitle;

  /// No description provided for @settingsNudge.
  ///
  /// In en, this message translates to:
  /// **'A gentle nudge'**
  String get settingsNudge;

  /// No description provided for @settingsBillReminders.
  ///
  /// In en, this message translates to:
  /// **'Bill reminders'**
  String get settingsBillReminders;

  /// No description provided for @settingsBillRemindersSub.
  ///
  /// In en, this message translates to:
  /// **'On · 2 days before, 9:00 AM'**
  String get settingsBillRemindersSub;

  /// No description provided for @settingsFamilyAssignments.
  ///
  /// In en, this message translates to:
  /// **'Family assignments'**
  String get settingsFamilyAssignments;

  /// No description provided for @settingsFamilyAssignmentsSub.
  ///
  /// In en, this message translates to:
  /// **'When a responsibility is shared'**
  String get settingsFamilyAssignmentsSub;

  /// No description provided for @settingsTasksEvents.
  ///
  /// In en, this message translates to:
  /// **'Tasks & events'**
  String get settingsTasksEvents;

  /// No description provided for @settingsTasksEventsSub.
  ///
  /// In en, this message translates to:
  /// **'At the time you choose'**
  String get settingsTasksEventsSub;

  /// No description provided for @settingsWeeklySummary.
  ///
  /// In en, this message translates to:
  /// **'Weekly household summary'**
  String get settingsWeeklySummary;

  /// No description provided for @settingsWeeklySummarySub.
  ///
  /// In en, this message translates to:
  /// **'A quiet Sunday overview'**
  String get settingsWeeklySummarySub;

  /// No description provided for @settingsReminderTime.
  ///
  /// In en, this message translates to:
  /// **'Default reminder time'**
  String get settingsReminderTime;

  /// No description provided for @settingsReminderTimeSub.
  ///
  /// In en, this message translates to:
  /// **'9:00 AM · Africa/Algiers'**
  String get settingsReminderTimeSub;

  /// No description provided for @settingsPreferences.
  ///
  /// In en, this message translates to:
  /// **'Your preferences'**
  String get settingsPreferences;

  /// No description provided for @settingsCurrency.
  ///
  /// In en, this message translates to:
  /// **'Currency & region'**
  String get settingsCurrency;

  /// No description provided for @settingsCurrencySub.
  ///
  /// In en, this message translates to:
  /// **'DZD · Algeria'**
  String get settingsCurrencySub;

  /// No description provided for @settingsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguagePhone.
  ///
  /// In en, this message translates to:
  /// **'Phone language'**
  String get settingsLanguagePhone;

  /// No description provided for @settingsChooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose a language'**
  String get settingsChooseLanguage;

  /// No description provided for @settingsPrivacyAccount.
  ///
  /// In en, this message translates to:
  /// **'Privacy & account'**
  String get settingsPrivacyAccount;

  /// No description provided for @settingsPrivacyData.
  ///
  /// In en, this message translates to:
  /// **'Privacy & data'**
  String get settingsPrivacyData;

  /// No description provided for @settingsPrivacyDataSub.
  ///
  /// In en, this message translates to:
  /// **'Your records, your control'**
  String get settingsPrivacyDataSub;

  /// No description provided for @settingsSecurity.
  ///
  /// In en, this message translates to:
  /// **'Account security'**
  String get settingsSecurity;

  /// No description provided for @settingsSecuritySub.
  ///
  /// In en, this message translates to:
  /// **'Password and sign-in help'**
  String get settingsSecuritySub;

  /// No description provided for @settingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Help & support'**
  String get settingsHelp;

  /// No description provided for @settingsHelpSub.
  ///
  /// In en, this message translates to:
  /// **'Guides, contact and feedback'**
  String get settingsHelpSub;

  /// No description provided for @settingsTerms.
  ///
  /// In en, this message translates to:
  /// **'Terms of Use'**
  String get settingsTerms;

  /// No description provided for @settingsTermsSub.
  ///
  /// In en, this message translates to:
  /// **'How Darna works'**
  String get settingsTermsSub;

  /// No description provided for @settingsLogOut.
  ///
  /// In en, this message translates to:
  /// **'Log Out'**
  String get settingsLogOut;

  /// No description provided for @settingsFooter.
  ///
  /// In en, this message translates to:
  /// **'Darna v1.0 · User-entered, household-shared.'**
  String get settingsFooter;

  /// No description provided for @messageBillUpdated.
  ///
  /// In en, this message translates to:
  /// **'Bill updated'**
  String get messageBillUpdated;

  /// No description provided for @messageResponsibilityAssigned.
  ///
  /// In en, this message translates to:
  /// **'Responsibility assigned'**
  String get messageResponsibilityAssigned;

  /// No description provided for @messageSalaryComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Salary planning is coming after the MVP.'**
  String get messageSalaryComingSoon;

  /// No description provided for @messageHelpComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Help & support is coming after the MVP.'**
  String get messageHelpComingSoon;

  /// No description provided for @messageComingSoon.
  ///
  /// In en, this message translates to:
  /// **'This is coming after the MVP.'**
  String get messageComingSoon;

  /// No description provided for @billDetailsDeleteBill.
  ///
  /// In en, this message translates to:
  /// **'Delete Bill'**
  String get billDetailsDeleteBill;

  /// No description provided for @deleteBillTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete {bill}?'**
  String deleteBillTitle(String bill);

  /// No description provided for @deleteBillBody.
  ///
  /// In en, this message translates to:
  /// **'The bill and its payment history will be removed from this phone. This can\'t be undone.'**
  String get deleteBillBody;

  /// No description provided for @messageBillDeleted.
  ///
  /// In en, this message translates to:
  /// **'{bill} deleted'**
  String messageBillDeleted(String bill);

  /// No description provided for @deleteTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{task}\"?'**
  String deleteTaskTitle(String task);

  /// No description provided for @deleteTaskBody.
  ///
  /// In en, this message translates to:
  /// **'The task will be removed from this phone. This can\'t be undone.'**
  String get deleteTaskBody;

  /// No description provided for @messageTaskDeleted.
  ///
  /// In en, this message translates to:
  /// **'\"{task}\" deleted'**
  String messageTaskDeleted(String task);

  /// No description provided for @deleteTaskTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete task'**
  String get deleteTaskTooltip;

  /// No description provided for @deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteConfirm;

  /// No description provided for @deleteKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get deleteKeep;

  /// No description provided for @messageRemindersComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Bill reminders are coming after the MVP.'**
  String get messageRemindersComingSoon;

  /// No description provided for @messageProfileSaved.
  ///
  /// In en, this message translates to:
  /// **'Profile saved'**
  String get messageProfileSaved;

  /// No description provided for @logOutTitle.
  ///
  /// In en, this message translates to:
  /// **'Log out of Darna?'**
  String get logOutTitle;

  /// No description provided for @logOutBody.
  ///
  /// In en, this message translates to:
  /// **'Your household records are saved. You can log back in any time.'**
  String get logOutBody;

  /// No description provided for @logOutStay.
  ///
  /// In en, this message translates to:
  /// **'Stay in Darna'**
  String get logOutStay;

  /// No description provided for @categoryTask.
  ///
  /// In en, this message translates to:
  /// **'Task'**
  String get categoryTask;

  /// No description provided for @categoryEvent.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get categoryEvent;

  /// No description provided for @categoryPurchase.
  ///
  /// In en, this message translates to:
  /// **'Purchase'**
  String get categoryPurchase;

  /// No description provided for @categoryBill.
  ///
  /// In en, this message translates to:
  /// **'Bill'**
  String get categoryBill;

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'Household owner'**
  String get roleOwner;

  /// No description provided for @roleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// No description provided for @roleMember.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get roleMember;

  /// No description provided for @commonUpcoming.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get commonUpcoming;

  /// No description provided for @commonCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get commonCompleted;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get commonEmail;

  /// No description provided for @commonPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get commonPhone;

  /// No description provided for @commonYou.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get commonYou;

  /// No description provided for @commonPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get commonPaid;

  /// No description provided for @commonUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get commonUnpaid;

  /// No description provided for @commonOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get commonOpen;

  /// No description provided for @commonDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get commonDone;

  /// No description provided for @commonType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get commonType;

  /// No description provided for @commonDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get commonDate;

  /// No description provided for @commonNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get commonNotes;

  /// No description provided for @commonAssignee.
  ///
  /// In en, this message translates to:
  /// **'Assignee'**
  String get commonAssignee;

  /// No description provided for @commonDue.
  ///
  /// In en, this message translates to:
  /// **'Due'**
  String get commonDue;

  /// No description provided for @commonResponsible.
  ///
  /// In en, this message translates to:
  /// **'Responsible'**
  String get commonResponsible;

  /// No description provided for @commonRepeats.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get commonRepeats;

  /// No description provided for @commonBillCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 bill} other{{count} bills}}'**
  String commonBillCount(int count);

  /// No description provided for @commonTaskCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task} other{{count} tasks}}'**
  String commonTaskCount(int count);

  /// No description provided for @validationTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Give the task a title.'**
  String get validationTaskTitle;

  /// No description provided for @validationName.
  ///
  /// In en, this message translates to:
  /// **'Enter their name.'**
  String get validationName;

  /// No description provided for @validationYourName.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get validationYourName;

  /// No description provided for @validationAlreadyMember.
  ///
  /// In en, this message translates to:
  /// **'This person is already in the household.'**
  String get validationAlreadyMember;

  /// No description provided for @validationEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'This email belongs to another member.'**
  String get validationEmailTaken;

  /// No description provided for @chooseEyebrow.
  ///
  /// In en, this message translates to:
  /// **'ADD AN OBLIGATION · 1 OF 2'**
  String get chooseEyebrow;

  /// No description provided for @chooseTitle.
  ///
  /// In en, this message translates to:
  /// **'What are we adding?'**
  String get chooseTitle;

  /// No description provided for @chooseSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a service. We\'ll keep only the details that matter for it.'**
  String get chooseSubtitle;

  /// No description provided for @chooseVariable.
  ///
  /// In en, this message translates to:
  /// **'Variable amount · recurring or one-off'**
  String get chooseVariable;

  /// No description provided for @chooseFixedRecurring.
  ///
  /// In en, this message translates to:
  /// **'Fixed amount · recurring'**
  String get chooseFixedRecurring;

  /// No description provided for @chooseFixedPlan.
  ///
  /// In en, this message translates to:
  /// **'Fixed amount · payment plan'**
  String get chooseFixedPlan;

  /// No description provided for @chooseMadeFor.
  ///
  /// In en, this message translates to:
  /// **'Made for your household'**
  String get chooseMadeFor;

  /// No description provided for @chooseMadeForBody.
  ///
  /// In en, this message translates to:
  /// **'Adding a service creates a tracking record only. No account connection or payment is required.'**
  String get chooseMadeForBody;

  /// No description provided for @billCreatedEyebrow.
  ///
  /// In en, this message translates to:
  /// **'BILL SAVED'**
  String get billCreatedEyebrow;

  /// No description provided for @billCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'One less thing to remember'**
  String get billCreatedTitle;

  /// No description provided for @billCreatedOnList.
  ///
  /// In en, this message translates to:
  /// **'{title} is on the list.'**
  String billCreatedOnList(String title);

  /// No description provided for @billCreatedHouseholdSees.
  ///
  /// In en, this message translates to:
  /// **'Your household can see the bill and who\'s taking care of it.'**
  String get billCreatedHouseholdSees;

  /// No description provided for @billCreatedSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved to {month}'**
  String billCreatedSavedTo(String month);

  /// No description provided for @billCreatedSummary.
  ///
  /// In en, this message translates to:
  /// **'{bills} · {total} total. {paid} recorded as paid; {remaining} remains unpaid.'**
  String billCreatedSummary(
    String bills,
    String total,
    String paid,
    String remaining,
  );

  /// No description provided for @billCreatedViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Bill Details'**
  String get billCreatedViewDetails;

  /// No description provided for @billCreatedBackToAll.
  ///
  /// In en, this message translates to:
  /// **'Back to All Bills'**
  String get billCreatedBackToAll;

  /// No description provided for @editBillEyebrow.
  ///
  /// In en, this message translates to:
  /// **'EDIT BILL · {month}'**
  String editBillEyebrow(String month);

  /// No description provided for @editBillTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit {service} bill'**
  String editBillTitle(String service);

  /// No description provided for @editBillDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String editBillDue(String date);

  /// No description provided for @editBillDueAverage.
  ///
  /// In en, this message translates to:
  /// **'Due {date} · recent average {average}'**
  String editBillDueAverage(String date, String average);

  /// No description provided for @editBillMonthPaid.
  ///
  /// In en, this message translates to:
  /// **'{month} · paid'**
  String editBillMonthPaid(String month);

  /// No description provided for @editBillVariableAmount.
  ///
  /// In en, this message translates to:
  /// **'{service} · variable amount'**
  String editBillVariableAmount(String service);

  /// No description provided for @editBillFixedAmount.
  ///
  /// In en, this message translates to:
  /// **'{service} · fixed amount'**
  String editBillFixedAmount(String service);

  /// No description provided for @editBillFootnote.
  ///
  /// In en, this message translates to:
  /// **'Changes update this household record only. Back keeps the existing bill unchanged.'**
  String get editBillFootnote;

  /// No description provided for @editBillSave.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get editBillSave;

  /// No description provided for @payFootnote.
  ///
  /// In en, this message translates to:
  /// **'Confirmation returns to Bill Details with this paid record.'**
  String get payFootnote;

  /// No description provided for @payTitle.
  ///
  /// In en, this message translates to:
  /// **'Record a payment'**
  String get payTitle;

  /// No description provided for @payTheProvider.
  ///
  /// In en, this message translates to:
  /// **'the provider'**
  String get payTheProvider;

  /// No description provided for @payAlreadyPaid.
  ///
  /// In en, this message translates to:
  /// **'Already paid outside Darna?'**
  String get payAlreadyPaid;

  /// No description provided for @payTrackingOnly.
  ///
  /// In en, this message translates to:
  /// **'This only updates your household\'s tracking record. Darna will not send money or pay {provider}.'**
  String payTrackingOnly(String provider);

  /// No description provided for @payAmountPaid.
  ///
  /// In en, this message translates to:
  /// **'Amount paid externally · DZD'**
  String get payAmountPaid;

  /// No description provided for @payProviderReference.
  ///
  /// In en, this message translates to:
  /// **'Provider reference'**
  String get payProviderReference;

  /// No description provided for @payDate.
  ///
  /// In en, this message translates to:
  /// **'Payment date'**
  String get payDate;

  /// No description provided for @payRecordedBy.
  ///
  /// In en, this message translates to:
  /// **'Recorded by'**
  String get payRecordedBy;

  /// No description provided for @payNote.
  ///
  /// In en, this message translates to:
  /// **'Note / external receipt · optional'**
  String get payNote;

  /// No description provided for @payNoteHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Paid at the post office'**
  String get payNoteHint;

  /// No description provided for @payAfterConfirm.
  ///
  /// In en, this message translates to:
  /// **'After you confirm'**
  String get payAfterConfirm;

  /// No description provided for @payBillPaidRecorded.
  ///
  /// In en, this message translates to:
  /// **'{title} · Paid · recorded'**
  String payBillPaidRecorded(String title);

  /// No description provided for @payMonthPaid.
  ///
  /// In en, this message translates to:
  /// **'{month} paid · {count} of {total}'**
  String payMonthPaid(String month, int count, int total);

  /// No description provided for @payMonthUnpaid.
  ///
  /// In en, this message translates to:
  /// **'{month} unpaid · {count} of {total}'**
  String payMonthUnpaid(String month, int count, int total);

  /// No description provided for @payReminderStops.
  ///
  /// In en, this message translates to:
  /// **'This bill\'s reminder will stop. The payment is saved to its history.'**
  String get payReminderStops;

  /// No description provided for @payConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm payment record'**
  String get payConfirm;

  /// No description provided for @dashTitle.
  ///
  /// In en, this message translates to:
  /// **'The bigger picture'**
  String get dashTitle;

  /// No description provided for @dashRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining to record this month'**
  String get dashRemaining;

  /// No description provided for @dashPaidBills.
  ///
  /// In en, this message translates to:
  /// **'Paid · {bills}'**
  String dashPaidBills(String bills);

  /// No description provided for @dashUnpaidBills.
  ///
  /// In en, this message translates to:
  /// **'Unpaid · {bills}'**
  String dashUnpaidBills(String bills);

  /// No description provided for @dashPercentPaid.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of {total} recorded as paid'**
  String dashPercentPaid(int percent, String total);

  /// No description provided for @dashMonthlyPayments.
  ///
  /// In en, this message translates to:
  /// **'Monthly payments'**
  String get dashMonthlyPayments;

  /// No description provided for @dashRecordedSoFar.
  ///
  /// In en, this message translates to:
  /// **'Recorded so far this month'**
  String get dashRecordedSoFar;

  /// No description provided for @dashPaymentsRecorded.
  ///
  /// In en, this message translates to:
  /// **'Payments recorded · {count}'**
  String dashPaymentsRecorded(int count);

  /// No description provided for @dashStillToRecord.
  ///
  /// In en, this message translates to:
  /// **'Still to record'**
  String get dashStillToRecord;

  /// No description provided for @dashInProgress.
  ///
  /// In en, this message translates to:
  /// **'¹ {month} is in progress, through {date}.  ·  Payments you recorded, not bank transactions.'**
  String dashInProgress(String month, String date);

  /// No description provided for @dashInstallmentNote.
  ///
  /// In en, this message translates to:
  /// **'{paid} of {total} payments recorded · {left} to go.'**
  String dashInstallmentNote(int paid, int total, int left);

  /// No description provided for @dashNextDate.
  ///
  /// In en, this message translates to:
  /// **' Next: {date}.'**
  String dashNextDate(String date);

  /// No description provided for @dashHomeStep.
  ///
  /// In en, this message translates to:
  /// **'A home, one step at a time'**
  String get dashHomeStep;

  /// No description provided for @dashPaidToward.
  ///
  /// In en, this message translates to:
  /// **'Paid toward {total}'**
  String dashPaidToward(String total);

  /// No description provided for @dashRemainingShort.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get dashRemainingShort;

  /// No description provided for @dashNextDue.
  ///
  /// In en, this message translates to:
  /// **'Next due dates'**
  String get dashNextDue;

  /// No description provided for @dashAllPaid.
  ///
  /// In en, this message translates to:
  /// **'Every bill this month is recorded as paid.'**
  String get dashAllPaid;

  /// No description provided for @dashViewDetails.
  ///
  /// In en, this message translates to:
  /// **'View financial details'**
  String get dashViewDetails;

  /// No description provided for @finIntro.
  ///
  /// In en, this message translates to:
  /// **'One clear view of what\'s planned, due and already recorded.'**
  String get finIntro;

  /// No description provided for @finTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial details'**
  String get finTitle;

  /// No description provided for @finSalary.
  ///
  /// In en, this message translates to:
  /// **'Salary Distribution'**
  String get finSalary;

  /// No description provided for @finPlan.
  ///
  /// In en, this message translates to:
  /// **'Your monthly plan'**
  String get finPlan;

  /// No description provided for @finPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview · after MVP'**
  String get finPreview;

  /// No description provided for @finIncome.
  ///
  /// In en, this message translates to:
  /// **'Income · user-entered'**
  String get finIncome;

  /// No description provided for @finAllocated.
  ///
  /// In en, this message translates to:
  /// **'Allocated budget'**
  String get finAllocated;

  /// No description provided for @finUnallocated.
  ///
  /// In en, this message translates to:
  /// **'Unallocated'**
  String get finUnallocated;

  /// No description provided for @finAllocatedOf.
  ///
  /// In en, this message translates to:
  /// **'{allocated} allocated of {income}'**
  String finAllocatedOf(String allocated, String income);

  /// No description provided for @finObligations.
  ///
  /// In en, this message translates to:
  /// **'{month} obligations'**
  String finObligations(String month);

  /// No description provided for @finUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities · {bills}'**
  String finUtilities(String bills);

  /// No description provided for @finRent.
  ///
  /// In en, this message translates to:
  /// **'Rent · {bills}'**
  String finRent(String bills);

  /// No description provided for @finHousing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Housing · 1 installment} other{Housing · {count} installments}}'**
  String finHousing(int count);

  /// No description provided for @finTotal.
  ///
  /// In en, this message translates to:
  /// **'Total · {bills}'**
  String finTotal(String bills);

  /// No description provided for @finPaidOf.
  ///
  /// In en, this message translates to:
  /// **'Paid · {count} of {total}'**
  String finPaidOf(int count, int total);

  /// No description provided for @finUnpaidOf.
  ///
  /// In en, this message translates to:
  /// **'Unpaid · {count} of {total}'**
  String finUnpaidOf(int count, int total);

  /// No description provided for @finViewAll.
  ///
  /// In en, this message translates to:
  /// **'View All Bills'**
  String get finViewAll;

  /// No description provided for @finThrough.
  ///
  /// In en, this message translates to:
  /// **'Through {date}'**
  String finThrough(String date);

  /// No description provided for @finSpending.
  ///
  /// In en, this message translates to:
  /// **'Recorded spending'**
  String get finSpending;

  /// No description provided for @finNoPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments recorded yet this month'**
  String get finNoPayments;

  /// No description provided for @finPaidOn.
  ///
  /// In en, this message translates to:
  /// **'{title} · paid {date}'**
  String finPaidOn(String title, String date);

  /// No description provided for @finTotalThrough.
  ///
  /// In en, this message translates to:
  /// **'Total through {date}'**
  String finTotalThrough(String date);

  /// No description provided for @finPlannedNotSpent.
  ///
  /// In en, this message translates to:
  /// **'Planned isn\'t the same as spent'**
  String get finPlannedNotSpent;

  /// No description provided for @finPlannedBody.
  ///
  /// In en, this message translates to:
  /// **'Budgets are your own allocations. Spending includes only payments you record; upcoming bills are not counted as spent.'**
  String get finPlannedBody;

  /// No description provided for @assignWhoCanHelp.
  ///
  /// In en, this message translates to:
  /// **'Who can help?'**
  String get assignWhoCanHelp;

  /// No description provided for @assignWhatNeedsHand.
  ///
  /// In en, this message translates to:
  /// **'What needs a hand?'**
  String get assignWhatNeedsHand;

  /// No description provided for @assignWorkload.
  ///
  /// In en, this message translates to:
  /// **'{bills} upcoming · {tasks}'**
  String assignWorkload(String bills, String tasks);

  /// No description provided for @assignYouWorkload.
  ///
  /// In en, this message translates to:
  /// **'You · {load}'**
  String assignYouWorkload(String load);

  /// No description provided for @assignAllPaid.
  ///
  /// In en, this message translates to:
  /// **'Every bill is already recorded as paid.'**
  String get assignAllPaid;

  /// No description provided for @assignChooseBill.
  ///
  /// In en, this message translates to:
  /// **'Choose bill'**
  String get assignChooseBill;

  /// No description provided for @assignWillSee.
  ///
  /// In en, this message translates to:
  /// **'{name} will see the assignment'**
  String assignWillSee(String name);

  /// No description provided for @assignAlreadyResponsible.
  ///
  /// In en, this message translates to:
  /// **'{name} is already responsible for {bill}.'**
  String assignAlreadyResponsible(String name, String bill);

  /// No description provided for @assignMoves.
  ///
  /// In en, this message translates to:
  /// **'{bill} moves from {from} to {to}. The bill amount and due date stay the same. This does not make a payment.'**
  String assignMoves(String bill, String from, String to);

  /// No description provided for @assignWhatToBuy.
  ///
  /// In en, this message translates to:
  /// **'What to buy'**
  String get assignWhatToBuy;

  /// No description provided for @assignHintPurchase.
  ///
  /// In en, this message translates to:
  /// **'e.g. Bread and milk'**
  String get assignHintPurchase;

  /// No description provided for @assignHintTask.
  ///
  /// In en, this message translates to:
  /// **'e.g. Call the plumber'**
  String get assignHintTask;

  /// No description provided for @assignDeadline.
  ///
  /// In en, this message translates to:
  /// **'Deadline'**
  String get assignDeadline;

  /// No description provided for @assignNote.
  ///
  /// In en, this message translates to:
  /// **'Note · optional'**
  String get assignNote;

  /// No description provided for @assignPurchaseAppears.
  ///
  /// In en, this message translates to:
  /// **'The purchase appears in their to-do list. Nothing moves money.'**
  String get assignPurchaseAppears;

  /// No description provided for @assignTaskAppears.
  ///
  /// In en, this message translates to:
  /// **'The task appears in their to-do list. Nothing moves money.'**
  String get assignTaskAppears;

  /// No description provided for @assignTitle.
  ///
  /// In en, this message translates to:
  /// **'Share a responsibility'**
  String get assignTitle;

  /// No description provided for @assignSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A small handoff can make everyone\'s day lighter.'**
  String get assignSubtitle;

  /// No description provided for @assignAssigningTo.
  ///
  /// In en, this message translates to:
  /// **'Assigning to {name}'**
  String assignAssigningTo(String name);

  /// No description provided for @assignConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm assignment'**
  String get assignConfirm;

  /// No description provided for @memberSummary.
  ///
  /// In en, this message translates to:
  /// **'{bills} · {pending}'**
  String memberSummary(String bills, String pending);

  /// No description provided for @memberPendingTasks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 pending task} other{{count} pending tasks}}'**
  String memberPendingTasks(int count);

  /// No description provided for @memberPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get memberPending;

  /// No description provided for @memberNothingPending.
  ///
  /// In en, this message translates to:
  /// **'Nothing pending for {name}.'**
  String memberNothingPending(String name);

  /// No description provided for @memberNoCompleted.
  ///
  /// In en, this message translates to:
  /// **'No completed tasks yet.'**
  String get memberNoCompleted;

  /// No description provided for @memberYourShare.
  ///
  /// In en, this message translates to:
  /// **'Your share of the household.'**
  String get memberYourShare;

  /// No description provided for @memberThanks.
  ///
  /// In en, this message translates to:
  /// **'Thanks for your help, {name}.'**
  String memberThanks(String name);

  /// No description provided for @memberNext.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String memberNext(String date);

  /// No description provided for @memberAssignedBills.
  ///
  /// In en, this message translates to:
  /// **'Assigned bills'**
  String get memberAssignedBills;

  /// No description provided for @memberNoBills.
  ///
  /// In en, this message translates to:
  /// **'No bills assigned to {name} yet.'**
  String memberNoBills(String name);

  /// No description provided for @memberStillToRecord.
  ///
  /// In en, this message translates to:
  /// **'{count} still to record'**
  String memberStillToRecord(int count);

  /// No description provided for @memberCompletedOn.
  ///
  /// In en, this message translates to:
  /// **'Completed {date}'**
  String memberCompletedOn(String date);

  /// No description provided for @memberLinkedPurchases.
  ///
  /// In en, this message translates to:
  /// **'Linked purchases'**
  String get memberLinkedPurchases;

  /// No description provided for @memberNoPurchases.
  ///
  /// In en, this message translates to:
  /// **'No purchases assigned to {name} yet. You can share a shopping responsibility from Family Space.'**
  String memberNoPurchases(String name);

  /// No description provided for @memberAssignAnother.
  ///
  /// In en, this message translates to:
  /// **'Assign another responsibility'**
  String get memberAssignAnother;

  /// No description provided for @familyMemberCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String familyMemberCount(int count);

  /// No description provided for @familyPendingCount.
  ///
  /// In en, this message translates to:
  /// **' · {count} pending'**
  String familyPendingCount(int count);

  /// No description provided for @familyEyebrow.
  ///
  /// In en, this message translates to:
  /// **'FAMILY SPACE'**
  String get familyEyebrow;

  /// No description provided for @familyTagline.
  ///
  /// In en, this message translates to:
  /// **'A shared home. A little teamwork.'**
  String get familyTagline;

  /// No description provided for @familyInviteButton.
  ///
  /// In en, this message translates to:
  /// **'+ Invite'**
  String get familyInviteButton;

  /// No description provided for @familyAllRecorded.
  ///
  /// In en, this message translates to:
  /// **'Every bill this month is recorded. Nice teamwork.'**
  String get familyAllRecorded;

  /// No description provided for @familyCouldSomeoneHelp.
  ///
  /// In en, this message translates to:
  /// **'{title} is due {date}. Could someone help {name} with it this week?'**
  String familyCouldSomeoneHelp(String title, String date, String name);

  /// No description provided for @familyThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week, together'**
  String get familyThisWeek;

  /// No description provided for @familyBillsToRecord.
  ///
  /// In en, this message translates to:
  /// **'Bills to record'**
  String get familyBillsToRecord;

  /// No description provided for @familyOpenTasks.
  ///
  /// In en, this message translates to:
  /// **'Open tasks'**
  String get familyOpenTasks;

  /// No description provided for @familyThisWeekFooter.
  ///
  /// In en, this message translates to:
  /// **'this week'**
  String get familyThisWeekFooter;

  /// No description provided for @familyAssign.
  ///
  /// In en, this message translates to:
  /// **'Assign responsibility'**
  String get familyAssign;

  /// No description provided for @familyMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get familyMembers;

  /// No description provided for @familyInvite.
  ///
  /// In en, this message translates to:
  /// **'Invite'**
  String get familyInvite;

  /// No description provided for @familyInvitationPending.
  ///
  /// In en, this message translates to:
  /// **'Invitation pending · {code}'**
  String familyInvitationPending(String code);

  /// No description provided for @familyWhoTakesCare.
  ///
  /// In en, this message translates to:
  /// **'Who\'s taking care of what?'**
  String get familyWhoTakesCare;

  /// No description provided for @familyAllPaid.
  ///
  /// In en, this message translates to:
  /// **'Every bill is recorded as paid.'**
  String get familyAllPaid;

  /// No description provided for @familyPaidLine.
  ///
  /// In en, this message translates to:
  /// **'{title} · {amount} · {name} · paid record added {date}'**
  String familyPaidLine(String title, String amount, String name, String date);

  /// No description provided for @familyLittleThings.
  ///
  /// In en, this message translates to:
  /// **'Little things, shared'**
  String get familyLittleThings;

  /// No description provided for @familyNothingOpen.
  ///
  /// In en, this message translates to:
  /// **'Nothing open. Enjoy the calm.'**
  String get familyNothingOpen;

  /// No description provided for @familyWhenToday.
  ///
  /// In en, this message translates to:
  /// **'Today · {date}'**
  String familyWhenToday(String date);

  /// No description provided for @familyWhenTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow · {date}'**
  String familyWhenTomorrow(String date);

  /// No description provided for @familyWhenOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue · {date}'**
  String familyWhenOverdue(String date);

  /// No description provided for @inviteIntro.
  ///
  /// In en, this message translates to:
  /// **'Invite someone you trust to see shared bills, plans and household responsibilities.'**
  String get inviteIntro;

  /// No description provided for @inviteName.
  ///
  /// In en, this message translates to:
  /// **'Member\'s name'**
  String get inviteName;

  /// No description provided for @inviteSend.
  ///
  /// In en, this message translates to:
  /// **'Create invitation'**
  String get inviteSend;

  /// No description provided for @inviteBackToFamily.
  ///
  /// In en, this message translates to:
  /// **'Back to Family Space'**
  String get inviteBackToFamily;

  /// No description provided for @inviteTo.
  ///
  /// In en, this message translates to:
  /// **'Invite to {household}'**
  String inviteTo(String household);

  /// No description provided for @inviteTitle.
  ///
  /// In en, this message translates to:
  /// **'Home is better shared'**
  String get inviteTitle;

  /// No description provided for @inviteRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get inviteRole;

  /// No description provided for @inviteRoleMember.
  ///
  /// In en, this message translates to:
  /// **'Household member'**
  String get inviteRoleMember;

  /// No description provided for @inviteRoleAdmin.
  ///
  /// In en, this message translates to:
  /// **'Admin · can manage members'**
  String get inviteRoleAdmin;

  /// No description provided for @inviteWhatTheySee.
  ///
  /// In en, this message translates to:
  /// **'What they can see'**
  String get inviteWhatTheySee;

  /// No description provided for @inviteWhatTheySeeBody.
  ///
  /// In en, this message translates to:
  /// **'Members can view shared household records, add tasks and record external payments. No banking information is connected.'**
  String get inviteWhatTheySeeBody;

  /// No description provided for @inviteSent.
  ///
  /// In en, this message translates to:
  /// **'Invitation created'**
  String get inviteSent;

  /// No description provided for @invitePendingAcceptance.
  ///
  /// In en, this message translates to:
  /// **'Pending acceptance'**
  String get invitePendingAcceptance;

  /// No description provided for @inviteShareCode.
  ///
  /// In en, this message translates to:
  /// **'Share this code: {code}'**
  String inviteShareCode(String code);

  /// No description provided for @invitePlaceAtHome.
  ///
  /// In en, this message translates to:
  /// **'A place at home for {name}.'**
  String invitePlaceAtHome(String name);

  /// No description provided for @inviteSentBody.
  ///
  /// In en, this message translates to:
  /// **'Send this code to {name}, for example on WhatsApp. They enter it in Family Space › Join a household and appear here once they join. The code works once.'**
  String inviteSentBody(String name);

  /// No description provided for @inviteShareButton.
  ///
  /// In en, this message translates to:
  /// **'Share code'**
  String get inviteShareButton;

  /// No description provided for @inviteCopyButton.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get inviteCopyButton;

  /// No description provided for @messageInviteCopied.
  ///
  /// In en, this message translates to:
  /// **'Invite code copied'**
  String get messageInviteCopied;

  /// No description provided for @inviteShareSubject.
  ///
  /// In en, this message translates to:
  /// **'Join our household on Darna'**
  String get inviteShareSubject;

  /// No description provided for @inviteShareMessage.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}! Join our household “{household}” on Darna: open the app, go to Family Space › Join a household and enter the code {code}. The code works once.'**
  String inviteShareMessage(String name, String household, String code);

  /// No description provided for @inviteStatus.
  ///
  /// In en, this message translates to:
  /// **'Invitation status'**
  String get inviteStatus;

  /// No description provided for @calBillBadge.
  ///
  /// In en, this message translates to:
  /// **'BILL'**
  String get calBillBadge;

  /// No description provided for @calPaidBadge.
  ///
  /// In en, this message translates to:
  /// **'PAID'**
  String get calPaidBadge;

  /// No description provided for @calBillDue.
  ///
  /// In en, this message translates to:
  /// **'{title} due'**
  String calBillDue(String title);

  /// No description provided for @calBillPaid.
  ///
  /// In en, this message translates to:
  /// **'{title} paid'**
  String calBillPaid(String title);

  /// No description provided for @calEyebrow.
  ///
  /// In en, this message translates to:
  /// **'HOUSEHOLD PLANNER'**
  String get calEyebrow;

  /// No description provided for @calTitle.
  ///
  /// In en, this message translates to:
  /// **'Room for everything'**
  String get calTitle;

  /// No description provided for @calWeekdays.
  ///
  /// In en, this message translates to:
  /// **'M,T,W,T,F,S,S'**
  String get calWeekdays;

  /// No description provided for @calLegendToday.
  ///
  /// In en, this message translates to:
  /// **'Outlined: today, {date}'**
  String calLegendToday(String date);

  /// No description provided for @calLegendDot.
  ///
  /// In en, this message translates to:
  /// **'Dot: activity'**
  String get calLegendDot;

  /// No description provided for @calTodaySuffix.
  ///
  /// In en, this message translates to:
  /// **' · Today'**
  String get calTodaySuffix;

  /// No description provided for @calNothingPlanned.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned for {date}.'**
  String calNothingPlanned(String date);

  /// No description provided for @calComingUp.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get calComingUp;

  /// No description provided for @calNothingElse.
  ///
  /// In en, this message translates to:
  /// **'Nothing else coming up. Enjoy the calm.'**
  String get calNothingElse;

  /// No description provided for @calAddEvent.
  ///
  /// In en, this message translates to:
  /// **'Add Event'**
  String get calAddEvent;

  /// No description provided for @createEyebrow.
  ///
  /// In en, this message translates to:
  /// **'{household} · PLANNER'**
  String createEyebrow(String household);

  /// No description provided for @createTitle.
  ///
  /// In en, this message translates to:
  /// **'Create task'**
  String get createTitle;

  /// No description provided for @createFieldTitle.
  ///
  /// In en, this message translates to:
  /// **'Task · event title'**
  String get createFieldTitle;

  /// No description provided for @createHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Check meter reading'**
  String get createHint;

  /// No description provided for @createNotes.
  ///
  /// In en, this message translates to:
  /// **'Notes · optional'**
  String get createNotes;

  /// No description provided for @createInfoTitle.
  ///
  /// In en, this message translates to:
  /// **'Household task, not a provider payment'**
  String get createInfoTitle;

  /// No description provided for @createInfoBody.
  ///
  /// In en, this message translates to:
  /// **'Save the task to your household plan. Nothing moves money.'**
  String get createInfoBody;

  /// No description provided for @createButton.
  ///
  /// In en, this message translates to:
  /// **'Create Task'**
  String get createButton;

  /// No description provided for @taskCreatedEyebrow.
  ///
  /// In en, this message translates to:
  /// **'TASK SAVED'**
  String get taskCreatedEyebrow;

  /// No description provided for @taskCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your household planner is one step closer'**
  String get taskCreatedTitle;

  /// No description provided for @taskCreatedOnList.
  ///
  /// In en, this message translates to:
  /// **'Household {category}, on the list.'**
  String taskCreatedOnList(String category);

  /// No description provided for @taskCreatedHouseholdSees.
  ///
  /// In en, this message translates to:
  /// **'The household can see what\'s coming up next.'**
  String get taskCreatedHouseholdSees;

  /// No description provided for @taskCreatedKind.
  ///
  /// In en, this message translates to:
  /// **'Household {category}'**
  String taskCreatedKind(String category);

  /// No description provided for @taskCreatedSavedTo.
  ///
  /// In en, this message translates to:
  /// **'Saved to {month}'**
  String taskCreatedSavedTo(String month);

  /// No description provided for @taskCreatedPlanKnows.
  ///
  /// In en, this message translates to:
  /// **'Your household plan now knows about this task.'**
  String get taskCreatedPlanKnows;

  /// No description provided for @taskCreatedViewPlanner.
  ///
  /// In en, this message translates to:
  /// **'View in Planner'**
  String get taskCreatedViewPlanner;

  /// No description provided for @taskCreatedBack.
  ///
  /// In en, this message translates to:
  /// **'Back to To-do List'**
  String get taskCreatedBack;

  /// No description provided for @todoEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get todoEveryone;

  /// No description provided for @todoMine.
  ///
  /// In en, this message translates to:
  /// **'Mine'**
  String get todoMine;

  /// No description provided for @todoCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{All done. Enjoy the calm.} =1{1 thing to do. Many hands to help.} other{{count} things to do. Many hands to help.}}'**
  String todoCount(int count);

  /// No description provided for @todoCompletedLine.
  ///
  /// In en, this message translates to:
  /// **'Completed {date} · {name}'**
  String todoCompletedLine(String date, String name);

  /// No description provided for @todoTodayLine.
  ///
  /// In en, this message translates to:
  /// **'Today · {kind} · {name}'**
  String todoTodayLine(String kind, String name);

  /// No description provided for @todoOverdueLine.
  ///
  /// In en, this message translates to:
  /// **'Overdue · {date} · {kind} · {name}'**
  String todoOverdueLine(String date, String kind, String name);

  /// No description provided for @todoTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'Today · {date}'**
  String todoTodayTitle(String date);

  /// No description provided for @todoEyebrow.
  ///
  /// In en, this message translates to:
  /// **'HOUSEHOLD TO-DO LIST'**
  String get todoEyebrow;

  /// No description provided for @todoTitle.
  ///
  /// In en, this message translates to:
  /// **'The little things'**
  String get todoTitle;

  /// No description provided for @todoWins.
  ///
  /// In en, this message translates to:
  /// **'Small wins count.'**
  String get todoWins;

  /// No description provided for @todoNoneCompleted.
  ///
  /// In en, this message translates to:
  /// **'No tasks completed yet this month. The first one feels great.'**
  String get todoNoneCompleted;

  /// No description provided for @todoCompletedThisMonth.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 household task completed this month. Thanks for keeping things moving.} other{{count} household tasks completed this month. Thanks for keeping things moving.}}'**
  String todoCompletedThisMonth(int count);

  /// No description provided for @todoAddTask.
  ///
  /// In en, this message translates to:
  /// **'Add Task'**
  String get todoAddTask;

  /// No description provided for @profileTagline.
  ///
  /// In en, this message translates to:
  /// **'Darna · Your home, better managed.'**
  String get profileTagline;

  /// No description provided for @profileEyebrow.
  ///
  /// In en, this message translates to:
  /// **'PROFILE'**
  String get profileEyebrow;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Your corner of home'**
  String get profileTitle;

  /// No description provided for @profileNotAdded.
  ///
  /// In en, this message translates to:
  /// **'Not added'**
  String get profileNotAdded;

  /// No description provided for @profileEditButton.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get profileEditButton;

  /// No description provided for @profileEditTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get profileEditTitle;

  /// No description provided for @profilePhoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Phone · optional'**
  String get profilePhoneOptional;

  /// No description provided for @profileAnd.
  ///
  /// In en, this message translates to:
  /// **'{first} and {last}'**
  String profileAnd(String first, String last);

  /// No description provided for @profilePeople.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{who} · 1 person sharing the everyday.} other{{who} · {count} people sharing the everyday.}}'**
  String profilePeople(int count, String who);

  /// No description provided for @profileOpenFamily.
  ///
  /// In en, this message translates to:
  /// **'Open Family Space'**
  String get profileOpenFamily;

  /// No description provided for @profileMakeYours.
  ///
  /// In en, this message translates to:
  /// **'Make Darna yours'**
  String get profileMakeYours;

  /// No description provided for @profileSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettings;

  /// No description provided for @profileSettingsSub.
  ///
  /// In en, this message translates to:
  /// **'Reminders, currency, language and account'**
  String get profileSettingsSub;

  /// No description provided for @profileHelpSub.
  ///
  /// In en, this message translates to:
  /// **'A little guidance when you need it'**
  String get profileHelpSub;

  /// No description provided for @anomalyKicker.
  ///
  /// In en, this message translates to:
  /// **'POTENTIAL CHANGE · ELECTRICITY'**
  String get anomalyKicker;

  /// No description provided for @anomalyTitle.
  ///
  /// In en, this message translates to:
  /// **'A bill worth a look'**
  String get anomalyTitle;

  /// No description provided for @anomalyInvestigateTitle.
  ///
  /// In en, this message translates to:
  /// **'Investigating the spike'**
  String get anomalyInvestigateTitle;

  /// No description provided for @anomalyDueLine.
  ///
  /// In en, this message translates to:
  /// **'{month} bill · due {date}'**
  String anomalyDueLine(String month, String date);

  /// No description provided for @anomalyHigherTitle.
  ///
  /// In en, this message translates to:
  /// **'Higher than your recent average'**
  String get anomalyHigherTitle;

  /// No description provided for @anomalyHigherBody.
  ///
  /// In en, this message translates to:
  /// **'This is a gentle heads-up, not a confirmed error. There may be a perfectly ordinary reason.'**
  String get anomalyHigherBody;

  /// No description provided for @anomalyHomeElectricity.
  ///
  /// In en, this message translates to:
  /// **'Home electricity'**
  String get anomalyHomeElectricity;

  /// No description provided for @anomalyUsualAvg.
  ///
  /// In en, this message translates to:
  /// **'Usual avg'**
  String get anomalyUsualAvg;

  /// No description provided for @anomalyRecentAverage.
  ///
  /// In en, this message translates to:
  /// **'Recent average · {range}'**
  String anomalyRecentAverage(String range);

  /// No description provided for @anomalyBasedOn.
  ///
  /// In en, this message translates to:
  /// **'Based on 3 manually entered bills: {bills}.'**
  String anomalyBasedOn(String bills);

  /// No description provided for @anomalyExplainTitle.
  ///
  /// In en, this message translates to:
  /// **'What might explain it?'**
  String get anomalyExplainTitle;

  /// No description provided for @anomalyExplainBody.
  ///
  /// In en, this message translates to:
  /// **'More cooling, a longer billing period or a rate change can increase a bill. Check your entry and provider statement before deciding.'**
  String get anomalyExplainBody;

  /// No description provided for @anomalyReviewBill.
  ///
  /// In en, this message translates to:
  /// **'Review Bill'**
  String get anomalyReviewBill;

  /// No description provided for @anomalyBackToAlert.
  ///
  /// In en, this message translates to:
  /// **'Back to Alert'**
  String get anomalyBackToAlert;

  /// No description provided for @anomalyMarkExpected.
  ///
  /// In en, this message translates to:
  /// **'Mark as Expected'**
  String get anomalyMarkExpected;

  /// No description provided for @anomalyInvestigate.
  ///
  /// In en, this message translates to:
  /// **'Investigate'**
  String get anomalyInvestigate;

  /// No description provided for @anomalyMarkExpectedNote.
  ///
  /// In en, this message translates to:
  /// **'Mark as Expected dismisses this {month} alert only. It doesn\'t change the amount or record a payment.'**
  String anomalyMarkExpectedNote(String month);

  /// No description provided for @anomalyInvestigateNote.
  ///
  /// In en, this message translates to:
  /// **'More context helps. The household can discuss usage, cooling habits or billing period changes.'**
  String get anomalyInvestigateNote;

  /// No description provided for @salaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Give your income a plan'**
  String get salaryTitle;

  /// No description provided for @salaryIncomeLabel.
  ///
  /// In en, this message translates to:
  /// **'Monthly household income'**
  String get salaryIncomeLabel;

  /// No description provided for @salaryIncomeSource.
  ///
  /// In en, this message translates to:
  /// **'Entered by you · Edit income'**
  String get salaryIncomeSource;

  /// No description provided for @salaryRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining unallocated'**
  String get salaryRemaining;

  /// No description provided for @salaryAllocatedPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% allocated'**
  String salaryAllocatedPercent(int percent);

  /// No description provided for @salaryFlexibleNote.
  ///
  /// In en, this message translates to:
  /// **'Keep this flexible — every dinar doesn\'t need a job yet.'**
  String get salaryFlexibleNote;

  /// No description provided for @salaryAllocatedTotal.
  ///
  /// In en, this message translates to:
  /// **'{amount} allocated'**
  String salaryAllocatedTotal(String amount);

  /// No description provided for @salaryIncomeTotal.
  ///
  /// In en, this message translates to:
  /// **'{amount} income'**
  String salaryIncomeTotal(String amount);

  /// No description provided for @salaryUtilities.
  ///
  /// In en, this message translates to:
  /// **'Utilities'**
  String get salaryUtilities;

  /// No description provided for @salaryUtilitiesSub.
  ///
  /// In en, this message translates to:
  /// **'Electricity, water & gas'**
  String get salaryUtilitiesSub;

  /// No description provided for @salaryRentSub.
  ///
  /// In en, this message translates to:
  /// **'Monthly rental home'**
  String get salaryRentSub;

  /// No description provided for @salaryHousingSub.
  ///
  /// In en, this message translates to:
  /// **'Family home payment plan'**
  String get salaryHousingSub;

  /// No description provided for @salaryGroceries.
  ///
  /// In en, this message translates to:
  /// **'Groceries'**
  String get salaryGroceries;

  /// No description provided for @salaryGroceriesSub.
  ///
  /// In en, this message translates to:
  /// **'Household shopping budget'**
  String get salaryGroceriesSub;

  /// No description provided for @salaryOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get salaryOther;

  /// No description provided for @salaryOtherSub.
  ///
  /// In en, this message translates to:
  /// **'Everyday flexibility'**
  String get salaryOtherSub;

  /// No description provided for @salaryYourAllocations.
  ///
  /// In en, this message translates to:
  /// **'Your allocations'**
  String get salaryYourAllocations;

  /// No description provided for @salaryEditAll.
  ///
  /// In en, this message translates to:
  /// **'Edit all'**
  String get salaryEditAll;

  /// No description provided for @salaryRulesTitle.
  ///
  /// In en, this message translates to:
  /// **'Your money, your rules'**
  String get salaryRulesTitle;

  /// No description provided for @salaryRulesBody.
  ///
  /// In en, this message translates to:
  /// **'Amounts are user-controlled, not fixed percentages. This plan does not move money, connect a bank or automatically pay bills.'**
  String get salaryRulesBody;

  /// No description provided for @salaryEditAllocation.
  ///
  /// In en, this message translates to:
  /// **'Edit allocation'**
  String get salaryEditAllocation;

  /// No description provided for @errorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No connection. Check your internet and try again.'**
  String get errorNoConnection;

  /// No description provided for @errorWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong email or password.'**
  String get errorWrongPassword;

  /// No description provided for @errorEmailTaken.
  ///
  /// In en, this message translates to:
  /// **'An account already uses this email. Log in instead.'**
  String get errorEmailTaken;

  /// No description provided for @errorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'This password is too weak. Choose a longer one with letters and numbers.'**
  String get errorWeakPassword;

  /// No description provided for @errorEmailNotConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email first: open the link we sent you, then log in.'**
  String get errorEmailNotConfirmed;

  /// No description provided for @errorUseEmail.
  ///
  /// In en, this message translates to:
  /// **'Use your email address. Logging in with a phone number is not available yet.'**
  String get errorUseEmail;

  /// No description provided for @errorInvalidCode.
  ///
  /// In en, this message translates to:
  /// **'This code is wrong, expired or already used.'**
  String get errorInvalidCode;

  /// No description provided for @errorNotAllowed.
  ///
  /// In en, this message translates to:
  /// **'You are not allowed to do this. Ask the household owner.'**
  String get errorNotAllowed;

  /// No description provided for @errorTooManyRequests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a minute and try again.'**
  String get errorTooManyRequests;

  /// No description provided for @errorNeedsAccount.
  ///
  /// In en, this message translates to:
  /// **'This needs an online account. The app is running in demo mode.'**
  String get errorNeedsAccount;

  /// No description provided for @errorUnknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorUnknown;

  /// No description provided for @familyJoinLink.
  ///
  /// In en, this message translates to:
  /// **'Have an invite code? Join a household'**
  String get familyJoinLink;

  /// No description provided for @joinTitle.
  ///
  /// In en, this message translates to:
  /// **'Join a household'**
  String get joinTitle;

  /// No description provided for @joinIntro.
  ///
  /// In en, this message translates to:
  /// **'Enter the invite code you received. You will join that household and see its members.'**
  String get joinIntro;

  /// No description provided for @joinCodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Invite code'**
  String get joinCodeLabel;

  /// No description provided for @joinButton.
  ///
  /// In en, this message translates to:
  /// **'Join household'**
  String get joinButton;

  /// No description provided for @joinValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter the invite code.'**
  String get joinValidation;

  /// No description provided for @messageJoined.
  ///
  /// In en, this message translates to:
  /// **'You joined {household}.'**
  String messageJoined(String household);

  /// No description provided for @todoShowAll.
  ///
  /// In en, this message translates to:
  /// **'Show all tasks'**
  String get todoShowAll;

  /// No description provided for @holidayBadge.
  ///
  /// In en, this message translates to:
  /// **'HOLIDAY'**
  String get holidayBadge;

  /// No description provided for @holidayPublic.
  ///
  /// In en, this message translates to:
  /// **'Public holiday'**
  String get holidayPublic;

  /// No description provided for @holidayLine.
  ///
  /// In en, this message translates to:
  /// **'Public holiday · {name}'**
  String holidayLine(String name);

  /// No description provided for @holidayNewYear.
  ///
  /// In en, this message translates to:
  /// **'New Year\'s Day'**
  String get holidayNewYear;

  /// No description provided for @holidayYennayer.
  ///
  /// In en, this message translates to:
  /// **'Amazigh New Year (Yennayer)'**
  String get holidayYennayer;

  /// No description provided for @holidayLabourDay.
  ///
  /// In en, this message translates to:
  /// **'Labour Day'**
  String get holidayLabourDay;

  /// No description provided for @holidayIndependence.
  ///
  /// In en, this message translates to:
  /// **'Independence Day'**
  String get holidayIndependence;

  /// No description provided for @holidayRevolution.
  ///
  /// In en, this message translates to:
  /// **'Revolution Day'**
  String get holidayRevolution;

  /// No description provided for @settingsPush.
  ///
  /// In en, this message translates to:
  /// **'Push notifications'**
  String get settingsPush;

  /// No description provided for @settingsPushPermission.
  ///
  /// In en, this message translates to:
  /// **'Permission'**
  String get settingsPushPermission;

  /// No description provided for @settingsPushAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed on this phone'**
  String get settingsPushAllowed;

  /// No description provided for @settingsPushDenied.
  ///
  /// In en, this message translates to:
  /// **'Blocked. Allow them in the phone settings'**
  String get settingsPushDenied;

  /// No description provided for @settingsPushNotAsked.
  ///
  /// In en, this message translates to:
  /// **'Not allowed yet'**
  String get settingsPushNotAsked;

  /// No description provided for @settingsPushUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Available in the Android app'**
  String get settingsPushUnsupported;

  /// No description provided for @settingsPushAllow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get settingsPushAllow;

  /// No description provided for @settingsPushToken.
  ///
  /// In en, this message translates to:
  /// **'Device token'**
  String get settingsPushToken;

  /// No description provided for @settingsPushNoToken.
  ///
  /// In en, this message translates to:
  /// **'Not available yet'**
  String get settingsPushNoToken;

  /// No description provided for @settingsPushCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get settingsPushCopy;

  /// No description provided for @messageTokenCopied.
  ///
  /// In en, this message translates to:
  /// **'Token copied'**
  String get messageTokenCopied;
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
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
