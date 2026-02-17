import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../model/mahdara_model.dart';
import '../../model/student_model.dart';
import '../../provider/auth_provider.dart';
import '../../services/student_service.dart';
import 'parent_children_screen.dart';

class AddStudentScreen extends StatefulWidget {
  final MahdaraModel mahdara;

  const AddStudentScreen({Key? key, required this.mahdara}) : super(key: key);

  @override
  _AddStudentScreenState createState() => _AddStudentScreenState();
}

class _AddStudentScreenState extends State<AddStudentScreen> {
  final nameController = TextEditingController();
  bool _isLoading = false;
  
  // Nouveaux champs pour les sourates
  bool _hasExistingSurahs = false;
  int _existingSurahsCount = 0;
  final TextEditingController _surahsController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    _surahsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final parentId = context.read<AuthProvider>().user!.uid;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "تسجيل طفل جديد",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.blue),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.green.shade50,
              Colors.white,
            ],
          ),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              children: [
                // Mahdara Info Card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: Colors.blue.shade100),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.school, color: Colors.blue, size: 28),
                      SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "المحضرة:",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            Text(
                              widget.mahdara.name,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue.shade800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 40),

                // Form Title
                Text(
                  "أدخل معلومات الطفل",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade800,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "أدخل اسم الطفل لتسجيله في المحضرة",
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade600,
                  ),
                  textAlign: TextAlign.center,
                ),

                SizedBox(height: 30),

                // Name Input Field
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: TextFormField(
                    controller: nameController,
                    decoration: InputDecoration(
                      labelText: "اسم الطفل الكامل",
                      hintText: "أدخل اسم الطفل",
                      prefixIcon: Icon(
                        Icons.person_outline,
                        color: Colors.green,
                      ),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.all(16),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                    textAlign: TextAlign.right,
                    style: TextStyle(fontSize: 16),
                    maxLength: 50,
                  ),
                ),

                SizedBox(height: 20),

                // Section: هل لديه سور محفوظة؟
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.1),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "هل لديه سور محفوظة؟",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      SizedBox(height: 12),
                      
                      // Radio buttons
                      Row(
                        children: [
                          Expanded(
                            child: _buildRadioOption(
                              value: false,
                              title: "لا يبدأ من الصفر",
                              subtitle: "طفل جديد لا يحفظ أي سور",
                              icon: Icons.fiber_new,
                              color: Colors.green,
                            ),
                          ),
                          SizedBox(width: 12),
                          Expanded(
                            child: _buildRadioOption(
                              value: true,
                              title: "نعم لديه سور محفوظة",
                              subtitle: "سجل عدد السور التي يحفظها",
                              icon: Icons.menu_book,
                              color: Colors.orange,
                            ),
                          ),
                        ],
                      ),

                      // Champ pour le nombre de sourates (si oui)
                      if (_hasExistingSurahs) ...[
                        SizedBox(height: 16),
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.orange.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.orange.shade200),
                          ),
                          child: TextFormField(
                            controller: _surahsController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: "عدد السور المحفوظة",
                              hintText: "أدخل عدد السور التي يحفظها",
                              prefixIcon: Icon(
                                Icons.format_list_numbered,
                                color: Colors.orange,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.all(16),
                              filled: true,
                              fillColor: Colors.orange.shade50,
                            ),
                            textAlign: TextAlign.right,
                            style: TextStyle(fontSize: 16),
                            onChanged: (value) {
                              _existingSurahsCount = int.tryParse(value) ?? 0;
                            },
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          "سيتم تسجيل هذه السور كمحفوظة للطفل",
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.orange.shade700,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                SizedBox(height: 30),

                // Summary Card
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.green.shade200),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _hasExistingSurahs ? Icons.menu_book : Icons.fiber_new,
                        color: _hasExistingSurahs ? Colors.orange : Colors.green,
                        size: 28,
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "ملخص التسجيل",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.green.shade800,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              _hasExistingSurahs
                                  ? "سيتم تسجيل الطفل مع $_existingSurahsCount سورة محفوظة"
                                  : "سيتم تسجيل الطفل كمبتدئ بدون سور محفوظة",
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.green.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: 30),

                // Submit Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : () async {
                            if (nameController.text.trim().isEmpty) {
                              _showErrorDialog("الرجاء إدخال اسم الطفل");
                              return;
                            }

                            if (_hasExistingSurahs) {
                              if (_surahsController.text.trim().isEmpty) {
                                _showErrorDialog("الرجاء إدخال عدد السور المحفوظة");
                                return;
                              }
                              _existingSurahsCount = int.tryParse(_surahsController.text) ?? 0;
                              if (_existingSurahsCount <= 0) {
                                _showErrorDialog("الرجاء إدخال عدد صحيح للسور المحفوظة");
                                return;
                              }
                            }

                            setState(() => _isLoading = true);

                            try {
                              // إنشاء الطالب الجديد
                              final student = StudentModel(
                                id: '',
                                name: nameController.text.trim(),
                                parentId: parentId,
                                mahdaraId: widget.mahdara.id,
                                progress: _hasExistingSurahs 
                                    ? ((_existingSurahsCount / 10) * 100).round() 
                                    : 0,
                                createdAt: DateTime.now(),
                                customMention: '',
                                totalSurahs: 10, // افتراضي 10 سور
                                memorizedSurahs: _hasExistingSurahs ? _existingSurahsCount : 0,
                              );

                              // إضافة الطالب إلى Firestore
                              await StudentService().addStudent(student);

                              // Si l'enfant a des sourates, on les initialise
                              if (_hasExistingSurahs && _existingSurahsCount > 0) {
                                await StudentService().initializeSurahs(
                                  student.id, 
                                  10
                                );
                                
                                // Marquer les sourates comme mémorisées
                                for (int i = 0; i < _existingSurahsCount; i++) {
                                  if (i < StudentService.allSurahs.length) {
                                    await StudentService().updateSurahProgress(
                                      student.id,
                                      StudentService.allSurahs[i],
                                      true,
                                      notes: "مضافة عند التسجيل",
                                    );
                                  }
                                }
                              } else {
                                // Initialiser les sourates à zéro
                                await StudentService().initializeSurahs(student.id, 10);
                              }

                              // عرض رسالة نجاح
                              _showSuccessDialog(context);
                            } catch (e) {
                              _showErrorDialog("حدث خطأ أثناء التسجيل: $e");
                              setState(() => _isLoading = false);
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 3,
                      shadowColor: Colors.green.withOpacity(0.3),
                    ),
                    child: _isLoading
                        ? SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.person_add, color: Colors.white),
                              SizedBox(width: 10),
                              Text(
                                "تسجيل الطفل",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),

                SizedBox(height: 20),

                // Cancel Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: OutlinedButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                            Navigator.pop(context);
                          },
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: Colors.grey.shade400, width: 1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      "إلغاء",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 30),

                // Additional Info
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue, size: 22),
                      SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          "سيتم إضافة الطفل إلى المحضرة ويمكنك متابعة تقدمه من خلال قائمة الأبناء",
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade700,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Widget pour les options radio
  Widget _buildRadioOption({
    required bool value,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
  }) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _hasExistingSurahs = value;
          if (!value) {
            _surahsController.clear();
            _existingSurahsCount = 0;
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: _hasExistingSurahs == value
              ? color.withOpacity(0.1)
              : Colors.grey.shade50,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _hasExistingSurahs == value
                ? color
                : Colors.grey.shade300,
            width: _hasExistingSurahs == value ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: _hasExistingSurahs == value ? color : Colors.grey,
              size: 24,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _hasExistingSurahs == value ? color : Colors.grey.shade700,
                      fontSize: 14,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.grey.shade500,
                    ),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red),
            SizedBox(width: 10),
            Text("خطأ", style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("حسناً", style: TextStyle(color: Colors.blue)),
          ),
        ],
      ),
    );
  }

  void _showSuccessDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Column(
            children: [
              Icon(
                Icons.check_circle,
                size: 60,
                color: Colors.green,
              ),
              SizedBox(height: 16),
              Text(
                "تم التسجيل بنجاح",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "تم تسجيل الطفل ${nameController.text.trim()} بنجاح في المحضرة ${widget.mahdara.name}",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 8),
              Text(
                _hasExistingSurahs
                    ? "تم تسجيل $_existingSurahsCount سورة محفوظة"
                    : "تم تسجيل الطفل كمبتدئ بدون سور محفوظة",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: _hasExistingSurahs ? Colors.orange : Colors.green,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 12),
              Text(
                "يمكنك الآن متابعة تقدمه من خلال قائمة الأبناء",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          actions: [
            Center(
              child: SizedBox(
                width: 140,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context); // إغلاق الـ Dialog
                    // تحويل ولي الأمر مباشرة لشاشة الأبناء
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ParentChildrenScreen(),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.list, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text(
                        "عرض الأبناء",
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}