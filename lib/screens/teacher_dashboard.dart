import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../models/class_model.dart';
import 'login_screen.dart';

class TeacherDashboard extends StatelessWidget {
  final _firestore = FirestoreService();
  final _auth = AuthService();

  Future<void> _logout(BuildContext context) async {
    await _auth.signOut();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => LoginScreen()),
          (_) => false,
    );
  }

  void _addClass(BuildContext context) async {
    final newClass = ClassModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: "Class ${DateTime.now().hour}:${DateTime.now().minute}",
      dateTime: DateTime.now().add(Duration(days: 1)),
      enrolledStudents: [],
      attendance: {},
      isStarted: false,
    );
    await _firestore.addClass(newClass);
  }

  void _startClass(String classId) async {
    await _firestore.startClass(classId);
  }

  void _markAttendance(String classId, String studentId, bool present) async {
    await _firestore.markAttendance(classId, studentId, present);
  }

  void _showAttendanceReport(BuildContext context, String classId) async {
    final attendance = await _firestore.getClassAttendance(classId);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Attendance Report"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView(
            children: attendance.entries
                .map(
                  (e) => ListTile(
                leading: Icon(
                  e.value == 'present' ? Icons.check_circle : Icons.cancel,
                  color: e.value == 'present' ? Colors.green : Colors.red,
                ),
                title: Text("Student: ${e.key}"),
                trailing: Text(
                  e.value.toUpperCase(),
                  style: TextStyle(
                    color: e.value == 'present' ? Colors.green : Colors.red,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            )
                .toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Close"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Teacher Dashboard',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout_rounded, color: Colors.indigo),
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: StreamBuilder<List<ClassModel>>(
        stream: _firestore.getClassesStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          final classes = snapshot.data!;

          if (classes.isEmpty) {
            return Center(child: Text("No classes available"));
          }

          return ListView.builder(
            padding: EdgeInsets.all(12),
            itemCount: classes.length,
            itemBuilder: (context, index) {
              final cls = classes[index];

              return Card(
                elevation: 4,
                margin: EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: ExpansionTile(
                  tilePadding:
                  EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: Icon(Icons.class_, color: Colors.indigo),
                  title: Text(cls.name,
                      style:
                      TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  subtitle: Text(
                      "Date: ${cls.dateTime.toLocal()} | Students: ${cls.enrolledStudents.length} | Started: ${cls.isStarted ? 'Yes' : 'No'}"),
                  children: [
                    if (!cls.isStarted)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: ElevatedButton.icon(
                          icon: Icon(Icons.play_arrow),
                          label: Text("Start Class"),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: () => _startClass(cls.id),
                        ),
                      ),
                    if (cls.enrolledStudents.isNotEmpty)
                      ListView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: cls.enrolledStudents.length,
                        itemBuilder: (context, idx) {
                          final studentId = cls.enrolledStudents[idx];
                          final status = cls.attendance[studentId] ?? 'absent';
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: status == 'present'
                                  ? Colors.green
                                  : Colors.red,
                              child: Text(studentId[0].toUpperCase(),
                                  style: TextStyle(color: Colors.white)),
                            ),
                            title: Text(studentId),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Checkbox(
                                  value: status == 'present',
                                  onChanged: (value) {
                                    _markAttendance(
                                        cls.id, studentId, value ?? false);
                                  },
                                ),
                                Text(
                                  status.toUpperCase(),
                                  style: TextStyle(
                                      color: status == 'present'
                                          ? Colors.green
                                          : Colors.red,
                                      fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TextButton.icon(
                        onPressed: () =>
                            _showAttendanceReport(context, cls.id),
                        icon: Icon(Icons.bar_chart),
                        label: Text("View Attendance Report"),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addClass(context),
        backgroundColor: Colors.indigo,
        child: Icon(Icons.add),
      ),
    );
  }
}


