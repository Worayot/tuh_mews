import 'package:cloud_firestore/cloud_firestore.dart';

class ReportRepository {
  final FirebaseFirestore firestore;

  ReportRepository(this.firestore);

  Future<Map<String, dynamic>?> getPatient(String patientId) async {
    final doc = await firestore.collection('patients').doc(patientId).get();

    if (!doc.exists) return null;

    return {...doc.data()!, 'patient_id': doc.id};
  }

  Future<List<Map<String, dynamic>>> getMews(String patientId) async {
    final snapshot = await firestore.collection('mews').where('patient_id', isEqualTo: patientId).get();

    return snapshot.docs.map((doc) {
      return {...doc.data(), 'mews_id': doc.id};
    }).toList();
  }

  Future<List<Map<String, dynamic>>> getNotes(String patientId) async {
    final snapshot = await firestore.collection('inspection_notes').where('patient_id', isEqualTo: patientId).get();

    return snapshot.docs.map((doc) {
      return {...doc.data(), 'note_id': doc.id};
    }).toList();
  }

  Future<Map<String, dynamic>?> getUser(String userId) async {
    final doc = await firestore.collection('users').doc(userId).get();

    return doc.data();
  }
}
