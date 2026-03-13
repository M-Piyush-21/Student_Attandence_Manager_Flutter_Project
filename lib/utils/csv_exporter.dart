import 'dart:convert';
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'package:csv/csv.dart';
import '../database/database_helper.dart';

class CsvExporter {
  static Future<void> generateReport({
    required String fromDate,
    required String toDate,
  }) async {
    final db = DatabaseHelper.instance;
    final data = await db.getAttendanceReport(
      fromDate: fromDate,
      toDate: toDate,
    );

    List<List<dynamic>> rows = [
      ['Roll Number', 'Name', 'Date', 'Status'],
    ];

    for (final row in data) {
      rows.add([
        row['roll_number'],
        row['name'],
        row['date'],
        row['is_present'] == true ? 'Present' : 'Absent',
      ]);
    }

    final csvData = const ListToCsvConverter().convert(rows);
    _downloadFile('attendance_report_${fromDate}_to_$toDate.csv', csvData);
  }

  static Future<void> generateSummaryReport({
    required String fromDate,
    required String toDate,
  }) async {
    final db = DatabaseHelper.instance;
    final data = await db.getClassSummary(
      fromDate: fromDate,
      toDate: toDate,
    );

    List<List<dynamic>> rows = [
      ['Roll Number', 'Name', 'Total Days', 'Present Days', 'Absent Days', 'Attendance %'],
    ];

    for (final row in data) {
      final total = row['total_days'] as int;
      final present = row['present_days'] as int;
      final absent = total - present;
      final percentage =
          total > 0 ? (present / total * 100).toStringAsFixed(1) : '0.0';

      rows.add([
        row['roll_number'],
        row['name'],
        total,
        present,
        absent,
        '$percentage%',
      ]);
    }

    final csvData = const ListToCsvConverter().convert(rows);
    _downloadFile('attendance_summary_${fromDate}_to_$toDate.csv', csvData);
  }

  /// Triggers a browser file download
  static void _downloadFile(String fileName, String content) {
    final bytes = utf8.encode(content);
    final blob = html.Blob([bytes], 'text/csv');
    final url = html.Url.createObjectUrlFromBlob(blob);
    html.AnchorElement(href: url)
      ..setAttribute('download', fileName)
      ..click();
    html.Url.revokeObjectUrl(url);
  }
}
