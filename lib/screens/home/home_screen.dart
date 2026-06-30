import 'package:flutter/material.dart';

import '../../models/student.dart';
import '../../services/grade_service.dart';
import '../../services/student_service.dart';
import '../../services/subject_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/stat_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _studentService = StudentService();
  final _subjectService = SubjectService();
  final _gradeService = GradeService();

  int _totalStudents = 0;
  int _totalSubjects = 0;
  int _totalGrades = 0;
  List<Student> _recentStudents = [];

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadStats();
  }

  void _loadStats() {
    setState(() {
      final students = _studentService.getAll();
      _totalStudents = students.length;
      _totalSubjects = _subjectService.getAll().length;
      _totalGrades = _gradeService.getAll().length;
      _recentStudents = students.reversed.take(5).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tableau de bord'),
        backgroundColor: colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const AppDrawer(),
      body: RefreshIndicator(
        onRefresh: () async => _loadStats(),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'eBulletin',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.primary,
                ),
              ),
              const Text(
                'Gestion des bulletins scolaires',
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 20),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 1.05,
                children: [
                  StatCard(
                    label: 'Eleves',
                    value: _totalStudents,
                    icon: Icons.people,
                    color: colorScheme.primary,
                  ),
                  StatCard(
                    label: 'Matieres',
                    value: _totalSubjects,
                    icon: Icons.book,
                    color: colorScheme.secondary,
                  ),
                  StatCard(
                    label: 'Notes',
                    value: _totalGrades,
                    icon: Icons.description,
                    color: Colors.orange,
                  ),
                  StatCard(
                    label: 'Bulletins',
                    value: _totalStudents > 0 ? _totalStudents : 0,
                    icon: Icons.bar_chart,
                    color: Colors.purple,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Derniers eleves ajoutes',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              if (_recentStudents.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(
                      child: Text(
                        'Aucun eleve enregistre.',
                        style: TextStyle(color: Colors.grey.shade500),
                      ),
                    ),
                  ),
                )
              else
                Card(
                  child: ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _recentStudents.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final student = _recentStudents[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: colorScheme.primaryContainer,
                          child: Text(
                            student.prenom[0].toUpperCase(),
                            style: TextStyle(color: colorScheme.primary),
                          ),
                        ),
                        title: Text(
                          student.fullName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          '${student.classe} • ${student.matricule}',
                        ),
                        trailing: Chip(
                          label: Text(
                            student.classe,
                            style: const TextStyle(fontSize: 11),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
