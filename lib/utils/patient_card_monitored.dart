import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:tuh_mews/models/monitored_patient/card_model.dart';
import 'package:tuh_mews/models/nursing_component.dart';
import 'package:tuh_mews/services/timer_service.dart';
import 'package:tuh_mews/utils/action_button.dart';
import 'package:tuh_mews/utils/circle_with_num.dart';
import 'package:tuh_mews/utils/assess_table_row.dart';
import 'package:tuh_mews/utils/mews_form/mews_forms.dart';
import 'package:tuh_mews/utils/time_manager.dart';
import 'package:timezone/timezone.dart' as tz;

class MonitoredPatientCard extends StatefulWidget {
  final PatientModel patient;
  final VoidCallback onPop;

  const MonitoredPatientCard({super.key, required this.patient, required this.onPop});

  @override
  State<MonitoredPatientCard> createState() => _MonitoredPatientCardState();
}

class _MonitoredPatientCardState extends State<MonitoredPatientCard> {
  String _latestTimeText = "";

  // Data Containers
  List<Map<String, dynamic>> _allProcessedRows = [];
  Map<String, List<Map<String, dynamic>>> _groupedRows = {};

  DateTime? _nearestFutureTime;
  bool isExpanded = false;

  @override
  void initState() {
    super.initState();

    _processInspectionData();

    timerService.currentTime.addListener(_onTimerTick);
  }

  void _onTimerTick() {
    if (_nearestFutureTime == null) return;

    final now = timerService.currentTime.value;

    if (!_nearestFutureTime!.isAfter(now)) {
      setState(() {
        _processInspectionData();
      });
    }
  }

