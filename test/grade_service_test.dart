import 'dart:io';

import 'package:ebulletin/models/grade.dart';
import 'package:ebulletin/models/student.dart';
import 'package:ebulletin/models/subject.dart';
import 'package:ebulletin/services/grade_service.dart';
import 'package:ebulletin/services/report_card_service.dart';
import 'package:ebulletin/services/student_service.dart';
import 'package:ebulletin/services/subject_service.dart';
import 'package:ebulletin/utils/constants.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  late GradeService gradeService;
  late StudentService studentService;
  late SubjectService subjectService;
  late ReportCardService reportCardService;

  setUpAll(() async {
    final tempDir = await Directory.systemTemp.createTemp(
      'ebulletin_grade_service_test_',
    );
    Hive.init(tempDir.path);

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(StudentAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(SubjectAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(GradeAdapter());
    }

    await Hive.openBox<Student>(AppConstants.studentsBox);
    await Hive.openBox<Subject>(AppConstants.subjectsBox);
    await Hive.openBox<Grade>(AppConstants.gradesBox);
  });

  setUp(() async {
    await Hive.box<Student>(AppConstants.studentsBox).clear();
    await Hive.box<Subject>(AppConstants.subjectsBox).clear();
    await Hive.box<Grade>(AppConstants.gradesBox).clear();

    gradeService = GradeService();
    studentService = StudentService();
    subjectService = SubjectService();
    reportCardService = ReportCardService(
      gradeService: gradeService,
      subjectService: subjectService,
      studentService: studentService,
    );
  });

  tearDownAll(() async {
    await Hive.close();
  });

  test('refuse un doublon a la creation d une note', () async {
    final student = await studentService.add(
      matricule: 'EL-001',
      nom: 'Diallo',
      prenom: 'Aminata',
      classe: 'Terminale A',
      dateNaissance: '2008-05-14',
    );
    final subject = await subjectService.add(
      code: 'MATH',
      libelle: 'Mathematiques',
      coefficient: 4,
    );

    await gradeService.add(
      studentId: student.id,
      subjectId: subject.id,
      note: 15,
      periode: 'Trimestre 1',
    );

    expect(
      () => gradeService.add(
        studentId: student.id,
        subjectId: subject.id,
        note: 12,
        periode: 'Trimestre 1',
      ),
      throwsA(isA<DuplicateGradeException>()),
    );
  });

  test('refuse un doublon lors de la modification', () async {
    final student = await studentService.add(
      matricule: 'EL-001',
      nom: 'Diallo',
      prenom: 'Aminata',
      classe: 'Terminale A',
      dateNaissance: '2008-05-14',
    );
    final math = await subjectService.add(
      code: 'MATH',
      libelle: 'Mathematiques',
      coefficient: 4,
    );
    final english = await subjectService.add(
      code: 'ANGL',
      libelle: 'Anglais',
      coefficient: 3,
    );

    await gradeService.add(
      studentId: student.id,
      subjectId: math.id,
      note: 15,
      periode: 'Trimestre 1',
    );
    final gradeToUpdate = await gradeService.add(
      studentId: student.id,
      subjectId: english.id,
      note: 13,
      periode: 'Trimestre 1',
    );

    expect(
      () => gradeService.update(
        gradeToUpdate.copyWith(
          subjectId: math.id,
        ),
      ),
      throwsA(isA<DuplicateGradeException>()),
    );
  });

  test('autorise la mise a jour d une note existante sans conflit', () async {
    final student = await studentService.add(
      matricule: 'EL-001',
      nom: 'Diallo',
      prenom: 'Aminata',
      classe: 'Terminale A',
      dateNaissance: '2008-05-14',
    );
    final subject = await subjectService.add(
      code: 'MATH',
      libelle: 'Mathematiques',
      coefficient: 4,
    );

    final grade = await gradeService.add(
      studentId: student.id,
      subjectId: subject.id,
      note: 15,
      periode: 'Trimestre 1',
    );

    await gradeService.update(
      grade.copyWith(
        note: 16.5,
        appreciation: 'Tres bien',
      ),
    );

    final updatedGrade = gradeService.getAll().single;
    expect(updatedGrade.note, 16.5);
    expect(updatedGrade.appreciation, 'Tres bien');
  });

  test('genere un bulletin coherent sans doublons', () async {
    final student = await studentService.add(
      matricule: 'EL-001',
      nom: 'Diallo',
      prenom: 'Aminata',
      classe: 'Terminale A',
      dateNaissance: '2008-05-14',
    );
    final math = await subjectService.add(
      code: 'MATH',
      libelle: 'Mathematiques',
      coefficient: 4,
    );
    final english = await subjectService.add(
      code: 'ANGL',
      libelle: 'Anglais',
      coefficient: 2,
    );

    await gradeService.add(
      studentId: student.id,
      subjectId: math.id,
      note: 15,
      periode: 'Trimestre 1',
    );
    await gradeService.add(
      studentId: student.id,
      subjectId: english.id,
      note: 12,
      periode: 'Trimestre 1',
    );

    final reportCard = reportCardService.generate(student.id, 'Trimestre 1');

    expect(reportCard, isNotNull);
    expect(reportCard!.lines.length, 2);
    expect(reportCard.moyenne, closeTo(14.0, 0.001));
    expect(reportCard.mention, 'Bien');
  });
}
