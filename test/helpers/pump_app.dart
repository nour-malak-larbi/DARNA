import 'package:darna_app/core/theme/darna_theme.dart';
import 'package:darna_app/data/darna_scope.dart';
import 'package:darna_app/data/demo_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Pumps [home] under a [DarnaScope] so screens can read the demo store.
Future<DemoStore> pumpWithStore(
  WidgetTester tester,
  Widget home, {
  DemoStore? store,
}) async {
  final s = store ?? DemoStore.seeded();
  tester.view.physicalSize = const Size(430 * 3, 932 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    DarnaScope(
      store: s,
      child: MaterialApp(theme: DarnaTheme.light, home: home),
    ),
  );
  await tester.pumpAndSettle();
  return s;
}
