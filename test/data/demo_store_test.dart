import 'package:darna_app/data/demo_store.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/core/widgets/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late DemoStore store;

  setUp(() => store = DemoStore.seeded());

  test('seeded today and household', () {
    expect(store.today, DateTime(2026, 6, 16));
    expect(store.householdName, 'Larbi household');
    expect(store.members.map((m) => m.name),
        ['Maya Larbi', 'Omar Larbi', 'Lina Larbi']);
  });

  test('bills are sorted by due date', () {
    expect(store.bills.map((b) => b.id), ['b4', 'b3', 'b1', 'b2', 'b5']);
  });

  test('seeded statuses', () {
    expect(store.statusOf(store.billById('b1')), BillStatus.upcoming);
    expect(store.statusOf(store.billById('b3')), BillStatus.overdue);
    expect(store.statusOf(store.billById('b4')), BillStatus.paid);
  });

  test('month summary', () {
    final s = store.monthSummary;
    expect(s.totalDue, 56000);
    expect(s.totalPaid, 35000);
    expect(s.remaining, 21000);
    expect(s.paidCount, 1);
    expect(s.billCount, 5);
    expect(s.overdueCount, 1);
  });

  test('next upcoming bill is Electricity', () {
    expect(store.nextUpcomingBill!.id, 'b1');
  });

  test('payments for a bill, newest first', () {
    final rent = store.paymentsFor('b4');
    expect(rent.map((p) => p.paidOn),
        [DateTime(2026, 6, 1), DateTime(2026, 5, 1)]);
    expect(store.paymentsFor('b1').map((p) => p.amount), [3700, 3600, 3500]);
  });

  test('recentAverage uses up to 3 past payments, not the current one', () {
    expect(store.recentAverage('b1'), 3600);
    expect(store.recentAverage('b4'), 35000);
    final bill = store.addBill(
      service: DarnaServiceType.gas,
      title: 'New gas',
      amount: 900,
      dueDate: DateTime(2026, 6, 30),
      responsibleId: 'm1',
    );
    expect(store.recentAverage(bill.id), isNull);
  });

  test('recordPayment marks the bill paid and notifies', () {
    var notified = 0;
    store.addListener(() => notified++);

    final payment = store.recordPayment(
      billId: 'b1',
      amount: 4800,
      paidOn: DateTime(2026, 6, 16),
      paidById: 'm1',
      note: 'Paid at the post office',
    );

    expect(notified, 1);
    expect(store.statusOf(store.billById('b1')), BillStatus.paid);
    expect(store.paymentsFor('b1').first.id, payment.id);
    expect(payment.forDueDate, DateTime(2026, 6, 18));
    expect(payment.note, 'Paid at the post office');
    expect(store.nextUpcomingBill!.id, 'b2');
    expect(store.monthSummary.remaining, 16200);
  });

  test('recordPayment on an installment plan counts the installment', () {
    store.recordPayment(
      billId: 'b5',
      amount: 12500,
      paidOn: DateTime(2026, 6, 16),
      paidById: 'm1',
    );
    expect(store.billById('b5').paidInstallments, 37);
  });

  test('updateBill replaces the bill and notifies', () {
    var notified = 0;
    store.addListener(() => notified++);

    store.updateBill(store.billById('b2').copyWith(
      amount: 1700,
      responsibleId: 'm3',
      reference: 'W-77',
    ));

    expect(notified, 1);
    final water = store.billById('b2');
    expect(water.amount, 1700);
    expect(water.responsibleId, 'm3');
    expect(water.reference, 'W-77');
    expect(store.bills.length, 5);
  });

  test('addBill stores an upcoming bill in due-date order and notifies', () {
    var notified = 0;
    store.addListener(() => notified++);

    final bill = store.addBill(
      service: DarnaServiceType.water,
      title: 'Water - flat 2',
      amount: 1800,
      dueDate: DateTime(2026, 6, 17),
      responsibleId: 'm2',
      provider: 'SEAAL',
    );

    expect(notified, 1);
    expect(store.bills.length, 6);
    expect(store.bills[2].id, bill.id);
    expect(store.billById(bill.id).title, 'Water - flat 2');
    expect(store.statusOf(bill), BillStatus.upcoming);
    expect(store.monthSummary.totalDue, 57800);
    expect(store.nextUpcomingBill!.id, bill.id);
  });

  test('addBill gives every bill a unique id', () {
    Bill add() => store.addBill(
          service: DarnaServiceType.gas,
          title: 'Gas',
          amount: 100,
          dueDate: DateTime(2026, 6, 30),
          responsibleId: 'm1',
        );
    final ids = {add().id, add().id, ...store.bills.map((b) => b.id)};
    expect(ids.length, 7);
  });

  group('tasks', () {
    test('seeded tasks sorted by due date', () {
      expect(store.tasks.map((t) => t.id), ['t5', 't4', 't1', 't2', 't3']);
      expect(store.openTaskCount, 3);
      expect(store.completedThisMonth, 2);
    });

    test('me is the household owner until sign-in exists', () {
      expect(store.me.id, 'm1');
    });

    test('nextOpenTask is the earliest open task', () {
      expect(store.nextOpenTask!.id, 't1');
    });

    test('toggleTask completes today and reopens', () {
      var notified = 0;
      store.addListener(() => notified++);

      store.toggleTask('t1');
      expect(store.taskById('t1').isDone, isTrue);
      expect(store.taskById('t1').completedOn, DateTime(2026, 6, 16));
      expect(store.openTaskCount, 2);
      expect(store.nextOpenTask!.id, 't2');

      store.toggleTask('t1');
      expect(store.taskById('t1').isDone, isFalse);
      expect(store.taskById('t1').completedOn, isNull);
      expect(notified, 2);
    });

    test('addTask stores an open task and notifies', () {
      var notified = 0;
      store.addListener(() => notified++);

      final task = store.addTask(
        title: '  Buy bread ',
        dueDate: DateTime(2026, 6, 17, 15, 30),
        assigneeId: 'm3',
        category: 'Purchase',
        notes: 'Two baguettes',
      );

      expect(notified, 1);
      expect(task.title, 'Buy bread');
      expect(task.dueDate, DateTime(2026, 6, 17));
      expect(task.isDone, isFalse);
      expect(store.tasks.length, 6);
      expect(store.taskById(task.id).notes, 'Two baguettes');
    });
  });

  group('members', () {
    test('inviteMember adds a pending member with a code', () {
      var notified = 0;
      store.addListener(() => notified++);

      final m = store.inviteMember(
        name: ' Samira Larbi ',
        email: 'Samira@Example.com',
        role: MemberRole.admin,
      );

      expect(notified, 1);
      expect(m.name, 'Samira Larbi');
      expect(m.email, 'samira@example.com');
      expect(m.role, MemberRole.admin);
      expect(m.isPending, isTrue);
      expect(m.inviteCode, matches(RegExp(r'^DARNA-[A-Z0-9]{4}$')));
      expect(store.members.last.id, m.id);
      expect(store.activeMembers.length, 3);
    });

    test('hasMemberWithEmail ignores case', () {
      expect(store.hasMemberWithEmail('OMAR.larbi@example.com'), isTrue);
      expect(store.hasMemberWithEmail('nobody@example.com'), isFalse);
    });

    test('billsFor and tasksFor', () {
      expect(store.billsFor('m2').map((b) => b.id), ['b3', 'b1']);
      expect(store.tasksFor('m2').map((t) => t.id), ['t4', 't2']);
    });
  });

  test('paymentsIn returns a month\'s payments by date', () {
    expect(store.paymentsIn(2026, 6).map((p) => p.id), ['p1']);
    expect(store.paymentsIn(2026, 5).map((p) => p.amount).fold<int>(0, (a, b) => a + b),
        54750);
    expect(store.paymentsIn(2026, 1), isEmpty);
  });

  test('installmentBill is the bill with a payment plan', () {
    expect(store.installmentBill!.id, 'b5');
  });

  group('auth', () {
    test('starts signed out; me is the owner', () {
      expect(store.currentUser, isNull);
      expect(store.me.id, 'm1');
    });

    test('signIn with a member email becomes that member', () {
      store.signIn(email: ' Omar.Larbi@example.com ');
      expect(store.me.id, 'm2');
      expect(store.currentUser!.name, 'Omar Larbi');
      expect(store.currentUser!.email, 'omar.larbi@example.com');
    });

    test('signIn with an unknown email names the owner from it', () {
      store.signIn(email: 'sara.k@x.dz');
      expect(store.me.id, 'm1');
      expect(store.me.name, 'Sara K');
      expect(store.me.email, 'sara.k@x.dz');
      expect(store.memberById('m1').role, MemberRole.owner);
    });

    test('signIn with a phone number keeps the owner', () {
      store.signIn(email: '+213 555 0148');
      expect(store.me.id, 'm1');
      expect(store.me.name, 'Maya Larbi');
    });

    test('register uses the typed name', () {
      store.register(name: '  Nour Larbi ', email: 'nour@darna.dz');
      expect(store.currentUser!.name, 'Nour Larbi');
      expect(store.me.email, 'nour@darna.dz');
    });

    test('signOut clears the session and notifies', () {
      var notified = 0;
      store.signIn(email: 'omar.larbi@example.com');
      store.addListener(() => notified++);
      store.signOut();
      expect(store.currentUser, isNull);
      expect(notified, 1);
    });

    test('updateProfile changes my member everywhere', () {
      store.signIn(email: 'maya.larbi@example.com');
      store.updateProfile(
        name: 'Mayssa Larbi',
        email: 'mayssa@example.com',
        phone: '+213 661 22 33 44',
      );
      expect(store.memberById('m1').name, 'Mayssa Larbi');
      expect(store.currentUser!.phone, '+213 661 22 33 44');
      expect(store.hasMemberWithEmail('mayssa@example.com'), isTrue);
    });
  });

  test('member lookup', () {
    expect(store.memberById('m2').name, 'Omar Larbi');
    expect(store.memberById('m1').role, MemberRole.owner);
  });
}
