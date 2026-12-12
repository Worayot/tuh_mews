import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:tuh_mews/func/string_transformer.dart';
import 'package:tuh_mews/models/nursing_component.dart';
import 'package:tuh_mews/utils/mews_form/mews_forms.dart';
import 'package:tuh_mews/utils/note_editor.dart';
import 'package:tuh_mews/utils/nursing.dart';
import 'package:tuh_mews/utils/show_datetime.dart';
import 'package:timezone/timezone.dart' as tz;

class AssessTableRowWidget extends StatelessWidget {
  final Map<String, dynamic> combinedData;
  final String myUserID;
  final String patientId;
  final VoidCallback onPop;
  final List<int> relatedAlarmIds;

  const AssessTableRowWidget({super.key, required this.combinedData, required this.myUserID, required this.patientId, required this.onPop, required this.relatedAlarmIds});

  @override
  Widget build(BuildContext context) {
    // debugPrint(combinedData['formatted_time']);
    final String time = combinedData['formatted_time'].split(' ')[0];
    final fullTime = combinedData['time'];
    // final String time = combinedData['formatted_time'];
    final dynamic MEWs = combinedData['mews'];
    // final String auditorId = combinedData['auditor'];
    final bool isAssessed = combinedData['is_assessed'];
    // final String mewsID = combinedData['mews_id'];
    final String noteID = combinedData['note_id'];
    final String note = combinedData['note'];
    // final String auditorId = combinedData['auditor'];
    final Size size = MediaQuery.of(context).size;
    final double screenWidth = size.width;
    final double screenHeight = size.height;

    final formatter = DateFormat('yyyy-MM-dd HH:mm:ss');

    final parsedDate = formatter.parse(fullTime);

    final bangkokTimezone = tz.getLocation('Asia/Bangkok');

    final tz.TZDateTime parsedTime = tz.TZDateTime(bangkokTimezone, parsedDate.year, parsedDate.month, parsedDate.day, parsedDate.hour, parsedDate.minute, parsedDate.second);

    final String noMs = formatter.format(parsedTime);

    final fiveMinutesBefore = parsedTime.subtract(const Duration(minutes: 5));

    final bool isButtonEnabled = !isAssessed;

    return Padding(
      padding: const EdgeInsets.only(left: 10.0, right: 10, top: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              showDateTimeDialog(context, noMs);
            },
            child: Container(
              width: screenWidth * 0.16,
              height: screenHeight * 0.033,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    time,
                    style: TextStyle(
                      color: Colors.black,
                      // fontSize: screenWidth * 0.035,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      shadows: [
                        Shadow(
                          color: Colors.black.withValues(alpha: 0.25), // Shadow color with opacity
                          offset: const Offset(0.4, 0.4), // Horizontal and vertical offset
                          blurRadius: 0.5, // Blur radius
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          SizedBox(
            width: screenWidth * 0.26,
            height: screenHeight * 0.033,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                foregroundColor: isButtonEnabled ? const Color(0xff3362CC) : Colors.black.withValues(alpha: 0.5), // Text color
                backgroundColor: isButtonEnabled ? const Color(0xffE0EAFF) : Color(0xffF4F4F4), // Background color
                shadowColor: Colors.transparent, // Removes shadow
                side: BorderSide(
                  color: isButtonEnabled ? Color(0xff3362CC) : Colors.black.withValues(alpha: 0.5), // Border color
                  width: 1,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4), // Rounded corners
                ),
              ),
              onPressed:
                  isButtonEnabled
                      ? () {
                        final transformer = StringTransformer();

                        final firstAlarmId = transformer.generateAlarmId(patientId, parsedTime);
                        final secondAlarmId = transformer.generateAlarmId(patientId, fiveMinutesBefore);

                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return MEWsForm(patientId: patientId, noteID: noteID, onPop: onPop, relatedAlarmIds: [firstAlarmId, secondAlarmId]);
                          },
                        );
                      }
                      : () {},

              child: Text(isButtonEnabled ? "assessScore".tr() : "assessed".tr(), textAlign: TextAlign.center, style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            ),
          ),

          GestureDetector(
            onTap: () {
              final String score = MEWs.toString();
              if (score.isNotEmpty && score != "-") showNursing(context, score);
            },
            child: Container(
              width: screenWidth * 0.2,
              height: screenHeight * 0.033,
              decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(4)),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'MEWS : ',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          shadows: [Shadow(color: Colors.black.withValues(alpha: 0.25), offset: Offset(0.8, 0.8), blurRadius: 1)],
                        ),
                      ),
                      Text(
                        '$MEWs',
                        style: TextStyle(
                          color: NursingComponent.getColor(MEWs),
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          shadows: [Shadow(color: Colors.black.withValues(alpha: 0.5), offset: Offset(0.4, 0.4), blurRadius: 2)],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          SizedBox(
            width: screenWidth * 0.18,
            height: screenHeight * 0.033,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                foregroundColor: const Color(0xff3362CC), // Text color
                backgroundColor: const Color(0xffE0EAFF), // Background color
                shadowColor: Colors.transparent, // Removes shadow
                side: BorderSide(
                  color: Color(0xff3362CC), // Border color
                  width: 1, // Border width
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4), // Rounded corners
                ),
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 0),
              ),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return NoteEditor(note: note, noteID: noteID, onPop: onPop);
                  },
                );
              },
              child: Text("note".tr(), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }
}
