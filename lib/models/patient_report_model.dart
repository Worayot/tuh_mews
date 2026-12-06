class PatientReportModel {
  final String patientId;
  final String fullname;
  final String age;
  final String gender;
  final String bedNumber;
  final String hospitalNumber;
  final String ward;

  final List<MewsReportRow> records;

  PatientReportModel({
    required this.patientId,
    required this.fullname,
    required this.age,
    required this.gender,
    required this.bedNumber,
    required this.hospitalNumber,
    required this.ward,
    required this.records,
  });
}

class MewsReportRow {
  final DateTime? assessedTime;
  final String consciousness;
  final String temperature;
  final String heartRate;
  final String respiratoryRate;
  final String bloodPressure;
  final String spo2;
  final String urine;
  final String mews;
  final String cvp;
  final String note;
  final String auditorName;

  MewsReportRow({
    this.assessedTime,
    required this.consciousness,
    required this.temperature,
    required this.heartRate,
    required this.respiratoryRate,
    required this.bloodPressure,
    required this.spo2,
    required this.urine,
    required this.mews,
    required this.cvp,
    required this.note,
    required this.auditorName,
  });
}
