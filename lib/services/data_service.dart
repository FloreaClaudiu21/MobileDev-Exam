import '../models/class_model.dart';

class DataService {
  static final DataService _instance = DataService._internal();
  factory DataService() => _instance;
  DataService._internal();

  final List<ClassModel> _classes = [];

  List<ClassModel> getClasses() => _classes;
  void addClass(ClassModel c) => _classes.add(c);
}