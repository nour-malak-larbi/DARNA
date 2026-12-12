// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get navHome => 'Home';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navFamily => 'Family';

  @override
  String get navPlanner => 'Planner';

  @override
  String get navProfile => 'Profile';

  @override
  String get commonToday => 'Today';

  @override
  String get commonTomorrow => 'Tomorrow';

  @override
  String get commonOverdue => 'Overdue';

  @override
  String get statusUpcoming => 'Upcoming';

  @override
  String get statusPaidRecorded => 'Paid · recorded';

  @override
  String get statusOverdue => 'Overdue';

  @override
  String get statusReview => 'Review';

  @override
  String get statusManual => 'Manual';

  @override
  String get serviceElectricity => 'Electricity';

  @override
  String get serviceWater => 'Water';

  @override
  String get serviceGas => 'Gas';

  @override
  String get serviceRent => 'Rent';

  @override
  String get serviceHousingInstallments => 'Housing installments';

  @override
  String get recurrenceMonthly => 'Monthly';

  @override
  String get recurrenceQuarterly => 'Quarterly';

  @override
  String get recurrenceYearly => 'Yearly';

  @override
  String get validationEmailOrPhone => 'Please enter your email or phone.';

  @override
  String get validationPassword => 'Please enter your password.';

  @override
  String get validationFullName => 'Please enter your full name.';

  @override
  String get validationPasswordRule =>
      'Use at least 8 characters, with a letter and number.';

  @override
  String get validationPasswordsMismatch => 'Passwords do not match.';

  @override
  String get validationEmail => 'Enter a valid email address.';

  @override
  String get validationAmount => 'Enter an amount greater than 0 DZD.';

  @override
  String get validationBillName => 'Enter a bill name.';

  @override
  String get authLogIn => 'Log In';

  @override
  String get authEmailOrPhone => 'Email or phone';

  @override
  String get authPassword => 'Password';

  @override
  String get welcomeHeadline => 'A little more calm.\nA lot more home.';

  @override
  String get welcomeIntro =>
      'Bills, family plans and everyday finances. One thoughtful place to keep your household moving together.';

  @override
  String get welcomeSharedSense => 'A SHARED SENSE OF HOME';

  @override
  String get welcomeLessToKeep => 'Less to keep in mind.';

  @override
  String get welcomeBetterTogether => 'Better, together.';

  @override
  String get welcomeLittleThings => 'The little things, handled.';

  @override
  String get welcomeClearBills => 'Clear bills. Shared responsibilities.';

  @override
  String get welcomeGetStarted => 'Get Started';

  @override
  String get welcomeTagline => 'Your home, better managed.';

  @override
  String get loginWelcomeBack => 'Welcome back';

  @override
  String loginWelcomeBackName(String name) {
    return 'Welcome back\n$name';
  }

  @override
  String get loginSubtitle => 'A familiar place for everything home.';

  @override
  String get loginForgotPassword => 'Forgot Password?';

  @override
  String get loginCreateAccountLink => 'New to Darna? Create an account';

  @override
  String get loginPrivacyTitle => 'Your household, your information';

  @override
  String get loginPrivacyBody =>
      'Track your finances without connecting a bank account. Darna never moves your money.';

  @override
  String get registerEyebrow => 'CREATE YOUR ACCOUNT';

  @override
  String get registerTitle => 'Make room\nfor calm';

  @override
  String get registerSubtitle =>
      'Start with you. Bring your household along when you\'re ready.';

  @override
  String get registerFullName => 'Full name';

  @override
  String get registerConfirmPassword => 'Confirm password';

  @override
  String get registerTerms =>
      'By creating an account, you agree to the Terms of Use and Privacy Policy. Find both in Settings → Privacy & account.';

  @override
  String get registerLoginLink => 'Already part of Darna? Log In';

  @override
  String get registerCreateAccount => 'Create account';

  @override
  String get forgotEyebrow => 'ACCOUNT RECOVERY';

  @override
  String get forgotTitle => 'Let\'s get you back in';

  @override
  String get forgotSubtitle =>
      'Enter your account email. We\'ll send instructions to reset your password.';

  @override
  String get forgotEmailLabel => 'Email address';

  @override
  String get forgotSend => 'Send reset instructions';

  @override
  String get forgotCheckInbox => 'Check your inbox';

  @override
  String forgotRequestedFor(String email) {
    return 'Reset instructions have been requested for $email. If there\'s an account, you\'ll receive an email shortly.';
  }

  @override
  String get forgotOpenLink =>
      'Open the secure reset link in your email to choose a new password, then return to Log In.';

  @override
  String get forgotBackToLogin => 'Back to Log In';

  @override
  String get forgotNoEmail =>
      'No email? Check your spam folder or resend instructions after 60 seconds.';

  @override
  String get homeGoodMorning => 'Good morning,';

  @override
  String get homeReminders => 'Reminders';

  @override
  String get homeAllCaughtUp => 'You\'re all caught up.';

  @override
  String homeTaskSubtitle(String when, String who, String category) {
    return '$when · $who · Household $category';
  }

  @override
  String homeBillOverdue(String title) {
    return '$title is overdue';
  }

  @override
  String homeBillDueToday(String title) {
    return '$title due today';
  }

  @override
  String homeBillDueTomorrow(String title) {
    return '$title due tomorrow';
  }

  @override
  String homeBillDueInDays(String title, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$title due in $days days',
      one: '$title due in 1 day',
    );
    return '$_temp0';
  }

  @override
  String homeTaskOverdue(String date, String who) {
    return 'Overdue · $date · $who';
  }

  @override
  String homeTaskToday(String who) {
    return 'Today · $who';
  }

  @override
  String get homeNextUpToday => 'NEXT UP · TODAY';

  @override
  String get homeNextUpTomorrow => 'NEXT UP · TOMORROW';

  @override
  String homeNextUpInDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'NEXT UP · IN $days DAYS',
      one: 'NEXT UP · IN 1 DAY',
    );
    return '$_temp0';
  }

  @override
  String homeBillDueOn(String title, String date) {
    return '$title is due $date';
  }

  @override
  String homeIsOnIt(String name) {
    return '$name is on it';
  }

  @override
  String get homeReviewBill => 'Review bill';

  @override
  String get homeYourServices => 'Your services';

  @override
  String get homeAllBills => 'All bills';

  @override
  String get homeHousingShort => 'Housing\ninstallments';

  @override
  String get homeAddObligation => 'Add an obligation';

  @override
  String get homeQuickAccess => 'Quick access';

  @override
  String get homeFamilySpace => 'Family Space';

  @override
  String get homeTodoList => 'To-do List';

  @override
  String get homeSalary => 'Salary\nDistribution';

  @override
  String get homeDontForget => 'Don\'t forget';

  @override
  String get homePlannerLink => 'Planner →';

  @override
  String billsEyebrow(String month) {
    return '$month · DZD';
  }

  @override
  String get billsTitle => 'All bills';

  @override
  String get billsFindBill => 'Find a bill';

  @override
  String get billsSearchHint => 'Enter service or bill name';

  @override
  String get billsFilterAll => 'All';

  @override
  String get billsFilterUpcoming => 'Upcoming';

  @override
  String get billsFilterPaid => 'Paid';

  @override
  String get billsFilterOverdue => 'Overdue';

  @override
  String get billsNoneYet => 'No bills here yet.';

  @override
  String billsNoMatch(String query) {
    return 'No bills match \"$query\"';
  }

  @override
  String get billsUtilities => 'Utilities';

  @override
  String get billsHomeObligations => 'Home obligations';

  @override
  String get billsStatusDisclaimer =>
      'Payment status reflects records added by your household, not provider confirmation.';

  @override
  String billsMonthTotal(String month, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$month total · $count bills',
      one: '$month total · 1 bill',
    );
    return '$_temp0';
  }

  @override
  String billsUnpaidCount(int count) {
    return 'Unpaid · $count';
  }

  @override
  String billsPaidCount(int count) {
    return 'Paid · $count';
  }

  @override
  String get billsAddBill => 'Add Bill';

  @override
  String get addBillEyebrow => 'CONFIGURE SERVICE · 2 OF 2';

  @override
  String addBillTitle(String service) {
    return 'Add $service bill';
  }

  @override
  String get addBillVariableUnpaid => 'Variable amount · unpaid';

  @override
  String get addBillFixedUnpaid => 'Fixed amount · unpaid';

  @override
  String addBillDueResponsible(String date, String name) {
    return 'Due $date · $name is responsible';
  }

  @override
  String get addBillThisBillCaption => 'DZD · this bill';

  @override
  String get addBillName => 'Bill name';

  @override
  String get addBillProvider => 'Provider · optional';

  @override
  String get addBillReference => 'Account / reference · optional';

  @override
  String get addBillExpected => 'Expected · DZD';

  @override
  String get addBillThisBill => 'This bill · DZD';

  @override
  String get addBillAmount => 'Amount · DZD';

  @override
  String get addBillRecurrence => 'Recurrence';

  @override
  String get addBillDueDate => 'Due date';

  @override
  String get addBillReminder => 'Reminder';

  @override
  String get addBillDefaultReminder => '2 days before · 9:00 AM';

  @override
  String get addBillResponsible => 'Responsible member';

  @override
  String get addBillNotes => 'Notes · optional';

  @override
  String get addBillVariableHelp =>
      'Utilities can change each month. Expected is a planning estimate; the actual amount is used for this bill. Enter the next bill\'s amount when it arrives.';

  @override
  String get addBillFixedHelp =>
      'Fixed obligations repeat with the same amount. You can edit it later if it changes.';

  @override
  String get addBillRecordTitle => 'Your record, not a provider payment';

  @override
  String get addBillRecordBody =>
      'Save this bill to your household. You can record an external payment later. No money moves through Darna.';

  @override
  String get addBillSave => 'Save Bill';

  @override
  String get billDetailsCurrentBill => 'Current bill';

  @override
  String billDetailsDue(String date) {
    return 'Due $date';
  }

  @override
  String billDetailsRecurrenceDay(String recurrence, int day) {
    return '$recurrence · day $day';
  }

  @override
  String get billDetailsReviewAlert => 'Review bill alert';

  @override
  String get billDetailsUnpaidUpcoming => 'Unpaid · upcoming';

  @override
  String get billDetailsUnpaidOverdue => 'Unpaid · overdue';

  @override
  String get billDetailsProvider => 'Provider';

  @override
  String get billDetailsReference => 'Reference';

  @override
  String get billDetailsRecurrence => 'Recurrence';

  @override
  String get billDetailsInstallments => 'Installments';

  @override
  String billDetailsInstallmentsRecorded(int paid, int total) {
    return '$paid of $total installments recorded';
  }

  @override
  String get billDetailsNotes => 'Notes';

  @override
  String get billDetailsHistory => 'Recent bill history';

  @override
  String get billDetailsShowLess => 'Show less';

  @override
  String get billDetailsViewHistory => 'View history';

  @override
  String get billDetailsNoPayments => 'No payments recorded yet.';

  @override
  String billDetailsHistoryRow(String date, String name) {
    return '$date · Paid · $name';
  }

  @override
  String get billDetailsAverage => '3-month average';

  @override
  String billDetailsNextOccurrence(String date) {
    return 'Next occurrence · $date';
  }

  @override
  String billDetailsExpectedAround(String amount) {
    return 'Expected around $amount. Enter the actual amount when the bill arrives.';
  }

  @override
  String billDetailsSameAmount(String amount) {
    return 'Same amount: $amount.';
  }

  @override
  String get billDetailsWorthALook => 'Worth a look';

  @override
  String billDetailsHigherThanUsual(String amount) {
    return '$amount higher than your usual bill';
  }

  @override
  String billDetailsComparedWithAverage(int percent, String average) {
    return '+$percent% compared with your $average average. A change in usage or rates may explain it.';
  }

  @override
  String get billDetailsWhoTakesCare => 'Who\'s taking care of it?';

  @override
  String get billDetailsAssign => 'Assign';

  @override
  String billDetailsResponsibleDue(String date) {
    return 'Responsible · due $date';
  }

  @override
  String get billDetailsReminderOn => 'Reminder is on';

  @override
  String billDetailsReminderWhen(String date) {
    return '$date · 9:00 AM · Edit reminder';
  }

  @override
  String get billDetailsRecordingNotPaying => 'Recording is not paying';

  @override
  String get billDetailsRecordingBody =>
      'Recording a payment does not pay the provider. Pay externally first, then add your payment record here.';

  @override
  String get billDetailsEditBill => 'Edit Bill';

  @override
  String get billDetailsMarkAsPaid => 'Mark as Paid';

  @override
  String get paymentRecorded => 'Payment recorded';

  @override
  String get settingsEyebrow => 'SETTINGS';

  @override
  String get settingsTitle => 'Make yourself at home';

  @override
  String get settingsNudge => 'A gentle nudge';

  @override
  String get settingsBillReminders => 'Bill reminders';

  @override
  String get settingsBillRemindersSub => 'On · 2 days before, 9:00 AM';

  @override
  String get settingsFamilyAssignments => 'Family assignments';

  @override
  String get settingsFamilyAssignmentsSub => 'When a responsibility is shared';

  @override
  String get settingsTasksEvents => 'Tasks & events';

  @override
  String get settingsTasksEventsSub => 'At the time you choose';

  @override
  String get settingsWeeklySummary => 'Weekly household summary';

  @override
  String get settingsWeeklySummarySub => 'A quiet Sunday overview';

  @override
  String get settingsReminderTime => 'Default reminder time';

  @override
  String get settingsReminderTimeSub => '9:00 AM · Africa/Algiers';

  @override
  String get settingsPreferences => 'Your preferences';

  @override
  String get settingsCurrency => 'Currency & region';

  @override
  String get settingsCurrencySub => 'DZD · Algeria';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsLanguagePhone => 'Phone language';

  @override
  String get settingsChooseLanguage => 'Choose a language';

  @override
  String get settingsPrivacyAccount => 'Privacy & account';

  @override
  String get settingsPrivacyData => 'Privacy & data';

  @override
  String get settingsPrivacyDataSub => 'Your records, your control';

  @override
  String get settingsSecurity => 'Account security';

  @override
  String get settingsSecuritySub => 'Password and sign-in help';

  @override
  String get settingsHelp => 'Help & support';

  @override
  String get settingsHelpSub => 'Guides, contact and feedback';

  @override
  String get settingsTerms => 'Terms of Use';

  @override
  String get settingsTermsSub => 'How Darna works';

  @override
  String get settingsLogOut => 'Log Out';

  @override
  String get settingsFooter => 'Darna v1.0 · User-entered, household-shared.';

  @override
  String get messageBillUpdated => 'Bill updated';

  @override
  String get messageResponsibilityAssigned => 'Responsibility assigned';

  @override
  String get messageSalaryComingSoon =>
      'Salary planning is coming after the MVP.';

  @override
  String get messageHelpComingSoon => 'Help & support is coming after the MVP.';

  @override
  String get messageComingSoon => 'This is coming after the MVP.';

  @override
  String get billDetailsDeleteBill => 'Delete Bill';

  @override
  String deleteBillTitle(String bill) {
    return 'Delete $bill?';
  }

  @override
  String get deleteBillBody =>
      'The bill and its payment history will be removed from this phone. This can\'t be undone.';

  @override
  String messageBillDeleted(String bill) {
    return '$bill deleted';
  }

  @override
  String deleteTaskTitle(String task) {
    return 'Delete \"$task\"?';
  }

  @override
  String get deleteTaskBody =>
      'The task will be removed from this phone. This can\'t be undone.';

  @override
  String messageTaskDeleted(String task) {
    return '\"$task\" deleted';
  }

  @override
  String get deleteTaskTooltip => 'Delete task';

  @override
  String get deleteConfirm => 'Delete';

  @override
  String get deleteKeep => 'Keep';

  @override
  String get messageRemindersComingSoon =>
      'Bill reminders are coming after the MVP.';

  @override
  String get messageProfileSaved => 'Profile saved';

  @override
  String get logOutTitle => 'Log out of Darna?';

  @override
  String get logOutBody =>
      'Your household records are saved. You can log back in any time.';

  @override
  String get logOutStay => 'Stay in Darna';

  @override
  String get categoryTask => 'Task';

  @override
  String get categoryEvent => 'Event';

  @override
  String get categoryPurchase => 'Purchase';

  @override
  String get categoryBill => 'Bill';

  @override
  String get roleOwner => 'Household owner';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleMember => 'Member';

  @override
  String get commonUpcoming => 'Upcoming';

  @override
  String get commonCompleted => 'Completed';

  @override
  String get commonSave => 'Save';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonEmail => 'Email';

  @override
  String get commonPhone => 'Phone';

  @override
  String get commonYou => 'You';

  @override
  String get commonPaid => 'Paid';

  @override
  String get commonUnpaid => 'Unpaid';

  @override
  String get commonOpen => 'Open';

  @override
  String get commonDone => 'Done';

  @override
  String get commonType => 'Type';

  @override
  String get commonDate => 'Date';

  @override
  String get commonNotes => 'Notes';

  @override
  String get commonAssignee => 'Assignee';

  @override
  String get commonDue => 'Due';

  @override
  String get commonResponsible => 'Responsible';

  @override
  String get commonRepeats => 'Repeats';

  @override
  String commonBillCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills',
      one: '1 bill',
    );
    return '$_temp0';
  }

  @override
  String commonTaskCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return '$_temp0';
  }

  @override
  String get validationTaskTitle => 'Give the task a title.';

  @override
  String get validationName => 'Enter their name.';

  @override
  String get validationYourName => 'Enter your name.';

  @override
  String get validationAlreadyMember =>
      'This person is already in the household.';

  @override
  String get validationEmailTaken => 'This email belongs to another member.';

  @override
  String get chooseEyebrow => 'ADD AN OBLIGATION · 1 OF 2';

  @override
  String get chooseTitle => 'What are we adding?';

  @override
  String get chooseSubtitle =>
      'Choose a service. We\'ll keep only the details that matter for it.';

  @override
  String get chooseVariable => 'Variable amount · recurring or one-off';

  @override
  String get chooseFixedRecurring => 'Fixed amount · recurring';

  @override
  String get chooseFixedPlan => 'Fixed amount · payment plan';

  @override
  String get chooseMadeFor => 'Made for your household';

  @override
  String get chooseMadeForBody =>
      'Adding a service creates a tracking record only. No account connection or payment is required.';

  @override
  String get billCreatedEyebrow => 'BILL SAVED';

  @override
  String get billCreatedTitle => 'One less thing to remember';

  @override
  String billCreatedOnList(String title) {
    return '$title is on the list.';
  }

  @override
  String get billCreatedHouseholdSees =>
      'Your household can see the bill and who\'s taking care of it.';

  @override
  String billCreatedSavedTo(String month) {
    return 'Saved to $month';
  }

  @override
  String billCreatedSummary(
    String bills,
    String total,
    String paid,
    String remaining,
  ) {
    return '$bills · $total total. $paid recorded as paid; $remaining remains unpaid.';
  }

  @override
  String get billCreatedViewDetails => 'View Bill Details';

  @override
  String get billCreatedBackToAll => 'Back to All Bills';

  @override
  String editBillEyebrow(String month) {
    return 'EDIT BILL · $month';
  }

  @override
  String editBillTitle(String service) {
    return 'Edit $service bill';
  }

  @override
  String editBillDue(String date) {
    return 'Due $date';
  }

  @override
  String editBillDueAverage(String date, String average) {
    return 'Due $date · recent average $average';
  }

  @override
  String editBillMonthPaid(String month) {
    return '$month · paid';
  }

  @override
  String editBillVariableAmount(String service) {
    return '$service · variable amount';
  }

  @override
  String editBillFixedAmount(String service) {
    return '$service · fixed amount';
  }

  @override
  String get editBillFootnote =>
      'Changes update this household record only. Back keeps the existing bill unchanged.';

  @override
  String get editBillSave => 'Save changes';

  @override
  String get payFootnote =>
      'Confirmation returns to Bill Details with this paid record.';

  @override
  String get payTitle => 'Record a payment';

  @override
  String get payTheProvider => 'the provider';

  @override
  String get payAlreadyPaid => 'Already paid outside Darna?';

  @override
  String payTrackingOnly(String provider) {
    return 'This only updates your household\'s tracking record. Darna will not send money or pay $provider.';
  }

  @override
  String get payAmountPaid => 'Amount paid externally · DZD';

  @override
  String get payProviderReference => 'Provider reference';

  @override
  String get payDate => 'Payment date';

  @override
  String get payRecordedBy => 'Recorded by';

  @override
  String get payNote => 'Note / external receipt · optional';

  @override
  String get payNoteHint => 'e.g. Paid at the post office';

  @override
  String get payAfterConfirm => 'After you confirm';

  @override
  String payBillPaidRecorded(String title) {
    return '$title · Paid · recorded';
  }

  @override
  String payMonthPaid(String month, int count, int total) {
    return '$month paid · $count of $total';
  }

  @override
  String payMonthUnpaid(String month, int count, int total) {
    return '$month unpaid · $count of $total';
  }

  @override
  String get payReminderStops =>
      'This bill\'s reminder will stop. The payment is saved to its history.';

  @override
  String get payConfirm => 'Confirm payment record';

  @override
  String get dashTitle => 'The bigger picture';

  @override
  String get dashRemaining => 'Remaining to record this month';

  @override
  String dashPaidBills(String bills) {
    return 'Paid · $bills';
  }

  @override
  String dashUnpaidBills(String bills) {
    return 'Unpaid · $bills';
  }

  @override
  String dashPercentPaid(int percent, String total) {
    return '$percent% of $total recorded as paid';
  }

  @override
  String get dashMonthlyPayments => 'Monthly payments';

  @override
  String get dashRecordedSoFar => 'Recorded so far this month';

  @override
  String dashPaymentsRecorded(int count) {
    return 'Payments recorded · $count';
  }

  @override
  String get dashStillToRecord => 'Still to record';

  @override
  String dashInProgress(String month, String date) {
    return '¹ $month is in progress, through $date.  ·  Payments you recorded, not bank transactions.';
  }

  @override
  String dashInstallmentNote(int paid, int total, int left) {
    return '$paid of $total payments recorded · $left to go.';
  }

  @override
  String dashNextDate(String date) {
    return ' Next: $date.';
  }

  @override
  String get dashHomeStep => 'A home, one step at a time';

  @override
  String dashPaidToward(String total) {
    return 'Paid toward $total';
  }

  @override
  String get dashRemainingShort => 'Remaining';

  @override
  String get dashNextDue => 'Next due dates';

  @override
  String get dashAllPaid => 'Every bill this month is recorded as paid.';

  @override
  String get dashViewDetails => 'View financial details';

  @override
  String get finIntro =>
      'One clear view of what\'s planned, due and already recorded.';

  @override
  String get finTitle => 'Financial details';

  @override
  String get finSalary => 'Salary Distribution';

  @override
  String get finPlan => 'Your monthly plan';

  @override
  String get finPreview => 'Preview · after MVP';

  @override
  String get finIncome => 'Income · user-entered';

  @override
  String get finAllocated => 'Allocated budget';

  @override
  String get finUnallocated => 'Unallocated';

  @override
  String finAllocatedOf(String allocated, String income) {
    return '$allocated allocated of $income';
  }

  @override
  String finObligations(String month) {
    return '$month obligations';
  }

  @override
  String finUtilities(String bills) {
    return 'Utilities · $bills';
  }

  @override
  String finRent(String bills) {
    return 'Rent · $bills';
  }

  @override
  String finHousing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Housing · $count installments',
      one: 'Housing · 1 installment',
    );
    return '$_temp0';
  }

  @override
  String finTotal(String bills) {
    return 'Total · $bills';
  }

  @override
  String finPaidOf(int count, int total) {
    return 'Paid · $count of $total';
  }

  @override
  String finUnpaidOf(int count, int total) {
    return 'Unpaid · $count of $total';
  }

  @override
  String get finViewAll => 'View All Bills';

  @override
  String finThrough(String date) {
    return 'Through $date';
  }

  @override
  String get finSpending => 'Recorded spending';

  @override
  String get finNoPayments => 'No payments recorded yet this month';

  @override
  String finPaidOn(String title, String date) {
    return '$title · paid $date';
  }

  @override
  String finTotalThrough(String date) {
    return 'Total through $date';
  }

  @override
  String get finPlannedNotSpent => 'Planned isn\'t the same as spent';

  @override
  String get finPlannedBody =>
      'Budgets are your own allocations. Spending includes only payments you record; upcoming bills are not counted as spent.';

  @override
  String get assignWhoCanHelp => 'Who can help?';

  @override
  String get assignWhatNeedsHand => 'What needs a hand?';

  @override
  String assignWorkload(String bills, String tasks) {
    return '$bills upcoming · $tasks';
  }

  @override
  String assignYouWorkload(String load) {
    return 'You · $load';
  }

  @override
  String get assignAllPaid => 'Every bill is already recorded as paid.';

  @override
  String get assignChooseBill => 'Choose bill';

  @override
  String assignWillSee(String name) {
    return '$name will see the assignment';
  }

  @override
  String assignAlreadyResponsible(String name, String bill) {
    return '$name is already responsible for $bill.';
  }

  @override
  String assignMoves(String bill, String from, String to) {
    return '$bill moves from $from to $to. The bill amount and due date stay the same. This does not make a payment.';
  }

  @override
  String get assignWhatToBuy => 'What to buy';

  @override
  String get assignHintPurchase => 'e.g. Bread and milk';

  @override
  String get assignHintTask => 'e.g. Call the plumber';

  @override
  String get assignDeadline => 'Deadline';

  @override
  String get assignNote => 'Note · optional';

  @override
  String get assignPurchaseAppears =>
      'The purchase appears in their to-do list. Nothing moves money.';

  @override
  String get assignTaskAppears =>
      'The task appears in their to-do list. Nothing moves money.';

  @override
  String get assignTitle => 'Share a responsibility';

  @override
  String get assignSubtitle =>
      'A small handoff can make everyone\'s day lighter.';

  @override
  String assignAssigningTo(String name) {
    return 'Assigning to $name';
  }

  @override
  String get assignConfirm => 'Confirm assignment';

  @override
  String memberSummary(String bills, String pending) {
    return '$bills · $pending';
  }

  @override
  String memberPendingTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending tasks',
      one: '1 pending task',
    );
    return '$_temp0';
  }

  @override
  String get memberPending => 'Pending';

  @override
  String memberNothingPending(String name) {
    return 'Nothing pending for $name.';
  }

  @override
  String get memberNoCompleted => 'No completed tasks yet.';

  @override
  String get memberYourShare => 'Your share of the household.';

  @override
  String memberThanks(String name) {
    return 'Thanks for your help, $name.';
  }

  @override
  String memberNext(String date) {
    return 'Next: $date';
  }

  @override
  String get memberAssignedBills => 'Assigned bills';

  @override
  String memberNoBills(String name) {
    return 'No bills assigned to $name yet.';
  }

  @override
  String memberStillToRecord(int count) {
    return '$count still to record';
  }

  @override
  String memberCompletedOn(String date) {
    return 'Completed $date';
  }

  @override
  String get memberLinkedPurchases => 'Linked purchases';

  @override
  String memberNoPurchases(String name) {
    return 'No purchases assigned to $name yet. You can share a shopping responsibility from Family Space.';
  }

  @override
  String get memberAssignAnother => 'Assign another responsibility';

  @override
  String familyMemberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String familyPendingCount(int count) {
    return ' · $count pending';
  }

  @override
  String get familyEyebrow => 'FAMILY SPACE';

  @override
  String get familyTagline => 'A shared home. A little teamwork.';

  @override
  String get familyInviteButton => '+ Invite';

  @override
  String get familyAllRecorded =>
      'Every bill this month is recorded. Nice teamwork.';

  @override
  String familyCouldSomeoneHelp(String title, String date, String name) {
    return '$title is due $date. Could someone help $name with it this week?';
  }

  @override
  String get familyThisWeek => 'This week, together';

  @override
  String get familyBillsToRecord => 'Bills to record';

  @override
  String get familyOpenTasks => 'Open tasks';

  @override
  String get familyThisWeekFooter => 'this week';

  @override
  String get familyAssign => 'Assign responsibility';

  @override
  String get familyMembers => 'Members';

  @override
  String get familyInvite => 'Invite';

  @override
  String familyInvitationPending(String code) {
    return 'Invitation pending · $code';
  }

  @override
  String get familyWhoTakesCare => 'Who\'s taking care of what?';

  @override
  String get familyAllPaid => 'Every bill is recorded as paid.';

  @override
  String familyPaidLine(String title, String amount, String name, String date) {
    return '$title · $amount · $name · paid record added $date';
  }

  @override
  String get familyLittleThings => 'Little things, shared';

  @override
  String get familyNothingOpen => 'Nothing open. Enjoy the calm.';

  @override
  String familyWhenToday(String date) {
    return 'Today · $date';
  }

  @override
  String familyWhenTomorrow(String date) {
    return 'Tomorrow · $date';
  }

  @override
  String familyWhenOverdue(String date) {
    return 'Overdue · $date';
  }

  @override
  String get inviteIntro =>
      'Invite someone you trust to see shared bills, plans and household responsibilities.';

  @override
  String get inviteName => 'Member\'s name';

  @override
  String get inviteSend => 'Create invitation';

  @override
  String get inviteBackToFamily => 'Back to Family Space';

  @override
  String inviteTo(String household) {
    return 'Invite to $household';
  }

  @override
  String get inviteTitle => 'Home is better shared';

  @override
  String get inviteRole => 'Role';

  @override
  String get inviteRoleMember => 'Household member';

  @override
  String get inviteRoleAdmin => 'Admin · can manage members';

  @override
  String get inviteWhatTheySee => 'What they can see';

  @override
  String get inviteWhatTheySeeBody =>
      'Members can view shared household records, add tasks and record external payments. No banking information is connected.';

  @override
  String get inviteSent => 'Invitation created';

  @override
  String get invitePendingAcceptance => 'Pending acceptance';

  @override
  String inviteShareCode(String code) {
    return 'Share this code: $code';
  }

  @override
  String invitePlaceAtHome(String name) {
    return 'A place at home for $name.';
  }

  @override
  String inviteSentBody(String name) {
    return 'Send this code to $name, for example on WhatsApp. They enter it in Family Space › Join a household and appear here once they join. The code works once.';
  }

  @override
  String get inviteShareButton => 'Share code';

  @override
  String get inviteCopyButton => 'Copy code';

  @override
  String get messageInviteCopied => 'Invite code copied';

  @override
  String get inviteShareSubject => 'Join our household on Darna';

  @override
  String inviteShareMessage(String name, String household, String code) {
    return 'Hi $name! Join our household “$household” on Darna: open the app, go to Family Space › Join a household and enter the code $code. The code works once.';
  }

  @override
  String get inviteStatus => 'Invitation status';

  @override
  String get calBillBadge => 'BILL';

  @override
  String get calPaidBadge => 'PAID';

  @override
  String calBillDue(String title) {
    return '$title due';
  }

  @override
  String calBillPaid(String title) {
    return '$title paid';
  }

  @override
  String get calEyebrow => 'HOUSEHOLD PLANNER';

  @override
  String get calTitle => 'Room for everything';

  @override
  String get calWeekdays => 'M,T,W,T,F,S,S';

  @override
  String calLegendToday(String date) {
    return 'Outlined: today, $date';
  }

  @override
  String get calLegendDot => 'Dot: activity';

  @override
  String get calTodaySuffix => ' · Today';

  @override
  String calNothingPlanned(String date) {
    return 'Nothing planned for $date.';
  }

  @override
  String get calComingUp => 'Coming up';

  @override
  String get calNothingElse => 'Nothing else coming up. Enjoy the calm.';

  @override
  String get calAddEvent => 'Add Event';

  @override
  String createEyebrow(String household) {
    return '$household · PLANNER';
  }

  @override
  String get createTitle => 'Create task';

  @override
  String get createFieldTitle => 'Task · event title';

  @override
  String get createHint => 'e.g. Check meter reading';

  @override
  String get createNotes => 'Notes · optional';

  @override
  String get createInfoTitle => 'Household task, not a provider payment';

  @override
  String get createInfoBody =>
      'Save the task to your household plan. Nothing moves money.';

  @override
  String get createButton => 'Create Task';

  @override
  String get taskCreatedEyebrow => 'TASK SAVED';

  @override
  String get taskCreatedTitle => 'Your household planner is one step closer';

  @override
  String taskCreatedOnList(String category) {
    return 'Household $category, on the list.';
  }

  @override
  String get taskCreatedHouseholdSees =>
      'The household can see what\'s coming up next.';

  @override
  String taskCreatedKind(String category) {
    return 'Household $category';
  }

  @override
  String taskCreatedSavedTo(String month) {
    return 'Saved to $month';
  }

  @override
  String get taskCreatedPlanKnows =>
      'Your household plan now knows about this task.';

  @override
  String get taskCreatedViewPlanner => 'View in Planner';

  @override
  String get taskCreatedBack => 'Back to To-do List';

  @override
  String get todoEveryone => 'Everyone';

  @override
  String get todoMine => 'Mine';

  @override
  String todoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things to do. Many hands to help.',
      one: '1 thing to do. Many hands to help.',
      zero: 'All done. Enjoy the calm.',
    );
    return '$_temp0';
  }

  @override
  String todoCompletedLine(String date, String name) {
    return 'Completed $date · $name';
  }

  @override
  String todoTodayLine(String kind, String name) {
    return 'Today · $kind · $name';
  }

  @override
  String todoOverdueLine(String date, String kind, String name) {
    return 'Overdue · $date · $kind · $name';
  }

  @override
  String todoTodayTitle(String date) {
    return 'Today · $date';
  }

  @override
  String get todoEyebrow => 'HOUSEHOLD TO-DO LIST';

  @override
  String get todoTitle => 'The little things';

  @override
  String get todoWins => 'Small wins count.';

  @override
  String get todoNoneCompleted =>
      'No tasks completed yet this month. The first one feels great.';

  @override
  String todoCompletedThisMonth(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count household tasks completed this month. Thanks for keeping things moving.',
      one: '1 household task completed this month. Thanks for keeping things moving.',
    );
    return '$_temp0';
  }

  @override
  String get todoAddTask => 'Add Task';

  @override
  String get profileTagline => 'Darna · Your home, better managed.';

  @override
  String get profileEyebrow => 'PROFILE';

  @override
  String get profileTitle => 'Your corner of home';

  @override
  String get profileNotAdded => 'Not added';

  @override
  String get profileEditButton => 'Edit Profile';

  @override
  String get profileEditTitle => 'Edit profile';

  @override
  String get profilePhoneOptional => 'Phone · optional';

  @override
  String profileAnd(String first, String last) {
    return '$first and $last';
  }

  @override
  String profilePeople(int count, String who) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$who · $count people sharing the everyday.',
      one: '$who · 1 person sharing the everyday.',
    );
    return '$_temp0';
  }

  @override
  String get profileOpenFamily => 'Open Family Space';

  @override
  String get profileMakeYours => 'Make Darna yours';

  @override
  String get profileSettings => 'Settings';

  @override
  String get profileSettingsSub => 'Reminders, currency, language and account';

  @override
  String get profileHelpSub => 'A little guidance when you need it';

  @override
  String get anomalyKicker => 'POTENTIAL CHANGE · ELECTRICITY';

  @override
  String get anomalyTitle => 'A bill worth a look';

  @override
  String get anomalyInvestigateTitle => 'Investigating the spike';

  @override
  String anomalyDueLine(String month, String date) {
    return '$month bill · due $date';
  }

  @override
  String get anomalyHigherTitle => 'Higher than your recent average';

  @override
  String get anomalyHigherBody =>
      'This is a gentle heads-up, not a confirmed error. There may be a perfectly ordinary reason.';

  @override
  String get anomalyHomeElectricity => 'Home electricity';

  @override
  String get anomalyUsualAvg => 'Usual avg';

  @override
  String anomalyRecentAverage(String range) {
    return 'Recent average · $range';
  }

  @override
  String anomalyBasedOn(String bills) {
    return 'Based on 3 manually entered bills: $bills.';
  }

  @override
  String get anomalyExplainTitle => 'What might explain it?';

  @override
  String get anomalyExplainBody =>
      'More cooling, a longer billing period or a rate change can increase a bill. Check your entry and provider statement before deciding.';

  @override
  String get anomalyReviewBill => 'Review Bill';

  @override
  String get anomalyBackToAlert => 'Back to Alert';

  @override
  String get anomalyMarkExpected => 'Mark as Expected';

  @override
  String get anomalyInvestigate => 'Investigate';

  @override
  String anomalyMarkExpectedNote(String month) {
    return 'Mark as Expected dismisses this $month alert only. It doesn\'t change the amount or record a payment.';
  }

  @override
  String get anomalyInvestigateNote =>
      'More context helps. The household can discuss usage, cooling habits or billing period changes.';

  @override
  String get salaryTitle => 'Give your income a plan';

  @override
  String get salaryIncomeLabel => 'Monthly household income';

  @override
  String get salaryIncomeSource => 'Entered by you · Edit income';

  @override
  String get salaryRemaining => 'Remaining unallocated';

  @override
  String salaryAllocatedPercent(int percent) {
    return '$percent% allocated';
  }

  @override
  String get salaryFlexibleNote =>
      'Keep this flexible — every dinar doesn\'t need a job yet.';

  @override
  String salaryAllocatedTotal(String amount) {
    return '$amount allocated';
  }

  @override
  String salaryIncomeTotal(String amount) {
    return '$amount income';
  }

  @override
  String get salaryUtilities => 'Utilities';

  @override
  String get salaryUtilitiesSub => 'Electricity, water & gas';

  @override
  String get salaryRentSub => 'Monthly rental home';

  @override
  String get salaryHousingSub => 'Family home payment plan';

  @override
  String get salaryGroceries => 'Groceries';

  @override
  String get salaryGroceriesSub => 'Household shopping budget';

  @override
  String get salaryOther => 'Other';

  @override
  String get salaryOtherSub => 'Everyday flexibility';

  @override
  String get salaryYourAllocations => 'Your allocations';

  @override
  String get salaryEditAll => 'Edit all';

  @override
  String get salaryRulesTitle => 'Your money, your rules';

  @override
  String get salaryRulesBody =>
      'Amounts are user-controlled, not fixed percentages. This plan does not move money, connect a bank or automatically pay bills.';

  @override
  String get salaryEditAllocation => 'Edit allocation';

  @override
  String get errorNoConnection =>
      'No connection. Check your internet and try again.';

  @override
  String get errorWrongPassword => 'Wrong email or password.';

  @override
  String get errorEmailTaken =>
      'An account already uses this email. Log in instead.';

  @override
  String get errorWeakPassword =>
      'This password is too weak. Choose a longer one with letters and numbers.';

  @override
  String get errorEmailNotConfirmed =>
      'Confirm your email first: open the link we sent you, then log in.';

  @override
  String get errorUseEmail =>
      'Use your email address. Logging in with a phone number is not available yet.';

  @override
  String get errorInvalidCode => 'This code is wrong, expired or already used.';

  @override
  String get errorNotAllowed =>
      'You are not allowed to do this. Ask the household owner.';

  @override
  String get errorTooManyRequests =>
      'Too many attempts. Wait a minute and try again.';

  @override
  String get errorNeedsAccount =>
      'This needs an online account. The app is running in demo mode.';

  @override
  String get errorUnknown => 'Something went wrong. Please try again.';

  @override
  String get familyJoinLink => 'Have an invite code? Join a household';

  @override
  String get joinTitle => 'Join a household';

  @override
  String get joinIntro =>
      'Enter the invite code you received. You will join that household and see its members.';

  @override
  String get joinCodeLabel => 'Invite code';

  @override
  String get joinButton => 'Join household';

  @override
  String get joinValidation => 'Enter the invite code.';

  @override
  String messageJoined(String household) {
    return 'You joined $household.';
  }

  @override
  String get todoShowAll => 'Show all tasks';

  @override
  String get holidayBadge => 'HOLIDAY';

  @override
  String get holidayPublic => 'Public holiday';

  @override
  String holidayLine(String name) {
    return 'Public holiday · $name';
  }

  @override
  String get holidayNewYear => 'New Year\'s Day';

  @override
  String get holidayYennayer => 'Amazigh New Year (Yennayer)';

  @override
  String get holidayLabourDay => 'Labour Day';

  @override
  String get holidayIndependence => 'Independence Day';

  @override
  String get holidayRevolution => 'Revolution Day';

  @override
  String get settingsPush => 'Push notifications';

  @override
  String get settingsPushPermission => 'Permission';

  @override
  String get settingsPushAllowed => 'Allowed on this phone';

  @override
  String get settingsPushDenied => 'Blocked. Allow them in the phone settings';

  @override
  String get settingsPushNotAsked => 'Not allowed yet';

  @override
  String get settingsPushUnsupported => 'Available in the Android app';

  @override
  String get settingsPushAllow => 'Allow';

  @override
  String get settingsPushToken => 'Device token';

  @override
  String get settingsPushNoToken => 'Not available yet';

  @override
  String get settingsPushCopy => 'Copy';

  @override
  String get messageTokenCopied => 'Token copied';
}
