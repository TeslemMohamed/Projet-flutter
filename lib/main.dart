import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:projet_flutter/screens/parent/add_student_screen.dart';
import 'package:projet_flutter/screens/parent/mahdara_list_screen.dart';

import 'package:provider/provider.dart';
import 'package:projet_flutter/provider/auth_provider.dart';
import 'package:projet_flutter/screens/login_screen.dart';
import 'package:projet_flutter/screens/register_screen.dart';
import 'package:projet_flutter/screens/index_screen.dart';
import 'firebase_options.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized(); 
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform, 
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mahdara App',
      theme: ThemeData(primarySwatch: Colors.blue),
      initialRoute: '/login',
      routes: {
        '/login': (_) => LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/index': (_) => IndexScreen(),
        '/mahdara_list': (_) => MahdaraListScreen(),
        // ignore: null_check_always_fails
        '/add_student': (_) => AddStudentScreen(mahdara: null!),
        '/parent_children': (_) => const Scaffold(), // Placeholder
      },
    );
  }
}