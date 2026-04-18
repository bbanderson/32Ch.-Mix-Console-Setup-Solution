import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CrudMethods {
  bool isLoggedIn() => FirebaseAuth.instance.currentUser != null;

  Stream<DocumentSnapshot<Map<String, dynamic>>> getData() {
    return FirebaseFirestore.instance.doc('E.G 1').snapshots();
  }

  Future<void> update(String selectedDoc, Map<String, Object?> newValues) {
    return FirebaseFirestore.instance
        .collection('channels')
        .doc(selectedDoc)
        .update(newValues);
  }
}

// Legacy alias kept to avoid mass-renaming call sites in this baseline step.
// ignore: camel_case_types
typedef crudMethods = CrudMethods;

Future<void> deleteData(String docId) {
  return FirebaseFirestore.instance
      .collection('channels')
      .doc(docId)
      .delete();
}
