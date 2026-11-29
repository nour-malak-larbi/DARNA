import 'dart:math';

import 'package:darna_app/core/user/darna_user.dart';
import 'package:darna_app/data/models.dart';
import 'package:darna_app/widgets/widgets.dart';
import 'package:flutter/foundation.dart';

/// In-memory household data for the MVP demo. No backend: everything lives
/// here and screens rebuild through [DarnaScope] when it changes.
class DemoStore extends ChangeNotifier {
  DemoStore({
    required this.today,
    required this.householdName,
    required List<Member> members,
    required List<Bill> bills,
    required List<Payment> payments,
    List<HouseholdTask> tasks = const [],
    Random? random,
  })  : _random = random ?? Random(),
        _members = List.of(members),
        _bills = List.of(bills),
        _payments = List.of(payments),
        _tasks = List.of(tasks);

  factory DemoStore.seeded() {
    return DemoStore(
      today: DateTime(2026, 6, 16),
      householdName: 'Larbi household',
      members: const [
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
      ],
      bills: [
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
      ],
      payments: [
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
      ],
      tasks: [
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
      ],
    );
  }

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

  /// Fixed demo date so the dummy data always looks the same.
  final DateTime today;
  final String householdName;
  final List<Member> _members;
  final List<Bill> _bills;
  final List<Payment> _payments;
  final List<HouseholdTask> _tasks;
  final Random _random;

  /// Members who have joined (not pending invitations).
  List<Member> get activeMembers =>
      List.unmodifiable(_members.where((m) => !m.isPending));

  int get pendingInviteCount => _members.where((m) => m.isPending).length;

  bool hasMemberWithEmail(String email) {
    final wanted = email.trim().toLowerCase();
    return _members.any((m) => m.email.toLowerCase() == wanted);
  }

  /// Bills this member is responsible for, by due date.
  List<Bill> billsFor(String memberId) =>
      bills.where((b) => b.responsibleId == memberId).toList();

  /// Tasks assigned to this member, by due date.
  List<HouseholdTask> tasksFor(String memberId) =>
      tasks.where((t) => t.assigneeId == memberId).toList();

  Member inviteMember({
    required String name,
    required String email,
    MemberRole role = MemberRole.member,
  }) {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    String code;
    do {
      code = 'DARNA-${List.generate(4, (_) => alphabet[_random.nextInt(alphabet.length)]).join()}';
    } while (_members.any((m) => m.inviteCode == code));

    final member = Member(
      id: _newId('member'),
      name: name.trim(),
      email: email.trim().toLowerCase(),
      role: role,
      avatarAsset: 'assets/images/home/member_avatar.png',
      isPending: true,
      inviteCode: code,
    );
    _members.add(member);
    notifyListeners();
    return member;
  }

  /// The member using the app (the owner until someone signs in).
  Member get me => memberById(_meId ?? _members.first.id);
  String? _meId;
  bool _signedIn = false;

  /// The signed-in user, or null when signed out.
  DarnaUser? get currentUser => _signedIn
      ? DarnaUser(name: me.name, email: me.email, phone: me.phone)
      : null;

  /// Demo sign-in: no password check. A member's email or phone signs in as
  /// that member; any other email becomes the household owner, named from it.
  void signIn({required String email}) {
    final login = email.trim().toLowerCase();
    final match = _members.where((m) =>
        !m.isPending &&
        (m.email.toLowerCase() == login ||
            (m.phone.isNotEmpty &&
                m.phone.replaceAll(' ', '') == login.replaceAll(' ', ''))));
    if (match.isNotEmpty) {
      _meId = match.first.id;
    } else {
      _meId = _members.first.id;
      if (login.contains('@')) {
        _replaceMember(me.copyWith(name: _nameFromEmail(login), email: login));
      }
    }
    _signedIn = true;
    notifyListeners();
  }

  /// Demo registration: the new account takes over the owner seat.
  void register({required String name, required String email}) {
    _meId = _members.first.id;
    _replaceMember(me.copyWith(
      name: name.trim(),
      email: email.trim().toLowerCase(),
    ));
    _signedIn = true;
    notifyListeners();
  }

  void signOut() {
    _signedIn = false;
    notifyListeners();
  }

  void updateProfile({
    required String name,
    required String email,
    required String phone,
  }) {
    _replaceMember(me.copyWith(
      name: name.trim(),
      email: email.trim().toLowerCase(),
      phone: phone.trim(),
    ));
    notifyListeners();
  }

  /// `sara.k@x.dz` -> `Sara K`.
  static String _nameFromEmail(String email) => email
      .split('@')
      .first
      .split(RegExp(r'[._\-+]+'))
      .where((p) => p.isNotEmpty)
      .map((p) => p[0].toUpperCase() + p.substring(1))
      .join(' ');

  void _replaceMember(Member member) {
    final index = _members.indexWhere((m) => m.id == member.id);
    _members[index] = member;
  }

  /// Sorted by due date, earliest first.
  List<HouseholdTask> get tasks => List.unmodifiable(
      List.of(_tasks)..sort((a, b) => a.dueDate.compareTo(b.dueDate)));

  HouseholdTask taskById(String id) => _tasks.firstWhere((t) => t.id == id);

  int get openTaskCount => _tasks.where((t) => !t.isDone).length;

  int get completedThisMonth => _tasks
      .where((t) =>
          t.completedOn != null &&
          t.completedOn!.year == today.year &&
          t.completedOn!.month == today.month)
      .length;

  HouseholdTask? get nextOpenTask {
    for (final task in tasks) {
      if (!task.isDone) return task;
    }
    return null;
  }

