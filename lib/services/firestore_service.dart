import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/class_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<ClassModel>> getClassesStream() {
    return _db.collection('classes').snapshots().map(
            (snapshot) => snapshot.docs.map((doc) => ClassModel.fromMap(doc.data())).toList());
  }

  Future<void> addClass(ClassModel cls) async {
    await _db.collection('classes').doc(cls.id).set(cls.toMap());
  }

  Future<void> startClass(String classId) async {
    await _db.collection('classes').doc(classId).update({'isStarted': true});
  }

  Future<void> markAttendance(String classId, String studentId, bool present) async {
    final status = present ? 'present' : 'absent';
    final docRef = _db.collection('classes').doc(classId);
    await docRef.update({
      'attendance.$studentId': status,
    });
  }

  Future<Map<String, String>> getClassAttendance(String classId) async {
    final doc = await _db.collection('classes').doc(classId).get();
    final cls = ClassModel.fromMap(doc.data()!);
    return cls.attendance;
  }

  Future<void> enrollStudent(String classId, String studentId) async {
    final classRef = _db.collection('classes').doc(classId);

    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(classRef);

      if (!snapshot.exists) throw Exception("Clasa nu există");

      List<dynamic> enrolledStudents = snapshot.get('enrolledStudents') ?? [];

      if (!enrolledStudents.contains(studentId)) {
        enrolledStudents.add(studentId);
        transaction.update(classRef, {'enrolledStudents': enrolledStudents});
      }
    });
  }

}