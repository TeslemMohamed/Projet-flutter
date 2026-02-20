import 'package:flutter/material.dart';
import 'package:projet_flutter/screens/login_screen.dart';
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

class _TeacherStudentsScreenState extends State<TeacherStudentsScreen>
    with SingleTickerProviderStateMixin {
  // Constantes - Palette améliorée
  static const Color primaryColor = Color(0xFF6366F1);
  static const Color secondaryColor = Color(0xFF8B5CF6);
  static const Color accentColor = Color(0xFFA78BFA);
  static const Color backgroundColor = Color(0xFFF8FAFC);
  static const Color surfaceColor = Colors.white;
  static const Color textPrimary = Color(0xFF1E293B);
  static const Color textSecondary = Color(0xFF64748B);
  
  // Variables d'état
  bool _showSurahDetails = false;
  late AnimationController _animationController;

  // Services
  final StudentService _studentService = StudentService();
  final MahdaraService _mahdaraService = MahdaraService();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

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

  // ==================== DIALOGUES AMÉLIORÉS ====================
  void _showConfirmationDialog({
    required String title,
    required IconData icon,
    required Color iconColor,
    required Widget content,
    required VoidCallback onConfirm,
  }) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: iconColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 32),
              ),
              const SizedBox(height: 20),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: textPrimary,
                ),
              ),
              const SizedBox(height: 16),
              DefaultTextStyle(
                style: TextStyle(color: textSecondary, height: 1.5),
                child: content,
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.pop(context),
                      style: TextButton.styleFrom(
                        foregroundColor: textSecondary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text("إلغاء", style: TextStyle(fontSize: 16)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: iconColor,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      onPressed: onConfirm,
                      child: const Text("تأكيد", style: TextStyle(fontSize: 16)),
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

  void _showSnackBar(String message, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // ==================== GESTION DES ÉTUDIANTS ====================
  Future<void> _initializeAllStudents(String mahdaraId) async {
    final students = await _studentService.getStudentsByMahdara(mahdaraId);
    final totalSurahs = 10;

    _showConfirmationDialog(
      title: "تهيئة جميع الطلاب",
      icon: Icons.auto_awesome,
      iconColor: secondaryColor,
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: secondaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.people, color: secondaryColor, size: 18),
                const SizedBox(width: 8),
                Text(
                  "${students.length} طالب",
                  style: TextStyle(color: secondaryColor, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            "سيتم تهيئة $totalSurahs سور لكل طالب",
            style: const TextStyle(color: textSecondary),
          ),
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
      iconColor: secondaryColor,
      content: Text(
        "سيتم تهيئة $totalSurahs سور",
        style: const TextStyle(color: textSecondary),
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
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              todayFormatted,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.green,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people, color: primaryColor),
                const SizedBox(width: 8),
                Text(
                  "${students.length} طالب",
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            "سيتم تسجيل حضور جميع الطلاب وتحديث نسبة التقدم (+2% لكل طالب)",
            textAlign: TextAlign.center,
            style: TextStyle(color: textSecondary),
          ),
        ],
      ),
      onConfirm: () async {
        final studentIds = students.map((s) => s.id).toList();
        await _studentService.markBulkAttendance(studentIds, today, true);
        if (context.mounted) {
          Navigator.pop(context);
          _refreshList();
          _showSnackBar('✅ تم تسجيل حضور ${students.length} طالب', Colors.green);
        }
      },
    );
  }

  // ==================== GESTION DES SOURATES ====================
  void _showSurahDetailsDialog(BuildContext context, StudentModel student) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: student.levelColor.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.menu_book, color: student.levelColor, size: 32),
              ),
              const SizedBox(height: 16),
              Text(
                "تقدم ${student.name} في السور",
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[50],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      icon: Icons.menu_book,
                      value: "${student.totalSurahs}",
                      label: "المجموع",
                      color: primaryColor,
                    ),
                    Container(width: 1, height: 30, color: Colors.grey[300]),
                    _buildStatItem(
                      icon: Icons.check_circle,
                      value: "${student.memorizedSurahs}",
                      label: "محفوظة",
                      color: Colors.green,
                    ),
                    Container(width: 1, height: 30, color: Colors.grey[300]),
                    _buildStatItem(
                      icon: Icons.pending,
                      value: "${student.remainingSurahs}",
                      label: "متبقية",
                      color: Colors.orange,
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 20),
              
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('نسبة التقدم', style: TextStyle(fontWeight: FontWeight.w600)),
                      Text(
                        '${student.surahProgressPercentage.toStringAsFixed(1)}%',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: student.levelColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: student.surahProgressPercentage / 100,
                      backgroundColor: Colors.grey[200],
                      color: student.levelColor,
                      minHeight: 10,
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: student.levelColor,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  minimumSize: const Size(double.infinity, 50),
                ),
                onPressed: () {
                  Navigator.pop(context);
                  _showUpdateSurahsDialog(context, student);
                },
                child: const Text("تحديث السور المحفوظة", style: TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Column(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 11, color: textSecondary)),
      ],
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          elevation: 0,
          backgroundColor: Colors.transparent,
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: surfaceColor,
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: student.levelColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Icon(Icons.edit_note, color: student.levelColor),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "تحديث السور المحفوظة",
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                
                Container(
                  height: 300,
                  decoration: BoxDecoration(
                    color: Colors.grey[50],
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(8),
                    itemCount: surahs.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, indent: 16, endIndent: 16),
                    itemBuilder: (context, index) {
                      final surah = surahs[index];
                      return CheckboxListTile(
                        title: Text(surah, style: const TextStyle(fontWeight: FontWeight.w500)),
                        value: selectedSurahs[surah],
                        onChanged: (value) {
                          setState(() {
                            selectedSurahs[surah] = value ?? false;
                          });
                        },
                        activeColor: student.levelColor,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                      );
                    },
                  ),
                ),
                
                const SizedBox(height: 20),
                
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context),
                        style: TextButton.styleFrom(
                          foregroundColor: textSecondary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(Icons.edit_note, color: primaryColor),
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
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: primaryColor, width: 2),
                      ),
                      suffixText: "%",
                      filled: true,
                      fillColor: Colors.grey[50],
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: Colors.grey[300]!),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(color: primaryColor, width: 2),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      counterText: "",
                      contentPadding: const EdgeInsets.all(16),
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
                        foregroundColor: textSecondary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                        elevation: 0,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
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
            backgroundColor: backgroundColor,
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
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: primaryColor.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.school_outlined, size: 80, color: primaryColor.withOpacity(0.5)),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    "لا توجد محضرة مرتبطة بك",
                    style: TextStyle(fontSize: 18, color: textSecondary, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _refreshList,
                    icon: const Icon(Icons.refresh),
                    label: const Text("تحديث"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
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
                Text(
                  mahdara.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatDateFr(DateTime.now()),
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
            leading: Container(
  margin: const EdgeInsets.all(8),
  decoration: BoxDecoration(
    color: Colors.white.withOpacity(0.2),
    borderRadius: BorderRadius.circular(14),
  ),
  child: IconButton(
    icon: const Icon(Icons.logout, color: Colors.white),
    onPressed: () async {
      // تسجيل الخروج من الـ Provider
      await context.read<AuthProvider>().logout();

      // الانتقال إلى صفحة تسجيل الدخول
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => LoginScreen()),
        (route) => false,
      );
    },
  ),
),
            actions: [
              _buildAppBarAction(
                icon: _showSurahDetails ? Icons.menu_book : Icons.auto_stories,
                onPressed: () {
                  setState(() => _showSurahDetails = !_showSurahDetails);
                  _showSurahDetails ? _animationController.forward() : _animationController.reverse();
                },
                tooltip: _showSurahDetails ? 'إخفاء تفاصيل السور' : 'عرض تفاصيل السور',
              ),
              _buildAppBarAction(
                icon: Icons.auto_awesome,
                onPressed: () => _initializeAllStudents(mahdara.id),
                tooltip: 'تهيئة جميع الطلاب',
              ),
              _buildAppBarAction(
                icon: Icons.check_circle,
                onPressed: () => _showBulkAttendanceDialog(mahdara.id),
                tooltip: 'تسجيل حضور للجميع',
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
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: primaryColor.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.school_outlined, size: 80, color: primaryColor.withOpacity(0.5)),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        "لا يوجد طلاب مسجلين",
                        style: TextStyle(fontSize: 18, color: textSecondary, fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _refreshList,
                        icon: const Icon(Icons.refresh),
                        label: const Text("تحديث"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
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

  Widget _buildAppBarAction({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
  }) {
    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(14),
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 22),
        onPressed: onPressed,
        tooltip: tooltip,
      ),
    );
  }

  // ==================== CARTE ÉTUDIANT AMÉLIORÉE ====================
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

    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutQuad,
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Card(
          elevation: 0,
          color: surfaceColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Padding(
            padding: const EdgeInsets.all(18.0),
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
                          colors: [primaryColor, secondaryColor],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: primaryColor.withOpacity(0.3),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 32,
                        backgroundColor: Colors.transparent,
                        child: Text(
                          student.name.isNotEmpty ? student.name[0].toUpperCase() : "?",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 28,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  student.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: textPrimary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (hasSurahInfo)
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: student.levelColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.auto_awesome, size: 12, color: student.levelColor),
                                      const SizedBox(width: 4),
                                      Text(
                                        student.calculatedLevel,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: student.levelColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          
                          Row(
                            children: [
                              _buildBadge(
                                icon: Icons.analytics,
                                value: "$attendanceRate%",
                                color: attendanceRate >= 75 ? Colors.green : 
                                       attendanceRate >= 50 ? Colors.orange : Colors.red,
                              ),
                              const SizedBox(width: 8),
                              if (hasSurahInfo)
                                _buildBadge(
                                  icon: Icons.menu_book,
                                  value: "$surahProgressPercentage%",
                                  color: surahProgressPercentage >= 70 ? Colors.green :
                                         surahProgressPercentage >= 40 ? Colors.blue : Colors.orange,
                                ),
                            ],
                          ),
                          
                          const SizedBox(height: 14),
                          
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          "التقدم العام",
                                          style: TextStyle(fontSize: 11, color: textSecondary),
                                        ),
                                        Text(
                                          "$progress%",
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: progressColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(6),
                                      child: LinearProgressIndicator(
                                        value: progress / 100,
                                        backgroundColor: Colors.grey[200],
                                        color: progressColor,
                                        minHeight: 8,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          
                          if (hasSurahInfo && _showSurahDetails) ...[
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Text(
                                  'السور:',
                                  style: TextStyle(fontSize: 11, color: textSecondary),
                                ),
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
                                Text(
                                  '$surahProgressPercentage%',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: student.levelColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _buildMentionChip(
                            label: autoMention,
                            color: progressColor,
                            icon: Icons.auto_awesome,
                          ),
                          if (hasCustomMention)
                            _buildMentionChip(
                              label: student.customMention!,
                              color: Colors.amber,
                              icon: Icons.comment,
                            ),
                        ],
                      ),
                    ),
                    
                    Row(
                      children: [
                        _buildActionButton(
                          icon: isPresentToday ? Icons.check_circle : Icons.radio_button_unchecked,
                          color: isPresentToday ? Colors.green : Colors.grey,
                          label: isPresentToday ? "حاضر" : "غائب",
                          onTap: () async {
                            await _studentService.markAttendance(student.id, today, !isPresentToday);
                            _refreshList();
                          },
                        ),
                        const SizedBox(width: 8),
                        
                        if (!hasSurahInfo)
                          _buildIconButton(
                            icon: Icons.playlist_add,
                            color: secondaryColor,
                            onPressed: () => _initializeSingleStudent(student),
                          ),
                        
                        if (hasSurahInfo)
                          _buildIconButton(
                            icon: Icons.menu_book,
                            color: student.levelColor,
                            onPressed: () => _showSurahDetailsDialog(context, student),
                          ),
                        
                        _buildIconButton(
                          icon: Icons.attach_money,
                          color: Colors.teal,
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TeacherPaymentsScreen(studentId: student.id),
                              ),
                            );
                          },
                        ),
                        
                        _buildIconButton(
                          icon: Icons.edit_outlined,
                          color: primaryColor,
                          onPressed: () => _showUpdateDialog(context, student),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      builder: (context, double value, Widget? child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
    );
  }

  Widget _buildBadge({
    required IconData icon,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 11, color: color),
          const SizedBox(width: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMentionChip({
    required String label,
    required Color color,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w500,
                fontSize: 11,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.2), width: 1),
        ),
        child: Row(
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Container(
      margin: const EdgeInsets.only(left: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: IconButton(
        icon: Icon(icon, color: color, size: 18),
        onPressed: onPressed,
        padding: const EdgeInsets.all(8),
        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
        splashRadius: 20,
      ),
    );
  }
}