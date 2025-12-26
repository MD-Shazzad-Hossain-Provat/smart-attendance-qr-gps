import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:open_file/open_file.dart';

class PdfService {
  /// Generate & save student attendance PDF
  static Future<void> generateStudentPdf({
    required String classCode,
    required BuildContext context,
  }) async {
    // ------------------------------------------------------------------
    // 🔥 DEMO STUDENT DATA (same structure as attendance_overview.dart)
    final List<Map<String, dynamic>> students = [
      {"name": "Mimi", "present": 12, "total": 16},
      {"name": "Arif", "present": 10, "total": 16},
      {"name": "Ayan", "present": 14, "total": 16},
      {"name": "Habib", "present": 15, "total": 16},
      {"name": "Mahfuz", "present": 11, "total": 16},
    ];

    // ------------------------------------------------------------------
    // 📄 Create PDF
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        margin: const pw.EdgeInsets.all(24),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                'Student Attendance Report',
                style: pw.TextStyle(
                  fontSize: 22,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(height: 8),
              pw.Text('Class Code: $classCode'),
              pw.Text(
                'Generated on: ${DateTime.now().toString().split(".").first}',
                style: const pw.TextStyle(fontSize: 10),
              ),
              pw.SizedBox(height: 20),

              // ------------------ TABLE ------------------
              pw.Table.fromTextArray(
                border: pw.TableBorder.all(width: 0.5),
                headerStyle: pw.TextStyle(
                  fontWeight: pw.FontWeight.bold,
                ),
                cellAlignment: pw.Alignment.centerLeft,
                headers: [
                  'Student Name',
                  'Present',
                  'Total Classes',
                  'Attendance %',
                ],
                data: students.map((s) {
                  final percent =
                  ((s['present'] / s['total']) * 100).toStringAsFixed(1);
                  return [
                    s['name'],
                    s['present'].toString(),
                    s['total'].toString(),
                    '$percent%',
                  ];
                }).toList(),
              ),
            ],
          );
        },
      ),
    );

    // ------------------------------------------------------------------
    // 💾 Save file to device
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/attendance_$classCode.pdf');
    await file.writeAsBytes(await pdf.save());

    // ------------------------------------------------------------------
    // 📂 Open PDF automatically
    await OpenFile.open(file.path);
  }
}
