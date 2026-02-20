import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/student_model.dart';

class StudentService {
  final _db = FirebaseFirestore.instance;

  // Liste complète des sourates
  static const List<String> allSurahs = [
    'الفاتحة', 'البقرة', 'آل عمران', 'النساء', 'المائدة', 'الأنعام', 
    'الأعراف', 'الأنفال', 'التوبة', 'يونس', 'هود', 'يوسف', 'الرعد', 
    'إبراهيم', 'الحجر', 'النحل', 'الإسراء', 'الكهف', 'مريم', 'طه',
    'الأنبياء', 'الحج', 'المؤمنون', 'النور', 'الفرقان', 'الشعراء', 
    'النمل', 'القصص', 'العنكبوت', 'الروم', 'لقمان', 'السجدة', 'الأحزاب',
    'سبأ', 'فاطر', 'يس', 'الصافات', 'ص', 'الزمر', 'غافر', 'فصلت',
    'الشورى', 'الزخرف', 'الدخان', 'الجاثية', 'الأحقاف', 'محمد',
    'الفتح', 'الحجرات', 'ق', 'الذاريات', 'الطور', 'النجم', 'القمر',
    'الرحمن', 'الواقعة', 'الحديد', 'المجادلة', 'الحشر', 'الممتحنة',
    'الصف', 'الجمعة', 'المنافقون', 'التغابن', 'الطلاق', 'التحريم',
    'الملك', 'القلم', 'الحاقة', 'المعارج', 'نوح', 'الجن', 'المزمل',
    'المدثر', 'القيامة', 'الإنسان', 'المرسلات', 'النبأ', 'النازعات',
    'عبس', 'التكوير', 'الانفطار', 'المطففين', 'الانشقاق', 'البروج',
    'الطارق', 'الأعلى', 'الغاشية', 'الفجر', 'البلد', 'الشمس', 'الليل',
    'الضحى', 'الشرح', 'التين', 'العلق', 'القدر', 'البينة', 'الزلزلة',
    'العاديات', 'القارعة', 'التكاثر', 'العصر', 'الهمزة', 'الفيل',
    'قريش', 'الماعون', 'الكوثر', 'الكافرون', 'النصر', 'المسد',
    'الإخلاص', 'الفلق', 'الناس'
  ];

  // ========== MÉTHODES DE BASE ==========

  Future<String> addStudent(StudentModel student) async {
  try {
    final docRef =
        await _db.collection('students').add(student.toMap());

    print('✅ تم إضافة الطالب: ${student.name}');
    return docRef.id; // 🔥 نرجع الـ ID
  } catch (e) {
    print('❌ خطأ في إضافة الطالب: $e');
    rethrow;
  }
}

