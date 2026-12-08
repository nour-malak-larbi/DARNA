import 'dart:math';

import 'package:darna_app/core/database/seed_data.dart';
import 'package:darna_app/core/user/darna_user.dart';
import 'package:darna_app/features/family/data/models/member.dart';
import 'package:darna_app/features/bills/data/models/bill.dart';
import 'package:darna_app/features/bills/data/models/payment.dart';
import 'package:darna_app/features/bills/data/models/month_summary.dart';
import 'package:darna_app/features/planner/data/models/household_task.dart';
import 'package:darna_app/core/constants/service_type.dart';
import 'package:darna_app/features/bills/logic/bill_rules.dart' as bill_rules;
import 'package:darna_app/features/planner/logic/task_rules.dart'
    as task_rules;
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
      today: SeedData.today,
      householdName: SeedData.householdName,
      members: SeedData.members(),
      bills: SeedData.bills(),
      payments: SeedData.payments(),
      tasks: SeedData.tasks(),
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
  List<HouseholdTask> get tasks =>
      List.unmodifiable(task_rules.sortTasksByDueDate(_tasks));

  HouseholdTask taskById(String id) => _tasks.firstWhere((t) => t.id == id);

  int get openTaskCount => task_rules.openTaskCount(_tasks);

  int get completedThisMonth => task_rules.completedInMonth(_tasks, today);

  HouseholdTask? get nextOpenTask => task_rules.nextOpenTask(_tasks);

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
      List.unmodifiable(bill_rules.sortBillsByDueDate(_bills));

  Bill billById(String id) => _bills.firstWhere((b) => b.id == id);

  Member memberById(String id) => _members.firstWhere((m) => m.id == id);

  BillStatus statusOf(Bill bill) =>
      bill_rules.billStatus(bill, _payments, today);

  /// Newest first.
  List<Payment> paymentsFor(String billId) =>
      List.unmodifiable(bill_rules.paymentsForBill(_payments, billId));

  /// Earliest unpaid bill due today or later.
  Bill? get nextUpcomingBill =>
      bill_rules.nextUpcomingBill(_bills, _payments, today);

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
  List<Payment> paymentsIn(int year, int month) =>
      List.unmodifiable(bill_rules.paymentsInMonth(_payments, year, month));

  /// The first bill with an installment plan (housing), if any.
  Bill? get installmentBill => bill_rules.installmentBill(_bills);

  /// Average of the last (up to) 3 payments made for earlier occurrences of
  /// this bill, or null when there is no history.
  int? recentAverage(String billId) =>
      bill_rules.recentAverage(billById(billId), _payments);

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

  MonthSummary get monthSummary =>
      bill_rules.monthSummary(_bills, _payments, today);
}
