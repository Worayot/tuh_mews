import 'package:tuh_mews/models/patient_id_name.dart';

class MewsFormState {
  final PatientIdName? selectedPatient;
  final bool isCalculating;

  const MewsFormState({this.selectedPatient, this.isCalculating = false});

  MewsFormState copyWith({PatientIdName? selectedPatient, bool? isCalulating}) {
    return MewsFormState(selectedPatient: selectedPatient, isCalculating: isCalculating);
  }
}
