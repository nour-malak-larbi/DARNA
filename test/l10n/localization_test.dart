import 'package:darna_app/core/utils/formatters.dart';
import 'package:darna_app/features/bills/presentation/screens/bills_screens.dart';
import 'package:darna_app/features/dashboard/presentation/screens/dashboard_screens.dart';
import 'package:darna_app/features/family/presentation/screens/family_screens.dart';
import 'package:darna_app/features/home/presentation/screens/home_screen.dart';
import 'package:darna_app/features/planner/presentation/screens/planner_screens.dart';
import 'package:darna_app/features/profile/presentation/screens/profile_screens.dart';
import 'package:darna_app/features/salary/presentation/screens/salary_screens.dart';
import 'package:darna_app/core/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart' show Intl;

import '../helpers/pump_app.dart';

const _ar = Locale('ar');
const _fr = Locale('fr');

TextDirection _direction(WidgetTester tester, Type screen) =>
    Directionality.of(tester.element(find.byType(screen)));

void main() {
  setUpAll(loadDateFormats);
  tearDown(() => Intl.defaultLocale = null);

  group('Home', () {
    testWidgets('in Arabic: Arabic text, right-to-left, no overflow',
        (tester) async {
      await pumpWithStore(tester, const HomeScreen(), locale: _ar);

      expect(_direction(tester, HomeScreen), TextDirection.rtl);
      expect(find.text('صباح الخير،'), findsOneWidget);
      expect(find.text('خدماتك'), findsOneWidget);
      expect(find.text('الرئيسية'), findsOneWidget); // bottom bar
      // The next bill's amount uses the Arabic currency label.
      expect(find.textContaining('دج'), findsWidgets);
      // No English left on the translated parts.
      expect(find.text('Good morning,'), findsNothing);
      expect(find.text('Your services'), findsNothing);
      expect(find.text('Home'), findsNothing);
      // Layout overflows fail the test on their own.
    });

    testWidgets('in French: French text, left-to-right, no overflow',
        (tester) async {
      await pumpWithStore(tester, const HomeScreen(), locale: _fr);

      expect(_direction(tester, HomeScreen), TextDirection.ltr);
      expect(find.text('Bonjour,'), findsOneWidget);
      expect(find.text('Vos services'), findsOneWidget);
      expect(find.text('Accueil'), findsOneWidget);
      expect(find.text('Good morning,'), findsNothing);
    });
  });

  group('the other translated screens fit in Arabic and French', () {
    final screens = <String, Widget>{
      'All bills': const AllBillsScreen(),
      'Add bill': const AddBillScreen(),
      'Bill details': const BillDetailsScreen(billId: 'b1'),
      'Settings': const SettingsScreen(),
      'Choose service': const ChooseServiceScreen(),
      'Edit bill': const EditBillScreen(billId: 'b2'),
      'Record payment': const ManualRecordPaymentScreen(billId: 'b2'),
      'Bill created': const BillCreatedScreen(billId: 'b1'),
      'Dashboard': const DashboardScreen(),
      'Financial details': const FinancialDetailsScreen(),
      'Family space': const FamilySpaceScreen(),
      'Member details': const FamilyMemberDetailsScreen(memberId: 'm2'),
      'Assign responsibility': const AssignResponsibilityScreen(),
      'Invite member': const InviteMemberScreen(),
      'Planner calendar': const PlannerCalendarScreen(),
      'To-do list': const TodoListScreen(),
      'Create task': const CreateTaskScreen(),
      'Task created': const TaskCreatedScreen(taskId: 't1'),
      'Profile': const ProfileScreen(),
      'Salary distribution': const SalaryDistributionScreen(),
      'Bill anomaly alert': const BillAnomalyAlertScreen(),
      'Investigate electricity': const InvestigateElectricityScreen(),
    };
    for (final locale in [_ar, _fr]) {
      for (final entry in screens.entries) {
        testWidgets('${entry.key} in ${locale.languageCode}', (tester) async {
          await pumpWithStore(tester, entry.value, locale: locale);
          expect(
            _direction(tester, entry.value.runtimeType),
            locale == _ar ? TextDirection.rtl : TextDirection.ltr,
          );
        });
      }
    }

    testWidgets('All bills shows Arabic filters and Algerian month names',
        (tester) async {
      await pumpWithStore(tester, const AllBillsScreen(), locale: _ar);
      expect(find.text('الكل'), findsOneWidget);
      expect(find.text('جوان 2026 · دج'), findsOneWidget);
      expect(find.text('All'), findsNothing);
    });

    testWidgets('Salary distribution shows Arabic text and dinar amounts',
        (tester) async {
      await pumpWithStore(tester, const SalaryDistributionScreen(),
          locale: _ar);
      expect(find.text('ضع خطة لدخلك'), findsOneWidget);
      expect(find.text('6,500 دج'), findsOneWidget);
      expect(find.text('Give your income a plan'), findsNothing);
    });

    testWidgets('Bill alert shows French text and French month names',
        (tester) async {
      await pumpWithStore(tester, const BillAnomalyAlertScreen(), locale: _fr);
      expect(find.text('Une facture à vérifier'), findsOneWidget);
      expect(find.text('Facture de juin · échéance le 18 juin'),
          findsOneWidget);
      expect(find.text('A bill worth a look'), findsNothing);
    });
  });

  group('formatting follows the language', () {
    final day = DateTime(2026, 6, 18);

    test('English (unchanged)', () {
      Intl.defaultLocale = 'en';
      expect(formatDzd(4800), '4,800 DZD');
      expect(formatShortDate(day), 'Jun 18');
      expect(formatLongDate(day), 'June 18, 2026');
    });

    test('French: spaces between thousands, French months', () {
      Intl.defaultLocale = 'fr';
      expect(formatDzd(4800), '4 800 DZD');
      expect(formatLongDate(day), '18 juin 2026');
      expect(formatMonthYear(day), 'juin 2026');
    });

    test('Arabic: Western digits, Algerian months, دج', () {
      Intl.defaultLocale = 'ar';
      expect(formatDzd(4800), '4,800 دج');
      expect(formatLongDate(day), '18 جوان 2026');
      expect(formatMonthDay(DateTime(2026, 1, 5)), '5 جانفي');
    });

    test('amounts typed with spaces are understood', () {
      expect(parseAmount('4 800'), 4800);
      expect(parseAmount('4 800'), 4800);
      expect(parseAmount('1,600'), 1600);
    });
  });

  group('language choice', () {
    testWidgets('Settings → Language switches the app and saves the choice',
        (tester) async {
      final store =
          await pumpWithStore(tester, const SettingsScreen(), locale: _fr);
      expect(find.text('Langue'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('settings-language')));
      await tester.pumpAndSettle();
      expect(find.text('العربية'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('language-ar')));
      await tester.pumpAndSettle();

      expect(store.settings.state.languageCode, 'ar');
      // Saved in the repository, so it is there after a restart.
      expect((await store.deps.settings.load()).languageCode, 'ar');
    });

    testWidgets('the app opens in the saved language', (tester) async {
      final store = TestHousehold.seeded();
      await store.ready;
      await store.settings.setLocale('ar');
      tester.view.physicalSize = const Size(430 * 3, 932 * 3);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(store.app());
      await tester.pumpAndSettle();

      expect(find.text('ابدأ الآن'), findsOneWidget); // Get Started
      expect(find.text('Get Started'), findsNothing);
      expect(
        Directionality.of(tester.element(find.text('ابدأ الآن'))),
        TextDirection.rtl,
      );
    });

    testWidgets('choosing "Phone language" clears the saved choice',
        (tester) async {
      final store = TestHousehold.seeded();
      await store.ready;
      await store.settings.setLocale('fr');
      await pumpWithStore(tester, const SettingsScreen(), store: store);

      await tester.tap(find.byKey(const ValueKey('settings-language')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('language-phone')));
      await tester.pumpAndSettle();

      expect(store.settings.state.languageCode, isNull);
    });
  });

  testWidgets('the sign-in screens fit in Arabic', (tester) async {
    final store = TestHousehold.seeded();
    await store.ready;
    await store.settings.setLocale('ar');
    tester.view.physicalSize = const Size(430 * 3, 932 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(store.app());
    await tester.pumpAndSettle();

    Future<void> tap(String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    await tap('ابدأ الآن'); // Get Started -> Register
    expect(find.text('إنشاء حساب'), findsOneWidget);
    await tap('لديك حساب في دارنا؟ سجّل الدخول'); // -> Log in
    expect(find.text('مرحبًا بعودتك'), findsOneWidget);
    await tap('نسيت كلمة المرور؟'); // -> Forgot password
    expect(find.text('لنُعِدك إلى حسابك'), findsOneWidget);
    // Layout overflows fail the test on their own.
  });

  testWidgets('back arrows point the other way in Arabic', (tester) async {
    await pumpWithStore(tester, const SettingsScreen(), locale: _ar);
    expect(find.byType(MirrorInRtl), findsWidgets);
    expect(
      find.descendant(
        of: find.byType(MirrorInRtl).first,
        matching: find.byType(Transform),
      ),
      findsOneWidget,
    );
  });
}
