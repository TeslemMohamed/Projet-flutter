import 'package:flutter/material.dart';
import 'package:projet_flutter/services/mahdara_service.dart';
import 'package:provider/provider.dart';
import '../provider/auth_provider.dart';
import '../model/mahdara_model.dart';
import 'parent/teacher_choose_mahdara_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool obscurePassword = true;

  static const primaryColor = Color(0xFF4F46E5);
  static const accentColor = Color(0xFF6366F1);
  static const backgroundColor = Color(0xFFF5F7FA);

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [

                const SizedBox(height: 30),

                // الشعار
                Container(
                  width: 110,
                  height: 110,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [primaryColor, accentColor],
                    ),
                    borderRadius: BorderRadius.circular(25),
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.menu_book_rounded,
                    size: 55,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 30),

                const Text(
                  "مرحباً بكم",
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  "سجّل الدخول للوصول إلى حسابك",
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey.shade600,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 40),

                // البريد الإلكتروني
                _buildTextField(
                  controller: emailController,
                  hint: "البريد الإلكتروني",
                  icon: Icons.email_outlined,
                ),

                const SizedBox(height: 20),

                // كلمة المرور
                _buildTextField(
                  controller: passwordController,
                  hint: "كلمة المرور",
                  icon: Icons.lock_outline,
                  isPassword: true,
                ),

                const SizedBox(height: 15),

                // نسيت كلمة المرور
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () async {
                      if (emailController.text.isNotEmpty) {
                        await auth.forgotPassword(emailController.text);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("تم إرسال رابط إعادة تعيين كلمة المرور"),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("يرجى إدخال البريد الإلكتروني أولاً"),
                            backgroundColor: Colors.orange,
                          ),
                        );
                      }
                    },
                    child: const Text(
                      "نسيت كلمة المرور؟",
                      style: TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // زر تسجيل الدخول
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: auth.isLoading
                        ? null
                        : () async {
                            bool success = await auth.login(
                              email: emailController.text.trim(),
                              password: passwordController.text.trim(),
                            );

                            if (success) {
                              final user = auth.user;

                              if (user != null && user.role == "teacher") {
                                final mahdaras =
                                    await MahdaraService().getMahdaras();

                                final teacherMahdara = mahdaras.firstWhere(
                                  (m) => m.teacherId == user.uid,
                                  orElse: () => MahdaraModel.empty(),
                                );

                                if (teacherMahdara.id.isNotEmpty) {
                                  Navigator.pushReplacementNamed(
                                    context,
                                    '/teacher_students',
                                    arguments: {
                                      'mahdaraId': teacherMahdara.id,
                                    },
                                  );
                                } else {
                                  Navigator.pushReplacement(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const TeacherChooseMahdaraScreen(),
                                    ),
                                  );
                                }
                              } else {
                                Navigator.pushReplacementNamed(
                                    context, '/mahdara_list');
                              }
                            }
                          },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 6,
                    ),
                    child: Ink(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [primaryColor, accentColor],
                        ),
                        borderRadius:
                            BorderRadius.all(Radius.circular(15)),
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        child: auth.isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : const Text(
                                "تسجيل الدخول",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                const Text("أو"),

                const SizedBox(height: 20),

                // إنشاء حساب
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/register');
                    },
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: primaryColor, width: 2),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text(
                      "إنشاء حساب جديد",
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 30),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword ? obscurePassword : false,
        textAlign: TextAlign.right,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon, color: primaryColor),
          suffixIcon: isPassword
              ? IconButton(
                  icon: Icon(
                    obscurePassword
                        ? Icons.visibility_off
                        : Icons.visibility,
                  ),
                  onPressed: () {
                    setState(() {
                      obscurePassword = !obscurePassword;
                    });
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.all(18),
        ),
      ),
    );
  }
}