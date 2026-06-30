import 'dart:io';

import 'package:ebulletin/app.dart';
import 'package:ebulletin/models/grade.dart';
import 'package:ebulletin/models/student.dart';
import 'package:ebulletin/models/subject.dart';
import 'package:ebulletin/services/subject_service.dart';
import 'package:ebulletin/utils/constants.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  setUpAll(() async {
    final tempDir = await Directory.systemTemp.createTemp('ebulletin_test_');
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
    await SubjectService().initDefaults();
  });

  tearDownAll(() async {
    await Hive.close();
  });

  testWidgets('renders dashboard shell', (WidgetTester tester) async {
    await tester.pumpWidget(const EBulletinApp());
    await tester.pumpAndSettle();

    expect(find.text('Tableau de bord'), findsOneWidget);
    expect(find.text('eBulletin'), findsOneWidget);
  });
}
