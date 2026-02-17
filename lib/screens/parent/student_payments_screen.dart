import 'package:flutter/material.dart';
import '../../services/payement_service.dart';
import '../../model/payement-model.dart';

class StudentPaymentsScreen extends StatelessWidget {
  final String studentId;

  const StudentPaymentsScreen({
    super.key,
    required this.studentId,
  });

  @override
  Widget build(BuildContext context) {
    final service = PaymentService();

    return Scaffold(
      appBar: AppBar(
        title: const Text("مدفوعات ابني"),
      ),
      body: StreamBuilder<List<PaymentModel>>(
        stream: service.streamPaymentsForStudent(studentId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final payments = snapshot.data!;

          final unpaidTotal = payments
              .where((p) => p.type == "frais" && !p.isPaid)
              .fold<double>(0, (sum, p) => sum + p.amount);

          return Column(
            children: [

              /// القائمة
              Expanded(
                child: ListView.builder(
                  itemCount: payments.length,
                  itemBuilder: (context, index) {
                    final payment = payments[index];

                    return ListTile(
                      leading: Icon(
                        payment.isPaid
                            ? Icons.check_circle
                            : Icons.warning,
                        color: payment.isPaid
                            ? Colors.green
                            : Colors.red,
                      ),
                      title: Text(
                        "${payment.amount.toStringAsFixed(0)} MRU",
                      ),
                      subtitle: Text(
                        payment.isPaid
                            ? "تم الدفع (${payment.paymentMethod ?? ''})"
                            : "غير مدفوع",
                      ),
                    );
                  },
                ),
              ),

              /// زر الدفع
              if (unpaidTotal > 0)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      minimumSize:
                          const Size(double.infinity, 50),
                    ),
                    onPressed: () {
                      _showPaymentDialog(
                        context,
                        service,
                        unpaidTotal,
                      );
                    },
                    child: Text(
                      "تسديد ${unpaidTotal.toStringAsFixed(0)} MRU",
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  /// نافذة الدفع مع إدخال مبلغ
  void _showPaymentDialog(
    BuildContext context,
    PaymentService service,
    double totalDue,
  ) {
    String selectedMethod = "cash";
    final amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("تسديد المستحقات"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                Text(
                  "المستحق: ${totalDue.toStringAsFixed(0)} MRU",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 15),

                /// إدخال المبلغ
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: "أدخل المبلغ",
                    prefixText: "MRU ",
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 20),

                /// اختيار طريقة الدفع
                DropdownButtonFormField<String>(
                  value: selectedMethod,
                  decoration: const InputDecoration(
                    labelText: "طريقة الدفع",
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                        value: "cash",
                        child: Text("Cash")),
                    DropdownMenuItem(
                        value: "bank",
                        child: Text("Bank")),
                    DropdownMenuItem(
                        value: "online",
                        child: Text("Online")),
                  ],
                  onChanged: (value) {
                    selectedMethod = value!;
                  },
                ),
              ],
            ),
          ),
          actions: [

            TextButton(
              onPressed: () =>
                  Navigator.pop(context),
              child: const Text("إلغاء"),
            ),

            ElevatedButton(
              onPressed: () async {
                if (amountController.text.isEmpty) return;

                final enteredAmount =
                    double.parse(amountController.text);

                if (enteredAmount <= 0) return;

                if (enteredAmount > totalDue) {
                  ScaffoldMessenger.of(context)
                      .showSnackBar(
                    const SnackBar(
                      content: Text(
                          "المبلغ أكبر من المستحق"),
                    ),
                  );
                  return;
                }

                await service.payWithAmount(
                  studentId,
                  enteredAmount,
                  selectedMethod,
                );

                Navigator.pop(context);

                ScaffoldMessenger.of(context)
                    .showSnackBar(
                  const SnackBar(
                    content:
                        Text("تم تسديد المبلغ بنجاح"),
                  ),
                );
              },
              child: const Text("تأكيد الدفع"),
            ),
          ],
        );
      },
    );
  }
}