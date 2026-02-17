import 'package:flutter/material.dart';
import 'package:projet_flutter/screens/parent/student_payments_screen.dart';
import 'package:provider/provider.dart';
import '../../provider/auth_provider.dart';
import '../../services/student_service.dart';
import '../../model/student_model.dart';
import '../../services/mahdara_service.dart';
import'language_screen.dart';
import '../../services/localization_service.dart'; 
import 'language_screen.dart';
class ParentChildrenScreen extends StatefulWidget {
  const ParentChildrenScreen({super.key});

  @override
  State<ParentChildrenScreen> createState() => _ParentChildrenScreenState();
}

class _ParentChildrenScreenState extends State<ParentChildrenScreen> {
  // Pour rafraîchir les données
  Future<void> _refreshData() async {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final parentId = context.read<AuthProvider>().user!.uid;

    return Scaffold(
      appBar: AppBar(
        
        title: const Text(
          
          "أبنائي",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
       actions: [
  // Bouton de rafraîchissement
  IconButton(
    icon: const Icon(Icons.refresh, color: Colors.blue),
    onPressed: _refreshData,
    tooltip: "تحديث",
  ),
  
  // Bouton de langue
  IconButton(
    icon: const Icon(Icons.language, color: Colors.blue),
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const LanguageScreen(),
        ),
      );
    },
    tooltip: "تغيير اللغة",
  ),
],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.blue.shade50,
              Colors.white,
            ],
          ),
        ),
        child: RefreshIndicator(
          color: Colors.blue,
          onRefresh: _refreshData,
          child: FutureBuilder<List<StudentModel>>(
            future: StudentService().getChildren(parentId),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        color: Colors.blue,
                        strokeWidth: 3,
                      ),
                      SizedBox(height: 20),
                      Text(
                        "جاري تحميل بيانات الأبناء...",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(25),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.blue.withOpacity(0.1),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.child_care_rounded,
                          size: 60,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        "لا يوجد أبناء مسجلون",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        "قم بتسجيل طفلك في المحضرة لمتابعة تقدمه",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }

              final children = snapshot.data!;

              // حساب الإحصائيات
              final totalChildren = children.length;
              final averageProgress = children.isNotEmpty
                  ? (children.map((c) => c.progress).reduce((a, b) => a + b) ~/
                      children.length)
                  : 0;
              
              // إجمالي السور المحفوظة
              final totalMemorizedSurahs = children.fold<int>(
                0, (sum, child) => sum + child.memorizedSurahs
              );

              return Column(
                children: [
                  // إحصائيات
                  Container(
                    margin: const EdgeInsets.all(16),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.1),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatItem(
                          Icons.people_rounded,
                          "عدد الأبناء",
                          totalChildren.toString(),
                          Colors.blue,
                        ),
                        _buildStatItem(
                          Icons.trending_up_rounded,
                          "متوسط التقدم",
                          "$averageProgress%",
                          Colors.green,
                        ),
                        _buildStatItem(
                          Icons.menu_book_rounded,
                          "السور المحفوظة",
                          "$totalMemorizedSurahs",
                          Colors.orange,
                        ),
                      ],
                    ),
                  ),

                  // قائمة الأبناء
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      itemCount: children.length,
                      itemBuilder: (context, index) {
                        final child = children[index];
                        return _buildChildCard(context, child, index + 1);
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(IconData icon, String title, String value, Color color) {
    return Column(
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          title,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

  Widget _buildChildCard(BuildContext context, StudentModel child, int index) {
    return FutureBuilder<String>(
      future: MahdaraService().getMahdaraName(child.mahdaraId),
      builder: (context, snapshot) {
        final mahdaraName = snapshot.data ?? "محضرة غير معروفة";

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 8,
                spreadRadius: 1,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                _showChildDetails(context, child, mahdaraName);
              },
              borderRadius: BorderRadius.circular(15),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        // رقم الترتيب
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: _getProgressColor(child.progress)
                                .withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              index.toString(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: _getProgressColor(child.progress),
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),

                        // معلومات الطفل
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                child.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blueGrey,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(
                                    Icons.school_rounded,
                                    size: 16,
                                    color: Colors.grey.shade600,
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      mahdaraName,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: Colors.grey.shade600,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        // Container pour le pourcentage et les sourates
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            // Pourcentage de progression
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: _getProgressColor(child.progress)
                                    .withOpacity(0.1),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _getProgressIcon(child.progress),
                                    size: 16,
                                    color: _getProgressColor(child.progress),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    "${child.progress}%",
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: _getProgressColor(child.progress),
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 8),
                            // Nombre de sourates
                            if (child.totalSurahs > 0)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.orange.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.menu_book,
                                      size: 14,
                                      color: Colors.orange,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      "${child.memorizedSurahs}/${child.totalSurahs}",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.orange[700],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // شريط التقدم
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "التقدم الدراسي",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade700,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              _getProgressStatus(child.progress),
                              style: TextStyle(
                                fontSize: 12,
                                color: _getProgressColor(child.progress),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),

ElevatedButton.icon(
  style: ElevatedButton.styleFrom(
    backgroundColor: Colors.blue,
    minimumSize: const Size(double.infinity, 50),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),
  icon: const Icon(Icons.payments),
  label: const Text(
    "المدفوعات",
    style: TextStyle(fontSize: 16),
  ),
  onPressed: () {
    Navigator.pop(context); // غلق الـ BottomSheet
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StudentPaymentsScreen(
          studentId: child.id,
        ),
      ),
    );
  },
),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: child.progress / 100,
                          minHeight: 10,
                          borderRadius: BorderRadius.circular(5),
                          backgroundColor: Colors.grey.shade200,
                          color: _getProgressColor(child.progress),
                        ),
                        
                        // Barre de progression des sourates (si disponible)
                        if (child.totalSurahs > 0) ...[
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "السور المحفوظة",
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade700,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Text(
                                "${(child.surahProgressPercentage).round()}%",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.orange,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          LinearProgressIndicator(
                            value: child.surahProgressPercentage / 100,
                            minHeight: 6,
                            borderRadius: BorderRadius.circular(3),
                            backgroundColor: Colors.grey.shade200,
                            color: Colors.orange,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // دالة للحصول على اللون حسب النسبة
  Color _getProgressColor(int progress) {
    if (progress >= 80) return Colors.green;
    if (progress >= 50) return Colors.orange;
    if (progress >= 20) return Colors.blue;
    return Colors.red;
  }

  // دالة للحصول على الأيقونة حسب النسبة
  IconData _getProgressIcon(int progress) {
    if (progress >= 80) return Icons.emoji_events_rounded;
    if (progress >= 50) return Icons.trending_up_rounded;
    if (progress >= 20) return Icons.school_rounded;
    return Icons.warning_rounded;
  }

  // دالة للحصول على الحالة حسب النسبة
  String _getProgressStatus(int progress) {
    if (progress >= 90) return "ممتاز";
    if (progress >= 80) return "جيد جداً";
    if (progress >= 60) return "جيد";
    if (progress >= 40) return "متوسط";
    if (progress >= 20) return "ضعيف";
    return "متدني";
  }

  // دالة لعرض تفاصيل الطفل
  void _showChildDetails(
      BuildContext context, StudentModel child, String mahdaraName) {
    
    // Obtenir les sourates récemment révisées
    final recentReviews = child.getRecentlyReviewedSurahs(limit: 3);
    
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      isScrollControlled: true,
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.7,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 60,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Center(
                    child: Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: _getProgressColor(child.progress).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.person_rounded,
                        size: 40,
                        color: _getProgressColor(child.progress),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      child.name,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueGrey,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: child.levelColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        child.calculatedLevel,
                        style: TextStyle(
                          color: child.levelColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  Expanded(
                    child: ListView(
                      controller: scrollController,
                      children: [
                        _buildDetailItem(
                          Icons.school_rounded, 
                          "المحضرة", 
                          mahdaraName,
                        ),
                        _buildDetailItem(
                          Icons.calendar_today_rounded, 
                          "تاريخ التسجيل",
                          "${child.createdAt.day}/${child.createdAt.month}/${child.createdAt.year}",
                        ),
                        _buildDetailItem(
                          Icons.timeline_rounded, 
                          "التقدم الحالي",
                          "${child.progress}% - ${_getProgressStatus(child.progress)}",
                          color: _getProgressColor(child.progress),
                        ),
                        
                        const Divider(height: 24),
                        
                        // Section des sourates
                        const Text(
                          "تقدم السور",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _buildSurahStat(
                                    Icons.menu_book,
                                    "المجموع",
                                    "${child.totalSurahs}",
                                  ),
                                  _buildSurahStat(
                                    Icons.check_circle,
                                    "محفوظة",
                                    "${child.memorizedSurahs}",
                                    Colors.green,
                                  ),
                                  _buildSurahStat(
                                    Icons.pending,
                                    "متبقية",
                                    "${child.remainingSurahs}",
                                    Colors.orange,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              LinearProgressIndicator(
                                value: child.surahProgressPercentage / 100,
                                backgroundColor: Colors.grey.shade300,
                                color: Colors.orange,
                                minHeight: 8,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "${child.surahProgressPercentage.toStringAsFixed(1)}%",
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Dernières révisions
                        if (recentReviews.isNotEmpty) ...[
                          const Text(
                            "آخر المراجعات",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...recentReviews.map((surah) => Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.blue.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.menu_book,
                                    size: 16,
                                    color: Colors.blue,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        surah.name,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        "آخر مراجعة: ${surah.lastReviewed!.day}/${surah.lastReviewed!.month}/${surah.lastReviewed!.year}",
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: surah.isMemorized
                                        ? Colors.green.withOpacity(0.1)
                                        : Colors.grey.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    surah.isMemorized ? "محفوظة" : "جاري",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: surah.isMemorized
                                          ? Colors.green
                                          : Colors.grey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )),
                        ],

                      ],
                      
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildDetailItem(IconData icon, String title, String value, {Color? color}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: (color ?? Colors.blue).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color ?? Colors.blue, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSurahStat(IconData icon, String label, String value, [Color? color]) {
    return Column(
      children: [
        Icon(icon, size: 20, color: color ?? Colors.blue),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color ?? Colors.black87,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.grey),
        ),
      ],
    );
  }
}