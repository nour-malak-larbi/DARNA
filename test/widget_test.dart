import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:darna_app/app.dart';
import 'package:darna_app/core/widgets/ui_kit_showcase.dart';
import 'package:darna_app/core/widgets/widgets.dart';

import 'helpers/pump_app.dart';

void main() {
  testWidgets('DarnaApp creates its Cubits and opens the shell after login',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(430 * 3, 932 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const DarnaApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'omar.larbi@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'secret123');
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    expect(find.text('Your services'), findsOneWidget);
    expect(find.text('Omar'), findsOneWidget);
  });

  testWidgets('Authentication flow navigates Welcome -> Login -> Forgot Password -> Registration',
      (WidgetTester tester) async {
    await tester.pumpWidget(const DarnaApp());
    await tester.pumpAndSettle();

    // Welcome screen
    expect(find.text('A little more calm.\nA lot more home.'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Log In'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Log In'));
    await tester.pumpAndSettle();

    // Login screen
    expect(find.text('Welcome back'), findsOneWidget);
    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();

    // Forgot Password screen + sent state
    expect(find.text("Let's get you back in"), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'nour@darna.dz');
    await tester.tap(find.text('Send reset instructions'));
    await tester.pumpAndSettle();
    expect(find.text('Check your inbox'), findsOneWidget);

    // Back to Login -> Create an account
    await tester.scrollUntilVisible(
      find.text('Back to Log In'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Back to Log In'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('New to Darna? Create an account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('New to Darna? Create an account'));
    await tester.pumpAndSettle();

    // Registration screen
    expect(find.text('Make room\nfor calm'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
  });

  testWidgets('Darna UI kit showcase renders and handles interactions',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      testApp(const DarnaUiKitShowcase()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Darna / Reusable UI kit'), findsOneWidget);
    expect(find.byType(DarnaBottomNavBar), findsOneWidget);

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Remaining unallocated'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Remaining unallocated'), findsOneWidget);
  });
}
