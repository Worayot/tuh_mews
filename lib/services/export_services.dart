import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:tuh_mews/models/patient_report_model.dart';
import 'package:tuh_mews/services/report/report_repo.dart';
import 'package:tuh_mews/services/report/report_services.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:flutter/foundation.dart';
import 'dart:typed_data';

class ExportServices {
  Future<Map<int, String>> exportClientSide(List<String> patientIds, {bool Function()? onCheckCancel}) async {
    try {
      final reports = <PatientReportModel>[];

      for (final patientId in patientIds) {
        if (onCheckCancel?.call() ?? false) {
          return {499: 'Canceled'};
        }

        // Use your ReportService from the previous implementation.
        final report = await ReportService(ReportRepository(FirebaseFirestore.instance)).generatePatientReport(patientId);

        if (onCheckCancel?.call() ?? false) {
          return {499: 'Canceled'};
        }

        if (report != null) {
          reports.add(report);
        }
      }

      if (reports.isEmpty) {
        return {404: 'No report data found'};
      }

      if (onCheckCancel?.call() ?? false) {
        return {499: 'Canceled'};
      }

      try {
        final file = await exportReportsWithClientSide(reports);
        return {200: file.path};
      } catch (e) {
        if (e.toString().contains('USER_CANCELED')) {
          return {499: 'User canceled the save dialog'};
        }

        return {500: 'Internal Server Error: $e'};
      }
    } catch (e) {
      return {500: 'Internal Server Error: $e'};
    }
  }

  Future<File> exportReportsWithClientSide(List<PatientReportModel> reports) async {
    final excel = Excel.createExcel();

    final usedNames = <String>{};

    for (int i = 0; i < reports.length; i++) {
      final report = reports[i];
      final sheetName = _uniqueSheetName(report.fullname, usedNames);

      if (i == 0) {
        excel.rename('Sheet1', sheetName);
      }

      final sheet = excel[sheetName];

      _buildPatientSheet(sheet, report);
      _decorateSheet(sheet);
    }

    final bytes = excel.save();

    if (bytes == null) {
      throw Exception('Failed to generate Excel file');
    }

    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());

    final fileName = 'patient_report_$timestamp.xlsx';

    if (Platform.isAndroid) {
      final savedPath = await FlutterFileDialog.saveFile(params: SaveFileDialogParams(data: Uint8List.fromList(bytes), fileName: fileName));

      if (savedPath == null) {
        throw Exception('USER_CANCELED');
      }

      return File(savedPath);
    }

    final directory = await getTemporaryDirectory();

    final file = File('${directory.path}/$fileName');

    await file.writeAsBytes(bytes, flush: true);

    return file;
  }

  void _buildPatientSheet(Sheet sheet, PatientReportModel report) {
    final boldStyle = CellStyle(bold: true, fontSize: 11);

    // Patient information
    _appendRow(sheet, ['ชื่อ-นามสกุล', report.fullname]);

    _appendRow(sheet, ['อายุ', report.age, 'เพศ', report.gender]);

    _appendRow(sheet, ['หมายเลขเตียง', report.bedNumber]);

    _appendRow(sheet, ['หมายเลขโรงพยาบาล', report.hospitalNumber]);

    _appendRow(sheet, ['หอผู้ป่วย', report.ward]);

    sheet.appendRow([TextCellValue('')]);

    // Table headers
    final headers = ['วันเวลา', 'C', 'T', 'P', 'R', 'BP', 'O2 Sat', 'Urine', 'Total Score (MEWS)', 'CVP', 'หมายเหตุ', 'แก้ไขโดย'];

    sheet.appendRow(headers.map((value) => TextCellValue(value)).toList());

    for (var col = 0; col < headers.length; col++) {
      sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: 6)).cellStyle = boldStyle;
    }

    // MEWS records
    for (final record in report.records) {
      sheet.appendRow([
        TextCellValue(record.time == null ? '-' : DateFormat('dd/MM/yyyy HH:mm').format(record.time!)),
        TextCellValue(record.consciousness),
        TextCellValue(record.temperature),
        TextCellValue(record.heartRate),
        TextCellValue(record.respiratoryRate),
        TextCellValue(record.bloodPressure),
        TextCellValue(record.spo2),
        TextCellValue(record.urine),
        TextCellValue(record.mews),
        TextCellValue(record.cvp),
        TextCellValue(record.note),
        TextCellValue(record.auditorName),
      ]);
    }

    // Column widths
    sheet.setColumnWidth(0, 20);
    sheet.setColumnWidth(1, 10);
    sheet.setColumnWidth(2, 10);
    sheet.setColumnWidth(3, 10);
    sheet.setColumnWidth(4, 10);
    sheet.setColumnWidth(5, 15);
    sheet.setColumnWidth(6, 12);
    sheet.setColumnWidth(7, 12);
    sheet.setColumnWidth(8, 22);
    sheet.setColumnWidth(9, 12);
    sheet.setColumnWidth(10, 30);
    sheet.setColumnWidth(11, 20);
  }

  void _appendRow(Sheet sheet, List<String> values) {
    sheet.appendRow(values.map((value) => TextCellValue(value)).toList());
  }

  String _uniqueSheetName(String name, Set<String> usedNames) {
    // Excel sheet names cannot contain these characters.
    var sanitized = name.replaceAll(RegExp(r'[\[\]:*?/\\]'), '_');

    sanitized = sanitized.trim();

    if (sanitized.isEmpty) {
      sanitized = 'Patient';
    }

    if (sanitized.length > 31) {
      sanitized = sanitized.substring(0, 31);
    }

    var result = sanitized;
    var counter = 1;

    while (usedNames.contains(result.toLowerCase())) {
      final suffix = '_$counter';
      result = '${sanitized.substring(0, (31 - suffix.length).clamp(0, sanitized.length))}$suffix';

      counter++;
    }

    usedNames.add(result.toLowerCase());

    return result;
  }

  Future<void> shareExcel(File file) async {
    await SharePlus.instance.share(ShareParams(files: [XFile(file.path)], subject: 'Patient MEWS Report'));
  }

  void _decorateSheet(Sheet sheet) {
    final thinBorder = Border(borderStyle: BorderStyle.Thin, borderColorHex: ExcelColor.black);

    for (int row = 6; row < sheet.maxRows; row++) {
      for (int col = 0; col < 12; col++) {
        final cell = sheet.cell(CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row));

        cell.cellStyle = CellStyle(topBorder: thinBorder, bottomBorder: thinBorder, leftBorder: thinBorder, rightBorder: thinBorder);
      }
    }
  }
}
