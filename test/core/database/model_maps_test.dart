import 'package:darna_app/core/database/seed_data.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/bills/data/models/payment.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:darna_app/features/planner/data/models/household_task.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every model survives a trip to a table row and back unchanged.
void main() {
  test('Member', () {
    for (final m in SeedData.members()) {
      expect(Member.fromMap(m.toMap(householdId: 'h1')), m);
    }
    const pending = Member(
      id: 'x',
      name: 'Samira',
      email: 's@x.dz',
      role: MemberRole.admin,
      avatarAsset: 'a.png',
      isPending: true,
      inviteCode: 'DARNA-AB12',
    );
    expect(Member.fromMap(pending.toMap(householdId: 'h1')), pending);
  });

  test('Bill, including installments', () {
    for (final b in SeedData.bills()) {
      expect(Bill.fromMap(b.toMap(householdId: 'h1')), b);
    }
  });

  test('Payment', () {
    for (final p in SeedData.payments()) {
      expect(Payment.fromMap(p.toMap()), p);
    }
  });

  test('HouseholdTask, done and open', () {
    for (final t in SeedData.tasks()) {
      expect(HouseholdTask.fromMap(t.toMap(householdId: 'h1')), t);
    }
  });

  test('dates are stored as YYYY-MM-DD text, yes/no as 0/1', () {
    final row = SeedData.tasks().last.toMap(householdId: 'h1');
    expect(row['due_date'], '2026-06-01');
    expect(row['is_done'], 1);
  });
}
