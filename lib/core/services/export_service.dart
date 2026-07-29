import 'dart:io';
import 'package:flutter/services.dart';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/lab.dart';
import '../models/device.dart';
import '../models/maintenance_log.dart';

class ExportService {
  Future<void> exportLabExcel(Lab lab, List<Device> devices) async {
    var excel = Excel.createExcel();
    Sheet sheetObject = excel['Sheet1'];

    final rightAlignedStyle = CellStyle(horizontalAlign: HorizontalAlign.Right);

    // Title Row
    sheetObject.appendRow([
      TextCellValue('المختبر: ${lab.name}'),
    ]);
    sheetObject.merge(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0), CellIndex.indexByColumnRow(columnIndex: 7, rowIndex: 0));
    sheetObject.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0)).cellStyle = rightAlignedStyle;

    // Headers
    sheetObject.appendRow([
      TextCellValue('اسم الجهاز'),
      TextCellValue('النوع'),
      TextCellValue('العدد'),
      TextCellValue('تاريخ الإنشاء'),
      TextCellValue('موعد الصيانة القادم'),
      TextCellValue('سعر المواد'),
      TextCellValue('رقم الهاتف'),
      TextCellValue('ملاحظات'),
    ].reversed.toList());

    // Data
    for (var device in devices) {
      sheetObject.appendRow([
        TextCellValue(device.name),
        TextCellValue(device.type),
        IntCellValue(device.quantity),
        TextCellValue(device.creationDate.toLocal().toString().split(' ')[0]),
        TextCellValue(device.nextMaintenanceDate.toLocal().toString().split(' ')[0]),
        DoubleCellValue(device.materialCost),
        TextCellValue(device.phoneNumber),
        TextCellValue(device.notes ?? ''),
      ].reversed.toList());
    }

    // Apply alignment
    for (var i = 0; i < sheetObject.maxRows; i++) {
      for (var j = 0; j < sheetObject.maxColumns; j++) {
        var cell = sheetObject.cell(CellIndex.indexByColumnRow(columnIndex: j, rowIndex: i));
        cell.cellStyle = rightAlignedStyle;
      }
    }

    final fileBytes = excel.save();
    if (fileBytes != null) {
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/lab_${lab.name.replaceAll(' ', '_')}_export.xlsx');
      await file.writeAsBytes(fileBytes);
      // ignore: deprecated_member_use
      await Share.shareXFiles([XFile(file.path)], text: 'جرد مختبر: ${lab.name}');
    }
  }

  Future<void> exportLogsExcel(Device device, List<MaintenanceLog> logs, String labName) async {
    var excel = Excel.createExcel();
    Sheet sheetObject = excel['Sheet1'];

    final rightAlignedStyle = CellStyle(horizontalAlign: HorizontalAlign.Right);

    // Title Row
    sheetObject.appendRow([
      TextCellValue('المختبر: $labName - الجهاز: ${device.name}'),
    ]);
    sheetObject.merge(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0), CellIndex.indexByColumnRow(columnIndex: 2, rowIndex: 0));
    sheetObject.cell(CellIndex.indexByColumnRow(columnIndex: 0, rowIndex: 0)).cellStyle = rightAlignedStyle;

    // Headers
    sheetObject.appendRow([
      TextCellValue('تاريخ الصيانة'),
      TextCellValue('العطل'),
      TextCellValue('الحل'),
    ].reversed.toList());

    // Data
    for (var log in logs) {
      sheetObject.appendRow([
        TextCellValue(log.maintenanceDate.toLocal().toString().split(' ')[0]),
        TextCellValue(log.fault),
        TextCellValue(log.solution),
      ].reversed.toList());
    }

    // Apply alignment
    for (var i = 0; i < sheetObject.maxRows; i++) {
      for (var j = 0; j < sheetObject.maxColumns; j++) {
        var cell = sheetObject.cell(CellIndex.indexByColumnRow(columnIndex: j, rowIndex: i));
        cell.cellStyle = rightAlignedStyle;
      }
    }

    final fileBytes = excel.save();
    if (fileBytes != null) {
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/${labName.replaceAll(' ', '_')}_${device.name.replaceAll(' ', '_')}_logs.xlsx');
      await file.writeAsBytes(fileBytes);
      // ignore: deprecated_member_use
      await Share.shareXFiles([XFile(file.path)], text: 'سجل صيانة: ${device.name}');
    }
  }

  Future<pw.Font> _getAmiriFont() async {
    final fontData = await rootBundle.load('assets/fonts/Amiri-Regular.ttf');
    return pw.Font.ttf(fontData);
  }

  Future<void> exportLabPdf(Lab lab, List<Device> devices) async {
    final pdf = pw.Document();
    final font = await _getAmiriFont();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: font),
        textDirection: pw.TextDirection.rtl,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Container(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                'جرد مختبر: ${lab.name}',
                style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, font: font),
                textDirection: pw.TextDirection.rtl,
                textAlign: pw.TextAlign.right,
              ),
            ),
          ),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            context: context,
            border: pw.TableBorder.all(),
            headerAlignment: pw.Alignment.center,
            cellAlignment: pw.Alignment.center,
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: font),
            cellStyle: pw.TextStyle(font: font),
            headers: [
              'اسم الجهاز',
              'النوع',
              'العدد',
              'تاريخ الإنشاء',
              'موعد الصيانة',
              'السعر',
            ].reversed.toList(),
            data: devices.map((device) => [
              device.name,
              device.type,
              device.quantity.toString(),
              device.creationDate.toLocal().toString().split(' ')[0],
              device.nextMaintenanceDate.toLocal().toString().split(' ')[0],
              device.materialCost.toString(),
            ].reversed.toList()).toList(),
          ),
        ],
      ),
    );

    final fileBytes = await pdf.save();
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/lab_${lab.name.replaceAll(' ', '_')}_export.pdf');
    await file.writeAsBytes(fileBytes);
    // ignore: deprecated_member_use
    await Share.shareXFiles([XFile(file.path)], text: 'جرد مختبر: ${lab.name}');
  }

  Future<void> exportLogsPdf(Device device, List<MaintenanceLog> logs, String labName) async {
    final pdf = pw.Document();
    final font = await _getAmiriFont();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        theme: pw.ThemeData.withFont(base: font),
        textDirection: pw.TextDirection.rtl,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Container(
              alignment: pw.Alignment.centerRight,
              child: pw.Text(
                'المختبر: $labName - الجهاز: ${device.name}',
                style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, font: font),
                textDirection: pw.TextDirection.rtl,
                textAlign: pw.TextAlign.right,
              ),
            ),
          ),
          pw.SizedBox(height: 20),
          pw.TableHelper.fromTextArray(
            context: context,
            border: pw.TableBorder.all(),
            headerAlignment: pw.Alignment.center,
            cellAlignment: pw.Alignment.center,
            headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, font: font),
            cellStyle: pw.TextStyle(font: font),
            headers: [
              'تاريخ الصيانة',
              'العطل',
              'الحل',
            ].reversed.toList(),
            data: logs.map((log) => [
              log.maintenanceDate.toLocal().toString().split(' ')[0],
              log.fault,
              log.solution,
            ].reversed.toList()).toList(),
          ),
        ],
      ),
    );

    final fileBytes = await pdf.save();
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/${labName.replaceAll(' ', '_')}_${device.name.replaceAll(' ', '_')}_logs.pdf');
    await file.writeAsBytes(fileBytes);
    // ignore: deprecated_member_use
    await Share.shareXFiles([XFile(file.path)], text: 'سجل صيانة: ${device.name}');
  }
}
