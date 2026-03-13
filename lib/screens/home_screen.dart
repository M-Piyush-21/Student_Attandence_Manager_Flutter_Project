import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/database_helper.dart';
import '../widgets/summary_card.dart';
import 'student_list_screen.dart';
import 'attendance_screen.dart';
import 'report_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _totalStudents = 0;
  int _presentToday = 0;
  int _absentToday = 0;
  bool _attendanceTakenToday = false;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      final db = DatabaseHelper.instance;
      final students = await db.getAllStudents();
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final attendanceMap = await db.getAttendanceMapForDate(today);

      setState(() {
        _totalStudents = students.length;
        _presentToday = attendanceMap.values.where((v) => v).length;
        _absentToday = attendanceMap.values.where((v) => !v).length;
        _attendanceTakenToday = attendanceMap.isNotEmpty;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Server connection failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final today = DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Attendance Manager'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboardData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date header
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.calendar_today,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          today,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Theme.of(context)
                                .colorScheme
                                .onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Summary cards
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.3,
                children: [
                  SummaryCard(
                    title: 'Total Students',
                    value: '$_totalStudents',
                    icon: Icons.people,
                    color: Colors.indigo,
                  ),
                  SummaryCard(
                    title: 'Present Today',
                    value: '$_presentToday',
                    icon: Icons.check_circle,
                    color: Colors.green,
                  ),
                  SummaryCard(
                    title: 'Absent Today',
                    value: '$_absentToday',
                    icon: Icons.cancel,
                    color: Colors.red,
                  ),
                  SummaryCard(
                    title: 'Attendance Rate',
                    value: _totalStudents > 0 && _attendanceTakenToday
                        ? '${(_presentToday / (_presentToday + _absentToday) * 100).toStringAsFixed(0)}%'
                        : 'N/A',
                    icon: Icons.bar_chart,
                    color: Colors.orange,
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Quick actions
              Text(
                'Quick Actions',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),

              _ActionButton(
                icon: Icons.how_to_reg,
                label: 'Mark Attendance',
                subtitle: _attendanceTakenToday
                    ? 'Already taken today – tap to update'
                    : 'Take today\'s attendance',
                color: Colors.green,
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AttendanceScreen(),
                    ),
                  );
                  _loadDashboardData();
                },
              ),
              const SizedBox(height: 8),

              _ActionButton(
                icon: Icons.people_alt,
                label: 'Manage Students',
                subtitle: '$_totalStudents students registered',
                color: Colors.indigo,
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const StudentListScreen(),
                    ),
                  );
                  _loadDashboardData();
                },
              ),
              const SizedBox(height: 8),

              _ActionButton(
                icon: Icons.assessment,
                label: 'View Reports',
                subtitle: 'Generate & export attendance reports',
                color: Colors.orange,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ReportScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
