import 'package:cloud_firestore/cloud_firestore.dart';

//* Completed
Stream<Map<String, dynamic>> fetchLatestPatientData(String patientId) {
  final firestore = FirebaseFirestore.instance;

  return firestore.collection('inspection_notes').where('patient_id', isEqualTo: patientId).orderBy('time', descending: true).limit(1).snapshots().asyncExpand((noteSnapshot) {
    if (noteSnapshot.docs.isEmpty) {
      return Stream.value({'mews': '-', 'time': null});
    }

    final noteData = noteSnapshot.docs.first.data();

    final mewsId = noteData['mews_id'] as String?;
    final timestamp = noteData['time'] as Timestamp?;

    if (mewsId == null || mewsId.isEmpty) {
      return Stream.value({'mews': '-', 'time': timestamp?.toDate()});
    }

    return firestore.doc('mews/$mewsId').snapshots().map((mewsDoc) {
      if (!mewsDoc.exists) {
        return {'mews': '-', 'time': timestamp?.toDate()};
      }

      final mewsData = mewsDoc.data()!;

      return {'mews': mewsData['mews'] ?? '-', 'time': timestamp?.toDate()};
    });
  });
}
