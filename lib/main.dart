import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:projet_flutter/screens/parent/add_student_screen.dart';
import 'package:projet_flutter/screens/parent/mahdara_list_screen.dart';
import 'package:projet_flutter/screens/parent/teacher_students_screen.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:projet_flutter/services/localization_service.dart';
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
        // Ajouter le service de localisation
        ChangeNotifierProvider(create: (_) => LocalizationService()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<LocalizationService>(
      builder: (context, localizationService, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Mahdara App',
          
          // Configuration de la localisation
          locale: localizationService.locale,
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('fr'),
            Locale('en'),
            Locale('es'),
            Locale('ar'),
          ],
          
          // Thème avec support RTL pour l'arabe
          theme: ThemeData(
            primarySwatch: Colors.blue,
            fontFamily: localizationService.currentLanguageCode == 'ar' 
                ? 'Cairo'  // Vous devrez ajouter cette police
                : 'Roboto',
          ),
          
          // Définir le directionnalité pour l'arabe
          builder: (context, child) {
            final isRtl = localizationService.currentLanguageCode == 'ar';
            return Directionality(
              textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
              child: child!,
            );
          },
          
          initialRoute: '/login',
          routes: {
            '/login': (_) =>  LoginScreen(),
            '/register': (_) => const RegisterScreen(),
            '/index': (_) =>  IndexScreen(),
            '/mahdara_list': (_) =>  MahdaraListScreen(),
            //'/teacher_students': (_) => const TeacherStudentsScreen(),
            // Note: AddStudentScreen nécessite un paramètre, on utilisera donc onGenerateRoute
          },
          
          // Gestion des routes avec paramètres
          onGenerateRoute: (settings) {
  if (settings.name == '/add_student') {
    final args = settings.arguments as Map<String, dynamic>?;
    if (args != null && args.containsKey('mahdara')) {
      return MaterialPageRoute(
        builder: (_) => AddStudentScreen(
          mahdara: args['mahdara'],
        ),
      );
    }
  }

  if (settings.name == '/teacher_students') {
    final args = settings.arguments as Map<String, dynamic>?;
    if (args != null && args.containsKey('mahdaraId')) {
      return MaterialPageRoute(
        builder: (_) => TeacherStudentsScreen(
          mahdaraId: args['mahdaraId'],
        ),
      );
    }
  }

  return null;
},
        );
      },
    );
  }
}