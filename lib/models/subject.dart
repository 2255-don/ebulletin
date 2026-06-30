import 'package:hive/hive.dart';
part 'subject.g.dart';
@HiveType(typeId: 1)
class Subject extends HiveObject {
    @HiveField(0)
    late String id;

    @HiveField(1)
    late String code; // Code court (ex: 'MATH')

    @HiveField(2)
    late String libelle; // Nom complet (ex: 'Mathematiques')

    @HiveField(3)
    late double coefficient; // Coefficient pour la moyenne ponderee

    Subject({
        required this.id,
        required this.code,
        required this.libelle,
        required this.coefficient,
    });
    Subject copyWith({
        String? id, String? code, String? libelle, double? coefficient,
    }) {
        return Subject(
            id: id ?? this.id,
            code: code ?? this.code,
            libelle: libelle ?? this.libelle,
            coefficient: coefficient ?? this.coefficient,
        );
    }
}