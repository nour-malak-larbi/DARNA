/// Names given to pushed routes so multi-step flows can pop back to, or
/// past, a known point (e.g. remove the add-bill steps once a bill is saved).
abstract final class AppRoutes {
  /// Choose service and Add bill steps; removed when the bill is created.
  static const addBill = 'add-bill';

  /// Bill details; the anomaly flow pops back to it.
  static const billDetails = 'bill-details';

  /// Create task form; removed when the task is created.
  static const createTask = 'create-task';
}
