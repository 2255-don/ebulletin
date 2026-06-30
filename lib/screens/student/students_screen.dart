import 'package:flutter/material.dart';

import '../../models/student.dart';
import '../../services/student_service.dart';
import '../../utils/constants.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/empty_state.dart';

class StudentsScreen extends StatefulWidget {
  const StudentsScreen({super.key});

  @override
  State<StudentsScreen> createState() => _StudentsScreenState();
}

class _StudentsScreenState extends State<StudentsScreen> {
  final _service = StudentService();
  final _searchCtrl = TextEditingController();

  List<Student> _all = [];
  List<Student> _displayed = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _load() {
    setState(() {
      _all = _service.getAll();
      _displayed = List.from(_all);
    });
  }

  void _onSearch(String query) {
    setState(() {
      _displayed = query.isEmpty ? List.from(_all) : _service.search(query);
    });
  }

  void _openForm({Student? student}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _StudentForm(
        student: student,
        onSaved: _load,
      ),
    );
  }

  void _confirmDelete(Student student) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text(
          'Supprimer ${student.fullName} ?\nCette action est irreversible.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(dialogContext);
              await _service.delete(student.id);
              _load();
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Eleve supprime'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Eleves (${_all.length})'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const AppDrawer(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: _onSearch,
              decoration: InputDecoration(
                hintText: 'Rechercher par nom, classe, matricule...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchCtrl.clear();
                          _onSearch('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
            ),
          ),
          Expanded(
            child: _displayed.isEmpty
                ? EmptyState(
                    icon: Icons.people_outline,
                    message: _searchCtrl.text.isNotEmpty
                        ? 'Aucun resultat pour "${_searchCtrl.text}"'
                        : 'Aucun eleve. Appuyez sur + pour en ajouter.',
                  )
                : ListView.builder(
                    itemCount: _displayed.length,
                    itemBuilder: (context, index) {
                      final student = _displayed[index];
                      return Card(
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                Theme.of(context).colorScheme.primaryContainer,
                            child: Text(student.prenom[0].toUpperCase()),
                          ),
                          title: Text(
                            student.fullName,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle:
                              Text('${student.classe} • ${student.matricule}'),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  color: Colors.blue,
                                ),
                                onPressed: () => _openForm(student: student),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.red,
                                ),
                                onPressed: () => _confirmDelete(student),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openForm,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _StudentForm extends StatefulWidget {
  final Student? student;
  final VoidCallback onSaved;

  const _StudentForm({
    this.student,
    required this.onSaved,
  });

  @override
  State<_StudentForm> createState() => _StudentFormState();
}

class _StudentFormState extends State<_StudentForm> {
  final _formKey = GlobalKey<FormState>();
  final _nomCtrl = TextEditingController();
  final _prenomCtrl = TextEditingController();
  final _matricCtrl = TextEditingController();
  final _dateCtrl = TextEditingController();
  final _service = StudentService();

  String _classe = AppConstants.classes.first;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.student != null) {
      final student = widget.student!;
      _nomCtrl.text = student.nom;
      _prenomCtrl.text = student.prenom;
      _matricCtrl.text = student.matricule;
      _dateCtrl.text = student.dateNaissance;
      _classe = student.classe;
    }
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    _prenomCtrl.dispose();
    _matricCtrl.dispose();
    _dateCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _saving = true);

    if (widget.student == null) {
      await _service.add(
        matricule: _matricCtrl.text.trim(),
        nom: _nomCtrl.text.trim(),
        prenom: _prenomCtrl.text.trim(),
        classe: _classe,
        dateNaissance: _dateCtrl.text.trim(),
      );
    } else {
      await _service.update(
        widget.student!.copyWith(
          matricule: _matricCtrl.text.trim(),
          nom: _nomCtrl.text.trim(),
          prenom: _prenomCtrl.text.trim(),
          classe: _classe,
          dateNaissance: _dateCtrl.text.trim(),
        ),
      );
    }

    if (mounted) {
      Navigator.pop(context);
      widget.onSaved();
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomPadding = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomPadding),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.student == null
                    ? 'Ajouter un eleve'
                    : 'Modifier l\'eleve',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Divider(),
              const SizedBox(height: 8),
              TextFormField(
                controller: _matricCtrl,
                decoration: const InputDecoration(
                  labelText: 'Matricule *',
                  hintText: 'EL-2024-001',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Obligatoire' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _nomCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nom *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Obligatoire' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _prenomCtrl,
                decoration: const InputDecoration(
                  labelText: 'Prenom *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Obligatoire' : null,
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: _classe,
                decoration: const InputDecoration(
                  labelText: 'Classe *',
                  border: OutlineInputBorder(),
                ),
                items: AppConstants.classes
                    .map(
                      (classe) => DropdownMenuItem(
                        value: classe,
                        child: Text(classe),
                      ),
                    )
                    .toList(),
                onChanged: (value) => setState(() => _classe = value!),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _dateCtrl,
                decoration: const InputDecoration(
                  labelText: 'Date de naissance *',
                  hintText: '2008-05-14',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Obligatoire' : null,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          widget.student == null ? 'Enregistrer' : 'Modifier',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
