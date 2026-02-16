import 'package:cloud_firestore/cloud_firestore.dart';


class StudentModel {
  final String id;
  final String name;
  final String parentId;
  final String mahdaraId;
  final int progress;
  final DateTime createdAt;

  StudentModel({
    required this.id,
    required this.name,
    required this.parentId,
    required this.mahdaraId,
    this.progress = 0, 
    required this.createdAt,
    // افتراضيًا 0 عند التسجيل
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'parentId': parentId,
      'mahdaraId': mahdaraId,
      'progress': progress,
      'createdAt': createdAt,
    };
  }

  factory StudentModel.fromMap(Map<String, dynamic> map, String id) {
    return StudentModel(
      id: id,
      name: map['name'],
      parentId: map['parentId'],
      mahdaraId: map['mahdaraId'],
      progress: map['progress'] ?? 0,
      createdAt: map['createdAt'] is Timestamp
          ? (map['createdAt'] as Timestamp).toDate()
          : DateTime.now(), 
      
    );
  }
}
