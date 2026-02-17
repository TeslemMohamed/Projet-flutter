import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/mahdara_model.dart';

class MahdaraService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ==============================
  // جلب كل المحاضر
  // ==============================
  Future<List<MahdaraModel>> getMahdaras() async {
    try {
      final snapshot = await _db.collection('mahdaras').get();

      return snapshot.docs
          .map((doc) => MahdaraModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      print('خطأ في جلب المحاضر: $e');
      return [];
    }
  }

  // ==============================
  // جلب اسم المحضرة فقط
  // ==============================
  Future<String> getMahdaraName(String mahdaraId) async {
    try {
      final doc = await _db.collection('mahdaras').doc(mahdaraId).get();

      if (doc.exists && doc.data() != null) {
        return doc.data()!['name']?.toString() ?? 'محضرة غير معروفة';
      }
      return 'محضرة غير معروفة';
    } catch (e) {
      print('خطأ في جلب اسم المحضرة: $e');
      return 'خطأ في تحميل البيانات';
    }
  }

  // ==============================
  // جلب محضرة بواسطة ID
  // ==============================
  Future<MahdaraModel?> getMahdaraById(String mahdaraId) async {
    try {
      final doc = await _db.collection('mahdaras').doc(mahdaraId).get();

      if (doc.exists && doc.data() != null) {
        return MahdaraModel.fromMap(doc.data()!, doc.id);
      }
      return null;
    } catch (e) {
      print('خطأ في جلب بيانات المحضرة: $e');
      return null;
    }
  }

  // ==============================
  // جلب عدد الطلاب في محضرة
  // ==============================
  Future<int> getStudentsCount(String mahdaraId) async {
    try {
      final snapshot = await _db
          .collection('students')
          .where('mahdaraId', isEqualTo: mahdaraId)
          .get();

      return snapshot.docs.length;
    } catch (e) {
      print('خطأ في جلب عدد الطلاب: $e');
      return 0;
    }
  }
Future<void> assignTeacher(String mahdaraId, String teacherId) async {
  try {
    await _db.collection('mahdaras').doc(mahdaraId).update({
      'teacherId': teacherId,
    });
  } catch (e) {
    print('خطأ في ربط المعلم بالمحضرة: $e');
  }
}
  // ==============================
  // جلب المحاضر مع عدد الطلاب
  // ==============================
  Future<List<MahdaraModel>> getMahdarasWithCounts() async {
    try {
      final mahdaras = await getMahdaras();

      for (var mahdara in mahdaras) {
        mahdara.studentsCount =
            await getStudentsCount(mahdara.id);
      }

      return mahdaras;
    } catch (e) {
      print('خطأ في جلب المحاضر مع العدد: $e');
      return [];
    }
  }
}