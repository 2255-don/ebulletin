import 'package:flutter/material.dart';

import 'screens/grades/grades_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/report_cards/report_cards_screen.dart';
import 'screens/student/students_screen.dart';
import 'screens/subjects/subjects_screen.dart';

class EBulletinApp extends StatelessWidget {
  const EBulletinApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'eBulletin',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0553B1),
          brightness: Brightness.light,
        ),
        textTheme: const TextTheme(
          headlineMedium: TextStyle(fontWeight: FontWeight.bold),
          titleLarge: TextStyle(fontWeight: FontWeight.w600),
        ),
        cardTheme: const CardThemeData(
          elevation: 2,
          margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
        ),
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/students': (context) => const StudentsScreen(),
        '/subjects': (context) => const SubjectsScreen(),
        '/grades': (context) => const GradesScreen(),
        '/report-cards': (context) => const ReportCardsScreen(),
      },
    );
  }
}
