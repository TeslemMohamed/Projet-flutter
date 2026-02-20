// models/invoice_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'payement-model.dart';
class InvoiceModel {
  final String id;
  final String studentId;
  final double amount;
  final double paidAmount; // المبلغ المدفوع من هذه الفاتورة
  final bool isFullyPaid;
  final DateTime date;
  final List<PaymentModel> payments; // المدفوعات المرتبطة بهذه الفاتورة

  InvoiceModel({
    required this.id,
    required this.studentId,
    required this.amount,
    required this.paidAmount,
    required this.isFullyPaid,
    required this.date,
    this.payments = const [],
  });

  double get remainingAmount => amount - paidAmount;

  factory InvoiceModel.fromMap(Map<String, dynamic> data, String id) {
    return InvoiceModel(
      id: id,
      studentId: data['studentId'],
      amount: (data['amount'] as num).toDouble(),
      paidAmount: (data['paidAmount'] ?? 0).toDouble(),
      isFullyPaid: data['isFullyPaid'] ?? false,
      date: (data['date'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'amount': amount,
      'paidAmount': paidAmount,
      'isFullyPaid': isFullyPaid,
      'date': Timestamp.fromDate(date),
    };
  }
}