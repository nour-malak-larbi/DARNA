class Payment {
  const Payment({
    required this.id,
    required this.billId,
    required this.amount,
    required this.paidOn,
    required this.forDueDate,
    required this.paidById,
    this.note = '',
  });

  final String id;
  final String billId;
  final int amount;
  final DateTime paidOn;

  /// The bill due date this payment settles; the bill counts as paid while
  /// its current `Bill.dueDate` equals this value.
  final DateTime forDueDate;
  final String paidById;
  final String note;
}
