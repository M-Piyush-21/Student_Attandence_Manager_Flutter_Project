import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/student.dart';
import '../models/attendance_record.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static const String _baseUrl = 'http://localhost:8888/api';

  DatabaseHelper._init();

  // ─── Student CRUD ───────────────────────────────────────────

  Future<void> insertStudent(Student student) async {
    final response = await http.post(
      Uri.parse('$_baseUrl/students'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(student.toMap()),
    );
    if (response.statusCode == 409) {
      throw Exception('Roll number already exists');
    }
  }

  Future<List<Student>> getAllStudents() async {
    final response = await http.get(Uri.parse('$_baseUrl/students'));
    final List<dynamic> data = jsonDecode(response.body);
    return data.map((map) => Student.fromMap(map)).toList();
  }

  Future<void> updateStudent(Student student) async {
    await http.put(
      Uri.parse('$_baseUrl/students/${student.id}'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(student.toMap()),
    );
  }

  Future<void> deleteStudent(String id) async {
    await http.delete(Uri.parse('$_baseUrl/students/$id'));
  }

  // ─── Attendance Operations ──────────────────────────────────

  Future<void> markAttendance(List<AttendanceRecord> records) async {
    await http.post(
      Uri.parse('$_baseUrl/attendance'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(records.map((r) => r.toMap()).toList()),
    );
  }

  Future<Map<String, bool>> getAttendanceMapForDate(String date) async {
    final response = await http.get(Uri.parse('$_baseUrl/attendance/$date'));
    final List<dynamic> data = jsonDecode(response.body);
    return {
      for (var r in data) r['student_id'] as String: r['is_present'] as bool,
    };
  }

  // ─── Report Operations ─────────────────────────────────────

  Future<List<Map<String, dynamic>>> getAttendanceReport({
    required String fromDate,
    required String toDate,
  }) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/reports/detailed?from=$fromDate&to=$toDate'),
    );
    final List<dynamic> data = jsonDecode(response.body);
    return data.cast<Map<String, dynamic>>();
  }

  Future<List<Map<String, dynamic>>> getClassSummary({
    required String fromDate,
    required String toDate,
  }) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/reports/summary?from=$fromDate&to=$toDate'),
    );
    final List<dynamic> data = jsonDecode(response.body);
    return data.cast<Map<String, dynamic>>();
  }
}
