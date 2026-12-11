class PatientUserLink {
  final String patientId;
  final String userId;

  PatientUserLink({required this.patientId, required this.userId});

  factory PatientUserLink.fromJson(Map<String, dynamic> json) {
    return PatientUserLink(patientId: json['patient_id'], userId: json['user_id']);
  }

  Map<String, dynamic> toJson() {
    return {'patient_id': patientId, 'user_id': userId};
  }
}
