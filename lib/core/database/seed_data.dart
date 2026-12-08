import 'package:darna_app/core/constants/service_type.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/bills/data/models/payment.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:darna_app/features/planner/data/models/household_task.dart';

/// The demo household ("Larbi household") the app starts with.
///
/// Each getter returns a fresh list, so callers can mutate their copy.
/// Dates are written around [today] (16 June 2026), which tests use. The
/// `...On(day)` versions move every date so that `day` plays the role of
/// 16 June: a fresh install on any day looks like the demo (electricity due
/// in 2 days, gas 4 days overdue, and so on).
abstract final class SeedData {
  static final DateTime today = DateTime(2026, 6, 16);

  /// Id of the one local household.
  static const householdId = 'h1';

  static const householdName = 'Larbi household';

  static List<Member> members() => const [
        Member(
          id: 'm1',
          name: 'Maya Larbi',
          email: 'maya.larbi@example.com',
          phone: '+213 555 0148',
          role: MemberRole.owner,
          avatarAsset: 'assets/images/avatar_maya.png',
        ),
        Member(
          id: 'm2',
          name: 'Omar Larbi',
          email: 'omar.larbi@example.com',
          role: MemberRole.admin,
          avatarAsset: 'assets/images/avatar_omar.png',
        ),
        Member(
          id: 'm3',
          name: 'Lina Larbi',
          email: 'lina.larbi@example.com',
          role: MemberRole.member,
          avatarAsset: 'assets/images/avatar_lina.png',
        ),
      ];

  static List<Bill> bills() => [
        Bill(
          id: 'b1',
          service: DarnaServiceType.electricity,
          title: 'Electricity',
          provider: 'Sonelgaz',
          reference: 'SNG-4821',
          amount: 4800,
          dueDate: DateTime(2026, 6, 18),
          responsibleId: 'm2',
        ),
        Bill(
          id: 'b2',
          service: DarnaServiceType.water,
          title: 'Water',
          provider: 'SEAAL',
          amount: 1600,
          dueDate: DateTime(2026, 6, 20),
          responsibleId: 'm1',
        ),
        Bill(
          id: 'b3',
          service: DarnaServiceType.gas,
          title: 'Gas',
          provider: 'Sonelgaz',
          amount: 2100,
          dueDate: DateTime(2026, 6, 12),
          responsibleId: 'm2',
        ),
        Bill(
          id: 'b4',
          service: DarnaServiceType.rent,
          title: 'Rent',
          provider: 'Landlord',
          amount: 35000,
          dueDate: DateTime(2026, 6, 1),
          responsibleId: 'm1',
        ),
        Bill(
          id: 'b5',
          service: DarnaServiceType.housingInstallments,
          title: 'Housing installments',
          provider: 'AADL',
          amount: 12500,
          dueDate: DateTime(2026, 6, 28),
          responsibleId: 'm1',
          totalInstallments: 120,
          paidInstallments: 36,
        ),
      ];

  static List<Payment> payments() => [
        Payment(
          id: 'p1',
          billId: 'b4',
          amount: 35000,
          paidOn: DateTime(2026, 6, 1),
          forDueDate: DateTime(2026, 6, 1),
          paidById: 'm1',
        ),
        // Earlier months, so details screens have history and an average.
        _past('p2', 'b1', 3500, DateTime(2026, 3, 18), 'm2'),
        _past('p3', 'b1', 3600, DateTime(2026, 4, 18), 'm2'),
        _past('p4', 'b1', 3700, DateTime(2026, 5, 18), 'm2'),
        _past('p5', 'b2', 1550, DateTime(2026, 5, 20), 'm1'),
        _past('p6', 'b3', 2000, DateTime(2026, 5, 12), 'm2'),
        _past('p7', 'b4', 35000, DateTime(2026, 5, 1), 'm1'),
        _past('p8', 'b5', 12500, DateTime(2026, 5, 28), 'm1'),
      ];

  static List<HouseholdTask> tasks() => [
        HouseholdTask(
          id: 't1',
          title: 'Pick up pantry essentials',
          dueDate: DateTime(2026, 6, 16),
          assigneeId: 'm3',
          category: 'Purchase',
        ),
        HouseholdTask(
          id: 't2',
          title: 'Check meter reading',
          dueDate: DateTime(2026, 6, 17),
          assigneeId: 'm2',
        ),
        HouseholdTask(
          id: 't3',
          title: 'Prepare building documents',
          dueDate: DateTime(2026, 6, 19),
          assigneeId: 'm1',
        ),
        HouseholdTask(
          id: 't4',
          title: 'Compare electricity statements',
          dueDate: DateTime(2026, 6, 12),
          assigneeId: 'm2',
          isDone: true,
          completedOn: DateTime(2026, 6, 12),
        ),
        HouseholdTask(
          id: 't5',
          title: 'Upload rent receipt',
          dueDate: DateTime(2026, 6, 1),
          assigneeId: 'm1',
          isDone: true,
          completedOn: DateTime(2026, 6, 1),
        ),
      ];

  static List<Bill> billsOn(DateTime day) => [
        for (final b in bills()) b.copyWith(dueDate: _move(b.dueDate, day)),
      ];

  static List<Payment> paymentsOn(DateTime day) => [
        for (final p in payments())
          p.copyWith(
            paidOn: _move(p.paidOn, day),
            forDueDate: _move(p.forDueDate, day),
          ),
      ];

  static List<HouseholdTask> tasksOn(DateTime day) => [
        for (final t in tasks())
          t.copyWith(
            dueDate: _move(t.dueDate, day),
            completedOn:
                t.completedOn == null ? null : _move(t.completedOn!, day),
          ),
      ];

  /// [date] moved by as many days as [day] is after (or before) [today].
  static DateTime _move(DateTime date, DateTime day) {
    final days = DateTime.utc(day.year, day.month, day.day)
        .difference(DateTime.utc(today.year, today.month, today.day))
        .inDays;
    return DateTime(date.year, date.month, date.day + days);
  }

  /// A payment made on the due date of an earlier occurrence of a bill.
  static Payment _past(
    String id,
    String billId,
    int amount,
    DateTime due,
    String paidById,
  ) {
    return Payment(
      id: id,
      billId: billId,
      amount: amount,
      paidOn: due,
      forDueDate: due,
      paidById: paidById,
    );
  }
}
