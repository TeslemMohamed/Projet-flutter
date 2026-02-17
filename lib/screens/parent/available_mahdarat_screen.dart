import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import '../../provider/auth_provider.dart';

class AvailableMahdaratScreen extends StatelessWidget {
  const AvailableMahdaratScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final teacherId = context.read<AuthProvider>().user!.uid;

    return Scaffold(
      appBar: AppBar(title: Text("المحاضر المتاحة")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('mahdarat')
            .where('teacherId', isEqualTo: '')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          final mahdarat = snapshot.data!.docs;

          if (mahdarat.isEmpty) {
            return Center(child: Text("لا توجد محاضر متاحة"));
          }

          return ListView.builder(
            itemCount: mahdarat.length,
            itemBuilder: (context, index) {
              final doc = mahdarat[index];

              return Card(
                child: ListTile(
                  title: Text(doc['name']),
                  trailing: ElevatedButton(
                    onPressed: () async {
                      await FirebaseFirestore.instance
                          .collection('mahdarat')
                          .doc(doc.id)
                          .update({'teacherId': teacherId});

                      Navigator.pop(context);
                    },
                    child: Text("تولي التدريس"),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}