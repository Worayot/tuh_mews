import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:tuh_mews/utils/edit_patient_form.dart';
import 'package:tuh_mews/utils/info_box.dart';

class PatientIndData extends StatefulWidget {
  final String patientId;
  final String name;
  final String surname;
  final String age;
  final String gender;
  final String hn;
  final String bedNum;
  final String ward;
  final String mews;
  final String time;
  final VoidCallback callback;

  const PatientIndData({
    super.key,
    required this.name,
    required this.surname,
    required this.patientId,
    required this.age,
    required this.gender,
    required this.hn,
    required this.bedNum,
    required this.ward,
    required this.time,
    required this.mews,
    required this.callback,
  });

  @override
  State<PatientIndData> createState() => _PatientIndDataState();
}

class _PatientIndDataState extends State<PatientIndData> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final patientId = widget.patientId;
    final name = widget.name;
    final surname = widget.surname;
    final age = widget.age;
    final gender = widget.gender;
    final hn = widget.hn;
    final bedNum = widget.bedNum;
    final ward = widget.ward;
    final time = widget.time;
    final mews = widget.mews;

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            infoBox(title: "age".tr(), content: age, boxColor: Colors.white, context: context),
            const Gap(16),
            infoBox(title: "gender".tr(), content: gender.tr(), boxColor: Colors.white, context: context),
          ],
        ),
        const Gap(4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            infoBox(title: "hn".tr(), content: hn, boxColor: Colors.white, context: context),
            const Gap(16),
            infoBox(title: "bedNumber".tr(), content: bedNum, boxColor: Colors.white, context: context),
          ],
        ),
        const Gap(4),
        Row(
          children: [
            infoBox(title: "ward".tr(), content: ward, boxColor: Colors.white, context: context),
            const Gap(16),
            infoBox(title: "latestMEWs".tr(), content: mews, boxColor: Colors.white, context: context),
          ],
        ),
        const Gap(4),
        Row(
          children: [
            infoBox(title: "latestInspection".tr(), content: time, boxColor: Colors.white, context: context),
            const Gap(16),
            buldEditButton(patientId: patientId, name: name, surname: surname, age: age, gender: gender, hn: hn, bedNum: bedNum, ward: ward),
          ],
        ),
        const Gap(16),
      ],
    );
  }

  Widget buldEditButton({
    required String patientId,
    required String name,
    required String surname,
    required String age,
    required String gender,
    required String hn,
    required String bedNum,
    required String ward,
  }) {
    return GestureDetector(
      onTap: () {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return EditPatientForm(patientId: patientId, name: name, surname: surname, age: age, gender: gender, hn: hn, bedNum: bedNum, ward: ward, callback: widget.callback);
          },
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(top: 24.0),
        child: Container(
          height: 40,
          decoration: BoxDecoration(color: Color(0xff3362CC), borderRadius: BorderRadius.circular(16)),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          child: Row(
            mainAxisSize: MainAxisSize.max,
            children: [
              Text("edit".tr(), style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
              const Gap(16),
              FaIcon(FontAwesomeIcons.pencil, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}
