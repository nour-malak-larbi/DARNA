import 'package:darna_app/data/demo_store.dart';
import 'package:flutter/widgets.dart';

/// Makes the [DemoStore] available to every screen, including pushed routes,
/// and rebuilds dependents whenever the store notifies.
class DarnaScope extends InheritedNotifier<DemoStore> {
  const DarnaScope({
    super.key,
    required DemoStore store,
    required super.child,
  }) : super(notifier: store);

  static DemoStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<DarnaScope>();
    assert(scope != null, 'No DarnaScope found above this widget.');
    return scope!.notifier!;
  }
}
