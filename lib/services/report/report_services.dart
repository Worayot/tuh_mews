import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tuh_mews/models/patient_report_model.dart';
import 'package:tuh_mews/services/report/report_repo.dart';

class ReportService {
  final ReportRepository repository;

  ReportService(this.repository);

  Future<PatientReportModel?> generatePatientReport(String patientId) async {
    final patient = await repository.getPatient(patientId);

    if (patient == null) return null;

    final results = await Future.wait([repository.getMews(patientId), repository.getNotes(patientId)]);

    final mewsList = results[0];
    final notesList = results[1];

    // Create note lookup using mews_id.
    final noteMap = <String, Map<String, dynamic>>{};

    for (final note in notesList) {
      final mewsId = note['mews_id']?.toString();

      if (mewsId != null) {
        noteMap[mewsId] = note;
      }
    }

    final auditorCache = <String, String>{};

    final reportRows = <MewsReportRow>[];

    // Reproduce pandas inner join.
    for (final mews in mewsList) {
      final mewsId = mews['mews_id']?.toString();

      if (mewsId == null) continue;

      final note = noteMap[mewsId];

      if (note == null) continue;

      if (mews['is_assessed'] != true) continue;

      final auditorId = note['audit_by']?.toString();

      String auditorName = 'Unknown';

      if (auditorId != null && auditorId.isNotEmpty) {
        if (!auditorCache.containsKey(auditorId)) {
          final user = await repository.getUser(auditorId);

          auditorCache[auditorId] = user?['fullname']?.toString() ?? 'Unknown';
        }

        auditorName = auditorCache[auditorId]!;
      }

      reportRows.add(
        MewsReportRow(
          assessedTime: _parseDateTime(mews['assessed_time']),
          consciousness: _value(mews['consciousness']),
          temperature: _value(mews['temperature']),
          heartRate: _value(mews['heart_rate']),
          respiratoryRate: _value(mews['respiratory_rate']),
          bloodPressure: _value(mews['blood_pressure']),
          spo2: _value(mews['spo2']),
          urine: _value(mews['urine']),
          mews: _value(mews['mews']),
          cvp: _value(mews['cvp']),
          note: _value(note['text']),
          auditorName: auditorName,
        ),
      );
    }

    // Sort ascending by time.
    reportRows.sort((a, b) {
      if (a.assessedTime == null) return -1;
      if (b.assessedTime == null) return 1;
      return a.assessedTime!.compareTo(b.assessedTime!);
    });

    return PatientReportModel(
      patientId: patientId,
      fullname: _value(patient['fullname']),
      age: _value(patient['age']),
      gender: _translateGender(patient['gender']),
      bedNumber: _value(patient['bed_number']),
      hospitalNumber: _value(patient['hospital_number']),
      ward: _value(patient['ward']),
      records: reportRows,
    );
  }

  String _value(dynamic value) {
    return value?.toString() ?? '-';
  }

  String _translateGender(dynamic gender) {
    switch (gender) {
      case 'Male':
        return 'ชาย';
      case 'Female':
        return 'หญิง';
      default:
        return '-';
    }
  }

  DateTime? _parseDateTime(dynamic value) {
    if (value == null) return null;

    if (value is DateTime) return value;

    if (value is Timestamp) return value.toDate();

    return DateTime.tryParse(value.toString());
  }
}