  Future<List<StudentModel>> getStudentsByMahdara(String mahdaraId) async {
    try {
      final snapshot = await _db
          .collection('students')
          .where('mahdaraId', isEqualTo: mahdaraId)
          .get();

      return snapshot.docs
          .map((doc) => StudentModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      print('❌ خطأ في جلب الطلاب: $e');
      return [];
    }
  }

  Future<StudentModel?> getStudentById(String studentId) async {
    try {
      final doc = await _db.collection('students').doc(studentId).get();
      if (doc.exists) {
        return StudentModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      print('❌ خطأ في جلب الطالب: $e');
      return null;
    }
  }

  Future<List<StudentModel>> getChildren(String parentId) async {
    try {
      final snapshot = await _db
          .collection('students')
          .where('parentId', isEqualTo: parentId)
          .get();

      return snapshot.docs
          .map((doc) => StudentModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      print('❌ خطأ في جلب الأبناء: $e');
      return [];
    }
  }

  // ✅ Méthode de suppression modifiée pour décrémenter le compteur
  Future<void> deleteStudent(String studentId) async {
    try {
      // 1. Récupérer l'étudiant pour obtenir sa mahdaraId
      final studentDoc = await _db.collection('students').doc(studentId).get();
      
      if (!studentDoc.exists) {
        print('❌ Étudiant non trouvé');
        return;
      }
      
      final studentData = studentDoc.data() as Map<String, dynamic>;
      final mahdaraId = studentData['mahdaraId'] as String;

      // 2. Commencer une transaction pour garantir la cohérence
      await _db.runTransaction((transaction) async {
        // Lire l'étudiant dans la transaction
        final studentSnapshot = await transaction.get(studentDoc.reference);
        if (!studentSnapshot.exists) return;

        // Lire la mahdara dans la transaction
        final mahdaraRef = _db.collection('mahdaras').doc(mahdaraId);
        final mahdaraSnapshot = await transaction.get(mahdaraRef);
        
        if (!mahdaraSnapshot.exists) return;

        // 3. Supprimer l'étudiant
        transaction.delete(studentDoc.reference);

        // 4. Décrémenter le compteur studentsCount
        final currentCount = mahdaraSnapshot.data()?['studentsCount'] ?? 0;
        transaction.update(mahdaraRef, {
          'studentsCount': (currentCount as int) - 1,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });

      print('✅ Étudiant supprimé et compteur mis à jour: $studentId');
    } catch (e) {
      print('❌ خطأ في حذف الطالب: $e');
      rethrow;
    }
  }

  // ========== MÉTHODES DE PROGRESSION ==========

  Future<void> updateStudentProgress(String studentId, int newProgress) async {
    try {
      await _db.collection('students').doc(studentId).update({
        'progress': newProgress,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('✅ Progression mise à jour: $newProgress%');
    } catch (e) {
      print('❌ خطأ في تحديث التقدم: $e');
      rethrow;
    }
  }

  Future<void> updateStudentProgressAndMention(
    String studentId, 
    int newProgress, 
    String? customMention
  ) async {
    try {
      Map<String, dynamic> updateData = {
        'progress': newProgress,
        'updatedAt': FieldValue.serverTimestamp(),
      };

      if (customMention != null && customMention.isNotEmpty) {
        updateData['customMention'] = customMention;
      } else {
        updateData['customMention'] = FieldValue.delete();
      }

      await _db.collection('students').doc(studentId).update(updateData);
      print('✅ Student $studentId updated: progress=$newProgress');
    } catch (e) {
      print('❌ Erreur lors de la mise à jour: $e');
      rethrow;
    }
  }

  Future<void> updateStudentMention(String studentId, String? customMention) async {
    try {
      if (customMention != null && customMention.isNotEmpty) {
        await _db.collection('students').doc(studentId).update({
          'customMention': customMention,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        await _db.collection('students').doc(studentId).update({
          'customMention': FieldValue.delete(),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      print('✅ Mention mise à jour pour $studentId');
    } catch (e) {
      print('❌ Erreur lors de la mise à jour de la mention: $e');
      rethrow;
    }
  }

  // ========== MÉTHODES POUR LA PRÉSENCE ==========

  Future<void> markAttendance(String studentId, String date, bool present) async {
    try {
      await _db.collection('students').doc(studentId).update({
        'attendance.$date': present,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      if (present) {
        final student = await getStudentById(studentId);
        if (student != null) {
          final newProgress = student.progress + 2;
          if (newProgress <= 100) {
            await updateStudentProgress(studentId, newProgress);
          }
        }
      }
      
      print('✅ Présence marquée: ${present ? "présent" : "absent"}');
    } catch (e) {
      print('❌ Erreur lors du marquage de présence: $e');
      rethrow;
    }
  }

  Future<void> markBulkAttendance(List<String> studentIds, String date, bool present) async {
    try {
      final batch = _db.batch();
      for (var studentId in studentIds) {
        final docRef = _db.collection('students').doc(studentId);
        batch.update(docRef, {
          'attendance.$date': present,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      
      if (present) {
        for (var studentId in studentIds) {
          final student = await getStudentById(studentId);
          if (student != null) {
            final newProgress = student.progress + 2;
            if (newProgress <= 100) {
              await updateStudentProgress(studentId, newProgress);
            }
          }
        }
      }
      
      print('✅ Présence en masse marquée pour ${studentIds.length} étudiants');
    } catch (e) {
      print('❌ Erreur lors du marquage en masse: $e');
      rethrow;
    }
  }

  // ========== MÉTHODES POUR LES SOURATES AVEC HISTORIQUE ==========

  Future<void> initializeSurahs(String studentId, int totalSurahs) async {
    try {
      final selectedSurahs = allSurahs.take(totalSurahs).toList();
      await initializeSurahsForStudent(studentId, totalSurahs, selectedSurahs);
    } catch (e) {
      print('❌ Erreur lors de l\'initialisation: $e');
      rethrow;
    }
  }

  Future<void> initializeSurahsForStudent(String studentId, int totalSurahs, List<String> surahNames) async {
    try {
      final surahProgress = <String, dynamic>{};
      for (var surah in surahNames) {
        // Créer une nouvelle sourate avec historique vide
        final detail = SurahDetail(name: surah);
        surahProgress[surah] = detail.toMap();
      }

      await _db.collection('students').doc(studentId).update({
        'totalSurahs': totalSurahs,
        'memorizedSurahs': 0,
        'surahProgress': surahProgress,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      
      print('✅ Sourates initialisées pour $studentId');
    } catch (e) {
      print('❌ Erreur lors de l\'initialisation des sourates: $e');
      rethrow;
    }
  }

  // Mettre à jour une sourate avec historique
  Future<void> updateSurahProgress(
    String studentId, 
    String surahName, 
    bool isMemorized,
    {String? notes}
  ) async {
    try {
      final student = await getStudentById(studentId);
      if (student != null) {
        final updatedStudent = student.updateSurahWithHistory(
          surahName, 
          isMemorized,
          notes: notes,
        );
        
        await _db.collection('students').doc(studentId).update({
          'memorizedSurahs': updatedStudent.memorizedSurahs,
          'surahProgress': updatedStudent.surahProgress,
          'progress': updatedStudent.progress,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        
        print('✅ Progression sourate mise à jour: $surahName');
      }
    } catch (e) {
      print('❌ Erreur lors de la mise à jour: $e');
      rethrow;
    }
  }

  // Ajouter une révision à une sourate
  Future<void> addReviewToSurah(
    String studentId, 
    String surahName,
    {String? notes}
  ) async {
    try {
      final student = await getStudentById(studentId);
      if (student != null) {
        final updatedStudent = student.addReviewToSurah(surahName, notes: notes);
        
        await _db.collection('students').doc(studentId).update({
          'surahProgress': updatedStudent.surahProgress,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        
        print('✅ Révision ajoutée pour $surahName');
      }
    } catch (e) {
      print('❌ Erreur lors de l\'ajout de la révision: $e');
      rethrow;
    }
  }

  // Mettre à jour plusieurs sourates
  Future<void> updateMultipleSurahs(
    String studentId, 
    Map<String, bool> surahsStatus,
    {String? notes}
  ) async {
    try {
      final student = await getStudentById(studentId);
      if (student != null) {
        var updatedStudent = student;
        
        surahsStatus.forEach((surahName, isMemorized) {
          updatedStudent = updatedStudent.updateSurahWithHistory(
            surahName, 
            isMemorized,
            notes: notes,
          );
        });
        
        await _db.collection('students').doc(studentId).update({
          'memorizedSurahs': updatedStudent.memorizedSurahs,
          'surahProgress': updatedStudent.surahProgress,
          'progress': updatedStudent.progress,
          'updatedAt': FieldValue.serverTimestamp(),
        });
        
        print('✅ ${surahsStatus.length} sourates mises à jour');
      }
    } catch (e) {
      print('❌ Erreur lors de la mise à jour multiple: $e');
      rethrow;
    }
  }

  // Obtenir l'historique d'une sourate
  Future<List<SurahHistory>> getSurahHistory(String studentId, String surahName) async {
    try {
      final student = await getStudentById(studentId);
      if (student != null) {
        return student.getSurahHistory(surahName);
      }
      return [];
    } catch (e) {
      print('❌ Erreur lors de la récupération de l\'historique: $e');
      return [];
    }
  }

  Future<void> setStudentLevel(String studentId, String level) async {
    try {
      await _db.collection('students').doc(studentId).update({
        'level': level,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      print('✅ Niveau mis à jour: $level');
    } catch (e) {
      print('❌ Erreur lors de la mise à jour du niveau: $e');
      rethrow;
    }
  }
}