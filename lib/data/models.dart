import 'package:darna_app/widgets/widgets.dart';

enum MemberRole { owner, admin, member }

class Member {
  const Member({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.avatarAsset,
    this.phone = '',
    this.isPending = false,
    this.inviteCode,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final MemberRole role;
  final String avatarAsset;
  final bool isPending;
  final String? inviteCode;

  Member copyWith({String? name, String? email, String? phone}) => Member(
        id: id,
        name: name ?? this.name,
        email: email ?? this.email,
        phone: phone ?? this.phone,
        role: role,
        avatarAsset: avatarAsset,
        isPending: isPending,
        inviteCode: inviteCode,
      );

  String get firstName => name.trim().split(RegExp(r'\s+')).first;

  String get roleLabel => switch (role) {
        MemberRole.owner => 'Household owner',
        MemberRole.admin => 'Admin',
        MemberRole.member => 'Member',
      };
}

enum BillStatus { upcoming, paid, overdue }

class Bill {
  const Bill({
    required this.id,
    required this.service,
    required this.title,
    required this.amount,
    required this.dueDate,
    required this.responsibleId,
    this.provider = '',
    this.reference = '',
    this.notes = '',
    this.recurrence = 'Monthly',
    this.totalInstallments,
    this.paidInstallments = 0,
  });

  final String id;
  final DarnaServiceType service;
  final String title;
  final String provider;

  /// Account number or provider reference.
  final String reference;
  final String notes;
  final String recurrence;

  /// Whole Algerian dinars.
  final int amount;
  final DateTime dueDate;
  final String responsibleId;
  final int? totalInstallments;
  final int paidInstallments;

  Bill copyWith({
    DarnaServiceType? service,
    String? title,
    String? provider,
    String? reference,
    String? notes,
    String? recurrence,
    int? amount,
    DateTime? dueDate,
    String? responsibleId,
    int? totalInstallments,
    int? paidInstallments,
  }) {
    return Bill(
      id: id,
      service: service ?? this.service,
      title: title ?? this.title,
      provider: provider ?? this.provider,
      reference: reference ?? this.reference,
      notes: notes ?? this.notes,
      recurrence: recurrence ?? this.recurrence,
      amount: amount ?? this.amount,
      dueDate: dueDate ?? this.dueDate,
      responsibleId: responsibleId ?? this.responsibleId,
      totalInstallments: totalInstallments ?? this.totalInstallments,
      paidInstallments: paidInstallments ?? this.paidInstallments,
    );
  }
}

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
  /// its current [Bill.dueDate] equals this value.
  final DateTime forDueDate;
  final String paidById;
  final String note;
}

/// Task types offered when creating or assigning a task.
const taskCategories = ['Task', 'Event', 'Purchase', 'Bill'];

class HouseholdTask {
  const HouseholdTask({
    required this.id,
    required this.title,
    required this.dueDate,
    required this.assigneeId,
    this.category = 'Task',
    this.notes = '',
    this.isDone = false,
    this.completedOn,
  });

  final String id;
  final String title;
  final DateTime dueDate;
  final String assigneeId;
  final String category;
  final String notes;
  final bool isDone;
  final DateTime? completedOn;

  HouseholdTask toggled(DateTime today) => HouseholdTask(
        id: id,
        title: title,
        dueDate: dueDate,
        assigneeId: assigneeId,
        category: category,
        notes: notes,
        isDone: !isDone,
        completedOn: isDone ? null : today,
      );
}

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
