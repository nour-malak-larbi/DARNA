import 'package:darna_app/core/constants/service_type.dart';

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
