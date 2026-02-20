import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/payement-model.dart';

class PaymentService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// إضافة عملية
  Future<void> addPayment(PaymentModel payment) async {
    await _db.collection('payments').add(payment.toMap());
  }

  /// بث العمليات
  Stream<List<PaymentModel>> streamPaymentsForStudent(String studentId) {
    return _db
        .collection('payments')
        .where('studentId', isEqualTo: studentId)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) =>
                PaymentModel.fromMap(doc.data(), doc.id))
            .toList());
  }

  /// ✅ مجموع المدفوع
  /// ✅ مجموع المدفوع (فقط عمليات الدفع)
Stream<double> streamTotalPaid(String studentId) {
  return streamPaymentsForStudent(studentId).map(
    (payments) => payments
        .where((p) => p.type == "payment")
        .fold(0.0, (sum, p) => sum + p.amount),
  );
}
Stream<double> streamTotalDue(String studentId) {
  return streamPaymentsForStudent(studentId).map(
    (payments) {
      double totalFrais = payments
          .where((p) => p.type == "frais")
          .fold(0.0, (sum, p) => sum + p.amount);

      double totalPayments = payments
          .where((p) => p.type == "payment")
          .fold(0.0, (sum, p) => sum + p.amount);

      return totalFrais - totalPayments;
    },
  );
}
  /// تسديد بمبلغ
  Future<void> payWithAmount(
  String studentId,
  double amountPaid,
  String method,
) async {
  final snapshot = await _db
      .collection('payments')
      .where('studentId', isEqualTo: studentId)
      .where('type', isEqualTo: 'frais')
      .where('isPaid', isEqualTo: false)
      .orderBy('date')
      .get();

  double remaining = amountPaid;

  for (var doc in snapshot.docs) {
    if (remaining <= 0) break;

    final data = doc.data();
    final double amount = (data['amount'] ?? 0).toDouble();

    if (remaining >= amount) {
      // ✅ تسديد كامل
      await doc.reference.update({
        'isPaid': true,
        'paymentMethod': method,
      });

      // تسجيل عملية دفع
      await _db.collection('payments').add({
        'studentId': studentId,
        'amount': amount,
        'type': 'payment',
        'isPaid': true,
        'paymentMethod': method,
        'date': DateTime.now(),
      });

      remaining -= amount;

    } else {
      // ✅ تسديد جزئي

      // تحديث المبلغ المتبقي في الفاتورة
      await doc.reference.update({
        'amount': amount - remaining,
      });

      // تسجيل عملية الدفع الجزئي
      await _db.collection('payments').add({
        'studentId': studentId,
        'amount': remaining,
        'type': 'payment',
        'isPaid': true,
        'paymentMethod': method,
        'date': DateTime.now(),
      });

      remaining = 0;
    }
  }
}
}