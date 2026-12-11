import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

Widget infoBox({required String title, required String content, required Color boxColor, required BuildContext context}) {
  return Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(alignment: Alignment.centerLeft, child: Text(title, textAlign: TextAlign.left)),
        const Gap(4),
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(color: boxColor, borderRadius: BorderRadius.circular(12)),
                child: Padding(padding: const EdgeInsets.all(8.0), child: Text(content, style: const TextStyle(color: Colors.black))),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
