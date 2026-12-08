class MonthSummary {
  const MonthSummary({
    required this.totalDue,
    required this.totalPaid,
    required this.paidCount,
    required this.billCount,
    required this.overdueCount,
  });

  final int totalDue;
  final int totalPaid;
  final int paidCount;
  final int billCount;
  final int overdueCount;

  int get remaining => totalDue - totalPaid;
  int get unpaidCount => billCount - paidCount;
}
