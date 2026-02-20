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
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.payment, color: Colors.blue.shade700, size: 24),
            const SizedBox(width: 8),
            const Text(
              "مدفوعات ابني",
              style: TextStyle(
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
      body: StreamBuilder<List<PaymentModel>>(
        stream: service.streamPaymentsForStudent(studentId),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
              ),
            );
          }

          final payments = snapshot.data!;

          /// ✅ مجموع الفواتير
          final double totalFrais = payments
              .where((p) => p.type == "frais")
              .fold<double>(0.0, (sum, p) => sum + p.amount);

          /// ✅ مجموع المدفوعات
          final double totalPayments = payments
              .where((p) => p.type == "payment")
              .fold<double>(0.0, (sum, p) => sum + p.amount);

          /// ✅ المستحق الحقيقي (بدون سالب)
          final double unpaidTotal =
              (totalFrais - totalPayments)
                  .clamp(0.0, double.infinity)
                  .toDouble();

          return Column(
            children: [

              /// عرض المستحق أعلى الصفحة
              Container(
                width: double.infinity,
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: unpaidTotal > 0 
                        ? [Colors.orange.shade700, Colors.orange.shade500]
                        : [Colors.green.shade700, Colors.green.shade500],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: unpaidTotal > 0 
                          ? Colors.orange.shade200.withOpacity(0.5)
                          : Colors.green.shade200.withOpacity(0.5),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          unpaidTotal > 0 ? Icons.warning_amber : Icons.check_circle,
                          color: Colors.white,
                          size: 28,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          unpaidTotal > 0 ? "المستحق الحالي" : "تم التسديد كاملاً",
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white70,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "${unpaidTotal.toStringAsFixed(0)} MRU",
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
              ),

              /// Section titre de la liste
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    Icon(Icons.history, size: 20, color: Colors.grey.shade600),
                    const SizedBox(width: 8),
                    Text(
                      "سجل المعاملات",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey.shade800,
                      ),
                    ),
                  ],
                ),
              ),

              /// القائمة
              Expanded(
                child: payments.isEmpty 
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: payments.length,
                        itemBuilder: (context, index) {
                          final payment = payments[index];
                          final isPayment = payment.type == "payment";

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.shade200,
                                  blurRadius: 8,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              leading: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: isPayment 
                                      ? Colors.green.shade50 
                                      : Colors.orange.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(
                                  isPayment ? Icons.check_circle : Icons.receipt_long,
                                  color: isPayment 
                                      ? Colors.green.shade700 
                                      : Colors.orange.shade700,
                                  size: 24,
                                ),
                              ),
                              title: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      "${payment.amount.toStringAsFixed(0)} MRU",
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isPayment 
                                          ? Colors.green.shade100 
                                          : Colors.orange.shade100,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      isPayment ? "دفع" : "فاتورة",
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: isPayment 
                                            ? Colors.green.shade800 
                                            : Colors.orange.shade800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  isPayment
                                      ? "طريقة الدفع: ${payment.paymentMethod ?? 'غير محدد'}"
                                      : "فاتورة مستحقة",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),

              /// زر الدفع - يظهر فقط إذا كان هناك مبلغ مستحق
              if (unpaidTotal > 0)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade600,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 56),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 4,
                    ),
                    onPressed: () {
                      _showPaymentDialog(
                        context,
                        service,
                        unpaidTotal,
                      );
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.payment, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          "تسديد ${unpaidTotal.toStringAsFixed(0)} MRU",
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  /// Widget pour l'état vide
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: Colors.blue.shade200,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            "لا توجد معاملات",
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "سيتم عرض الفواتير والمدفوعات هنا",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade500,
            ),
          ),
        ],
      ),
    );
  }

  /// نافذة الدفع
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
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [

                /// En-tête du dialogue
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.payment,
                        color: Colors.green.shade700,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      "تسديد المستحقات",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                /// Montant dû
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      const Text(
                        "المبلغ المستحق",
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${totalDue.toStringAsFixed(0)} MRU",
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                /// Champ de montant
                TextField(
                  controller: amountController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "أدخل المبلغ",
                    prefixText: "MRU ",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Colors.green.shade600,
                        width: 2,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                /// Dropdown pour méthode de paiement
                DropdownButtonFormField<String>(
                  value: selectedMethod,
                  decoration: InputDecoration(
                    labelText: "طريقة الدفع",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: Colors.green.shade600,
                        width: 2,
                      ),
                    ),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: "cash",
                      child: Row(
                        children: [
                          Icon(Icons.money, size: 18, color: Colors.green),
                          SizedBox(width: 8),
                          Text("نقداً"),
                        ],
                      ),
                    ),
                    DropdownMenuItem(
                      value: "bank",
                      child: Row(
                        children: [
                          Icon(Icons.account_balance, size: 18, color: Colors.blue),
                          SizedBox(width: 8),
                          Text("تحويل بنكي"),
                        ],
                      ),
                    ),
                    DropdownMenuItem(
                      value: "online",
                      child: Row(
                        children: [
                          Icon(Icons.payment, size: 18, color: Colors.purple),
                          SizedBox(width: 8),
                          Text("دفع إلكتروني"),
                        ],
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    selectedMethod = value!;
                  },
                ),

                const SizedBox(height: 24),

                /// Boutons d'action
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          "إلغاء",
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          if (amountController.text.isEmpty) return;

                          final double enteredAmount =
                              double.parse(amountController.text);

                          if (enteredAmount <= 0) return;

                          if (enteredAmount > totalDue) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text("المبلغ أكبر من المستحق"),
                                backgroundColor: Colors.red,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            );
                            return;
                          }

                          // ✅ Ajouter le paiement
                          await service.payWithAmount(
                            studentId,
                            enteredAmount,
                            selectedMethod,
                          );

                          if (context.mounted) {
                            Navigator.pop(context);
                            
                            // ✅ Message de confirmation
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("✅ تم تسديد $enteredAmount MRU بنجاح"),
                                backgroundColor: Colors.green,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade600,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          "تأكيد الدفع",
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}