  HouseholdTask addTask({
    required String title,
    required DateTime dueDate,
    required String assigneeId,
    String category = 'Task',
    String notes = '',
  }) {
    final task = HouseholdTask(
      id: _newId('task'),
      title: title.trim(),
      dueDate: DateTime(dueDate.year, dueDate.month, dueDate.day),
      assigneeId: assigneeId,
      category: category,
      notes: notes.trim(),
    );
    _tasks.add(task);
    notifyListeners();
    return task;
  }

  void toggleTask(String taskId) {
    final index = _tasks.indexWhere((t) => t.id == taskId);
    _tasks[index] = _tasks[index].toggled(today);
    notifyListeners();
  }

  /// Active members first, then pending invitations.
  List<Member> get members => List.unmodifiable([
        ..._members.where((m) => !m.isPending),
        ..._members.where((m) => m.isPending),
      ]);

  /// Sorted by due date, earliest first.
  List<Bill> get bills =>
      List.unmodifiable(List.of(_bills)..sort((a, b) => a.dueDate.compareTo(b.dueDate)));

  Bill billById(String id) => _bills.firstWhere((b) => b.id == id);

  Member memberById(String id) => _members.firstWhere((m) => m.id == id);

  BillStatus statusOf(Bill bill) {
    final paid = _payments.any(
      (p) => p.billId == bill.id && p.forDueDate == bill.dueDate,
    );
    if (paid) return BillStatus.paid;
    if (bill.dueDate.isBefore(today)) return BillStatus.overdue;
    return BillStatus.upcoming;
  }

  /// Newest first.
  List<Payment> paymentsFor(String billId) => List.unmodifiable(
        _payments.where((p) => p.billId == billId).toList()
          ..sort((a, b) => b.paidOn.compareTo(a.paidOn)),
      );

  /// Earliest unpaid bill due today or later.
  Bill? get nextUpcomingBill {
    for (final bill in bills) {
      if (statusOf(bill) == BillStatus.upcoming) return bill;
    }
    return null;
  }

  int _nextId = 0;

  String _newId(String prefix) {
    String id;
    do {
      id = '$prefix-${++_nextId}';
    } while (_bills.any((b) => b.id == id) ||
        _payments.any((p) => p.id == id) ||
        _tasks.any((t) => t.id == id) ||
        _members.any((m) => m.id == id));
    return id;
  }

  /// Payments made in the given month, earliest first.
  List<Payment> paymentsIn(int year, int month) => List.unmodifiable(
        _payments
            .where((p) => p.paidOn.year == year && p.paidOn.month == month)
            .toList()
          ..sort((a, b) => a.paidOn.compareTo(b.paidOn)),
      );

  /// The first bill with an installment plan (housing), if any.
  Bill? get installmentBill {
    for (final bill in bills) {
      if (bill.totalInstallments != null) return bill;
    }
    return null;
  }

  /// Average of the last (up to) 3 payments made for earlier occurrences of
  /// this bill, or null when there is no history.
  int? recentAverage(String billId) {
    final bill = billById(billId);
    final past = paymentsFor(billId)
        .where((p) => p.forDueDate != bill.dueDate)
        .take(3)
        .toList();
    if (past.isEmpty) return null;
    final total = past.fold<int>(0, (sum, p) => sum + p.amount);
    return (total / past.length).round();
  }

  Payment recordPayment({
    required String billId,
    required int amount,
    required DateTime paidOn,
    required String paidById,
    String note = '',
  }) {
    final bill = billById(billId);
    final payment = Payment(
      id: _newId('payment'),
      billId: billId,
      amount: amount,
      paidOn: DateTime(paidOn.year, paidOn.month, paidOn.day),
      forDueDate: bill.dueDate,
      paidById: paidById,
      note: note.trim(),
    );
    _payments.add(payment);
    if (bill.totalInstallments != null) {
      _replaceBill(bill.copyWith(paidInstallments: bill.paidInstallments + 1));
    }
    notifyListeners();
    return payment;
  }

  void updateBill(Bill bill) {
    _replaceBill(bill);
    notifyListeners();
  }

  void _replaceBill(Bill bill) {
    final index = _bills.indexWhere((b) => b.id == bill.id);
    _bills[index] = bill;
  }

  Bill addBill({
    required DarnaServiceType service,
    required String title,
    required int amount,
    required DateTime dueDate,
    required String responsibleId,
    String provider = '',
    String reference = '',
    String notes = '',
    String recurrence = 'Monthly',
  }) {
    final bill = Bill(
      id: _newId('bill'),
      service: service,
      title: title.trim(),
      amount: amount,
      dueDate: DateTime(dueDate.year, dueDate.month, dueDate.day),
      responsibleId: responsibleId,
      provider: provider.trim(),
      reference: reference.trim(),
      notes: notes.trim(),
      recurrence: recurrence.trim().isEmpty ? 'Monthly' : recurrence.trim(),
    );
    _bills.add(bill);
    notifyListeners();
    return bill;
  }

  MonthSummary get monthSummary {
    var totalDue = 0;
    var totalPaid = 0;
    var paidCount = 0;
    var overdueCount = 0;
    for (final bill in _bills) {
      totalDue += bill.amount;
      switch (statusOf(bill)) {
        case BillStatus.paid:
          totalPaid += bill.amount;
          paidCount++;
        case BillStatus.overdue:
          overdueCount++;
        case BillStatus.upcoming:
          break;
      }
    }
    return MonthSummary(
      totalDue: totalDue,
      totalPaid: totalPaid,
      paidCount: paidCount,
      billCount: _bills.length,
      overdueCount: overdueCount,
    );
  }
}
