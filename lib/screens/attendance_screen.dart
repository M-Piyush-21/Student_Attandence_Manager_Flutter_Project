import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../models/student.dart';
import '../models/attendance_record.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen> {
  DateTime _selectedDate = DateTime.now();
  List<Student> _students = [];
  Map<String, bool> _attendanceMap = {};
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final db = DatabaseHelper.instance;
      final students = await db.getAllStudents();
      final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
      final existing = await db.getAttendanceMapForDate(dateStr);

      setState(() {
        _students = students;
        _attendanceMap = {
          for (var s in students) s.id!: existing[s.id] ?? false,
        };
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to load data: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
      _loadData();
    }
  }

  Future<void> _saveAttendance() async {
    if (_students.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No students to mark attendance for')),
      );
      return;
    }

    setState(() => _isSaving = true);
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);

    final records = _attendanceMap.entries.map((entry) {
      return AttendanceRecord(
        studentId: entry.key,
        date: dateStr,
        isPresent: entry.value,
      );
    }).toList();

    await DatabaseHelper.instance.markAttendance(records);

    setState(() => _isSaving = false);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Attendance saved for ${DateFormat('MMM d, yyyy').format(_selectedDate)}',
          ),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context);
    }
  }

  void _markAllPresent() {
    setState(() {
      for (var key in _attendanceMap.keys) {
        _attendanceMap[key] = true;
      }
    });
  }

  void _markAllAbsent() {
    setState(() {
      for (var key in _attendanceMap.keys) {
        _attendanceMap[key] = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('EEEE, MMM d, yyyy').format(_selectedDate);
    final presentCount = _attendanceMap.values.where((v) => v).length;
    final absentCount = _attendanceMap.values.where((v) => !v).length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mark Attendance'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'all_present') _markAllPresent();
              if (value == 'all_absent') _markAllAbsent();
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'all_present',
                child: Text('Mark All Present'),
              ),
              const PopupMenuItem(
                value: 'all_absent',
                child: Text('Mark All Absent'),
              ),
            ],
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Date selector & status bar
                Container(
                  color: Theme.of(context)
                      .colorScheme
                      .surfaceContainerHighest
                      .withOpacity(0.3),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    children: [
                      InkWell(
                        onTap: _pickDate,
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_month),
                            const SizedBox(width: 8),
                            Text(
                              dateStr,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_drop_down),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _StatusChip(
                            label: 'Present: $presentCount',
                            color: Colors.green,
                          ),
                          const SizedBox(width: 8),
                          _StatusChip(
                            label: 'Absent: $absentCount',
                            color: Colors.red,
                          ),
                          const SizedBox(width: 8),
                          _StatusChip(
                            label: 'Total: ${_students.length}',
                            color: Colors.indigo,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Student list with checkboxes
                Expanded(
                  child: _students.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.people_outline,
                                  size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text(
                                'No students registered',
                                style: TextStyle(
                                  fontSize: 18,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Add students first from Manage Students',
                                style: TextStyle(color: Colors.grey[500]),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          itemCount: _students.length,
                          itemBuilder: (context, index) {
                            final student = _students[index];
                            final isPresent =
                                _attendanceMap[student.id] ?? false;

                            return Card(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 4),
                              elevation: 1,
                              child: CheckboxListTile(
                                value: isPresent,
                                onChanged: (value) {
                                  setState(() {
                                    _attendanceMap[student.id!] =
                                        value ?? false;
                                  });
                                },
                                secondary: CircleAvatar(
                                  backgroundColor: isPresent
                                      ? Colors.green.withOpacity(0.2)
                                      : Colors.red.withOpacity(0.2),
                                  child: Text(
                                    student.name[0].toUpperCase(),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: isPresent
                                          ? Colors.green
                                          : Colors.red,
                                    ),
                                  ),
                                ),
                                title: Text(
                                  student.name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600),
                                ),
                                subtitle:
                                    Text('Roll No: ${student.rollNumber}'),
                                activeColor: Colors.green,
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
      bottomNavigationBar: _students.isNotEmpty
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: FilledButton.icon(
                  onPressed: _isSaving ? null : _saveAttendance,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save),
                  label: Text(_isSaving ? 'Saving...' : 'Save Attendance'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text(
        label,
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
      backgroundColor: color.withOpacity(0.1),
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
    );
  }
}
