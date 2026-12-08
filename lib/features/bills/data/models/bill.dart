import 'package:darna_app/core/constants/service_type.dart';
import 'package:darna_app/core/database/db_codec.dart';
import 'package:equatable/equatable.dart';

enum BillStatus { upcoming, paid, overdue }

class Bill extends Equatable {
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
    String? id,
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
      id: id ?? this.id,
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

  /// A row of the `bills` table.
  Map<String, Object?> toMap({required String householdId}) => {
        'id': id,
        'household_id': householdId,
        'service': service.name,
        'title': title,
        'provider': provider,
        'reference': reference,
        'notes': notes,
        'recurrence': recurrence,
        'amount': amount,
        'due_date': dbDate(dueDate),
        'responsible_id': responsibleId,
        'total_installments': totalInstallments,
        'paid_installments': paidInstallments,
      };

  factory Bill.fromMap(Map<String, Object?> row) => Bill(
        id: row['id'] as String,
        service: DarnaServiceType.values.byName(row['service'] as String),
        title: row['title'] as String,
        provider: row['provider'] as String? ?? '',
        reference: row['reference'] as String? ?? '',
        notes: row['notes'] as String? ?? '',
        recurrence: row['recurrence'] as String? ?? 'Monthly',
        amount: row['amount'] as int,
        dueDate: parseDbDate(row['due_date']),
        responsibleId: row['responsible_id'] as String,
        totalInstallments: row['total_installments'] as int?,
        paidInstallments: row['paid_installments'] as int? ?? 0,
      );

  @override
  List<Object?> get props => [
        id,
        service,
        title,
        provider,
        reference,
        notes,
        recurrence,
        amount,
        dueDate,
        responsibleId,
        totalInstallments,
        paidInstallments,
      ];
}
