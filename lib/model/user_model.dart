// lib/model/user_model.dart
class UserModel {
  final String uid;
  final String name;
  final String email;
  final String phone;
  final String role; // "parent", "teacher", "student"

  UserModel({
    required this.uid,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
  });

  // تحويل بيانات Firebase إلى كائن UserModel
  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      phone: map['phone'] ?? '',
      role: map['role'] ?? 'student',
    );
  }

  // تحويل UserModel إلى Map لحفظها في Firestore
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'role': role,
    };
  }
}