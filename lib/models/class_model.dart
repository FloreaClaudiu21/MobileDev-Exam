class ClassModel {
  String id;
  String name;
  DateTime dateTime;
  List<String> enrolledStudents;
  bool isStarted;
  Map<String, String> attendance; // 'present' or 'absent'

  ClassModel({
    required this.id,
    required this.name,
    required this.dateTime,
    this.enrolledStudents = const [],
    this.isStarted = false,
    this.attendance = const {},
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'dateTime': dateTime.toIso8601String(),
    'enrolledStudents': enrolledStudents,
    'isStarted': isStarted,
    'attendance': attendance,
  };

  factory ClassModel.fromMap(Map<String, dynamic> map) => ClassModel(
    id: map['id'],
    name: map['name'],
    dateTime: DateTime.parse(map['dateTime']),
    enrolledStudents: List<String>.from(map['enrolledStudents'] ?? []),
    isStarted: map['isStarted'] ?? false,
    attendance: Map<String, String>.from(map['attendance'] ?? {}),
  );
}
