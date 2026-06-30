import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/student.dart';
import '../utils/constants.dart';

class StudentService {
  Box<Student> get _box => Hive.box<Student>(AppConstants.studentsBox);
  final _uuid = const Uuid();

  List<Student> getAll() => _box.values.toList();

  Student? getById(String id) {
    try {
      return _box.values.firstWhere((student) => student.id == id);
    } catch (_) {
      return null;
    }
  }

  List<Student> getByClasse(String classe) =>
      _box.values.where((student) => student.classe == classe).toList();

  List<Student> search(String query) {
    final normalizedQuery = query.toLowerCase().trim();
    if (normalizedQuery.isEmpty) {
      return getAll();
    }

    return _box.values.where((student) {
      return student.nom.toLowerCase().contains(normalizedQuery) ||
          student.prenom.toLowerCase().contains(normalizedQuery) ||
          student.matricule.toLowerCase().contains(normalizedQuery) ||
          student.classe.toLowerCase().contains(normalizedQuery);
    }).toList();
  }

  List<String> getClasses() {
    final classes = _box.values.map((student) => student.classe).toSet().toList()
      ..sort();
    return classes;
  }

  Future<Student> add({
    required String matricule,
    required String nom,
    required String prenom,
    required String classe,
    required String dateNaissance,
  }) async {
    final student = Student(
      id: _uuid.v4(),
      matricule: matricule,
      nom: nom,
      prenom: prenom,
      classe: classe,
      dateNaissance: dateNaissance,
    );

    await _box.put(student.id, student);
    return student;
  }

  Future<void> update(Student student) async {
    await _box.put(student.id, student);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
