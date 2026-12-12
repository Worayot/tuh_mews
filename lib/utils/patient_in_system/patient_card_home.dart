import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:tuh_mews/mainpage/patient_related/patient_ind_data.dart';
import 'package:tuh_mews/models/patient.dart';
import 'package:tuh_mews/models/patient_user_link.dart';
import 'package:tuh_mews/services/logout_service.dart';
import 'package:tuh_mews/services/patient_services.dart';
import 'package:tuh_mews/utils/action_button.dart';
import 'package:tuh_mews/utils/flushbar.dart';
import 'package:tuh_mews/utils/mews_form/mews_forms.dart';
import 'package:tuh_mews/utils/patient_details.dart';
import 'package:tuh_mews/utils/patient_in_system/home_card_data.dart';
import 'package:tuh_mews/utils/toggle_icon_button.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeExpandableCards extends StatefulWidget {
  final HomeCardData data;
  final VoidCallback onPatientDataChanged;
  const HomeExpandableCards({super.key, required this.data, required this.onPatientDataChanged});

  @override
  State<HomeExpandableCards> createState() => _HomeExpandableCardsState();
}

class _HomeExpandableCardsState extends State<HomeExpandableCards> {
  bool enableToggleButton = true;
  StreamSubscription<List<String>>? _streamSubscription;
  List<String> _linkedPatient = [];
  String userId = '';
  bool isExpanded = false;

  Future<void> loadUID() async {
    final prefs = await SharedPreferences.getInstance();

    if (mounted) {
      setState(() {
        userId = prefs.getString('nurseID') ?? "N/A";
      });
    }
  }

  Future<void> _startListeningToStream() async {
    FirebaseFirestore firestore = FirebaseFirestore.instance;
    final prefs = await SharedPreferences.getInstance();
    final currentUserId = prefs.getString('nurseID');
    if (currentUserId == null) return;

    CollectionReference patientsCollection = firestore.collection('patient_user_links');

    _streamSubscription = patientsCollection
        .where('user_id', isEqualTo: currentUserId)
        .snapshots()
        .map((querySnapshot) {
          return querySnapshot.docs.map((doc) => (doc.data() as Map<String, dynamic>?)?['patient_id'] as String?).whereType<String>().toList();
        })
        .listen((linkedPatients) {
          if (!mounted) return;
          setState(() {
            _linkedPatient = linkedPatients;
          });
        });
  }

  Future<void> _initialize() async {
    await loadUID();
    await _startListeningToStream();
  }

  @override
  void dispose() {
    _streamSubscription?.cancel();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _linkedPatient = [];
    _initialize();
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    String fullname = data.fullname ?? '';
    final nameParts = fullname.split(' ');
    String name = nameParts[0];
    String surname = nameParts[1];
    String age = data.age ?? '';
    String gender = data.gender ?? '';
    String hn = data.hn ?? '';
    String bedNum = data.bedNum ?? '';
    String ward = data.ward ?? '';
    String mews = data.mews ?? '-';
    String patientId = data.patientId ?? '';

    DateTime? inspectionTime = data.inspectionTime;
    String formattedTime =
        inspectionTime != null
            ? '${inspectionTime.year}-${inspectionTime.month.toString().padLeft(2, '0')}-${inspectionTime.day.toString().padLeft(2, '0')} ${inspectionTime.hour.toString().padLeft(2, '0')}:${inspectionTime.minute.toString().padLeft(2, '0')}${'n'.tr()}'
            : '-';

    final Patient patient = Patient(age: age, bedNumber: bedNum, fullname: fullname, gender: gender, ward: ward, hospitalNumber: hn, patientId: patientId);

    String nextTimeText =
        inspectionTime == null
            ? "${"latestInspection".tr()} -"
            : "${"latestInspection".tr()} ${inspectionTime.hour.toString().padLeft(2, '0')}:${inspectionTime.minute.toString().padLeft(2, '0')}${"n".tr()}";

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              onTap: () {
                setState(() {
                  isExpanded = !isExpanded;
                });
              },
              child: AnimatedSize(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,

                child:
                    isExpanded
                        ? Container(
                          padding: EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(color: const Color(0xff98B1E8), borderRadius: BorderRadius.circular(16)),
                          child: Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 60.0),
                                child: IgnorePointer(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [Text("details".tr(), textScaler: const TextScaler.linear(1.0)), Icon(isExpanded ? Icons.expand_less : Icons.expand_more)],
                                  ),
                                ),
                              ),

