import 'package:flutter/material.dart';
import 'package:projet_flutter/screens/parent/teacher_payments_screen.dart';
import 'package:provider/provider.dart';
import '../../model/student_model.dart';
import '../../provider/auth_provider.dart';
import '../../services/mahdara_service.dart';
import '../../services/student_service.dart';

class TeacherStudentsScreen extends StatefulWidget {
  final String mahdaraId;
  const TeacherStudentsScreen({super.key, required this.mahdaraId});

  @override
  State<TeacherStudentsScreen> createState() => _TeacherStudentsScreenState();
}

class _TeacherStudentsScreenState extends State<TeacherStudentsScreen> {
  // Constantes
  static const Color primaryColor = Color(0xFF4F46E5);
  static const Color accentColor = Color(0xFF818CF8);
  static const Color backgroundColor = Color(0xFFF5F7FA);
  
  // Variables d'état
  bool _showSurahDetails = false;

  // Services
  final StudentService _studentService = StudentService();
  final MahdaraService _mahdaraService = MahdaraService();

  // Méthodes utilitaires
  String _getTodayDate() {
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  String _formatDateFr(DateTime date) {
    const months = [
      'جانفي', 'فيفري', 'مارس', 'أفريل', 'ماي', 'جوان',
      'جويلية', 'أوت', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'
    ];
    return "${date.day} ${months[date.month - 1]} ${date.year}";
  }

  Color _getProgressColor(int progress) {
    if (progress >= 90) return const Color(0xFF10B981);
    if (progress >= 75) return const Color(0xFF3B82F6);
    if (progress >= 50) return const Color(0xFFF59E0B);
    return const Color(0xFFEF4444);
  }

  String _getAutoMentionText(int progress) {
    if (progress >= 90) return "ممتاز";
    if (progress >= 80) return "جيد جداً";
    if (progress >= 65) return "جيد";
    if (progress >= 50) return "مقبول";
    return "ضعيف";
  }

  Future<void> _refreshList() async {
    setState(() {});
  }

  // ==================== DIALOGUES ====================
  void _showConfirmationDialog({
    required String title,
    required IconData icon,
    required Color iconColor,
    required Widget content,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: iconColor, size: 32),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
        content: content,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            style: TextButton.styleFrom(foregroundColor: Colors.grey),
            child: const Text("إلغاء"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: iconColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: onConfirm,
            child: const Text("تأكيد"),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ==================== GESTION DES ÉTUDIANTS ====================
  Future<void> _initializeAllStudents(String mahdaraId) async {
    final students = await _studentService.getStudentsByMahdara(mahdaraId);
    final totalSurahs = 10;

    _showConfirmationDialog(
      title: "تهيئة جميع الطلاب",
      icon: Icons.batch_prediction,
      iconColor: Colors.orange,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text("عدد الطلاب: ${students.length}"),
          const SizedBox(height: 8),
          const Text("سيتم تهيئة 10 سور لكل طالب", style: TextStyle(color: Colors.grey)),
        ],
      ),
      onConfirm: () async {
        Navigator.pop(context);
        
        int initializedCount = 0;
        for (var student in students) {
          if (student.totalSurahs == 0) {
            await _studentService.initializeSurahs(student.id, totalSurahs);
            initializedCount++;
          }
        }
        
        _refreshList();
        _showSnackBar('✅ تم تهيئة $initializedCount طالب', Colors.green);
      },
    );
  }

  Future<void> _initializeSingleStudent(StudentModel student) async {
    final totalSurahs = 10;

    _showConfirmationDialog(
      title: "تهيئة ${student.name}",
      icon: Icons.playlist_add,
      iconColor: Colors.orange,
      content: const Text(
        "سيتم تهيئة 10 سور لهذا الطالب",
        style: TextStyle(color: Colors.grey),
      ),
      onConfirm: () async {
        await _studentService.initializeSurahs(student.id, totalSurahs);
        if (context.mounted) {
          Navigator.pop(context);
          _refreshList();
          _showSnackBar('✅ تم تهيئة ${student.name}', Colors.green);
        }
      },
    );
  }

  void _showBulkAttendanceDialog(String mahdaraId) async {
    final students = await _studentService.getStudentsByMahdara(mahdaraId);
    final today = _getTodayDate();
    final todayFormatted = _formatDateFr(DateTime.now());

    _showConfirmationDialog(
      title: "تسجيل حضور جماعي",
      icon: Icons.check_circle,
      iconColor: Colors.green,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(todayFormatted, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people, color: primaryColor),
                const SizedBox(width: 8),
                Text("${students.length} طالب", style: const TextStyle(fontSize: 16)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            "سيتم تسجيل حضور جميع الطلاب وتحديث نسبة التقدم (+2% لكل طالب)",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
      onConfirm: () async {
        final studentIds = students.map((s) => s.id).toList();
        await _studentService.markBulkAttendance(studentIds, today, true);
        if (context.mounted) {
          Navigator.pop(context);
          _refreshList();
        }
      },
    );
  }

  // ==================== GESTION DES SOURATES ====================
  void _showSurahDetailsDialog(BuildContext context, StudentModel student) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: student.levelColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.menu_book, color: student.levelColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "تقدم الطالب في السور",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        Icon(Icons.menu_book, size: 20, color: primaryColor),
                        const SizedBox(height: 4),
                        Text("${student.totalSurahs}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const Text("المجموع", style: TextStyle(fontSize: 10, color: Colors.grey)),
                      ],
                    ),
                    Column(
                      children: [
                        Icon(Icons.check_circle, size: 20, color: Colors.green),
                        const SizedBox(height: 4),
                        Text("${student.memorizedSurahs}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const Text("محفوظة", style: TextStyle(fontSize: 10, color: Colors.grey)),
                      ],
                    ),
                    Column(
                      children: [
                        Icon(Icons.pending, size: 20, color: Colors.orange),
                        const SizedBox(height: 4),
                        Text("${student.remainingSurahs}", style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                        const Text("متبقية", style: TextStyle(fontSize: 10, color: Colors.grey)),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('نسبة التقدم', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: student.surahProgressPercentage / 100,
                    backgroundColor: Colors.grey[200],
                    color: student.levelColor,
                    minHeight: 8,
                  ),
                  const SizedBox(height: 4),
                  Text('${student.surahProgressPercentage.toStringAsFixed(1)}%', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                ],
              ),
              
              const SizedBox(height: 16),
              
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: student.levelColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  minimumSize: const Size(double.infinity, 45),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  _showUpdateSurahsDialog(context, student);
                },
                child: const Text("تحديث السور المحفوظة"),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showUpdateSurahsDialog(BuildContext context, StudentModel student) {
    final List<String> surahs = [
      'الفاتحة', 'البقرة', 'آل عمران', 'النساء', 'المائدة',
      'الأنعام', 'الأعراف', 'الأنفال', 'التوبة', 'يونس',
    ];
    
    final Map<String, bool> selectedSurahs = {};
    for (var surah in surahs) {
      selectedSurahs[surah] = student.isSurahMemorized(surah) ?? false;
    }

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Container(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: student.levelColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.edit_note, color: student.levelColor),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        "تحديث السور المحفوظة",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                
                SizedBox(
                  height: 300,
                  child: ListView.builder(
                    itemCount: surahs.length,
                    itemBuilder: (context, index) {
                      final surah = surahs[index];
                      return CheckboxListTile(
                        title: Text(surah),
                        value: selectedSurahs[surah],
                        onChanged: (value) {
                          setState(() {
                            selectedSurahs[surah] = value ?? false;
                          });
                        },
                        activeColor: student.levelColor,
                      );
                    },
                  ),
                ),
                
                const SizedBox(height: 16),
                
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.grey,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: const Text("إلغاء"),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: student.levelColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        onPressed: () async {
                          for (var entry in selectedSurahs.entries) {
                            await _studentService.updateSurahProgress(
                              student.id,
                              entry.key,
                              entry.value,
                            );
                          }
                          if (context.mounted) {
                            Navigator.pop(context);
                            _refreshList();
                          }
                        },
                        child: const Text("حفظ"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showUpdateDialog(BuildContext context, StudentModel student) {
    final progressController = TextEditingController(text: student.progress.toString());
    final mentionController = TextEditingController(text: student.customMention ?? '');

    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.edit_note, color: primaryColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "تحديث بيانات ${student.name}",
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("نسبة التقدم", style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: progressController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      hintText: "85",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: primaryColor, width: 2),
                      ),
                      suffixText: "%",
                      filled: true,
                      fillColor: Colors.grey[50],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 20),
              
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("ملاحظات", style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: mentionController,
                    maxLines: 3,
                    maxLength: 100,
                    decoration: InputDecoration(
                      hintText: "أضف ملاحظة خاصة...",
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: primaryColor, width: 2),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      counterText: "",
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        foregroundColor: Colors.grey,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: const Text("إلغاء"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      onPressed: () async {
                        final newProgress = int.tryParse(progressController.text) ?? 0;
                        final newMention = mentionController.text.trim();
                        
                        await _studentService.updateStudentProgressAndMention(
                          student.id, 
                          newProgress,
                          newMention.isEmpty ? null : newMention
                        );

                        if (context.mounted) {
                          Navigator.pop(context);
                          _refreshList();
                        }
                      },
                      child: const Text("حفظ"),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== BUILD PRINCIPAL ====================
  @override
  Widget build(BuildContext context) {
    final user = context.read<AuthProvider>().user!;

    return FutureBuilder(
      future: _mahdaraService.getMahdaras(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: primaryColor,
                strokeWidth: 3,
              ),
            ),
          );
        }

        final mahdaras = snapshot.data!
            .where((m) => m.teacherId == user.uid)
            .toList();

        if (mahdaras.isEmpty) {
          return Scaffold(
            backgroundColor: backgroundColor,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.school_outlined, size: 80, color: primaryColor.withOpacity(0.5)),
                  ),
                  const SizedBox(height: 24),
                  Text("لا توجد محضرة مرتبطة بك", style: TextStyle(fontSize: 18, color: Colors.grey[700], fontWeight: FontWeight.w500)),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _refreshList,
                    icon: const Icon(Icons.refresh),
                    label: const Text("تحديث"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        final mahdara = mahdaras.first;

        return Scaffold(
          backgroundColor: backgroundColor,
          appBar: AppBar(
            backgroundColor: primaryColor,
            elevation: 0,
            centerTitle: true,
            title: Column(
              children: [
                Text(mahdara.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 20)),
                const SizedBox(height: 2),
                Text(_formatDateFr(DateTime.now()), style: const TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            actions: [
              Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: Icon(_showSurahDetails ? Icons.menu_book : Icons.auto_stories, color: Colors.white),
                  onPressed: () => setState(() => _showSurahDetails = !_showSurahDetails),
                  tooltip: _showSurahDetails ? 'إخفاء تفاصيل السور' : 'عرض تفاصيل السور',
                ),
              ),
              Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(Icons.batch_prediction, color: Colors.white),
                  onPressed: () => _initializeAllStudents(mahdara.id),
                  tooltip: 'تهيئة جميع الطلاب',
                ),
              ),
              Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: const Icon(Icons.check_circle, color: Colors.white),
                  onPressed: () => _showBulkAttendanceDialog(mahdara.id),
                  tooltip: 'تسجيل حضور للجميع',
                ),
              ),
            ],
          ),
          body: FutureBuilder(
            future: _studentService.getStudentsByMahdara(mahdara.id),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Center(child: CircularProgressIndicator(color: primaryColor, strokeWidth: 3));
              }

              final students = snapshot.data!;

              if (students.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.school_outlined, size: 80, color: primaryColor.withOpacity(0.5)),
                      ),
                      const SizedBox(height: 24),
                      Text("لا يوجد طلاب مسجلين", style: TextStyle(fontSize: 18, color: Colors.grey[700], fontWeight: FontWeight.w500)),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _refreshList,
                        icon: const Icon(Icons.refresh),
                        label: const Text("تحديث"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return RefreshIndicator(
                color: primaryColor,
                onRefresh: _refreshList,
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: students.length,
                  itemBuilder: (context, index) {
                    final student = students[index];
                    return _buildStudentCard(student);
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }

  // ==================== CARTE ÉTUDIANT ====================
  Widget _buildStudentCard(StudentModel student) {
    final progress = student.progress;
    final progressColor = _getProgressColor(progress);
    final autoMention = _getAutoMentionText(progress);
    final hasCustomMention = student.customMention != null && student.customMention!.isNotEmpty;
    final today = _getTodayDate();
    final isPresentToday = student.isPresentOn(today);
    final totalDays = student.totalPresentDays + student.totalAbsentDays;
    final attendanceRate = totalDays > 0 ? (student.totalPresentDays / totalDays * 100).round() : 0;
    final hasSurahInfo = student.totalSurahs > 0;
    final surahProgressPercentage = student.surahProgressPercentage.round();

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [primaryColor, accentColor],
                      ),
                    ),
                    child: CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.transparent,
                      child: Text(
                        student.name.isNotEmpty ? student.name[0].toUpperCase() : "?",
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 24),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                student.name,
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (hasSurahInfo)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: student.levelColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(color: student.levelColor.withOpacity(0.3), width: 1),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.auto_awesome, size: 12, color: student.levelColor),
                                    const SizedBox(width: 4),
                                    Text(
                                      student.calculatedLevel,
                                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: student.levelColor),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: attendanceRate >= 75 ? Colors.green.withOpacity(0.1) : attendanceRate >= 50 ? Colors.orange.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.analytics,
                                    size: 12,
                                    color: attendanceRate >= 75 ? Colors.green[700] : attendanceRate >= 50 ? Colors.orange[700] : Colors.red[700],
                                  ),
                                  const SizedBox(width: 2),
                                  Text(
                                    "$attendanceRate%",
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: attendanceRate >= 75 ? Colors.green[700] : attendanceRate >= 50 ? Colors.orange[700] : Colors.red[700],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            
                            if (hasSurahInfo)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: surahProgressPercentage >= 70 ? Colors.green.withOpacity(0.1) : surahProgressPercentage >= 40 ? Colors.blue.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.menu_book,
                                      size: 12,
                                      color: surahProgressPercentage >= 70 ? Colors.green[700] : surahProgressPercentage >= 40 ? Colors.blue[700] : Colors.orange[700],
                                    ),
                                    const SizedBox(width: 2),
                                    Text(
                                      "$surahProgressPercentage%",
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: surahProgressPercentage >= 70 ? Colors.green[700] : surahProgressPercentage >= 40 ? Colors.blue[700] : Colors.orange[700],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        
                        const SizedBox(height: 12),
                        
                        Row(
                          children: [
                            Expanded(
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: LinearProgressIndicator(
                                      value: progress / 100,
                                      backgroundColor: Colors.grey[200],
                                      color: progressColor,
                                      minHeight: 10,
                                    ),
                                  ),
                                  Positioned(
                                    left: progress >= 50 ? null : 0,
                                    right: progress >= 50 ? 0 : null,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: progress >= 50 ? Colors.white : Colors.transparent,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        "$progress%",
                                        style: TextStyle(
                                          fontSize: 8,
                                          color: progress >= 50 ? progressColor : Colors.white,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        
                        if (hasSurahInfo && _showSurahDetails) ...[
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              const Text('السور:', style: TextStyle(fontSize: 10, color: Colors.grey)),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: surahProgressPercentage / 100,
                                    backgroundColor: Colors.grey[200],
                                    color: student.levelColor,
                                    minHeight: 6,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text('$surahProgressPercentage%', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: progressColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.auto_awesome, size: 14, color: progressColor),
                              const SizedBox(width: 4),
                              Text(
                                autoMention,
                                style: TextStyle(color: progressColor, fontWeight: FontWeight.w600, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                        
                        if (hasCustomMention)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.amber.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.comment, size: 14, color: Colors.amber),
                                const SizedBox(width: 4),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(maxWidth: 100),
                                  child: Text(
                                    student.customMention!,
                                    style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.w500, fontSize: 12),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () async {
                          await _studentService.markAttendance(student.id, today, !isPresentToday);
                          _refreshList();
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isPresentToday ? Colors.green.withOpacity(0.1) : Colors.grey.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: isPresentToday ? Colors.green.withOpacity(0.3) : Colors.grey.withOpacity(0.2),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isPresentToday ? Icons.check_circle : Icons.radio_button_unchecked,
                                color: isPresentToday ? Colors.green : Colors.grey,
                                size: 20,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isPresentToday ? "حاضر" : "غائب",
                                style: TextStyle(
                                  color: isPresentToday ? Colors.green : Colors.grey,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      
                      if (!hasSurahInfo)
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: IconButton(
                            icon: const Icon(Icons.playlist_add, color: Colors.orange, size: 20),
                            onPressed: () => _initializeSingleStudent(student),
                            padding: const EdgeInsets.all(8),
                            constraints: const BoxConstraints(),
                          ),
                        ),
                      
                      if (hasSurahInfo)
                        Container(
                          decoration: BoxDecoration(
                            color: student.levelColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: IconButton(
                            icon: Icon(Icons.menu_book, color: student.levelColor, size: 20),
                            onPressed: () => _showSurahDetailsDialog(context, student),
                            padding: const EdgeInsets.all(8),
                            constraints: const BoxConstraints(),
                          ),
                        ),
                      const SizedBox(width: 8),

                      Container(
                        decoration: BoxDecoration(
                          color: Colors.teal.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.attach_money, color: Colors.teal, size: 20),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TeacherPaymentsScreen(studentId: student.id),
                              ),
                            );
                          },
                          padding: const EdgeInsets.all(8),
                          constraints: const BoxConstraints(),
                        ),
                      ),
                      
                      Container(
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: IconButton(
                          icon: Icon(Icons.edit_outlined, color: primaryColor, size: 20),
                          onPressed: () => _showUpdateDialog(context, student),
                          padding: const EdgeInsets.all(8),
                          constraints: const BoxConstraints(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}