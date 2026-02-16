import 'package:cloud_firestore/cloud_firestore.dart';
import '../model/student_model.dart';

class StudentService {
  final _db = FirebaseFirestore.instance;

  Future<void> addStudent(StudentModel student) async {
    try {
      await _db.collection('students').add(student.toMap());
      print('✅ تم إضافة الطالب: ${student.name}');
    } catch (e) {
      print('❌ خطأ في إضافة الطالب: $e');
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
}
