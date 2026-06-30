import 'package:hive/hive.dart';
// L'annotation @HiveType enregistre cette classe dans Hive
// typeId doit etre unique pour chaque classe Hive du projet (0, 1, 2...)
part 'student.g.dart'; // Fichier genere automatiquement par build_runner
@HiveType(typeId: 0)
class Student extends HiveObject {

    // HiveObject ajoute des methodes utiles : save(), delete(), key
    @HiveField(0)
    late String id; // Identifiant unique (UUID)

    @HiveField(1)
    late String matricule; // Numero d'identification scolaire

    @HiveField(2)
    late String nom; // Nom de famille

    @HiveField(3)
    late String prenom; // Prenom

    @HiveField(4)
    late String classe; // Classe (ex: 'Terminale A')

    @HiveField(5)
    late String dateNaissance;// Date de naissance (format ISO)


    // Constructeur nomme (convention Dart)
    Student({
        required this.id,
        required this.matricule,
        required this.nom,
        required this.prenom,
        required this.classe,
        required this.dateNaissance,
    });

    // Getter pratique pour le nom complet

    String get fullName => '$prenom $nom';
    // Methode copyWith : cree une copie modifiee de l'objet
    // Tres utilise dans Flutter pour les mises a jour immuables
    Student copyWith({
    String? id, String? matricule, String? nom,
    String? prenom, String? classe, String? dateNaissance,
    }) {
        return Student(
            id: id ?? this.id,
            matricule: matricule ?? this.matricule,
            nom: nom ?? this.nom,
            prenom: prenom ?? this.prenom,
            classe: classe ?? this.classe,
            dateNaissance: dateNaissance ?? this.dateNaissance,
        );
    }
}