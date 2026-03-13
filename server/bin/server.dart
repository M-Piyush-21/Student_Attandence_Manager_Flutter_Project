import 'dart:convert';
import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;
import 'package:shelf_router/shelf_router.dart';
import 'package:mongo_dart/mongo_dart.dart';

late Db db;
late DbCollection studentsCol;
late DbCollection attendanceCol;

void main() async {
  // Connect to local MongoDB
  db = await Db.create('mongodb://localhost:27017/student_attendance');
  await db.open();
  studentsCol = db.collection('students');
  attendanceCol = db.collection('attendance');

  // Ensure indexes
  await studentsCol.createIndex(keys: {'roll_number': 1}, unique: true);
  await attendanceCol.createIndex(
    keys: {'student_id': 1, 'date': 1},
    unique: true,
  );

  final router = Router();

  // ─── Student Endpoints ────────────────────────────────────

  router.get('/api/students', (Request req) async {
    final students = await studentsCol.find(where.sortBy('roll_number')).toList();
    final result = students.map((s) {
      return {'id': s['_id'].toHexString(), 'name': s['name'], 'roll_number': s['roll_number']};
    }).toList();
    return Response.ok(jsonEncode(result), headers: _jsonHeaders);
  });

  router.post('/api/students', (Request req) async {
    final body = jsonDecode(await req.readAsString());
    try {
      await studentsCol.insertOne({
        'name': body['name'],
        'roll_number': body['roll_number'],
      });
      return Response.ok(jsonEncode({'message': 'Student added'}), headers: _jsonHeaders);
    } catch (e) {
      return Response(409,
          body: jsonEncode({'error': 'Roll number already exists'}),
          headers: _jsonHeaders);
    }
  });

  router.put('/api/students/<id>', (Request req, String id) async {
    final body = jsonDecode(await req.readAsString());
    await studentsCol.updateOne(
      where.eq('_id', ObjectId.fromHexString(id)),
      modify.set('name', body['name']).set('roll_number', body['roll_number']),
    );
    return Response.ok(jsonEncode({'message': 'Student updated'}), headers: _jsonHeaders);
  });

  router.delete('/api/students/<id>', (Request req, String id) async {
    final oid = ObjectId.fromHexString(id);
    await attendanceCol.deleteMany({'student_id': oid});
    await studentsCol.deleteOne({'_id': oid});
    return Response.ok(jsonEncode({'message': 'Student deleted'}), headers: _jsonHeaders);
  });

  // ─── Attendance Endpoints ─────────────────────────────────

  router.get('/api/attendance/<date>', (Request req, String date) async {
    final records = await attendanceCol.find(where.eq('date', date)).toList();
    final result = records.map((r) {
      return {
        'student_id': (r['student_id'] as ObjectId).toHexString(),
        'date': r['date'],
        'is_present': r['is_present'],
      };
    }).toList();
    return Response.ok(jsonEncode(result), headers: _jsonHeaders);
  });

  router.post('/api/attendance', (Request req) async {
    final List<dynamic> body = jsonDecode(await req.readAsString());
    for (final record in body) {
      final studentOid = ObjectId.fromHexString(record['student_id']);
      await attendanceCol.updateOne(
        where.eq('student_id', studentOid).eq('date', record['date']),
        modify
            .set('student_id', studentOid)
            .set('date', record['date'])
            .set('is_present', record['is_present']),
        upsert: true,
      );
    }
    return Response.ok(jsonEncode({'message': 'Attendance saved'}), headers: _jsonHeaders);
  });

  // ─── Report Endpoints ─────────────────────────────────────

  router.get('/api/reports/summary', (Request req) async {
    final fromDate = req.url.queryParameters['from'] ?? '';
    final toDate = req.url.queryParameters['to'] ?? '';

    final students = await studentsCol.find(where.sortBy('roll_number')).toList();
    List<Map<String, dynamic>> summary = [];

    for (final student in students) {
      final records = await attendanceCol.find(
        where
            .eq('student_id', student['_id'])
            .gte('date', fromDate)
            .lte('date', toDate),
      ).toList();

      final totalDays = records.length;
      final presentDays = records.where((r) => r['is_present'] == true).length;

      summary.add({
        'id': (student['_id'] as ObjectId).toHexString(),
        'name': student['name'],
        'roll_number': student['roll_number'],
        'total_days': totalDays,
        'present_days': presentDays,
      });
    }
    return Response.ok(jsonEncode(summary), headers: _jsonHeaders);
  });

  router.get('/api/reports/detailed', (Request req) async {
    final fromDate = req.url.queryParameters['from'] ?? '';
    final toDate = req.url.queryParameters['to'] ?? '';

    final records = await attendanceCol.find(
      where.gte('date', fromDate).lte('date', toDate).sortBy('date'),
    ).toList();

    List<Map<String, dynamic>> result = [];
    for (final r in records) {
      final student = await studentsCol.findOne(where.eq('_id', r['student_id']));
      if (student != null) {
        result.add({
          'name': student['name'],
          'roll_number': student['roll_number'],
          'date': r['date'],
          'is_present': r['is_present'],
        });
      }
    }
    result.sort((a, b) {
      final cmp = (a['roll_number'] as String).compareTo(b['roll_number'] as String);
      if (cmp != 0) return cmp;
      return (a['date'] as String).compareTo(b['date'] as String);
    });
    return Response.ok(jsonEncode(result), headers: _jsonHeaders);
  });

  // Add CORS middleware for Flutter web
  final handler = const Pipeline()
      .addMiddleware(_corsMiddleware())
      .addHandler(router.call);

  final server = await io.serve(handler, '0.0.0.0', 8888);
  print('Server running on http://localhost:${server.port}');
  print('Connected to MongoDB: student_attendance database');
}

const _corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
  'Access-Control-Allow-Headers': 'Content-Type, Authorization',
  'Access-Control-Max-Age': '86400',
};

Map<String, String> get _jsonHeaders => {
      'Content-Type': 'application/json',
      ..._corsHeaders,
    };

Middleware _corsMiddleware() {
  return (Handler handler) {
    return (Request request) async {
      // Handle preflight requests
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: _corsHeaders);
      }
      final response = await handler(request);
      return response.change(headers: _corsHeaders);
    };
  };
}
