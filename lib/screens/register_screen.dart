import 'package:flutter/material.dart';
import 'package:projet_flutter/provider/auth_provider.dart';
import 'package:provider/provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  String name = '';
  String email = '';
  String password = '';
  String phone = '';
  String role = 'parent';

  bool _obscurePassword = true;

  static const primaryColor = Color(0xFF4F46E5);
  static const accentColor = Color(0xFF6366F1);

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            "إنشاء حساب",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          elevation: 0,
          backgroundColor: primaryColor,
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFF5F7FA), Color(0xFFEDE9FE)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [

                  const SizedBox(height: 10),

                  _buildField(
                    child: TextFormField(
                      decoration: _inputDecoration("الاسم الكامل"),
                      onSaved: (val) => name = val ?? '',
                      validator: (val) =>
                          val!.isEmpty ? "الرجاء إدخال الاسم" : null,
                    ),
                  ),

                  const SizedBox(height: 18),

                  _buildField(
                    child: TextFormField(
                      decoration: _inputDecoration("البريد الإلكتروني"),
                      keyboardType: TextInputType.emailAddress,
                      onSaved: (val) => email = val ?? '',
                      validator: (val) {
                        if (val!.isEmpty)
                          return "الرجاء إدخال البريد الإلكتروني";
                        if (!val.contains('@')) return "بريد غير صالح";
                        return null;
                      },
                    ),
                  ),

                  const SizedBox(height: 18),

                  _buildField(
                    child: TextFormField(
                      decoration: _inputDecoration("رقم الهاتف"),
                      keyboardType: TextInputType.phone,
                      onSaved: (val) => phone = val ?? '',
                      validator: (val) =>
                          val!.isEmpty ? "الرجاء إدخال رقم الهاتف" : null,
                    ),
                  ),

                  const SizedBox(height: 18),

                  _buildField(
                    child: TextFormField(
                      obscureText: _obscurePassword,
                      decoration: _inputDecoration("كلمة المرور").copyWith(
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ),
                      onSaved: (val) => password = val ?? '',
                      validator: (val) {
                        if (val!.isEmpty)
                          return "الرجاء إدخال كلمة المرور";
                        if (val.length < 6)
                          return "كلمة المرور قصيرة جداً";
                        return null;
                      },
                    ),
                  ),

                  const SizedBox(height: 18),

                  _buildField(
                    child: DropdownButtonFormField<String>(
                      value: role,
                      decoration: _inputDecoration("نوع الحساب"),
                      items: const [
                        DropdownMenuItem(
                          value: 'parent',
                          child: Text("ولي أمر"),
                        ),
                        DropdownMenuItem(
                          value: 'teacher',
                          child: Text("معلم"),
                        ),
                      ],
                      onChanged: (value) {
                        setState(() {
                          role = value!;
                        });
                      },
                    ),
                  ),

                  const SizedBox(height: 30),

                  authProvider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : SizedBox(
                          height: 55,
                          child: ElevatedButton(
                            onPressed: () async {
  if (_formKey.currentState!.validate()) {
    _formKey.currentState!.save();

    bool success = await authProvider.register(
      name: name,
      email: email.trim(),
      password: password.trim(),
      phone: phone,
      role: role,
    );

    if (success && context.mounted) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("✅ تم تسجيل الحساب بنجاح"),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

      await Future.delayed(const Duration(seconds: 2));

      if (context.mounted) {
        Navigator.pushReplacementNamed(context, '/login');
      }

    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("فشل التسجيل، حاول مرة أخرى"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
},
                            style: ElevatedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                              elevation: 5,
                            ),
                            child: Ink(
                              decoration: const BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [primaryColor, accentColor],
                                ),
                                borderRadius:
                                    BorderRadius.all(Radius.circular(14)),
                              ),
                              child: const Center(
                                child: Text(
                                  "تسجيل الحساب",
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                  const SizedBox(height: 20),

                  TextButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, '/login');
                    },
                    child: const Text(
                      "لديك حساب؟ تسجيل الدخول",
                      style: TextStyle(
                        color: primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({required Widget child}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: child,
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border: InputBorder.none,
      labelStyle: const TextStyle(fontWeight: FontWeight.w500),
    );
  }
}