  String _getCountdownText(DateTime now) {
    if (_nearestFutureTime == null) return '';

    final difference = _nearestFutureTime!.toUtc().difference(now);

    if (difference.isNegative || difference.inSeconds == 0) {
      return '';
    }

    final days = difference.inDays;
    final hours = difference.inHours % 24;
    final minutes = difference.inMinutes % 60;
    final seconds = difference.inSeconds % 60;

    return ' (${days > 0 ? '$days days ' : ''}'
        '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')})';
  }

  @override
  void didUpdateWidget(covariant MonitoredPatientCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.patient != widget.patient) {
      _processInspectionData();
    }
  }

  @override
  void dispose() {
    timerService.currentTime.removeListener(_onTimerTick);
    super.dispose();
  }

  void _processInspectionData() {
    final notes = [...widget.patient.inspectionNotes];
    notes.sort((a, b) => b.time.compareTo(a.time));

    final bangkokTimezone = tz.getLocation('Asia/Bangkok');

    _allProcessedRows =
        notes.map((noteModel) {
          DateTime dateTimeUtc = noteModel.time.toUtc();
          var localDateTime = tz.TZDateTime.from(dateTimeUtc, bangkokTimezone);

          String formattedTime = DateFormat('HH.mm').format(localDateTime);
          String timeFull = DateFormat('yyyy-MM-dd HH:mm:ss').format(localDateTime);

          String dateKey = DateFormat('yyyy-MM-dd').format(localDateTime);

          return {
            "formatted_time": '$formattedTime${'n'.tr()}',
            "mews": noteModel.mewsScore,
            "is_assessed": noteModel.isAssessed,
            "mews_id": noteModel.mewsId,
            "note_id": noteModel.noteId,
            "note": noteModel.noteText,
            "auditor": noteModel.auditor,
            "time": timeFull,
            "local_date_time": localDateTime,
            "date_key": dateKey,
          };
        }).toList();

    _groupedRows = {};
    for (var row in _allProcessedRows) {
      String key = row['date_key'];
      if (!_groupedRows.containsKey(key)) {
        _groupedRows[key] = [];
      }
      _groupedRows[key]!.add(row);
    }

    final nowLocal = tz.TZDateTime.from(timerService.currentTime.value, bangkokTimezone);

    List<DateTime> futureTimes = _allProcessedRows.map((item) => item['local_date_time'] as DateTime).where((t) => t.isAfter(nowLocal)).toList();

    futureTimes.sort((a, b) => a.compareTo(b));

    _nearestFutureTime = futureTimes.isNotEmpty ? futureTimes.first : null;

    _latestTimeText = _nearestFutureTime != null ? '${DateFormat('HH.mm.ss').format(_nearestFutureTime!)}${'n'.tr()}' : '-';
  }

  @override
  Widget build(BuildContext context) {
    // Access data directly from the Model
    String patientId = widget.patient.patientId;
    String myUserID = widget.patient.userId;
    String fullname = widget.patient.fullname;

    Size size = MediaQuery.of(context).size;

    // Logic to find latest score
    List<String> scores = _allProcessedRows.map((item) => item["mews"].toString()).toList();
    int latestIndex = scores.indexWhere((score) => int.tryParse(score) != null);
    String latestMews = latestIndex != -1 ? scores[latestIndex] : "-";

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Stack(
        children: [
          Positioned(
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  onTap: () => setState(() => isExpanded = !isExpanded),
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    curve: Curves.easeInOut,
                    child:
                        isExpanded
                            ? Container(
                              padding: const EdgeInsets.only(top: 80),
                              decoration: BoxDecoration(color: const Color(0xff98B1E8), borderRadius: BorderRadius.circular(16)),
                              child: Column(
                                children: [
                                  IgnorePointer(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [Text("details".tr(), textScaler: const TextScaler.linear(1.0)), Icon(isExpanded ? Icons.expand_less : Icons.expand_more)],
                                    ),
                                  ),
                                  SingleChildScrollView(
                                    physics: const NeverScrollableScrollPhysics(),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (isExpanded)
                                          ..._groupedRows.entries.map((entry) {
                                            String dateHeader = entry.key;
                                            List<Map<String, dynamic>> rows = entry.value;

                                            return Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                // --- DATE SECTION HEADER ---
                                                Padding(
                                                  padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 4.0),
                                                  child: Row(
                                                    children: [
                                                      Text(
                                                        dateHeader,
                                                        textScaler: const TextScaler.linear(1.0),
                                                        style: TextStyle(
                                                          color: Colors.white,
                                                          fontWeight: FontWeight.bold,
                                                          fontSize: 14,
                                                          shadows: [Shadow(color: Colors.black.withValues(alpha: 0.2), offset: const Offset(0.5, 0.5), blurRadius: 1)],
                                                        ),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Expanded(child: Divider(color: Colors.white, thickness: 1, height: 1)),
                                                    ],
                                                  ),
                                                ),

                                                // --- ROWS FOR THIS DATE ---
                                                ...rows.map((row) {
                                                  return AssessTableRowWidget(
                                                    combinedData: row,
                                                    myUserID: myUserID,
                                                    patientId: patientId,
                                                    onPop: widget.onPop,
                                                    relatedAlarmIds: [],
                                                  );
                                                }),
                                                const SizedBox(height: 8), // Gap between groups
                                              ],
                                            );
                                          }),
                                        const SizedBox(height: 10),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            )
                            : IgnorePointer(
                              child: Container(
                                padding: const EdgeInsets.only(top: 80),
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
          ),

          // Header Layer (Always Visible)
          Container(
            decoration: BoxDecoration(color: const Color(0xffE0EAFF), borderRadius: BorderRadius.circular(16)),
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                InkWell(
                  onTap: () => setState(() => isExpanded = !isExpanded),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(padding: const EdgeInsets.only(left: 4.0, right: 12), child: CircleWithNumber(number: latestMews, color: NursingComponent.getColor(latestMews))),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(fullname, textScaler: const TextScaler.linear(1.0), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                            Text("nextInspectionTime".tr(), textScaler: const TextScaler.linear(1.0), style: TextStyle(fontSize: 16)),
                            const Gap(2),
                            ValueListenableBuilder<DateTime>(
                              valueListenable: timerService.currentTime,
                              builder: (context, now, child) {
                                final countdown = _getCountdownText(now);

                                return Text.rich(
                                  textScaler: const TextScaler.linear(1.0),
                                  TextSpan(
                                    style: const TextStyle(fontSize: 16),
                                    children: [TextSpan(text: _latestTimeText), TextSpan(text: countdown, style: TextStyle(fontSize: 14, color: Colors.grey[600]))],
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      // Action Buttons
                      buildActionButton(
                        FontAwesomeIcons.solidClock,
                        () {
                          showTimeManager(
                            context: context,
                            screenWidth: size.width,
                            screenHeight: size.height,
                            auditorId: myUserID,
                            patientId: patientId,
                            onPop: widget.onPop,
                            patientName: fullname,
                            previousMews: latestMews,
                            onAlarmsScheduled: (i) {},
                          );
                        },
                        Colors.white,
                        const Color(0xff3362CC),
                      ),
                      const Gap(8),
                      buildActionButton(
                        FontAwesomeIcons.calculator,
                        () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return MEWsForm(patientId: patientId, auditorId: myUserID, onPop: widget.onPop);
                            },
                          );
                        },
                        Colors.white,
                        const Color(0xff3362CC),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
