import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/mahdara_model.dart';

class MahdaraService {
  final _db = FirebaseFirestore.instance;
  
  Future<List<MahdaraModel>> getMahdaras() async {
    final snapshot = await _db.collection('mahdaras').get();

    return snapshot.docs
        .map((doc) => MahdaraModel.fromMap(doc.data(), doc.id))
        .toList();
  }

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
  Future<int> getStudentsCount(String mahdaraId) async {
  final snapshot = await FirebaseFirestore.instance
      .collection('students')
      .where('mahdaraId', isEqualTo: mahdaraId)
      .get();
  return snapshot.docs.length;
}
Future<List<MahdaraModel>> getMahdarasWithCounts() async {
  final mahdaras = await getMahdaras();
  for (var m in mahdaras) {
    m.studentsCount = await getStudentsCount(m.id); // maintenant OK
  }
  return mahdaras;
}





  // دالة إضافية للحصول على بيانات المحضرة كاملة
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

  // دالة للحصول على عدد الطلاب في محضرة معينة
  Future<int> getMahdaraStudentsCount(String mahdaraId) async {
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
}