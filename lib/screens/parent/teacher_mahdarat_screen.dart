import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../provider/auth_provider.dart';
import 'teacher_students_screen.dart';

class TeacherMahdaratScreen extends StatelessWidget {
  const TeacherMahdaratScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final teacherId = context.read<AuthProvider>().user!.uid;

    return Scaffold(
      appBar: AppBar(title: Text("محاضري")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('mahdarat')
            .where('teacherId', isEqualTo: teacherId)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          final mahdarat = snapshot.data!.docs;

          if (mahdarat.isEmpty) {
            return Center(child: Text("لم يتم تعيينك لأي محضرة"));
          }

          return ListView.builder(
            itemCount: mahdarat.length,
            itemBuilder: (context, index) {
              final doc = mahdarat[index];

              return Card(
                child: ListTile(
                  title: Text(doc['name']),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            TeacherStudentsScreen(mahdaraId: doc.id),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}