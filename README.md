Attendance Management App

A Flutter application for managing classes, student enrollments, and attendance using Firebase Authentication and Firestore.

📌 Features
General

Firebase authentication with email & password.

Role-based dashboard (Teacher / Student).

Modern UI with gradients, cards, and animations.

Logout functionality.

Teacher

Add Class: Create new classes with name and date/time.

Start Class: Mark a class as started.

Confirm Student Enrollment: View students enrolled in each class.

Mark Attendance: Mark students as present or absent.

View Attendance Report: See attendance summary for each class.

Logout.

Student

View Available Classes: List of all classes.

Enroll in Class: Join a class if not already enrolled.

View Enrollment Status: Check if already enrolled.

Logout.

📂 Project Structure
lib/
├── main.dart                 # App entry point
├── models/
│   └── class_model.dart      # Data model for Class
├── services/
│   ├── auth_service.dart     # Handles Firebase authentication
│   └── firestore_service.dart # CRUD operations for Firestore
├── screens/
│   ├── login_screen.dart     # Login & Registration UI
│   ├── teacher_dashboard.dart # Teacher features & UI
│   └── student_dashboard.dart # Student features & UI

🔹 How Code Works
1. class_model.dart

Represents a class in the app.

class ClassModel {
  final String id;
  final String name;
  final DateTime dateTime;
  final List<String> enrolledStudents;
  final Map<String, String> attendance;
  final bool isStarted;

  ClassModel({
    required this.id,
    required this.name,
    required this.dateTime,
    this.enrolledStudents = const [],
    this.attendance = const {},
    this.isStarted = false,
  });

  factory ClassModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ClassModel(
      id: data['id'],
      name: data['name'],
      dateTime: (data['dateTime'] as Timestamp).toDate(),
      enrolledStudents: List<String>.from(data['enrolledStudents'] ?? []),
      attendance: Map<String, String>.from(data['attendance'] ?? {}),
      isStarted: data['isStarted'] ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'dateTime': dateTime,
    'enrolledStudents': enrolledStudents,
    'attendance': attendance,
    'isStarted': isStarted,
  };
}

2. auth_service.dart

Handles Firebase authentication:

class AuthService {
  final _auth = FirebaseAuth.instance;

  User? get currentUser => _auth.currentUser;

  Future<void> signInWithEmail(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> registerWithEmail(String email, String password) =>
      _auth.createUserWithEmailAndPassword(email: email, password: password);

  Future<void> signOut() => _auth.signOut();
}

3. firestore_service.dart

Handles all class-related operations:

class FirestoreService {
  final _db = FirebaseFirestore.instance;

  Stream<List<ClassModel>> getClassesStream() {
    return _db.collection('classes').snapshots().map((snapshot) =>
        snapshot.docs.map((doc) => ClassModel.fromFirestore(doc)).toList());
  }

  Future<void> addClass(ClassModel cls) async {
    await _db.collection('classes').doc(cls.id).set(cls.toMap());
  }

  Future<void> enrollStudent(String classId, String studentId) async {
    final classRef = _db.collection('classes').doc(classId);
    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(classRef);
      List<dynamic> enrolled = snapshot.get('enrolledStudents') ?? [];
      if (!enrolled.contains(studentId)) {
        enrolled.add(studentId);
        transaction.update(classRef, {'enrolledStudents': enrolled});
      }
    });
  }

  Future<void> startClass(String classId) =>
      _db.collection('classes').doc(classId).update({'isStarted': true});

  Future<void> markAttendance(String classId, String studentId, bool present) async {
    final classRef = _db.collection('classes').doc(classId);
    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(classRef);
      final attendance = Map<String, String>.from(snapshot.get('attendance') ?? {});
      attendance[studentId] = present ? 'present' : 'absent';
      transaction.update(classRef, {'attendance': attendance});
    });
  }

  Future<Map<String, String>> getClassAttendance(String classId) async {
    final snapshot = await _db.collection('classes').doc(classId).get();
    return Map<String, String>.from(snapshot.get('attendance') ?? {});
  }
}

4. Teacher Dashboard (teacher_dashboard.dart)

Lists all classes.

Allows add class, start class, mark attendance, view report.

ExpansionTile(
  title: Text(cls.name),
  subtitle: Text("Students: ${cls.enrolledStudents.length}"),
  children: [
    if (!cls.isStarted)
      ElevatedButton(onPressed: () => _startClass(cls.id), child: Text("Start Class")),
    ListView(
      shrinkWrap: true,
      children: cls.enrolledStudents.map((studentId) {
        final status = cls.attendance[studentId] ?? 'absent';
        return ListTile(
          title: Text(studentId),
          trailing: Checkbox(
            value: status == 'present',
            onChanged: (val) => _markAttendance(cls.id, studentId, val!),
          ),
        );
      }).toList(),
    ),
    TextButton(
      onPressed: () => _showAttendanceReport(context, cls.id),
      child: Text("View Attendance Report"),
    ),
  ],
)

5. Student Dashboard (student_dashboard.dart)

Lists all classes.

Shows enroll button if not enrolled.

Modern design with cards and gradient background.

ElevatedButton(
  onPressed: enrolled ? null : () => _firestore.enrollStudent(cls.id, studentId),
  child: Text(enrolled ? "Înscris" : "Înscrie-te"),
)

🔧 Firebase Setup

Enable Email/Password Authentication.

Create classes collection with fields:

id, name, dateTime, enrolledStudents (array), attendance (map), isStarted (bool).

Add google-services.json / GoogleService-Info.plist.

Use Firestore rules:

allow read, write: if request.auth != null;

🚀 How to Run
git clone <repo-url>
cd project
flutter pub get
flutter run

🔹 Notes

Transactions are used to prevent race conditions in enrollment and attendance.

UI is modern: cards, gradients, ExpansionTiles, animations.

Role-based dashboards ensure Teachers and Students see only relevant features.
