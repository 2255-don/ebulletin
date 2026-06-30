import 'package:flutter/material.dart';

import '../../models/subject.dart';
import '../../services/subject_service.dart';
import '../../widgets/app_drawer.dart';
import '../../widgets/empty_state.dart';

class SubjectsScreen extends StatefulWidget {
  const SubjectsScreen({super.key});

  @override
  State<SubjectsScreen> createState() => _SubjectsScreenState();
}

class _SubjectsScreenState extends State<SubjectsScreen> {
  final _service = SubjectService();
  List<Subject> _subjects = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() => _subjects = _service.getAll());
  }

  Color _coeffColor(double coefficient) {
    if (coefficient >= 4) return Colors.red.shade600;
    if (coefficient >= 3) return Colors.orange.shade600;
    return Colors.green.shade600;
  }

  void _openForm({Subject? subject}) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _SubjectForm(subject: subject, onSaved: _load),
    );
  }

  void _confirmDelete(Subject subject) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Supprimer la matiere'),
        content: Text('Supprimer ${subject.libelle} ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Annuler'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(dialogContext);
              await _service.delete(subject.id);
              _load();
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
        title: Text('Matieres (${_subjects.length})'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const AppDrawer(),
      body: _subjects.isEmpty
          ? const EmptyState(
              icon: Icons.book_outlined,
              message: 'Aucune matiere.',
            )
          : ListView.builder(
              itemCount: _subjects.length,
              itemBuilder: (context, index) {
                final subject = _subjects[index];
                final badgeColor = _coeffColor(subject.coefficient);
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: badgeColor.withValues(alpha: 0.15),
                      child: Text(
                        subject.code.substring(
                          0,
                          subject.code.length >= 2 ? 2 : subject.code.length,
                        ),
                        style: TextStyle(
                          color: badgeColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    title: Text(
                      subject.libelle,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text('Code : ${subject.code}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: badgeColor.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: badgeColor),
                          ),
                          child: Text(
                            'Coef. ${subject.coefficient}',
                            style: TextStyle(
                              color: badgeColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: Colors.blue,
                          ),
                          onPressed: () => _openForm(subject: subject),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          onPressed: () => _confirmDelete(subject),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openForm,
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _SubjectForm extends StatefulWidget {
  final Subject? subject;
  final VoidCallback onSaved;

  const _SubjectForm({
    this.subject,
    required this.onSaved,
  });

  @override
  State<_SubjectForm> createState() => _SubjectFormState();
}

class _SubjectFormState extends State<_SubjectForm> {
  final _formKey = GlobalKey<FormState>();
  final _codeCtrl = TextEditingController();
  final _libCtrl = TextEditingController();
  final _coeffCtrl = TextEditingController();
  final _service = SubjectService();

  bool _saving = false;

  @override
  void initState() {
    super.initState();
    if (widget.subject != null) {
      _codeCtrl.text = widget.subject!.code;
      _libCtrl.text = widget.subject!.libelle;
      _coeffCtrl.text = widget.subject!.coefficient.toString();
    }
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    _libCtrl.dispose();
    _coeffCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _saving = true);
    final coefficient = double.tryParse(_coeffCtrl.text) ?? 1.0;

    if (widget.subject == null) {
      await _service.add(
        code: _codeCtrl.text.trim().toUpperCase(),
        libelle: _libCtrl.text.trim(),
        coefficient: coefficient,
      );
    } else {
      await _service.update(
        widget.subject!.copyWith(
          code: _codeCtrl.text.trim().toUpperCase(),
          libelle: _libCtrl.text.trim(),
          coefficient: coefficient,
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
                widget.subject == null
                    ? 'Ajouter une matiere'
                    : 'Modifier la matiere',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Divider(),
              const SizedBox(height: 8),
              TextFormField(
                controller: _codeCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                  labelText: 'Code *',
                  hintText: 'MATH',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Obligatoire' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _libCtrl,
                decoration: const InputDecoration(
                  labelText: 'Libelle *',
                  border: OutlineInputBorder(),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Obligatoire' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _coeffCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Coefficient * (1-10)',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Obligatoire';
                  final parsed = double.tryParse(value);
                  if (parsed == null || parsed < 1 || parsed > 10) {
                    return 'Entre 1 et 10';
                  }
                  return null;
                },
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
                          widget.subject == null ? 'Ajouter' : 'Enregistrer',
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
