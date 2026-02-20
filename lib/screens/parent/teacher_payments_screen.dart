import 'package:flutter/material.dart';
import 'package:projet_flutter/services/payement_service.dart';
import '../../model/payement-model.dart';

class TeacherPaymentsScreen extends StatefulWidget {
  final String studentId;

  const TeacherPaymentsScreen({
    super.key,
    required this.studentId,
  });

  @override
  State<TeacherPaymentsScreen> createState() =>
      _TeacherPaymentsScreenState();
}

class _TeacherPaymentsScreenState extends State<TeacherPaymentsScreen> {
  final PaymentService _service = PaymentService();

  static const Color primaryBlue = Color(0xFF1565C0);
  static const Color accentBlue = Color(0xFF42A5F5);
  static const Color backgroundColor = Color(0xFFF4F6F9);

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: backgroundColor,
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          centerTitle: true,
          title: const Text(
            "إدارة المدفوعات",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: Colors.black87,
            ),
          ),
        ),
        body: Column(
          children: [
            const SizedBox(height: 16),

            /// 🔹 Cartes statistiques
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: StreamBuilder<double>(
                      stream: _service.streamTotalDue(widget.studentId),
                      builder: (_, snapshot) {
                        final total = snapshot.data ?? 0;
                        return _statCard(
                          title: "إجمالي المستحق",
                          amount: total,
                          color: Colors.red,
                          icon: Icons.trending_up,
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StreamBuilder<double>(
                      stream: _service.streamTotalPaid(widget.studentId),
                      builder: (_, snapshot) {
                        final total = snapshot.data ?? 0;
                        return _statCard(
                          title: "إجمالي المدفوع",
                          amount: total,
                          color: Colors.green,
                          icon: Icons.check_circle,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// 🔹 Titre section
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Align(
                alignment: Alignment.centerRight,
                child: Text(
                  "سجل المدفوعات",
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 10),

            /// 🔹 Liste
            Expanded(
              child: StreamBuilder<List<PaymentModel>>(
                stream: _service.streamPaymentsForStudent(widget.studentId),
                builder: (_, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final payments = snapshot.data!;

                  if (payments.isEmpty) {
                    return const Center(
                      child: Text(
                        "لا توجد مدفوعات حالياً",
                        style: TextStyle(fontSize: 16),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: payments.length,
                    itemBuilder: (_, i) =>
                        _paymentCard(payments[i]),
                  );
                },
              ),
            ),
          ],
        ),

        floatingActionButton: FloatingActionButton.extended(
          backgroundColor: primaryBlue,
          onPressed: () => _showAddDialog(context),
          icon: const Icon(Icons.add),
          label: const Text("إضافة دفعة"),
        ),
      ),
    );
  }

  /// 🔹 Carte statistique moderne
  Widget _statCard({
    required String title,
    required double amount,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color, color.withOpacity(0.8)],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white),
          const SizedBox(height: 12),
          Text(
            "${amount.toStringAsFixed(0)} MRU",
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  /// 🔹 Carte paiement améliorée
  Widget _paymentCard(PaymentModel payment) {
    final isPaid = payment.isPaid;
    final statusColor = isPaid ? Colors.green : Colors.orange;
    final statusText = isPaid ? "مدفوع" : "غير مدفوع";

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade200,
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        children: [
          Icon(Icons.payments, color: primaryBlue, size: 30),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${payment.amount.toStringAsFixed(0)} MRU",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  payment.type,
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              ],
            ),
          ),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              statusText,
              style: TextStyle(
                color: statusColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          )
        ],
      ),
    );
  }

  /// 🔹 Dialogue moderne
  void _showAddDialog(BuildContext context) {
    final controller = TextEditingController();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (_) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "إضافة دفعة جديدة",
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: "المبلغ",
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  if (controller.text.isEmpty) return;

                  final payment = PaymentModel(
                    id: '',
                    studentId: widget.studentId,
                    amount: double.parse(controller.text),
                    type: "frais",
                    isPaid: false,
                    paymentMethod: null,
                    date: DateTime.now(),
                  );

                  await _service.addPayment(payment);
                  if (context.mounted) Navigator.pop(context);
                },
                child: const Text("حفظ"),
              )
            ],
          ),
        );
      },
    );
  }
}