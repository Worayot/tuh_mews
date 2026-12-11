import 'package:timezone/timezone.dart' as tz;
import 'package:cloud_firestore/cloud_firestore.dart';

class InspectionNote {
  final String patientId;
  final String auditorId;
  final DateTime time;

  InspectionNote({required this.patientId, required this.auditorId, required this.time});

  // Convert JSON to InspectionNote (No change needed)
  factory InspectionNote.fromJson(Map<String, dynamic> json) {
    return InspectionNote(patientId: json['patient_id'], auditorId: json['audit_by'], time: _convertToLocalTimezone(json['time']));
  }

  // Convert InspectionNote to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'patient_id': patientId,
      'audit_by': auditorId,
      'time': time, // <-- Save the DateTime object directly
    };
  }

  // No change needed
  static DateTime _convertToLocalTimezone(Timestamp timestamp) {
    DateTime utcDateTime = timestamp.toDate();
    final bangkokTimezone = tz.getLocation('Asia/Bangkok');
    final localDateTime = tz.TZDateTime.from(utcDateTime, bangkokTimezone);
    return localDateTime;
  }

  @override
  String toString() {
    // No change needed, but saving 'time' directly is better
    return "time: $time";
  }
}
