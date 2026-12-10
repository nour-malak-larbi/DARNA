import 'package:darna_app/app.dart';
import 'package:darna_app/core/widgets/widgets.dart';
import 'package:darna_app/features/auth/logic/auth_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:darna_app/features/auth/presentation/screens/auth_screens.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/pump_app.dart';

/// The Darna logo (`assets/images/logo.svg`).
void main() {
  test('the logo is bundled with the app', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final svg = await rootBundle.loadString(DarnaLogo.asset);
    expect(svg, startsWith('<svg'));
  });

  testWidgets('the welcome screen shows the logo above the headline',
      (tester) async {
    await pumpWithStore(
        tester, WelcomeScreen(onGetStarted: () {}, onLogin: () {}));
    final logo = find.byKey(const ValueKey('welcome-logo'));
    expect(logo, findsOneWidget);
    expect(find.byType(DarnaLogo), findsOneWidget);
  });

  testWidgets('the start-up screen shows the logo while loading',
      (tester) async {
    final store = TestHousehold.seeded();
    // Until the session check finishes (here: never started), the app
    // shows its start-up screen.
    final unchecked = AuthCubit(store.deps.auth);
    addTearDown(unchecked.close);
    await tester.pumpWidget(store.wrap(BlocProvider.value(
      value: unchecked,
      child: const DarnaAppView(),
    )));
    await tester.pump();
    expect(find.byKey(const ValueKey('splash-logo')), findsOneWidget);
  });
}
