class AttendanceRecord {
  final String studentId;
  final String date; // stored as 'yyyy-MM-dd'
  final bool isPresent;

  AttendanceRecord({
    required this.studentId,
    required this.date,
    required this.isPresent,
  });

  Map<String, dynamic> toMap() {
    return {
      'student_id': studentId,
      'date': date,
      'is_present': isPresent,
    };
  }

  factory AttendanceRecord.fromMap(Map<String, dynamic> map) {
    return AttendanceRecord(
      studentId: map['student_id'] as String,
      date: map['date'] as String,
      isPresent: map['is_present'] as bool,
    );
  }
}
