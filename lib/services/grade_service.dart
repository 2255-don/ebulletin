import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import '../models/grade.dart';
import '../utils/constants.dart';

class DuplicateGradeException implements Exception {
  final String message;

  const DuplicateGradeException([
    this.message =
        'Une note existe deja pour cet eleve, cette matiere et cette periode.',
  ]);

  @override
  String toString() => message;
}

class GradeService {
  Box<Grade> get _box => Hive.box<Grade>(AppConstants.gradesBox);
  final _uuid = const Uuid();

  List<Grade> getAll() => _box.values.toList();

  List<Grade> getByStudent(String studentId) =>
      _box.values.where((grade) => grade.studentId == studentId).toList();

  List<Grade> getByStudentAndPeriode(String studentId, String periode) =>
      _box.values
          .where(
            (grade) => grade.studentId == studentId && grade.periode == periode,
          )
          .toList();

  Grade? findByStudentSubjectAndPeriode({
    required String studentId,
    required String subjectId,
    required String periode,
    String? excludeGradeId,
  }) {
    try {
      return _box.values.firstWhere(
        (grade) =>
            grade.studentId == studentId &&
            grade.subjectId == subjectId &&
            grade.periode == periode &&
            grade.id != excludeGradeId,
      );
    } catch (_) {
      return null;
    }
  }

  Future<Grade> add({
    required String studentId,
    required String subjectId,
    required double note,
    required String periode,
    String appreciation = '',
  }) async {
    final existingGrade = findByStudentSubjectAndPeriode(
      studentId: studentId,
      subjectId: subjectId,
      periode: periode,
    );
    if (existingGrade != null) {
      throw const DuplicateGradeException();
    }

    final grade = Grade(
      id: _uuid.v4(),
      studentId: studentId,
      subjectId: subjectId,
      note: note,
      appreciation: appreciation,
      periode: periode,
    );

    await _box.put(grade.id, grade);
    return grade;
  }

  Future<void> update(Grade grade) async {
    final existingGrade = findByStudentSubjectAndPeriode(
      studentId: grade.studentId,
      subjectId: grade.subjectId,
      periode: grade.periode,
      excludeGradeId: grade.id,
    );
    if (existingGrade != null) {
      throw const DuplicateGradeException();
    }

    await _box.put(grade.id, grade);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