                              const Gap(8),

                              PatientIndData(
                                patientId: patientId,
                                name: name,
                                surname: surname,
                                age: age,
                                gender: gender,
                                hn: hn,
                                bedNum: bedNum,
                                ward: ward,
                                mews: mews,
                                time: formattedTime,
                                callback: () async {
                                  widget.onPatientDataChanged();
                                },
                              ),
                            ],
                          ),
                        )
                        : IgnorePointer(
                          child: Container(
                            padding: const EdgeInsets.only(top: 60),
                            decoration: BoxDecoration(color: const Color(0xff98B1E8), borderRadius: BorderRadius.circular(16)),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [Text("details".tr(), textScaler: const TextScaler.linear(1.0)), Icon(Icons.expand_more)],
                            ),
                          ),
                        ),
              ),
            ),
          ),
        ),

        // Collapsed Header
        Container(
          decoration: BoxDecoration(color: const Color(0xffE0EAFF), borderRadius: BorderRadius.circular(16)),
          child: Stack(
            children: [
              Positioned(
                bottom: 0, // Adjust the vertical position
                right: 0, // Adjust the horizontal position
                child: IgnorePointer(child: Image.asset("assets/images/therapy3.png", fit: BoxFit.contain)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InkWell(
                      onTap: () {
                        if (mounted) {
                          setState(() {
                            isExpanded = !isExpanded;
                          });
                        }
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "$name $surname",
                                  textScaler: const TextScaler.linear(1.0),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    shadows: [Shadow(color: Colors.black.withValues(alpha: 0.25), offset: const Offset(0.8, 0.8), blurRadius: 1)],
                                  ),
                                ),
                                RichText(
                                  text: TextSpan(
                                    children: [
                                      TextSpan(text: "${"bedNumber".tr()} ", style: const TextStyle(fontSize: 11, color: Colors.black)),
                                      TextSpan(text: bedNum, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.black)),
                                    ],
                                  ),
                                ),
                                Text(nextTimeText, style: const TextStyle(fontSize: 11), textScaler: const TextScaler.linear(1.0)),
                              ],
                            ),
                          ),
                          ToggleIconButton(
                            enableButton: enableToggleButton,
                            addPatientFunc: () async {
                              EasyLoading.show();
                              setState(() {
                                enableToggleButton = false;
                              });
                              PatientUserLink link = PatientUserLink(patientId: patientId, userId: userId);

                              Map<int, String> status = await PatientService().takeIn(link: link);
                              int statusCode = status.keys.first;
                              String message = '$statusCode ${status.values.first}';

                              if (statusCode == 200) {
                              } else if (statusCode == 401) {
                                if (mounted) {
                                  LogoutService(navigator: Navigator.of(context)).logout();
                                  FlushbarService.showErrorMessage(context: context, message: message);
                                }
                              } else {
                                if (mounted) {
                                  FlushbarService.showErrorMessage(context: context, message: message);
                                }
                              }

                              setState(() {
                                enableToggleButton = true;
                              });
                              EasyLoading.dismiss();
                            },
                            removePatientFunc: () async {
                              EasyLoading.show();
                              setState(() {
                                enableToggleButton = false;
                              });
                              bool takeOutState = await PatientService().takeOut(userId: userId, patientId: patientId);
                              if (mounted) {
                                if (takeOutState) {
                                } else {
                                  FlushbarService.showErrorMessage(context: context, message: 'failedToRemovePatient'.tr());
                                }
                              }

                              setState(() {
                                enableToggleButton = true;
                              });
                              EasyLoading.dismiss();
                            },
                            buttonState: !_linkedPatient.contains(patientId),
                          ),
                          const Gap(8),
                          buildActionButton(
                            FontAwesomeIcons.clipboardList,
                            () {
                              showPatientDetails(context, patient);
                            },
                            Colors.white,
                            const Color(0xff3362CC),
                            buttonSize: 40,
                          ),
                          const Gap(8),
                          buildActionButton(
                            FontAwesomeIcons.calculator,
                            () {
                              showDialog(
                                context: context,
                                builder: (BuildContext context) {
                                  return MEWsForm(
                                    patientId: patientId,
                                    auditorId: userId,
                                    onPop: () async {
                                      widget.onPatientDataChanged();
                                    },
                                  );
                                },
                              );
                            },
                            Colors.white,
                            const Color(0xff3362CC),
                            buttonSize: 40,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
