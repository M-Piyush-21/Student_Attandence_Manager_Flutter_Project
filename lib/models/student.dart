class Student {
  final String? id;
  final String name;
  final String rollNumber;

  Student({
    this.id,
    required this.name,
    required this.rollNumber,
  });

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'roll_number': rollNumber,
    };
  }

  factory Student.fromMap(Map<String, dynamic> map) {
    return Student(
      id: map['id'] as String?,
      name: map['name'] as String,
      rollNumber: map['roll_number'] as String,
    );
  }
}
