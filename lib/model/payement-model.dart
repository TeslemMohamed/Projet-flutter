import 'package:cloud_firestore/cloud_firestore.dart';

class PaymentModel {
  final String id;
  final String studentId;
  final double amount;
  final String type;
  final bool isPaid;
  final String? paymentMethod;
  final DateTime date;

  PaymentModel({
    required this.id,
    required this.studentId,
    required this.amount,
    required this.type,
    required this.isPaid,
    required this.paymentMethod,
    required this.date,
  });

  factory PaymentModel.fromMap(
      Map<String, dynamic> data, String id) {
    return PaymentModel(
      id: id,
      studentId: data['studentId'],
      amount: (data['amount'] as num).toDouble(),
      type: data['type'],
      isPaid: data['isPaid'] ?? false,
      paymentMethod: data['paymentMethod'],
      date: (data['date'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'studentId': studentId,
      'amount': amount,
      'type': type,
      'isPaid': isPaid,
      'paymentMethod': paymentMethod,
      'date': Timestamp.fromDate(date),
    };
  }
}